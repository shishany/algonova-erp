-- Phase 05 · part 11: financial statements and the month-end close (financial-statements.md). Forward-only and
-- additive: one new schema, no change to an earlier table. Applied locally only; never run against a hosted database.
-- Statement definitions are data (rows over group accounts, columns, formulas); a run computes them for a company or
-- for the group, for any period and dimension filter, and drills to the ledger. The trial balance, the ledger report
-- and the indirect cash flow are functions over the same ledger lines. The close is a checklist of live checks
-- (code functions, never free-form queries), sign-off per area, and soft-close then close of the periods.
begin;

create schema if not exists statements;
grant usage on schema statements to authenticated, service_role;
alter default privileges in schema statements revoke all on tables from anon, authenticated, public;
alter default privileges in schema statements revoke execute on functions from public;
comment on schema statements is 'Financial statements and the month-end close (financial-statements.md).';

-- ===============================================================================================================
-- Definitions: rows and columns (§3.1, §4). A row refers to group accounts (an exact code or a prefix ending in %),
-- never to an account of one company (§5 rule 3), so one definition serves a company and the group.
create table statements.definition (
  key text not null check (key ~ '^[a-z][a-z0-9_]*$'),
  kind text not null check (kind in ('balance_sheet', 'income', 'cash_flow', 'trial_balance', 'custom')),
  name_en text not null,
  name_ar text not null,
  number integer not null default 1 check (number >= 1), -- the definition's own version; `version` is the row's concurrency counter
  valid_from date not null default date '2000-01-01',
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('statements.definition', 'statements.definition');
create unique index definition_version on statements.definition (company_id, key, number);

create table statements.def_row (
  definition_id uuid not null,
  seq integer not null check (seq > 0),
  row_key text not null check (row_key ~ '^[a-z][a-z0-9_]*$'),
  kind text not null check (kind in ('heading', 'accounts', 'formula', 'total', 'spacer')),
  label_en text not null default '',
  label_ar text not null default '',
  group_accounts text[] not null default '{}',
  formula text,
  sign smallint not null default 1 check (sign in (1, -1)),
  basis text check (basis in ('movement', 'balance')),
  level smallint not null default 0 check (level between 0 and 5),
  check (kind <> 'accounts' or cardinality(group_accounts) > 0),
  -- Group account codes or prefixes only (§5 rule 3), never an id of one company's account.
  check (kind <> 'accounts' or array_to_string(group_accounts, ',') ~ '^[0-9A-Za-z_]+%?(,[0-9A-Za-z_]+%?)*$')
);
alter table statements.def_row add constraint def_row_formula_shape
  check (kind not in ('formula', 'total') or (formula is not null and formula ~ '^([+-][a-z][a-z0-9_]*)( [+-][a-z][a-z0-9_]*)*$'));
select core.add_standard_columns('statements.def_row', 'statements.definition');
create unique index def_row_key on statements.def_row (company_id, definition_id, row_key) where active;
create unique index def_row_seq on statements.def_row (company_id, definition_id, seq) where active;
select core.add_link('statements.def_row', 'definition_id', 'statements.definition');

create table statements.def_column (
  definition_id uuid not null,
  seq integer not null check (seq > 0),
  col_key text not null check (col_key ~ '^[a-z][a-z0-9_]*$'),
  kind text not null check (kind in ('period', 'ytd', 'prior_period', 'prior_year', 'budget', 'variance')),
  label_en text not null,
  label_ar text not null,
  ref_a text,
  ref_b text,
  check (kind <> 'variance' or (ref_a is not null and ref_b is not null))
);
select core.add_standard_columns('statements.def_column', 'statements.definition');
create unique index def_column_key on statements.def_column (company_id, definition_id, col_key) where active;
create unique index def_column_seq on statements.def_column (company_id, definition_id, seq) where active;
select core.add_link('statements.def_column', 'definition_id', 'statements.definition');

-- Every run is kept for audit and reproducibility (§4 run_log). Written only by statements.run.
create table statements.run_log (
  definition_id uuid not null,
  definition_key text not null,
  definition_version integer not null,
  context text not null check (context in ('company', 'group')),
  period_from date not null,
  period_to date not null,
  parameters jsonb not null default '{}'::jsonb,
  computed_at timestamptz not null default now(),
  rows_hash text not null,
  provisional boolean not null,
  includes_soft_closed boolean not null,
  blockers integer not null default 0
);
select core.add_standard_columns('statements.run_log', 'statements.run_log');
select core.add_link('statements.run_log', 'definition_id', 'statements.definition');
create index run_log_lookup on statements.run_log (company_id, definition_key, period_from, period_to);

-- A business line administrator sees statements for the lines assigned here only (§8, §10 check 7).
create table statements.business_line_scope (
  user_id uuid not null,
  business_line_id uuid not null
);
select core.add_standard_columns('statements.business_line_scope', 'statements.scope');
select core.add_link('statements.business_line_scope', 'business_line_id', 'org.business_line');
create unique index business_line_scope_key on statements.business_line_scope (company_id, user_id, business_line_id) where active;

-- ===============================================================================================================
-- The close (§3.6): templates, the checklist of one month, its tasks, the sign-offs, the issued packs.
create table statements.checklist_template (
  key text not null check (key ~ '^[a-z][a-z0-9_]*$'),
  seq integer not null check (seq > 0),
  area text not null check (area in ('ledger', 'ar', 'ap', 'banks', 'assets', 'tax')),
  kind text not null check (kind in ('check', 'manual')),
  check_key text check (check_key in ('bank_reconciled', 'receipts_allocated', 'payments_allocated', 'depreciation_posted',
    'deferrals_released', 'tax_register_posted', 'intercompany_resolved', 'trial_balance_balanced', 'no_drafts')),
  name_en text not null,
  name_ar text not null,
  check ((kind = 'check') = (check_key is not null))
);
select core.add_standard_columns('statements.checklist_template', 'statements.checklist');
create unique index checklist_template_key on statements.checklist_template (company_id, key) where active;

create table statements.checklist (
  period_start date not null check (period_start = date_trunc('month', period_start)::date),
  state text not null default 'open' check (state in ('open', 'soft_closed', 'closed')),
  soft_closed_by uuid,
  soft_closed_at timestamptz,
  closed_by uuid,
  closed_at timestamptz
);
select core.add_standard_columns('statements.checklist', 'statements.checklist');
create unique index checklist_period on statements.checklist (company_id, period_start) where active;

create table statements.checklist_task (
  checklist_id uuid not null,
  template_key text not null,
  seq integer not null,
  area text not null,
  kind text not null check (kind in ('check', 'manual')),
  check_key text,
  name_en text not null,
  name_ar text not null,
  state text not null default 'pending' check (state in ('pending', 'passed', 'failed', 'accepted', 'done')),
  detail jsonb not null default '{}'::jsonb,
  checked_at timestamptz,
  accepted_by uuid,
  accepted_at timestamptz,
  accepted_reason text,
  done_by uuid,
  done_at timestamptz,
  check (state <> 'accepted' or (accepted_by is not null and accepted_reason is not null and length(accepted_reason) >= 3)),
  check (state <> 'done' or kind = 'manual')
);
select core.add_standard_columns('statements.checklist_task', 'statements.checklist');
create unique index checklist_task_key on statements.checklist_task (company_id, checklist_id, template_key);
select core.add_link('statements.checklist_task', 'checklist_id', 'statements.checklist');

create table statements.signoff (
  checklist_id uuid not null,
  area text not null check (area in ('ledger', 'ar', 'ap', 'banks', 'assets', 'tax')),
  signed_by uuid not null,
  signed_at timestamptz not null default now()
);
select core.add_standard_columns('statements.signoff', 'statements.signoff');
create unique index signoff_area on statements.signoff (company_id, checklist_id, area) where active;
select core.add_link('statements.signoff', 'checklist_id', 'statements.checklist');

create table statements.pack_template (
  key text not null check (key ~ '^[a-z][a-z0-9_]*$'),
  name_en text not null,
  name_ar text not null,
  sections jsonb not null default '[]'::jsonb,
  languages text[] not null default '{en,ar}'
);
select core.add_standard_columns('statements.pack_template', 'statements.pack');
create unique index pack_template_key on statements.pack_template (company_id, key) where active;

create table statements.pack (
  template_key text not null,
  context text not null check (context in ('company', 'group')),
  period_from date not null,
  period_to date not null,
  languages text[] not null,
  provisional boolean not null,
  content_hash text not null,
  issued_by uuid,
  issued_at timestamptz not null default now()
);
select core.add_standard_columns('statements.pack', 'statements.pack');

-- A closed month's checklist, its tasks and its sign-offs never change again.
create or replace function statements.tg_checklist_frozen() returns trigger language plpgsql set search_path = '' as $$
declare v_state text; v_id uuid;
begin
  if tg_table_name = 'checklist' then
    if tg_op = 'UPDATE' and old.state = 'closed' then
      raise exception 'A closed checklist cannot change' using errcode = '55000';
    end if;
    return new;
  end if;
  v_id := new.checklist_id;
  select state into v_state from statements.checklist where id = v_id;
  if v_state = 'closed' then
    raise exception 'The checklist of a closed month cannot change' using errcode = '55000';
  end if;
  return new;
end $$;
create trigger frozen before insert or update on statements.checklist_task for each row execute function statements.tg_checklist_frozen();
create trigger frozen before insert or update on statements.signoff for each row execute function statements.tg_checklist_frozen();
create trigger frozen before update on statements.checklist for each row execute function statements.tg_checklist_frozen();

-- ===============================================================================================================
-- Helpers
create or replace function statements.access(p_company uuid, p_bl uuid default null) returns uuid[]
language plpgsql stable security definer set search_path = '' as $$
declare v_arr uuid[];
begin
  if auth.uid() is null then return null; end if; -- the server side (scripts, tests as admin) is not restricted
  if core.has_permission(p_company, 'statements.run.execute') then return null; end if;
  if not core.has_permission(p_company, 'statements.run.business_line') then
    raise exception 'No permission to run statements' using errcode = '42501';
  end if;
  select coalesce(array_agg(s.business_line_id), '{}'::uuid[]) into v_arr
    from statements.business_line_scope s where s.company_id = p_company and s.user_id = auth.uid() and s.active;
  if p_bl is not null and not (p_bl = any (v_arr)) then
    raise exception 'That business line is not assigned to you' using errcode = '42501';
  end if;
  return v_arr;
end $$;
revoke all on function statements.access(uuid, uuid) from public;
grant execute on function statements.access(uuid, uuid) to authenticated, service_role;

create or replace function statements.fiscal_start(p_company uuid, p_on date) returns date
language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select min(p2.starts_on) from ledger.period p1
       join ledger.period p2 on p2.company_id = p1.company_id and p2.fiscal_year = p1.fiscal_year and p2.active
      where p1.company_id = p_company and p1.active and p_on between p1.starts_on and p1.ends_on),
    make_date(extract(year from p_on)::int, 1, 1))
