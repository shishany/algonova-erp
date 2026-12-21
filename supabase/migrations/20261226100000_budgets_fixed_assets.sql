-- Phase 05 · part 10: budgets and budget control (budgets.md), and fixed assets (fixed-assets.md). Forward-only and
-- additive: two new schemas, no change to an earlier table. Applied locally only; never run against a hosted database.
-- Budgets: budget, versions (original, revised, forecast), lines by account, cost centre, business line and month,
-- dated control settings, exceptions, and the read functions for the check, the comparison, the variance and its drill.
-- Fixed assets: dated categories, the register, the schedule anchors (the depreciation schedule is computed, never
-- stored), monthly runs, revaluations, transfers (also between companies, as an offer the other company accepts),
-- counts, disposals and custody handovers.
begin;

create schema if not exists budget;
grant usage on schema budget to authenticated, service_role;
alter default privileges in schema budget revoke all on tables from anon, authenticated, public;
alter default privileges in schema budget revoke execute on functions from public;
comment on schema budget is 'Budgets and budget control (budgets.md).';

create schema if not exists assets;
grant usage on schema assets to authenticated, service_role;
alter default privileges in schema assets revoke all on tables from anon, authenticated, public;
alter default privileges in schema assets revoke execute on functions from public;
comment on schema assets is 'Fixed assets: register, depreciation, revaluation, transfer, count, disposal (fixed-assets.md).';

-- ===============================================================================================================
-- BUDGETS
-- ===============================================================================================================
create table budget.budget (
  fiscal_year integer not null check (fiscal_year between 2000 and 2100),
  name text not null,
  status text not null default 'open' check (status in ('open', 'closed'))
);
select core.add_standard_columns('budget.budget', 'budget.budget');
create unique index budget_year on budget.budget (company_id, fiscal_year) where active;

create table budget.version (
  budget_id uuid not null,
  kind text not null check (kind in ('original', 'revised', 'forecast')),
  number integer not null check (number > 0),
  valid_from date not null,
  rate_date date not null,
  status text not null default 'draft' check (status in ('draft', 'approved', 'superseded')),
  revises_version_id uuid,
  approved_by uuid,
  approved_at timestamptz,
  note text,
  check (kind <> 'revised' or revises_version_id is not null),
  check (status = 'draft' or approved_by is not null)
);
select core.add_standard_columns('budget.version', 'budget.version');
create unique index version_number on budget.version (company_id, budget_id, number);
-- One original per budget; a forecast is never used for control.
create unique index version_original on budget.version (company_id, budget_id) where kind = 'original' and active;
select core.add_link('budget.version', 'budget_id', 'budget.budget');
select core.add_link('budget.version', 'revises_version_id', 'budget.version');

create table budget.line (
  version_id uuid not null,
  account_id uuid not null,
  cost_centre_id uuid,
  business_line_id uuid,
  project_id uuid,
  branch_id uuid,
  period_no integer not null check (period_no between 1 and 13),
  amount numeric(19, 4) not null check (amount >= 0),
  currency char(3) not null references core.currency (code),
  amount_tx numeric(19, 4) not null check (amount_tx >= 0),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  rate_date date,
  rate_source text
);
-- The row-scope policies below replace the standard ones: a cost centre owner reads and edits only their own lines.
select core.add_standard_columns('budget.line', 'budget.line', false, null, 'created_by', false);
select core.add_link('budget.line', 'version_id', 'budget.version');
select core.add_link('budget.line', 'account_id', 'ledger.account');
select core.add_link('budget.line', 'cost_centre_id', 'org.cost_centre');
select core.add_link('budget.line', 'business_line_id', 'org.business_line');
select core.add_link('budget.line', 'project_id', 'org.project');
select core.add_link('budget.line', 'branch_id', 'core.branch');
create index line_currency_idx on budget.line (currency);
-- One line per key and month in a version (null dimensions count as "none").
create unique index line_key on budget.line (
  company_id, version_id, account_id,
  coalesce(cost_centre_id, '00000000-0000-0000-0000-000000000000'::uuid),
  coalesce(business_line_id, '00000000-0000-0000-0000-000000000000'::uuid),
  coalesce(project_id, '00000000-0000-0000-0000-000000000000'::uuid),
  coalesce(branch_id, '00000000-0000-0000-0000-000000000000'::uuid),
  period_no) where active;

-- The cost centres a person answers for: the responsible party of the centre is an employee linked to their sign-in.
create or replace function budget.my_cost_centres(p_company uuid) returns setof uuid
language sql stable security definer set search_path = '' as $$
  select c.id from org.cost_centre c
    join masterdata.party_role r on r.company_id = c.company_id and r.party_id = c.responsible_party_id
   where c.company_id = p_company and c.active and r.active and r.role = 'employee' and r.user_id = auth.uid()
$$;
revoke all on function budget.my_cost_centres(uuid) from public;
grant execute on function budget.my_cost_centres(uuid) to authenticated, service_role;

create policy company_read on budget.line for select to authenticated using (
  company_id = (select core.current_company_id())
  and ((select core.has_permission(core.current_company_id(), 'budget.line.view'))
       or ((select core.has_permission(core.current_company_id(), 'budget.line.view_own'))
           and cost_centre_id in (select budget.my_cost_centres(company_id)))));
create policy company_insert on budget.line for insert to authenticated with check (
  (select core.in_command())
  and company_id = (select core.current_company_id())
  and ((select core.has_permission(core.current_company_id(), 'budget.line.create'))
       or ((select core.has_permission(core.current_company_id(), 'budget.line.create_own'))
           and cost_centre_id in (select budget.my_cost_centres(company_id)))));
create policy company_update on budget.line for update to authenticated
  using (
    (select core.in_command())
    and company_id = (select core.current_company_id())
    and ((select core.has_permission(core.current_company_id(), 'budget.line.edit'))
         or (select core.has_permission(core.current_company_id(), 'budget.line.deactivate'))
         or ((select core.has_permission(core.current_company_id(), 'budget.line.edit_own'))
             and cost_centre_id in (select budget.my_cost_centres(company_id)))))
  with check (
    company_id = (select core.current_company_id())
    and ((select core.has_permission(core.current_company_id(), 'budget.line.edit'))
         or (select core.has_permission(core.current_company_id(), 'budget.line.deactivate'))
         or cost_centre_id in (select budget.my_cost_centres(company_id))));

