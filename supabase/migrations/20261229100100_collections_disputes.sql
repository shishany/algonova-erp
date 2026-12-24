-- Phase 05 · collections and disputes, first slice (`collections` schema). collections-and-disputes.md §3–§10; owner
-- decisions in ADR-0012. The schema takes over reminders, contacts, promises and disputes from receivables (decision 1);
-- receivables keeps the invoice, receipt, aging, credit note and write-off commands, which this module only calls.
-- Built: dated configuration, the working calendar helpers, accounts with sticky assignment, the worklist actions,
-- strategies and their steps, contacts, promises with the promise check, dispute cases with lines and messages,
-- the overdue read model. Deferred (docs/progress/phase-05.md part 16): write-off proposals, letters and statements,
-- contact consent by channel, the monthly root-cause report, KPIs, the workflow-engine scenarios and every screen. Forward-only.
begin;

create schema if not exists collections;
grant usage on schema collections to authenticated, service_role;
alter default privileges in schema collections revoke all on tables from anon, authenticated, public;
alter default privileges in schema collections revoke execute on functions from public;
comment on schema collections is 'Collections and disputes: accounts, strategies, contacts, promises, dispute cases (collections-and-disputes.md).';

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration, each row with a source (CLAUDE.md rule 6).
create table collections.strategy (
  code text not null,
  name_en text not null,
  name_ar text not null,
  risk_classes text[] not null check (risk_classes <@ array['A', 'B', 'C', 'D', 'unrated'] and cardinality(risk_classes) > 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('collections.strategy', 'collections.config');
create unique index strategy_code on collections.strategy (company_id, code, valid_from);

create table collections.strategy_step (
  strategy_id uuid not null,
  step_order integer not null,
  days_past_due integer not null check (days_past_due >= 0),
  kind text not null check (kind in ('reminder', 'call_task', 'letter', 'escalation', 'block_proposal', 'writeoff_proposal', 'referral')),
  channel text not null default 'email' check (channel in ('email', 'in_app', 'print', 'none')),
  template text,
  audience text not null default 'customer' check (audience in ('customer', 'collector', 'manager', 'owner'))
);
select core.add_standard_columns('collections.strategy_step', 'collections.config');
select core.add_link('collections.strategy_step', 'strategy_id', 'collections.strategy');
create unique index strategy_step_order on collections.strategy_step (company_id, strategy_id, step_order);

create table collections.assignment_rule (
  rule_order integer not null,
  business_line_id uuid,
  min_amount numeric(19, 4) check (min_amount is null or min_amount >= 0),
  max_amount numeric(19, 4) check (max_amount is null or max_amount >= 0),
  amount_currency char(3) references core.currency (code),
  collector_id uuid not null,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from),
  check ((min_amount is null and max_amount is null) or amount_currency is not null)
);
select core.add_standard_columns('collections.assignment_rule', 'collections.config');
select core.add_link('collections.assignment_rule', 'business_line_id', 'org.business_line');
create unique index assignment_rule_order on collections.assignment_rule (company_id, rule_order, valid_from);

-- Age weight of the oldest bucket (§3.2 step 2): the bucket starts at from_days.
create table collections.priority_weight (
  from_days integer not null check (from_days >= 0),
  weight numeric(9, 4) not null check (weight >= 0),
  valid_from date not null,
  source_ref text not null
);
select core.add_standard_columns('collections.priority_weight', 'collections.config');
create unique index priority_weight_key on collections.priority_weight (company_id, from_days, valid_from);

create table collections.setting (
  key text not null check (key in ('clear_after_days', 'untouched_business_days', 'promise_reduction_pct', 'paid_already_pause_days')),
  value numeric(19, 4) not null check (value >= 0),
  valid_from date not null,
  source_ref text not null
);
select core.add_standard_columns('collections.setting', 'collections.config');
create unique index setting_key on collections.setting (company_id, key, valid_from);

create table collections.promise_rule (
  max_days_ahead integer not null check (max_days_ahead >= 0),
  max_open_promises integer not null check (max_open_promises >= 1),
  grace_business_days integer not null check (grace_business_days >= 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('collections.promise_rule', 'collections.config');
alter table collections.promise_rule add constraint promise_rule_no_overlap exclude using gist (
  company_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table collections.outcome_code (
  code text not null,
  name_en text not null,
  name_ar text not null,
  starts text not null default 'none' check (starts in ('none', 'promise', 'dispute', 'task')),
  valid_from date not null
);
select core.add_standard_columns('collections.outcome_code', 'collections.config');
create unique index outcome_code_key on collections.outcome_code (company_id, code);

create table collections.dispute_reason (
  code text not null,
  name_en text not null,
  name_ar text not null,
  owner_role text not null,
  deadline_business_days integer not null check (deadline_business_days >= 0),
  valid_from date not null,
  source_ref text not null
);
select core.add_standard_columns('collections.dispute_reason', 'collections.config');
create unique index dispute_reason_key on collections.dispute_reason (company_id, code);

create table collections.root_cause (
  code text not null,
  name_en text not null,
  name_ar text not null,
  valid_from date not null
);
select core.add_standard_columns('collections.root_cause', 'collections.config');
create unique index root_cause_key on collections.root_cause (company_id, code);

-- ---------------------------------------------------------------------------------------------------------------
-- Working calendar (§5 rule 2): Sunday to Thursday unless the company's calendar says otherwise; the company's
-- holidays are dated rows in org.holiday. (`org.working_calendar.week` is read when it holds a `workdays` list of
-- weekday numbers, 0 = Sunday; today the provisioning does not write one, so the default applies.)
create or replace function collections.is_business_day(p_company uuid, p_on date)
returns boolean language plpgsql stable set search_path = '' as $$
declare v_week jsonb; v_work int[]; v_dow int := extract(dow from p_on)::int;
begin
  select w.week into v_week from org.working_calendar w
   where w.company_id = p_company and w.active and w.branch_id is null and w.valid_from <= p_on
   order by w.valid_from desc limit 1;
  if v_week ? 'workdays' then
    select array_agg(x::int) into v_work from jsonb_array_elements_text(v_week -> 'workdays') x;
  else
    v_work := array[0, 1, 2, 3, 4];
  end if;
  if not (v_dow = any (v_work)) then return false; end if;
  return not exists (select 1 from org.holiday h where h.company_id = p_company and h.active and h.holiday_date = p_on);
end $$;

create or replace function collections.add_business_days(p_company uuid, p_from date, p_days integer)
returns date language plpgsql stable set search_path = '' as $$
declare v_d date := p_from; v_left int := p_days;
begin
  while v_left > 0 loop
    v_d := v_d + 1;
    if collections.is_business_day(p_company, v_d) then v_left := v_left - 1; end if;
  end loop;
  return v_d;
end $$;

create or replace function collections.next_business_day(p_company uuid, p_on date)
returns date language plpgsql stable set search_path = '' as $$
declare v_d date := p_on;
begin
  while not collections.is_business_day(p_company, v_d) loop v_d := v_d + 1; end loop;
  return v_d;
end $$;

-- ---------------------------------------------------------------------------------------------------------------
-- Records.
create table collections.account (
  customer_id uuid not null,
  strategy_id uuid,
  collector_id uuid,
  state text not null default 'active' check (state in ('active', 'clear', 'referred', 'on_hold')),
  overdue_by_currency jsonb not null default '{}'::jsonb,
  oldest_days integer not null default 0,
  priority numeric(19, 4) not null default 0,
  priority_reason text,
  last_contact_at timestamptz,
  next_action text,
  next_action_on date,
  do_not_chase_before date,
  clear_since date,
  referred_to text,
  referred_note text
);
select core.add_standard_columns('collections.account', 'collections.account');
select core.add_link('collections.account', 'customer_id', 'masterdata.party');
select core.add_link('collections.account', 'strategy_id', 'collections.strategy');
create unique index account_customer on collections.account (company_id, customer_id);
create index account_collector_idx on collections.account (company_id, collector_id, state);

create table collections.assignment_history (
  account_id uuid not null,
  collector_id uuid,
  assigned_from date not null,
  reason text not null,
  assigned_by uuid
);
select core.add_standard_columns('collections.assignment_history', 'collections.account');
select core.add_link('collections.assignment_history', 'account_id', 'collections.account');

create table collections.action (
  account_id uuid not null,
  step_id uuid,
  kind text not null check (kind in ('call_task', 'escalation', 'proposal', 'review')),
  due_on date not null,
  assigned_to uuid,
  state text not null default 'open' check (state in ('open', 'done', 'skipped')),
  outcome text,
  note text
);
select core.add_standard_columns('collections.action', 'collections.account');
select core.add_link('collections.action', 'account_id', 'collections.account');
select core.add_link('collections.action', 'step_id', 'collections.strategy_step');
create index action_open_idx on collections.action (company_id, assigned_to, state, due_on);

-- Fill-once: a correction is a new contact that links to the old one (§3.4 step 3).
create table collections.contact (
  account_id uuid not null,
  customer_id uuid not null,
  channel text not null check (channel in ('call', 'email', 'visit', 'message', 'note')),
  happened_at timestamptz not null default now(),
  party_contact_id uuid,
  summary text not null,
  outcome_code text,
  next_action_on date,
  corrects_id uuid,
  recorded_by uuid
);
select core.add_standard_columns('collections.contact', 'collections.contact');
select core.add_link('collections.contact', 'account_id', 'collections.account');
select core.add_link('collections.contact', 'customer_id', 'masterdata.party');
select core.add_link('collections.contact', 'corrects_id', 'collections.contact');

-- Append-only: one row per invoice, step and day (a step runs once per invoice, step and day, §5 rule 6).
create table collections.reminder_log (
  account_id uuid not null,
  invoice_id uuid not null,
  step_id uuid not null,
  channel text not null,
  template text,
  run_on date not null,
  sent_at timestamptz not null default now(),
  recipient text,
  result text not null check (result in ('sent', 'task_created', 'proposed', 'skipped')),
  skip_reason text
);
select core.add_standard_columns('collections.reminder_log', 'collections.reminder');
select core.add_link('collections.reminder_log', 'account_id', 'collections.account');
select core.add_link('collections.reminder_log', 'invoice_id', 'ar.invoice');
select core.add_link('collections.reminder_log', 'step_id', 'collections.strategy_step');
create unique index reminder_log_once on collections.reminder_log (company_id, invoice_id, step_id, run_on);

create table collections.promise (
  number text not null,
  customer_id uuid not null,
  invoice_ids uuid[] not null default '{}',
  promised_by text,
  channel text,
  recorded_on date not null,
  state text not null default 'open' check (state in ('open', 'kept', 'partly_kept', 'broken', 'cancelled')),
  cancel_reason text,
  recorded_by uuid not null,
  approved_by uuid,
  check (state <> 'cancelled' or cancel_reason is not null)
);
select core.add_standard_columns('collections.promise', 'collections.promise');
create unique index promise_number on collections.promise (company_id, number);
select core.add_link('collections.promise', 'customer_id', 'masterdata.party');

create table collections.promise_line (
  promise_id uuid not null,
  due_on date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  received_amount numeric(19, 4) not null default 0 check (received_amount >= 0),
  state text not null default 'open' check (state in ('open', 'kept', 'partly_kept', 'broken')),
  checked_on date
);
select core.add_standard_columns('collections.promise_line', 'collections.promise');
select core.add_link('collections.promise_line', 'promise_id', 'collections.promise');
create index promise_line_due_idx on collections.promise_line (company_id, state, due_on);

create table collections.dispute_case (
  number text not null,
  customer_id uuid not null,
  reason_code text not null,
  description text not null,
  owner_id uuid,
  due_on date not null,
  state text not null default 'open' check (state in ('open', 'in_review', 'awaiting_customer', 'resolved', 'closed')),
  late boolean not null default false,
  awaiting_since date,
  awaiting_days integer not null default 0,
  closed_on date,
  root_cause_code text,
  change_note text,
  opened_by uuid not null
);
select core.add_standard_columns('collections.dispute_case', 'collections.dispute');
create unique index dispute_case_number on collections.dispute_case (company_id, number);
select core.add_link('collections.dispute_case', 'customer_id', 'masterdata.party');
create index dispute_case_state_idx on collections.dispute_case (company_id, state, due_on);

create table collections.dispute_line (
  case_id uuid not null,
  invoice_id uuid not null,
  invoice_line_id uuid,
  disputed_amount numeric(19, 4) not null check (disputed_amount > 0),
  currency char(3) not null references core.currency (code),
  outcome text not null default 'pending' check (outcome in ('pending', 'accepted', 'partly_accepted', 'rejected', 'withdrawn')),
  accepted_amount numeric(19, 4) not null default 0 check (accepted_amount >= 0),
  rejected_amount numeric(19, 4) not null default 0 check (rejected_amount >= 0),
  withdrawn_amount numeric(19, 4) not null default 0 check (withdrawn_amount >= 0),
  credit_note_id uuid,
  resolved_on date,
  resolution_note text,
  check (outcome = 'pending' or accepted_amount + rejected_amount + withdrawn_amount = disputed_amount),
  check (outcome not in ('accepted', 'partly_accepted') or accepted_amount > 0)
);
select core.add_standard_columns('collections.dispute_line', 'collections.dispute');
select core.add_link('collections.dispute_line', 'case_id', 'collections.dispute_case');
select core.add_link('collections.dispute_line', 'invoice_id', 'ar.invoice');
select core.add_link('collections.dispute_line', 'credit_note_id', 'ar.invoice');
-- The same invoice (or invoice line) is in only one open case for the same amount (§3.6 step 2).
create unique index dispute_line_open_once on collections.dispute_line
  (company_id, invoice_id, coalesce(invoice_line_id, '00000000-0000-0000-0000-000000000000'::uuid), disputed_amount)
  where outcome = 'pending' and active;

create table collections.dispute_message (
  case_id uuid not null,
  direction text not null check (direction in ('to_customer', 'from_customer', 'internal')),
  body text not null,
  sent_at timestamptz not null default now(),
  author_id uuid
);
select core.add_standard_columns('collections.dispute_message', 'collections.dispute');
select core.add_link('collections.dispute_message', 'case_id', 'collections.dispute_case');

-- ---------------------------------------------------------------------------------------------------------------
-- Read models.
-- Overdue open invoices with the disputed part and the collectable rest (§5 rule 8: collectable = overdue - disputed),
-- as of a date so the jobs and the tests do not depend on the clock. Row-level security applies through the caller.
create or replace function collections.overdue_on(p_on date)
returns table (company_id uuid, invoice_id uuid, number text, customer_id uuid, currency char(3), due_date date,
               outstanding numeric, days_past_due integer, disputed numeric, collectable numeric, business_line_id uuid)
language sql stable set search_path = '' as $$
  select o.company_id, o.invoice_id, o.number, o.customer_id, o.currency, o.due_date, o.outstanding,
         (p_on - o.due_date)::int, coalesce(d.disputed, 0), greatest(o.outstanding - coalesce(d.disputed, 0), 0), i.business_line_id
    from ar.invoice_open o
    join ar.invoice i on i.company_id = o.company_id and i.id = o.invoice_id
    left join lateral (
      select sum(l.disputed_amount) as disputed
        from collections.dispute_line l join collections.dispute_case c on c.company_id = l.company_id and c.id = l.case_id
       where l.company_id = o.company_id and l.invoice_id = o.invoice_id and l.active and l.outcome = 'pending' and c.state <> 'closed'
    ) d on true
   where o.outstanding > 0 and o.due_date < p_on
$$;
grant execute on function collections.overdue_on(date) to authenticated, service_role;

create view collections.overdue_invoice with (security_invoker = true) as
select * from collections.overdue_on(core.business_date());
grant select on collections.overdue_invoice to authenticated, service_role;

-- Business days from a date (exclusive) to another (inclusive): a case waiting for the customer stops its clock (§3.6 step 5).
create or replace function collections.business_days_between(p_company uuid, p_from date, p_to date)
returns integer language plpgsql stable set search_path = '' as $$
declare v_d date := p_from; v_n int := 0;
begin
  while v_d < p_to loop
    v_d := v_d + 1;
    if collections.is_business_day(p_company, v_d) then v_n := v_n + 1; end if;
  end loop;
  return v_n;
end $$;

-- ---------------------------------------------------------------------------------------------------------------
-- Guards.
create or replace function collections.tg_append_only() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_table_name = 'reminder_log' then
    raise exception 'The reminder log is never edited' using errcode = '42501';
  end if;
  raise exception 'A contact note is never edited; record a correction that links to it' using errcode = '42501';
end $$;
create trigger reminder_log_guard before update on collections.reminder_log for each row execute function collections.tg_append_only();
create trigger contact_guard before update on collections.contact for each row execute function collections.tg_append_only();

-- Lines are decided by the job, not edited (§4.3); the promise's terms never change.
create or replace function collections.tg_promise_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.promise_id, new.due_on, new.amount, new.currency, new.company_id)
     is distinct from (old.promise_id, old.due_on, old.amount, old.currency, old.company_id) then
    raise exception 'A promise line is never edited; cancel the promise and record a new one' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger promise_line_guard before update on collections.promise_line for each row execute function collections.tg_promise_line_guard();

-- A closed case is read-only; closing needs a root cause, every line resolved and every accepted line credited (§3.6 step 7).
create or replace function collections.tg_case_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.state = 'closed' then
    raise exception 'A closed dispute case is read-only; open a new case' using errcode = '42501';
  end if;
  if new.state in ('resolved', 'closed') and exists (
       select 1 from collections.dispute_line l where l.company_id = new.company_id and l.case_id = new.id and l.active and l.outcome = 'pending') then
    raise exception 'Every line needs an outcome before the case is resolved' using errcode = '23514';
  end if;
  if new.state = 'closed' then
    if new.root_cause_code is null then raise exception 'Closing a case needs the root cause' using errcode = '23514'; end if;
    if exists (select 1 from collections.dispute_line l where l.company_id = new.company_id and l.case_id = new.id and l.active
                  and l.accepted_amount > 0 and l.credit_note_id is null) then
      raise exception 'An accepted line cannot close without an issued credit note' using errcode = '23514';
    end if;
  end if;
  return new;
end $$;
create trigger dispute_case_guard before update on collections.dispute_case for each row execute function collections.tg_case_guard();

-- The disputed amounts on an invoice never exceed its open balance, and the line's invoice belongs to the case's customer.
create or replace function collections.tg_dispute_line_guard() returns trigger language plpgsql set search_path = '' as $$
declare v_out numeric; v_pending numeric; v_cust uuid; v_icust uuid; v_state text; v_cur char(3);
begin
  select c.customer_id, c.state into v_cust, v_state from collections.dispute_case c where c.company_id = new.company_id and c.id = new.case_id;
  if tg_op = 'INSERT' then
    if v_state = 'closed' then raise exception 'A closed dispute case takes no new lines' using errcode = '42501'; end if;
    select i.customer_id, i.currency into v_icust, v_cur from ar.invoice i where i.company_id = new.company_id and i.id = new.invoice_id and i.kind <> 'credit_note';
    if v_icust is distinct from v_cust then raise exception 'The invoice does not belong to the case customer' using errcode = '23514'; end if;
    if v_cur <> new.currency then raise exception 'The disputed amount keeps the invoice currency' using errcode = '23514'; end if;
    select o.outstanding into v_out from ar.invoice_open o where o.company_id = new.company_id and o.invoice_id = new.invoice_id;
    select coalesce(sum(l.disputed_amount), 0) into v_pending from collections.dispute_line l
     where l.company_id = new.company_id and l.invoice_id = new.invoice_id and l.active and l.outcome = 'pending' and l.id <> new.id;
    if v_out is null or new.disputed_amount + v_pending > v_out then
      raise exception 'The disputed amount exceeds the invoice open balance' using errcode = '23514';
    end if;
  else
    if (new.case_id, new.invoice_id, new.invoice_line_id, new.disputed_amount, new.currency, new.company_id)
       is distinct from (old.case_id, old.invoice_id, old.invoice_line_id, old.disputed_amount, old.currency, old.company_id) then
      raise exception 'A dispute line is never edited; resolve it' using errcode = '42501';
    end if;
    if old.outcome <> 'pending' and new.outcome is distinct from old.outcome then
      raise exception 'A resolved dispute line cannot be reopened' using errcode = '42501';
    end if;
  end if;
  return new;
end $$;
create trigger dispute_line_guard before insert or update on collections.dispute_line for each row execute function collections.tg_dispute_line_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates (additive; forward-only).
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('collections', 'config', 'collections configuration', 'إعدادات التحصيل'),
  ('collections', 'account', 'collection accounts', 'حسابات التحصيل'),
  ('collections', 'contact', 'collection contacts', 'تواصل التحصيل'),
  ('collections', 'reminder', 'reminders', 'التذكيرات'),
  ('collections', 'promise', 'promises to pay', 'وعود السداد'),
  ('collections', 'dispute', 'dispute cases', 'حالات النزاع')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('collections.account.reassign', 'collections', 'account', 'reassign', 'Reassign collectors', 'إعادة تعيين المحصلين'),
  ('collections.promise.approve_far', 'collections', 'promise', 'approve_far', 'Approve promises beyond the dated limit', 'اعتماد وعود تتجاوز الحد المحدد'),
  ('collections.step.run', 'collections', 'step', 'run', 'Run collection steps and checks', 'تشغيل خطوات التحصيل والفحوصات');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('collector', 'Collector', 'محصّل', 'Works the worklist, records contacts and promises, opens and works dispute cases.', 'يعمل على قائمة التحصيل ويسجل التواصل والوعود ويفتح حالات النزاع ويعالجها.'),
  ('collections_manager', 'Collections manager', 'مدير التحصيل', 'Everything a collector does, plus reassigning, strategies, far promises and running the steps.', 'كل ما يفعله المحصّل إضافة إلى إعادة التعيين والاستراتيجيات والوعود البعيدة وتشغيل الخطوات.');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module = 'collections' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view' and module = 'collections' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where module = 'collections' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'collections_manager', key from core.permission where module = 'collections' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'collections_manager', key from core.permission where key in ('credit.block.create', 'credit.block.view', 'credit.rating.view', 'credit.exception.view', 'masterdata.party.view', 'ar.invoice.view', 'ar.invoice.create', 'ar.receipt.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'collector', key from core.permission where
    (module = 'collections' and action = 'view')
    or key in ('collections.account.create', 'collections.account.edit', 'collections.contact.create', 'collections.promise.create', 'collections.promise.edit',
               'collections.dispute.create', 'collections.dispute.edit', 'credit.block.create', 'credit.block.view',
               'credit.rating.view', 'masterdata.party.view', 'ar.invoice.view', 'ar.receipt.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'credit_controller', key from core.permission where module = 'collections' and action = 'view' on conflict do nothing;

commit;
