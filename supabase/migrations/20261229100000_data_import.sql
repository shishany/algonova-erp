-- Phase 02 engine gap #12 · data import and migration, first slice (data-import.md §4.4, §4.7, §4.10, §5, §6 rules 8–10;
-- ADR-0014). Staging with 90-day retention, import links for the unchanged-row skip, opening-entry records and the purge job.
-- Forward-only.
begin;

create schema if not exists integration;
grant usage on schema integration to authenticated, service_role;
alter default privileges in schema integration revoke all on tables from anon, authenticated, public;
alter default privileges in schema integration revoke execute on functions from public;
comment on schema integration is 'Integration: data import, migration, API gateway (data-import.md, api-and-webhooks.md).';

-- Dated configuration with a source (rule 10): row limit and retention are never constants in code.
create table integration.config_value (
  key text not null,
  valid_from date not null,
  value_int integer,
  value_text text,
  source_ref text not null,
  primary key (key, valid_from)
);
comment on table integration.config_value is 'global: dated integration configuration; every value names its source';
alter table integration.config_value enable row level security;
create policy config_value_read on integration.config_value for select to authenticated using (true);
revoke all on integration.config_value from anon, authenticated, public;
grant select on integration.config_value to authenticated, service_role;

insert into integration.config_value (key, valid_from, value_int, source_ref) values
  ('import.retention_days', '2026-12-01', 90, 'ADR-0014 decision 4 (data-import.md §6 rule 8)'),
  ('import.row_limit', '2026-12-01', 20000, 'data-import.md §4.3 rule 6 (default row limit per job)');

create or replace function integration.config_int(p_key text, p_on date)
returns integer language sql stable set search_path = '' as $$
  select value_int from integration.config_value
   where key = p_key and valid_from <= p_on order by valid_from desc limit 1
$$;
grant execute on function integration.config_int(text, date) to authenticated, service_role;

-- One import job: a file of one entity, its counts and its retention date.
create table integration.import_job (
  entity text not null,
  mode text not null default 'create_or_update' check (mode in ('create_only', 'update_only', 'create_or_update')),
  status text not null default 'staged' check (status in
    ('uploaded', 'staged', 'validated', 'dry_run_done', 'importing', 'completed', 'partly_applied', 'failed', 'cancelled')),
  src_system text not null default 'file',
  file_name text not null,
  file_hash text not null,
  template_version text not null,
  row_count integer not null default 0,
  counts jsonb not null default '{}'::jsonb,
  assumptions jsonb not null default '{}'::jsonb,
  completed_at timestamptz,
  purge_after date,
  purged_at timestamptz
);
select core.add_standard_columns('integration.import_job', 'integration.import_job');
create index import_job_status_idx on integration.import_job (company_id, status);
create index import_job_purge_idx on integration.import_job (purge_after) where purged_at is null;

-- The raw file. Held in the database until the storage adapter exists; emptied by the purge job.
create table integration.import_file (
  job_id uuid not null,
  content text,
  purged_at timestamptz
);
select core.add_standard_columns('integration.import_file', 'integration.import_job');
select core.add_link('integration.import_file', 'job_id', 'integration.import_job');
create unique index import_file_job on integration.import_file (company_id, job_id);

create table integration.import_row (
  job_id uuid not null,
  row_no integer not null,
  raw jsonb,
  normalised jsonb,
  status text not null default 'staged' check (status in
    ('staged', 'valid', 'rejected', 'dry_run_ok', 'applied', 'skipped_unchanged')),
  row_hash text,
  record_id uuid,
  outcome text check (outcome in ('created', 'updated'))
);
select core.add_standard_columns('integration.import_row', 'integration.import_job');
select core.add_link('integration.import_row', 'job_id', 'integration.import_job');
create unique index import_row_key on integration.import_row (company_id, job_id, row_no);

