-- Phase 05 · cheques and guarantees, custody and petty cash, expense claims (second payables slice).
-- cash-and-banks.md §3.5–§3.6 and §5 rules 6–7; payables.md §3.4, §3.5, §4, §5 rule 4, §10 checks 5 and 6. Forward-only.
-- Scope: issued cheques (cheque books, next-leaf allocation, states), the letter-of-guarantee register and its
-- lifecycle, custody accounts and their transactions, expense claims. Deferred: deposit slips, cash counts, the 13-week
-- forecast, corporate card matching, the bill-line client re-charge link, payment runs and withholding (see
-- docs/progress/phase-05.md).
begin;

-- ---------------------------------------------------------------------------------------------------------------
-- Issued cheques (cash-and-banks.md §3.5 point 1). A twin of bank.cheque, which stays the received-cheque table.
create table bank.cheque_book (
  account_id uuid not null,
  code text not null,
  first_no integer not null check (first_no > 0),
  last_no integer not null,
  next_no integer not null,
  state text not null default 'active' check (state in ('active', 'exhausted', 'cancelled')),
  check (last_no >= first_no),
  check (next_no between first_no and last_no + 1)
);
select core.add_standard_columns('bank.cheque_book', 'bank.cheque_book');
create unique index cheque_book_code on bank.cheque_book (company_id, account_id, code);
select core.add_link('bank.cheque_book', 'account_id', 'bank.account');
-- A cheque number is used once (§5 rule 6): two books of one account never share a leaf.
alter table bank.cheque_book add constraint cheque_book_no_overlap
  exclude using gist (company_id with =, account_id with =, int4range(first_no, last_no, '[]') with &&)
  where (active and state <> 'cancelled');

create table bank.issued_cheque (
  book_id uuid not null,
  leaf_no integer not null,
  number text not null,
  payment_id uuid not null,
  supplier_id uuid not null,
  issued_on date not null,
  cheque_date date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  state text not null default 'issued' check (state in ('issued', 'presented', 'cleared', 'stopped', 'returned', 'cancelled')),
  presented_on date,
  cleared_on date,
  stopped_on date,
  returned_on date,
  cancelled_on date,
  state_reason text,
  bank_charge numeric(19, 4) not null default 0 check (bank_charge >= 0),
  charge_entry_id uuid,
  check (cheque_date >= issued_on)
);
select core.add_standard_columns('bank.issued_cheque', 'bank.issued_cheque');
create unique index issued_cheque_leaf on bank.issued_cheque (company_id, book_id, leaf_no);
create unique index issued_cheque_payment on bank.issued_cheque (company_id, payment_id);
select core.add_link('bank.issued_cheque', 'book_id', 'bank.cheque_book');
select core.add_link('bank.issued_cheque', 'payment_id', 'ap.payment');
select core.add_link('bank.issued_cheque', 'supplier_id', 'masterdata.party');
select core.add_link('bank.issued_cheque', 'charge_entry_id', 'ledger.entry');
create index issued_cheque_currency_idx on bank.issued_cheque (currency);
create index issued_cheque_state_idx on bank.issued_cheque (company_id, state, cheque_date);

create or replace function bank.tg_cheque_book_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.account_id, new.code, new.first_no, new.last_no, new.company_id)
     is distinct from (old.account_id, old.code, old.first_no, old.last_no, old.company_id)
     or new.next_no < old.next_no
  then raise exception 'A cheque book keeps its range, and its next leaf only moves forward' using errcode = '42501'; end if;
  return new;
end $$;
create trigger cheque_book_guard before update on bank.cheque_book for each row execute function bank.tg_cheque_book_guard();

