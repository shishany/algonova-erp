-- Phase 05 · cash and banks (cash-and-banks.md §3–§5): accounts, statement import and matching, reconciliation,
-- transfers, received cheques and manual forecast items. Issued cheques and payments come with payables; guarantees,
-- deposit slips and cash counts follow. Forward-only.
begin;

create schema if not exists bank;
grant usage on schema bank to authenticated, service_role;
alter default privileges in schema bank revoke all on tables from anon, authenticated, public;
alter default privileges in schema bank revoke execute on functions from public;
comment on schema bank is 'Cash and banks: accounts, statements, matching, reconciliation, transfers, cheques (cash-and-banks.md).';

create table bank.account (
  code text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null check (kind in ('bank', 'cash')),
  currency char(3) not null references core.currency (code),
  ledger_account_id uuid not null,
  custodian_party_id uuid,
  cash_limit numeric(19, 4) check (cash_limit is null or cash_limit >= 0),
  state text not null default 'active' check (state in ('active', 'closed'))
);
select core.add_standard_columns('bank.account', 'bank.account');
create unique index account_code on bank.account (company_id, code);
create unique index account_ledger_key on bank.account (company_id, ledger_account_id);
select core.add_link('bank.account', 'custodian_party_id', 'masterdata.party');
alter table bank.account add constraint account_ledger_fk
  foreign key (company_id, ledger_account_id) references ledger.account (company_id, id) on delete restrict;
create index account_currency_idx on bank.account (currency);

-- Restricted bank details (§5 rule 5): their own right.
create table bank.account_detail (
  account_id uuid not null,
  bank_name text not null,
  branch text,
  iban text,
  account_number text
);
select core.add_standard_columns('bank.account_detail', 'bank.account_detail');
create unique index account_detail_key on bank.account_detail (company_id, account_id);
alter table bank.account_detail add constraint account_detail_account_fk
  foreign key (company_id, account_id) references bank.account (company_id, id) on delete restrict;

