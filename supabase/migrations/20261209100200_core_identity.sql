-- Phase 02 · core identity: users, memberships, roles, permissions, scopes, branches, dated configuration, security
-- functions, command plumbing, sign-in hooks. security-and-roles.md §3–§6, audit-and-history.md §4, conventions §10.
-- Forward-only.
begin;

-- Functions are defined before the tables they read, because policies need them.
set local check_function_bodies = off;

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration (§10). Global defaults are maintained by Algonova; a company may override a key for a period.
create table core.config_default (
  id uuid primary key default gen_random_uuid(),
  key text not null,
  value jsonb not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  approved_by uuid,
  approved_at timestamptz not null default now(),
  check (valid_to is null or valid_to >= valid_from),
  exclude using gist (key with =, daterange(valid_from, valid_to, '[]') with &&)
);
comment on table core.config_default is 'global: dated configuration defaults, the same for every company, maintained by Algonova';
alter table core.config_default enable row level security;
create policy config_default_read on core.config_default for select to authenticated using (true);
grant select on core.config_default to authenticated, service_role;
grant insert, update on core.config_default to service_role;

insert into core.config_default (key, value, valid_from, source_ref) values
  ('sign_in.failed_attempt_limit', '5', date '2026-01-01',
   'security-and-roles.md §4.1: five failed attempts lock the account'),
  ('sign_in.lockout_minutes', '15', date '2026-01-01',
   'security-and-roles.md §4.1: lockout period, set here and changed by approval');

-- ---------------------------------------------------------------------------------------------------------------
-- Users: one row per identity, created from auth.users. Not company-owned.
create table core.app_user (
  id uuid primary key references auth.users (id) on delete restrict,
  kind text not null default 'staff' check (kind in ('staff', 'portal', 'api', 'agent')),
  display_name_en text not null default '',
  display_name_ar text not null default '',
  email text,
  mobile text,
  language text not null default 'ar' check (language in ('ar', 'en')),
  principal_user_id uuid references core.app_user (id) on delete restrict,
  status text not null default 'active' check (status in ('active', 'suspended')),
  valid_from date,
  valid_to date,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  active boolean not null default true,
  source text not null default 'manual',
  external_id text,
  version integer not null default 1
);
create index app_user_principal_idx on core.app_user (principal_user_id);
create unique index app_user_import_key on core.app_user (source, external_id) where external_id is not null;
comment on table core.app_user is 'global: one row per identity (staff, portal, API client, agent); users belong to companies only through memberships';
create trigger standard_columns before insert or update on core.app_user
  for each row execute function core.tg_standard_columns();
create trigger audit_change after insert or update on core.app_user
  for each row execute function audit.tg_capture_change();
alter table core.app_user enable row level security;

-- Failed sign-in counter and lock (system table: written only by the sign-in hooks).
create table core.sign_in_state (
  user_id uuid primary key references core.app_user (id) on delete restrict,
  failed_count integer not null default 0,
  last_failed_at timestamptz,
  locked_until timestamptz
);
comment on table core.sign_in_state is 'system: failed sign-in counter and lock, written by the sign-in hooks only';
alter table core.sign_in_state enable row level security;

-- Event outbox (system table): events other modules and the notify service subscribe to.
create table core.event_outbox (
  id uuid primary key default gen_random_uuid(),
  company_id uuid,
  event text not null,
  payload jsonb not null default '{}'::jsonb,
  command_log_id uuid,
  created_at timestamptz not null default now(),
  processed_at timestamptz
);
create index event_outbox_pending_idx on core.event_outbox (created_at) where processed_at is null;
comment on table core.event_outbox is 'system: outbox of domain events, written by core.emit_event';
alter table core.event_outbox enable row level security;
grant select on core.event_outbox to service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Permission catalogue and role templates (global, read-only for everyone but Algonova).
create table core.permission (
  key text primary key check (key ~ '^[a-z_]+\.[a-z_]+\.[a-z_]+$'),
  module text not null,
  object text not null,
  action text not null,
  name_en text not null,
  name_ar text not null,
  sensitive boolean not null default false
);
comment on table core.permission is 'global: the permission catalogue, declared in code (@algonova/identity) and checked against this table';
alter table core.permission enable row level security;
create policy permission_read on core.permission for select to authenticated using (true);
grant select on core.permission to authenticated, service_role;