-- An issued cheque keeps its facts; its state follows the lifecycle only (issued → presented → cleared or returned;
-- issued → cleared, stopped or cancelled). A mistake is a new cheque, never an edit.
create or replace function bank.tg_issued_cheque_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.book_id, new.leaf_no, new.number, new.payment_id, new.supplier_id, new.issued_on, new.cheque_date, new.amount, new.currency, new.company_id)
     is distinct from
     (old.book_id, old.leaf_no, old.number, old.payment_id, old.supplier_id, old.issued_on, old.cheque_date, old.amount, old.currency, old.company_id)
  then raise exception 'An issued cheque is never edited' using errcode = '42501'; end if;
  if new.state <> old.state and not (
       (old.state = 'issued' and new.state in ('presented', 'cleared', 'stopped', 'cancelled'))
    or (old.state = 'presented' and new.state in ('cleared', 'returned')))
  then raise exception 'A cheque cannot go from % to %', old.state, new.state using errcode = '23514'; end if;
  return new;
end $$;
create trigger issued_cheque_guard before update on bank.issued_cheque for each row execute function bank.tg_issued_cheque_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Letters of guarantee (cash-and-banks.md §3.6): the register and its lifecycle. Expiry reminders and the ledger
-- entries for margin, fees and encashment are a later part.
create table bank.guarantee (
  reference text not null,
  bank_name text not null,
  beneficiary_party_id uuid,
  beneficiary_name text not null,
  purpose text not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  margin_amount numeric(19, 4) not null default 0 check (margin_amount >= 0),
  starts_on date not null,
  expires_on date not null,
  contract_type text,
  contract_id uuid,
  contract_ref text,
  state text not null default 'active' check (state in ('requested', 'active', 'released', 'encashed', 'cancelled')),
  encashed_amount numeric(19, 4) not null default 0 check (encashed_amount >= 0),
  closed_on date,
  check (expires_on >= starts_on),
  check (margin_amount <= amount),
  check (encashed_amount <= amount),
  check ((contract_type is null) = (contract_id is null))
);
select core.add_standard_columns('bank.guarantee', 'bank.guarantee');
create unique index guarantee_reference on bank.guarantee (company_id, bank_name, reference) where active;
select core.add_link('bank.guarantee', 'beneficiary_party_id', 'masterdata.party');
create index guarantee_currency_idx on bank.guarantee (currency);
create index guarantee_expiry_idx on bank.guarantee (company_id, state, expires_on);

create table bank.guarantee_event (
  guarantee_id uuid not null,
  kind text not null check (kind in ('registered', 'activated', 'renewed', 'released', 'encashed', 'cancelled')),
  occurred_on date not null,
  old_expires_on date,
  new_expires_on date,
  amount numeric(19, 4),
  note text
);
select core.add_standard_columns('bank.guarantee_event', 'bank.guarantee');
select core.add_link('bank.guarantee_event', 'guarantee_id', 'bank.guarantee');

create or replace function bank.tg_guarantee_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'guarantee_event' then
    if (new.guarantee_id, new.kind, new.occurred_on, new.old_expires_on, new.new_expires_on, new.amount, new.company_id)
       is distinct from (old.guarantee_id, old.kind, old.occurred_on, old.old_expires_on, old.new_expires_on, old.amount, old.company_id)
    then raise exception 'A guarantee event is never edited' using errcode = '42501'; end if;
    return new;
  end if;
  if (new.bank_name, new.amount, new.currency, new.starts_on, new.company_id)
     is distinct from (old.bank_name, old.amount, old.currency, old.starts_on, old.company_id)
     or new.expires_on < old.expires_on
  then raise exception 'A guarantee keeps its bank, amount, currency and start, and its expiry only moves forward' using errcode = '42501'; end if;
  if new.state <> old.state and not (
       (old.state = 'requested' and new.state in ('active', 'cancelled'))
    or (old.state = 'active' and new.state in ('released', 'encashed', 'cancelled')))
  then raise exception 'A guarantee cannot go from % to %', old.state, new.state using errcode = '23514'; end if;
  return new;
