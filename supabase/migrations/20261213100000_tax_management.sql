-- Phase 05 · tax management (tax-management.md §3–§5): filing profile, return periods, the tax register, return boxes,
-- adjustments and the recovery factor. Payments to the authority and withholding come with payables. Forward-only.
begin;

-- Return boxes: dated configuration with a source (rule 6). A box totals the register rows of its codes and direction.
create table tax.box_definition (
  id uuid primary key default gen_random_uuid(),
  country char(2) not null,
  number integer not null,
  name_en text not null,
  name_ar text not null,
  direction text not null check (direction in ('output', 'input')),
  tax_codes text[] not null,
  valid_from date not null,
  valid_to date,
  form_ref text not null,
  check (valid_to is null or valid_to >= valid_from),
  constraint box_no_overlap exclude using gist (country with =, number with =, daterange(valid_from, valid_to, '[]') with &&)
);
comment on table tax.box_definition is 'global: dated VAT return boxes; to confirm with the tax adviser';
alter table tax.box_definition enable row level security;
create policy box_definition_read on tax.box_definition for select to authenticated using (true);
grant select on tax.box_definition to authenticated, service_role;
insert into tax.box_definition (country, number, name_en, name_ar, direction, tax_codes, valid_from, form_ref)
select 'SA', b.number, b.name_en, b.name_ar, b.direction, b.codes, date '2018-01-01',
       'ZATCA VAT return form; box mapping to confirm with the tax adviser'
from (values
  (1, 'Standard rated sales', 'المبيعات الخاضعة للنسبة الأساسية', 'output', array['sa_vat_standard']),
  (3, 'Zero rated sales (domestic and exports)', 'المبيعات الخاضعة لنسبة الصفر (محلية وصادرات)', 'output', array['sa_vat_zero']),
  (5, 'Exempt sales', 'المبيعات المعفاة', 'output', array['sa_vat_exempt', 'sa_vat_exempt_realestate']),
  (6, 'Sales outside the scope', 'المبيعات خارج النطاق', 'output', array['sa_vat_outside']),
  (7, 'Standard rated purchases', 'المشتريات الخاضعة للنسبة الأساسية', 'input', array['sa_vat_standard']),
  (9, 'Imports subject to reverse charge: recoverable side', 'الاستيرادات الخاضعة للاحتساب العكسي: الضريبة القابلة للخصم', 'input', array['sa_vat_reverse']),
  (10, 'Zero rated purchases', 'المشتريات الخاضعة لنسبة الصفر', 'input', array['sa_vat_zero']),
  (11, 'Exempt purchases', 'المشتريات المعفاة', 'input', array['sa_vat_exempt']),
  (20, 'Reverse charge: tax due', 'الاحتساب العكسي: الضريبة المستحقة', 'output', array['sa_vat_reverse'])
) as b (number, name_en, name_ar, direction, codes);