create table core.role_template (
  code text primary key check (code ~ '^[a-z_]+$'),
  name_en text not null,
  name_ar text not null,
  description_en text not null default '',
  description_ar text not null default ''
);
comment on table core.role_template is 'global: delivered role templates; read-only, companies copy them';
alter table core.role_template enable row level security;
create policy role_template_read on core.role_template for select to authenticated using (true);
grant select on core.role_template to authenticated, service_role;

create table core.role_template_permission (
  template_code text not null references core.role_template (code) on delete restrict,
  permission_key text not null references core.permission (key) on delete restrict,
  primary key (template_code, permission_key)
);
create index role_template_permission_key_idx on core.role_template_permission (permission_key);
comment on table core.role_template_permission is 'global: permissions of each delivered role template';
alter table core.role_template_permission enable row level security;
create policy role_template_permission_read on core.role_template_permission for select to authenticated using (true);
grant select on core.role_template_permission to authenticated, service_role;

-- Catalogue for phase 02. Entities get the six standard actions where they make sense.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('core', 'branch', 'branches', 'الفروع'),
  ('core', 'config', 'configuration', 'الإعدادات'),
  ('identity', 'membership', 'memberships', 'العضويات'),
  ('identity', 'role', 'roles', 'الأدوار')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'),
  ('create', 'Create', 'إنشاء'),
  ('edit', 'Edit', 'تعديل'),
  ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('core.company.view', 'core', 'company', 'view', 'View company details', 'عرض بيانات الشركة'),
  ('audit.log.view', 'audit', 'log', 'view', 'View the audit log', 'عرض سجل التدقيق');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('company_administrator', 'Company administrator', 'مدير الشركة',
   'Manages users, roles, branches and configuration of the company.', 'يدير المستخدمين والأدوار والفروع وإعدادات الشركة.'),
  ('auditor', 'Auditor', 'مدقق',
   'Read-only access to company data and the audit log.', 'اطلاع فقط على بيانات الشركة وسجل التدقيق.'),
  ('staff_member', 'Staff member', 'موظف',
   'Signs in and sees the company and its branches.', 'يسجل الدخول ويرى الشركة وفروعها.');
insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view';
insert into core.role_template_permission (template_code, permission_key)
  values ('staff_member', 'core.company.view'), ('staff_member', 'core.branch.view');

-- ---------------------------------------------------------------------------------------------------------------
-- Security functions (§4.3): stable, security definer, never repeated inline in policies.
create type core.row_scope as (kind text, branch_ids uuid[]);

-- Companies the signed-in user may use now: live memberships; staff need a two-factor session (aal2).
create or replace function core.my_company_ids()
returns uuid[] language sql stable security definer set search_path = '' as $$
  select coalesce(array_agg(m.company_id), '{}'::uuid[])
  from core.membership m
  join core.app_user u on u.id = m.user_id
  join core.company c on c.id = m.company_id
  where m.user_id = auth.uid()
    and m.active and m.status = 'active'
    and (m.valid_from is null or m.valid_from <= core.business_date())
    and (m.valid_to is null or m.valid_to >= core.business_date())
    and u.active and u.status = 'active'
    and (u.valid_from is null or u.valid_from <= core.business_date())
    and (u.valid_to is null or u.valid_to >= core.business_date())
    and c.active and c.status = 'active'
    and (u.kind <> 'staff' or coalesce(auth.jwt() ->> 'aal', '') = 'aal2')
$$;

-- The current company: the x-company-id request header (or the app.company_id setting) if the user is a member,
-- otherwise the default membership. A header naming another company gives null: deny by default.
create or replace function core.current_company_id()
returns uuid language plpgsql stable security definer set search_path = '' as $$
declare
  v_ids uuid[] := core.my_company_ids();
  v_wanted text;
  v_company uuid;
