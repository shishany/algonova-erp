-- Phase 05 · credit management, first slice (`credit` schema). credit-management.md §3–§10; owner decisions in ADR-0012.
-- The dated limit stays in `masterdata.credit_limit` and changes only through the party command (decision 1).
-- Built here: dated configuration (exposure formula, settings, limit requirement, block rules), the exposure
-- calculation, the append-only check log, limit requests, exceptions (document, standing, block release), block
-- proposals, cover, and the person-set risk class. Deferred (docs/progress/phase-05.md part 16): the scorecard and
-- computed score, behaviour months, reviews, the workflow-engine scenarios (rights and segregation stand in), parent
-- exposure, snapshots per day, KPIs and every screen. Forward-only.
begin;

create schema if not exists credit;
grant usage on schema credit to authenticated, service_role;
alter default privileges in schema credit revoke all on tables from anon, authenticated, public;
alter default privileges in schema credit revoke execute on functions from public;
comment on schema credit is 'Credit management: exposure, checks, limit requests, exceptions, blocks, cover, risk class (credit-management.md).';

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration, each row with a source (CLAUDE.md rule 6).
create table credit.exposure_formula (
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  count_open_invoices boolean not null default true,
  count_unbilled_work boolean not null default true,
  count_advances boolean not null default true,
  count_post_dated_cheques boolean not null default false,
  count_disputed boolean not null default true,
  count_cover boolean not null default false,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('credit.exposure_formula', 'credit.config');
alter table credit.exposure_formula add constraint exposure_formula_no_overlap exclude using gist (
  company_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table credit.setting (
  key text not null check (key in (
    'exception_validity_days', 'standing_exception_max_days', 'exception_owner_amount', 'limit_owner_amount',
    'cover_expiry_notice_days')),
  value numeric(19, 4) not null check (value >= 0),
  valid_from date not null,
  source_ref text not null
);
select core.add_standard_columns('credit.setting', 'credit.config');
create unique index setting_key on credit.setting (company_id, key, valid_from);

-- When a limit is required (credit-management.md §3.2 step 3): payment terms longer than a number of days.
create table credit.requirement (
  terms_days_over integer not null check (terms_days_over >= 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('credit.requirement', 'credit.config');
alter table credit.requirement add constraint requirement_no_overlap exclude using gist (
  company_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- A rule only proposes (decision 4). Two delivered kinds; the threshold columns are the rule's parameters.
create table credit.block_rule (
  code text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null check (kind in ('overdue_balance', 'over_limit')),
  threshold_amount numeric(19, 4) check (threshold_amount is null or threshold_amount >= 0),
  threshold_currency char(3) references core.currency (code),
  threshold_days integer check (threshold_days is null or threshold_days >= 0),
  threshold_pct numeric(7, 4) check (threshold_pct is null or threshold_pct >= 0),
  purposes text[] not null default '{order,invoicing}' check (purposes <@ array['order', 'delivery', 'invoicing', 'payment', 'posting']),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from),
  check (kind <> 'overdue_balance' or (threshold_amount is not null and threshold_currency is not null and threshold_days is not null)),
  check (kind <> 'over_limit' or threshold_pct is not null)
);
select core.add_standard_columns('credit.block_rule', 'credit.config');
create unique index block_rule_code on credit.block_rule (company_id, code, valid_from);

-- ---------------------------------------------------------------------------------------------------------------
-- Records.
-- Append-only. Every check keeps its components and the rates used; only `superseded` may change.
create table credit.check_log (
  customer_id uuid not null,
  document_type text not null,
  document_key text not null,
  document_id uuid,
  amount numeric(19, 4) not null check (amount >= 0),
  currency char(3) not null references core.currency (code),
  limit_amount numeric(19, 4),
  limit_currency char(3) references core.currency (code),
  tolerance_pct numeric(7, 4),
  components jsonb not null,
  exposure numeric(19, 4) not null,
  exposure_after numeric(19, 4) not null,
  result text not null check (result in ('ok', 'within_tolerance', 'over_limit', 'blocked', 'no_limit')),
  block_reason text,
  exception_id uuid,
  checked_on date not null,
  checked_by uuid,
  superseded boolean not null default false
);
select core.add_standard_columns('credit.check_log', 'credit.check');
select core.add_link('credit.check_log', 'customer_id', 'masterdata.party');
create index check_log_key_idx on credit.check_log (company_id, document_key, created_at);

create table credit.limit_request (
  number text not null,
  customer_id uuid not null,
  party_role_id uuid not null,
  type text not null check (type in ('new', 'increase', 'decrease', 'temporary', 'review')),
  requested_amount numeric(19, 4) not null check (requested_amount >= 0),
  currency char(3) not null references core.currency (code),
  tolerance_pct numeric(7, 4) not null default 0 check (tolerance_pct >= 0),
  valid_from date not null,
  valid_to date,
  reason text not null,
  snapshot jsonb not null,
  status text not null default 'submitted' check (status in ('draft', 'submitted', 'approved', 'rejected', 'withdrawn')),
  requested_by uuid not null,
  decided_by uuid,
  decided_at timestamptz,
  decision_note text,
  resume_amount numeric(19, 4),
  resume_currency char(3),
  resume_tolerance_pct numeric(7, 4),
  resumed_on date,
  check (valid_to is null or valid_to >= valid_from),
  check (type <> 'temporary' or valid_to is not null)
);
select core.add_standard_columns('credit.limit_request', 'credit.limit_request');
create unique index limit_request_number on credit.limit_request (company_id, number);
select core.add_link('credit.limit_request', 'customer_id', 'masterdata.party');
select core.add_link('credit.limit_request', 'party_role_id', 'masterdata.party_role');

create table credit.exception (
  number text not null,
  customer_id uuid not null,
  kind text not null check (kind in ('document', 'standing', 'block_release')),
  requested_amount numeric(19, 4) not null check (requested_amount >= 0),
  approved_amount numeric(19, 4) check (approved_amount is null or approved_amount >= 0),
  used_amount numeric(19, 4) not null default 0 check (used_amount >= 0),
  currency char(3) not null references core.currency (code),
  expires_on date,
  status text not null default 'requested' check (status in ('requested', 'approved', 'rejected', 'used', 'expired', 'cancelled')),
  reason text not null,
  check_log_id uuid,
  document_id uuid,
  requested_by uuid not null,
  decided_by uuid,
  decided_at timestamptz,
  decision_note text,
  standing_reviewer uuid,
  check (approved_amount is null or used_amount <= approved_amount),
  check (status <> 'approved' or (approved_amount is not null and expires_on is not null))
);
select core.add_standard_columns('credit.exception', 'credit.exception');
create unique index exception_number on credit.exception (company_id, number);
select core.add_link('credit.exception', 'customer_id', 'masterdata.party');

create table credit.block_proposal (
  customer_id uuid not null,
  party_role_id uuid not null,
  rule_id uuid,
  evidence jsonb not null,
  proposed_on date not null,
  proposed_by uuid,
  status text not null default 'open' check (status in ('open', 'confirmed', 'dismissed', 'expired')),
  purposes text[] not null default '{order,invoicing}' check (purposes <@ array['order', 'delivery', 'invoicing', 'payment', 'posting']),
  decided_by uuid,
  decided_at timestamptz,
  reason text,
  block_reason text,
  released_by uuid,
  released_at timestamptz,
  release_note text
);
select core.add_standard_columns('credit.block_proposal', 'credit.block');
select core.add_link('credit.block_proposal', 'customer_id', 'masterdata.party');
select core.add_link('credit.block_proposal', 'party_role_id', 'masterdata.party_role');
select core.add_link('credit.block_proposal', 'rule_id', 'credit.block_rule');
create index block_proposal_state_idx on credit.block_proposal (company_id, status);

create table credit.cover (
  customer_id uuid not null,
  kind text not null check (kind in ('guarantee', 'deposit', 'insurance', 'other')),
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  valid_from date not null,
  valid_to date not null,
  issuer text,
  reference text,
  check (valid_to >= valid_from)
);
select core.add_standard_columns('credit.cover', 'credit.cover');
select core.add_link('credit.cover', 'customer_id', 'masterdata.party');

-- The risk class is set by a person (decision 2: the score advises and never decides); scorecard and computed
-- score are deferred. The latest row of a customer is current. An override keeps its own reason.
create table credit.rating (
  customer_id uuid not null,
  risk_class text not null check (risk_class in ('A', 'B', 'C', 'D', 'unrated')),
  analyst_rating integer check (analyst_rating is null or analyst_rating between 0 and 100),
  note text,
  rated_on date not null,
  is_override boolean not null default false,
  override_reason text,
  check (not is_override or override_reason is not null)
);
select core.add_standard_columns('credit.rating', 'credit.rating');
select core.add_link('credit.rating', 'customer_id', 'masterdata.party');
create index rating_current_idx on credit.rating (company_id, customer_id, created_at desc);

create view credit.current_rating with (security_invoker = true) as
select distinct on (r.company_id, r.customer_id)
       r.company_id, r.customer_id, r.risk_class, r.analyst_rating, r.rated_on
  from credit.rating r where r.active
 order by r.company_id, r.customer_id, r.created_at desc;
grant select on credit.current_rating to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Guards: a check is never edited, an approved decision is never reopened.
create or replace function credit.tg_check_log_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.customer_id, new.document_type, new.document_key, new.amount, new.currency, new.limit_amount, new.components,
      new.exposure, new.exposure_after, new.result, new.checked_on, new.company_id)
     is distinct from
     (old.customer_id, old.document_type, old.document_key, old.amount, old.currency, old.limit_amount, old.components,
      old.exposure, old.exposure_after, old.result, old.checked_on, old.company_id)
     or (old.document_id is not null and new.document_id is distinct from old.document_id)
  then raise exception 'A credit check is never edited; run a new check' using errcode = '42501'; end if;
  return new;
end $$;
create trigger check_log_guard before update on credit.check_log for each row execute function credit.tg_check_log_guard();

create or replace function credit.tg_limit_request_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.number, new.customer_id, new.party_role_id, new.type, new.requested_amount, new.currency, new.valid_from,
      new.valid_to, new.reason, new.snapshot, new.requested_by, new.company_id)
     is distinct from
     (old.number, old.customer_id, old.party_role_id, old.type, old.requested_amount, old.currency, old.valid_from,
      old.valid_to, old.reason, old.snapshot, old.requested_by, old.company_id)
  then raise exception 'A submitted limit request is never edited; withdraw it and submit a new one' using errcode = '42501'; end if;
  if old.status in ('approved', 'rejected', 'withdrawn') and new.status is distinct from old.status then
    raise exception 'A decided limit request cannot be reopened' using errcode = '42501';
  end if;
  if new.status = 'approved' and new.decided_by is not distinct from new.requested_by then
    raise exception 'The requester cannot approve their own limit request' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger limit_request_guard before update on credit.limit_request for each row execute function credit.tg_limit_request_guard();

-- A standing exception lasts at most the dated maximum (default 90 days); the maximum is read from the setting.
create or replace function credit.tg_exception_guard() returns trigger language plpgsql set search_path = '' as $$
declare v_max numeric;
begin
  if tg_op = 'UPDATE' and old.status in ('rejected', 'expired', 'cancelled') and new.status is distinct from old.status then
    raise exception 'A closed exception cannot be reopened' using errcode = '42501';
  end if;
  if tg_op = 'UPDATE' and (new.customer_id, new.kind, new.requested_amount, new.currency, new.requested_by, new.company_id)
     is distinct from (old.customer_id, old.kind, old.requested_amount, old.currency, old.requested_by, old.company_id) then
    raise exception 'An exception request is never edited' using errcode = '42501';
  end if;
  if new.status = 'approved' and new.kind = 'standing' then
    select s.value into v_max from credit.setting s
     where s.company_id = new.company_id and s.key = 'standing_exception_max_days' and s.active
       and s.valid_from <= core.business_date() order by s.valid_from desc limit 1;
    if v_max is null then v_max := 90; end if;
    if new.expires_on > core.business_date() + v_max::int then
      raise exception 'A standing exception lasts at most % days', v_max::int using errcode = '23514';
    end if;
  end if;
  if new.status = 'approved' and new.decided_by is not distinct from new.requested_by then
    raise exception 'The requester cannot approve their own exception' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger exception_guard before insert or update on credit.exception for each row execute function credit.tg_exception_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Exposure (credit-management.md §3.1), computed on demand from the receivables read models; the dated formula
-- decides which components count. Every figure is converted to the limit's currency at the dated rate of the check
-- date and the rate is returned with it. Exact decimals throughout.
create or replace function credit.rate_to(p_company uuid, p_from char(3), p_to char(3), p_on date)
returns numeric language plpgsql stable set search_path = '' as $$
declare v numeric;
begin
  if p_from = p_to then return 1; end if;
  select r.rate into v from core.exchange_rate_lookup(p_company, p_from, p_to, p_on, 'daily') r limit 1;
  if v is null then raise exception 'No dated rate from % to % on %', p_from, p_to, p_on using errcode = '22023'; end if;
  return v;
end $$;

create or replace function credit.exposure(p_company uuid, p_customer uuid, p_on date, p_currency char(3))
returns jsonb language plpgsql stable set search_path = '' as $$
declare
  f record; v_dec int; r record; v_rate numeric;
  v_open numeric := 0; v_adv numeric := 0; v_disp numeric := 0; v_cover numeric := 0; v_total numeric;
  v_rates jsonb := '{}'::jsonb;
begin
  select decimals into v_dec from core.currency where code = p_currency;
  select * into f from credit.exposure_formula
   where company_id = p_company and active and valid_from <= p_on and p_on <= coalesce(valid_to, 'infinity') limit 1;
  if not found then raise exception 'No exposure formula applies on %', p_on using errcode = '22023'; end if;
  for r in select o.currency, sum(o.outstanding) as s from ar.invoice_open o
            where o.company_id = p_company and o.customer_id = p_customer and o.outstanding > 0 group by o.currency loop
    v_rate := credit.rate_to(p_company, r.currency, p_currency, p_on);
    v_rates := v_rates || jsonb_build_object(r.currency, v_rate::text);
    v_open := v_open + round(r.s * v_rate, v_dec);
  end loop;
  for r in select o.currency, sum(o.unallocated) as s from ar.receipt_open o
            where o.company_id = p_company and o.customer_id = p_customer and o.unallocated > 0 group by o.currency loop
    v_rate := credit.rate_to(p_company, r.currency, p_currency, p_on);
    v_rates := v_rates || jsonb_build_object(r.currency, v_rate::text);
    v_adv := v_adv + round(r.s * v_rate, v_dec);
  end loop;
  for r in select l.currency, sum(l.disputed_amount) as s
             from collections.dispute_line l join collections.dispute_case c on c.company_id = l.company_id and c.id = l.case_id
            where l.company_id = p_company and c.customer_id = p_customer and l.active and l.outcome = 'pending' and c.state <> 'closed'
            group by l.currency loop
    v_rate := credit.rate_to(p_company, r.currency, p_currency, p_on);
    v_rates := v_rates || jsonb_build_object(r.currency, v_rate::text);
    v_disp := v_disp + round(r.s * v_rate, v_dec);
  end loop;
  for r in select c.currency, sum(c.amount) as s from credit.cover c
            where c.company_id = p_company and c.customer_id = p_customer and c.active and c.valid_from <= p_on and p_on <= c.valid_to group by c.currency loop
    v_rate := credit.rate_to(p_company, r.currency, p_currency, p_on);
    v_rates := v_rates || jsonb_build_object(r.currency, v_rate::text);
    v_cover := v_cover + round(r.s * v_rate, v_dec);
  end loop;
  v_total := (case when f.count_open_invoices then v_open else 0 end)
           - (case when f.count_advances then v_adv else 0 end)
           - (case when f.count_disputed then 0 else v_disp end)
           - (case when f.count_cover then v_cover else 0 end);
  return jsonb_build_object(
    'currency', p_currency, 'on', p_on, 'open_invoices', v_open::text, 'advances', v_adv::text,
    'disputed', v_disp::text, 'cover', v_cover::text, 'unbilled_work', '0',
    'post_dated_cheques', '0', 'total', v_total::text, 'rates', v_rates,
    'counted', jsonb_build_object('open_invoices', f.count_open_invoices, 'advances', f.count_advances,
      'disputed', f.count_disputed, 'cover', f.count_cover, 'unbilled_work', f.count_unbilled_work,
      'post_dated_cheques', f.count_post_dated_cheques));
end $$;
grant execute on function credit.rate_to(uuid, char, char, date) to authenticated, service_role;
grant execute on function credit.exposure(uuid, uuid, date, char) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates (additive; forward-only).
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('credit', 'config', 'credit configuration', 'إعدادات الائتمان'),
  ('credit', 'check', 'credit checks', 'الفحوصات الائتمانية'),
  ('credit', 'limit_request', 'limit requests', 'طلبات الحد الائتماني'),
  ('credit', 'exception', 'credit exceptions', 'الاستثناءات الائتمانية'),
  ('credit', 'block', 'credit blocks', 'الإيقافات الائتمانية'),
  ('credit', 'cover', 'credit cover', 'الضمانات الائتمانية'),
  ('credit', 'rating', 'risk ratings', 'تصنيفات المخاطر')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('credit.limit_request.approve', 'credit', 'limit_request', 'approve', 'Approve limit requests', 'اعتماد طلبات الحد الائتماني'),
  ('credit.exception.approve', 'credit', 'exception', 'approve', 'Approve credit exceptions', 'اعتماد الاستثناءات الائتمانية'),
  ('credit.exception.approve_standing', 'credit', 'exception', 'approve_standing', 'Approve standing credit exceptions', 'اعتماد الاستثناءات الائتمانية الدائمة'),
  ('credit.block.confirm', 'credit', 'block', 'confirm', 'Confirm credit block proposals', 'تأكيد مقترحات الإيقاف الائتماني'),
  ('credit.block.release', 'credit', 'block', 'release', 'Release credit blocks', 'رفع الإيقاف الائتماني');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('credit_controller', 'Credit controller', 'مراقب ائتمان', 'Requests limits and exceptions, confirms block proposals, rates customers; approval stays with finance.', 'يطلب الحدود والاستثناءات ويؤكد مقترحات الإيقاف ويصنف العملاء؛ الاعتماد يبقى للمدير المالي.');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module = 'credit' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view' and module = 'credit' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where module = 'credit' on conflict do nothing;
-- Approving a limit and releasing a block go through the party commands, which check these rights of the approver.
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission
   where key in ('masterdata.credit_limit.view', 'masterdata.credit_limit.create', 'masterdata.credit_limit.edit', 'masterdata.party.edit')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'credit_controller', key from core.permission where
    (module = 'credit' and action = 'view')
    or key in ('credit.limit_request.create', 'credit.limit_request.edit', 'credit.exception.create', 'credit.exception.edit',
               'credit.check.create', 'credit.block.create', 'credit.block.edit', 'credit.block.confirm',
               'credit.rating.create', 'credit.cover.create', 'credit.cover.edit',
               'masterdata.party.view', 'masterdata.party.edit', 'masterdata.credit_limit.view', 'ar.invoice.view')
  on conflict do nothing;

commit;
