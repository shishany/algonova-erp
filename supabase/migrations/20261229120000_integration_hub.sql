-- Phase 02 engine gap #15 · integration hub, first slice (integration-hub.md §4.1 to §4.3, §4.8, §5, §6; ADR-0014).
-- Connections that start in simulator mode, the owner's provider approval as data, credential references with expiry, the run
-- log. No outside call is made by anything here. Forward-only.
begin;

create schema if not exists integration;
grant usage on schema integration to authenticated, service_role;
alter default privileges in schema integration revoke all on tables from anon, authenticated, public;
alter default privileges in schema integration revoke execute on functions from public;

-- The owner's approval to use a provider that costs money or needs an outside contract (§4.2 rule 3): data, not a code comment.
create table integration.provider_approval (
  connector_key text not null check (connector_key ~ '^[a-z][a-z0-9_.]{1,60}$'),
  approved_by_name text not null,
  approved_on date not null,
  decision_ref text not null,
  budget_line text not null,
  expires_on date,
  note text,
  check (expires_on is null or expires_on > approved_on)
);
select core.add_standard_columns('integration.provider_approval', 'integration.provider_approval');
create index provider_approval_connector_idx on integration.provider_approval (company_id, connector_key, approved_on desc);

create table integration.connection (
  connector_key text not null check (connector_key ~ '^[a-z][a-z0-9_.]{1,60}$'),
  name text not null,
  mode text not null default 'simulator' check (mode in ('simulator', 'sandbox', 'live')),
  status text not null default 'draft' check (status in
    ('draft', 'active', 'paused', 'failing', 'stale', 'needs_sign_in', 'expiring')),
  expected_interval_minutes integer check (expected_interval_minutes is null or expected_interval_minutes between 1 and 525600),
  settings jsonb not null default '{}'::jsonb,
  last_success_at timestamptz,
  last_failure_at timestamptz,
  went_live_by uuid,
  second_approver_id uuid
);
select core.add_standard_columns('integration.connection', 'integration.connection');
create unique index connection_name on integration.connection (company_id, name);

-- Only a reference to the secret and its expiry are kept; the value goes to the secrets store when typed and is never read back.
create table integration.credential (
  connection_id uuid not null,
  kind text not null check (kind in ('key', 'token_pair', 'username_password', 'client_certificate', 'signing_key', 'file_transfer_key')),
  secret_ref text not null check (length(secret_ref) between 3 and 200 and secret_ref !~ '\s'),
  expires_on date,
  slot smallint not null default 1 check (slot in (1, 2)),
  rotated_at timestamptz,
  authorised_by uuid
);
select core.add_standard_columns('integration.credential', 'integration.connection');
select core.add_link('integration.credential', 'connection_id', 'integration.connection');
create unique index credential_slot on integration.credential (company_id, connection_id, slot) where active;

-- One row per run (§5). A second run of one connection never overlaps the first: it is logged as skipped.
create table integration.connection_run (
  connection_id uuid not null,
  kind text not null check (kind in ('test', 'pull', 'push', 'receive', 'full_sync')),
  mode text not null check (mode in ('simulator', 'sandbox', 'live')),
  status text not null check (status in ('running', 'ok', 'failed', 'skipped')),
  counts jsonb not null default '{}'::jsonb,
  duration_ms integer not null default 0,
  error_kind text,
  error_message text,
  started_at timestamptz not null default now(),
  finished_at timestamptz
);
select core.add_standard_columns('integration.connection_run', 'integration.connection');
select core.add_link('integration.connection_run', 'connection_id', 'integration.connection');
create index connection_run_started_idx on integration.connection_run (company_id, connection_id, started_at desc);
create unique index connection_run_one_running on integration.connection_run (company_id, connection_id) where status = 'running';

insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action, a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('integration', 'connection', 'connections', 'الاتصالات'),
  ('integration', 'provider_approval', 'provider approvals', 'موافقات المزودين')
) as o (module, object, name_en, name_ar)
cross join (values ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')) as a (action, name_en, name_ar);
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('integration.connection.go_live', 'integration', 'connection', 'go_live', 'Set a connection live', 'تشغيل الاتصال الفعلي'),
  ('integration.connection.approve_live', 'integration', 'connection', 'approve_live', 'Second approval to set a connection live', 'الموافقة الثانية على التشغيل الفعلي');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission
   where key like 'integration.connection.%' or key like 'integration.provider_approval.%' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission
   where action = 'view' and (key like 'integration.connection.%' or key like 'integration.provider_approval.%') on conflict do nothing;

insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'integration.connection.%' or tp.permission_key like 'integration.provider_approval.%'
  on conflict do nothing;

commit;