begin
  if cardinality(v_ids) = 0 then
    return null;
  end if;
  v_wanted := coalesce(
    nullif(nullif(current_setting('request.headers', true), '')::json ->> 'x-company-id', ''),
    nullif(current_setting('app.company_id', true), ''));
  if v_wanted is not null then
    begin
      v_company := v_wanted::uuid;
    exception when invalid_text_representation then
      return null;
    end;
    return case when v_company = any (v_ids) then v_company else null end;
  end if;
  select m.company_id into v_company
  from core.membership m
  where m.user_id = auth.uid() and m.company_id = any (v_ids)
  order by m.is_default_company desc, m.created_at, m.id
  limit 1;
  return v_company;
end;
$$;

create or replace function core.has_permission(p_company uuid, p_permission text)
returns boolean language sql stable security definer set search_path = '' as $$
  select p_company is not null and p_company = any (core.my_company_ids()) and exists (
    select 1
    from core.membership m
    join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
    join core.role r on r.company_id = mr.company_id and r.id = mr.role_id and r.active
    join core.role_permission rp on rp.company_id = r.company_id and rp.role_id = r.id and rp.active
    where m.user_id = auth.uid() and m.company_id = p_company and m.active and m.status = 'active'
      and rp.permission_key = p_permission)
$$;

-- Row scope of the user's membership for an entity: the entity's own scope row, else the all-entities row,
-- else the membership's default scope.
create or replace function core.scope_for(p_company uuid, p_entity text)
returns core.row_scope language sql stable security definer set search_path = '' as $$
  select (coalesce(s.kind, m.default_scope), coalesce(s.branch_ids, '{}'::uuid[]))::core.row_scope
  from core.membership m
  left join lateral (
    select ms.kind, ms.branch_ids from core.membership_scope ms
    where ms.company_id = m.company_id and ms.membership_id = m.id and ms.active
      and (ms.entity = p_entity or ms.entity is null)
    order by (ms.entity is null) limit 1) s on true
  where m.user_id = auth.uid() and m.company_id = p_company and m.active and m.status = 'active'
    and p_company = any (core.my_company_ids())
$$;

create or replace function core.scope_allows(p_scope core.row_scope, p_branch uuid, p_owner uuid)
returns boolean language sql stable set search_path = '' as $$
  select case p_scope.kind
    when 'company' then true
    when 'branches' then p_branch is not null and p_branch = any (p_scope.branch_ids)
    when 'own' then p_owner is not null and p_owner = auth.uid()
    else false
  end
$$;

create or replace function core.in_row_scope(p_company uuid, p_entity text, p_branch uuid default null, p_owner uuid default null)
returns boolean language sql stable security definer set search_path = '' as $$
  select core.scope_allows(core.scope_for(p_company, p_entity), p_branch, p_owner)
$$;

create or replace function core.in_command()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from audit.command_log
    where id = nullif(current_setting('audit.command_id', true), '')::uuid
      and started_at > now() - interval '1 day'
      and result = 'running' and user_id is not distinct from auth.uid())
$$;


-- ---------------------------------------------------------------------------------------------------------------
-- Company tables. add_standard_columns adds the standard columns, keys, triggers, RLS and company policies.
-- core.company: its company_id is its own id; staff read their companies, only admin scripts write.
select core.add_standard_columns('core.company', 'core.company', false, null, 'created_by', false);
revoke insert, update on core.company from authenticated;
create policy company_member_read on core.company for select to authenticated
  using (id = any ((select core.my_company_ids())::uuid[]));

create table core.branch (
  code text not null,
  name_en text not null,
  name_ar text not null,
  is_main boolean not null default false,
  address_line text,
  city text,
  phone text,
  time_zone text not null default 'Asia/Riyadh'
);
select core.add_standard_columns('core.branch', 'core.branch', false, 'id');
create unique index branch_code_key on core.branch (company_id, code);
create unique index branch_one_main on core.branch (company_id) where is_main and active;

create table core.role (
  code text not null,
  name_en text not null,
  name_ar text not null,
  template_code text references core.role_template (code) on delete restrict
);
select core.add_standard_columns('core.role', 'identity.role');
create unique index role_code_key on core.role (company_id, code);
create index role_template_idx on core.role (template_code);

