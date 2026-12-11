-- Phase 05 · finance: the general ledger (`ledger`) and invoicing and receivables (`ar`). Forward-only.
-- general-ledger.md and invoicing-and-receivables.md (§4–§5 of each).
begin;

create schema if not exists ledger;
create schema if not exists ar;
grant usage on schema ledger, ar to authenticated, service_role;
do $$ declare s text; begin
  foreach s in array array['ledger', 'ar'] loop
    execute format('alter default privileges in schema %I revoke all on tables from anon, authenticated, public', s);
    execute format('alter default privileges in schema %I revoke execute on functions from public', s);
  end loop;
end $$;
comment on schema ledger is 'General ledger: accounts, periods, entries, posting rules, deferrals (general-ledger.md).';
comment on schema ar is 'Invoicing and receivables: invoices, credit notes, receipts, allocations (invoicing-and-receivables.md).';

-- ===============================================================================================================
-- Ledger: chart of accounts
create table ledger.group_account (
  code text not null,
  name_en text not null,
  name_ar text not null,
  type text not null check (type in ('asset', 'liability', 'equity', 'income', 'expense')),
  parent_id uuid
);
select core.add_standard_columns('ledger.group_account', 'ledger.group_account');
create unique index group_account_code on ledger.group_account (company_id, code);
select core.add_link('ledger.group_account', 'parent_id', 'ledger.group_account');