$$;
revoke all on function statements.fiscal_start(uuid, date) from public;
grant execute on function statements.fiscal_start(uuid, date) to authenticated, service_role;

-- The dates a column looks at, from the statement's period (§3.2, §5 rule 4).
create or replace function statements.window_of(p_company uuid, p_kind text, p_from date, p_to date, out w_from date, out w_to date)
language plpgsql stable security definer set search_path = '' as $$
declare v_aligned boolean; v_n integer;
begin
  v_aligned := p_from = date_trunc('month', p_from)::date and p_to = (date_trunc('month', p_to) + interval '1 month - 1 day')::date;
  v_n := (extract(year from p_to) * 12 + extract(month from p_to) - extract(year from p_from) * 12 - extract(month from p_from))::int + 1;
  if p_kind = 'ytd' then
    w_from := statements.fiscal_start(p_company, p_to); w_to := p_to;
  elsif p_kind = 'prior_year' then
    w_from := (p_from - interval '12 months')::date;
    w_to := case when v_aligned then (date_trunc('month', p_to - interval '12 months') + interval '1 month - 1 day')::date
                 else (p_to - interval '12 months')::date end;
  elsif p_kind = 'prior_period' then
    if v_aligned then
      w_from := (p_from - make_interval(months => v_n))::date;
      w_to := (date_trunc('month', p_to - make_interval(months => v_n)) + interval '1 month - 1 day')::date;
    else
      w_from := p_from - (p_to - p_from + 1); w_to := p_from - 1;
    end if;
  else
    w_from := p_from; w_to := p_to;
  end if;
end $$;
revoke all on function statements.window_of(uuid, text, date, date) from public;
grant execute on function statements.window_of(uuid, text, date, date) to authenticated, service_role;

-- Net debit less credit by group account code for a window, with the group account's type. 'movement' counts the
-- window only; 'balance' counts everything up to its end. Reversed originals and their reversals net to zero, so every
-- entry counts. Accounts with no group account fall under the code '?' and are reported as a blocker.
create or replace function statements.net_map(p_company uuid, p_from date, p_to date, p_basis text,
  p_cc uuid, p_bl uuid, p_pr uuid, p_restrict uuid[]) returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_object_agg(x.code, jsonb_build_object('net', x.net::text, 'type', x.type)), '{}'::jsonb)
    from (
      select coalesce(ga.code, '?') as code, coalesce(max(ga.type), max(a.type)) as type, sum(l.debit - l.credit) as net
        from ledger.line l
        join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
        join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
        left join ledger.group_account ga on ga.company_id = a.company_id and ga.id = a.group_account_id
       where l.company_id = p_company
         and e.entry_date <= p_to and (p_basis = 'balance' or e.entry_date >= p_from)
         and (p_cc is null or l.cost_centre_id = p_cc)
         and (p_bl is null or l.business_line_id = p_bl)
         and (p_pr is null or l.project_id = p_pr)
         and (p_restrict is null or l.business_line_id = any (p_restrict))
       group by coalesce(ga.code, '?')
      having sum(l.debit - l.credit) <> 0) x
$$;
revoke all on function statements.net_map(uuid, date, date, text, uuid, uuid, uuid, uuid[]) from public;
grant execute on function statements.net_map(uuid, date, date, text, uuid, uuid, uuid, uuid[]) to authenticated, service_role;

-- Budget amounts of the version in force for each fiscal year, as net debit less credit by group account code.
create or replace function statements.budget_map(p_company uuid, p_from date, p_to date,
  p_cc uuid, p_bl uuid, p_pr uuid, p_restrict uuid[]) returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_object_agg(x.code, jsonb_build_object('net', x.net::text, 'type', x.type)), '{}'::jsonb)
    from (
      select coalesce(ga.code, '?') as code, coalesce(max(ga.type), max(a.type)) as type,
             sum(case when a.normal_side = 'debit' then bl.amount else -bl.amount end) as net
        from budget.budget b
        cross join lateral (
          select v.id from budget.version v
           where v.company_id = b.company_id and v.budget_id = b.id and v.active and v.status = 'approved' and v.kind <> 'forecast'
             and v.valid_from <= p_to
           order by v.valid_from desc, v.number desc limit 1) ver
        join budget.line bl on bl.company_id = b.company_id and bl.version_id = ver.id and bl.active
        join ledger.period pe on pe.company_id = b.company_id and pe.fiscal_year = b.fiscal_year and pe.no = bl.period_no and pe.active
        join ledger.account a on a.company_id = bl.company_id and a.id = bl.account_id
        left join ledger.group_account ga on ga.company_id = a.company_id and ga.id = a.group_account_id
       where b.company_id = p_company and b.active
         and pe.starts_on >= p_from and pe.starts_on <= p_to
         and (p_cc is null or bl.cost_centre_id = p_cc)
         and (p_bl is null or bl.business_line_id = p_bl)
         and (p_pr is null or bl.project_id = p_pr)
         and (p_restrict is null or bl.business_line_id = any (p_restrict))
       group by coalesce(ga.code, '?')
      having sum(case when a.normal_side = 'debit' then bl.amount else -bl.amount end) <> 0) x