end $$;
create trigger guarantee_guard before update on bank.guarantee for each row execute function bank.tg_guarantee_guard();
create trigger guarantee_event_guard before update on bank.guarantee_event for each row execute function bank.tg_guarantee_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Custody and petty cash (payables.md §3.5, §5 rule 4). One account per employee, held in a cash account of the books.
create table ap.custody_account (
  employee_party_id uuid not null,
  cash_account_id uuid not null,
  currency char(3) not null references core.currency (code),
  limit_amount numeric(19, 4) not null check (limit_amount > 0),
  balance numeric(19, 4) not null default 0,
  state text not null default 'active' check (state in ('active', 'closed')),
  -- Balance never goes below zero (a spend beyond it is refused until topped up) or above the limit, whatever writes it.
  check (balance >= 0),
  check (balance <= limit_amount)
);
select core.add_standard_columns('ap.custody_account', 'ap.custody_account');
create unique index custody_employee on ap.custody_account (company_id, employee_party_id) where active and state = 'active';
create unique index custody_cash_account on ap.custody_account (company_id, cash_account_id) where active and state = 'active';
select core.add_link('ap.custody_account', 'employee_party_id', 'masterdata.party');
select core.add_link('ap.custody_account', 'cash_account_id', 'bank.account');
create index custody_currency_idx on ap.custody_account (currency);

create table ap.claim (
  number text not null,
  employee_party_id uuid not null,
  period_start date not null,
  period_end date not null,
  currency char(3) not null references core.currency (code),
  net numeric(19, 4) not null check (net >= 0),
  tax numeric(19, 4) not null check (tax >= 0),
  total numeric(19, 4) not null check (total > 0),
  origin text not null default 'manual' check (origin in ('manual', 'custody')),
  custody_id uuid,
  status text not null default 'draft' check (status in ('draft', 'submitted', 'manager_approved', 'approved', 'rejected', 'cancelled')),
  memo text,
  submitted_at timestamptz,
  manager_approved_by uuid,
  manager_approved_at timestamptz,
  finance_approved_by uuid,
  finance_approved_at timestamptz,
  decision_reason text,
  bill_id uuid,
  payment_id uuid,
  check (total = net + tax),
  check (period_end >= period_start),
  check (status <> 'approved' or bill_id is not null),
  check (origin <> 'custody' or custody_id is not null)
);
select core.add_standard_columns('ap.claim', 'ap.claim');
create unique index claim_number on ap.claim (company_id, number);
-- One claim, one bill: a bill is never produced twice from the same claim (payables.md §10 check 5).
create unique index claim_bill on ap.claim (company_id, bill_id) where bill_id is not null;
select core.add_link('ap.claim', 'employee_party_id', 'masterdata.party');
select core.add_link('ap.claim', 'custody_id', 'ap.custody_account');
select core.add_link('ap.claim', 'bill_id', 'ap.bill');
select core.add_link('ap.claim', 'payment_id', 'ap.payment');
create index claim_currency_idx on ap.claim (currency);
create index claim_status_idx on ap.claim (company_id, status);

create table ap.claim_line (
  claim_id uuid not null,
  line_no integer not null,
  expense_date date not null,
  description text not null,
  account_id uuid not null,
  net numeric(19, 4) not null check (net > 0),
  tax_code text not null references tax.tax_code (key),
  tax_rate numeric(7, 4) not null,
  tax_amount numeric(19, 4) not null check (tax_amount >= 0),
  proof_ref text not null check (length(btrim(proof_ref)) > 0),
  business_line_id uuid,
  cost_centre_id uuid,
  project_id uuid,
  client_party_id uuid,
  custody_txn_id uuid
);
select core.add_standard_columns('ap.claim_line', 'ap.claim');
create unique index claim_line_no on ap.claim_line (company_id, claim_id, line_no);
select core.add_link('ap.claim_line', 'claim_id', 'ap.claim');
select core.add_link('ap.claim_line', 'account_id', 'ledger.account');
select core.add_link('ap.claim_line', 'business_line_id', 'org.business_line');
select core.add_link('ap.claim_line', 'cost_centre_id', 'org.cost_centre');
select core.add_link('ap.claim_line', 'project_id', 'org.project');
select core.add_link('ap.claim_line', 'client_party_id', 'masterdata.party');
create index claim_line_tax_idx on ap.claim_line (tax_code);

