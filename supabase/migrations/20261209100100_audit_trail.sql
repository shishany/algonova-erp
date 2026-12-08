-- Phase 02 · audit trail: command log, change history, access log, idempotency. audit-and-history.md §4–§6.
-- Append-only: application roles have no table grants; they write only through the security-definer functions below.
-- Read policies are created in the identity migration, once the security functions exist. Forward-only.
begin;

-- ---------------------------------------------------------------------------------------------------------------
-- Command log: one entry per command (§3).
create table audit.command_log (
  id uuid not null default gen_random_uuid(),
  company_id uuid,
  command text not null,
  user_id uuid,
  principal_id uuid,
  agent_id uuid,
  channel text not null default 'web'
    check (channel in ('web', 'mobile', 'api', 'email_link', 'whatsapp', 'import', 'job', 'script', 'test')),
  request_id text,
  idempotency_key text,
  payload_hash text,
  result text not null default 'running' check (result in ('running', 'done', 'rejected', 'failed')),
  reason text,
  started_at timestamptz not null default clock_timestamp(),
  duration_ms integer,
  primary key (id, started_at)
) partition by range (started_at);
comment on table audit.command_log is 'log: append-only; one row per command (audit-and-history.md §3)';
create index command_log_company_idx on audit.command_log (company_id, started_at);
create index command_log_user_idx on audit.command_log (user_id, started_at);

-- Change: one row per record per command, holding only the changed fields.
create table audit.change (
  id uuid not null default gen_random_uuid(),
  company_id uuid,
  command_log_id uuid,
  table_name text not null,
  record_id uuid not null,
  operation text not null
    check (operation in ('created', 'changed', 'deactivated', 'reactivated', 'status_changed')),
  changed jsonb not null,
  change_request_id uuid,
  user_id uuid,
  db_role text not null,
  at timestamptz not null default clock_timestamp(),
  primary key (id, at)
) partition by range (at);
comment on table audit.change is 'log: append-only; field-by-field change history (audit-and-history.md §3)';
create index change_record_idx on audit.change (company_id, table_name, record_id, at);
create index change_command_idx on audit.change (command_log_id);

-- Access log: events that change nothing but matter.
create table audit.access_log (
  id uuid not null default gen_random_uuid(),
  company_id uuid,
  user_id uuid,
  kind text not null check (kind in (
    'sign_in', 'sign_in_failed', 'sign_in_locked', 'two_factor', 'sign_out',
    'export', 'print', 'sensitive_view', 'support_action', 'api_call'
  )),
  entity text,
  record_id uuid,
  detail jsonb not null default '{}'::jsonb,
  ip text,
  user_agent text,
  at timestamptz not null default clock_timestamp(),
  primary key (id, at)
) partition by range (at);
comment on table audit.access_log is 'log: append-only; sign-in, export, print and sensitive views (audit-and-history.md §3)';
create index access_log_company_idx on audit.access_log (company_id, at);
create index access_log_user_idx on audit.access_log (user_id, at);

-- Idempotency: the first result of each (company, user, key) is returned to every retry (data-model-conventions §11).
create table audit.idempotency (
  company_id uuid not null,
  user_id uuid not null,
  idempotency_key text not null,
  command text not null,
  command_log_id uuid not null,
  response jsonb,
  created_at timestamptz not null default now(),
  primary key (company_id, user_id, idempotency_key)
);
comment on table audit.idempotency is 'log: append-only; stored command results for retried requests';

-- ---------------------------------------------------------------------------------------------------------------
-- Monthly partitions. A default partition catches anything outside the created months; the worker keeps
-- creating months ahead (phase 03). Partitions are named <table>_yYYYYmMM.
create or replace function audit.ensure_partitions(p_from date, p_months integer)
returns void language plpgsql set search_path = '' as $$
declare
  v_table text;
  v_start date;
  i integer;
begin
  foreach v_table in array array['command_log', 'change', 'access_log'] loop
    execute format('create table if not exists audit.%I partition of audit.%I default', v_table || '_default', v_table);
    for i in 0 .. p_months - 1 loop
      v_start := (date_trunc('month', p_from) + make_interval(months => i))::date;
      execute format(
        'create table if not exists audit.%I partition of audit.%I for values from (%L) to (%L)',
        v_table || '_y' || to_char(v_start, 'YYYY') || 'm' || to_char(v_start, 'MM'), v_table,
        v_start, (v_start + interval '1 month')::date);
    end loop;
  end loop;
