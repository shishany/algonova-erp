-- Phase 04 · Algonova operations: crm, agreements, work, commission, conformity. Forward-only.
-- crm.md, agreements-and-renewals.md, requests-and-jobs.md, commission.md, conformity-advisory.md (§4–§5 of each).
begin;

create schema if not exists crm;
create schema if not exists agreements;
create schema if not exists work;
create schema if not exists commission;
create schema if not exists conformity;
grant usage on schema crm, agreements, work, commission, conformity to authenticated, service_role;
do $$ declare s text; begin
  foreach s in array array['crm', 'agreements', 'work', 'commission', 'conformity'] loop
    execute format('alter default privileges in schema %I revoke all on tables from anon, authenticated, public', s);
    execute format('alter default privileges in schema %I revoke execute on functions from public', s);
  end loop;
end $$;

-- A link to a user (global table): foreign key plus index.
create or replace function core.add_user_link(p_table regclass, p_col text)
returns void language plpgsql set search_path = '' as $$
declare v_name text;
begin
  select relname into v_name from pg_class where oid = p_table;
  execute format('alter table %s add constraint %I foreign key (%I) references core.app_user (id) on delete restrict',
    p_table, v_name || '_' || p_col || '_ufk', p_col);
  execute format('create index %I on %s (%I)', v_name || '_' || p_col || '_uidx', p_table, p_col);
end $$;

-- ===============================================================================================================
-- CRM
create table crm.lost_reason (
  key text not null,
  name_en text not null,
  name_ar text not null,
  note_required boolean not null default false
);
select core.add_standard_columns('crm.lost_reason', 'crm.config');
create unique index lost_reason_key on crm.lost_reason (company_id, key);

create table crm.stage (
  business_line_id uuid not null,
  key text not null,
  name_en text not null,
  name_ar text not null,
  outcome text not null default 'open' check (outcome in ('open', 'won', 'lost', 'on_hold')),
  order_no integer not null,
  default_probability numeric(5, 2) not null check (default_probability between 0 and 100),
  valid_from date not null default date '2000-01-01',
  valid_to date
);
select core.add_standard_columns('crm.stage', 'crm.config');
select core.add_link('crm.stage', 'business_line_id', 'org.business_line');
create unique index stage_key on crm.stage (company_id, business_line_id, key);

create table crm.lead (
  code text,
  company_name_en text, company_name_ar text, person_name_en text, person_name_ar text,
  email text, mobile text, vat_number text, cr_number text,
  lead_source text not null check (lead_source in ('web', 'referral', 'call', 'event', 'import', 'partner', 'other')),
  referred_by_party_id uuid,
  business_line_id uuid not null,
  owner_id uuid not null,
  status text not null default 'new' check (status in ('new', 'working', 'qualified', 'disqualified')),
  disqualify_reason text,
  party_id uuid,
  contact_party_id uuid,
  check (company_name_en is not null or company_name_ar is not null or person_name_en is not null or person_name_ar is not null),
  check (status <> 'disqualified' or disqualify_reason is not null),
  check (status <> 'qualified' or party_id is not null)
);
select core.add_standard_columns('crm.lead', 'crm.lead', true, null, 'owner_id');
create unique index lead_code on crm.lead (company_id, code) where code is not null;
select core.add_link('crm.lead', 'referred_by_party_id', 'masterdata.party');
select core.add_link('crm.lead', 'business_line_id', 'org.business_line');
select core.add_link('crm.lead', 'party_id', 'masterdata.party');
select core.add_link('crm.lead', 'contact_party_id', 'masterdata.party');
select core.add_user_link('crm.lead', 'owner_id');

create table crm.lead_status_history (
  lead_id uuid not null,
  from_status text,
  to_status text not null,
  reason text
);
select core.add_standard_columns('crm.lead_status_history', 'crm.lead');
select core.add_link('crm.lead_status_history', 'lead_id', 'crm.lead');

create table crm.deal (
  code text,
  title text not null,
  account_party_id uuid not null,
  business_line_id uuid not null,
  owner_id uuid not null,
  stage_id uuid not null,
  stage_since timestamptz not null default now(),
  probability numeric(5, 2) check (probability is null or probability between 0 and 100),
  value numeric(19, 4) check (value is null or value >= 0),
  currency char(3) not null references core.currency (code),
  expected_close date not null,
  deal_source text,
  next_step text,
  review_on date,
  lost_reason_id uuid,
  lost_note text,
  last_activity_at timestamptz,
  lead_id uuid,
  won_at timestamptz,
  lost_at timestamptz
);
select core.add_standard_columns('crm.deal', 'crm.deal', true, null, 'owner_id');
create unique index deal_code on crm.deal (company_id, code) where code is not null;
select core.add_link('crm.deal', 'account_party_id', 'masterdata.party');
select core.add_link('crm.deal', 'business_line_id', 'org.business_line');
select core.add_link('crm.deal', 'stage_id', 'crm.stage');
select core.add_link('crm.deal', 'lost_reason_id', 'crm.lost_reason');
select core.add_link('crm.deal', 'lead_id', 'crm.lead');
select core.add_user_link('crm.deal', 'owner_id');
create index deal_currency_idx on crm.deal (currency);

create table crm.deal_stage_history (
  deal_id uuid not null,
  from_stage_id uuid,
  to_stage_id uuid not null,
  probability numeric(5, 2),
  note text
);
select core.add_standard_columns('crm.deal_stage_history', 'crm.deal');
select core.add_link('crm.deal_stage_history', 'deal_id', 'crm.deal');
select core.add_link('crm.deal_stage_history', 'from_stage_id', 'crm.stage');
select core.add_link('crm.deal_stage_history', 'to_stage_id', 'crm.stage');

-- One way to move a deal (§5 rule 3): the database refuses a changed stage unless the move function set the flag.
create or replace function crm.tg_deal_stage() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.stage_id is distinct from old.stage_id and coalesce(current_setting('app.deal_move', true), '') <> 'on' then
    raise exception 'A deal moves only through crm.deal.move' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger deal_stage before update on crm.deal for each row execute function crm.tg_deal_stage();

create table crm.deal_line (
  deal_id uuid not null,
  product_id uuid not null,
  quantity numeric(19, 4) check (quantity is null or quantity > 0),
  estimate_price numeric(19, 4) check (estimate_price is null or estimate_price >= 0),
  price_list_line_id uuid
);
select core.add_standard_columns('crm.deal_line', 'crm.deal');
select core.add_link('crm.deal_line', 'deal_id', 'crm.deal');
select core.add_link('crm.deal_line', 'product_id', 'masterdata.product');
select core.add_link('crm.deal_line', 'price_list_line_id', 'masterdata.price_list_line');