-- fund / spend / settle / adjust. `delta` is the effect on the custody balance (what the holder may still spend).
create table ap.custody_txn (
  custody_id uuid not null,
  kind text not null check (kind in ('fund', 'spend', 'settle', 'adjust')),
  txn_date date not null,
  amount numeric(19, 4) not null check (amount > 0),
  delta numeric(19, 4) not null,
  description text not null,
  expense_account_id uuid,
  net numeric(19, 4),
  tax_code text references tax.tax_code (key),
  tax_rate numeric(7, 4),
  tax_amount numeric(19, 4) check (tax_amount is null or tax_amount >= 0),
  business_line_id uuid,
  cost_centre_id uuid,
  proof_ref text,
  claim_id uuid,
  entry_id uuid,
  check (kind <> 'fund' or delta = amount),
  check (kind <> 'spend' or delta = -amount),
  check (kind <> 'settle' or delta = 0),
  check (kind <> 'adjust' or abs(delta) = amount),
  -- A spend is recorded with proof, a category account and its exact tax (payables.md §3.5).
  check (kind <> 'spend' or (proof_ref is not null and length(btrim(proof_ref)) > 0 and expense_account_id is not null
                              and net is not null and tax_code is not null and tax_amount is not null and amount = net + tax_amount))
);
select core.add_standard_columns('ap.custody_txn', 'ap.custody_account');
select core.add_link('ap.custody_txn', 'custody_id', 'ap.custody_account');
select core.add_link('ap.custody_txn', 'expense_account_id', 'ledger.account');
select core.add_link('ap.custody_txn', 'business_line_id', 'org.business_line');
select core.add_link('ap.custody_txn', 'cost_centre_id', 'org.cost_centre');
select core.add_link('ap.custody_txn', 'claim_id', 'ap.claim');
select core.add_link('ap.custody_txn', 'entry_id', 'ledger.entry');
alter table ap.claim_line add constraint claim_line_custody_txn_fk
  foreign key (company_id, custody_txn_id) references ap.custody_txn (company_id, id) on delete restrict;
create index claim_line_custody_txn_idx on ap.claim_line (company_id, custody_txn_id);

-- The custody balance is derived from its transactions: every insert moves it, whatever writes the row.
create or replace function ap.tg_custody_txn_apply() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.delta <> 0 then
    update ap.custody_account set balance = balance + new.delta where company_id = new.company_id and id = new.custody_id;
  end if;
  return null;
end $$;
create trigger custody_txn_apply after insert on ap.custody_txn for each row execute function ap.tg_custody_txn_apply();

-- A transaction keeps its facts; only the claim it was settled into may be set or released.
create or replace function ap.tg_custody_txn_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.custody_id, new.kind, new.txn_date, new.amount, new.delta, new.description, new.expense_account_id, new.net, new.tax_code,
      new.tax_amount, new.proof_ref, new.entry_id, new.company_id)
     is distinct from
     (old.custody_id, old.kind, old.txn_date, old.amount, old.delta, old.description, old.expense_account_id, old.net, old.tax_code,
      old.tax_amount, old.proof_ref, old.entry_id, old.company_id)
  then raise exception 'A custody transaction is never edited' using errcode = '42501'; end if;
  return new;
end $$;
create trigger custody_txn_guard before update on ap.custody_txn for each row execute function ap.tg_custody_txn_guard();

-- The custody account keeps its holder, cash account, currency and limit; the balance moves only through transactions.
create or replace function ap.tg_custody_account_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.employee_party_id, new.cash_account_id, new.currency, new.company_id)
     is distinct from (old.employee_party_id, old.cash_account_id, old.currency, old.company_id)
  then raise exception 'A custody account keeps its holder, cash account and currency' using errcode = '42501'; end if;
  return new;
end $$;
create trigger custody_account_guard before update on ap.custody_account for each row execute function ap.tg_custody_account_guard();