-- Control settings: dated configuration with a source (§4, §5 rule 5). The class is the account type.
create table budget.control_setting (
  account_type text not null check (account_type in ('asset', 'liability', 'equity', 'income', 'expense')),
  mode text not null check (mode in ('none', 'warn', 'block')),
  period_basis text not null default 'monthly' check (period_basis in ('monthly', 'quarterly', 'annual')),
  valid_from date not null,
  source_ref text not null check (length(btrim(source_ref)) > 0)
);
select core.add_standard_columns('budget.control_setting', 'budget.control_setting');
create unique index control_setting_key on budget.control_setting (company_id, account_type, valid_from) where active;

-- A budget exception: asked for and approved before a document that goes over a blocking budget is entered.
create table budget.exception (
  account_id uuid not null,
  cost_centre_id uuid,
  business_line_id uuid,
  doc_date date not null,
  amount_over numeric(19, 4) not null check (amount_over > 0),
  reason text not null check (length(btrim(reason)) >= 3),
  state text not null default 'requested' check (state in ('requested', 'approved', 'rejected', 'used')),
  decided_by uuid,
  decided_at timestamptz,
  decision_note text,
  used_bill_id uuid
);
select core.add_standard_columns('budget.exception', 'budget.exception');
select core.add_link('budget.exception', 'account_id', 'ledger.account');
select core.add_link('budget.exception', 'cost_centre_id', 'org.cost_centre');
select core.add_link('budget.exception', 'business_line_id', 'org.business_line');
select core.add_link('budget.exception', 'used_bill_id', 'ap.bill');
create index exception_state_idx on budget.exception (company_id, state);

create or replace function budget.tg_version_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status <> 'draft' and (new.budget_id, new.kind, new.number, new.valid_from, new.rate_date, new.revises_version_id, new.company_id)
     is distinct from (old.budget_id, old.kind, old.number, old.valid_from, old.rate_date, old.revises_version_id, old.company_id)
  then raise exception 'An approved version is immutable; make a revision' using errcode = '42501'; end if;
  if new.status <> old.status and not (
       (old.status = 'draft' and new.status = 'approved') or (old.status = 'approved' and new.status = 'superseded'))
  then raise exception 'A version cannot go from % to %', old.status, new.status using errcode = '23514'; end if;
  return new;
end $$;
create trigger version_guard before update on budget.version for each row execute function budget.tg_version_guard();

-- Lines belong to a draft version only; the cost centre must be valid in the line's month (§5 rule 2). An
-- unconfirmed cost centre is accepted and shown as flagged by the variance (§5 rule 6).
create or replace function budget.tg_line_guard() returns trigger language plpgsql security definer set search_path = '' as $$
declare v budget.version; b budget.budget; p ledger.period; cc org.cost_centre;
begin
  select * into v from budget.version where company_id = new.company_id and id = new.version_id;
  if v.status <> 'draft' then
    raise exception 'The lines of an approved version cannot change; make a revision' using errcode = '42501';
  end if;
  if tg_op = 'UPDATE' and new.version_id <> old.version_id then
    raise exception 'A line stays in its version' using errcode = '42501';
  end if;
  select * into b from budget.budget where company_id = new.company_id and id = v.budget_id;
  select * into p from ledger.period where company_id = new.company_id and fiscal_year = b.fiscal_year and no = new.period_no and active;
  if p.id is null then raise exception 'There is no period % in fiscal year %', new.period_no, b.fiscal_year using errcode = '23514'; end if;
  if new.cost_centre_id is not null then
    select * into cc from org.cost_centre where company_id = new.company_id and id = new.cost_centre_id;
    if cc.valid_from > p.ends_on or (cc.valid_to is not null and cc.valid_to < p.starts_on) then
      raise exception 'The cost centre % is not valid in that period', cc.code using errcode = '23514';
    end if;
  end if;
  return new;
end $$;
create trigger line_guard before insert or update on budget.line for each row execute function budget.tg_line_guard();

create or replace function budget.tg_exception_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.account_id, new.cost_centre_id, new.business_line_id, new.doc_date, new.amount_over, new.reason, new.company_id)
     is distinct from (old.account_id, old.cost_centre_id, old.business_line_id, old.doc_date, old.amount_over, old.reason, old.company_id)
  then raise exception 'A budget exception is never edited' using errcode = '42501'; end if;
  if new.state <> old.state and not (
       (old.state = 'requested' and new.state in ('approved', 'rejected')) or (old.state = 'approved' and new.state = 'used'))
  then raise exception 'An exception cannot go from % to %', old.state, new.state using errcode = '23514'; end if;
  return new;
end $$;
create trigger exception_guard before update on budget.exception for each row execute function budget.tg_exception_guard();

-- The version in force on a date: the highest approved (or superseded) original or revision whose date has come.
create or replace function budget.active_version(p_company uuid, p_date date) returns uuid
language sql stable security definer set search_path = '' as $$
  select v.id from budget.version v
    join budget.budget b on b.company_id = v.company_id and b.id = v.budget_id and b.active
   where v.company_id = p_company and v.active and v.status in ('approved', 'superseded') and v.kind <> 'forecast'
     and v.valid_from <= p_date
     and b.fiscal_year = (select fiscal_year from ledger.period where company_id = p_company and active and p_date between starts_on and ends_on limit 1)
   order by v.number desc limit 1
$$;
revoke all on function budget.active_version(uuid, date) from public;
grant execute on function budget.active_version(uuid, date) to authenticated, service_role;

-- The control check (budgets.md §3.3, §5 rule 3): available = budget − actual − commitments over the period range of
-- the setting's basis, for one account, cost centre and business line. A key with no budget line is not controlled.
-- Bills post to the ledger when they are approved, so an approved unpaid bill is already in the actual; a commitment is
-- an expense claim approved by its manager and not yet by finance (the claim being checked is excluded).
create or replace function budget.check_line(p_company uuid, p_account uuid, p_cc uuid, p_bl uuid, p_date date, p_amount numeric,
                                             p_exclude_claim uuid default null)
returns table (ctl_mode text, ctl_basis text, ver_id uuid, bud_amount numeric, act_amount numeric, commit_amount numeric,
               avail_amount numeric, over_amount numeric)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_acc ledger.account; v_set budget.control_setting; v_ver uuid; v_per ledger.period; v_lo integer; v_hi integer;
  v_n integer; v_bud numeric; v_act numeric; v_com numeric; v_from date; v_to date;
