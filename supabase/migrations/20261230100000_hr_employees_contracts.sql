-- Phase 06 · part 1: People, employees and contracts (docs/design/modules/employees-and-contracts.md, ADR-0013).
-- Forward-only and additive: one new schema, no change to an earlier table. Applied locally only; never run against a
-- hosted database. The employee record, employment periods, dated assignments, positions with planned headcount, the
-- grade ladder and its pay bands, contracts with dated terms and pay lines, contract changes, and employee documents
-- with their terms. Identity numbers and pay sit in their own tables behind their own permissions (ADR-0013 decision 1).
-- Not built here (see docs/progress/phase-06-part-1.md): benefits, dependents, contacts, qualifications, social insurance
-- enrolment, the access views for directory and card, uploads, prints and the reminder jobs.
begin;

create schema if not exists hr;
grant usage on schema hr to authenticated, service_role;
alter default privileges in schema hr revoke all on tables from anon, authenticated, public;
alter default privileges in schema hr revoke execute on functions from public;
comment on schema hr is 'People: employees, assignments, contracts, pay lines, documents (employees-and-contracts.md).';

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration (§4 hr_setting, rule 3): a value with a start date and a source, never a constant in code.
create table hr.setting (
  key text not null check (key in ('probation_max_days', 'notice_days_default', 'notice_days_max',
                                   'contract_reminder_days', 'headcount_control', 'change_backdate_limit')),
  value text not null check (length(btrim(value)) > 0),
  valid_from date not null,
  source_ref text not null check (length(btrim(source_ref)) > 0)
);
select core.add_standard_columns('hr.setting', 'hr.setting');
create unique index setting_key on hr.setting (company_id, key, valid_from) where active;