end;
$$;
select audit.ensure_partitions(date '2026-12-01', 25);

alter table audit.command_log enable row level security;
alter table audit.change enable row level security;
alter table audit.access_log enable row level security;
alter table audit.idempotency enable row level security;
revoke all on audit.command_log, audit.change, audit.access_log, audit.idempotency from anon, authenticated, public;
grant select on audit.command_log, audit.change, audit.access_log to authenticated;

-- Append-only, even for the table owner: a row is never deleted, and a command log entry only moves once from
-- 'running' to its result. Retention (a logged, approved job) arrives with the daily seal in phase 03.
create or replace function audit.tg_append_only()
returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'DELETE' then
    raise exception 'Audit rows are never deleted' using errcode = '42501';
  end if;
  if tg_table_name like 'command_log%' and old.result = 'running' and new.result <> 'running'
     and (new.id, new.company_id, new.command, new.user_id, new.started_at, new.idempotency_key, new.payload_hash)
         is not distinct from
         (old.id, old.company_id, old.command, old.user_id, old.started_at, old.idempotency_key, old.payload_hash) then
    return new;
  end if;
  raise exception 'Audit rows are never changed' using errcode = '42501';
end;
$$;
create trigger append_only before update or delete on audit.command_log
  for each row execute function audit.tg_append_only();
create trigger append_only before update or delete on audit.change
  for each row execute function audit.tg_append_only();
create trigger append_only before update or delete on audit.access_log
  for each row execute function audit.tg_append_only();
create trigger append_only before update or delete on audit.idempotency
  for each row execute function audit.tg_append_only();

-- ---------------------------------------------------------------------------------------------------------------
-- Change capture (§4.1): compares old and new rows and writes one change row with only the changed fields.
create or replace function audit.tg_capture_change()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_old jsonb := case when tg_op = 'UPDATE' then to_jsonb(old) else '{}'::jsonb end;
  v_new jsonb := to_jsonb(new);
  v_changed jsonb := '{}'::jsonb;
  v_key text;
  v_operation text;
  v_company uuid;
  v_skip constant text[] := array['created_at', 'created_by', 'updated_at', 'updated_by', 'version', 'company_id'];
begin
  for v_key in select jsonb_object_keys(v_new) loop
    continue when v_key = any(v_skip);
    if tg_op = 'INSERT' then
      if v_new -> v_key <> 'null'::jsonb then
        v_changed := v_changed || jsonb_build_object(v_key, jsonb_build_array(null, v_new -> v_key));
      end if;
    elsif (v_old -> v_key) is distinct from (v_new -> v_key) then
      v_changed := v_changed || jsonb_build_object(v_key, jsonb_build_array(v_old -> v_key, v_new -> v_key));
    end if;
  end loop;

  if tg_op = 'UPDATE' and v_changed = '{}'::jsonb then
    return null;
  end if;

  v_operation := case
    when tg_op = 'INSERT' then 'created'
    when v_changed ? 'active' and (v_new ->> 'active')::boolean = false then 'deactivated'
    when v_changed ? 'active' and (v_new ->> 'active')::boolean = true then 'reactivated'
    when v_changed ? 'status' then 'status_changed'
    else 'changed'
  end;

  -- Company tables carry their company; global rows (users) are recorded in the company the command ran in.
  v_company := coalesce((v_new ->> 'company_id')::uuid, core.current_company_id());

  insert into audit.change (company_id, command_log_id, table_name, record_id, operation, changed, user_id, db_role)
  values (
    v_company,
    nullif(current_setting('audit.command_id', true), '')::uuid,
    tg_table_schema || '.' || tg_table_name,
    (v_new ->> 'id')::uuid,
    v_operation,
    v_changed,
    auth.uid(),
    coalesce(nullif(current_setting('role', true), 'none'), session_user::text)
  );
  return null;
end;
$$;

commit;