create table core.role_permission (
  role_id uuid not null,
  permission_key text not null references core.permission (key) on delete restrict
);
select core.add_standard_columns('core.role_permission', 'identity.role');
alter table core.role_permission
  add constraint role_permission_role_fk foreign key (company_id, role_id) references core.role (company_id, id) on delete restrict;
create unique index role_permission_key on core.role_permission (company_id, role_id, permission_key);
create index role_permission_permission_idx on core.role_permission (permission_key);

create table core.membership (
  user_id uuid not null references core.app_user (id) on delete restrict,
  status text not null default 'active' check (status in ('active', 'suspended')),
  valid_from date,
  valid_to date,
  default_scope text not null default 'company' check (default_scope in ('company', 'branches', 'own')),
  is_default_company boolean not null default false
);
select core.add_standard_columns('core.membership', 'identity.membership', false, null, 'user_id');
create unique index membership_user_company_key on core.membership (company_id, user_id);
create index membership_user_idx on core.membership (user_id);
-- A user reads their own memberships whatever their roles (the shell lists them).
create policy membership_self_read on core.membership for select to authenticated
  using (user_id = (select auth.uid()) and company_id = any ((select core.my_company_ids())::uuid[]));

create table core.membership_role (
  membership_id uuid not null,
  role_id uuid not null
);
select core.add_standard_columns('core.membership_role', 'identity.membership');
alter table core.membership_role
  add constraint membership_role_membership_fk foreign key (company_id, membership_id) references core.membership (company_id, id) on delete restrict,
  add constraint membership_role_role_fk foreign key (company_id, role_id) references core.role (company_id, id) on delete restrict;
create unique index membership_role_key on core.membership_role (company_id, membership_id, role_id);
create index membership_role_role_idx on core.membership_role (company_id, role_id);

create table core.membership_scope (
  membership_id uuid not null,
  entity text,
  kind text not null check (kind in ('company', 'branches', 'own')),
  branch_ids uuid[] not null default '{}'
);
select core.add_standard_columns('core.membership_scope', 'identity.membership');
alter table core.membership_scope
  add constraint membership_scope_membership_fk foreign key (company_id, membership_id) references core.membership (company_id, id) on delete restrict;
create unique index membership_scope_key on core.membership_scope (company_id, membership_id, coalesce(entity, ''));