create table tax.filing_profile (
  frequency text not null check (frequency in ('monthly', 'quarterly')),
  -- The return is due on the last day of this month after the period ends.
  due_months_after integer not null default 1 check (due_months_after between 1 and 6),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('tax.filing_profile', 'tax.filing_profile');
alter table tax.filing_profile add constraint filing_profile_no_overlap
  exclude using gist (company_id with =, daterange(valid_from, valid_to, '[]') with &&);

create table tax.return_period (
  starts_on date not null,
  ends_on date not null,
  due_on date not null,
  status text not null default 'open' check (status in ('open', 'prepared', 'filed')),
  prepared_by uuid,
  prepared_at timestamptz,
  filed_on date,
  filing_ref text,
  net_payable numeric(19, 4),
  settlement_entry_id uuid,
  check (ends_on >= starts_on),
  check (status <> 'filed' or (filed_on is not null and filing_ref is not null))
);
select core.add_standard_columns('tax.return_period', 'tax.return_period');
alter table tax.return_period add constraint return_period_no_overlap
  exclude using gist (company_id with =, daterange(starts_on, ends_on, '[]') with &&);
select core.add_link('tax.return_period', 'settlement_entry_id', 'ledger.entry');

-- The register: one row per taxed document line, append-only. Negative amounts are credit notes.
create table tax.register_row (
  period_id uuid not null,
  source_type text not null,
  source_id uuid not null,
  document_id uuid not null,
  document_number text not null,
  entry_id uuid,
  tax_code text not null references tax.tax_code (key),
  rate numeric(7, 4) not null,
  direction text not null check (direction in ('output', 'input')),
  tax_date date not null,
  party_id uuid,
  currency char(3) not null references core.currency (code),
  base numeric(19, 4) not null,
  tax numeric(19, 4) not null,
  base_company numeric(19, 4) not null,
  tax_company numeric(19, 4) not null,
  -- True when the tax date falls in a period already filed, so the row went to a later one (§3.7).
  late boolean not null default false
);
select core.add_standard_columns('tax.register_row', 'tax.register_row');
create unique index register_row_source on tax.register_row (company_id, source_type, source_id);
select core.add_link('tax.register_row', 'period_id', 'tax.return_period');
select core.add_link('tax.register_row', 'entry_id', 'ledger.entry');
select core.add_link('tax.register_row', 'party_id', 'masterdata.party');
create index register_row_code_idx on tax.register_row (tax_code);
create index register_row_currency_idx on tax.register_row (currency);

-- The box figures as they were at *prepare*; a new prepare deactivates the old ones.
create table tax.return_box_value (
  period_id uuid not null,
  box_number integer not null,
  base numeric(19, 4) not null,
  tax numeric(19, 4) not null,
  adjustment numeric(19, 4) not null default 0,
  rows_count integer not null
);
select core.add_standard_columns('tax.return_box_value', 'tax.return_box_value');
create unique index return_box_value_key on tax.return_box_value (company_id, period_id, box_number) where active;
select core.add_link('tax.return_box_value', 'period_id', 'tax.return_period');
create index return_box_value_period_idx on tax.return_box_value (company_id, period_id);

create table tax.adjustment (
  period_id uuid not null,
  box_number integer not null,
  amount numeric(19, 4) not null check (amount <> 0),
  reason text not null,
  attachment_ref text,
  linked_period_id uuid
);
select core.add_standard_columns('tax.adjustment', 'tax.adjustment');
select core.add_link('tax.adjustment', 'period_id', 'tax.return_period');
select core.add_link('tax.adjustment', 'linked_period_id', 'tax.return_period');

create table tax.recovery_factor (
  period_id uuid not null,
  factor numeric(5, 4) not null check (factor between 0 and 1),
  basis text not null,
  source_ref text not null
);
select core.add_standard_columns('tax.recovery_factor', 'tax.recovery_factor');
create unique index recovery_factor_key on tax.recovery_factor (company_id, period_id) where active;
select core.add_link('tax.recovery_factor', 'period_id', 'tax.return_period');
create index recovery_factor_period_idx on tax.recovery_factor (company_id, period_id);

-- Guards: a filed period is immutable except for the settlement link (once); register rows are never changed; nothing
-- is added to a filed period (§5 rule 7).
create or replace function tax.tg_period_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status = 'filed' and (
       (new.starts_on, new.ends_on, new.due_on, new.status, new.filed_on, new.filing_ref, new.net_payable, new.active, new.company_id)
       is distinct from
       (old.starts_on, old.ends_on, old.due_on, old.status, old.filed_on, old.filing_ref, old.net_payable, old.active, old.company_id)
       or (old.settlement_entry_id is not null and new.settlement_entry_id is distinct from old.settlement_entry_id))
  then raise exception 'A filed return period cannot change; correct it in the next open period' using errcode = '42501'; end if;
  return new;
end $$;
create trigger return_period_guard before update on tax.return_period for each row execute function tax.tg_period_guard();

create or replace function tax.tg_register_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception 'Tax register rows are never edited' using errcode = '42501';
end $$;
create trigger register_guard before update on tax.register_row for each row execute function tax.tg_register_guard();

create or replace function tax.tg_filed_is_closed() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from tax.return_period p where p.company_id = new.company_id and p.id = new.period_id and p.status = 'filed') then
    raise exception 'The return period is filed; use the next open period' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger register_open_period before insert on tax.register_row for each row execute function tax.tg_filed_is_closed();
create trigger box_value_open_period before insert or update on tax.return_box_value for each row execute function tax.tg_filed_is_closed();
create trigger adjustment_open_period before insert or update on tax.adjustment for each row execute function tax.tg_filed_is_closed();
create trigger factor_open_period before insert or update on tax.recovery_factor for each row execute function tax.tg_filed_is_closed();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates; the same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select 'tax.' || o.object || '.' || a.action, 'tax', o.object, a.action, a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('filing_profile', 'VAT filing profiles', 'ملفات تقديم الإقرار'),
  ('return_period', 'VAT return periods', 'فترات الإقرار الضريبي'),
  ('register_row', 'tax register lines', 'سطور سجل الضريبة'),
  ('return_box_value', 'return box figures', 'أرقام خانات الإقرار'),
  ('adjustment', 'tax adjustments', 'التسويات الضريبية'),
  ('recovery_factor', 'recovery factors', 'نسب الاسترداد')
) as o (object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('tax.return_period.prepare', 'tax', 'return_period', 'prepare', 'Prepare the VAT return', 'إعداد الإقرار الضريبي'),
  ('tax.return_period.file', 'tax', 'return_period', 'file', 'Record the VAT return as filed and settle it', 'تسجيل تقديم الإقرار وتسويته');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('tax_accountant', 'Tax accountant', 'محاسب ضرائب', 'Reads the tax register, prepares the return and records adjustments.', 'يقرأ سجل الضريبة ويعد الإقرار ويسجل التسويات.');

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.module = 'tax' and p.object <> 'code' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where module = 'tax' and action = 'view' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission where module = 'tax' and action = 'view' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'tax_accountant', key from core.permission where
    (module = 'tax' and (action = 'view' or object in ('register_row', 'return_box_value', 'adjustment')))
    or key in ('tax.return_period.edit', 'tax.return_period.prepare', 'ar.invoice.view', 'ledger.entry.view', 'ledger.account.view',
               'ledger.posting_rule.view',
               'masterdata.party.view')
  on conflict do nothing;

commit;