-- A claim keeps its facts; status follows the approval route and a bill link is filled once.
create or replace function ap.tg_claim_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'claim_line' then
    if (new.claim_id, new.line_no, new.expense_date, new.description, new.account_id, new.net, new.tax_code, new.tax_rate,
        new.tax_amount, new.proof_ref, new.custody_txn_id, new.company_id)
       is distinct from
       (old.claim_id, old.line_no, old.expense_date, old.description, old.account_id, old.net, old.tax_code, old.tax_rate,
        old.tax_amount, old.proof_ref, old.custody_txn_id, old.company_id)
    then raise exception 'Claim lines are never edited' using errcode = '42501'; end if;
    return new;
  end if;
  if (new.number, new.employee_party_id, new.period_start, new.period_end, new.currency, new.net, new.tax, new.total, new.origin,
      new.custody_id, new.company_id)
     is distinct from
     (old.number, old.employee_party_id, old.period_start, old.period_end, old.currency, old.net, old.tax, old.total, old.origin,
      old.custody_id, old.company_id)
     or (old.bill_id is not null and new.bill_id is distinct from old.bill_id)
  then raise exception 'A claim is never edited; cancel it and raise a new one' using errcode = '42501'; end if;
  if new.status <> old.status and not (
       (old.status = 'draft' and new.status in ('submitted', 'cancelled'))
    or (old.status = 'submitted' and new.status in ('manager_approved', 'rejected', 'cancelled'))
    or (old.status = 'manager_approved' and new.status in ('approved', 'rejected', 'cancelled')))
  then raise exception 'A claim cannot go from % to %', old.status, new.status using errcode = '23514'; end if;
  return new;
end $$;
create trigger claim_guard before update on ap.claim for each row execute function ap.tg_claim_guard();
create trigger claim_line_guard before update on ap.claim_line for each row execute function ap.tg_claim_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive (forward-only: earlier permission migrations are not edited). The same
-- list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('bank', 'cheque_book', 'cheque books', 'دفاتر الشيكات'),
  ('bank', 'issued_cheque', 'issued cheques', 'الشيكات الصادرة'),
  ('bank', 'guarantee', 'letters of guarantee', 'خطابات الضمان'),
  ('ap', 'custody_account', 'custody accounts', 'حسابات العهد'),
  ('ap', 'claim', 'expense claims', 'مطالبات المصروفات')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ap.claim.approve_manager', 'ap', 'claim', 'approve_manager', 'Approve expense claims as line manager', 'اعتماد مطالبات المصروفات كمدير مباشر'),
  ('ap.claim.approve_finance', 'ap', 'claim', 'approve_finance', 'Approve expense claims as finance', 'اعتماد مطالبات المصروفات ماليا'),
  ('ap.custody_account.fund', 'ap', 'custody_account', 'fund', 'Fund custody accounts', 'تمويل حسابات العهد'),
  ('ap.custody_account.spend', 'ap', 'custody_account', 'spend', 'Record custody spending', 'تسجيل الصرف من العهدة'),
  ('ap.custody_account.settle', 'ap', 'custody_account', 'settle', 'Settle custody accounts', 'تسوية حسابات العهد');

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where (p.module = 'bank' and p.object in ('cheque_book', 'issued_cheque', 'guarantee'))
      or (p.module = 'ap' and p.object in ('custody_account', 'claim'))
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission
   where action = 'view' and ((module = 'bank' and object in ('cheque_book', 'issued_cheque', 'guarantee')) or (module = 'ap' and object in ('custody_account', 'claim')))
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission
   where (module = 'bank' and object in ('cheque_book', 'issued_cheque', 'guarantee') and action in ('view', 'create', 'edit'))
      or (module = 'ap' and object = 'claim' and action in ('view', 'create', 'edit'))
      or (module = 'ap' and object = 'custody_account' and action in ('view', 'create', 'edit', 'fund', 'spend'))
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'payables_officer', key from core.permission
   where (module = 'bank' and object in ('cheque_book', 'issued_cheque') and action in ('view', 'create', 'edit'))
      or (module = 'ap' and object = 'claim' and action in ('view', 'create', 'edit'))
      or (module = 'ap' and object = 'custody_account' and action = 'view')
  on conflict do nothing;

commit;