begin
  if auth.uid() is not null and p_company <> core.current_company_id() then
    raise exception 'Not your company' using errcode = '42501';
  end if;
  select * into v_acc from ledger.account where company_id = p_company and id = p_account;
  select * into v_set from budget.control_setting
   where company_id = p_company and account_type = v_acc.type and active and valid_from <= p_date
   order by valid_from desc limit 1;
  select * into v_per from ledger.period where company_id = p_company and active and p_date between starts_on and ends_on limit 1;
  v_ver := budget.active_version(p_company, p_date);
  if v_set.id is null or v_set.mode = 'none' or v_ver is null or v_per.id is null then
    return query select 'none'::text, null::text, v_ver, 0::numeric, 0::numeric, 0::numeric, 0::numeric, 0::numeric;
    return;
  end if;
  if v_set.period_basis = 'monthly' then v_lo := v_per.no; v_hi := v_per.no;
  elsif v_set.period_basis = 'quarterly' then v_lo := ((v_per.no - 1) / 3) * 3 + 1; v_hi := v_lo + 2;
  else v_lo := 1; v_hi := 13; end if;
  select count(*), coalesce(sum(l.amount), 0) into v_n, v_bud from budget.line l
   where l.company_id = p_company and l.version_id = v_ver and l.active and l.account_id = p_account
     and l.period_no between v_lo and v_hi
     and l.cost_centre_id is not distinct from p_cc and l.business_line_id is not distinct from p_bl;
  if v_n = 0 then
    return query select 'none'::text, v_set.period_basis, v_ver, 0::numeric, 0::numeric, 0::numeric, 0::numeric, 0::numeric;
    return;
  end if;
  select min(starts_on), max(ends_on) into v_from, v_to from ledger.period
   where company_id = p_company and active and fiscal_year = v_per.fiscal_year and no between v_lo and v_hi;
  select coalesce(sum(case when v_acc.normal_side = 'debit' then l.debit - l.credit else l.credit - l.debit end), 0) into v_act
    from ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
    join ledger.period pe on pe.company_id = e.company_id and pe.id = e.period_id
   where l.company_id = p_company and l.account_id = p_account and pe.fiscal_year = v_per.fiscal_year and pe.no between v_lo and v_hi
     and l.cost_centre_id is not distinct from p_cc and l.business_line_id is not distinct from p_bl;
  select coalesce(sum(cl.net), 0) into v_com from ap.claim_line cl join ap.claim c on c.company_id = cl.company_id and c.id = cl.claim_id
   where cl.company_id = p_company and cl.active and c.status = 'manager_approved' and cl.account_id = p_account
     and (p_exclude_claim is null or c.id <> p_exclude_claim)
     and cl.expense_date between v_from and v_to
     and cl.cost_centre_id is not distinct from p_cc and cl.business_line_id is not distinct from p_bl;
  return query select v_set.mode, v_set.period_basis, v_ver, v_bud, v_act, v_com, v_bud - v_act - v_com,
                      greatest(p_amount - (v_bud - v_act - v_com), 0);
end $$;
revoke all on function budget.check_line(uuid, uuid, uuid, uuid, date, numeric, uuid) from public;
grant execute on function budget.check_line(uuid, uuid, uuid, uuid, date, numeric, uuid) to authenticated, service_role;

-- An approved exception is spent once, by the bill it let through.
create or replace function budget.use_exception(p_company uuid, p_exception uuid, p_bill uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null and p_company <> core.current_company_id() then
    raise exception 'Not your company' using errcode = '42501';
  end if;
  update budget.exception set state = 'used', used_bill_id = p_bill
   where company_id = p_company and id = p_exception and state = 'approved';
  if not found then raise exception 'The budget exception is not approved, or already used' using errcode = 'P0001'; end if;
end $$;
revoke all on function budget.use_exception(uuid, uuid, uuid) from public;
grant execute on function budget.use_exception(uuid, uuid, uuid) to authenticated, service_role;

-- Does an approved, unused exception cover this key and this overspend? Asked by the bill's command, whose user need
-- not be allowed to read exceptions.
create or replace function budget.exception_covers(p_company uuid, p_exception uuid, p_account uuid, p_cc uuid, p_bl uuid, p_over numeric)
returns boolean language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and p_company <> core.current_company_id() then
    raise exception 'Not your company' using errcode = '42501';
  end if;
  return exists (select 1 from budget.exception x
                  where x.company_id = p_company and x.id = p_exception and x.active and x.state = 'approved'
                    and x.account_id = p_account and x.cost_centre_id is not distinct from p_cc
                    and x.business_line_id is not distinct from p_bl and x.amount_over >= p_over);
end $$;
revoke all on function budget.exception_covers(uuid, uuid, uuid, uuid, uuid, numeric) from public;
grant execute on function budget.exception_covers(uuid, uuid, uuid, uuid, uuid, numeric) to authenticated, service_role;

-- Two versions side by side by line (§10 check 4).
create or replace function budget.compare(p_company uuid, p_a uuid, p_b uuid)
returns table (account_id uuid, cost_centre_id uuid, business_line_id uuid, period_no integer, amount_a numeric, amount_b numeric, change numeric)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'budget.line.view') then
    raise exception 'No permission to compare budgets' using errcode = '42501';
  end if;
  return query
  with a as (select l.account_id, l.cost_centre_id, l.business_line_id, l.period_no, sum(l.amount) as amt from budget.line l
              where l.company_id = p_company and l.version_id = p_a and l.active group by 1, 2, 3, 4),
       b as (select l.account_id, l.cost_centre_id, l.business_line_id, l.period_no, sum(l.amount) as amt from budget.line l
              where l.company_id = p_company and l.version_id = p_b and l.active group by 1, 2, 3, 4)
  select coalesce(a.account_id, b.account_id), coalesce(a.cost_centre_id, b.cost_centre_id),
         coalesce(a.business_line_id, b.business_line_id), coalesce(a.period_no, b.period_no),
         coalesce(a.amt, 0), coalesce(b.amt, 0), coalesce(b.amt, 0) - coalesce(a.amt, 0)
    from a full join b on a.account_id = b.account_id and a.period_no = b.period_no
     and a.cost_centre_id is not distinct from b.cost_centre_id and a.business_line_id is not distinct from b.business_line_id
   order by 1, 2, 3, 4;
end $$;
revoke all on function budget.compare(uuid, uuid, uuid) from public;
grant execute on function budget.compare(uuid, uuid, uuid) to authenticated, service_role;

-- Actual against a version, by account, cost centre, business line and month, in the base currency (§3.4). A cost
-- centre owner sees only their own cost centres. `unconfirmed` flags a cost centre the finance team has not confirmed.
create or replace function budget.variance(p_company uuid, p_version uuid)
returns table (account_id uuid, cost_centre_id uuid, business_line_id uuid, period_no integer, budget_amount numeric,
               actual_amount numeric, variance numeric, unconfirmed boolean)
