-- Phase 05 · payables, first slice (`ap` schema). payables.md §4–§10. Forward-only.
-- Scope: vendor bills, credit and debit notes, payments, allocation. Deferred to a later part: payment runs and bank
-- files, withholding tax, expense claims, custody and petty cash, corporate cards, the supplier bank-detail second
-- approval, the client re-charge link, and the phase 04 interim-expense handover (see docs/progress/phase-05.md).
begin;

create schema if not exists ap;
grant usage on schema ap to authenticated, service_role;
alter default privileges in schema ap revoke all on tables from anon, authenticated, public;
alter default privileges in schema ap revoke execute on functions from public;
comment on schema ap is 'Payables: vendor bills, credit and debit notes, payments, allocation (payables.md).';

create table ap.bill (
  number text not null,
  supplier_id uuid not null,
  kind text not null default 'bill' check (kind in ('bill', 'credit_note', 'debit_note')),
  original_bill_id uuid,
  supplier_invoice_no text,
  invoice_date date not null,
  due_date date not null,
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text,
  net numeric(19, 4) not null check (net >= 0),
  tax numeric(19, 4) not null check (tax >= 0),
  total numeric(19, 4) not null check (total > 0),
  base_total numeric(19, 4) not null check (base_total > 0),
  status text not null default 'approved' check (status in ('draft', 'approved', 'partly_paid', 'paid', 'written_off', 'cancelled')),
  entry_id uuid,
  memo text,
  check (total = net + tax),
  check (kind = 'bill' or original_bill_id is not null)
);
select core.add_standard_columns('ap.bill', 'ap.bill');
create unique index bill_number on ap.bill (company_id, number);
-- A duplicate check only blocks for now (payables.md §3.1 step 2 and §10 check 1): a dated warn-vs-block setting is
-- deferred to the next part, so today every company gets the stricter of the two.
create unique index bill_supplier_invoice_no on ap.bill (company_id, supplier_id, supplier_invoice_no)
  where supplier_invoice_no is not null and active and status <> 'cancelled';
select core.add_link('ap.bill', 'supplier_id', 'masterdata.party');
select core.add_link('ap.bill', 'original_bill_id', 'ap.bill');
select core.add_link('ap.bill', 'entry_id', 'ledger.entry');
create index bill_currency_idx on ap.bill (currency);
create index bill_due_idx on ap.bill (company_id, due_date);

create table ap.bill_line (
  bill_id uuid not null,
  line_no integer not null,
  description text not null,
  account_id uuid not null,
  quantity numeric(19, 4) not null default 1 check (quantity > 0),
  unit_price numeric(19, 4) not null check (unit_price >= 0),
  discount numeric(19, 4) not null default 0 check (discount >= 0),
  net numeric(19, 4) not null check (net >= 0),
  tax_code text not null references tax.tax_code (key),
  tax_rate numeric(7, 4) not null,
  tax_amount numeric(19, 4) not null check (tax_amount >= 0),
  business_line_id uuid,
  cost_centre_id uuid
);
select core.add_standard_columns('ap.bill_line', 'ap.bill');
create unique index bill_line_no on ap.bill_line (company_id, bill_id, line_no);
select core.add_link('ap.bill_line', 'bill_id', 'ap.bill');
select core.add_link('ap.bill_line', 'account_id', 'ledger.account');
select core.add_link('ap.bill_line', 'business_line_id', 'org.business_line');
select core.add_link('ap.bill_line', 'cost_centre_id', 'org.cost_centre');
create index bill_line_tax_idx on ap.bill_line (tax_code);

