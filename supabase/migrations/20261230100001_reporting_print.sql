-- Phase 02 · report and print service, first slice (report-designer.md §4.4, §4.5, §5; ADR-0014 decision 5a).
-- Forward-only and additive: a new `reporting` schema with three company tables (stored files, document snapshots, the
-- print log), their permissions, and the dated configuration the render service reads (digits, Hijri display, the unit
-- and subunit names for amount in words). Applied locally only; never run against a hosted database (ADR-0001).
-- Originals are stored in the database: the local stack runs without the storage service (`db:start` leaves it out), and the
-- same references (`pdf_file_id`) can point to Algonova's own file store when the host is chosen.
begin;

create schema if not exists reporting;
grant usage on schema reporting to authenticated, service_role;
alter default privileges in schema reporting revoke all on tables from anon, authenticated, public;
alter default privileges in schema reporting revoke execute on functions from public;
comment on schema reporting is 'Report and print service: stored PDFs, snapshots of legal documents as printed, the print log (report-designer.md).';

-- A stored PDF. Immutable; the retention of copies and drafts (30 days) is a later job (§6 rule 10).
create table reporting.stored_file (
  name text not null,
  mime text not null check (mime = 'application/pdf'),
  size_bytes integer not null check (size_bytes > 0 and size_bytes <= 20000000),
  sha256 text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  content bytea not null
);
select core.add_standard_columns('reporting.stored_file', 'reporting.stored_file');

-- The data contract as printed, created at the first print of a posted legal document (§4.5 step 1). Immutable.
create table reporting.document_snapshot (
  document_type text not null,
  record_id uuid not null,
  contract_version integer not null check (contract_version > 0),
  data jsonb not null,
  data_hash text not null check (data_hash ~ '^[0-9a-f]{64}$'),
  pdf_file_id uuid not null,
  template_key text not null,
  template_version integer not null check (template_version > 0),
  font_bundle text not null
);
select core.add_standard_columns('reporting.document_snapshot', 'reporting.snapshot');
create unique index document_snapshot_record on reporting.document_snapshot (company_id, document_type, record_id);
select core.add_link('reporting.document_snapshot', 'pdf_file_id', 'reporting.stored_file');

-- One row per print. Copy 0 is the original; a draft has no copy number. Append-only.
create table reporting.print_log (
  document_type text not null,
  record_id uuid not null,
  document_number text,
  snapshot_id uuid,
  copy_number integer check (copy_number is null or copy_number >= 0),
  draft boolean not null default false,
  language text not null check (language in ('en', 'ar', 'both')),
  template_key text not null,
  template_version integer not null check (template_version > 0),
  font_bundle text not null,
  render_ms integer not null check (render_ms >= 0),
  pdf_file_id uuid not null,
  command_log_id uuid,
  check (not draft or copy_number is null)
);
select core.add_standard_columns('reporting.print_log', 'reporting.print_log');
create unique index print_log_copy on reporting.print_log (company_id, document_type, record_id, copy_number) where copy_number is not null;
create index print_log_record on reporting.print_log (company_id, document_type, record_id, created_at);
select core.add_link('reporting.print_log', 'snapshot_id', 'reporting.document_snapshot');
select core.add_link('reporting.print_log', 'pdf_file_id', 'reporting.stored_file');

-- Nothing here is ever edited or deleted; deactivation is not offered either (a stored original stays with its document).
create or replace function reporting.tg_immutable() returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception '% is immutable', tg_table_name using errcode = '42501';
end $$;
create trigger stored_file_immutable before update or delete on reporting.stored_file for each row execute function reporting.tg_immutable();
create trigger snapshot_immutable before update or delete on reporting.document_snapshot for each row execute function reporting.tg_immutable();
create trigger print_log_immutable before update or delete on reporting.print_log for each row execute function reporting.tg_immutable();
revoke update on reporting.stored_file, reporting.document_snapshot, reporting.print_log from authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration (global defaults; a company may override with its own approved entry).
insert into core.config_default (key, value, valid_from, source_ref) values
  ('reporting.digit_setting', '"western"', date '2026-01-01',
   'report-designer.md §4.4 step 3: Western digits by default for business documents; "arabic_indic" is available'),
  ('reporting.show_hijri', 'false', date '2026-01-01',
   'report-designer.md §4.4 step 5: the Hijri date is shown beside the Gregorian one only when chosen'),
  ('reporting.currency_words.SAR', '{"decimals":2,"unit":{"en":["Saudi riyal","Saudi riyals"],"ar":{"singular":"ريال سعودي","dual":"ريالان سعوديان","plural":"ريالات سعودية","accusative":"ريالاً سعودياً","feminine":false}},"sub":{"en":["halala","halalas"],"ar":{"singular":"هللة","dual":"هللتان","plural":"هللات","accusative":"هللة","feminine":true}}}', date '2026-01-01',
   'ISO 4217 minor unit 2 (SAR); unit names as printed by Saudi banks; Arabic forms to be confirmed by a language reviewer'),
  ('reporting.currency_words.JOD', '{"decimals":3,"unit":{"en":["Jordanian dinar","Jordanian dinars"],"ar":{"singular":"دينار أردني","dual":"ديناران أردنيان","plural":"دنانير أردنية","accusative":"ديناراً أردنياً","feminine":false}},"sub":{"en":["fils","fils"],"ar":{"singular":"فلس","dual":"فلسان","plural":"فلوس","accusative":"فلساً","feminine":false}}}', date '2026-01-01',
   'ISO 4217 minor unit 3 (JOD), 1000 fils to the dinar; Arabic forms to be confirmed by a language reviewer'),
  ('reporting.currency_words.OMR', '{"decimals":3,"unit":{"en":["Omani rial","Omani rials"],"ar":{"singular":"ريال عماني","dual":"ريالان عمانيان","plural":"ريالات عمانية","accusative":"ريالاً عمانياً","feminine":false}},"sub":{"en":["baisa","baisa"],"ar":{"singular":"بيسة","dual":"بيستان","plural":"بيسات","accusative":"بيسة","feminine":true}}}', date '2026-01-01',
   'ISO 4217 minor unit 3 (OMR), 1000 baisa to the rial; Arabic forms to be confirmed by a language reviewer');

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('reporting', 'stored_file', 'stored documents', 'المستندات المحفوظة'),
  ('reporting', 'snapshot', 'document snapshots', 'لقطات المستندات'),
  ('reporting', 'print_log', 'the print log', 'سجل الطباعة')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ar.invoice.print', 'ar', 'invoice', 'print', 'Print invoices and credit notes', 'طباعة الفواتير وإشعارات الدائن'),
  ('ar.receipt.print', 'ar', 'receipt', 'print', 'Print receipts', 'طباعة سندات القبض'),
  ('ar.statement.print', 'ar', 'statement', 'print', 'Print statements of account', 'طباعة كشوف الحساب');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module = 'reporting' or key in ('ar.invoice.print', 'ar.receipt.print', 'ar.statement.print')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where module = 'reporting' and action = 'view' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from (values ('accountant'), ('finance_manager')) t (code)
  cross join core.permission p
  where (p.module = 'reporting' and p.action in ('view', 'create')) or p.key in ('ar.invoice.print', 'ar.receipt.print', 'ar.statement.print')
  on conflict do nothing;

-- Roles that already exist in a company copied their template earlier; give them the new template permissions too.
insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'reporting.%' or tp.permission_key in ('ar.invoice.print', 'ar.receipt.print', 'ar.statement.print')
  on conflict (company_id, role_id, permission_key) do nothing;

commit;