language plpgsql stable security definer set search_path = '' as $$
declare v_all boolean; v_own boolean; v_year integer;
begin
  v_all := core.has_permission(p_company, 'budget.line.view');
  v_own := core.has_permission(p_company, 'budget.line.view_own');
  if auth.uid() is not null and not v_all and not v_own then
    raise exception 'No permission to read budget variances' using errcode = '42501';
  end if;
  select b.fiscal_year into v_year from budget.version v join budget.budget b on b.company_id = v.company_id and b.id = v.budget_id
   where v.company_id = p_company and v.id = p_version;
  return query
  with bud as (
    select l.account_id, l.cost_centre_id, l.business_line_id, l.period_no, sum(l.amount) as amt from budget.line l
     where l.company_id = p_company and l.version_id = p_version and l.active group by 1, 2, 3, 4),
  act as (
    select l.account_id, l.cost_centre_id, l.business_line_id, pe.no as period_no,
           sum(case when a.normal_side = 'debit' then l.debit - l.credit else l.credit - l.debit end) as amt
      from ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
      join ledger.period pe on pe.company_id = e.company_id and pe.id = e.period_id
      join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
     where l.company_id = p_company and pe.fiscal_year = v_year and a.type in ('income', 'expense')
       and exists (select 1 from bud b2 where b2.account_id = l.account_id)
     group by 1, 2, 3, 4)
  select coalesce(bud.account_id, act.account_id), coalesce(bud.cost_centre_id, act.cost_centre_id),
         coalesce(bud.business_line_id, act.business_line_id), coalesce(bud.period_no, act.period_no),
         coalesce(bud.amt, 0), coalesce(act.amt, 0), coalesce(act.amt, 0) - coalesce(bud.amt, 0),
         coalesce((select cc.confirmation <> 'confirmed' from org.cost_centre cc
                    where cc.company_id = p_company and cc.id = coalesce(bud.cost_centre_id, act.cost_centre_id)), false)
    from bud full join act on bud.account_id = act.account_id and bud.period_no = act.period_no
     and bud.cost_centre_id is not distinct from act.cost_centre_id and bud.business_line_id is not distinct from act.business_line_id
   where v_all or coalesce(bud.cost_centre_id, act.cost_centre_id) in (select budget.my_cost_centres(p_company))
   order by 1, 2, 3, 4;
end $$;
revoke all on function budget.variance(uuid, uuid) from public;
grant execute on function budget.variance(uuid, uuid) to authenticated, service_role;