create table crm.deal_contact (
  deal_id uuid not null,
  contact_party_id uuid not null,
  buying_role text not null check (buying_role in ('decision_maker', 'influencer', 'user', 'signatory'))
);
select core.add_standard_columns('crm.deal_contact', 'crm.deal');
select core.add_link('crm.deal_contact', 'deal_id', 'crm.deal');
select core.add_link('crm.deal_contact', 'contact_party_id', 'masterdata.party');

create table crm.activity (
  kind text not null check (kind in ('call', 'meeting', 'email', 'note', 'site_visit', 'follow_up', 'stage_change', 'system')),
  subject text not null,
  body text,
  at timestamptz not null default now(),
  duration_minutes integer check (duration_minutes is null or duration_minutes >= 0),
  account_party_id uuid,
  deal_id uuid,
  contact_party_id uuid,
  lead_id uuid,
  assignee_id uuid,
  due_on date,
  state text check (state in ('open', 'done')),
  outcome text,
  direction text check (direction in ('inbound', 'outbound')),
  check (account_party_id is not null or lead_id is not null),
  check (kind <> 'follow_up' or (assignee_id is not null and due_on is not null and state is not null))
);
select core.add_standard_columns('crm.activity', 'crm.activity', false, null, 'assignee_id');
select core.add_link('crm.activity', 'account_party_id', 'masterdata.party');
select core.add_link('crm.activity', 'deal_id', 'crm.deal');
select core.add_link('crm.activity', 'contact_party_id', 'masterdata.party');
select core.add_link('crm.activity', 'lead_id', 'crm.lead');
select core.add_user_link('crm.activity', 'assignee_id');

create table crm.quotation (
  number text,
  version integer not null default 1 check (version >= 1),
  deal_id uuid not null,
  account_party_id uuid not null,
  contact_party_id uuid,
  business_line_id uuid not null,
  currency char(3) not null references core.currency (code),
  rate_to_base numeric(19, 9),
  rate_ref text,
  valid_until date not null,
  payment_terms_code text,
  terms_en text, terms_ar text,
  status text not null default 'draft' check (status in ('draft', 'issued', 'accepted', 'rejected', 'superseded', 'expired')),
  net numeric(19, 4) not null default 0,
  tax numeric(19, 4) not null default 0,
  gross numeric(19, 4) not null default 0,
  check (status = 'draft' or number is not null),
  check (gross = net + tax)
);
select core.add_standard_columns('crm.quotation', 'crm.quotation', true);
create unique index quotation_version on crm.quotation (company_id, number, version) where number is not null;
select core.add_link('crm.quotation', 'deal_id', 'crm.deal');
select core.add_link('crm.quotation', 'account_party_id', 'masterdata.party');
select core.add_link('crm.quotation', 'contact_party_id', 'masterdata.party');
select core.add_link('crm.quotation', 'business_line_id', 'org.business_line');
create index quotation_currency_idx on crm.quotation (currency);
-- An issued version is never edited (§5 rule 9); it can only be superseded, accepted, rejected or expired.
create or replace function crm.tg_quotation_issued() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status <> 'draft' and (to_jsonb(new) - 'status' - 'updated_at' - 'updated_by' - 'version')
       is distinct from (to_jsonb(old) - 'status' - 'updated_at' - 'updated_by' - 'version') then
    raise exception 'An issued quotation is never edited; make a new version' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger quotation_issued before update on crm.quotation for each row execute function crm.tg_quotation_issued();

create table crm.quotation_line (
  quotation_id uuid not null,
  line_no integer not null,
  product_id uuid not null,
  description_en text, description_ar text,
  quantity numeric(19, 6) not null check (quantity > 0),
  unit text not null references core.unit (code),
  unit_price numeric(19, 4) not null check (unit_price >= 0),
  price_list_line_id uuid,
  discount_pct numeric(7, 4) not null default 0 check (discount_pct between 0 and 100),
  discount_reason text,
  net numeric(19, 4) not null,
  tax_code text references tax.tax_code (key),
  tax_rate numeric(7, 4),
  tax_amount numeric(19, 4) not null default 0,
  check (discount_pct = 0 or discount_reason is not null)
);
select core.add_standard_columns('crm.quotation_line', 'crm.quotation');
select core.add_link('crm.quotation_line', 'quotation_id', 'crm.quotation');
select core.add_link('crm.quotation_line', 'product_id', 'masterdata.product');
select core.add_link('crm.quotation_line', 'price_list_line_id', 'masterdata.price_list_line');
create unique index quotation_line_no on crm.quotation_line (company_id, quotation_id, line_no);
create index quotation_line_unit_idx on crm.quotation_line (unit);
create index quotation_line_tax_idx on crm.quotation_line (tax_code);

-- The move (§3, §5): stage, probability, history and the won/lost timestamps in one step.
create or replace function crm.deal_move(p_company uuid, p_deal uuid, p_stage uuid, p_note text default null, p_lost_reason uuid default null)
returns void language plpgsql set search_path = '' as $$
declare v_deal crm.deal; v_new crm.stage; v_old crm.stage; v_lost crm.lost_reason;
begin
  select * into v_deal from crm.deal where id = p_deal and company_id = p_company for update;
  if not found then raise exception 'The deal does not exist or is not visible' using errcode = 'P0002'; end if;
  select * into v_new from crm.stage where id = p_stage and company_id = p_company and business_line_id = v_deal.business_line_id;
  if not found then raise exception 'The stage does not belong to the deal''s business line' using errcode = '23514'; end if;
  select * into v_old from crm.stage where id = v_deal.stage_id and company_id = p_company;
  if v_old.outcome in ('won', 'lost') then raise exception 'A closed deal cannot be moved; reopen it first' using errcode = '23514'; end if;
  if v_new.outcome in ('won') and v_deal.value is null then raise exception 'A won deal needs a value' using errcode = '23514'; end if;
  if v_new.outcome = 'lost' then
    select * into v_lost from crm.lost_reason where id = p_lost_reason and company_id = p_company;
    if not found then raise exception 'A lost deal needs a lost reason' using errcode = '23514'; end if;
    if v_lost.note_required and coalesce(btrim(p_note), '') = '' then raise exception 'This lost reason needs a note' using errcode = '23514'; end if;
  end if;
  if v_new.outcome = 'on_hold' and v_deal.review_on is null then raise exception 'A deal on hold needs a review date' using errcode = '23514'; end if;
  perform set_config('app.deal_move', 'on', true);
  update crm.deal set stage_id = v_new.id, stage_since = now(),
    won_at = case when v_new.outcome = 'won' then now() end,
    lost_at = case when v_new.outcome = 'lost' then now() end,
    lost_reason_id = case when v_new.outcome = 'lost' then p_lost_reason end,
    lost_note = case when v_new.outcome = 'lost' then p_note end
   where id = p_deal and company_id = p_company;
  perform set_config('app.deal_move', 'off', true);
  insert into crm.deal_stage_history (company_id, deal_id, from_stage_id, to_stage_id, probability, note)
    values (p_company, p_deal, v_old.id, v_new.id, coalesce(v_deal.probability, v_new.default_probability), p_note);