create table ledger.account (
  code text not null,
  name_en text not null,
  name_ar text not null,
  type text not null check (type in ('asset', 'liability', 'equity', 'income', 'expense')),
  normal_side text not null check (normal_side in ('debit', 'credit')),
  parent_id uuid,
  group_account_id uuid,
  is_control boolean not null default false,
  control_source text,
  currency_rule text not null default 'any' check (currency_rule in ('base_only', 'any', 'named')),
  named_currency char(3),
  dimension_rules jsonb not null default '{}'::jsonb,
  cash_flow_category text check (cash_flow_category in ('operating', 'investing', 'financing', 'cash', 'none')),
  valid_from date not null default date '2000-01-01',
  valid_to date,
  check (not is_control or control_source is not null),
  check (currency_rule <> 'named' or named_currency is not null),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('ledger.account', 'ledger.account');
create unique index account_code on ledger.account (company_id, code);
select core.add_link('ledger.account', 'parent_id', 'ledger.account');
select core.add_link('ledger.account', 'group_account_id', 'ledger.group_account');

create table ledger.journal_type (
  key text not null,
  name_en text not null,
  name_ar text not null,
  series_key text not null
);
select core.add_standard_columns('ledger.journal_type', 'ledger.journal_type');
create unique index journal_type_key on ledger.journal_type (company_id, key);

-- Dated configuration with a source (rule 6): rounding tolerance, manual journal thresholds.
create table ledger.setting (
  key text not null check (key in ('rounding_tolerance', 'manual_journal_threshold', 'attachment_threshold')),
  value numeric(19, 4) not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('ledger.setting', 'ledger.setting');
alter table ledger.setting add constraint setting_no_overlap exclude using gist (company_id with =, key with =, daterange(valid_from, valid_to, '[]') with &&);
create index setting_lookup on ledger.setting (company_id, key, valid_from);

-- Posting rules: the first matching rule by specificity wins; a missing rule fails the source (§3.2 step 2).
create table ledger.posting_rule (
  event text not null,
  role text not null,
  account_id uuid not null,
  tax_code text,
  business_line_id uuid,
  valid_from date not null default date '2000-01-01',
  valid_to date,
  source_ref text not null default 'seed',
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('ledger.posting_rule', 'ledger.posting_rule');
select core.add_link('ledger.posting_rule', 'account_id', 'ledger.account');
select core.add_link('ledger.posting_rule', 'business_line_id', 'org.business_line');
create index posting_rule_lookup on ledger.posting_rule (company_id, event, role);

-- Periods: a state per module group (§3.5).
create table ledger.period (
  fiscal_year integer not null,
  no integer not null check (no between 1 and 13),
  starts_on date not null,
  ends_on date not null,
  ledger_state text not null default 'open' check (ledger_state in ('open', 'soft_closed', 'closed')),
  ar_state text not null default 'open' check (ar_state in ('open', 'soft_closed', 'closed')),
  ap_state text not null default 'open' check (ap_state in ('open', 'soft_closed', 'closed')),
  assets_state text not null default 'open' check (assets_state in ('open', 'soft_closed', 'closed')),
  banks_state text not null default 'open' check (banks_state in ('open', 'soft_closed', 'closed')),
  check (ends_on >= starts_on)
);
select core.add_standard_columns('ledger.period', 'ledger.period');
alter table ledger.period add constraint period_no_overlap exclude using gist (company_id with =, daterange(starts_on, ends_on, '[]') with &&);
create unique index period_key on ledger.period (company_id, fiscal_year, no);

create table ledger.period_change (
  period_id uuid not null,
  module_group text not null,
  from_state text not null,
  to_state text not null,
  reason text not null
);
select core.add_standard_columns('ledger.period_change', 'ledger.period');
select core.add_link('ledger.period_change', 'period_id', 'ledger.period');

-- Entries and lines: fill-once after posting; a mistake is a reversal (§3.4, rule 3 of CLAUDE.md).
create table ledger.entry (
  number text not null,
  journal_type_id uuid not null,
  entry_date date not null,
  period_id uuid not null,
  module_group text not null check (module_group in ('ledger', 'ar', 'ap', 'assets', 'banks')),
  source_type text not null,
  source_id uuid,
  source_version integer not null default 1,
  memo text,
  status text not null default 'posted' check (status in ('posted', 'reversed')),
  reverses_entry_id uuid,
  reversed_by_id uuid
);
select core.add_standard_columns('ledger.entry', 'ledger.entry');
create unique index entry_number on ledger.entry (company_id, number);
create unique index entry_source on ledger.entry (company_id, source_type, source_id, source_version) where source_id is not null;
select core.add_link('ledger.entry', 'journal_type_id', 'ledger.journal_type');
select core.add_link('ledger.entry', 'period_id', 'ledger.period');
select core.add_link('ledger.entry', 'reverses_entry_id', 'ledger.entry');
select core.add_link('ledger.entry', 'reversed_by_id', 'ledger.entry');
create index entry_date_idx on ledger.entry (company_id, entry_date);

create table ledger.line (
  entry_id uuid not null,
  line_no integer not null,
  account_id uuid not null,
  debit numeric(19, 4) not null default 0 check (debit >= 0),
  credit numeric(19, 4) not null default 0 check (credit >= 0),
  currency char(3) not null references core.currency (code),
  amount_tx numeric(19, 4) not null check (amount_tx >= 0),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text,
  branch_id uuid,
  cost_centre_id uuid,
  business_line_id uuid,
  project_id uuid,
  party_id uuid,
  product_id uuid,
  tax_code text,
  description text,
  check ((debit > 0 and credit = 0) or (credit > 0 and debit = 0))
);
select core.add_standard_columns('ledger.line', 'ledger.entry');
create unique index line_no_key on ledger.line (company_id, entry_id, line_no);
select core.add_link('ledger.line', 'entry_id', 'ledger.entry');
select core.add_link('ledger.line', 'account_id', 'ledger.account');
select core.add_link('ledger.line', 'branch_id', 'core.branch');
select core.add_link('ledger.line', 'cost_centre_id', 'org.cost_centre');
select core.add_link('ledger.line', 'business_line_id', 'org.business_line');
select core.add_link('ledger.line', 'project_id', 'org.project');
select core.add_link('ledger.line', 'party_id', 'masterdata.party');
select core.add_link('ledger.line', 'product_id', 'masterdata.product');
create index line_currency_idx on ledger.line (currency);

-- Deferral schedules (§3.7).
create table ledger.deferral_schedule (
  kind text not null check (kind in ('revenue', 'expense')),
  method text not null check (method in ('monthly', 'daily')),
  start_on date not null,
  end_on date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  balance_account_id uuid not null,
  pl_account_id uuid not null,
  business_line_id uuid,
  cost_centre_id uuid,
  party_id uuid,
  memo text,
  source_type text,
  source_id uuid,
  check (end_on >= start_on)
);
select core.add_standard_columns('ledger.deferral_schedule', 'ledger.deferral');
select core.add_link('ledger.deferral_schedule', 'balance_account_id', 'ledger.account');
select core.add_link('ledger.deferral_schedule', 'pl_account_id', 'ledger.account');
select core.add_link('ledger.deferral_schedule', 'business_line_id', 'org.business_line');
select core.add_link('ledger.deferral_schedule', 'cost_centre_id', 'org.cost_centre');
select core.add_link('ledger.deferral_schedule', 'party_id', 'masterdata.party');

create table ledger.deferral_row (
  schedule_id uuid not null,
  row_no integer not null,
  release_on date not null,
  amount numeric(19, 4) not null check (amount > 0),
  state text not null default 'pending' check (state in ('pending', 'released')),
  entry_id uuid
);
select core.add_standard_columns('ledger.deferral_row', 'ledger.deferral');
select core.add_link('ledger.deferral_row', 'schedule_id', 'ledger.deferral_schedule');
select core.add_link('ledger.deferral_row', 'entry_id', 'ledger.entry');
create index deferral_schedule_currency_idx on ledger.deferral_schedule (currency);
create unique index deferral_row_key on ledger.deferral_row (company_id, schedule_id, row_no);

-- ---------------------------------------------------------------------------------------------------------------
-- Guards: what must hold whatever the caller does.
create or replace function ledger.tg_entry_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'DELETE' then raise exception 'Posted entries are never deleted; reverse them' using errcode = '42501'; end if;
  -- Only the reversal link and status may change, once (CLAUDE.md rule 3).
  if (new.number, new.journal_type_id, new.entry_date, new.period_id, new.module_group, new.source_type, new.source_id,
      new.source_version, new.memo, new.reverses_entry_id, new.company_id)
     is distinct from
     (old.number, old.journal_type_id, old.entry_date, old.period_id, old.module_group, old.source_type, old.source_id,
      old.source_version, old.memo, old.reverses_entry_id, old.company_id)
     or new.active is distinct from old.active
     or not (old.status = 'posted' and new.status = 'reversed' and old.reversed_by_id is null and new.reversed_by_id is not null)
  then
    raise exception 'A posted entry cannot be edited; reverse it' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger entry_guard before update or delete on ledger.entry for each row execute function ledger.tg_entry_guard();

create or replace function ledger.tg_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception 'Posted lines are never edited or deleted; reverse the entry' using errcode = '42501';
end $$;
create trigger line_guard before update or delete on ledger.line for each row execute function ledger.tg_line_guard();

-- Database backstop: every entry balances in the base currency and has two lines at least (§10 check 1).
create or replace function ledger.tg_entry_balanced() returns trigger language plpgsql set search_path = '' as $$
declare v_d numeric; v_c numeric; v_n integer;
begin
  select coalesce(sum(debit), 0), coalesce(sum(credit), 0), count(*) into v_d, v_c, v_n
    from ledger.line where company_id = new.company_id and entry_id = new.entry_id;
  if v_d <> v_c then raise exception 'Entry does not balance: debit % credit %', v_d, v_c using errcode = '23514'; end if;
  if v_n < 2 then raise exception 'An entry needs at least two lines' using errcode = '23514'; end if;
  return null;
end $$;
create constraint trigger line_balanced after insert on ledger.line deferrable initially deferred
  for each row execute function ledger.tg_entry_balanced();

-- Control accounts, dimensions and dates are checked in ledger.post; periods change only through their own states.
create or replace function ledger.tg_period_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.fiscal_year, new.no, new.starts_on, new.ends_on) is distinct from (old.fiscal_year, old.no, old.starts_on, old.ends_on) then
    raise exception 'A period''s dates cannot change' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger period_guard before update on ledger.period for each row execute function ledger.tg_period_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Functions
create or replace function ledger.setting_on(p_company uuid, p_key text, p_on date)
returns numeric language sql stable security definer set search_path = '' as $$
  select s.value from ledger.setting s where s.company_id = p_company and s.key = p_key and s.active
     and s.valid_from <= p_on and (s.valid_to is null or s.valid_to >= p_on)
$$;

-- The account for a role of an event on a date; the most specific rule wins. A missing rule stops the source (§3.2).
create or replace function ledger.resolve_account(
  p_company uuid, p_event text, p_role text, p_on date, p_tax_code text default null, p_business_line uuid default null)
returns uuid language plpgsql stable security definer set search_path = '' as $$
declare v_id uuid;
begin
  if auth.uid() is not null and not (p_company = any (core.my_company_ids())) then
    raise exception 'No access to this company' using errcode = '42501';
  end if;
  select r.account_id into v_id from ledger.posting_rule r
   where r.company_id = p_company and r.active and r.event = p_event and r.role = p_role
     and r.valid_from <= p_on and (r.valid_to is null or r.valid_to >= p_on)
     and (r.tax_code is null or r.tax_code = p_tax_code)
     and (r.business_line_id is null or r.business_line_id = p_business_line)
   order by (r.tax_code is not null)::int desc, (r.business_line_id is not null)::int desc, r.valid_from desc limit 1;
  if v_id is null then
    raise exception 'No posting rule for event % role % (tax code %, business line %)', p_event, p_role, coalesce(p_tax_code, '-'), coalesce(p_business_line::text, '-')
      using errcode = 'P0001';
  end if;
  return v_id;
end $$;

create or replace function ledger.period_state(p_period ledger.period, p_group text) returns text
language sql immutable set search_path = '' as $$
  select case p_group when 'ledger' then p_period.ledger_state when 'ar' then p_period.ar_state
    when 'ap' then p_period.ap_state when 'assets' then p_period.assets_state else p_period.banks_state end
$$;

-- The posting service (§3.2). Called by finance commands inside their own transaction; the entry and its source are
-- one unit of work. Lines come as jsonb: account_id, debit, credit, currency, amount_tx, rate_to_base, dimensions.
create or replace function ledger.post(
  p_company uuid, p_journal_type text, p_number text, p_entry_date date, p_group text,
  p_source_type text, p_source_id uuid, p_source_version integer, p_memo text, p_lines jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_jt uuid; v_period ledger.period; v_state text; v_base char(3); v_tol numeric; v_entry uuid; v_l jsonb; v_n integer := 0;
  v_acc ledger.account; v_diff numeric; v_dim text; v_rule text; v_val text; v_rounding uuid; v_tx numeric; v_cur char(3);
begin
  if not core.in_command() or p_company <> core.current_company_id() then
    raise exception 'Posting is allowed only from a command of this company' using errcode = '42501';
  end if;
  if p_source_id is not null then
    select e.id into v_entry from ledger.entry e
     where e.company_id = p_company and e.source_type = p_source_type and e.source_id = p_source_id and e.source_version = p_source_version;
    if found then return v_entry; end if; -- idempotent: the same source version never posts twice (§10 check 3)
  end if;
  select jt.id into v_jt from ledger.journal_type jt where jt.company_id = p_company and jt.key = p_journal_type and jt.active;
  if v_jt is null then raise exception 'Unknown journal type %', p_journal_type using errcode = 'P0001'; end if;
  select * into v_period from ledger.period p where p.company_id = p_company and p.active and p_entry_date between p.starts_on and p.ends_on;
  if v_period.id is null then raise exception 'No fiscal period covers %', p_entry_date using errcode = 'P0001'; end if;
  v_state := ledger.period_state(v_period, p_group);
  if v_state = 'closed' then
    raise exception 'The period % is closed for %', v_period.starts_on, p_group using errcode = 'P0001';
  elsif v_state = 'soft_closed' and not core.has_permission(p_company, 'ledger.period.post_soft_closed') then
    raise exception 'The period % is soft-closed; only finance may post to it', v_period.starts_on using errcode = '42501';
  end if;
  select c.base_currency into v_base from core.company c where c.id = p_company;
  v_tol := coalesce(ledger.setting_on(p_company, 'rounding_tolerance', p_entry_date), 0);

  insert into ledger.entry (company_id, number, journal_type_id, entry_date, period_id, module_group, source_type, source_id, source_version, memo)
  values (p_company, p_number, v_jt, p_entry_date, v_period.id, p_group, p_source_type, p_source_id, p_source_version, p_memo)
  returning id into v_entry;

  for v_l in select * from jsonb_array_elements(p_lines) loop
    v_n := v_n + 1;
    select * into v_acc from ledger.account a where a.company_id = p_company and a.id = (v_l ->> 'account_id')::uuid;
    if v_acc.id is null or not v_acc.active then raise exception 'Account % is not usable', v_l ->> 'account_id' using errcode = 'P0001'; end if;
    if p_entry_date < v_acc.valid_from or (v_acc.valid_to is not null and p_entry_date > v_acc.valid_to) then
      raise exception 'Account % is not valid on %', v_acc.code, p_entry_date using errcode = 'P0001';
    end if;
    if v_acc.group_account_id is null then
      raise exception 'Account % is not mapped to a group account', v_acc.code using errcode = 'P0001';
    end if;
    if v_acc.is_control and split_part(p_source_type, '.', 1) <> v_acc.control_source then
      raise exception 'Account % accepts postings only from %', v_acc.code, v_acc.control_source using errcode = 'P0001';
    end if;
    v_cur := coalesce(v_l ->> 'currency', v_base);
    if v_acc.currency_rule = 'base_only' and v_cur <> v_base then
      raise exception 'Account % takes the base currency only', v_acc.code using errcode = 'P0001';
    elsif v_acc.currency_rule = 'named' and v_cur <> v_acc.named_currency then
      raise exception 'Account % takes % only', v_acc.code, v_acc.named_currency using errcode = 'P0001';
    end if;
    for v_dim, v_rule in select key, value #>> '{}' from jsonb_each(v_acc.dimension_rules) loop
      v_val := v_l ->> (v_dim || '_id');
      if v_rule = 'required' and v_val is null then raise exception 'Account % requires the % dimension', v_acc.code, v_dim using errcode = 'P0001'; end if;
      if v_rule = 'not_allowed' and v_val is not null then raise exception 'Account % does not allow the % dimension', v_acc.code, v_dim using errcode = 'P0001'; end if;
    end loop;
    insert into ledger.line (company_id, entry_id, line_no, account_id, debit, credit, currency, amount_tx, rate_to_base, rate_date, rate_source,
        branch_id, cost_centre_id, business_line_id, project_id, party_id, product_id, tax_code, description)
    values (p_company, v_entry, v_n, v_acc.id, coalesce((v_l ->> 'debit')::numeric, 0), coalesce((v_l ->> 'credit')::numeric, 0), v_cur,
        coalesce((v_l ->> 'amount_tx')::numeric, coalesce((v_l ->> 'debit')::numeric, 0) + coalesce((v_l ->> 'credit')::numeric, 0)),
        coalesce((v_l ->> 'rate_to_base')::numeric, 1), (v_l ->> 'rate_date')::date, v_l ->> 'rate_source',
        (v_l ->> 'branch_id')::uuid, (v_l ->> 'cost_centre_id')::uuid, (v_l ->> 'business_line_id')::uuid, (v_l ->> 'project_id')::uuid,
        (v_l ->> 'party_id')::uuid, (v_l ->> 'product_id')::uuid, v_l ->> 'tax_code', v_l ->> 'description');
  end loop;

  -- Balanced in each foreign currency's own amounts (§5 rule 2).
  for v_cur, v_tx in
    select l.currency, sum(case when l.debit > 0 then l.amount_tx else -l.amount_tx end)
      from ledger.line l where l.company_id = p_company and l.entry_id = v_entry and l.currency <> v_base group by l.currency
  loop
    if v_tx <> 0 then raise exception 'Entry does not balance in %: difference %', v_cur, v_tx using errcode = '23514'; end if;
  end loop;

  -- Balanced in the base currency; a small difference within the dated tolerance goes to the rounding account.
  select coalesce(sum(debit), 0) - coalesce(sum(credit), 0) into v_diff from ledger.line where company_id = p_company and entry_id = v_entry;
  if v_diff <> 0 then
    if abs(v_diff) > v_tol then
      raise exception 'Entry does not balance: difference % exceeds the tolerance %', v_diff, v_tol using errcode = '23514';
    end if;
    v_rounding := ledger.resolve_account(p_company, 'ledger.entry', 'rounding', p_entry_date);
    insert into ledger.line (company_id, entry_id, line_no, account_id, debit, credit, currency, amount_tx, description)
    values (p_company, v_entry, v_n + 1, v_rounding, case when v_diff < 0 then -v_diff else 0 end, case when v_diff > 0 then v_diff else 0 end,
            v_base, abs(v_diff), 'Rounding');
  end if;
  return v_entry;
end $$;

-- Reversal: a mirror entry, linked both ways (§3.4). The date is the original date if its period accepts the posting,
-- else the first day of the next period that does.
create or replace function ledger.reverse(p_company uuid, p_entry uuid, p_number text, p_reason text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_e ledger.entry; v_date date; v_p ledger.period; v_new uuid; v_soft boolean;
begin
  if not core.in_command() or p_company <> core.current_company_id() then
    raise exception 'Reversal is allowed only from a command of this company' using errcode = '42501';
  end if;
  select * into v_e from ledger.entry e where e.company_id = p_company and e.id = p_entry for update;
  if v_e.id is null then raise exception 'The entry does not exist' using errcode = 'P0002'; end if;
  if v_e.status <> 'posted' then raise exception 'The entry is already reversed' using errcode = 'P0001'; end if;
  v_soft := core.has_permission(p_company, 'ledger.period.post_soft_closed');
  select p.* into v_p from ledger.period p
   where p.company_id = p_company and p.active and p.ends_on >= v_e.entry_date
     and (ledger.period_state(p, v_e.module_group) = 'open' or (v_soft and ledger.period_state(p, v_e.module_group) = 'soft_closed'))
   order by p.starts_on limit 1;
  if v_p.id is null then raise exception 'No open period to hold the reversal' using errcode = 'P0001'; end if;
  v_date := greatest(v_e.entry_date, v_p.starts_on);
  insert into ledger.entry (company_id, number, journal_type_id, entry_date, period_id, module_group, source_type, source_id, source_version, memo, reverses_entry_id)
  values (p_company, p_number, v_e.journal_type_id, v_date, v_p.id, v_e.module_group, 'ledger.reversal', v_e.id, 1,
          'Reversal of ' || v_e.number || ': ' || p_reason, v_e.id)
  returning id into v_new;
  insert into ledger.line (company_id, entry_id, line_no, account_id, debit, credit, currency, amount_tx, rate_to_base, rate_date, rate_source,
      branch_id, cost_centre_id, business_line_id, project_id, party_id, product_id, tax_code, description)
  select company_id, v_new, line_no, account_id, credit, debit, currency, amount_tx, rate_to_base, rate_date, rate_source,
      branch_id, cost_centre_id, business_line_id, project_id, party_id, product_id, tax_code, description
    from ledger.line where company_id = p_company and entry_id = v_e.id;
  update ledger.entry set status = 'reversed', reversed_by_id = v_new where company_id = p_company and id = v_e.id;
  return v_new;
end $$;
grant execute on function ledger.setting_on(uuid, text, date), ledger.resolve_account(uuid, text, text, date, text, uuid),
  ledger.post(uuid, text, text, date, text, text, uuid, integer, text, jsonb), ledger.reverse(uuid, uuid, text, text),
  ledger.period_state(ledger.period, text) to authenticated, service_role;

-- Account balances by period and dimensions (a read model; it follows the caller's rights).
create view ledger.balance with (security_invoker = true) as
select e.company_id, l.account_id, e.period_id, l.cost_centre_id, l.business_line_id, l.currency,
       sum(l.debit) as debit, sum(l.credit) as credit, sum(l.debit) - sum(l.credit) as net
  from ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
 group by e.company_id, l.account_id, e.period_id, l.cost_centre_id, l.business_line_id, l.currency;
grant select on ledger.balance to authenticated, service_role;

-- ===============================================================================================================
-- Invoicing and receivables
create table ar.invoice (
  number text not null,
  customer_id uuid not null,
  kind text not null default 'invoice' check (kind in ('invoice', 'credit_note', 'debit_note')),
  original_invoice_id uuid,
  issue_date date not null,
  supply_date date not null,
  due_date date not null,
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text,
  net numeric(19, 4) not null check (net >= 0),
  tax numeric(19, 4) not null check (tax >= 0),
  total numeric(19, 4) not null check (total > 0),
  base_total numeric(19, 4) not null check (base_total > 0),
  status text not null default 'issued' check (status in ('draft', 'submitted', 'issued', 'partly_paid', 'paid', 'written_off', 'cancelled')),
  business_line_id uuid,
  entry_id uuid,
  memo text,
  check (total = net + tax),
  check (kind = 'invoice' or original_invoice_id is not null)
);
select core.add_standard_columns('ar.invoice', 'ar.invoice');
create unique index invoice_number on ar.invoice (company_id, number);
select core.add_link('ar.invoice', 'customer_id', 'masterdata.party');
select core.add_link('ar.invoice', 'original_invoice_id', 'ar.invoice');
select core.add_link('ar.invoice', 'business_line_id', 'org.business_line');
select core.add_link('ar.invoice', 'entry_id', 'ledger.entry');
create index invoice_currency_idx on ar.invoice (currency);
create index invoice_due_idx on ar.invoice (company_id, due_date);

create table ar.invoice_line (
  invoice_id uuid not null,
  line_no integer not null,
  description text not null,
  product_id uuid,
  quantity numeric(19, 4) not null check (quantity > 0),
  unit_price numeric(19, 4) not null check (unit_price >= 0),
  discount numeric(19, 4) not null default 0 check (discount >= 0),
  net numeric(19, 4) not null check (net >= 0),
  tax_code text not null references tax.tax_code (key),
  tax_rate numeric(7, 4) not null,
  tax_amount numeric(19, 4) not null check (tax_amount >= 0),
  business_line_id uuid,
  cost_centre_id uuid
);
select core.add_standard_columns('ar.invoice_line', 'ar.invoice');
create unique index invoice_line_no on ar.invoice_line (company_id, invoice_id, line_no);
select core.add_link('ar.invoice_line', 'invoice_id', 'ar.invoice');
select core.add_link('ar.invoice_line', 'product_id', 'masterdata.product');
select core.add_link('ar.invoice_line', 'business_line_id', 'org.business_line');
select core.add_link('ar.invoice_line', 'cost_centre_id', 'org.cost_centre');
create index invoice_line_tax_idx on ar.invoice_line (tax_code);

create table ar.receipt (
  number text not null,
  customer_id uuid not null,
  receipt_date date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text,
  base_amount numeric(19, 4) not null check (base_amount > 0),
  method text not null check (method in ('cash', 'bank_transfer', 'cheque', 'card', 'other')),
  cash_account_id uuid not null,
  reference text,
  status text not null default 'recorded' check (status in ('recorded', 'reversed')),
  entry_id uuid,
  reversal_entry_id uuid
);
select core.add_standard_columns('ar.receipt', 'ar.receipt');
create unique index receipt_number on ar.receipt (company_id, number);
select core.add_link('ar.receipt', 'customer_id', 'masterdata.party');
select core.add_link('ar.receipt', 'cash_account_id', 'ledger.account');
select core.add_link('ar.receipt', 'entry_id', 'ledger.entry');
select core.add_link('ar.receipt', 'reversal_entry_id', 'ledger.entry');
create index receipt_currency_idx on ar.receipt (currency);

create table ar.allocation (
  receipt_id uuid not null,
  invoice_id uuid not null,
  amount numeric(19, 4) not null check (amount > 0),
  allocated_on date not null,
  realised_difference numeric(19, 4) not null default 0,
  entry_id uuid
);
select core.add_standard_columns('ar.allocation', 'ar.allocation');
select core.add_link('ar.allocation', 'receipt_id', 'ar.receipt');
select core.add_link('ar.allocation', 'invoice_id', 'ar.invoice');
select core.add_link('ar.allocation', 'entry_id', 'ledger.entry');

-- Issued documents are fill-once: only the status (and the reversal link) moves (CLAUDE.md rule 3).
create or replace function ar.tg_invoice_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.number, new.customer_id, new.kind, new.original_invoice_id, new.issue_date, new.supply_date, new.due_date, new.currency,
      new.rate_to_base, new.net, new.tax, new.total, new.company_id)
     is distinct from
     (old.number, old.customer_id, old.kind, old.original_invoice_id, old.issue_date, old.supply_date, old.due_date, old.currency,
      old.rate_to_base, old.net, old.tax, old.total, old.company_id)
     or (old.entry_id is not null and (new.entry_id, new.base_total) is distinct from (old.entry_id, old.base_total))
  then
    raise exception 'An issued invoice cannot be edited; issue a credit note' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger invoice_guard before update on ar.invoice for each row execute function ar.tg_invoice_guard();

create or replace function ar.tg_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'allocation' then
    if (new.receipt_id, new.invoice_id, new.amount, new.allocated_on, new.realised_difference, new.company_id)
       is distinct from (old.receipt_id, old.invoice_id, old.amount, old.allocated_on, old.realised_difference, old.company_id) then
      raise exception 'An allocation is never edited; reverse the receipt' using errcode = '42501';
    end if;
    return new;
  end if;
  raise exception 'Invoice lines are never edited' using errcode = '42501';
end $$;
create trigger invoice_line_guard before update on ar.invoice_line for each row execute function ar.tg_line_guard();
create trigger allocation_guard before update on ar.allocation for each row execute function ar.tg_line_guard();

create or replace function ar.tg_receipt_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.number, new.customer_id, new.receipt_date, new.amount, new.currency, new.rate_to_base, new.base_amount, new.cash_account_id, new.company_id)
     is distinct from
     (old.number, old.customer_id, old.receipt_date, old.amount, old.currency, old.rate_to_base, old.base_amount, old.cash_account_id, old.company_id)
     or (old.entry_id is not null and new.entry_id is distinct from old.entry_id)
  then raise exception 'A receipt is never edited; reverse it' using errcode = '42501'; end if;
  return new;
end $$;
create trigger receipt_guard before update on ar.receipt for each row execute function ar.tg_receipt_guard();

-- Open balance of every invoice: total less credit notes and live allocations (§5 rule 4).
create view ar.invoice_open with (security_invoker = true) as
select i.company_id, i.id as invoice_id, i.number, i.customer_id, i.currency, i.issue_date, i.due_date, i.total,
       coalesce((select sum(c.total) from ar.invoice c where c.company_id = i.company_id and c.original_invoice_id = i.id and c.kind = 'credit_note' and c.status <> 'cancelled'), 0) as credited,
       coalesce((select sum(a.amount) from ar.allocation a where a.company_id = i.company_id and a.invoice_id = i.id and a.active), 0) as allocated,
       i.total
         - coalesce((select sum(c.total) from ar.invoice c where c.company_id = i.company_id and c.original_invoice_id = i.id and c.kind = 'credit_note' and c.status <> 'cancelled'), 0)
         - coalesce((select sum(a.amount) from ar.allocation a where a.company_id = i.company_id and a.invoice_id = i.id and a.active), 0) as outstanding
  from ar.invoice i where i.kind <> 'credit_note' and i.status <> 'cancelled' and i.active;
grant select on ar.invoice_open to authenticated, service_role;

-- Unallocated part of a receipt.
create view ar.receipt_open with (security_invoker = true) as
select r.company_id, r.id as receipt_id, r.number, r.customer_id, r.currency, r.amount,
       r.amount - coalesce((select sum(a.amount) from ar.allocation a where a.company_id = r.company_id and a.receipt_id = r.id and a.active), 0) as unallocated
  from ar.receipt r where r.status = 'recorded' and r.active;
grant select on ar.receipt_open to authenticated, service_role;

-- Output tax by code and rate: what the VAT return needs (tax-management.md).
create view ar.tax_by_code with (security_invoker = true) as
select i.company_id, i.issue_date, i.supply_date, i.currency, i.kind, l.tax_code, l.tax_rate,
       sum(l.net) as taxable, sum(l.tax_amount) as tax
  from ar.invoice_line l join ar.invoice i on i.company_id = l.company_id and i.id = l.invoice_id
 where i.status <> 'cancelled'
 group by i.company_id, i.issue_date, i.supply_date, i.currency, i.kind, l.tax_code, l.tax_rate;
grant select on ar.tax_by_code to authenticated, service_role;

-- An allocation never exceeds the receipt or the invoice's open balance, whatever writes it (§5 rule 4).
create or replace function ar.tg_allocation_limits() returns trigger language plpgsql set search_path = '' as $$
declare v_r numeric; v_open numeric; v_rc char(3); v_ic char(3);
begin
  if not new.active then return null; end if;
  select r.unallocated, r.currency into v_r, v_rc from ar.receipt_open r where r.company_id = new.company_id and r.receipt_id = new.receipt_id;
  select i.outstanding, i.currency into v_open, v_ic from ar.invoice_open i where i.company_id = new.company_id and i.invoice_id = new.invoice_id;
  if v_r is null or v_r < 0 then raise exception 'Allocations exceed the receipt' using errcode = '23514'; end if;
  if v_open is null or v_open < 0 then raise exception 'Allocations exceed the invoice balance' using errcode = '23514'; end if;
  if v_rc <> v_ic then raise exception 'A receipt allocates only to invoices in its own currency' using errcode = '23514'; end if;
  return null;
end $$;
create trigger allocation_limits after insert on ar.allocation for each row execute function ar.tg_allocation_limits();

commit;