create table ap.payment (
  number text not null,
  supplier_id uuid not null,
  payment_date date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text,
  base_amount numeric(19, 4) not null check (base_amount > 0),
  method text not null check (method in ('cash', 'bank_transfer', 'cheque', 'card', 'other')),
  bank_account_id uuid not null,
  reference text,
  status text not null default 'recorded' check (status in ('recorded', 'reversed')),
  entry_id uuid,
  reversal_entry_id uuid
);
select core.add_standard_columns('ap.payment', 'ap.payment');
create unique index payment_number on ap.payment (company_id, number);
select core.add_link('ap.payment', 'supplier_id', 'masterdata.party');
select core.add_link('ap.payment', 'bank_account_id', 'ledger.account');
select core.add_link('ap.payment', 'entry_id', 'ledger.entry');
select core.add_link('ap.payment', 'reversal_entry_id', 'ledger.entry');
create index payment_currency_idx on ap.payment (currency);

create table ap.allocation (
  payment_id uuid not null,
  bill_id uuid not null,
  amount numeric(19, 4) not null check (amount > 0),
  allocated_on date not null,
  entry_id uuid
);
select core.add_standard_columns('ap.allocation', 'ap.allocation');
select core.add_link('ap.allocation', 'payment_id', 'ap.payment');
select core.add_link('ap.allocation', 'bill_id', 'ap.bill');
select core.add_link('ap.allocation', 'entry_id', 'ledger.entry');

-- Fill-once after posting; a mistake is a credit/debit note or a reversal (CLAUDE.md rule 3), exactly as `ar`.
create or replace function ap.tg_bill_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.number, new.supplier_id, new.kind, new.original_bill_id, new.supplier_invoice_no, new.invoice_date, new.due_date,
      new.currency, new.rate_to_base, new.net, new.tax, new.total, new.company_id)
     is distinct from
     (old.number, old.supplier_id, old.kind, old.original_bill_id, old.supplier_invoice_no, old.invoice_date, old.due_date,
      old.currency, old.rate_to_base, old.net, old.tax, old.total, old.company_id)
     or (old.entry_id is not null and (new.entry_id, new.base_total) is distinct from (old.entry_id, old.base_total))
  then
    raise exception 'An approved bill cannot be edited; issue a credit or debit note' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger bill_guard before update on ap.bill for each row execute function ap.tg_bill_guard();

create or replace function ap.tg_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'allocation' then
    if (new.payment_id, new.bill_id, new.amount, new.allocated_on, new.company_id)
       is distinct from (old.payment_id, old.bill_id, old.amount, old.allocated_on, old.company_id) then
      raise exception 'An allocation is never edited; reverse the payment' using errcode = '42501';
    end if;
    return new;
  end if;
  raise exception 'Bill lines are never edited' using errcode = '42501';
end $$;
create trigger bill_line_guard before update on ap.bill_line for each row execute function ap.tg_line_guard();
create trigger allocation_guard before update on ap.allocation for each row execute function ap.tg_line_guard();

create or replace function ap.tg_payment_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.number, new.supplier_id, new.payment_date, new.amount, new.currency, new.rate_to_base, new.base_amount,
      new.bank_account_id, new.company_id)
     is distinct from
     (old.number, old.supplier_id, old.payment_date, old.amount, old.currency, old.rate_to_base, old.base_amount,
      old.bank_account_id, old.company_id)
     or (old.entry_id is not null and new.entry_id is distinct from old.entry_id)
  then raise exception 'A payment is never edited; reverse it' using errcode = '42501'; end if;
  return new;
end $$;
create trigger payment_guard before update on ap.payment for each row execute function ap.tg_payment_guard();

-- Open balance of every bill: total less credit notes and live allocations (payables.md §4, mirrors ar.invoice_open).
create view ap.bill_open with (security_invoker = true) as
select b.company_id, b.id as bill_id, b.number, b.supplier_id, b.currency, b.invoice_date, b.due_date, b.total,
       coalesce((select sum(c.total) from ap.bill c where c.company_id = b.company_id and c.original_bill_id = b.id and c.kind = 'credit_note' and c.status <> 'cancelled'), 0) as credited,
       coalesce((select sum(a.amount) from ap.allocation a where a.company_id = b.company_id and a.bill_id = b.id and a.active), 0) as allocated,
       b.total
         - coalesce((select sum(c.total) from ap.bill c where c.company_id = b.company_id and c.original_bill_id = b.id and c.kind = 'credit_note' and c.status <> 'cancelled'), 0)
         - coalesce((select sum(a.amount) from ap.allocation a where a.company_id = b.company_id and a.bill_id = b.id and a.active), 0) as outstanding
  from ap.bill b where b.kind <> 'credit_note' and b.status <> 'cancelled' and b.active;