$$;
revoke all on function statements.budget_map(uuid, date, date, uuid, uuid, uuid, uuid[]) from public;
grant execute on function statements.budget_map(uuid, date, date, uuid, uuid, uuid, uuid[]) to authenticated, service_role;

-- The consolidation versions that stand for each month of a window: the highest version that is not superseded.
create or replace function statements.group_versions(p_parent uuid, p_from date, p_to date)
returns table (period date, version_id uuid, number integer, state text, forced boolean)
language sql stable security definer set search_path = '' as $$
  select m.period, v.id, v.number, v.state, v.forced
    from generate_series(date_trunc('month', p_from)::date, date_trunc('month', p_to)::date, interval '1 month') g(m)
    cross join lateral (select g.m::date as period) m
    join lateral (select * from consol.version cv
                   where cv.company_id = p_parent and cv.period = m.period and cv.active and cv.state <> 'superseded'
                   order by cv.number desc limit 1) v on true
$$;
revoke all on function statements.group_versions(uuid, date, date) from public;
grant execute on function statements.group_versions(uuid, date, date) to authenticated, service_role;

-- The consolidation ledger as code -> net, in the reporting currency. Movement counts income and expense lines of the
-- months in the window (each month's version holds that month only); balance counts the last month's version.
create or replace function statements.group_map(p_parent uuid, p_from date, p_to date, p_basis text) returns jsonb
language sql stable security definer set search_path = '' as $$
  with vs as (
    select version_id from statements.group_versions(p_parent, p_from, p_to) gv
     where p_basis = 'movement' or gv.period = date_trunc('month', p_to)::date)
  select coalesce(jsonb_object_agg(x.code, jsonb_build_object('net', x.net::text, 'type', x.type)), '{}'::jsonb)
    from (
      select l.group_account_code as code, coalesce(max(ga.type), 'unknown') as type, sum(l.debit - l.credit) as net
        from consol.line l
        join consol.entry e on e.id = l.entry_id and e.company_id = l.company_id
        left join ledger.group_account ga on ga.company_id = p_parent and ga.code = l.group_account_code
       where l.company_id = p_parent and e.version_id in (select version_id from vs)
         and (p_basis = 'balance' or coalesce(ga.type, 'unknown') in ('income', 'expense'))
       group by l.group_account_code
      having sum(l.debit - l.credit) <> 0) x
$$;
revoke all on function statements.group_map(uuid, date, date, text) from public;
grant execute on function statements.group_map(uuid, date, date, text) to authenticated, service_role;

-- ===============================================================================================================
-- Running a statement (§3.2). Returns one document: columns, rows with exact decimal amounts (as text), blockers,
-- whether the figures are provisional or touch a soft-closed period, and for the group the versions and rates used.
create or replace function statements.run(p_company uuid, p_definition uuid, p_from date, p_to date,
  p_context text default 'company', p_cc uuid default null, p_bl uuid default null, p_pr uuid default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_def statements.definition%rowtype;
  v_restrict uuid[];
  v_col record; v_row record; v_term record;
  v_w record; v_mov jsonb; v_bal jsonb; v_bud jsonb; v_map jsonb;
  v_val numeric; v_basis text; v_a numeric; v_b numeric;
  v_colvals jsonb := '{}'::jsonb; v_vals jsonb;
  v_cols jsonb := '[]'::jsonb; v_rows jsonb := '[]'::jsonb; v_amounts jsonb;
  v_blockers jsonb := '[]'::jsonb; v_main jsonb; v_main_basis text; v_tmp jsonb;
  v_currency char(3); v_prov boolean; v_soft boolean; v_any boolean;
  v_versions jsonb := '[]'::jsonb; v_rates jsonb := '[]'::jsonb; v_missing jsonb := '[]'::jsonb;
  v_prev integer; v_diff numeric; v_hash text; v_doc jsonb; v_now timestamptz := now();
begin
  if p_context not in ('company', 'group') then raise exception 'Unknown context %', p_context; end if;
  if p_to < p_from then raise exception 'The period ends before it starts'; end if;
  select * into v_def from statements.definition where company_id = p_company and id = p_definition and active;
  if v_def.id is null then raise exception 'The statement definition does not exist' using errcode = 'P0002'; end if;

  if p_context = 'group' then
    if auth.uid() is not null and not core.has_permission(p_company, 'consol.group.view') then
      raise exception 'No access to the Group context' using errcode = '42501';
    end if;
    if p_cc is not null or p_bl is not null or p_pr is not null then
      raise exception 'Dimension filters are not available in the Group context';
    end if;
    select s.reporting_currency into v_currency from consol.group_setting s
     where s.company_id = p_company and s.active and s.valid_from <= p_to and (s.valid_to is null or s.valid_to >= p_from)
     order by s.valid_from desc limit 1;
    if v_currency is null then raise exception 'The group settings are not configured for this period'; end if;
    v_restrict := null;
  else
    v_restrict := statements.access(p_company, p_bl);
    select c.base_currency into v_currency from core.company c where c.id = p_company;
  end if;

  for v_col in select * from statements.def_column where company_id = p_company and definition_id = v_def.id and active order by seq loop
    v_vals := '{}'::jsonb;
    if v_col.kind = 'variance' then
      for v_row in select * from statements.def_row where company_id = p_company and definition_id = v_def.id and active
                    and kind in ('accounts', 'formula', 'total') order by seq loop
        v_a := coalesce(((v_colvals -> v_col.ref_a) ->> v_row.row_key)::numeric, 0);
        v_b := coalesce(((v_colvals -> v_col.ref_b) ->> v_row.row_key)::numeric, 0);
        v_vals := v_vals || jsonb_build_object(v_row.row_key, (v_a - v_b)::text);
      end loop;
      v_cols := v_cols || jsonb_build_object('key', v_col.col_key, 'kind', v_col.kind, 'label_en', v_col.label_en,
                'label_ar', v_col.label_ar, 'ref_a', v_col.ref_a, 'ref_b', v_col.ref_b);
    else
      select * into v_w from statements.window_of(p_company, v_col.kind, p_from, p_to);
      v_mov := null; v_bal := null; v_bud := null;
      if v_col.kind = 'budget' then
        v_bud := case when p_context = 'group' then '{}'::jsonb
                      else statements.budget_map(p_company, v_w.w_from, v_w.w_to, p_cc, p_bl, p_pr, v_restrict) end;
      elsif p_context = 'group' then
        v_mov := statements.group_map(p_company, v_w.w_from, v_w.w_to, 'movement');
        v_bal := statements.group_map(p_company, v_w.w_from, v_w.w_to, 'balance');
      else
        v_mov := statements.net_map(p_company, v_w.w_from, v_w.w_to, 'movement', p_cc, p_bl, p_pr, v_restrict);
        v_bal := statements.net_map(p_company, v_w.w_from, v_w.w_to, 'balance', p_cc, p_bl, p_pr, v_restrict);
      end if;
      if v_col.kind = 'period' and v_main is null then
        v_main_basis := case when v_def.kind = 'balance_sheet' then 'balance' else 'movement' end;
        v_main := case when v_main_basis = 'balance' then v_bal else v_mov end;
      end if;
      for v_row in select * from statements.def_row where company_id = p_company and definition_id = v_def.id and active order by seq loop
        if v_row.kind in ('heading', 'spacer') then continue; end if;
        if v_row.kind = 'accounts' then
          v_basis := coalesce(v_row.basis, case when v_def.kind = 'balance_sheet' then 'balance' else 'movement' end);
          if v_col.kind = 'budget' then
            v_map := case when v_basis = 'movement' then v_bud else '{}'::jsonb end;
          else
            v_map := case when v_basis = 'balance' then v_bal else v_mov end;
          end if;
          select coalesce(sum((e.value ->> 'net')::numeric), 0) * v_row.sign into v_val
            from jsonb_each(v_map) e
           where exists (select 1 from unnest(v_row.group_accounts) pat where e.key like pat);
        else
          v_val := 0;
          for v_term in select (m)[1] as sgn, (m)[2] as ref from regexp_matches(v_row.formula, '([+-])([a-z][a-z0-9_]*)', 'g') m loop
            v_val := v_val + case when v_term.sgn = '+' then 1 else -1 end * coalesce((v_vals ->> v_term.ref)::numeric, 0);
          end loop;
        end if;
        v_vals := v_vals || jsonb_build_object(v_row.row_key, v_val::text);
      end loop;
      v_cols := v_cols || jsonb_build_object('key', v_col.col_key, 'kind', v_col.kind, 'label_en', v_col.label_en,
                'label_ar', v_col.label_ar, 'from', v_w.w_from, 'to', v_w.w_to);
      -- A balance sheet that does not balance is a blocker, never a plug (§5 rule 2).
      if v_def.kind = 'balance_sheet' and v_col.kind <> 'budget' and v_vals ? 'total_assets' and v_vals ? 'total_liabilities_equity' then
        v_diff := (v_vals ->> 'total_assets')::numeric - (v_vals ->> 'total_liabilities_equity')::numeric;
        if v_diff <> 0 then
          v_blockers := v_blockers || jsonb_build_object('key', 'balance_sheet_imbalance', 'column', v_col.col_key, 'difference', v_diff::text);
        end if;
      end if;
    end if;
    v_colvals := v_colvals || jsonb_build_object(v_col.col_key, v_vals);
  end loop;

  -- Accounts the definition does not cover would leave the statement incomplete, so they are named.
  if v_main is not null and v_def.kind in ('balance_sheet', 'income') then
    select coalesce(jsonb_agg(jsonb_build_object('code', e.key, 'net', e.value ->> 'net') order by e.key), '[]'::jsonb) into v_tmp
      from jsonb_each(v_main) e
     where e.key <> '?' and (v_def.kind = 'balance_sheet' or (e.value ->> 'type') in ('income', 'expense'))
       and not exists (select 1 from statements.def_row r
                        where r.company_id = p_company and r.definition_id = v_def.id and r.active and r.kind = 'accounts'
                          and exists (select 1 from unnest(r.group_accounts) pat where e.key like pat));
    if jsonb_array_length(v_tmp) > 0 then
      v_blockers := v_blockers || jsonb_build_object('key', 'uncovered_accounts', 'accounts', v_tmp);
    end if;
    if v_main ? '?' then
      v_blockers := v_blockers || jsonb_build_object('key', 'unmapped_accounts', 'net', v_main -> '?' ->> 'net');
    end if;
  end if;

  for v_row in select * from statements.def_row where company_id = p_company and definition_id = v_def.id and active order by seq loop
    v_amounts := '{}'::jsonb;
    if v_row.kind in ('accounts', 'formula', 'total') then
      for v_col in select col_key from statements.def_column where company_id = p_company and definition_id = v_def.id and active order by seq loop
        v_amounts := v_amounts || jsonb_build_object(v_col.col_key, (v_colvals -> v_col.col_key) ->> v_row.row_key);
      end loop;
    end if;
    v_rows := v_rows || jsonb_build_object('seq', v_row.seq, 'key', v_row.row_key, 'kind', v_row.kind, 'level', v_row.level,
              'label_en', v_row.label_en, 'label_ar', v_row.label_ar, 'group_accounts', to_jsonb(v_row.group_accounts), 'amounts', v_amounts);
  end loop;

  if p_context = 'group' then
    select coalesce(jsonb_agg(jsonb_build_object('period', gv.period, 'number', gv.number, 'state', gv.state, 'forced', gv.forced) order by gv.period), '[]'::jsonb)
      into v_versions from statements.group_versions(p_company, p_from, p_to) gv;
    select coalesce(jsonb_agg(m::date order by m), '[]'::jsonb) into v_missing
      from generate_series(date_trunc('month', p_from)::date, date_trunc('month', p_to)::date, interval '1 month') g(m)
     where not exists (select 1 from statements.group_versions(p_company, p_from, p_to) gv where gv.period = g.m::date);
    if jsonb_array_length(v_missing) > 0 then
      v_blockers := v_blockers || jsonb_build_object('key', 'missing_consolidation_version', 'months', v_missing);
    end if;
    select coalesce(jsonb_agg(distinct jsonb_build_object('company_id', e.member_company_id, 'rate', l.source_rate::text, 'rate_date', l.source_rate_date)), '[]'::jsonb)
      into v_rates
      from consol.line l join consol.entry e on e.id = l.entry_id and e.company_id = l.company_id
     where l.company_id = p_company and l.source_rate is not null
       and e.version_id in (select version_id from statements.group_versions(p_company, p_from, p_to));
    v_prov := jsonb_array_length(v_missing) > 0 or exists (select 1 from statements.group_versions(p_company, p_from, p_to) gv where gv.state <> 'final');
    v_soft := false;
  else
    select coalesce(bool_or(p.ledger_state = 'open'), false), coalesce(bool_or(p.ledger_state = 'soft_closed'), false), count(*) > 0
      into v_prov, v_soft, v_any
      from ledger.period p where p.company_id = p_company and p.active and p.starts_on <= p_to and p.ends_on >= p_from;
    v_prov := v_prov or not v_any;
  end if;

  select max(r.definition_version) into v_prev from statements.run_log r
   where r.company_id = p_company and r.definition_key = v_def.key and r.context = p_context
     and r.period_from = p_from and r.period_to = p_to and r.definition_version < v_def.number;

  v_hash := md5(v_rows::text);
  insert into statements.run_log (company_id, definition_id, definition_key, definition_version, context, period_from, period_to,
                                  parameters, computed_at, rows_hash, provisional, includes_soft_closed, blockers)
  values (p_company, v_def.id, v_def.key, v_def.number, p_context, p_from, p_to,
          jsonb_strip_nulls(jsonb_build_object('cost_centre_id', p_cc, 'business_line_id', p_bl, 'project_id', p_pr,
            'restricted', v_restrict is not null)),
          v_now, v_hash, v_prov, v_soft, jsonb_array_length(v_blockers));

  v_doc := jsonb_build_object(
    'definition', jsonb_build_object('id', v_def.id, 'key', v_def.key, 'kind', v_def.kind, 'version', v_def.number,
                                     'name_en', v_def.name_en, 'name_ar', v_def.name_ar),
    'context', p_context, 'currency', v_currency, 'from', p_from, 'to', p_to, 'computed_at', v_now,
    'provisional', v_prov, 'soft_closed', v_soft, 'rows_hash', v_hash,
    'columns', v_cols, 'rows', v_rows, 'blockers', v_blockers,
    'comparatives_marked', v_prev is not null, 'previous_definition_version', v_prev);
  if p_context = 'group' then
    v_doc := v_doc || jsonb_build_object('versions', v_versions, 'rates', v_rates);
  end if;
  return v_doc;
end $$;
revoke all on function statements.run(uuid, uuid, date, date, text, uuid, uuid, uuid) from public;
grant execute on function statements.run(uuid, uuid, date, date, text, uuid, uuid, uuid) to authenticated, service_role;

-- The Group context's drill (consolidation.md §3.1 step 4): a statement row of the group, by company and group account.
create or replace function statements.group_breakdown(p_parent uuid, p_definition uuid, p_row_key text, p_from date, p_to date)
returns table (member_company_id uuid, group_account_code text, amount numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_row statements.def_row%rowtype; v_def statements.definition%rowtype; v_basis text;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.group.view') then
    raise exception 'No access to the Group context' using errcode = '42501';
  end if;
  select * into v_def from statements.definition where company_id = p_parent and id = p_definition;
  select * into v_row from statements.def_row where company_id = p_parent and definition_id = p_definition and row_key = p_row_key and active;
  if v_row.id is null or v_row.kind <> 'accounts' then raise exception 'Only a row of accounts can be broken down'; end if;
  v_basis := coalesce(v_row.basis, case when v_def.kind = 'balance_sheet' then 'balance' else 'movement' end);
  return query
  select e.member_company_id, l.group_account_code, sum(l.debit - l.credit) * v_row.sign
    from consol.line l
    join consol.entry e on e.id = l.entry_id and e.company_id = l.company_id
    left join ledger.group_account ga on ga.company_id = p_parent and ga.code = l.group_account_code
   where l.company_id = p_parent
     and e.version_id in (select gv.version_id from statements.group_versions(p_parent, p_from, p_to) gv
                           where v_basis = 'movement' or gv.period = date_trunc('month', p_to)::date)
     and (v_basis = 'balance' or coalesce(ga.type, 'unknown') in ('income', 'expense'))
     and exists (select 1 from unnest(v_row.group_accounts) pat where l.group_account_code like pat)
   group by e.member_company_id, l.group_account_code
  having sum(l.debit - l.credit) <> 0
   order by 2, 1;
end $$;
revoke all on function statements.group_breakdown(uuid, uuid, text, date, date) from public;
grant execute on function statements.group_breakdown(uuid, uuid, text, date, date) to authenticated, service_role;

-- ===============================================================================================================
-- Trial balance (§3.3): opening, movement and closing per account. Debits less credits; it balances by construction
-- and the close checks it again.
create or replace function statements.trial_balance(p_company uuid, p_from date, p_to date,
  p_cc uuid default null, p_bl uuid default null, p_pr uuid default null)
returns table (account_id uuid, code text, name_en text, name_ar text, type text, group_code text,
               opening numeric, debit numeric, credit numeric, closing numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_restrict uuid[];
begin
  v_restrict := statements.access(p_company, p_bl);
  return query
  select a.id, a.code, a.name_en, a.name_ar, a.type, ga.code,
         coalesce(sum(l.debit - l.credit) filter (where e.entry_date < p_from), 0),
         coalesce(sum(l.debit) filter (where e.entry_date >= p_from), 0),
         coalesce(sum(l.credit) filter (where e.entry_date >= p_from), 0),
         coalesce(sum(l.debit - l.credit), 0)
    from ledger.line l
    join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
    join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
    left join ledger.group_account ga on ga.company_id = a.company_id and ga.id = a.group_account_id
   where l.company_id = p_company and e.entry_date <= p_to
     and (p_cc is null or l.cost_centre_id = p_cc)
     and (p_bl is null or l.business_line_id = p_bl)
     and (p_pr is null or l.project_id = p_pr)
     and (v_restrict is null or l.business_line_id = any (v_restrict))
   group by a.id, a.code, a.name_en, a.name_ar, a.type, ga.code
  having sum(l.debit - l.credit) <> 0 or sum(l.debit) filter (where e.entry_date >= p_from) > 0
      or sum(l.credit) filter (where e.entry_date >= p_from) > 0
   order by a.code;
end $$;
revoke all on function statements.trial_balance(uuid, date, date, uuid, uuid, uuid) from public;
grant execute on function statements.trial_balance(uuid, date, date, uuid, uuid, uuid) to authenticated, service_role;

-- The ledger report, an account statement or a party statement (§3.3): the lines of a window with a running balance,
-- after an opening line. Every statement row drills here by its group accounts.
create or replace function statements.ledger_report(p_company uuid, p_from date, p_to date,
  p_account uuid default null, p_party uuid default null, p_group_patterns text[] default null,
  p_cc uuid default null, p_bl uuid default null, p_pr uuid default null)
returns table (kind text, entry_id uuid, line_id uuid, entry_number text, entry_date date, account_id uuid, account_code text,
               party_id uuid, description text, debit numeric, credit numeric, running numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_restrict uuid[];
begin
  v_restrict := statements.access(p_company, p_bl);
  return query
  with sel as (
    select e.id as eid, l.id as lid, e.number as num, e.entry_date as edate, l.line_no as lno, a.id as aid, a.code as acode,
           l.party_id as pid, l.description as descr, l.debit as dr, l.credit as cr
      from ledger.line l
      join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
      join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
      left join ledger.group_account ga on ga.company_id = a.company_id and ga.id = a.group_account_id
     where l.company_id = p_company and e.entry_date <= p_to
       and (p_account is null or l.account_id = p_account)
       and (p_party is null or l.party_id = p_party)
       and (p_group_patterns is null or exists (select 1 from unnest(p_group_patterns) pat where ga.code like pat))
       and (p_cc is null or l.cost_centre_id = p_cc)
       and (p_bl is null or l.business_line_id = p_bl)
       and (p_pr is null or l.project_id = p_pr)
       and (v_restrict is null or l.business_line_id = any (v_restrict))),
  op as (select coalesce(sum(sel.dr - sel.cr), 0) as o from sel where sel.edate < p_from)
  select x.k, x.eid, x.lid, x.num, x.edate, x.aid, x.acode, x.pid, x.descr, x.dr, x.cr, x.run
    from (
      select 0 as ord, 'opening'::text as k, null::uuid as eid, null::uuid as lid, null::text as num, null::date as edate, 0 as lno,
             null::uuid as aid, null::text as acode, null::uuid as pid, null::text as descr, 0::numeric as dr, 0::numeric as cr,
             (select o from op) as run
      union all
      select 1, 'line'::text, s.eid, s.lid, s.num, s.edate, s.lno, s.aid, s.acode, s.pid, s.descr, s.dr, s.cr,
             (select o from op) + sum(s.dr - s.cr) over (order by s.edate, s.num, s.lno rows unbounded preceding)
        from sel s where s.edate >= p_from) x
   order by x.ord, x.edate, x.num, x.lno;
end $$;
revoke all on function statements.ledger_report(uuid, date, date, uuid, uuid, text[], uuid, uuid, uuid) from public;
grant execute on function statements.ledger_report(uuid, date, date, uuid, uuid, text[], uuid, uuid, uuid) to authenticated, service_role;

-- ===============================================================================================================
-- Cash flow, indirect (§3.4): profit, adjusted by the movement of each balance account in its cash flow category,
-- reconciled to the movement of the cash accounts. What the categories do not explain is the unexplained line.
create or replace function statements.cash_flow(p_company uuid, p_from date, p_to date,
  p_cc uuid default null, p_bl uuid default null, p_pr uuid default null) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_restrict uuid[]; v_sel jsonb; v_profit numeric; v_sections jsonb := '{}'::jsonb; v_cat text; v_items jsonb; v_total numeric;
  v_net numeric; v_actual numeric; v_open numeric; v_prov boolean; v_soft boolean; v_any boolean; v_currency char(3);
  v_totals jsonb := '{}'::jsonb;
begin
  v_restrict := statements.access(p_company, p_bl);
  select c.base_currency into v_currency from core.company c where c.id = p_company;
  select coalesce(jsonb_agg(to_jsonb(q)), '[]'::jsonb) into v_sel from (
    select coalesce(ga.code, a.code) as code, coalesce(ga.name_en, a.name_en) as name_en, coalesce(ga.name_ar, a.name_ar) as name_ar,
           a.type as type, coalesce(a.cash_flow_category, 'operating') as cat,
           coalesce(sum(l.debit - l.credit) filter (where e.entry_date >= p_from), 0) as mov,
           coalesce(sum(l.debit - l.credit) filter (where e.entry_date < p_from), 0) as pre
      from ledger.line l
      join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
      join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
      left join ledger.group_account ga on ga.company_id = a.company_id and ga.id = a.group_account_id
     where l.company_id = p_company and e.entry_date <= p_to
       and (p_cc is null or l.cost_centre_id = p_cc) and (p_bl is null or l.business_line_id = p_bl)
       and (p_pr is null or l.project_id = p_pr) and (v_restrict is null or l.business_line_id = any (v_restrict))
     group by coalesce(ga.code, a.code), coalesce(ga.name_en, a.name_en), coalesce(ga.name_ar, a.name_ar), a.type, coalesce(a.cash_flow_category, 'operating')) q;
  select -coalesce(sum(x.mov), 0) into v_profit
    from jsonb_to_recordset(v_sel) x(code text, name_en text, name_ar text, type text, cat text, mov numeric, pre numeric)
   where x.type in ('income', 'expense');
  v_net := v_profit;
  foreach v_cat in array array['operating', 'investing', 'financing'] loop
    select coalesce(jsonb_agg(jsonb_build_object('code', x.code, 'name_en', x.name_en, 'name_ar', x.name_ar, 'amount', (-x.mov)::text) order by x.code), '[]'::jsonb),
           coalesce(sum(-x.mov), 0)
      into v_items, v_total
      from jsonb_to_recordset(v_sel) x(code text, name_en text, name_ar text, type text, cat text, mov numeric, pre numeric)
     where x.cat = v_cat and x.type in ('asset', 'liability', 'equity') and x.mov <> 0;
    v_sections := v_sections || jsonb_build_object(v_cat, v_items);
    v_totals := v_totals || jsonb_build_object(v_cat, v_total::text);
    v_net := v_net + v_total;
  end loop;
  select coalesce(sum(x.mov), 0), coalesce(sum(x.pre), 0) into v_actual, v_open
    from jsonb_to_recordset(v_sel) x(code text, name_en text, name_ar text, type text, cat text, mov numeric, pre numeric)
   where x.cat = 'cash' and x.type = 'asset';
  select coalesce(bool_or(p.ledger_state = 'open'), false), coalesce(bool_or(p.ledger_state = 'soft_closed'), false), count(*) > 0
    into v_prov, v_soft, v_any
    from ledger.period p where p.company_id = p_company and p.active and p.starts_on <= p_to and p.ends_on >= p_from;
  return jsonb_build_object('currency', v_currency, 'from', p_from, 'to', p_to, 'profit', v_profit::text,
    'sections', v_sections, 'totals', v_totals, 'net_change', v_net::text, 'actual_change', v_actual::text,
    'unexplained', (v_actual - v_net)::text, 'opening_cash', v_open::text, 'closing_cash', (v_open + v_actual)::text,
    'provisional', v_prov or not v_any, 'soft_closed', v_soft);
end $$;
revoke all on function statements.cash_flow(uuid, date, date, uuid, uuid, uuid) from public;
grant execute on function statements.cash_flow(uuid, date, date, uuid, uuid, uuid) to authenticated, service_role;

-- ===============================================================================================================
-- The close checklist's live checks (§3.6, §5 rule 6): code functions, never free-form queries.
create or replace function statements.run_check(p_company uuid, p_check text, p_month date, out passed boolean, out detail jsonb)
language plpgsql stable security definer set search_path = '' as $$
declare v_start date := date_trunc('month', p_month)::date; v_end date := (date_trunc('month', p_month) + interval '1 month - 1 day')::date;
        v_n integer; v_list jsonb; v_d numeric; v_c numeric; v_unm integer; v_a integer; v_b integer;
begin
  if p_check = 'bank_reconciled' then
    select coalesce(jsonb_agg(a.code order by a.code), '[]'::jsonb) into v_list from bank.account a
     where a.company_id = p_company and a.active and a.state = 'active' and a.kind = 'bank'
       and not exists (select 1 from bank.reconciliation r where r.company_id = a.company_id and r.account_id = a.id and r.active
                         and r.as_of >= v_end and r.signed_off_at is not null);
    passed := jsonb_array_length(v_list) = 0; detail := jsonb_build_object('unreconciled_accounts', v_list);
  elsif p_check = 'receipts_allocated' then
    select count(*) into v_n from ar.receipt_open o join ar.receipt r on r.company_id = o.company_id and r.id = o.receipt_id
     where o.company_id = p_company and o.unallocated > 0 and r.receipt_date <= v_end;
    passed := v_n = 0; detail := jsonb_build_object('unallocated_receipts', v_n);
  elsif p_check = 'payments_allocated' then
    select count(*) into v_n from ap.payment_open o join ap.payment r on r.company_id = o.company_id and r.id = o.payment_id
     where o.company_id = p_company and o.unallocated > 0 and r.payment_date <= v_end;
    passed := v_n = 0; detail := jsonb_build_object('unallocated_payments', v_n);
  elsif p_check = 'depreciation_posted' then
    select count(*) into v_n from assets.due(p_company, v_start);
    passed := v_n = 0; detail := jsonb_build_object('assets_without_depreciation', v_n);
  elsif p_check = 'deferrals_released' then
    select count(*) into v_n from ledger.deferral_row r where r.company_id = p_company and r.active and r.state = 'pending' and r.release_on <= v_end;
    passed := v_n = 0; detail := jsonb_build_object('unreleased_rows', v_n);
  elsif p_check = 'tax_register_posted' then
    select count(*) into v_n from tax.register_row r where r.company_id = p_company and r.active and r.tax_date between v_start and v_end and r.entry_id is null;
    passed := v_n = 0; detail := jsonb_build_object('rows_without_entry', v_n);
  elsif p_check = 'intercompany_resolved' then
    select count(*) into v_n from consol.intercompany_pair p
     where p.active and p.state = 'open' and p.period <= v_start and (p.seller_company_id = p_company or p.buyer_company_id = p_company);
    passed := v_n = 0; detail := jsonb_build_object('open_pairs', v_n);
  elsif p_check = 'trial_balance_balanced' then
    select coalesce(sum(l.debit), 0), coalesce(sum(l.credit), 0) into v_d, v_c
      from ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
     where l.company_id = p_company and e.entry_date <= v_end;
    select count(*) into v_unm from ledger.account a
     where a.company_id = p_company and a.active and a.group_account_id is null
       and exists (select 1 from ledger.line l where l.company_id = a.company_id and l.account_id = a.id);
    passed := v_d = v_c and v_unm = 0;
    detail := jsonb_build_object('debit', v_d::text, 'credit', v_c::text, 'unmapped_accounts', v_unm);
  elsif p_check = 'no_drafts' then
    select count(*) into v_a from ar.invoice i where i.company_id = p_company and i.active and i.status in ('draft', 'submitted') and i.issue_date between v_start and v_end;
    select count(*) into v_b from ap.bill b where b.company_id = p_company and b.active and b.status = 'draft' and b.invoice_date between v_start and v_end;
    passed := v_a + v_b = 0; detail := jsonb_build_object('draft_invoices', v_a, 'draft_bills', v_b);
  else
    raise exception 'Unknown close check %', p_check;
  end if;
end $$;
revoke all on function statements.run_check(uuid, text, date) from public;
grant execute on function statements.run_check(uuid, text, date) to service_role;

-- Re-runs every check of a checklist. An accepted failure stays accepted while it still fails; one that now passes
-- shows as passed. A closed month is never touched.
create or replace function statements.close_refresh(p_company uuid, p_checklist uuid) returns void
language plpgsql volatile security definer set search_path = '' as $$
declare v_cl statements.checklist%rowtype; t record; r record;
begin
  select * into v_cl from statements.checklist where company_id = p_company and id = p_checklist;
  if v_cl.id is null then raise exception 'The checklist does not exist' using errcode = 'P0002'; end if;
  if v_cl.state = 'closed' then return; end if;
  for t in select * from statements.checklist_task where company_id = p_company and checklist_id = p_checklist and kind = 'check' loop
    select * into r from statements.run_check(p_company, t.check_key, v_cl.period_start);
    update statements.checklist_task set
      state = case when r.passed then 'passed' when t.state = 'accepted' then 'accepted' else 'failed' end,
      detail = r.detail, checked_at = now()
     where company_id = p_company and id = t.id;
  end loop;
end $$;
revoke all on function statements.close_refresh(uuid, uuid) from public;
grant execute on function statements.close_refresh(uuid, uuid) to service_role;

create or replace function statements.close_start(p_company uuid, p_month date) returns uuid
language plpgsql volatile security definer set search_path = '' as $$
declare v_start date := date_trunc('month', p_month)::date; v_id uuid; t record;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.checklist.create') then
    raise exception 'No permission to start the close' using errcode = '42501';
  end if;
  if not exists (select 1 from ledger.period p where p.company_id = p_company and p.active and p.starts_on = v_start) then
    raise exception 'There is no fiscal period starting on %', v_start using errcode = 'P0002';
  end if;
  select id into v_id from statements.checklist where company_id = p_company and period_start = v_start and active;
  if v_id is not null then return v_id; end if;
  if not exists (select 1 from statements.checklist_template where company_id = p_company and active) then
    raise exception 'No close checklist template is configured';
  end if;
  insert into statements.checklist (company_id, period_start) values (p_company, v_start) returning id into v_id;
  for t in select * from statements.checklist_template where company_id = p_company and active order by seq loop
    insert into statements.checklist_task (company_id, checklist_id, template_key, seq, area, kind, check_key, name_en, name_ar)
    values (p_company, v_id, t.key, t.seq, t.area, t.kind, t.check_key, t.name_en, t.name_ar);
  end loop;
  perform statements.close_refresh(p_company, v_id);
  return v_id;
end $$;
revoke all on function statements.close_start(uuid, date) from public;
grant execute on function statements.close_start(uuid, date) to authenticated, service_role;

create or replace function statements.close_check_refresh(p_company uuid, p_checklist uuid) returns void
language plpgsql volatile security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.checklist.edit') then
    raise exception 'No permission to work the checklist' using errcode = '42501';
  end if;
  perform statements.close_refresh(p_company, p_checklist);
end $$;
revoke all on function statements.close_check_refresh(uuid, uuid) from public;
grant execute on function statements.close_check_refresh(uuid, uuid) to authenticated, service_role;

-- Accepting a failing check records who and why (§10 check 5).
create or replace function statements.close_accept(p_company uuid, p_checklist uuid, p_template_key text, p_reason text) returns void
language plpgsql volatile security definer set search_path = '' as $$
declare t statements.checklist_task%rowtype;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.check.accept') then
    raise exception 'No permission to accept a failing check' using errcode = '42501';
  end if;
  if p_reason is null or length(trim(p_reason)) < 3 then raise exception 'A reason is needed to accept a failing check'; end if;
  perform statements.close_refresh(p_company, p_checklist);
  select * into t from statements.checklist_task where company_id = p_company and checklist_id = p_checklist and template_key = p_template_key;
  if t.id is null then raise exception 'The task does not exist' using errcode = 'P0002'; end if;
  if t.state <> 'failed' then raise exception 'Only a failing check can be accepted (the task is %)', t.state; end if;
  update statements.checklist_task set state = 'accepted', accepted_by = auth.uid(), accepted_at = now(), accepted_reason = trim(p_reason)
   where company_id = p_company and id = t.id;
end $$;
revoke all on function statements.close_accept(uuid, uuid, text, text) from public;
grant execute on function statements.close_accept(uuid, uuid, text, text) to authenticated, service_role;

-- A task a person confirms (accruals, revaluation and the budget review have no module yet to check them).
create or replace function statements.close_mark_done(p_company uuid, p_checklist uuid, p_template_key text) returns void
language plpgsql volatile security definer set search_path = '' as $$
declare t statements.checklist_task%rowtype;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.checklist.edit') then
    raise exception 'No permission to work the checklist' using errcode = '42501';
  end if;
  select * into t from statements.checklist_task where company_id = p_company and checklist_id = p_checklist and template_key = p_template_key;
  if t.id is null then raise exception 'The task does not exist' using errcode = 'P0002'; end if;
  if t.kind <> 'manual' then raise exception 'A live check cannot be ticked; fix what it finds or accept it with a reason'; end if;
  update statements.checklist_task set state = 'done', done_by = auth.uid(), done_at = now() where company_id = p_company and id = t.id;
end $$;
revoke all on function statements.close_mark_done(uuid, uuid, text) from public;
grant execute on function statements.close_mark_done(uuid, uuid, text) to authenticated, service_role;

create or replace function statements.close_sign_off(p_company uuid, p_checklist uuid, p_area text) returns void
language plpgsql volatile security definer set search_path = '' as $$
declare v_open integer;
begin
  if p_area not in ('ledger', 'ar', 'ap', 'banks', 'assets', 'tax') then raise exception 'Unknown area %', p_area; end if;
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.signoff.sign_' || p_area) then
    raise exception 'No permission to sign off the % area', p_area using errcode = '42501';
  end if;
  if not exists (select 1 from statements.checklist_task where company_id = p_company and checklist_id = p_checklist and area = p_area) then
    raise exception 'The checklist has no tasks in the % area', p_area;
  end if;
  perform statements.close_refresh(p_company, p_checklist);
  select count(*) into v_open from statements.checklist_task
   where company_id = p_company and checklist_id = p_checklist and area = p_area and state in ('pending', 'failed');
  if v_open > 0 then raise exception 'The % area still has % blocking tasks', p_area, v_open using errcode = 'P0001'; end if;
  insert into statements.signoff (company_id, checklist_id, area, signed_by) values (p_company, p_checklist, p_area, auth.uid());
end $$;
revoke all on function statements.close_sign_off(uuid, uuid, text) from public;
grant execute on function statements.close_sign_off(uuid, uuid, text) to authenticated, service_role;

-- Soft-close or close the month's periods (§3.6 step 3). Both are refused while a check fails unaccepted or a manual
-- task is open; closing also needs every area signed.
create or replace function statements.close_period(p_company uuid, p_checklist uuid, p_to text, p_reason text default 'Month-end close') returns void
language plpgsql volatile security definer set search_path = '' as $$
declare v_cl statements.checklist%rowtype; v_block integer; v_unsigned text; g text; v_old text; v_per ledger.period%rowtype;
begin
  if p_to not in ('soft_closed', 'closed') then raise exception 'Unknown target state %', p_to; end if;
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.close.execute') then
    raise exception 'No permission to close the month' using errcode = '42501';
  end if;
  select * into v_cl from statements.checklist where company_id = p_company and id = p_checklist for update;
  if v_cl.id is null then raise exception 'The checklist does not exist' using errcode = 'P0002'; end if;
  if v_cl.state = 'closed' then raise exception 'The month is already closed'; end if;
  if p_to = 'soft_closed' and v_cl.state = 'soft_closed' then raise exception 'The month is already soft-closed'; end if;
  if p_to = 'closed' and v_cl.state <> 'soft_closed' then raise exception 'Soft-close the month before closing it'; end if;
  perform statements.close_refresh(p_company, p_checklist);
  select count(*) into v_block from statements.checklist_task
   where company_id = p_company and checklist_id = p_checklist and state in ('pending', 'failed');
  if v_block > 0 then
    raise exception 'Closing is refused: % tasks are failing or open and not accepted', v_block using errcode = 'P0001';
  end if;
  if p_to = 'closed' then
    select string_agg(distinct t.area, ', ') into v_unsigned from statements.checklist_task t
     where t.company_id = p_company and t.checklist_id = p_checklist
       and not exists (select 1 from statements.signoff s where s.company_id = t.company_id and s.checklist_id = t.checklist_id and s.area = t.area and s.active);
    if v_unsigned is not null then raise exception 'Closing is refused: not signed off yet: %', v_unsigned using errcode = 'P0001'; end if;
  end if;
  select * into v_per from ledger.period where company_id = p_company and active and starts_on = v_cl.period_start;
  foreach g in array array['ledger', 'ar', 'ap', 'assets', 'banks'] loop
    execute format('select %I from ledger.period where company_id = $1 and id = $2', g || '_state') into v_old using p_company, v_per.id;
    if v_old is distinct from p_to and not (p_to = 'soft_closed' and v_old = 'closed') then
      execute format('update ledger.period set %I = $3 where company_id = $1 and id = $2', g || '_state') using p_company, v_per.id, p_to;
      insert into ledger.period_change (company_id, period_id, module_group, from_state, to_state, reason)
      values (p_company, v_per.id, g, v_old, p_to, p_reason);
    end if;
  end loop;
  if p_to = 'soft_closed' then
    update statements.checklist set state = 'soft_closed', soft_closed_by = auth.uid(), soft_closed_at = now() where company_id = p_company and id = p_checklist;
  else
    update statements.checklist set state = 'closed', closed_by = auth.uid(), closed_at = now() where company_id = p_company and id = p_checklist;
  end if;
end $$;
revoke all on function statements.close_period(uuid, uuid, text, text) from public;
grant execute on function statements.close_period(uuid, uuid, text, text) to authenticated, service_role;

-- The close monitor (§7): tasks with live state, who has signed, progress and open blockers.
create or replace function statements.close_status(p_company uuid, p_checklist uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare v_cl statements.checklist%rowtype; v_tasks jsonb; v_sign jsonb; v_areas jsonb; v_total integer; v_done integer; v_block integer;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'statements.checklist.view') then
    raise exception 'No permission to see the close' using errcode = '42501';
  end if;
  select * into v_cl from statements.checklist where company_id = p_company and id = p_checklist;
  if v_cl.id is null then raise exception 'The checklist does not exist' using errcode = 'P0002'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('key', t.template_key, 'seq', t.seq, 'area', t.area, 'kind', t.kind, 'check_key', t.check_key,
           'name_en', t.name_en, 'name_ar', t.name_ar, 'state', t.state, 'detail', t.detail, 'checked_at', t.checked_at,
           'accepted_by', t.accepted_by, 'accepted_reason', t.accepted_reason, 'accepted_at', t.accepted_at) order by t.seq), '[]'::jsonb),
         count(*), count(*) filter (where t.state in ('passed', 'accepted', 'done')), count(*) filter (where t.state in ('pending', 'failed'))
    into v_tasks, v_total, v_done, v_block
    from statements.checklist_task t where t.company_id = p_company and t.checklist_id = p_checklist;
  select coalesce(jsonb_agg(jsonb_build_object('area', s.area, 'signed_by', s.signed_by, 'signed_at', s.signed_at,
           'name_en', u.display_name_en, 'name_ar', u.display_name_ar) order by s.area), '[]'::jsonb)
    into v_sign
    from statements.signoff s left join core.app_user u on u.id = s.signed_by
   where s.company_id = p_company and s.checklist_id = p_checklist and s.active;
  select coalesce(jsonb_agg(jsonb_build_object('area', a.area, 'tasks', a.n, 'blocking', a.b,
           'signed', exists (select 1 from statements.signoff s where s.company_id = p_company and s.checklist_id = p_checklist and s.area = a.area and s.active)) order by a.area), '[]'::jsonb)
    into v_areas
    from (select area, count(*) n, count(*) filter (where state in ('pending', 'failed')) b
            from statements.checklist_task where company_id = p_company and checklist_id = p_checklist group by area) a;
  return jsonb_build_object('checklist_id', v_cl.id, 'period_start', v_cl.period_start, 'state', v_cl.state,
    'tasks', v_tasks, 'signoffs', v_sign, 'areas', v_areas,
    'progress', jsonb_build_object('done', v_done, 'total', v_total,
       'percent', case when v_total = 0 then 0 else round(100.0 * v_done / v_total, 1) end),
    'blockers_open', v_block);
end $$;
revoke all on function statements.close_status(uuid, uuid) from public;
grant execute on function statements.close_status(uuid, uuid) to authenticated, service_role;

-- ===============================================================================================================
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('statements', 'definition', 'statement definitions', 'تعريفات القوائم'),
  ('statements', 'run_log', 'statement runs', 'تشغيلات القوائم'),
  ('statements', 'checklist', 'close checklists', 'قوائم الإقفال'),
  ('statements', 'signoff', 'close sign-offs', 'اعتمادات الإقفال'),
  ('statements', 'pack', 'statement packs', 'حزم القوائم'),
  ('statements', 'scope', 'business line scopes', 'نطاقات خطوط الأعمال')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('statements.run.execute', 'statements', 'run', 'execute', 'Run financial statements', 'تشغيل القوائم المالية'),
  ('statements.run.business_line', 'statements', 'run', 'business_line', 'Run statements for own business lines', 'تشغيل القوائم لخطوط أعمالي'),
  ('statements.check.accept', 'statements', 'check', 'accept', 'Accept a failing close check', 'قبول فحص إقفال فاشل'),
  ('statements.close.execute', 'statements', 'close', 'execute', 'Soft-close and close the month', 'الإقفال المبدئي والنهائي للشهر'),
  ('statements.signoff.sign_ledger', 'statements', 'signoff', 'sign_ledger', 'Sign off the ledger area', 'اعتماد منطقة دفتر الأستاذ'),
  ('statements.signoff.sign_ar', 'statements', 'signoff', 'sign_ar', 'Sign off the receivables area', 'اعتماد منطقة الذمم المدينة'),
  ('statements.signoff.sign_ap', 'statements', 'signoff', 'sign_ap', 'Sign off the payables area', 'اعتماد منطقة الذمم الدائنة'),
  ('statements.signoff.sign_banks', 'statements', 'signoff', 'sign_banks', 'Sign off the banks area', 'اعتماد منطقة البنوك'),
  ('statements.signoff.sign_assets', 'statements', 'signoff', 'sign_assets', 'Sign off the assets area', 'اعتماد منطقة الأصول'),
  ('statements.signoff.sign_tax', 'statements', 'signoff', 'sign_tax', 'Sign off the tax area', 'اعتماد منطقة الضريبة');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('department_head', 'Department head', 'رئيس القسم', 'Signs off the receivables, payables, banks and assets areas of the month-end close.', 'يعتمد مناطق الذمم والبنوك والأصول في إقفال الشهر.'),
  ('business_line_admin', 'Business line administrator', 'مدير خط أعمال', 'Reads statements for the business lines assigned to them only.', 'يقرأ القوائم لخطوط الأعمال المعيّنة له فقط.')
on conflict (code) do nothing;

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.module = 'statements' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission
   where key in ('statements.definition.view', 'statements.run_log.view', 'statements.run.execute', 'statements.checklist.view',
                 'statements.checklist.create', 'statements.checklist.edit', 'statements.signoff.view', 'statements.pack.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission
   where module = 'statements' and (action = 'view' or key = 'statements.run.execute') on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'department_head', key from core.permission
   where key in ('statements.definition.view', 'statements.run.execute', 'statements.checklist.view', 'statements.signoff.view',
                 'statements.signoff.create', 'statements.signoff.sign_ar', 'statements.signoff.sign_ap',
                 'statements.signoff.sign_banks', 'statements.signoff.sign_assets')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'business_line_admin', key from core.permission
   where key in ('statements.definition.view', 'statements.run.business_line') on conflict do nothing;

commit;