-- Every cell drills to the ledger lines behind it (§10 check 6).
create or replace function budget.variance_drill(p_company uuid, p_account uuid, p_cc uuid, p_bl uuid, p_fiscal_year integer, p_period_no integer)
returns table (line_id uuid, entry_id uuid, entry_number text, entry_date date, debit numeric, credit numeric, description text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null
     and not (core.has_permission(p_company, 'budget.line.view') or
              (core.has_permission(p_company, 'budget.line.view_own') and p_cc in (select budget.my_cost_centres(p_company)))) then
    raise exception 'No permission to drill into this budget cell' using errcode = '42501';
  end if;
  return query
  select l.id, e.id, e.number, e.entry_date, l.debit, l.credit, l.description
    from ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
    join ledger.period pe on pe.company_id = e.company_id and pe.id = e.period_id
   where l.company_id = p_company and l.account_id = p_account and pe.fiscal_year = p_fiscal_year and pe.no = p_period_no
     and l.cost_centre_id is not distinct from p_cc and l.business_line_id is not distinct from p_bl
   order by e.entry_date, e.number, l.line_no;
end $$;
revoke all on function budget.variance_drill(uuid, uuid, uuid, uuid, integer, integer) from public;
grant execute on function budget.variance_drill(uuid, uuid, uuid, uuid, integer, integer) to authenticated, service_role;

-- ===============================================================================================================
-- FIXED ASSETS
-- ===============================================================================================================
-- Categories are dated configuration: a change is a new row from a new date, so assets keep the terms they started with.
create table assets.category (
  code text not null,
  name_en text not null,
  name_ar text not null,
  method text not null check (method in ('straight_line', 'reducing_balance')),
  life_months integer check (life_months is null or life_months > 0),
  rate numeric(7, 4) check (rate is null or (rate > 0 and rate <= 100)),
  residual_pct numeric(5, 2) not null default 0 check (residual_pct >= 0 and residual_pct < 100),
  asset_account_id uuid not null,
  accumulated_account_id uuid not null,
  expense_account_id uuid not null,
  gain_loss_account_id uuid not null,
  reserve_account_id uuid not null,
  capitalisation_threshold numeric(19, 4) not null check (capitalisation_threshold >= 0),
  threshold_source text not null check (length(btrim(threshold_source)) > 0),
  valid_from date not null,
  check ((method = 'straight_line' and life_months is not null) or (method = 'reducing_balance' and rate is not null))
);
select core.add_standard_columns('assets.category', 'assets.category');
create unique index category_key on assets.category (company_id, code, valid_from) where active;
select core.add_link('assets.category', 'asset_account_id', 'ledger.account');
select core.add_link('assets.category', 'accumulated_account_id', 'ledger.account');
select core.add_link('assets.category', 'expense_account_id', 'ledger.account');
select core.add_link('assets.category', 'gain_loss_account_id', 'ledger.account');
select core.add_link('assets.category', 'reserve_account_id', 'ledger.account');

create table assets.asset (
  number text not null,
  category_id uuid not null,
  name_en text not null,
  name_ar text not null,
  serial text,
  bill_id uuid,
  bill_line_id uuid,
  origin text not null default 'manual' check (origin in ('bill', 'opening', 'manual', 'transfer')),
  cost numeric(19, 4) not null check (cost > 0),
  cost_tx numeric(19, 4) not null check (cost_tx > 0),
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(18, 9) not null default 1 check (rate_to_base > 0),
  residual numeric(19, 4) not null default 0 check (residual >= 0),
  opening_accumulated numeric(19, 4) not null default 0 check (opening_accumulated >= 0),
  in_service_on date not null,
  depreciation_from date not null,
  remaining_months integer check (remaining_months is null or remaining_months > 0),
  status text not null default 'draft' check (status in ('draft', 'in_service', 'disposed')),
  location text,
  custodian_party_id uuid,
  cost_centre_id uuid,
  business_line_id uuid,
  project_id uuid,
  branch_id uuid,
  activated_on date,
  disposed_on date,
  check (residual + opening_accumulated <= cost),
  check (status <> 'disposed' or disposed_on is not null)
);
select core.add_standard_columns('assets.asset', 'assets.asset');
create unique index asset_number on assets.asset (company_id, number);
-- A bill line becomes one asset, once (§10 check 1).
create unique index asset_bill_line on assets.asset (company_id, bill_line_id) where bill_line_id is not null;
select core.add_link('assets.asset', 'category_id', 'assets.category');
select core.add_link('assets.asset', 'bill_id', 'ap.bill');
select core.add_link('assets.asset', 'bill_line_id', 'ap.bill_line');
select core.add_link('assets.asset', 'custodian_party_id', 'masterdata.party');
select core.add_link('assets.asset', 'cost_centre_id', 'org.cost_centre');
select core.add_link('assets.asset', 'business_line_id', 'org.business_line');
select core.add_link('assets.asset', 'project_id', 'org.project');
select core.add_link('assets.asset', 'branch_id', 'core.branch');
create index asset_currency_idx on assets.asset (currency);
create index asset_status_idx on assets.asset (company_id, status);

-- The schedule restarts at an anchor: the start, a revaluation, or a change of life. Never edited; a later anchor
-- applies from its month on, so earlier months are never recalculated (§3.2 step 2).
create table assets.schedule_anchor (
  asset_id uuid not null,
  from_month date not null check (from_month = date_trunc('month', from_month)::date),
  nbv numeric(19, 4) not null check (nbv >= 0),
  months integer check (months is null or months > 0),
  kind text not null check (kind in ('start', 'revaluation', 'life_change')),
  reason text
);
select core.add_standard_columns('assets.schedule_anchor', 'assets.asset');
create unique index anchor_key on assets.schedule_anchor (company_id, asset_id, from_month);
select core.add_link('assets.schedule_anchor', 'asset_id', 'assets.asset');

create table assets.depreciation_run (
  period_id uuid not null,
  month date not null,
  status text not null default 'posted' check (status in ('posted', 'blocked', 'reversed')),
  total numeric(19, 4) not null default 0 check (total >= 0),
  asset_count integer not null default 0,
  entry_id uuid,
  reversal_entry_id uuid,
  reason text
);
select core.add_standard_columns('assets.depreciation_run', 'assets.depreciation');
-- One live run per period: posted once, or waiting in the worklist (§10 check 3).
create unique index run_period on assets.depreciation_run (company_id, period_id) where active and status in ('posted', 'blocked');
select core.add_link('assets.depreciation_run', 'period_id', 'ledger.period');
select core.add_link('assets.depreciation_run', 'entry_id', 'ledger.entry');
select core.add_link('assets.depreciation_run', 'reversal_entry_id', 'ledger.entry');

create table assets.depreciation_row (
  run_id uuid not null,
  asset_id uuid not null,
  month date not null,
  amount numeric(19, 4) not null check (amount > 0),
  accumulated numeric(19, 4) not null,
  cost_centre_id uuid,
  business_line_id uuid,
  project_id uuid,
  branch_id uuid,
  reversed boolean not null default false
);
select core.add_standard_columns('assets.depreciation_row', 'assets.depreciation');
create unique index row_run_asset on assets.depreciation_row (company_id, run_id, asset_id);
-- An asset depreciates once a month, whatever writes the rows.
create unique index row_asset_month on assets.depreciation_row (company_id, asset_id, month) where not reversed;
select core.add_link('assets.depreciation_row', 'run_id', 'assets.depreciation_run');
select core.add_link('assets.depreciation_row', 'asset_id', 'assets.asset');
select core.add_link('assets.depreciation_row', 'cost_centre_id', 'org.cost_centre');
select core.add_link('assets.depreciation_row', 'business_line_id', 'org.business_line');

create table assets.revaluation (
  asset_id uuid not null,
  effective_month date not null check (effective_month = date_trunc('month', effective_month)::date),
  old_value numeric(19, 4) not null,
  new_value numeric(19, 4) not null check (new_value >= 0),
  difference numeric(19, 4) not null,
  new_life_months integer check (new_life_months is null or new_life_months > 0),
  reason text not null check (length(btrim(reason)) >= 3),
  entry_id uuid,
  approved_by uuid not null
);
select core.add_standard_columns('assets.revaluation', 'assets.revaluation');
select core.add_link('assets.revaluation', 'asset_id', 'assets.asset');
select core.add_link('assets.revaluation', 'entry_id', 'ledger.entry');

-- A transfer of location, cost centre, branch or custodian from a date; a transfer to another company is an offer
-- the other company accepts (the pair meets only here, through assets.my_offers and assets.offer_accept).
create table assets.transfer (
  asset_id uuid not null,
  kind text not null check (kind in ('internal', 'company')),
  effective_date date not null,
  from_location text,
  to_location text,
  from_cost_centre_id uuid,
  to_cost_centre_id uuid,
  from_business_line_id uuid,
  to_business_line_id uuid,
  from_branch_id uuid,
  to_branch_id uuid,
  from_custodian_party_id uuid,
  to_custodian_party_id uuid,
  note text,
  to_company_id uuid references core.company (id),
  gross_cost numeric(19, 4),
  accumulated numeric(19, 4),
  nbv numeric(19, 4),
  currency char(3) references core.currency (code),
  remaining_months integer,
  state text not null default 'done' check (state in ('done', 'offered', 'accepted')),
  entry_id uuid,
  buyer_asset_id uuid,
  check (kind = 'internal' or (to_company_id is not null and gross_cost is not null and nbv is not null and currency is not null and entry_id is not null)),
  check (kind = 'company' or state = 'done')
);
select core.add_standard_columns('assets.transfer', 'assets.transfer');
select core.add_link('assets.transfer', 'asset_id', 'assets.asset');
select core.add_link('assets.transfer', 'entry_id', 'ledger.entry');
create index transfer_target_idx on assets.transfer (to_company_id) where kind = 'company';

create table assets.disposal (
  asset_id uuid not null,
  disposed_on date not null,
  kind text not null check (kind in ('sale', 'scrap')),
  proceeds numeric(19, 4) not null default 0 check (proceeds >= 0),
  invoice_id uuid,
  nbv numeric(19, 4) not null,
  gain_loss numeric(19, 4) not null,
  entry_id uuid not null,
  check (kind = 'sale' or proceeds = 0),
  check (kind = 'scrap' or invoice_id is not null)
);
select core.add_standard_columns('assets.disposal', 'assets.disposal');
create unique index disposal_asset on assets.disposal (company_id, asset_id) where active;
select core.add_link('assets.disposal', 'asset_id', 'assets.asset');
select core.add_link('assets.disposal', 'invoice_id', 'ar.invoice');
select core.add_link('assets.disposal', 'entry_id', 'ledger.entry');

create table assets.handover (
  asset_id uuid not null,
  from_party_id uuid,
  to_party_id uuid not null,
  handed_on date not null,
  note text
);
select core.add_standard_columns('assets.handover', 'assets.handover');
select core.add_link('assets.handover', 'asset_id', 'assets.asset');
select core.add_link('assets.handover', 'from_party_id', 'masterdata.party');
select core.add_link('assets.handover', 'to_party_id', 'masterdata.party');

create table assets.count_session (
  location text not null,
  counted_on date not null,
  status text not null default 'open' check (status in ('open', 'completed')),
  completed_at timestamptz
);
select core.add_standard_columns('assets.count_session', 'assets.count');

create table assets.count_line (
  session_id uuid not null,
  asset_id uuid not null,
  expected boolean not null default true,
  found_state text not null default 'pending' check (found_state in ('pending', 'found', 'missing', 'extra', 'damaged')),
  resolved boolean not null default false,
  note text
);
select core.add_standard_columns('assets.count_line', 'assets.count');
create unique index count_line_key on assets.count_line (company_id, session_id, asset_id);
select core.add_link('assets.count_line', 'session_id', 'assets.count_session');
select core.add_link('assets.count_line', 'asset_id', 'assets.asset');

-- Guards: facts stay, states follow their lifecycle, posted runs are reversed and never edited.
create or replace function assets.tg_asset_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.category_id, new.number, new.origin, new.company_id) is distinct from (old.category_id, old.number, old.origin, old.company_id) then
    raise exception 'An asset keeps its category, number and origin' using errcode = '42501';
  end if;
  if old.status <> 'draft' and (new.cost, new.cost_tx, new.currency, new.rate_to_base, new.residual, new.opening_accumulated,
       new.in_service_on, new.depreciation_from, new.bill_id, new.bill_line_id)
     is distinct from (old.cost, old.cost_tx, old.currency, old.rate_to_base, old.residual, old.opening_accumulated,
       old.in_service_on, old.depreciation_from, old.bill_id, old.bill_line_id) then
    raise exception 'An activated asset keeps its cost and dates; changes are a revaluation' using errcode = '42501';
  end if;
  if new.status <> old.status and not (
       (old.status = 'draft' and new.status = 'in_service') or (old.status = 'in_service' and new.status = 'disposed'))
  then raise exception 'An asset cannot go from % to %', old.status, new.status using errcode = '23514'; end if;
  return new;