grant select on ap.bill_open to authenticated, service_role;

-- Unallocated part of a payment.
create view ap.payment_open with (security_invoker = true) as
select p.company_id, p.id as payment_id, p.number, p.supplier_id, p.currency, p.amount,
       p.amount - coalesce((select sum(a.amount) from ap.allocation a where a.company_id = p.company_id and a.payment_id = p.id and a.active), 0) as unallocated
  from ap.payment p where p.status = 'recorded' and p.active;
grant select on ap.payment_open to authenticated, service_role;

-- Input tax by code and rate: what the VAT return needs (tax-management.md), the purchase side of ar.tax_by_code.
create view ap.tax_by_code with (security_invoker = true) as
select b.company_id, b.invoice_date, b.currency, b.kind, l.tax_code, l.tax_rate,
       sum(l.net) as taxable, sum(l.tax_amount) as tax
  from ap.bill_line l join ap.bill b on b.company_id = l.company_id and b.id = l.bill_id
 where b.status <> 'cancelled'
 group by b.company_id, b.invoice_date, b.currency, b.kind, l.tax_code, l.tax_rate;
grant select on ap.tax_by_code to authenticated, service_role;

-- An allocation never exceeds the payment or the bill's open balance, whatever writes it (mirrors ar.tg_allocation_limits).
create or replace function ap.tg_allocation_limits() returns trigger language plpgsql set search_path = '' as $$
declare v_p numeric; v_open numeric; v_pc char(3); v_bc char(3);
begin
  if not new.active then return null; end if;
  select p.unallocated, p.currency into v_p, v_pc from ap.payment_open p where p.company_id = new.company_id and p.payment_id = new.payment_id;
  select b.outstanding, b.currency into v_open, v_bc from ap.bill_open b where b.company_id = new.company_id and b.bill_id = new.bill_id;
  if v_p is null or v_p < 0 then raise exception 'Allocations exceed the payment' using errcode = '23514'; end if;
  if v_open is null or v_open < 0 then raise exception 'Allocations exceed the bill balance' using errcode = '23514'; end if;
  if v_pc <> v_bc then raise exception 'A payment allocates only to bills in its own currency' using errcode = '23514'; end if;
  return null;
end $$;
create trigger allocation_limits after insert on ap.allocation for each row execute function ap.tg_allocation_limits();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive to those phase-05-permissions already granted (forward-only: that
-- migration is not edited).
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('ap', 'bill', 'vendor bills', 'فواتير الموردين'),
  ('ap', 'payment', 'payments', 'المدفوعات'),
  ('ap', 'allocation', 'payment allocations', 'تخصيص المدفوعات')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ap.payment.reverse', 'ap', 'payment', 'reverse', 'Reverse payments', 'عكس المدفوعات');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('payables_officer', 'Payables officer', 'موظف ذمم دائنة', 'Enters bills and records payments; approval and reversal stay with finance.', 'يدخل الفواتير ويسجل المدفوعات؛ الاعتماد والعكس يبقيان للمدير المالي.');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module = 'ap' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view' and module = 'ap' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission where
    (module = 'ap' and action = 'view')
    or key in ('ap.bill.create', 'ap.bill.edit', 'ap.payment.create', 'ap.payment.edit', 'ap.allocation.create', 'ap.allocation.edit')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where module = 'ap' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'payables_officer', key from core.permission where
    (module = 'ap' and action = 'view')
    or key in ('ap.bill.create', 'ap.bill.edit', 'ap.payment.create', 'ap.payment.edit', 'ap.allocation.create', 'ap.allocation.edit',
               'masterdata.party.view', 'masterdata.product.view', 'org.business_line.view', 'org.cost_centre.view', 'org.project.view')
  on conflict do nothing;

commit;