end $$;
grant execute on function crm.deal_move(uuid, uuid, uuid, text, uuid) to authenticated, service_role;

-- Weighted value (§5 rule 4): value x probability / 100; on-hold and closed deals are left out of the forecast.
create or replace function crm.weighted_value(p_value numeric, p_probability numeric, p_default numeric, p_outcome text)
returns numeric language sql immutable set search_path = '' as $$
  select case when p_outcome <> 'open' or p_value is null then 0 else p_value * coalesce(p_probability, p_default) / 100 end
$$;
grant execute on function crm.weighted_value(numeric, numeric, numeric, text) to authenticated, service_role;

-- ===============================================================================================================
-- Agreements and renewals
create table agreements.agreement_type (
  key text not null,
  name_en text not null,
  name_ar text not null,
  numbering_series text,
  default_term_months integer not null default 12 check (default_term_months > 0),
  terms_template_en text, terms_template_ar text,
  approval_scenario text
);
select core.add_standard_columns('agreements.agreement_type', 'agreements.config');
create unique index agreement_type_key on agreements.agreement_type (company_id, key);

create table agreements.agreement (
  number text,
  agreement_type_id uuid not null,
  client_party_id uuid not null,
  business_line_id uuid not null,
  currency char(3) not null references core.currency (code),
  owner_id uuid not null,
  signatory_party_id uuid,
  reference text not null,
  status text not null default 'draft' check (status in ('draft', 'in_approval', 'approved', 'ended', 'expired', 'cancelled')),
  end_reason text,
  deal_id uuid,
  check (status = 'draft' or status = 'cancelled' or number is not null),
  check (status not in ('ended') or end_reason is not null)
);
select core.add_standard_columns('agreements.agreement', 'agreements.agreement', true, null, 'owner_id');
create unique index agreement_number on agreements.agreement (company_id, number) where number is not null;
select core.add_link('agreements.agreement', 'agreement_type_id', 'agreements.agreement_type');
select core.add_link('agreements.agreement', 'client_party_id', 'masterdata.party');
select core.add_link('agreements.agreement', 'business_line_id', 'org.business_line');
select core.add_link('agreements.agreement', 'signatory_party_id', 'masterdata.party');
select core.add_link('agreements.agreement', 'deal_id', 'crm.deal');
select core.add_user_link('agreements.agreement', 'owner_id');
create index agreement_currency_idx on agreements.agreement (currency);
-- The currency is fill-once after approval (§4.1).
create or replace function agreements.tg_agreement_currency() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status not in ('draft', 'in_approval') and new.currency is distinct from old.currency then
    raise exception 'The currency of an approved agreement never changes' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger agreement_currency before update on agreements.agreement for each row execute function agreements.tg_agreement_currency();

create table agreements.term (
  agreement_id uuid not null,
  sequence integer not null check (sequence >= 1),
  starts_on date not null,
  ends_on date,
  signed_on date,
  term_version integer not null default 1 check (term_version >= 1),
  previous_term_id uuid,
  notice_on date,
  price_notice_on date,
  renewal_state text not null default 'open' check (renewal_state in ('open', 'renewed', 'not_renewing', 'snoozed')),
  snoozed_until date,
  status text not null default 'draft' check (status in ('draft', 'in_approval', 'approved', 'superseded')),
  check (ends_on is null or ends_on >= starts_on),
  check (snoozed_until is null or ends_on is null or snoozed_until <= ends_on)
);
select core.add_standard_columns('agreements.term', 'agreements.agreement');
select core.add_link('agreements.term', 'agreement_id', 'agreements.agreement');
select core.add_link('agreements.term', 'previous_term_id', 'agreements.term');
create unique index term_key on agreements.term (company_id, agreement_id, sequence, term_version);

create table agreements.agreement_line (
  term_id uuid not null,
  product_id uuid not null,
  description_en text, description_ar text,
  quantity numeric(19, 4) not null default 1 check (quantity > 0),
  unit text not null references core.unit (code),
  unit_price numeric(19, 4) not null check (unit_price >= 0),
  billing_pattern text not null check (billing_pattern in ('once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use')),
  starts_on date,
  ends_on date,
  price_list_line_id uuid,
  check (ends_on is null or starts_on is null or ends_on >= starts_on),
  check (billing_pattern <> 'per_use' or quantity = 1)
);
select core.add_standard_columns('agreements.agreement_line', 'agreements.agreement', true);
select core.add_link('agreements.agreement_line', 'term_id', 'agreements.term');
select core.add_link('agreements.agreement_line', 'product_id', 'masterdata.product');
select core.add_link('agreements.agreement_line', 'price_list_line_id', 'masterdata.price_list_line');
create index agreement_line_unit_idx on agreements.agreement_line (unit);

-- Approved terms are never edited (§5 rule 1): lines of a term that is no longer a draft are frozen.
create or replace function agreements.tg_line_frozen() returns trigger language plpgsql set search_path = '' as $$
declare v_status text;
begin
  select t.status into v_status from agreements.term t where t.company_id = new.company_id and t.id = new.term_id;
  if v_status <> 'draft' and (tg_op = 'INSERT' or (to_jsonb(new) - 'price_list_line_id' - 'updated_at' - 'updated_by' - 'version')
       is distinct from (to_jsonb(old) - 'price_list_line_id' - 'updated_at' - 'updated_by' - 'version')) then
    raise exception 'The lines of a term that is not a draft are never edited; amend the agreement' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger line_frozen before insert or update on agreements.agreement_line for each row execute function agreements.tg_line_frozen();
create or replace function agreements.tg_term_frozen() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status in ('approved', 'superseded') and (new.starts_on is distinct from old.starts_on or new.ends_on is distinct from old.ends_on) then
    raise exception 'The dates of an approved term are never edited; amend the agreement' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger term_frozen before update on agreements.term for each row execute function agreements.tg_term_frozen();

