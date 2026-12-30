-- Phase 06 · part 3: onboarding and offboarding (docs/design/modules/onboarding-and-offboarding.md, ADR-0015).
-- Forward-only and additive. Applied locally only; never run against a hosted database.
-- Checklist templates (dated, one per direction with optional conditions on leaving kind and department), cases that
-- copy them at activation and at end of employment, case items with owners, clearance signatures per area, the plain
-- issued-item list (equipment and cards; no values; ADR-0015 decision 2 is held at this stand-in until the asset
-- module has its own specification), and restricted exit interviews.
-- The case table is `hr.employee_case` (the specification's `case` is a reserved word in SQL).
-- Not built here: links to personal tasks (the `tasks` schema does not exist yet; `case_item.task_id` stays empty),
-- the settlement itself (end of service #90 reads `hr.settlement_gate`), the clearance certificate print and KPIs.
begin;

-- ---------------------------------------------------------------------------------------------------------------
-- Two more dated settings (§4 hr_setting): the clearance gate (decision 1) and the overdue rule for onboarding.
alter table hr.setting drop constraint if exists setting_key_check;
alter table hr.setting add constraint setting_key_check check (key in (
  'probation_max_days', 'notice_days_default', 'notice_days_max', 'contract_reminder_days', 'headcount_control',
  'change_backdate_limit', 'clearance_gate', 'onboarding_overdue_after_probation'));

-- ---------------------------------------------------------------------------------------------------------------
-- Checklist templates (§4). A template is a dated version of a code; the version valid on the anchor date is used, and
-- the most specific match wins (leaving kind, then department; decision 3, applied by default).
create table hr.checklist_template (
  code text not null check (code ~ '^[a-z0-9_]+$'),
  direction text not null check (direction in ('onboarding', 'offboarding')),
  name_en text not null check (length(btrim(name_en)) > 0),
  name_ar text not null check (length(btrim(name_ar)) > 0),
  leaving_kind text check (leaving_kind in ('resignation', 'termination', 'contract_end', 'retirement', 'death', 'other')),
  department_id uuid,
  valid_from date not null,
  valid_to date,
  source_ref text not null check (length(btrim(source_ref)) > 0),
  check (valid_to is null or valid_to >= valid_from),
  check (direction = 'offboarding' or leaving_kind is null)
);
select core.add_standard_columns('hr.checklist_template', 'hr.checklist');
select core.add_link('hr.checklist_template', 'department_id', 'org.department');
create unique index checklist_template_version on hr.checklist_template (company_id, code, valid_from) where active;
alter table hr.checklist_template add constraint checklist_template_no_overlap exclude using gist (
  company_id with =, code with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table hr.checklist_template_item (
  template_id uuid not null,
  sort_order integer not null check (sort_order > 0),
  title_en text not null check (length(btrim(title_en)) > 0),
  title_ar text not null check (length(btrim(title_ar)) > 0),
  -- Who does it (decision 4): a named user, a role queue (a role template code, or `hr`), or the employee's manager.
  owner_kind text not null check (owner_kind in ('user', 'role', 'manager', 'hr')),
  owner_user_id uuid,
  owner_role text,
  anchor text not null check (anchor in ('start', 'last_working_day')),
  offset_days integer not null default 0 check (offset_days between -365 and 365),
  required boolean not null default true,
  clearance_area text check (clearance_area ~ '^[a-z_]+$'),
  action text not null default 'task' check (action in ('task', 'issue_item', 'collect_document', 'exit_interview')),
  check (owner_kind <> 'user' or owner_user_id is not null),
  check (owner_kind <> 'role' or owner_role is not null)
);
select core.add_standard_columns('hr.checklist_template_item', 'hr.checklist');
select core.add_link('hr.checklist_template_item', 'template_id', 'hr.checklist_template');
create unique index checklist_template_item_order on hr.checklist_template_item (company_id, template_id, sort_order) where active;

-- ---------------------------------------------------------------------------------------------------------------
-- Cases (§4): one per employment period and direction, copied from the template when it opens (§5 rules 1, 2).
create table hr.employee_case (
  employee_id uuid not null,
  period_id uuid not null,
  direction text not null check (direction in ('onboarding', 'offboarding')),
  status text not null default 'open' check (status in ('open', 'completed', 'cleared', 'closed')),
  anchor_date date not null,
  leaving_kind text check (leaving_kind in ('resignation', 'termination', 'contract_end', 'retirement', 'death', 'other')),
  template_id uuid,
  opened_at timestamptz not null default now(),
  completed_at timestamptz,
  cleared_at timestamptz,
  closed_at timestamptz,
  closed_by uuid,
  closed_reason text,
  -- Items still open when the HR manager closed an uncleared case (§3.2 step 5): titles and owners, listed in the record.
  open_at_close jsonb,
  -- The HR manager's override of the clearance gate (§5 rule 6), logged here and in the command log.
  gate_override_by uuid,
  gate_override_at timestamptz,
  gate_override_reason text,
  check (status <> 'completed' or direction = 'onboarding'),
  check (status <> 'cleared' or direction = 'offboarding'),
  check (gate_override_by is null or length(btrim(gate_override_reason)) >= 3)
);
select core.add_standard_columns('hr.employee_case', 'hr.case', false, null, 'created_by', false);
select core.add_link('hr.employee_case', 'employee_id', 'hr.employee');
select core.add_link('hr.employee_case', 'period_id', 'hr.employment_period');
select core.add_link('hr.employee_case', 'template_id', 'hr.checklist_template');
create unique index employee_case_one on hr.employee_case (company_id, period_id, direction) where active;

create table hr.case_item (
  case_id uuid not null,
  employee_id uuid not null,
  direction text not null check (direction in ('onboarding', 'offboarding')),
  template_item_id uuid,
  sort_order integer not null,
  title_en text not null,
  title_ar text not null,
  owner_kind text not null check (owner_kind in ('user', 'role', 'manager', 'hr')),
  -- Resolved when the case opens: a named user, the manager's user on the due date, or a role queue.
  owner_user_id uuid,
  owner_role text,
  due_on date not null,
  required boolean not null,
  clearance_area text,
  action text not null check (action in ('task', 'issue_item', 'collect_document', 'exit_interview')),
  status text not null default 'open' check (status in ('open', 'done', 'skipped')),
  done_by uuid,
  done_at timestamptz,
  skip_reason text,
  note text,
  -- The personal task of the owner (personal-tasks.md); empty until the tasks module exists.
  task_id uuid,
  check (owner_user_id is not null or owner_role is not null),
  check (status <> 'skipped' or length(btrim(skip_reason)) >= 3),
  check (status = 'open' or done_by is not null)
);
select core.add_standard_columns('hr.case_item', 'hr.case', false, null, 'created_by', false);
select core.add_link('hr.case_item', 'case_id', 'hr.employee_case');
select core.add_link('hr.case_item', 'employee_id', 'hr.employee');
select core.add_link('hr.case_item', 'template_item_id', 'hr.checklist_template_item');
create index case_item_owner on hr.case_item (company_id, owner_user_id) where status = 'open';

-- Clearance (§3.2 step 3): one current signature per area; a signature is withdrawn with a reason, never deleted.
create table hr.clearance_signature (
  case_id uuid not null,
  employee_id uuid not null,
  area text not null check (area ~ '^[a-z_]+$'),
  signed_by uuid not null,
  signed_at timestamptz not null default now(),
  withdrawn_by uuid,
  withdrawn_at timestamptz,
  reason text,
  check ((withdrawn_by is null) = (withdrawn_at is null)),
  check (withdrawn_by is null or length(btrim(reason)) >= 3)
);
select core.add_standard_columns('hr.clearance_signature', 'hr.case', false, null, 'created_by', false);
select core.add_link('hr.clearance_signature', 'case_id', 'hr.employee_case');
select core.add_link('hr.clearance_signature', 'employee_id', 'hr.employee');
create unique index clearance_signature_current on hr.clearance_signature (company_id, case_id, area) where withdrawn_at is null and active;

-- Issued items (§3.3): what was given and what came back. No value is ever recorded. A plain stand-in until the asset
-- module (#79) holds custody (ADR-0015 decision 2); its links replace this list then.
create table hr.issued_item (
  employee_id uuid not null,
  description text not null check (length(btrim(description)) >= 2),
  reference text,
  issued_on date not null,
  returned_on date,
  condition text check (condition in ('good', 'damaged', 'lost')),
  note text,
  case_item_id uuid,
  return_case_item_id uuid,
  check ((returned_on is null) = (condition is null)),
  check (returned_on is null or returned_on >= issued_on),
  check (condition is distinct from 'lost' or length(btrim(note)) >= 3)
);
select core.add_standard_columns('hr.issued_item', 'hr.case', false, null, 'created_by', false);
select core.add_link('hr.issued_item', 'employee_id', 'hr.employee');
select core.add_link('hr.issued_item', 'case_item_id', 'hr.case_item');
select core.add_link('hr.issued_item', 'return_case_item_id', 'hr.case_item');

-- Exit interview (§3.4): restricted to the HR manager role; never an input to a rating or a score.
create table hr.exit_interview (
  case_id uuid not null,
  employee_id uuid not null,
  interviewer_id uuid not null,
  held_on date not null,
  reasons text[] not null default '{}' check (reasons <@ array['pay', 'career', 'manager', 'workload', 'location',
    'family', 'health', 'study', 'relocation', 'contract_end', 'other']::text[]),
  notes text
);
select core.add_standard_columns('hr.exit_interview', 'hr.exit_interview', false, null, 'created_by', false);
select core.add_link('hr.exit_interview', 'case_id', 'hr.employee_case');
select core.add_link('hr.exit_interview', 'employee_id', 'hr.employee');
create unique index exit_interview_one on hr.exit_interview (company_id, case_id) where active;

-- ---------------------------------------------------------------------------------------------------------------
-- Who owns an item: the named user, or a holder of the role queue (`hr` means the HR officer and HR manager roles).
create or replace function hr.holds_queue(p_company uuid, p_role text) returns boolean
language sql stable security definer set search_path = '' as $$
  select p_role is not null and exists (
    select 1 from core.membership m
      join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
      join core.role r on r.company_id = mr.company_id and r.id = mr.role_id and r.active
     where m.user_id = auth.uid() and m.company_id = p_company and m.active and m.status = 'active'
       and (r.code = p_role or r.template_code = p_role
            or (p_role = 'hr' and r.template_code in ('hr_officer', 'hr_manager'))))
$$;

create or replace function hr.owns(p_company uuid, p_user uuid, p_role text) returns boolean
language sql stable security definer set search_path = '' as $$
  select (p_user is not null and p_user = auth.uid()) or hr.holds_queue(p_company, p_role)
$$;

-- An item owner sees the case status (§5 rule 9), not the other items' notes.
create or replace function hr.owns_item_in_case(p_company uuid, p_case uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from hr.case_item i where i.company_id = p_company and i.case_id = p_case and i.active
                   and hr.owns(p_company, i.owner_user_id, i.owner_role))
$$;

-- Progress counts that an owner needs to close their area or the case, without reading the other items.
create or replace function hr.case_progress(p_case uuid)
returns table (required_total int, required_open int, unreturned int, areas text[], signed text[])
language sql stable security definer set search_path = '' as $$
  select (select count(*)::int from hr.case_item i where i.company_id = c.company_id and i.case_id = c.id and i.active and i.required),
         (select count(*)::int from hr.case_item i where i.company_id = c.company_id and i.case_id = c.id and i.active and i.required and i.status = 'open'),
         (select count(*)::int from hr.issued_item x where x.company_id = c.company_id and x.employee_id = c.employee_id and x.active and x.returned_on is null),
         coalesce((select array_agg(distinct i.clearance_area order by i.clearance_area) from hr.case_item i
                    where i.company_id = c.company_id and i.case_id = c.id and i.active and i.clearance_area is not null), '{}'),
         coalesce((select array_agg(s.area order by s.area) from hr.clearance_signature s
                    where s.company_id = c.company_id and s.case_id = c.id and s.active and s.withdrawn_at is null), '{}')
    from hr.employee_case c
   where c.company_id = core.current_company_id() and c.id = p_case
     and (core.has_permission(c.company_id, 'hr.case.view') or hr.owns_item_in_case(c.company_id, c.id)
          or hr.is_self(c.company_id, c.employee_id))
$$;

create or replace function hr.area_open_items(p_case uuid, p_area text) returns int
language sql stable security definer set search_path = '' as $$
  select count(*)::int from hr.case_item i
   where i.company_id = core.current_company_id() and i.case_id = p_case and i.active and i.clearance_area = p_area
     and i.required and i.status = 'open'
     and (core.has_permission(i.company_id, 'hr.case.view') or hr.owns_item_in_case(i.company_id, p_case))
$$;

-- Whose case it is, for someone who may see the case but not the employee record (an item owner in finance or IT):
-- the employee number and name only, nothing else of the employee (§5 rule 9).
create or replace function hr.case_person(p_case uuid) returns table (employee_number text, name_en text, name_ar text)
language sql stable security definer set search_path = '' as $$
  select e.number,
         coalesce(p.name_en, nullif(btrim(concat_ws(' ', p.first_name_en, p.family_name_en)), ''), p.code),
         coalesce(p.name_ar, nullif(btrim(concat_ws(' ', p.first_name_ar, p.family_name_ar)), ''), p.name_en, p.code)
    from hr.employee_case c
    join hr.employee e on e.company_id = c.company_id and e.id = c.employee_id
    join masterdata.party p on p.company_id = e.company_id and p.id = e.party_id
   where c.company_id = core.current_company_id() and c.id = p_case
     and (core.has_permission(c.company_id, 'hr.case.view') or hr.owns_item_in_case(c.company_id, c.id)
          or hr.is_self(c.company_id, c.employee_id))
$$;
revoke all on function hr.case_person(uuid) from public;
grant execute on function hr.case_person(uuid) to authenticated, service_role;

revoke all on function hr.holds_queue(uuid, text), hr.owns(uuid, uuid, text), hr.owns_item_in_case(uuid, uuid),
  hr.case_progress(uuid), hr.area_open_items(uuid, text) from public;
grant execute on function hr.holds_queue(uuid, text), hr.owns(uuid, uuid, text), hr.owns_item_in_case(uuid, uuid),
  hr.case_progress(uuid), hr.area_open_items(uuid, text) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Row scopes (§8, §5 rule 9). Writes only inside a command; the command checks who may do what.
create or replace function hr.add_case_policies(p_table regclass, p_read text, p_write text) returns void
language plpgsql set search_path = '' as $$
begin
  execute format($f$create policy company_read on %1$s for select to authenticated using (
    company_id = (select core.current_company_id()) and (%2$s))$f$, p_table, p_read);
  execute format($f$create policy company_insert on %1$s for insert to authenticated with check (
    (select core.in_command()) and company_id = (select core.current_company_id()) and (%2$s))$f$, p_table, p_write);
  execute format($f$create policy company_update on %1$s for update to authenticated
    using ((select core.in_command()) and company_id = (select core.current_company_id()) and (%2$s))
    with check (company_id = (select core.current_company_id()))$f$, p_table, p_write);
end $$;

-- Rights that open or move a case: HR's own, the activation and ending rights (the case opens inside those commands),
-- and the item owner's right.
select hr.add_case_policies('hr.employee_case',
  $r$(select core.has_permission(core.current_company_id(), 'hr.case.view'))
     or (hr.is_self(company_id, employee_id) and (select core.has_permission(core.current_company_id(), 'hr.employee.view_own')))
     or ((select core.has_permission(core.current_company_id(), 'hr.employee.view_team')) and hr.in_team(company_id, employee_id))
     or hr.owns_item_in_case(company_id, id)$r$,
  $w$(select core.has_permission(core.current_company_id(), 'hr.case.create'))
     or (select core.has_permission(core.current_company_id(), 'hr.case.edit'))
     or (select core.has_permission(core.current_company_id(), 'hr.employee.approve'))
     or (select core.has_permission(core.current_company_id(), 'hr.employee.deactivate'))
     or (select core.has_permission(core.current_company_id(), 'hr.case_item.complete'))
     or (select core.has_permission(core.current_company_id(), 'hr.clearance.override'))$w$);
-- An employee sees their own onboarding items (§8); a manager sees the items they own, not the others (rule 9).
select hr.add_case_policies('hr.case_item',
  $r$(select core.has_permission(core.current_company_id(), 'hr.case.view'))
     or hr.owns(company_id, owner_user_id, owner_role)
     or (direction = 'onboarding' and hr.is_self(company_id, employee_id)
         and (select core.has_permission(core.current_company_id(), 'hr.employee.view_own')))$r$,
  $w$(select core.has_permission(core.current_company_id(), 'hr.case.create'))
     or (select core.has_permission(core.current_company_id(), 'hr.case.edit'))
     or (select core.has_permission(core.current_company_id(), 'hr.employee.approve'))
     or (select core.has_permission(core.current_company_id(), 'hr.employee.deactivate'))
     or (select core.has_permission(core.current_company_id(), 'hr.case_item.complete'))$w$);
select hr.add_case_policies('hr.clearance_signature',
  $r$(select core.has_permission(core.current_company_id(), 'hr.case.view')) or hr.owns_item_in_case(company_id, case_id)$r$,
  $w$(select core.has_permission(core.current_company_id(), 'hr.clearance.sign'))
     or (select core.has_permission(core.current_company_id(), 'hr.case_item.complete'))$w$);
select hr.add_case_policies('hr.issued_item',
  $r$(select core.has_permission(core.current_company_id(), 'hr.case.view'))
     or (hr.is_self(company_id, employee_id) and (select core.has_permission(core.current_company_id(), 'hr.employee.view_own')))
     or exists (select 1 from hr.case_item i where i.company_id = issued_item.company_id and i.employee_id = issued_item.employee_id
                  and i.action = 'issue_item' and hr.owns(i.company_id, i.owner_user_id, i.owner_role))$r$,
  $w$(select core.has_permission(core.current_company_id(), 'hr.case.edit'))
     or (select core.has_permission(core.current_company_id(), 'hr.case_item.complete'))$w$);
-- Exit interview notes: the HR manager's right only; not the employee, not the manager, not the administrator (§3.4).
select hr.add_case_policies('hr.exit_interview',
  $r$(select core.has_permission(core.current_company_id(), 'hr.exit_interview.view'))$r$,
  $w$(select core.has_permission(core.current_company_id(), 'hr.exit_interview.view'))$w$);

-- A signature changes only by being withdrawn (§5 rule 8); a closed case is history.
create or replace function hr.tg_signature_withdraw_only() returns trigger language plpgsql set search_path = '' as $$
declare v_keys text[] := array['withdrawn_by', 'withdrawn_at', 'reason', 'updated_at', 'updated_by', 'version'];
begin
  if old.withdrawn_at is not null or (to_jsonb(new) - v_keys) is distinct from (to_jsonb(old) - v_keys) then
    raise exception 'A clearance signature is only withdrawn, with a reason; sign again with a new entry' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger zz_withdraw_only before update on hr.clearance_signature for each row execute function hr.tg_signature_withdraw_only();

create or replace function hr.tg_case_closed() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status = 'closed' then raise exception 'A closed case is history and is not changed' using errcode = '23514'; end if;
  return new;
end $$;
create trigger zz_case_closed before update on hr.employee_case for each row execute function hr.tg_case_closed();

-- ---------------------------------------------------------------------------------------------------------------
-- The gate that end of service (#90) reads before approving a final settlement (§5 rule 6, decision 1).
create or replace function hr.settlement_gate(p_employee uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_company uuid := core.current_company_id();
  v_mode text;
  v_case record;
begin
  if not (core.has_permission(v_company, 'hr.case.view') or core.has_permission(v_company, 'hr.employee.view')) then
    raise exception 'Not allowed to read the clearance of this employee' using errcode = '42501';
  end if;
  select s.value into v_mode from hr.setting s where s.company_id = v_company and s.key = 'clearance_gate' and s.active
     and s.valid_from <= core.business_date() order by s.valid_from desc limit 1;
  v_mode := coalesce(v_mode, 'block');
  select c.id, c.status, c.cleared_at, c.gate_override_by, c.gate_override_at, c.gate_override_reason into v_case
    from hr.employee_case c join hr.employment_period p on p.company_id = c.company_id and p.id = c.period_id
   where c.company_id = v_company and c.employee_id = p_employee and c.direction = 'offboarding' and c.active
   order by p.started_on desc limit 1;
  return jsonb_build_object(
    'mode', v_mode,
    'caseId', v_case.id,
    'cleared', coalesce(v_case.cleared_at is not null, false),
    'overridden', v_case.gate_override_by is not null,
    'overrideReason', v_case.gate_override_reason,
    'allowed', v_mode = 'warn' or v_case.cleared_at is not null or v_case.gate_override_by is not null,
    'warning', v_mode = 'warn' and coalesce(v_case.cleared_at is null, true) and v_case.gate_override_by is null);
end $$;

-- Reasons for leaving (never the notes), reported only in groups of five or more (§3.4).
create or replace function hr.leaving_reasons(p_from date, p_to date) returns table (reason text, people int)
language sql stable security definer set search_path = '' as $$
  select r.reason, count(distinct x.employee_id)::int
    from hr.exit_interview x cross join lateral unnest(x.reasons) as r (reason)
   where x.company_id = core.current_company_id() and x.active and x.held_on between p_from and p_to
     and core.has_permission(x.company_id, 'hr.case.view')
   group by r.reason having count(distinct x.employee_id) >= 5
   order by 2 desc
$$;
revoke all on function hr.settlement_gate(uuid), hr.leaving_reasons(date, date) from public;
grant execute on function hr.settlement_gate(uuid), hr.leaving_reasons(date, date) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('hr', 'case', 'onboarding and offboarding cases', 'حالات التعيين وإنهاء الخدمة'),
  ('hr', 'checklist', 'checklist templates', 'قوالب القوائم')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar, sensitive) values
  ('hr.case_item.complete', 'hr', 'case_item', 'complete', 'Complete my own onboarding and offboarding items', 'إنجاز بنودي في التعيين وإنهاء الخدمة', false),
  ('hr.clearance.sign', 'hr', 'clearance', 'sign', 'Sign clearance for an area', 'توقيع إخلاء الطرف لجهة', false),
  ('hr.clearance.override', 'hr', 'clearance', 'override', 'Override the clearance gate or close an uncleared case', 'تجاوز شرط إخلاء الطرف أو إغلاق حالة غير مخلاة', false),
  ('hr.exit_interview.view', 'hr', 'exit_interview', 'view', 'View and record exit interview notes', 'عرض وتسجيل ملاحظات مقابلة نهاية الخدمة', true);

-- HR officer: everything except the override and the exit interview (§8).
insert into core.role_template_permission (template_code, permission_key)
  select 'hr_officer', key from core.permission
   where key in ('hr.case.view', 'hr.case.create', 'hr.case.edit', 'hr.checklist.view', 'hr.checklist.create',
                 'hr.checklist.edit', 'hr.clearance.sign', 'hr.case_item.complete')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'hr_manager', key from core.permission
   where key like 'hr.case.%' or key like 'hr.checklist.%' or key in ('hr.case_item.complete', 'hr.clearance.sign',
         'hr.clearance.override', 'hr.exit_interview.view')
  on conflict do nothing;
-- Every item owner completes their own items with no template right (§8): every delivered role except the company
-- administrator, which holds no HR right by default (ADR-0013 decision 1). The command checks that the item is theirs.
insert into core.role_template_permission (template_code, permission_key)
  select t.code, 'hr.case_item.complete' from core.role_template t where t.code <> 'company_administrator'
  on conflict do nothing;
-- The auditor reads cases and templates, never exit interview notes.
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where key in ('hr.case.view', 'hr.checklist.view')
  on conflict do nothing;

-- Companies that already exist hold their own copy of each role: give those roles the new permissions of their template.
insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'hr.case.%' or tp.permission_key like 'hr.checklist.%'
      or tp.permission_key in ('hr.case_item.complete', 'hr.clearance.sign', 'hr.clearance.override', 'hr.exit_interview.view')
  on conflict do nothing;

commit;