-- How a bank's CSV file is read: dated configuration.
create table bank.format_mapping (
  name text not null,
  delimiter text not null default ',' check (length(delimiter) = 1),
  date_column text not null,
  date_format text not null check (date_format in ('ymd', 'dmy', 'mdy')),
  amount_column text,
  debit_column text,
  credit_column text,
  text_column text not null,
  reference_column text,
  valid_from date not null,
  valid_to date,
  check (amount_column is not null or (debit_column is not null and credit_column is not null)),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('bank.format_mapping', 'bank.format_mapping');
create unique index format_mapping_key on bank.format_mapping (company_id, name, valid_from);

create table bank.statement (
  account_id uuid not null,
  starts_on date not null,
  ends_on date not null,
  opening_balance numeric(19, 4) not null,
  closing_balance numeric(19, 4) not null,
  check (ends_on >= starts_on)
);
select core.add_standard_columns('bank.statement', 'bank.statement');
select core.add_link('bank.statement', 'account_id', 'bank.account');

-- Signed: money in is positive. The line key stops the same bank line arriving twice.
create table bank.statement_line (
  statement_id uuid not null,
  account_id uuid not null,
  line_date date not null,
  amount numeric(19, 4) not null check (amount <> 0),
  description text not null default '',
  reference text,
  line_key text not null,
  state text not null default 'unmatched' check (state in ('unmatched', 'matched'))
);
select core.add_standard_columns('bank.statement_line', 'bank.statement_line');
create unique index statement_line_key on bank.statement_line (company_id, account_id, line_key);
select core.add_link('bank.statement_line', 'statement_id', 'bank.statement');
select core.add_link('bank.statement_line', 'account_id', 'bank.account');

-- Which ledger lines explain a statement line, and why it was proposed.
create table bank.line_match (
  statement_line_id uuid not null,
  ledger_line_id uuid not null,
  reason text not null check (reason in ('reference', 'invoice_number', 'amount_customer', 'amount_date', 'manual', 'created'))
);
select core.add_standard_columns('bank.line_match', 'bank.line_match');
create unique index line_match_ledger_key on bank.line_match (company_id, ledger_line_id) where active;
select core.add_link('bank.line_match', 'statement_line_id', 'bank.statement_line');
alter table bank.line_match add constraint line_match_ledger_fk
  foreign key (company_id, ledger_line_id) references ledger.line (company_id, id) on delete restrict;
create index line_match_ledger_idx on bank.line_match (company_id, ledger_line_id);

create table bank.reconciliation (
  account_id uuid not null,
  as_of date not null,
  statement_balance numeric(19, 4) not null,
  ledger_balance numeric(19, 4) not null,
  unmatched_ledger numeric(19, 4) not null,
  unmatched_statement numeric(19, 4) not null,
  explanation text,
  signed_off_by uuid,
  signed_off_at timestamptz
);
select core.add_standard_columns('bank.reconciliation', 'bank.reconciliation');
create unique index reconciliation_key on bank.reconciliation (company_id, account_id, as_of) where active;
select core.add_link('bank.reconciliation', 'account_id', 'bank.account');
create index reconciliation_account_idx on bank.reconciliation (company_id, account_id);

create table bank.transfer (
  from_account_id uuid not null,
  to_account_id uuid not null,
  transfer_date date not null,
  amount_from numeric(19, 4) not null check (amount_from > 0),
  amount_to numeric(19, 4) not null check (amount_to > 0),
  memo text,
  entry_id uuid,
  check (from_account_id <> to_account_id)
);
select core.add_standard_columns('bank.transfer', 'bank.transfer');
select core.add_link('bank.transfer', 'from_account_id', 'bank.account');
select core.add_link('bank.transfer', 'to_account_id', 'bank.account');
select core.add_link('bank.transfer', 'entry_id', 'ledger.entry');

-- Received cheques. Nothing reaches the ledger before deposit (§5 rule 3).
create table bank.cheque (
  customer_id uuid not null,
  number text not null,
  drawee_bank text not null,
  cheque_date date not null,
  received_on date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  invoice_ids uuid[] not null default '{}',
  state text not null default 'received' check (state in ('received', 'deposited', 'cleared', 'returned')),
  account_id uuid,
  deposited_on date,
  receipt_id uuid,
  returned_on date,
  return_reason text,
  check (state = 'received' or (account_id is not null and receipt_id is not null and deposited_on is not null))
);
select core.add_standard_columns('bank.cheque', 'bank.cheque');
create unique index cheque_number_key on bank.cheque (company_id, customer_id, number);
select core.add_link('bank.cheque', 'customer_id', 'masterdata.party');
select core.add_link('bank.cheque', 'account_id', 'bank.account');
select core.add_link('bank.cheque', 'receipt_id', 'ar.receipt');
create index cheque_currency_idx on bank.cheque (currency);

-- What the forecast cannot read from a document yet: added by a person, with a reason.
create table bank.forecast_item (
  due_on date not null,
  amount numeric(19, 4) not null check (amount <> 0),
  currency char(3) not null references core.currency (code),
  reason text not null
);
select core.add_standard_columns('bank.forecast_item', 'bank.forecast_item');
create index forecast_item_currency_idx on bank.forecast_item (currency);

-- Dated configuration with a source (rule 6).
create table bank.setting (
  key text not null check (key in ('match_window_days', 'unmatched_age_days', 'forecast_weeks', 'transfer_approval_threshold')),
  value numeric(19, 4) not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('bank.setting', 'bank.setting');
alter table bank.setting add constraint setting_no_overlap
  exclude using gist (company_id with =, key with =, daterange(valid_from, valid_to, '[]') with &&);

create or replace function bank.setting_on(p_company uuid, p_key text, p_on date)
returns numeric language sql stable security definer set search_path = '' as $$
  select s.value from bank.setting s where s.company_id = p_company and s.key = p_key and s.active
     and s.valid_from <= p_on and (s.valid_to is null or s.valid_to >= p_on)
     and (auth.uid() is null or p_company = any (core.my_company_ids()))
$$;
grant execute on function bank.setting_on(uuid, text, date) to authenticated, service_role;

-- Imported statement lines and matches keep their facts; only the state (or the active flag) moves.
create or replace function bank.tg_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'statement_line' then
    if (new.statement_id, new.account_id, new.line_date, new.amount, new.description, new.reference, new.line_key, new.company_id)
       is distinct from (old.statement_id, old.account_id, old.line_date, old.amount, old.description, old.reference, old.line_key, old.company_id)
    then raise exception 'A statement line is never edited' using errcode = '42501'; end if;
  elsif (new.statement_line_id, new.ledger_line_id, new.reason, new.company_id)
        is distinct from (old.statement_line_id, old.ledger_line_id, old.reason, old.company_id)
  then raise exception 'A match is never edited; unmatch it' using errcode = '42501'; end if;
  return new;
end $$;
create trigger statement_line_guard before update on bank.statement_line for each row execute function bank.tg_line_guard();
create trigger line_match_guard before update on bank.line_match for each row execute function bank.tg_line_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates; the same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select 'bank.' || o.object || '.' || a.action, 'bank', o.object, a.action, a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('account', 'bank and cash accounts', 'الحسابات البنكية والنقدية'),
  ('account_detail', 'bank account details', 'تفاصيل الحسابات البنكية'),
  ('format_mapping', 'statement formats', 'صيغ كشوف الحساب'),
  ('statement', 'bank statements', 'كشوف الحساب البنكية'),
  ('statement_line', 'statement lines', 'حركات كشف الحساب'),
  ('line_match', 'bank matches', 'المطابقات البنكية'),
  ('reconciliation', 'bank reconciliations', 'التسويات البنكية'),
  ('transfer', 'transfers', 'التحويلات'),
  ('cheque', 'cheques', 'الشيكات'),
  ('forecast_item', 'forecast items', 'بنود التدفق المتوقع'),
  ('setting', 'cash settings', 'إعدادات النقد')
) as o (object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);
update core.permission set sensitive = true where module = 'bank' and object = 'account_detail';
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('bank.reconciliation.sign_off', 'bank', 'reconciliation', 'sign_off', 'Sign off bank reconciliations', 'اعتماد التسويات البنكية'),
  ('bank.transfer.approve', 'bank', 'transfer', 'approve', 'Approve large transfers', 'اعتماد التحويلات الكبيرة');

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.module = 'bank' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where module = 'bank' and action = 'view' and object <> 'account_detail'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission where module = 'bank' and object <> 'account_detail' and (
    action = 'view'
    or (action in ('create', 'edit') and object in ('statement', 'statement_line', 'line_match', 'reconciliation', 'transfer', 'cheque', 'forecast_item'))
    or (object = 'line_match' and action = 'deactivate'))
  on conflict do nothing;

commit;