create table agreements.renewal_setting (
  business_line_id uuid not null,
  notice_days integer not null default 45 check (notice_days >= 0),
  price_notice_days integer not null default 45 check (price_notice_days >= 0),
  sales_mailbox text,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('agreements.renewal_setting', 'agreements.config');
select core.add_link('agreements.renewal_setting', 'business_line_id', 'org.business_line');
alter table agreements.renewal_setting add constraint renewal_setting_no_overlap exclude using gist (
  company_id with =, business_line_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table agreements.renewal_action (
  term_id uuid not null,
  action text not null check (action in ('renewed', 'not_renewing', 'snoozed', 'reopened')),
  reason text, note text, until date,
  new_term_id uuid,
  check (action <> 'not_renewing' or reason is not null)
);
select core.add_standard_columns('agreements.renewal_action', 'agreements.agreement');
select core.add_link('agreements.renewal_action', 'term_id', 'agreements.term');
select core.add_link('agreements.renewal_action', 'new_term_id', 'agreements.term');

create table agreements.renewal_reminder (
  term_id uuid not null,
  notice_on date not null,
  state text not null default 'pending' check (state in ('pending', 'sent', 'cancelled'))
);
select core.add_standard_columns('agreements.renewal_reminder', 'agreements.agreement');
select core.add_link('agreements.renewal_reminder', 'term_id', 'agreements.term');
create unique index renewal_reminder_key on agreements.renewal_reminder (company_id, term_id, notice_on);

-- Default term end (§5 rule 8): start + 12 months - 1 day, 29 February clamped to 28 February.
create or replace function agreements.default_term_end(p_start date, p_months integer default 12)
returns date language sql immutable set search_path = '' as $$
  select ((case when extract(month from p_start) = 2 and extract(day from p_start) = 29 then p_start - 1 else p_start end)
          + make_interval(months => p_months) - interval '1 day')::date
$$;
-- Annual value of one line (§5 rule 6).
create or replace function agreements.annual_value(p_pattern text, p_quantity numeric, p_unit_price numeric)
returns numeric language sql immutable set search_path = '' as $$
  select p_quantity * p_unit_price * (case p_pattern when 'yearly' then 1 when 'monthly' then 12 when 'quarterly' then 4
                                      when 'half_yearly' then 2 when 'once' then 1 else 0 end)
$$;
grant execute on function agreements.default_term_end(date, integer), agreements.annual_value(text, numeric, numeric) to authenticated, service_role;

-- ===============================================================================================================
-- Requests and jobs (work)
create table work.request_scope_setting (
  business_line_id uuid not null,
  agreement_only boolean not null default false,
  valid_from date not null,
  valid_to date,
  source_ref text not null
);
select core.add_standard_columns('work.request_scope_setting', 'work.config');
select core.add_link('work.request_scope_setting', 'business_line_id', 'org.business_line');
alter table work.request_scope_setting add constraint request_scope_setting_no_overlap exclude using gist (
  company_id with =, business_line_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table work.alert_setting (
  business_line_id uuid not null,
  overdue_reminder_days integer not null check (overdue_reminder_days >= 0),
  overdue_escalation_days integer not null check (overdue_escalation_days >= 0),
  operations_mailbox text,
  valid_from date not null,
  valid_to date,
  source_ref text not null
);
select core.add_standard_columns('work.alert_setting', 'work.config');
select core.add_link('work.alert_setting', 'business_line_id', 'org.business_line');

create table work.job_sub_stage (
  business_line_id uuid not null,
  key text not null,
  name_en text not null,
  name_ar text not null,
  job_status text not null check (job_status in ('not_started', 'in_progress', 'waiting', 'completed', 'cancelled')),
  order_no integer not null,
  max_wait_days integer
);
select core.add_standard_columns('work.job_sub_stage', 'work.config');
select core.add_link('work.job_sub_stage', 'business_line_id', 'org.business_line');
create unique index job_sub_stage_key on work.job_sub_stage (company_id, business_line_id, key);

create table work.service_outcome (
  product_id uuid,
  key text not null,
  name_en text not null,
  name_ar text not null,
  ends_dependants boolean not null default false
);
select core.add_standard_columns('work.service_outcome', 'work.config');
select core.add_link('work.service_outcome', 'product_id', 'masterdata.product');

create table work.request (
  number text,
  client_party_id uuid not null,
  end_client_party_id uuid,
  business_line_id uuid not null,
  currency char(3) not null references core.currency (code),
  channel text not null check (channel in ('portal', 'email', 'phone', 'message', 'meeting', 'other')),
  subject text not null,
  requested_by_party_id uuid,
  coordinator_id uuid,
  status text not null default 'draft' check (status in ('draft', 'submitted', 'in_progress', 'completed', 'cancelled')),
  project_id uuid,
  deal_id uuid,
  cancelled_reason text,
  check (status <> 'cancelled' or cancelled_reason is not null),
  check (status = 'draft' or number is not null)
);
select core.add_standard_columns('work.request', 'work.request', true, null, 'coordinator_id');
create unique index request_number on work.request (company_id, number) where number is not null;
select core.add_link('work.request', 'client_party_id', 'masterdata.party');
select core.add_link('work.request', 'end_client_party_id', 'masterdata.party');
select core.add_link('work.request', 'business_line_id', 'org.business_line');
select core.add_link('work.request', 'requested_by_party_id', 'masterdata.party');
select core.add_link('work.request', 'project_id', 'org.project');
select core.add_link('work.request', 'deal_id', 'crm.deal');
select core.add_user_link('work.request', 'coordinator_id');
create index request_currency_idx on work.request (currency);

create table work.request_line (
  request_id uuid not null,
  line_no integer not null,
  product_id uuid not null,
  description_en text, description_ar text,
  quantity numeric(19, 4) not null check (quantity > 0),
  unit_price numeric(19, 4) check (unit_price is null or unit_price >= 0),
  price_source text check (price_source in ('agreement', 'client_price', 'standard', 'manual')),
  agreement_line_id uuid,
  price_list_line_id uuid,
  price_change_reason text,
  decision text not null default 'pending' check (decision in ('pending', 'accepted', 'declined')),
  decline_reason text,
  owner_id uuid,
  due_on date,
  prerequisite_line_id uuid,
  job_count integer not null default 1 check (job_count >= 1),
  check (decision <> 'declined' or decline_reason is not null)
);
select core.add_standard_columns('work.request_line', 'work.request', true, null, 'owner_id');
create unique index request_line_no on work.request_line (company_id, request_id, line_no);
select core.add_link('work.request_line', 'request_id', 'work.request');
select core.add_link('work.request_line', 'product_id', 'masterdata.product');
select core.add_link('work.request_line', 'agreement_line_id', 'agreements.agreement_line');
select core.add_link('work.request_line', 'price_list_line_id', 'masterdata.price_list_line');
select core.add_link('work.request_line', 'prerequisite_line_id', 'work.request_line');
select core.add_user_link('work.request_line', 'owner_id');

create table work.job (
  number text not null,
  request_line_id uuid not null,
  client_party_id uuid not null,
  end_client_party_id uuid,
  business_line_id uuid not null,
  currency char(3) not null references core.currency (code),
  product_id uuid not null,
  subject text not null,
  owner_id uuid not null,
  status text not null default 'not_started' check (status in ('not_started', 'in_progress', 'waiting', 'completed', 'cancelled')),
  sub_stage_id uuid,
  waiting_on text check (waiting_on in ('client', 'third_party', 'other_job', 'internal')),
  next_action text,
  next_action_on date,
  due_on date not null,
  progress_pct numeric(5, 2) check (progress_pct is null or progress_pct between 0 and 100),
  outcome_id uuid,
  fee numeric(19, 4) not null check (fee >= 0),
  status_changed_at timestamptz not null default now(),
  completed_on date,
  cancelled_reason text,
  project_id uuid,
  group_key text,
  check (status <> 'waiting' or waiting_on is not null),
  check (status <> 'completed' or completed_on is not null),
  check (status <> 'cancelled' or cancelled_reason is not null)
);
select core.add_standard_columns('work.job', 'work.job', true, null, 'owner_id');
create unique index job_number on work.job (company_id, number);
create unique index job_group_key on work.job (company_id, request_line_id, group_key) where group_key is not null;
select core.add_link('work.job', 'request_line_id', 'work.request_line');
select core.add_link('work.job', 'client_party_id', 'masterdata.party');
select core.add_link('work.job', 'end_client_party_id', 'masterdata.party');
select core.add_link('work.job', 'business_line_id', 'org.business_line');
select core.add_link('work.job', 'product_id', 'masterdata.product');
select core.add_link('work.job', 'sub_stage_id', 'work.job_sub_stage');
select core.add_link('work.job', 'outcome_id', 'work.service_outcome');
select core.add_link('work.job', 'project_id', 'org.project');
select core.add_user_link('work.job', 'owner_id');
create index job_currency_idx on work.job (currency);
create index job_status_idx on work.job (company_id, status);

-- Client, business line, currency and fee are fill-once (§5 rule 3); status changes stamp the time.
create or replace function work.tg_job_rules() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.client_party_id is distinct from old.client_party_id or new.business_line_id is distinct from old.business_line_id
     or new.currency is distinct from old.currency or new.fee is distinct from old.fee
     or new.request_line_id is distinct from old.request_line_id then
    raise exception 'Client, business line, currency and fee of a job never change' using errcode = '42501';
  end if;
  if new.status is distinct from old.status or new.sub_stage_id is distinct from old.sub_stage_id then
    new.status_changed_at := now();
  end if;
  return new;
end $$;
create trigger job_rules before update on work.job for each row execute function work.tg_job_rules();

create table work.job_dependency (
  job_id uuid not null,
  depends_on_job_id uuid not null,
  check (job_id <> depends_on_job_id)
);
select core.add_standard_columns('work.job_dependency', 'work.job');
select core.add_link('work.job_dependency', 'job_id', 'work.job');
select core.add_link('work.job_dependency', 'depends_on_job_id', 'work.job');
create unique index job_dependency_key on work.job_dependency (company_id, job_id, depends_on_job_id);
-- Same request, no loops (§5 rule 4).
create or replace function work.tg_job_dependency() returns trigger language plpgsql set search_path = '' as $$
declare v_a uuid; v_b uuid; v_loop boolean;
begin
  select l.request_id into v_a from work.job j join work.request_line l on l.company_id = j.company_id and l.id = j.request_line_id
   where j.company_id = new.company_id and j.id = new.job_id;
  select l.request_id into v_b from work.job j join work.request_line l on l.company_id = j.company_id and l.id = j.request_line_id
   where j.company_id = new.company_id and j.id = new.depends_on_job_id;
  if v_a is distinct from v_b then raise exception 'A job can depend only on a job of the same request' using errcode = '23514'; end if;
  with recursive chain as (
    select d.depends_on_job_id as j from work.job_dependency d where d.company_id = new.company_id and d.job_id = new.depends_on_job_id and d.active
    union
    select d.depends_on_job_id from work.job_dependency d join chain c on d.job_id = c.j where d.company_id = new.company_id and d.active)
  select exists (select 1 from chain where j = new.job_id) into v_loop;
  if v_loop then raise exception 'Job dependencies cannot loop' using errcode = '23514'; end if;
  return new;
end $$;
create trigger job_dependency_rules before insert on work.job_dependency for each row execute function work.tg_job_dependency();

create table work.time_entry (
  job_id uuid not null,
  user_id uuid not null,
  on_date date not null,
  minutes integer check (minutes is null or minutes >= 0),
  started_at timestamptz,
  stopped_at timestamptz,
  billable boolean not null default true,
  note text
);
select core.add_standard_columns('work.time_entry', 'work.time_entry', false, null, 'user_id');
select core.add_link('work.time_entry', 'job_id', 'work.job');
select core.add_user_link('work.time_entry', 'user_id');
-- One running entry per person (§4.4).
create unique index time_entry_running on work.time_entry (company_id, user_id) where started_at is not null and stopped_at is null and active;

create table work.job_billing (
  job_id uuid not null,
  invoice_ref text not null,
  invoiced_on date not null,
  amount numeric(19, 4) not null check (amount > 0),
  currency char(3) not null references core.currency (code),
  note text
);
select core.add_standard_columns('work.job_billing', 'work.billing');
select core.add_link('work.job_billing', 'job_id', 'work.job');
create index job_billing_currency_idx on work.job_billing (currency);

create table work.job_receipt (
  job_billing_id uuid not null,
  received_on date not null,
  amount numeric(19, 4) not null check (amount <> 0),
  reference text,
  reversal_of_id uuid,
  reversal_reason text,
  check ((reversal_of_id is null and amount > 0) or (reversal_of_id is not null and amount < 0 and reversal_reason is not null))
);
select core.add_standard_columns('work.job_receipt', 'work.billing');
select core.add_link('work.job_receipt', 'job_billing_id', 'work.job_billing');
select core.add_link('work.job_receipt', 'reversal_of_id', 'work.job_receipt');
-- Receipts are append-only: a reversal is a new, negative row (§4.4).
create or replace function work.tg_receipt_append_only() returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception 'Receipts are never edited; record a reversal' using errcode = '42501';
end $$;
create trigger receipt_append_only before update on work.job_receipt for each row execute function work.tg_receipt_append_only();
-- Billed <= fee and receipts <= billed (§5 rule 6).
create or replace function work.tg_billing_limits() returns trigger language plpgsql set search_path = '' as $$
declare v_fee numeric; v_billed numeric; v_job uuid; v_received numeric;
begin
  if tg_table_name = 'job_billing' then
    select j.fee into v_fee from work.job j where j.company_id = new.company_id and j.id = new.job_id;
    select coalesce(sum(b.amount), 0) into v_billed from work.job_billing b where b.company_id = new.company_id and b.job_id = new.job_id and b.active;
    if v_billed > v_fee then raise exception 'Billed amount % exceeds the job fee %', v_billed, v_fee using errcode = '23514'; end if;
  else
    select b.job_id into v_job from work.job_billing b where b.company_id = new.company_id and b.id = new.job_billing_id;
    select coalesce(sum(r.amount), 0) into v_received from work.job_receipt r join work.job_billing b on b.company_id = r.company_id and b.id = r.job_billing_id
     where b.company_id = new.company_id and b.id = new.job_billing_id;
    select b.amount into v_billed from work.job_billing b where b.company_id = new.company_id and b.id = new.job_billing_id;
    if v_received > v_billed then raise exception 'Receipts % exceed the billed amount %', v_received, v_billed using errcode = '23514'; end if;
  end if;
  return null;
end $$;
create constraint trigger billing_limits after insert on work.job_billing deferrable initially immediate for each row execute function work.tg_billing_limits();
create constraint trigger receipt_limits after insert on work.job_receipt deferrable initially immediate for each row execute function work.tg_billing_limits();

create table work.job_recharge (
  job_id uuid not null,
  payee_party_id uuid,
  fee numeric(19, 4) not null check (fee >= 0),
  currency char(3) not null references core.currency (code),
  paid_on date,
  reference text,
  markup_pct numeric(7, 4) not null default 0 check (markup_pct >= 0),
  recharge_amount numeric(19, 4) not null check (recharge_amount >= 0)
);
select core.add_standard_columns('work.job_recharge', 'work.billing');
select core.add_link('work.job_recharge', 'job_id', 'work.job');
select core.add_link('work.job_recharge', 'payee_party_id', 'masterdata.party');
create index job_recharge_currency_idx on work.job_recharge (currency);

-- ===============================================================================================================
-- Commission
create table commission.plan (
  key text not null,
  name_en text not null,
  name_ar text not null,
  method text not null default 'referral' check (method in ('referral', 'tiered', 'target', 'margin'))
);
select core.add_standard_columns('commission.plan', 'commission.plan');
create unique index plan_key on commission.plan (company_id, key);

create table commission.plan_setting (
  plan_id uuid not null,
  deduction_pct numeric(7, 4) not null check (deduction_pct between 0 and 100),
  allowed_rates numeric(7, 4)[] not null check (cardinality(allowed_rates) > 0),
  statement_frequency text not null default 'monthly' check (statement_frequency in ('weekly', 'monthly')),
  continue_after_role_end boolean not null default false,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  approved_by uuid,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('commission.plan_setting', 'commission.plan');
select core.add_link('commission.plan_setting', 'plan_id', 'commission.plan');
alter table commission.plan_setting add constraint plan_setting_no_overlap exclude using gist (
  company_id with =, plan_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table commission.salesperson_rate (
  salesperson_party_id uuid not null,
  plan_id uuid not null,
  rate_pct numeric(7, 4) not null check (rate_pct >= 0 and rate_pct <= 100),
  valid_from date not null,
  valid_to date,
  reason text,
  approved_by uuid,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('commission.salesperson_rate', 'commission.plan');
select core.add_link('commission.salesperson_rate', 'salesperson_party_id', 'masterdata.party');
select core.add_link('commission.salesperson_rate', 'plan_id', 'commission.plan');
alter table commission.salesperson_rate add constraint salesperson_rate_no_overlap exclude using gist (
  company_id with =, salesperson_party_id with =, plan_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table commission.referral (
  client_party_id uuid not null,
  salesperson_party_id uuid not null,
  plan_id uuid not null,
  valid_from date not null,
  valid_to date,
  note text,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('commission.referral', 'commission.plan');
select core.add_link('commission.referral', 'client_party_id', 'masterdata.party');
select core.add_link('commission.referral', 'salesperson_party_id', 'masterdata.party');
select core.add_link('commission.referral', 'plan_id', 'commission.plan');
-- At most one referral per client and company on a date (§5 rule 4).
alter table commission.referral add constraint referral_one_per_client exclude using gist (
  company_id with =, client_party_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table commission.statement (
  number text,
  salesperson_party_id uuid not null,
  currency char(3) not null references core.currency (code),
  period_from date not null,
  period_to date not null,
  total numeric(19, 4) not null default 0,
  status text not null default 'draft' check (status in ('draft', 'in_approval', 'approved', 'paid', 'cancelled')),
  paid_on date,
  payment_ref text,
  carried_forward numeric(19, 4) not null default 0 check (carried_forward <= 0),
  check (period_to >= period_from),
  check (status <> 'paid' or (paid_on is not null and payment_ref is not null and total >= 0)),
  check (status = 'draft' or number is not null)
);
select core.add_standard_columns('commission.statement', 'commission.statement');
create unique index statement_number on commission.statement (company_id, number) where number is not null;
select core.add_link('commission.statement', 'salesperson_party_id', 'masterdata.party');
create index statement_currency_idx on commission.statement (currency);

create table commission.line (
  salesperson_party_id uuid not null,
  client_party_id uuid not null,
  referral_id uuid,
  source_kind text not null check (source_kind in ('job_receipt', 'receipt_allocation', 'reversal')),
  source_id uuid not null,
  job_id uuid,
  business_line_id uuid,
  base_amount numeric(19, 4) not null,
  deduction_pct numeric(7, 4) not null,
  rate_pct numeric(7, 4) not null,
  commission numeric(19, 4) not null,
  currency char(3) not null references core.currency (code),
  earned_on date not null,
  status text not null default 'earned' check (status in ('earned', 'in_statement', 'paid', 'reversed')),
  statement_id uuid,
  reverses_line_id uuid,
  check ((status in ('in_statement', 'paid')) = (statement_id is not null)),
  check (source_kind = 'reversal' or base_amount >= 0)
);
select core.add_standard_columns('commission.line', 'commission.line');
-- Idempotent (§5 rule 5): the same receipt never creates two lines.
create unique index line_source on commission.line (company_id, source_kind, source_id);
select core.add_link('commission.line', 'salesperson_party_id', 'masterdata.party');
select core.add_link('commission.line', 'client_party_id', 'masterdata.party');
select core.add_link('commission.line', 'referral_id', 'commission.referral');
select core.add_link('commission.line', 'job_id', 'work.job');
select core.add_link('commission.line', 'business_line_id', 'org.business_line');
select core.add_link('commission.line', 'statement_id', 'commission.statement');
select core.add_link('commission.line', 'reverses_line_id', 'commission.line');
create index line_currency_idx on commission.line (currency);

-- Formula (§5 rule 1): round(base x (1 - deduction/100) x rate/100, currency decimals), half up.
create or replace function commission.compute(p_base numeric, p_deduction numeric, p_rate numeric, p_currency char(3))
returns numeric language sql stable set search_path = '' as $$
  select round(p_base * (1 - p_deduction / 100) * p_rate / 100, (select c.decimals from core.currency c where c.code = p_currency))
$$;
grant execute on function commission.compute(numeric, numeric, numeric, char) to authenticated, service_role;

-- ===============================================================================================================
-- Conformity Advisory: reference data shared by all companies, then the company's own records.
create table conformity.tariff_version (
  id uuid primary key default gen_random_uuid(),
  issued_on date not null,
  file_name text not null,
  checksum text not null unique,
  line_count integer not null default 0,
  loaded_at timestamptz not null default now()
);
create table conformity.tariff_line (
  id uuid primary key default gen_random_uuid(),
  tariff_version_id uuid not null references conformity.tariff_version (id),
  code text not null check (code ~ '^[0-9]{12}$'),
  description_en text, description_ar text,
  heading text,
  duty text,
  in_latest boolean not null default true,
  replaced_by text
);
create unique index tariff_line_key on conformity.tariff_line (tariff_version_id, code);
create index tariff_line_code on conformity.tariff_line (code) where in_latest;
create table conformity.regulation (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name_en text not null, name_ar text not null,
  authority text,
  link text
);
create table conformity.code_knowledge (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  regulation_id uuid references conformity.regulation (id),
  platform_category text,
  platform_link text,
  base_certificate_type text,
  add_ons text,
  notes text,
  verified_by uuid,
  verified_on date,
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
create index code_knowledge_code on conformity.code_knowledge (code);
create index code_knowledge_regulation_idx on conformity.code_knowledge (regulation_id);
create table conformity.foreign_code_mapping (
  id uuid primary key default gen_random_uuid(),
  foreign_code text not null,
  country char(2) not null,
  chosen_code text not null check (chosen_code ~ '^[0-9]{12}$'),
  chosen_by uuid,
  chosen_at timestamptz not null default now(),
  uses integer not null default 1
);
create unique index foreign_code_mapping_key on conformity.foreign_code_mapping (country, foreign_code, chosen_code);
comment on table conformity.tariff_version is 'global: customs tariff versions loaded by Algonova';
comment on table conformity.tariff_line is 'global: customs tariff lines (12-digit codes)';
comment on table conformity.regulation is 'global: technical regulations';
comment on table conformity.code_knowledge is 'global: what is known about a code, dated';
comment on table conformity.foreign_code_mapping is 'global: foreign code to tariff code choices';
do $$ declare t text; begin
  foreach t in array array['tariff_version', 'tariff_line', 'regulation', 'code_knowledge', 'foreign_code_mapping'] loop
    execute format('alter table conformity.%I enable row level security', t);
    execute format('create policy %I on conformity.%I for select to authenticated using (core.has_permission(core.current_company_id(), %L))',
      t || '_read', t, 'conformity.reference.view');
    execute format('grant select on conformity.%I to authenticated, service_role', t);
  end loop;
end $$;

create table conformity.client_profile (
  client_party_id uuid not null,
  client_type text not null check (client_type in ('importer', 'local_factory', 'logistics', 'other')),
  platform_account_ref text,
  operations_contact_party_id uuid
);
select core.add_standard_columns('conformity.client_profile', 'conformity.record');
select core.add_link('conformity.client_profile', 'client_party_id', 'masterdata.party');
select core.add_link('conformity.client_profile', 'operations_contact_party_id', 'masterdata.party');
create unique index client_profile_party on conformity.client_profile (company_id, client_party_id);

create table conformity.manufacturer (
  name text not null,
  country char(2),
  status text not null default 'draft' check (status in ('draft', 'verified'))
);
select core.add_standard_columns('conformity.manufacturer', 'conformity.record');

create table conformity.trademark (
  name text not null,
  status text not null default 'draft' check (status in ('draft', 'verified'))
);
select core.add_standard_columns('conformity.trademark', 'conformity.record');

create table conformity.trademark_spelling (
  trademark_id uuid not null,
  client_party_id uuid not null,
  spelling text not null
);
select core.add_standard_columns('conformity.trademark_spelling', 'conformity.record');
select core.add_link('conformity.trademark_spelling', 'trademark_id', 'conformity.trademark');
select core.add_link('conformity.trademark_spelling', 'client_party_id', 'masterdata.party');

create table conformity.client_product (
  name_en text, name_ar text,
  tariff_code text check (tariff_code is null or tariff_code ~ '^[0-9]{12}$'),
  status text not null default 'draft' check (status in ('draft', 'verified')),
  check (name_en is not null or name_ar is not null)
);
select core.add_standard_columns('conformity.client_product', 'conformity.record');
-- A product's code is locked once filled (§5 rule 2); a change goes through code_history.
create or replace function conformity.tg_product_code() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.tariff_code is not null and new.tariff_code is distinct from old.tariff_code
     and coalesce(current_setting('app.code_change', true), '') <> 'on' then
    raise exception 'The code of a product is locked once filled; change it with a reason' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger product_code_lock before update on conformity.client_product for each row execute function conformity.tg_product_code();

create table conformity.code_history (
  client_product_id uuid not null,
  old_code text,
  new_code text not null,
  reason text not null
);
select core.add_standard_columns('conformity.code_history', 'conformity.record');
select core.add_link('conformity.code_history', 'client_product_id', 'conformity.client_product');

create table conformity.model (
  client_product_id uuid not null,
  model_number text not null,
  description text,
  status text not null default 'draft' check (status in ('draft', 'verified'))
);
select core.add_standard_columns('conformity.model', 'conformity.record');
select core.add_link('conformity.model', 'client_product_id', 'conformity.client_product');

-- Platform English (§5 rule 3): letters, digits and a small set of marks, checked here as well as in the browser.
create or replace function conformity.is_platform_english(p_text text)
returns boolean language sql immutable set search_path = '' as $$
  select p_text is null or p_text ~ '^[A-Za-z0-9 .,&()/''+_-]*$'
$$;
grant execute on function conformity.is_platform_english(text) to authenticated, service_role;

create table conformity.product_sheet (
  client_product_id uuid not null,
  model_id uuid,
  trademark_id uuid,
  manufacturer_id uuid,
  country_of_origin char(2),
  product_name_platform text not null check (conformity.is_platform_english(product_name_platform)),
  status text not null default 'draft' check (status in ('draft', 'verified')),
  verified_by uuid,
  verified_at timestamptz,
  check (status <> 'verified' or (verified_by is not null and verified_at is not null))
);
select core.add_standard_columns('conformity.product_sheet', 'conformity.record');
select core.add_link('conformity.product_sheet', 'client_product_id', 'conformity.client_product');
select core.add_link('conformity.product_sheet', 'model_id', 'conformity.model');
select core.add_link('conformity.product_sheet', 'trademark_id', 'conformity.trademark');
select core.add_link('conformity.product_sheet', 'manufacturer_id', 'conformity.manufacturer');
-- A verified sheet is edited only by conformity admins (§4.2): the guard is the dedicated permission.
create or replace function conformity.tg_sheet_verified() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status = 'verified' and not core.has_permission(new.company_id, 'conformity.record.administer')
     and (to_jsonb(new) - 'updated_at' - 'updated_by' - 'version') is distinct from (to_jsonb(old) - 'updated_at' - 'updated_by' - 'version') then
    raise exception 'A verified product sheet is edited only by conformity administrators' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger sheet_verified before update on conformity.product_sheet for each row execute function conformity.tg_sheet_verified();

create table conformity.job_detail (
  job_id uuid not null,
  conformity_body_party_id uuid,
  scheme text,
  test_report_date date,
  platform_request_no text,
  certificate_group_label text
);
select core.add_standard_columns('conformity.job_detail', 'conformity.record');
select core.add_link('conformity.job_detail', 'job_id', 'work.job');
select core.add_link('conformity.job_detail', 'conformity_body_party_id', 'masterdata.party');
create unique index job_detail_job on conformity.job_detail (company_id, job_id);

create table conformity.certificate_type (
  key text not null,
  name_en text not null, name_ar text not null,
  renews boolean not null default true,
  renewal_service_id uuid,
  default_validity_months integer check (default_validity_months is null or default_validity_months > 0),
  is_shipment boolean not null default false
);
select core.add_standard_columns('conformity.certificate_type', 'conformity.config');
create unique index certificate_type_key on conformity.certificate_type (company_id, key);
select core.add_link('conformity.certificate_type', 'renewal_service_id', 'masterdata.product');

create table conformity.certificate (
  number text not null,
  normalised_number text generated always as (upper(regexp_replace(number, '[\s-]+', '', 'g'))) stored,
  certificate_type_id uuid not null,
  client_party_id uuid not null,
  end_client_party_id uuid,
  job_id uuid,
  client_product_id uuid,
  conformity_body_party_id uuid,
  scheme text,
  issued_on date not null,
  validity_months integer check (validity_months is null or validity_months > 0),
  expires_on date,
  state text not null default 'active' check (state in ('active', 'contacted', 'renewal_requested', 'renewed', 'not_renewing', 'expired', 'used')),
  owner_id uuid,
  save_anyway boolean not null default false,
  check (expires_on is null or expires_on >= issued_on)
);
select core.add_standard_columns('conformity.certificate', 'conformity.certificate', true, null, 'owner_id');
-- Numbers are unique per client and type after normalisation, with a recorded "save anyway" exception (§5 rule 4).
create unique index certificate_number on conformity.certificate (company_id, client_party_id, certificate_type_id, normalised_number) where not save_anyway;
select core.add_link('conformity.certificate', 'certificate_type_id', 'conformity.certificate_type');
select core.add_link('conformity.certificate', 'client_party_id', 'masterdata.party');
select core.add_link('conformity.certificate', 'end_client_party_id', 'masterdata.party');
select core.add_link('conformity.certificate', 'job_id', 'work.job');
select core.add_link('conformity.certificate', 'client_product_id', 'conformity.client_product');
select core.add_link('conformity.certificate', 'conformity_body_party_id', 'masterdata.party');
select core.add_user_link('conformity.certificate', 'owner_id');
-- The certificate number is locked once filled.
create or replace function conformity.tg_certificate_lock() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.number is distinct from old.number then raise exception 'A certificate number is locked once filled' using errcode = '42501'; end if;
  return new;
end $$;
create trigger certificate_lock before update on conformity.certificate for each row execute function conformity.tg_certificate_lock();

create table conformity.certificate_event (
  certificate_id uuid not null,
  step text not null,
  event_date date not null,
  note text,
  new_certificate_id uuid
);
select core.add_standard_columns('conformity.certificate_event', 'conformity.certificate');
select core.add_link('conformity.certificate_event', 'certificate_id', 'conformity.certificate');
select core.add_link('conformity.certificate_event', 'new_certificate_id', 'conformity.certificate');

create table conformity.reminder_band (
  validity_from_months integer not null,
  validity_to_months integer,
  days_before integer[] not null check (cardinality(days_before) > 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null
);
select core.add_standard_columns('conformity.reminder_band', 'conformity.config');

create table conformity.shipment_certificate (
  job_id uuid not null,
  number text not null,
  issued_on date not null
);
select core.add_standard_columns('conformity.shipment_certificate', 'conformity.certificate');
select core.add_link('conformity.shipment_certificate', 'job_id', 'work.job');

create table conformity.evidence (
  client_product_id uuid,
  model_id uuid,
  client_party_id uuid,
  job_id uuid,
  evidence_source text not null,
  dataset_date date,
  copy_date date,
  record jsonb not null default '{}'::jsonb,
  match_kind text,
  decision text not null default 'candidate' check (decision in ('candidate', 'covers', 'does_not_cover', 'needs_more_info', 'not_in_data')),
  reason text,
  certificate_id uuid,
  expires_on date,
  check (decision = 'candidate' or reason is not null)
);
select core.add_standard_columns('conformity.evidence', 'conformity.record');
select core.add_link('conformity.evidence', 'client_product_id', 'conformity.client_product');
select core.add_link('conformity.evidence', 'model_id', 'conformity.model');
select core.add_link('conformity.evidence', 'client_party_id', 'masterdata.party');
select core.add_link('conformity.evidence', 'job_id', 'work.job');
select core.add_link('conformity.evidence', 'certificate_id', 'conformity.certificate');
-- Evidence decisions are final (§5 rule 6): a decided record never changes; a new check is a new record.
create or replace function conformity.tg_evidence_final() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.decision <> 'candidate' and (to_jsonb(new) - 'updated_at' - 'updated_by' - 'version' - 'active')
       is distinct from (to_jsonb(old) - 'updated_at' - 'updated_by' - 'version' - 'active') then
    raise exception 'An evidence decision is final; make a new check' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger evidence_final before update on conformity.evidence for each row execute function conformity.tg_evidence_final();

commit;