end $$;
create trigger asset_guard before update on assets.asset for each row execute function assets.tg_asset_guard();

create or replace function assets.tg_immutable_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'schedule_anchor' or tg_table_name = 'revaluation' or tg_table_name = 'disposal' or tg_table_name = 'handover' then
    if to_jsonb(new) - array['updated_at', 'updated_by', 'version', 'active'] is distinct from to_jsonb(old) - array['updated_at', 'updated_by', 'version', 'active'] then
      raise exception 'A %.% record is never edited', tg_table_schema, tg_table_name using errcode = '42501';
    end if;
  elsif tg_table_name = 'depreciation_row' then
    if (new.run_id, new.asset_id, new.month, new.amount, new.accumulated, new.company_id)
       is distinct from (old.run_id, old.asset_id, old.month, old.amount, old.accumulated, old.company_id) or (old.reversed and not new.reversed) then
      raise exception 'A depreciation row is never edited; reverse the run' using errcode = '42501';
    end if;
  elsif tg_table_name = 'depreciation_run' then
    if (new.period_id, new.month, new.company_id) is distinct from (old.period_id, old.month, old.company_id)
       or (old.status = 'posted' and (new.total, new.asset_count, new.entry_id) is distinct from (old.total, old.asset_count, old.entry_id) and old.entry_id is not null)
       or (new.status <> old.status and not ((old.status = 'blocked' and new.status = 'posted') or (old.status = 'posted' and new.status = 'reversed') or (old.status = 'blocked' and new.status = 'reversed')))
    then raise exception 'A posted depreciation run is reversed, never edited' using errcode = '42501'; end if;
  elsif tg_table_name = 'transfer' then
    if (new.asset_id, new.kind, new.effective_date, new.to_company_id, new.gross_cost, new.accumulated, new.nbv, new.currency, new.entry_id, new.company_id)
       is distinct from (old.asset_id, old.kind, old.effective_date, old.to_company_id, old.gross_cost, old.accumulated, old.nbv, old.currency, old.entry_id, old.company_id)
       or (new.state <> old.state and not (old.state = 'offered' and new.state = 'accepted'))
    then raise exception 'A transfer is never edited' using errcode = '42501'; end if;
  end if;
  return new;
end $$;
create trigger anchor_guard before update on assets.schedule_anchor for each row execute function assets.tg_immutable_guard();
create trigger revaluation_guard before update on assets.revaluation for each row execute function assets.tg_immutable_guard();
create trigger disposal_guard before update on assets.disposal for each row execute function assets.tg_immutable_guard();
create trigger handover_guard before update on assets.handover for each row execute function assets.tg_immutable_guard();
create trigger row_guard before update on assets.depreciation_row for each row execute function assets.tg_immutable_guard();
create trigger run_guard before update on assets.depreciation_run for each row execute function assets.tg_immutable_guard();
create trigger transfer_guard before update on assets.transfer for each row execute function assets.tg_immutable_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- The schedule (§5 rule 2), computed from the anchors; nothing about it is stored, so it can never drift.
--   straight line: (value − residual) ÷ months, the last month takes the remainder
--   reducing balance: value at the start of the month × rate ÷ 12, never below the residual
-- Rounded to the decimals of the company's base currency.
create or replace function assets.schedule(p_company uuid, p_asset uuid)
returns table (month date, amount numeric, accumulated numeric, nbv numeric)
language plpgsql stable security definer set search_path = '' as $$
declare
  a assets.asset; c assets.category; k record; v_dec integer; v_end date; v_m date; v_nbv numeric; v_acc numeric;
  v_amt numeric; v_per numeric; v_i integer; v_total numeric; v_n integer;