-- The grade ladder and its dated pay bands (§3.8). Bands are readable only with the pay permission.
create table hr.grade (
  code text not null,
  name_en text not null,
  name_ar text not null,
  sort_order integer not null check (sort_order > 0),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.grade', 'hr.grade');
create unique index grade_code on hr.grade (company_id, code) where active;
create unique index grade_order on hr.grade (company_id, sort_order) where active;

create table hr.grade_band (
  grade_id uuid not null,
  currency char(3) not null references core.currency (code),
  min_basic numeric(19, 4) not null check (min_basic >= 0),
  max_basic numeric(19, 4) not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null check (length(btrim(source_ref)) > 0),
  check (max_basic >= min_basic),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.grade_band', 'hr.grade', false, null, 'created_by', false);
select core.add_link('hr.grade_band', 'grade_id', 'hr.grade');
alter table hr.grade_band add constraint grade_band_no_overlap exclude using gist (
  company_id with =, grade_id with =, currency with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- Positions with planned headcount by date (§3.8).
create table hr.position (
  code text not null,
  name_en text not null,
  name_ar text not null,
  department_id uuid,
  reports_to_id uuid,
  grade_from_id uuid,
  grade_to_id uuid,
  description_en text,
  description_ar text,
  status text not null default 'active' check (status in ('active', 'closed')),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.position', 'hr.position');
create unique index position_code on hr.position (company_id, code) where active;
select core.add_link('hr.position', 'department_id', 'org.department');
select core.add_link('hr.position', 'reports_to_id', 'hr.position');
select core.add_link('hr.position', 'grade_from_id', 'hr.grade');
select core.add_link('hr.position', 'grade_to_id', 'hr.grade');

create table hr.position_headcount (
  position_id uuid not null,
  planned integer not null check (planned >= 0),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.position_headcount', 'hr.position');
select core.add_link('hr.position_headcount', 'position_id', 'hr.position');
alter table hr.position_headcount add constraint position_headcount_no_overlap exclude using gist (
  company_id with =, position_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- ---------------------------------------------------------------------------------------------------------------
-- The employee: the employment record of one person party in one company (§4). No identity number and no pay here.
create table hr.employee (
  party_id uuid not null,
  number text,
  status text not null default 'draft' check (status in ('draft', 'active', 'on_notice', 'left', 'cancelled')),
  first_hired_on date,
  user_id uuid,
  prepared_by uuid not null,
  activated_by uuid,
  activated_at timestamptz,
  check (status in ('draft', 'cancelled') or number is not null)
);
-- Policies are written below (own and team scopes), not the standard ones.
select core.add_standard_columns('hr.employee', 'hr.employee', false, null, 'created_by', false);
select core.add_link('hr.employee', 'party_id', 'masterdata.party');
create unique index employee_party on hr.employee (company_id, party_id) where active;
create unique index employee_number on hr.employee (company_id, number) where number is not null;
create index employee_user on hr.employee (company_id, user_id) where user_id is not null;

create table hr.employment_period (
  employee_id uuid not null,
  started_on date not null,
  ended_on date,
  end_kind text check (end_kind in ('resignation', 'termination', 'contract_end', 'retirement', 'death', 'other')),
  last_working_day date,
  end_reason text,
  check (ended_on is null or ended_on >= started_on),
  check ((ended_on is null) = (end_kind is null))
);
select core.add_standard_columns('hr.employment_period', 'hr.employee', false, null, 'created_by', false);
select core.add_link('hr.employment_period', 'employee_id', 'hr.employee');
-- One open period at a time (§5 rule 8): the database refuses overlaps.
alter table hr.employment_period add constraint employment_period_no_overlap exclude using gist (
  company_id with =, employee_id with =, daterange(started_on, ended_on, '[]') with &&) where (active);

-- Assignments are dated rows; periods of one employee never overlap (§3.2, §5 rule 8).
create table hr.assignment (
  employee_id uuid not null,
  department_id uuid,
  position_id uuid,
  manager_employee_id uuid,
  branch_id uuid,
  grade_id uuid,
  work_calendar_id uuid,
  kind text not null check (kind in ('hire', 'transfer', 'promotion', 'manager_change', 'location_change', 'secondment', 'bulk')),
  valid_from date not null,
  valid_to date,
  change_id uuid,
  reason text,
  check (valid_to is null or valid_to >= valid_from),
  check (manager_employee_id is null or manager_employee_id <> employee_id)
);
select core.add_standard_columns('hr.assignment', 'hr.assignment', false, null, 'created_by', false);
select core.add_link('hr.assignment', 'employee_id', 'hr.employee');
select core.add_link('hr.assignment', 'department_id', 'org.department');
select core.add_link('hr.assignment', 'position_id', 'hr.position');
select core.add_link('hr.assignment', 'manager_employee_id', 'hr.employee');
select core.add_link('hr.assignment', 'branch_id', 'core.branch');
select core.add_link('hr.assignment', 'grade_id', 'hr.grade');
select core.add_link('hr.assignment', 'work_calendar_id', 'org.working_calendar');
alter table hr.assignment add constraint assignment_no_overlap exclude using gist (
  company_id with =, employee_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- ---------------------------------------------------------------------------------------------------------------
-- Contracts (§3.3): one contract per employment period, dated terms, dated pay lines.
create table hr.contract (
  employee_id uuid not null,
  period_id uuid not null,
  number text,
  status text not null default 'draft' check (status in ('draft', 'pending_approval', 'active', 'ended', 'cancelled')),
  started_on date not null,
  ended_on date,
  prepared_by uuid not null,
  approved_by uuid,
  approved_at timestamptz,
  check (status in ('draft', 'pending_approval', 'cancelled') or number is not null),
  check (status <> 'active' or approved_by is not null),
  check (ended_on is null or ended_on >= started_on)
);
select core.add_standard_columns('hr.contract', 'hr.contract', false, null, 'created_by', false);
select core.add_link('hr.contract', 'employee_id', 'hr.employee');
select core.add_link('hr.contract', 'period_id', 'hr.employment_period');
create unique index contract_number on hr.contract (company_id, number) where number is not null;
-- One live contract per employment period (§5 rule 8).
create unique index contract_one_live on hr.contract (company_id, period_id) where status in ('draft', 'pending_approval', 'active') and active;

create table hr.contract_change (
  contract_id uuid not null,
  employee_id uuid not null,
  number text,
  kind text not null check (kind in ('increment', 'promotion', 'transfer', 'renewal', 'terms_change', 'conversion', 'pay_structure_change')),
  effective_on date not null,
  reason text not null check (length(btrim(reason)) >= 3),
  status text not null default 'pending_approval' check (status in ('pending_approval', 'approved', 'rejected', 'cancelled')),
  payload jsonb not null default '{}'::jsonb,
  requested_by uuid not null,
  decided_by uuid,
  decided_at timestamptz,
  decision_note text,
  check (status = 'pending_approval' or decided_by is not null)
);
select core.add_standard_columns('hr.contract_change', 'hr.contract', false, null, 'created_by', false);
select core.add_link('hr.contract_change', 'contract_id', 'hr.contract');
select core.add_link('hr.contract_change', 'employee_id', 'hr.employee');
alter table hr.assignment add constraint assignment_change_fk foreign key (company_id, change_id) references hr.contract_change (company_id, id) on delete restrict;

create table hr.contract_term (
  contract_id uuid not null,
  employee_id uuid not null,
  kind text not null check (kind in ('fixed_term', 'open_ended')),
  valid_from date not null,
  valid_to date,
  ends_on date,
  probation_days integer not null default 0 check (probation_days >= 0),
  probation_ends_on date,
  notice_days integer not null check (notice_days >= 0),
  hours_per_week numeric(5, 2) not null check (hours_per_week > 0 and hours_per_week <= 168),
  labour_platform_ref text,
  change_id uuid,
  check (valid_to is null or valid_to >= valid_from),
  check ((kind = 'fixed_term') = (ends_on is not null)),
  check (ends_on is null or ends_on >= valid_from)
);
select core.add_standard_columns('hr.contract_term', 'hr.contract', false, null, 'created_by', false);
select core.add_link('hr.contract_term', 'contract_id', 'hr.contract');
select core.add_link('hr.contract_term', 'employee_id', 'hr.employee');
alter table hr.contract_term add constraint contract_term_change_fk foreign key (company_id, change_id) references hr.contract_change (company_id, id) on delete restrict;
alter table hr.contract_term add constraint contract_term_no_overlap exclude using gist (
  company_id with =, contract_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table hr.pay_element_type (
  code text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null default 'earning' check (kind in ('earning', 'deduction_standing')),
  is_basic boolean not null default false,
  valid_from date not null,
  valid_to date,
  source_ref text not null check (length(btrim(source_ref)) > 0)
);
select core.add_standard_columns('hr.pay_element_type', 'hr.contract');
create unique index pay_element_type_code on hr.pay_element_type (company_id, code) where active;

create table hr.pay_line (
  contract_id uuid not null,
  employee_id uuid not null,
  element_type_id uuid not null,
  amount numeric(19, 4) not null check (amount >= 0),
  currency char(3) not null references core.currency (code),
  valid_from date not null,
  valid_to date,
  change_id uuid,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.pay_line', 'hr.contract', false, null, 'created_by', false);
select core.add_link('hr.pay_line', 'contract_id', 'hr.contract');
select core.add_link('hr.pay_line', 'employee_id', 'hr.employee');
select core.add_link('hr.pay_line', 'element_type_id', 'hr.pay_element_type');
alter table hr.pay_line add constraint pay_line_change_fk foreign key (company_id, change_id) references hr.contract_change (company_id, id) on delete restrict;
alter table hr.pay_line add constraint pay_line_no_overlap exclude using gist (
  company_id with =, contract_id with =, element_type_id with =, currency with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- ---------------------------------------------------------------------------------------------------------------
-- Documents (§3.5): the number is a separate table behind the identity permission; the manager sees status only.
create table hr.document_type (
  code text not null,
  name_en text not null,
  name_ar text not null,
  country char(2) not null,
  identity_kind text not null default 'none' check (identity_kind in ('primary_id', 'secondary_id', 'none')),
  expires boolean not null default true,
  reminder_days integer[] not null default '{90,60,30,7}',
  renewal_lead_days integer not null default 30 check (renewal_lead_days >= 0),
  expected_cost numeric(19, 4) check (expected_cost is null or expected_cost >= 0),
  cost_currency char(3) references core.currency (code),
  cost_paid_by text not null default 'company' check (cost_paid_by in ('company', 'employee')),
  valid_from date not null,
  valid_to date,
  source_ref text not null check (length(btrim(source_ref)) > 0),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('hr.document_type', 'hr.document');
create unique index document_type_code on hr.document_type (company_id, code) where active;

create table hr.employee_document (
  employee_id uuid not null,
  type_id uuid not null,
  issuing_country char(2),
  profession_on_permit text,
  status text not null default 'active' check (status in ('active', 'renewal_in_progress', 'closed')),
  replaces_id uuid,
  health_restricted boolean not null default false
);
select core.add_standard_columns('hr.employee_document', 'hr.document', false, null, 'created_by', false);
select core.add_link('hr.employee_document', 'employee_id', 'hr.employee');
select core.add_link('hr.employee_document', 'type_id', 'hr.document_type');
select core.add_link('hr.employee_document', 'replaces_id', 'hr.employee_document');

-- The number is fill-once and sensitive; it lives apart so no list, export or search reaches it by accident.
create table hr.document_number (
  document_id uuid not null,
  employee_id uuid not null,
  number text not null check (length(btrim(number)) > 0)
);
select core.add_standard_columns('hr.document_number', 'hr.document', false, null, 'created_by', false);
select core.add_link('hr.document_number', 'document_id', 'hr.employee_document');
select core.add_link('hr.document_number', 'employee_id', 'hr.employee');
create unique index document_number_one on hr.document_number (company_id, document_id);

create table hr.document_term (
  document_id uuid not null,
  employee_id uuid not null,
  issued_on date,
  expires_on date,
  cost numeric(19, 4) check (cost is null or cost >= 0),
  currency char(3) references core.currency (code),
  paid_by text check (paid_by in ('company', 'employee')),
  state text not null default 'current' check (state in ('current', 'superseded', 'ended')),
  check (expires_on is null or issued_on is null or expires_on >= issued_on)
);
select core.add_standard_columns('hr.document_term', 'hr.document', false, null, 'created_by', false);
select core.add_link('hr.document_term', 'document_id', 'hr.employee_document');
select core.add_link('hr.document_term', 'employee_id', 'hr.employee');
create unique index document_term_one_current on hr.document_term (company_id, document_id) where state = 'current' and active;

-- Every read of an identity, pay or health field is logged (§5 rule 12).
create table hr.access_log (
  employee_id uuid not null,
  user_id uuid not null,
  class text not null check (class in ('identity', 'pay', 'health')),
  fields text[] not null default '{}',
  at timestamptz not null default now()
);
select core.add_standard_columns('hr.access_log', 'hr.access_log', false, null, 'created_by', false);
select core.add_link('hr.access_log', 'employee_id', 'hr.employee');

-- ---------------------------------------------------------------------------------------------------------------
-- Row scopes: Company for HR roles, Team for managers, Own for employees (§8). Definer functions avoid policy recursion.
create or replace function hr.is_self(p_company uuid, p_employee uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from hr.employee e where e.company_id = p_company and e.id = p_employee
                   and e.user_id is not null and e.user_id = auth.uid())
$$;

-- The employees below the signed-in user, direct and indirect, by the assignments valid today.
create or replace function hr.my_team(p_company uuid) returns setof uuid
language sql stable security definer set search_path = '' as $$
  with recursive me as (
    select e.id from hr.employee e where e.company_id = p_company and e.user_id = auth.uid() and e.active
  ), team as (
    select a.employee_id, 1 as depth from hr.assignment a
     where a.company_id = p_company and a.active and a.manager_employee_id in (select id from me)
       and core.business_date() between a.valid_from and coalesce(a.valid_to, 'infinity'::date)
    union
    select a.employee_id, t.depth + 1 from hr.assignment a join team t on a.manager_employee_id = t.employee_id
     where a.company_id = p_company and a.active and t.depth < 12
       and core.business_date() between a.valid_from and coalesce(a.valid_to, 'infinity'::date)
  )
  select distinct employee_id from team
$$;

create or replace function hr.in_team(p_company uuid, p_employee uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select p_employee in (select hr.my_team(p_company))
$$;

revoke all on function hr.is_self(uuid, uuid), hr.my_team(uuid), hr.in_team(uuid, uuid) from public;
grant execute on function hr.is_self(uuid, uuid), hr.my_team(uuid), hr.in_team(uuid, uuid) to authenticated, service_role;

-- One policy writer for the employee-scoped tables. `p_read` says who else may read: self, team, or neither.
create or replace function hr.add_scope_policies(p_table regclass, p_perm text, p_emp_col text, p_team boolean, p_read_perm text default null)
returns void language plpgsql set search_path = '' as $$
declare v_view text := coalesce(p_read_perm, p_perm || '.view');
begin
  execute format('drop policy if exists company_read on %s', p_table);
  execute format($f$
    create policy company_read on %1$s for select to authenticated using (
      company_id = (select core.current_company_id())
      and ((select core.has_permission(core.current_company_id(), %2$L))
           or (hr.is_self(company_id, %3$I) and (select core.has_permission(core.current_company_id(), 'hr.employee.view_own')))
           or (%4$s and (select core.has_permission(core.current_company_id(), 'hr.employee.view_team')) and hr.in_team(company_id, %3$I))))$f$, p_table, v_view, p_emp_col, p_team::text);
  execute format('drop policy if exists company_insert on %s', p_table);
  execute format($f$
    create policy company_insert on %1$s for insert to authenticated with check (
      (select core.in_command()) and company_id = (select core.current_company_id())
      and (select core.has_permission(core.current_company_id(), %2$L)))$f$, p_table, p_perm || '.create');
  execute format('drop policy if exists company_update on %s', p_table);
  execute format($f$
    create policy company_update on %1$s for update to authenticated
    using ((select core.in_command()) and company_id = (select core.current_company_id())
           and ((select core.has_permission(core.current_company_id(), %2$L))
                or (select core.has_permission(core.current_company_id(), %3$L))))
    with check (company_id = (select core.current_company_id()))$f$, p_table, p_perm || '.edit', p_perm || '.deactivate');
end $$;

-- Employment data: HR, the team's manager and the employee themself.
select hr.add_scope_policies('hr.employee', 'hr.employee', 'id', true);
select hr.add_scope_policies('hr.employment_period', 'hr.employee', 'employee_id', true);
select hr.add_scope_policies('hr.assignment', 'hr.assignment', 'employee_id', true);
select hr.add_scope_policies('hr.contract', 'hr.contract', 'employee_id', true);
select hr.add_scope_policies('hr.contract_term', 'hr.contract', 'employee_id', true);
select hr.add_scope_policies('hr.contract_change', 'hr.contract', 'employee_id', true);
select hr.add_scope_policies('hr.employee_document', 'hr.document', 'employee_id', true);
select hr.add_scope_policies('hr.document_term', 'hr.document', 'employee_id', true);
-- Identity numbers: the identity right or the employee themself; never the manager (§8 reduced card).
select hr.add_scope_policies('hr.document_number', 'hr.document', 'employee_id', false, 'hr.employee.view_identity');
-- Pay: the pay right or the employee themself; a pay write needs the pay right as well as the contract right.
select hr.add_scope_policies('hr.pay_line', 'hr.contract', 'employee_id', false, 'hr.salary.view');
create policy salary_write_insert on hr.pay_line as restrictive for insert to authenticated
  with check ((select core.has_permission(core.current_company_id(), 'hr.salary.view')));
create policy salary_write_update on hr.pay_line as restrictive for update to authenticated
  using ((select core.has_permission(core.current_company_id(), 'hr.salary.view')));
-- Pay bands: readable only with the pay right; written with the grade right.
create policy company_read on hr.grade_band for select to authenticated using (
  company_id = (select core.current_company_id())
  and (select core.has_permission(core.current_company_id(), 'hr.salary.view')));
create policy company_insert on hr.grade_band for insert to authenticated with check (
  (select core.in_command()) and company_id = (select core.current_company_id())
  and (select core.has_permission(core.current_company_id(), 'hr.grade.create'))
  and (select core.has_permission(core.current_company_id(), 'hr.salary.view')));
create policy company_update on hr.grade_band for update to authenticated
  using ((select core.in_command()) and company_id = (select core.current_company_id())
         and (select core.has_permission(core.current_company_id(), 'hr.grade.edit'))
         and (select core.has_permission(core.current_company_id(), 'hr.salary.view')))
  with check (company_id = (select core.current_company_id()));
-- Pay of the employee themself needs only the own-record right (above); the manager never reaches pay.
-- The access log: written by the logging function only; read with its own permission.
create policy company_read on hr.access_log for select to authenticated using (
  company_id = (select core.current_company_id())
  and (select core.has_permission(core.current_company_id(), 'hr.access_log.view')));

-- ---------------------------------------------------------------------------------------------------------------
-- Dated rows are never edited after they are written (§5 rule 2): only the closing date (or deactivation of a draft's row) may change.
create or replace function hr.tg_dated_immutable() returns trigger language plpgsql set search_path = '' as $$
declare v_keys text[] := array['valid_to', 'active', 'updated_at', 'updated_by', 'version'];
begin
  if (to_jsonb(new) - v_keys) is distinct from (to_jsonb(old) - v_keys) then
    raise exception 'An approved % row is never edited; close it and add a new dated row', tg_table_name using errcode = '23514';
  end if;
  return new;
end $$;
do $$ declare t text; begin
  foreach t in array array['assignment', 'contract_term', 'pay_line'] loop
    execute format('create trigger zz_dated_immutable before update on hr.%I for each row execute function hr.tg_dated_immutable()', t);
  end loop;
end $$;

-- A document number is fill-once (§3.5 rule 2): a changed number is a new document that replaces the old one.
create or replace function hr.tg_number_fill_once() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.number is distinct from old.number or new.document_id <> old.document_id then
    raise exception 'A document number is fill-once; add a replacing document' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger zz_fill_once before update on hr.document_number for each row execute function hr.tg_number_fill_once();

-- Two employees of one company cannot hold the same active identity number (§5 rule 20).
create unique index document_number_identity on hr.document_number (company_id, md5(number)) where active;

-- ---------------------------------------------------------------------------------------------------------------
-- Logged reads of the sensitive classes (§5 rule 12). The identity number is returned only by this function.
create or replace function hr.log_access(p_employee uuid, p_class text, p_fields text[]) returns void
language plpgsql security definer set search_path = '' as $$
declare v_company uuid := core.current_company_id();
begin
  if p_class not in ('identity', 'pay', 'health') then raise exception 'unknown class' using errcode = '22023'; end if;
  if not (core.has_permission(v_company, case p_class when 'identity' then 'hr.employee.view_identity'
                                                       when 'pay' then 'hr.salary.view' else 'hr.health.view' end)
          or hr.is_self(v_company, p_employee)) then
    raise exception 'Not allowed to read this class of data' using errcode = '42501';
  end if;
  insert into hr.access_log (company_id, employee_id, user_id, class, fields, source) values (v_company, p_employee, auth.uid(), p_class, p_fields, 'system');
end $$;

create or replace function hr.read_document_number(p_document uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare v_company uuid := core.current_company_id(); v_emp uuid; v_number text;
begin
  select n.employee_id, n.number into v_emp, v_number from hr.document_number n where n.company_id = v_company and n.document_id = p_document;
  if v_emp is null then return null; end if;
  perform hr.log_access(v_emp, 'identity', array['document_number']);
  return v_number;
end $$;
revoke all on function hr.log_access(uuid, text, text[]), hr.read_document_number(uuid) from public;
grant execute on function hr.log_access(uuid, text, text[]), hr.read_document_number(uuid) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Reads: the occupied headcount of a position on a date, and the status of every employee document (no numbers).
create or replace function hr.position_occupancy(p_position uuid, p_on date) returns integer
language sql stable security definer set search_path = '' as $$
  select count(distinct a.employee_id)::int from hr.assignment a join hr.employee e on e.company_id = a.company_id and e.id = a.employee_id
   where a.company_id = core.current_company_id() and a.position_id = p_position and a.active
     and e.status in ('active', 'on_notice') and p_on between a.valid_from and coalesce(a.valid_to, 'infinity'::date)
$$;
revoke all on function hr.position_occupancy(uuid, date) from public;
grant execute on function hr.position_occupancy(uuid, date) to authenticated, service_role;

create view hr.document_status with (security_invoker = true) as
  select d.company_id, d.id as document_id, d.employee_id, t.code as type_code, t.name_en as type_name_en, t.name_ar as type_name_ar,
         m.expires_on, (m.expires_on - core.business_date()) as days_left,
         case when m.expires_on is null then 'valid'
              when m.expires_on < core.business_date() then 'lapsed'
              when m.expires_on - core.business_date() <= 90 then 'expiring' else 'valid' end as state,
         d.status
    from hr.employee_document d
    join hr.document_type t on t.company_id = d.company_id and t.id = d.type_id
    left join hr.document_term m on m.company_id = d.company_id and m.document_id = d.id and m.state = 'current' and m.active
   where d.active and d.status <> 'closed';
grant select on hr.document_status to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('hr', 'employee', 'employees', 'الموظفين'),
  ('hr', 'assignment', 'assignments', 'التكليفات الوظيفية'),
  ('hr', 'position', 'positions', 'الوظائف'),
  ('hr', 'grade', 'grades', 'الدرجات'),
  ('hr', 'contract', 'contracts', 'العقود'),
  ('hr', 'document', 'employee documents', 'وثائق الموظفين'),
  ('hr', 'setting', 'HR settings', 'إعدادات الموارد البشرية')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar, sensitive) values
  ('hr.employee.view_identity', 'hr', 'employee', 'view_identity', 'View employee identity numbers', 'عرض أرقام هوية الموظفين', true),
  ('hr.employee.view_own', 'hr', 'employee', 'view_own', 'View own employee record', 'عرض سجلي الوظيفي', false),
  ('hr.employee.view_team', 'hr', 'employee', 'view_team', 'View the reduced card of the team', 'عرض البطاقة المختصرة للفريق', false),
  ('hr.employee.approve', 'hr', 'employee', 'approve', 'Approve employee activation', 'اعتماد تفعيل الموظفين', false),
  ('hr.contract.approve', 'hr', 'contract', 'approve', 'Approve contract changes', 'اعتماد تعديلات العقود', false),
  ('hr.salary.view', 'hr', 'salary', 'view', 'View employee pay', 'عرض أجور الموظفين', true),
  ('hr.health.view', 'hr', 'health', 'view', 'View health-restricted attachments', 'عرض المرفقات الصحية المقيدة', true),
  ('hr.access_log.view', 'hr', 'access_log', 'view', 'View the access log of sensitive HR data', 'عرض سجل الاطلاع على بيانات الموارد البشرية الحساسة', false);

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('hr_officer', 'HR officer', 'موظف موارد بشرية', 'Prepares employees, contracts and documents; sees identity numbers; does not approve.', 'يجهز الموظفين والعقود والوثائق ويرى أرقام الهوية ولا يعتمد.'),
  ('hr_manager', 'HR manager', 'مدير الموارد البشرية', 'Everything an HR officer does, plus approvals, pay and the department structure.', 'كل ما يفعله موظف الموارد البشرية مع الاعتمادات والأجور.'),
  ('department_manager', 'Department manager', 'مدير إدارة', 'Sees the reduced card of their own team: no pay and no identity numbers.', 'يرى البطاقة المختصرة لفريقه دون الأجور وأرقام الهوية.'),
  ('employee', 'Employee', 'موظف', 'Sees their own card, contract, pay and documents.', 'يرى بطاقته وعقده وأجره ووثائقه.')
on conflict (code) do nothing;

-- The company administrator holds none of the HR rights by default (ADR-0013 decision 1): no grant to it here.
insert into core.role_template_permission (template_code, permission_key)
  select 'hr_officer', key from core.permission
   where (module = 'hr' and action in ('view', 'create', 'edit') and object in ('employee', 'assignment', 'position', 'contract', 'document'))
      or key in ('hr.employee.view_identity', 'hr.grade.view', 'masterdata.party.view', 'masterdata.party.create', 'org.department.view', 'org.branch.view', 'core.branch.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'hr_manager', key from core.permission
   where module = 'hr' or key in ('masterdata.party.view', 'masterdata.party.create', 'org.department.view', 'core.branch.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'department_manager', key from core.permission
   where key in ('hr.employee.view_team', 'hr.employee.view_own', 'hr.position.view', 'org.department.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'employee', key from core.permission
   where key in ('hr.employee.view_own')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where key in ('hr.salary.view', 'hr.employee.view', 'hr.assignment.view', 'hr.contract.view', 'hr.position.view', 'hr.grade.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where module = 'hr' and action = 'view' and object <> 'salary'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key) values ('auditor', 'hr.access_log.view') on conflict do nothing;

commit;
