-- Phase 02 engine gap #14 · API gateway, first slice (api-and-webhooks.md §4.1 to §4.3, §4.15, §5, §6; ADR-0014 decisions 1, 2, 4).
-- API clients and keys (hash only), the access log, the training-company flag. Forward-only.
begin;

create schema if not exists integration;
grant usage on schema integration to authenticated, service_role;
alter default privileges in schema integration revoke all on tables from anon, authenticated, public;
alter default privileges in schema integration revoke execute on functions from public;

-- The training company flag (decision 4): test keys reach only such companies, live keys never reach one.
alter table core.company add column if not exists is_training boolean not null default false;
comment on column core.company.is_training is 'A company that is not real: the only kind a test API key (algn_test_) can reach (api-and-webhooks.md §4.15)';

-- A system identity of one company. It runs as an existing user of that company, so the roles of that user decide what it may
-- do; its scope narrows that further (an empty scope means no calls).
create table integration.api_client (
  name text not null,
  kind text not null default 'integration' check (kind in ('integration', 'bulk', 'partner', 'group_read')),
  environment text not null default 'live' check (environment in ('live', 'test')),
  run_as_user_id uuid not null references core.app_user (id) on delete restrict,
  scope jsonb not null default '[]'::jsonb check (jsonb_typeof(scope) = 'array'),
  rate_per_minute integer not null default 60 check (rate_per_minute between 1 and 100000),
  daily_quota integer not null default 10000 check (daily_quota between 1 and 10000000),
  state text not null default 'active' check (state in ('active', 'suspended'))
);
select core.add_standard_columns('integration.api_client', 'integration.api_client');
create unique index api_client_name on integration.api_client (company_id, name);
create index api_client_user_idx on integration.api_client (run_as_user_id);

-- A key: only its visible prefix and a keyed hash are stored; the key itself is shown once and never kept.
create table integration.api_key (
  client_id uuid not null,
  prefix text not null check (prefix ~ '^algn_(live|test)_[a-z0-9]{8}$'),
  key_hash text not null check (key_hash ~ '^[0-9a-f]{64}$'),
  expires_at timestamptz,
  revoked_at timestamptz,
  last_used_at timestamptz,
  last_used_ip text
);
select core.add_standard_columns('integration.api_key', 'integration.api_client');
select core.add_link('integration.api_key', 'client_id', 'integration.api_client');
create unique index api_key_prefix on integration.api_key (prefix);

-- Every call, accepted or refused (§4.1 rule 6). Written by the gate as the service role; read by administrators.
create table integration.api_access_log (
  id uuid primary key default gen_random_uuid(),
  company_id uuid references core.company (id) on delete restrict,
  client_id uuid,
  key_prefix text,
  ip text,
  method text not null,
  path text not null,
  command text,
  status integer not null,
  result text not null,
  duration_ms integer not null default 0,
  request_id text not null,
  logged_at timestamptz not null default now()
);
comment on table integration.api_access_log is 'log: one row per API call; appended by the gate, never changed';
alter table integration.api_access_log enable row level security;
create index api_access_log_company_idx on integration.api_access_log (company_id, logged_at desc);
create policy access_log_read on integration.api_access_log for select to authenticated using (
  company_id = (select core.current_company_id()) and (select core.has_permission(core.current_company_id(), 'integration.api_client.view')));
revoke all on integration.api_access_log from anon, authenticated, public;
grant select on integration.api_access_log to authenticated;
grant select, insert on integration.api_access_log to service_role;

-- The gate has no company yet when a key arrives: it finds the key by prefix, as the service role only.
create or replace function integration.api_key_lookup(p_prefix text)
returns table (key_id uuid, client_id uuid, company_id uuid, key_hash text, expires_at timestamptz, revoked_at timestamptz,
               client_active boolean, client_state text, environment text, scope jsonb, run_as_user_id uuid,
               rate_per_minute integer, daily_quota integer, company_training boolean, company_status text)
language sql stable security definer set search_path = '' as $$
  select k.id, c.id, c.company_id, k.key_hash, k.expires_at, k.revoked_at, (k.active and c.active), c.state, c.environment,
         c.scope, c.run_as_user_id, c.rate_per_minute, c.daily_quota, co.is_training, co.status
    from integration.api_key k
    join integration.api_client c on c.company_id = k.company_id and c.id = k.client_id
    join core.company co on co.id = k.company_id
   where k.prefix = p_prefix
$$;
revoke all on function integration.api_key_lookup(text) from public, anon, authenticated;
grant execute on function integration.api_key_lookup(text) to service_role;

-- Last use is written by the gate, at most about once a minute per key.
create or replace function integration.api_key_touch(p_key uuid, p_ip text)
returns void language sql security definer set search_path = '' as $$
  update integration.api_key set last_used_at = now(), last_used_ip = p_ip
   where id = p_key and (last_used_at is null or last_used_at < now() - interval '1 minute')
$$;
revoke all on function integration.api_key_touch(uuid, text) from public, anon, authenticated;
grant execute on function integration.api_key_touch(uuid, text) to service_role;

insert into core.permission (key, module, object, action, name_en, name_ar)
select 'integration.api_client.' || a.action, 'integration', 'api_client', a.action,
       a.name_en || ' API clients and keys', a.name_ar || ' عملاء الواجهة ومفاتيحها'
from (values ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')) as a (action, name_en, name_ar);

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where key like 'integration.api_client.%' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where key = 'integration.api_client.view' on conflict do nothing;

-- Companies that already exist hold their own copy of each role: give those roles the new permissions of their template.
insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'integration.api_client.%'
  on conflict do nothing;

commit;