create table integration.import_error (
  job_id uuid not null,
  row_no integer not null,
  field text,
  code text not null,
  message_en text not null,
  message_ar text not null,
  severity text not null check (severity in ('error', 'warning', 'assumption')),
  category text,
  original_value text
);
select core.add_standard_columns('integration.import_error', 'integration.import_job');
select core.add_link('integration.import_error', 'job_id', 'integration.import_job');
create index import_error_row_idx on integration.import_error (company_id, job_id, row_no);

-- Which job and row made a record, with the hash of the row: the key to the unchanged-row skip (§4.7 rule 4).
-- The standard `source` and `external_id` columns stay for the record's own origin; the link has its own pair.
create table integration.import_link (
  entity text not null,
  src_system text not null,
  src_key text not null,
  record_id uuid not null,
  last_job_id uuid not null,
  last_row_no integer not null,
  row_hash text not null
);
select core.add_standard_columns('integration.import_link', 'integration.import_job');
create unique index import_link_key on integration.import_link (company_id, entity, src_system, src_key);
select core.add_link('integration.import_link', 'last_job_id', 'integration.import_job');

-- Opening entries (§4.10): one per company, cut-over date and currency; the unique key makes a repeat load a no-op.
create table integration.opening_entry (
  entry_date date not null,
  currency char(3) not null references core.currency (code),
  entry_id uuid not null,
  line_count integer not null check (line_count >= 2),
  total_debit numeric(19, 4) not null,
  job_label text
);
select core.add_standard_columns('integration.opening_entry', 'integration.import_job');
create unique index opening_entry_key on integration.opening_entry (company_id, entry_date, currency);
create index opening_entry_currency_idx on integration.opening_entry (currency);
select core.add_link('integration.opening_entry', 'entry_id', 'ledger.entry');

-- The purge job (§6 rule 8): raw files, staged values and the original value in error rows go; counts, links and the
-- report totals stay. Run by the worker as the service role, daily; `p_on` makes it testable with a short period.
create or replace function integration.purge_expired(p_on date default core.business_date())
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_jobs uuid[];
begin
  select coalesce(array_agg(id), '{}') into v_jobs
    from integration.import_job where purged_at is null and purge_after is not null and purge_after <= p_on;
  if cardinality(v_jobs) = 0 then return 0; end if;
  update integration.import_file set content = null, purged_at = now() where job_id = any (v_jobs) and purged_at is null;
  update integration.import_row set raw = null, normalised = null where job_id = any (v_jobs);
  update integration.import_error set original_value = null where job_id = any (v_jobs) and original_value is not null;
  update integration.import_job set purged_at = now() where id = any (v_jobs);
  return cardinality(v_jobs);
end $$;
revoke all on function integration.purge_expired(date) from public, anon, authenticated;
grant execute on function integration.purge_expired(date) to service_role;

-- Permissions (same list as core/identity/src/permissions.ts).
insert into core.permission (key, module, object, action, name_en, name_ar)
select 'integration.import_job.' || a.action, 'integration', 'import_job', a.action,
       a.name_en || ' data import jobs', a.name_ar || ' مهام استيراد البيانات'
from (values ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')) as a (action, name_en, name_ar);
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('masterdata.party.import', 'masterdata', 'party', 'import', 'Import parties', 'استيراد الأطراف'),
  ('masterdata.product.import', 'masterdata', 'product', 'import', 'Import products and services', 'استيراد المنتجات والخدمات'),
  ('integration.opening.load', 'integration', 'opening', 'load', 'Load opening balances', 'تحميل الأرصدة الافتتاحية');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module = 'integration' or key in ('masterdata.party.import', 'masterdata.product.import')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'master_data_steward', key from core.permission
   where key in ('masterdata.party.import', 'masterdata.product.import', 'integration.import_job.view', 'integration.import_job.create', 'integration.import_job.edit')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where module = 'integration' and action = 'view' on conflict do nothing;

-- Companies that already exist hold their own copy of each role: give those roles the new permissions of their template.
insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'integration.%' or tp.permission_key in ('masterdata.party.import', 'masterdata.product.import')
  on conflict do nothing;

commit;