begin
  if auth.uid() is not null and p_company <> core.current_company_id() then
    raise exception 'Not your company' using errcode = '42501';
  end if;
  select * into a from assets.asset where company_id = p_company and id = p_asset;
  if a.id is null then return; end if;
  select * into c from assets.category where company_id = p_company and id = a.category_id;
  select decimals::integer into v_dec from core.currency where code = (select base_currency from core.company where id = p_company);
  v_acc := a.opening_accumulated;
  for k in select an.* from assets.schedule_anchor an where an.company_id = p_company and an.asset_id = p_asset and an.active order by an.from_month loop
    v_end := coalesce((select min(n2.from_month) from assets.schedule_anchor n2
                        where n2.company_id = p_company and n2.asset_id = p_asset and n2.active and n2.from_month > k.from_month), date '9999-12-01');
    v_nbv := k.nbv;
    v_m := k.from_month;
    v_i := 0;
    if c.method = 'straight_line' then
      v_n := coalesce(k.months, c.life_months);
      v_total := greatest(k.nbv - a.residual, 0);
      v_per := round(v_total / v_n, v_dec);
      while v_i < v_n and v_m < v_end loop
        v_amt := case when v_i = v_n - 1 then v_total - v_per * (v_n - 1) else v_per end;
        v_nbv := v_nbv - v_amt; v_acc := v_acc + v_amt;
        if v_amt > 0 then month := v_m; amount := v_amt; accumulated := v_acc; nbv := v_nbv; return next; end if;
        v_i := v_i + 1; v_m := (v_m + interval '1 month')::date;
      end loop;
    else
      while v_i < 600 and v_m < v_end and v_nbv > a.residual loop
        v_amt := least(round(v_nbv * c.rate / 100 / 12, v_dec), v_nbv - a.residual);
        exit when v_amt <= 0;
        v_nbv := v_nbv - v_amt; v_acc := v_acc + v_amt;
        month := v_m; amount := v_amt; accumulated := v_acc; nbv := v_nbv; return next;
        v_i := v_i + 1; v_m := (v_m + interval '1 month')::date;
      end loop;
    end if;
  end loop;
end $$;
revoke all on function assets.schedule(uuid, uuid) from public;
grant execute on function assets.schedule(uuid, uuid) to authenticated, service_role;

-- Where an asset stood on a date: transfers take effect from their date, so the month's depreciation follows the
-- cost centre in force at the end of that month (§10 check 4).
create or replace function assets.dims_on(p_company uuid, p_asset uuid, p_date date)
returns table (cost_centre_id uuid, business_line_id uuid, branch_id uuid)
language plpgsql stable security definer set search_path = '' as $$
declare a assets.asset; t assets.transfer;
begin
  select * into a from assets.asset where company_id = p_company and id = p_asset;
  select * into t from assets.transfer where company_id = p_company and asset_id = p_asset and kind = 'internal' and active
     and effective_date <= p_date order by effective_date desc, created_at desc limit 1;
  if t.id is not null then
    return query select coalesce(t.to_cost_centre_id, a.cost_centre_id), coalesce(t.to_business_line_id, a.business_line_id), coalesce(t.to_branch_id, a.branch_id);
    return;
  end if;
  select * into t from assets.transfer where company_id = p_company and asset_id = p_asset and kind = 'internal' and active
     order by effective_date asc, created_at asc limit 1;
  if t.id is not null then
    return query select t.from_cost_centre_id, t.from_business_line_id, t.from_branch_id;
  else
    return query select a.cost_centre_id, a.business_line_id, a.branch_id;
  end if;
end $$;
revoke all on function assets.dims_on(uuid, uuid, date) from public;
grant execute on function assets.dims_on(uuid, uuid, date) to authenticated, service_role;

-- What a month's run would post: every in-service asset whose schedule has an amount that month and no live row yet.
create or replace function assets.due(p_company uuid, p_month date)
returns table (asset_id uuid, amount numeric, accumulated numeric, expense_account_id uuid, accumulated_account_id uuid,
               cost_centre_id uuid, business_line_id uuid, project_id uuid, branch_id uuid)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and p_company <> core.current_company_id() then
    raise exception 'Not your company' using errcode = '42501';
  end if;
  return query
  select a.id, s.amount, s.accumulated, c.expense_account_id, c.accumulated_account_id,
         d.cost_centre_id, d.business_line_id, a.project_id, d.branch_id
    from assets.asset a
    join assets.category c on c.company_id = a.company_id and c.id = a.category_id
    cross join lateral assets.schedule(a.company_id, a.id) s
    cross join lateral assets.dims_on(a.company_id, a.id, (p_month + interval '1 month - 1 day')::date) d
   where a.company_id = p_company and a.active and a.status = 'in_service' and s.month = p_month
     and not exists (select 1 from assets.depreciation_row r where r.company_id = a.company_id and r.asset_id = a.id and r.month = p_month and not r.reversed)
   order by a.number;
end $$;
revoke all on function assets.due(uuid, date) from public;
grant execute on function assets.due(uuid, date) to authenticated, service_role;

-- Months of the schedule up to a date with no posted depreciation yet (a disposal or transfer needs none left).
create or replace function assets.unposted_through(p_company uuid, p_asset uuid, p_month date) returns integer
language sql stable security definer set search_path = '' as $$
  select count(*)::integer from assets.schedule(p_company, p_asset) s
   where s.month <= p_month
     and not exists (select 1 from assets.depreciation_row r where r.company_id = p_company and r.asset_id = p_asset and r.month = s.month and not r.reversed)
$$;
revoke all on function assets.unposted_through(uuid, uuid, date) from public;
grant execute on function assets.unposted_through(uuid, uuid, date) to authenticated, service_role;

-- Book figures from what is posted: gross (cost and revaluations), accumulated (opening and posted runs), net.
create or replace function assets.book(p_company uuid, p_asset uuid)
returns table (gross numeric, accumulated numeric, nbv numeric)
language sql stable security definer set search_path = '' as $$
  select a.cost + coalesce((select sum(v.difference) from assets.revaluation v where v.company_id = a.company_id and v.asset_id = a.id and v.active), 0),
         a.opening_accumulated + coalesce((select sum(r.amount) from assets.depreciation_row r where r.company_id = a.company_id and r.asset_id = a.id and not r.reversed), 0),
         a.cost + coalesce((select sum(v.difference) from assets.revaluation v where v.company_id = a.company_id and v.asset_id = a.id and v.active), 0)
           - a.opening_accumulated - coalesce((select sum(r.amount) from assets.depreciation_row r where r.company_id = a.company_id and r.asset_id = a.id and not r.reversed), 0)
    from assets.asset a where a.company_id = p_company and a.id = p_asset