create table core.config_entry (
  key text not null,
  value jsonb not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  approved_by uuid,
  approved_at timestamptz,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('core.config_entry', 'core.config');
alter table core.config_entry
  add constraint config_entry_no_overlap exclude using gist (
    company_id with =, key with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- ---------------------------------------------------------------------------------------------------------------
-- Command plumbing (conventions §11, audit §4.1). Application roles write the audit tables only through these.
create or replace function audit.begin_command(
  p_company uuid, p_command text, p_channel text default 'web', p_request_id text default null,
  p_idempotency_key text default null, p_payload_hash text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_id uuid := gen_random_uuid();
begin
  if auth.uid() is null or p_company is null or not (p_company = any (core.my_company_ids())) then
    raise exception 'No access to this company' using errcode = '42501';
  end if;
  insert into audit.command_log (id, company_id, command, user_id, channel, request_id, idempotency_key, payload_hash)
  values (v_id, p_company, p_command, auth.uid(), p_channel, p_request_id, p_idempotency_key, p_payload_hash);
  perform set_config('audit.command_id', v_id::text, true);
  perform set_config('app.company_id', p_company::text, true);
  return v_id;
end;
$$;

create or replace function audit.finish_command(p_id uuid, p_result text default 'done', p_reason text default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update audit.command_log
  set result = p_result, reason = p_reason,
      duration_ms = (extract(epoch from clock_timestamp() - started_at) * 1000)::integer
  where id = p_id and started_at > now() - interval '1 day' and result = 'running' and user_id is not distinct from auth.uid();
  perform set_config('audit.command_id', '', true);
end;
$$;

-- A command that failed leaves its own entry: the transaction that tried it rolled back, this one records why.
create or replace function audit.record_rejection(
  p_company uuid, p_command text, p_result text, p_reason text, p_channel text default 'web',
  p_request_id text default null, p_idempotency_key text default null, p_payload_hash text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_id uuid := gen_random_uuid();
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  insert into audit.command_log (id, company_id, command, user_id, channel, request_id, idempotency_key, payload_hash,
                                 result, reason, duration_ms)
  values (v_id, case when p_company = any (core.my_company_ids()) then p_company end, p_command, auth.uid(), p_channel,
          p_request_id, p_idempotency_key, p_payload_hash,
          case when p_result in ('rejected', 'failed') then p_result else 'rejected' end, p_reason, 0);
  return v_id;
end;
$$;

-- The first result of each key is stored; a retry gets it back. Returns null for a new key.
create or replace function audit.claim_idempotency(p_company uuid, p_key text, p_command text, p_command_log_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_row audit.idempotency;
begin
  insert into audit.idempotency (company_id, user_id, idempotency_key, command, command_log_id)
  values (p_company, auth.uid(), p_key, p_command, p_command_log_id)
  on conflict do nothing;
  if found then
    return null;
  end if;
  select * into v_row from audit.idempotency
  where company_id = p_company and user_id = auth.uid() and idempotency_key = p_key;
  if v_row.command <> p_command then
    raise exception 'The idempotency key was already used for another command' using errcode = '22023';
  end if;
  return jsonb_build_object('command', v_row.command, 'command_log_id', v_row.command_log_id,
                            'response', coalesce(v_row.response, 'null'::jsonb));
end;
$$;

create or replace function audit.complete_idempotency(p_company uuid, p_key text, p_response jsonb)
returns void language sql security definer set search_path = '' as $$
  update audit.idempotency set response = coalesce(p_response, 'null'::jsonb)
  where company_id = p_company and user_id = auth.uid() and idempotency_key = p_key and response is null
$$;

-- One-time result update on idempotency rows, besides the command log's running → result move.
create or replace function audit.tg_append_only()
returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'DELETE' then
    raise exception 'Audit rows are never deleted' using errcode = '42501';
  end if;
  if tg_table_name like 'command_log%' then
    if old.result = 'running' and new.result <> 'running'
       and (new.id, new.company_id, new.command, new.user_id, new.started_at, new.idempotency_key, new.payload_hash)
           is not distinct from
           (old.id, old.company_id, old.command, old.user_id, old.started_at, old.idempotency_key, old.payload_hash) then
      return new;
    end if;
  elsif tg_table_name = 'idempotency' then
    if old.response is null
       and (new.company_id, new.user_id, new.idempotency_key, new.command, new.command_log_id, new.created_at)
           is not distinct from
           (old.company_id, old.user_id, old.idempotency_key, old.command, old.command_log_id, old.created_at) then
      return new;
    end if;
  end if;
  raise exception 'Audit rows are never changed' using errcode = '42501';
end;
$$;

create or replace function core.log_access(
  p_kind text, p_company uuid default null, p_entity text default null, p_record_id uuid default null,
  p_detail jsonb default '{}'::jsonb, p_ip text default null, p_user_agent text default null)
returns void language sql security definer set search_path = '' as $$
  insert into audit.access_log (company_id, user_id, kind, entity, record_id, detail, ip, user_agent)
  values (case when p_company = any (core.my_company_ids()) then p_company end, auth.uid(), p_kind, p_entity,
          p_record_id, coalesce(p_detail, '{}'::jsonb), p_ip, p_user_agent)
$$;

create or replace function core.emit_event(p_company uuid, p_event text, p_payload jsonb default '{}'::jsonb)
returns void language sql security definer set search_path = '' as $$
  insert into core.event_outbox (company_id, event, payload, command_log_id)
  values (p_company, p_event, coalesce(p_payload, '{}'::jsonb), nullif(current_setting('audit.command_id', true), '')::uuid)
$$;

-- Dated configuration lookup (§10): the company's entry valid on the date, else the global default.
create or replace function core.config_value(p_key text, p_company uuid default null, p_on date default null)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select e.value from core.config_entry e
      where e.company_id = p_company and e.key = p_key and e.active and e.approved_at is not null
        and e.valid_from <= coalesce(p_on, core.business_date())
        and (e.valid_to is null or e.valid_to >= coalesce(p_on, core.business_date()))
      limit 1),
    (select d.value from core.config_default d
      where d.key = p_key
        and d.valid_from <= coalesce(p_on, core.business_date())
        and (d.valid_to is null or d.valid_to >= coalesce(p_on, core.business_date()))
      limit 1))
$$;

-- ---------------------------------------------------------------------------------------------------------------
-- Users from auth.users, and administration helpers (server-side scripts only: service_role).
create or replace function core.tg_new_auth_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into core.app_user (id, kind, display_name_en, display_name_ar, email, language, source)
  values (
    new.id,
    coalesce(new.raw_app_meta_data ->> 'kind', 'staff'),
    coalesce(new.raw_user_meta_data ->> 'display_name_en', ''),
    coalesce(new.raw_user_meta_data ->> 'display_name_ar', ''),
    new.email,
    coalesce(new.raw_user_meta_data ->> 'language', 'ar'),
    coalesce(new.raw_app_meta_data ->> 'source', 'manual'));
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function core.tg_new_auth_user();

create or replace function core.copy_role_template(p_company uuid, p_template text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_role uuid;
  v_tpl core.role_template;
begin
  select * into v_tpl from core.role_template where code = p_template;
  if not found then
    raise exception 'Unknown role template %', p_template;
  end if;
  insert into core.role (company_id, code, name_en, name_ar, template_code)
  values (p_company, v_tpl.code, v_tpl.name_en, v_tpl.name_ar, v_tpl.code)
  on conflict (company_id, code) do update set updated_at = now()
  returning id into v_role;
  insert into core.role_permission (company_id, role_id, permission_key)
  select p_company, v_role, tp.permission_key from core.role_template_permission tp where tp.template_code = p_template
  on conflict (company_id, role_id, permission_key) do nothing;
  return v_role;
end;
$$;

create or replace function core.admin_grant_membership(
  p_user uuid, p_company uuid, p_role_codes text[], p_default boolean default false)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_membership uuid;
  v_code text;
  v_role uuid;
begin
  insert into core.membership (company_id, user_id, is_default_company, source)
  values (p_company, p_user, p_default, 'script')
  on conflict (company_id, user_id) do update set status = 'active', active = true, is_default_company = excluded.is_default_company
  returning id into v_membership;
  foreach v_code in array p_role_codes loop
    select id into v_role from core.role where company_id = p_company and code = v_code;
    if v_role is null then
      raise exception 'Company % has no role %', p_company, v_code;
    end if;
    insert into core.membership_role (company_id, membership_id, role_id)
    values (p_company, v_membership, v_role)
    on conflict (company_id, membership_id, role_id) do update set active = true;
  end loop;
  return v_membership;
end;
$$;

-- ---------------------------------------------------------------------------------------------------------------
-- Sign-in hooks (security-and-roles.md §4.1): count failures, lock, and write the access log.
create or replace function core.hook_password_verification_attempt(event jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := (event ->> 'user_id')::uuid;
  v_valid boolean := coalesce((event ->> 'valid')::boolean, false);
  v_limit integer := coalesce((core.config_value('sign_in.failed_attempt_limit') #>> '{}')::integer, 5);
  v_minutes integer := coalesce((core.config_value('sign_in.lockout_minutes') #>> '{}')::integer, 15);
  v_state core.sign_in_state;
begin
  insert into core.sign_in_state (user_id) values (v_user) on conflict do nothing;
  select * into v_state from core.sign_in_state where user_id = v_user for update;

  if v_state.locked_until is not null and v_state.locked_until > now() then
    insert into audit.access_log (user_id, kind, detail)
    values (v_user, 'sign_in_locked', jsonb_build_object('locked_until', v_state.locked_until));
    return jsonb_build_object('decision', 'reject', 'message', 'The account is locked. Try again later.');
  end if;

  if v_valid then
    update core.sign_in_state set failed_count = 0, locked_until = null where user_id = v_user;
    insert into audit.access_log (user_id, kind) values (v_user, 'sign_in');
    return jsonb_build_object('decision', 'continue');
  end if;

  update core.sign_in_state
  set failed_count = v_state.failed_count + 1, last_failed_at = now(),
      locked_until = case when v_state.failed_count + 1 >= v_limit then now() + make_interval(mins => v_minutes) end
  where user_id = v_user;
  insert into audit.access_log (user_id, kind, detail)
  values (v_user, 'sign_in_failed', jsonb_build_object('failed_count', v_state.failed_count + 1));
  if v_state.failed_count + 1 >= v_limit then
    insert into audit.access_log (user_id, kind, detail)
    values (v_user, 'sign_in_locked', jsonb_build_object('minutes', v_minutes));
    perform core.emit_event(null, 'identity.sign_in.locked', jsonb_build_object('user_id', v_user));
  end if;
  return jsonb_build_object('decision', 'continue');
end;
$$;

create or replace function core.hook_mfa_verification_attempt(event jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := (event ->> 'user_id')::uuid;
  v_valid boolean := coalesce((event ->> 'valid')::boolean, false);
  v_state core.sign_in_state;
begin
  select * into v_state from core.sign_in_state where user_id = v_user;
  if v_state.locked_until is not null and v_state.locked_until > now() then
    return jsonb_build_object('decision', 'reject', 'message', 'The account is locked. Try again later.');
  end if;
  insert into audit.access_log (user_id, kind, detail)
  values (v_user, 'two_factor', jsonb_build_object('valid', v_valid, 'factor_type', event ->> 'factor_type'));
  return jsonb_build_object('decision', 'continue');
end;
$$;

grant execute on function core.hook_password_verification_attempt(jsonb) to supabase_auth_admin;
grant execute on function core.hook_mfa_verification_attempt(jsonb) to supabase_auth_admin;
grant usage on schema core, audit to supabase_auth_admin;

-- ---------------------------------------------------------------------------------------------------------------
-- User and audit read policies.
create or replace function core.user_in_company(p_user uuid, p_company uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from core.membership m where m.user_id = p_user and m.company_id = p_company and m.active)
$$;

create policy app_user_read on core.app_user for select to authenticated using (
  id = (select auth.uid())
  or (core.has_permission(core.current_company_id(), 'identity.membership.view')
      and core.user_in_company(id, core.current_company_id())));
grant select on core.app_user to authenticated, service_role;
grant update on core.app_user to service_role;

create policy audit_read on audit.command_log for select to authenticated using (
  company_id = (select core.current_company_id()) and (select core.has_permission(core.current_company_id(), 'audit.log.view')));
create policy audit_read on audit.change for select to authenticated using (
  company_id = (select core.current_company_id()) and (select core.has_permission(core.current_company_id(), 'audit.log.view')));
create policy audit_read on audit.access_log for select to authenticated using (
  company_id = (select core.current_company_id()) and (select core.has_permission(core.current_company_id(), 'audit.log.view')));

-- Execute rights: the security functions are callable by signed-in users (RLS policies need them); the
-- administration helpers only by the service role.
grant execute on function
  core.my_company_ids(), core.current_company_id(), core.has_permission(uuid, text), core.scope_for(uuid, text),
  core.scope_allows(core.row_scope, uuid, uuid), core.in_row_scope(uuid, text, uuid, uuid), core.in_command(),
  core.user_in_company(uuid, uuid), core.config_value(text, uuid, date), core.log_access(text, uuid, text, uuid, jsonb, text, text),
  audit.begin_command(uuid, text, text, text, text, text), audit.finish_command(uuid, text, text),
  audit.record_rejection(uuid, text, text, text, text, text, text, text),
  audit.claim_idempotency(uuid, text, text, uuid), audit.complete_idempotency(uuid, text, jsonb),
  core.emit_event(uuid, text, jsonb)
  to authenticated, service_role;
grant execute on function core.copy_role_template(uuid, text), core.admin_grant_membership(uuid, uuid, text[], boolean)
  to service_role;

commit;