$$;
revoke all on function assets.book(uuid, uuid) from public;
grant execute on function assets.book(uuid, uuid) to authenticated, service_role;

-- Offers to another company (same group). The buyer sees the offer as figures, never the seller's register rows.
create or replace function assets.my_offers(p_company uuid)
returns table (transfer_id uuid, from_company_id uuid, effective_date date, name_en text, name_ar text, category_code text,
               gross_cost numeric, accumulated numeric, nbv numeric, currency char(3), residual numeric, in_service_on date,
               remaining_months integer, state text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and (p_company <> core.current_company_id() or not core.has_permission(p_company, 'assets.asset.view')) then
    raise exception 'No permission to see asset offers' using errcode = '42501';
  end if;
  return query
  select t.id, t.company_id, t.effective_date, a.name_en, a.name_ar, c.code, t.gross_cost, t.accumulated, t.nbv, t.currency,
         a.residual, a.in_service_on, t.remaining_months, t.state
    from assets.transfer t join assets.asset a on a.company_id = t.company_id and a.id = t.asset_id
    join assets.category c on c.company_id = a.company_id and c.id = a.category_id
   where t.kind = 'company' and t.to_company_id = p_company and t.active
   order by t.effective_date desc;
end $$;
revoke all on function assets.my_offers(uuid) from public;
grant execute on function assets.my_offers(uuid) to authenticated, service_role;

create or replace function assets.offer_accept(p_buyer uuid, p_transfer uuid, p_asset uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null and (p_buyer <> core.current_company_id() or not core.has_permission(p_buyer, 'assets.asset.create')) then
    raise exception 'No permission to accept an asset transfer' using errcode = '42501';
  end if;
  update assets.transfer set state = 'accepted', buyer_asset_id = p_asset
   where id = p_transfer and kind = 'company' and to_company_id = p_buyer and state = 'offered' and active;
  if not found then raise exception 'The asset offer is not open to this company' using errcode = 'P0001'; end if;
  insert into audit.command_log (company_id, command, user_id, channel, result) values (p_buyer, 'assets.offer_accept', auth.uid(), 'web', 'done');
end $$;
revoke all on function assets.offer_accept(uuid, uuid, uuid) from public;
grant execute on function assets.offer_accept(uuid, uuid, uuid) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('budget', 'budget', 'budgets', 'الموازنات'),
  ('budget', 'version', 'budget versions', 'إصدارات الموازنة'),
  ('budget', 'line', 'budget lines', 'بنود الموازنة'),
  ('budget', 'control_setting', 'budget control settings', 'إعدادات رقابة الموازنة'),
  ('budget', 'exception', 'budget exceptions', 'استثناءات الموازنة'),
  ('assets', 'category', 'asset categories', 'فئات الأصول'),
  ('assets', 'asset', 'fixed assets', 'الأصول الثابتة'),
  ('assets', 'depreciation', 'depreciation runs', 'تشغيلات الإهلاك'),
  ('assets', 'revaluation', 'asset revaluations', 'إعادة تقييم الأصول'),
  ('assets', 'transfer', 'asset transfers', 'تحويلات الأصول'),
  ('assets', 'disposal', 'asset disposals', 'استبعاد الأصول'),
  ('assets', 'handover', 'asset handovers', 'تسليم الأصول'),
  ('assets', 'count', 'asset counts', 'جرد الأصول')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('budget.line.view_own', 'budget', 'line', 'view_own', 'View own cost centres'' budget lines', 'عرض بنود موازنة مراكز تكلفتي'),
  ('budget.line.create_own', 'budget', 'line', 'create_own', 'Create budget lines for own cost centres', 'إنشاء بنود موازنة لمراكز تكلفتي'),
  ('budget.line.edit_own', 'budget', 'line', 'edit_own', 'Edit budget lines of own cost centres', 'تعديل بنود موازنة مراكز تكلفتي'),
  ('budget.version.approve', 'budget', 'version', 'approve', 'Approve budget versions', 'اعتماد إصدارات الموازنة'),
  ('budget.exception.approve', 'budget', 'exception', 'approve', 'Approve budget exceptions', 'اعتماد استثناءات الموازنة'),
  ('assets.asset.activate', 'assets', 'asset', 'activate', 'Activate fixed assets', 'تفعيل الأصول الثابتة'),
  ('assets.depreciation.run', 'assets', 'depreciation', 'run', 'Run depreciation', 'تشغيل الإهلاك'),
  ('assets.depreciation.reverse', 'assets', 'depreciation', 'reverse', 'Reverse depreciation runs', 'عكس تشغيلات الإهلاك'),
  ('assets.revaluation.approve', 'assets', 'revaluation', 'approve', 'Approve asset revaluations', 'اعتماد إعادة تقييم الأصول'),
  ('assets.disposal.approve', 'assets', 'disposal', 'approve', 'Approve asset disposals', 'اعتماد استبعاد الأصول');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('cost_centre_owner', 'Cost centre owner', 'مسؤول مركز تكلفة', 'Enters the budget lines of own cost centres and reads their variance.', 'يدخل بنود موازنة مراكز تكلفته ويقرأ انحرافها.'),
  ('asset_accountant', 'Asset accountant', 'محاسب أصول', 'Registers assets, runs depreciation, transfers and disposals.', 'يسجل الأصول ويشغل الإهلاك والتحويلات والاستبعاد.')
on conflict (code) do nothing;

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.module in ('budget', 'assets') and p.key not in ('budget.version.approve')
  on conflict do nothing;
-- The owner (company administrator) approves versions; the finance manager builds, revises and decides exceptions.
insert into core.role_template_permission (template_code, permission_key) values ('company_administrator', 'budget.version.approve') on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action in ('view', 'view_own') and module in ('budget', 'assets') on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'cost_centre_owner', key from core.permission
   where key in ('budget.budget.view', 'budget.version.view', 'budget.line.view_own', 'budget.line.create_own', 'budget.line.edit_own',
                 'org.cost_centre.view', 'masterdata.party.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'asset_accountant', key from core.permission
   where (module = 'assets' and action in ('view', 'create', 'edit', 'run') and key <> 'assets.revaluation.create')
      or (module = 'ledger' and action = 'view')
      or key in ('assets.disposal.create', 'ledger.entry.create', 'org.cost_centre.view', 'masterdata.party.view', 'ap.bill.view', 'ar.invoice.create', 'ar.invoice.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission
   where (module = 'budget' and action in ('view', 'create', 'edit'))
      or (module = 'assets' and action = 'view')
  on conflict do nothing;

commit;
