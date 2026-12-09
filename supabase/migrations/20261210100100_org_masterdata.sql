-- Phase 04 · organisation (org) and master data (masterdata): parties, products, price lists. Forward-only.
-- organisation.md §4–§5, parties.md §4–§5, products-and-services.md §4–§5.
begin;

create extension if not exists pg_trgm with schema extensions;
create schema if not exists org;
create schema if not exists masterdata;
grant usage on schema org, masterdata to authenticated, service_role;
alter default privileges in schema org revoke all on tables from anon, authenticated, public;
alter default privileges in schema masterdata revoke all on tables from anon, authenticated, public;
alter default privileges in schema org revoke execute on functions from public;
alter default privileges in schema masterdata revoke execute on functions from public;
comment on schema org is 'Organisation: departments, cost centres, business lines, projects, calendars (organisation.md).';
comment on schema masterdata is 'Parties, products, units and price lists (parties.md, products-and-services.md).';

-- Helper: a same-company link (conventions §6). Adds the composite foreign key and its index in one call.
create or replace function core.add_link(p_table regclass, p_col text, p_ref regclass)
returns void language plpgsql set search_path = '' as $$
declare v_name text;
begin
  select relname into v_name from pg_class where oid = p_table;
  execute format('alter table %s add constraint %I foreign key (company_id, %I) references %s (company_id, id) on delete restrict',
    p_table, v_name || '_' || p_col || '_fk', p_col, p_ref);
  execute format('create index %I on %s (company_id, %I)', v_name || '_' || p_col || '_idx', p_table, p_col);
end $$;

-- Text folding for duplicate matching (parties.md §5 rule 4): Arabic letter forms unified, diacritics and tatweel removed,
-- Arabic digits mapped, case folded. Legal-suffix words are removed by the matching function.
create or replace function core.fold_text(p_text text)
returns text language sql immutable set search_path = '' as $$
  select btrim(regexp_replace(
    translate(lower(coalesce(regexp_replace(p_text, '[ً-ٰٟـ]', '', 'g'), '')),
      'أإآٱةىؤئ٠١٢٣٤٥٦٧٨٩', 'ااااهييي0123456789'),
    '[^[:alnum:]؀-ۿ]+', ' ', 'g'))
$$;
grant execute on function core.fold_text(text) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- org: business lines, departments (a dated tree), cost centres, projects, calendars, branch details, warehouses.
create table org.business_line (
  code text not null,
  name_en text not null,
  name_ar text not null,
  manager_party_id uuid,
  revenue_requires boolean not null default true
);
select core.add_standard_columns('org.business_line', 'org.business_line');
create unique index business_line_code on org.business_line (company_id, code);

create table org.department (
  code text not null,
  name_en text not null,
  name_ar text not null,
  parent_id uuid,
  manager_party_id uuid,
  default_branch_id uuid
);
select core.add_standard_columns('org.department', 'org.department');
create unique index department_code on org.department (company_id, code);
select core.add_link('org.department', 'parent_id', 'org.department');
select core.add_link('org.department', 'default_branch_id', 'core.branch');

create table org.department_period (
  department_id uuid not null,
  parent_id uuid,
  manager_party_id uuid,
  name_en text not null,
  name_ar text not null,
  valid_from date not null,
  valid_to date,
  change_kind text not null check (change_kind in ('create', 'rename', 'move', 'manager', 'merge', 'close')),
  merged_into_id uuid,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('org.department_period', 'org.department');
select core.add_link('org.department_period', 'department_id', 'org.department');
select core.add_link('org.department_period', 'parent_id', 'org.department');
select core.add_link('org.department_period', 'merged_into_id', 'org.department');

-- A department tree has no loops and is at most 10 deep (§5 rule 2).
create or replace function org.tg_department_tree() returns trigger language plpgsql set search_path = '' as $$
declare v_id uuid := new.parent_id; v_depth int := 1;
begin
  while v_id is not null loop
    if v_id = new.id then raise exception 'A department cannot be its own ancestor' using errcode = '23514'; end if;
    v_depth := v_depth + 1;
    if v_depth > 10 then raise exception 'The department tree is limited to 10 levels' using errcode = '23514'; end if;
    select d.parent_id into v_id from org.department d where d.id = v_id and d.company_id = new.company_id;
  end loop;
  return new;
end $$;
create trigger department_tree before insert or update of parent_id on org.department
  for each row execute function org.tg_department_tree();

create table org.cost_centre_group (
  code text not null,
  name_en text not null,
  name_ar text not null,
  parent_id uuid
);
select core.add_standard_columns('org.cost_centre_group', 'org.cost_centre');
create unique index cost_centre_group_code on org.cost_centre_group (company_id, code);
select core.add_link('org.cost_centre_group', 'parent_id', 'org.cost_centre_group');

create table org.cost_centre (
  code text not null,
  name_en text not null,
  name_ar text not null,
  parent_id uuid,
  origin text not null default 'department' check (origin in ('department', 'finance')),
  department_id uuid,
  category text,
  group_id uuid,
  responsible_party_id uuid,
  confirmation text not null default 'unconfirmed' check (confirmation in ('unconfirmed', 'confirmed')),
  confirmed_by uuid,
  confirmed_at timestamptz,
  ready_for_postings boolean not null default false,
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from),
  check (origin <> 'department' or department_id is not null),
  check (confirmation <> 'confirmed' or confirmed_by is not null)
);
select core.add_standard_columns('org.cost_centre', 'org.cost_centre');
-- Periods of one code never overlap (§4.2).
alter table org.cost_centre add constraint cost_centre_no_overlap exclude using gist (
  company_id with =, code with =, daterange(valid_from, valid_to, '[]') with &&) where (active);
select core.add_link('org.cost_centre', 'parent_id', 'org.cost_centre');
select core.add_link('org.cost_centre', 'department_id', 'org.department');
select core.add_link('org.cost_centre', 'group_id', 'org.cost_centre_group');

create table org.department_cost_centre (
  department_id uuid not null,
  cost_centre_id uuid not null,
  share_pct numeric(7, 4) not null check (share_pct > 0 and share_pct <= 100),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('org.department_cost_centre', 'org.cost_centre');
select core.add_link('org.department_cost_centre', 'department_id', 'org.department');
select core.add_link('org.department_cost_centre', 'cost_centre_id', 'org.cost_centre');

-- Shares of a department total exactly 100% on every date a mapping starts (§5 rule 12). Checked at commit, so one
-- command may close the old rows and open the new ones.
create or replace function org.tg_shares_total() returns trigger language plpgsql set search_path = '' as $$
declare v_dept uuid := coalesce(new.department_id, old.department_id); v_co uuid := coalesce(new.company_id, old.company_id);
  v_bad record;
begin
  for v_bad in
    select d.d, sum(m.share_pct) as total
    from (select distinct valid_from as d from org.department_cost_centre
          where company_id = v_co and department_id = v_dept and active) d
    join org.department_cost_centre m on m.company_id = v_co and m.department_id = v_dept and m.active
      and m.valid_from <= d.d and (m.valid_to is null or m.valid_to >= d.d)
    group by d.d having sum(m.share_pct) <> 100
  loop
    raise exception 'Cost centre shares of the department total % on %, not 100', v_bad.total, v_bad.d using errcode = '23514';
  end loop;
  return null;
end $$;
create constraint trigger department_cost_centre_shares after insert or update on org.department_cost_centre
  deferrable initially deferred for each row execute function org.tg_shares_total();

create table org.project (
  code text not null,
  name_en text not null,
  name_ar text not null,
  customer_party_id uuid,
  business_line_id uuid,
  department_id uuid,
  manager_party_id uuid,
  parent_id uuid,
  start_date date,
  end_date date,
  status text not null default 'planned' check (status in ('planned', 'active', 'on_hold', 'completed', 'cancelled')),
  internal boolean not null default false,
  check (end_date is null or start_date is null or end_date >= start_date)
);
select core.add_standard_columns('org.project', 'org.project', true);
create unique index project_code on org.project (company_id, code);
select core.add_link('org.project', 'business_line_id', 'org.business_line');
select core.add_link('org.project', 'department_id', 'org.department');
select core.add_link('org.project', 'parent_id', 'org.project');

create table org.working_calendar (
  week jsonb not null,
  valid_from date not null,
  branch_id uuid
);
select core.add_standard_columns('org.working_calendar', 'org.calendar');
select core.add_link('org.working_calendar', 'branch_id', 'core.branch');
create unique index working_calendar_key on org.working_calendar (company_id, coalesce(branch_id, '00000000-0000-0000-0000-000000000000'::uuid), valid_from);

create table org.holiday (
  country char(2) not null,
  holiday_date date not null,
  name_en text not null,
  name_ar text not null,
  hijri_date text,
  source_ref text not null,
  confirmed_by uuid
);
select core.add_standard_columns('org.holiday', 'org.calendar');
create unique index holiday_key on org.holiday (company_id, country, holiday_date, name_en);

create table org.branch_detail (
  branch_id uuid not null,
  address jsonb not null default '{}'::jsonb,
  latitude numeric(9, 6),
  longitude numeric(9, 6),
  attendance_radius_m integer check (attendance_radius_m is null or attendance_radius_m > 0),
  phone text,
  email text
);
select core.add_standard_columns('org.branch_detail', 'org.department');
create unique index branch_detail_branch on org.branch_detail (company_id, branch_id);
select core.add_link('org.branch_detail', 'branch_id', 'core.branch');

create table org.warehouse (
  code text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null default 'main' check (kind in ('main', 'transit', 'consignment', 'van')),
  branch_id uuid,
  responsible_party_id uuid
);
select core.add_standard_columns('org.warehouse', 'org.department', false, 'branch_id');
create unique index warehouse_code on org.warehouse (company_id, code);
select core.add_link('org.warehouse', 'branch_id', 'core.branch');

-- Structure on a date (§5 rule 1) and the manager workflow steps resolve (§4.3).
create or replace function org.manager_of(p_company uuid, p_department uuid, p_on date default null)
returns uuid language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select p.manager_party_id from org.department_period p
      where p.company_id = p_company and p.department_id = p_department and p.active
        and p.valid_from <= coalesce(p_on, core.business_date()) and (p.valid_to is null or p.valid_to >= coalesce(p_on, core.business_date()))
      order by p.valid_from desc limit 1),
    (select d.manager_party_id from org.department d where d.company_id = p_company and d.id = p_department))
  where p_company = any (core.my_company_ids())
$$;
create or replace function org.cost_centres_of_department(p_company uuid, p_department uuid, p_on date default null)
returns table (cost_centre_id uuid, share_pct numeric) language sql stable security definer set search_path = '' as $$
  select m.cost_centre_id, m.share_pct from org.department_cost_centre m
   where m.company_id = p_company and m.department_id = p_department and m.active
     and m.valid_from <= coalesce(p_on, core.business_date()) and (m.valid_to is null or m.valid_to >= coalesce(p_on, core.business_date()))
     and p_company = any (core.my_company_ids())
$$;
grant execute on function org.manager_of(uuid, uuid, date), org.cost_centres_of_department(uuid, uuid, date) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- masterdata: party groups and payment terms.
create table masterdata.payment_terms (
  code text not null,
  name_en text not null,
  name_ar text not null,
  basis text not null default 'document_date' check (basis in ('document_date', 'end_of_month', 'delivery_date')),
  days integer not null default 0 check (days >= 0),
  instalments jsonb,
  early_discount_pct numeric(7, 4) check (early_discount_pct is null or early_discount_pct between 0 and 100),
  early_discount_days integer,
  grace_days integer not null default 0,
  valid_from date not null default date '2000-01-01',
  valid_to date
);
select core.add_standard_columns('masterdata.payment_terms', 'masterdata.payment_terms');
create unique index payment_terms_code on masterdata.payment_terms (company_id, code);

create table masterdata.party_group (
  role text not null check (role in ('customer', 'supplier', 'partner')),
  code text not null,
  name_en text not null,
  name_ar text not null,
  default_tax_status text references tax.party_tax_status (key),
  default_payment_terms_id uuid,
  activation_requires_approval boolean not null default false,
  posting_group_key text
);
select core.add_standard_columns('masterdata.party_group', 'masterdata.party_group');
create unique index party_group_code on masterdata.party_group (company_id, role, code);
create index party_group_tax_idx on masterdata.party_group (default_tax_status);
select core.add_link('masterdata.party_group', 'default_payment_terms_id', 'masterdata.payment_terms');

-- Parties (§4.1).
create table masterdata.party (
  code text,
  kind text not null check (kind in ('organisation', 'person')),
  name_en text,
  name_ar text,
  legal_name_en text,
  legal_name_ar text,
  first_name_en text, second_name_en text, third_name_en text, family_name_en text,
  first_name_ar text, second_name_ar text, third_name_ar text, family_name_ar text,
  country char(2) not null,
  language text not null default 'ar' check (language in ('ar', 'en')),
  status text not null default 'draft' check (status in ('draft', 'active', 'blocked')),
  block_reason text,
  industry text,
  website text,
  merged_into_id uuid,
  completeness numeric(5, 2) not null default 0 check (completeness between 0 and 100),
  data_quality text not null default 'incomplete' check (data_quality in ('valid', 'incomplete', 'needs_review')),
  search_fold text not null default '',
  check (name_en is not null or name_ar is not null),
  check (status <> 'blocked' or block_reason is not null),
  check (kind <> 'organisation' or country <> 'SA' or name_ar is not null)
);
select core.add_standard_columns('masterdata.party', 'masterdata.party', true);
create unique index party_code on masterdata.party (company_id, code) where code is not null;
create index party_fold_trgm on masterdata.party using gin (search_fold extensions.gin_trgm_ops);
select core.add_link('masterdata.party', 'merged_into_id', 'masterdata.party');
create index party_status_idx on masterdata.party (company_id, status);

create or replace function masterdata.tg_party_fold() returns trigger language plpgsql set search_path = '' as $$
declare v_words text[] := array['co', 'ltd', 'llc', 'inc', 'company', 'limited', 'establishment', 'est', 'شركة', 'مؤسسة', 'المحدودة'];
  v_folded text;
begin
  v_folded := core.fold_text(coalesce(new.name_en, '') || ' ' || coalesce(new.name_ar, ''));
  select coalesce(string_agg(w, ' '), '') into v_folded from unnest(string_to_array(v_folded, ' ')) w where w <> '' and not (w = any (v_words));
  new.search_fold := v_folded;
  return new;
end $$;
create trigger party_fold before insert or update of name_en, name_ar on masterdata.party
  for each row execute function masterdata.tg_party_fold();

-- Locked once filled (§3.5): only the change-request command sets app.change_request.
create or replace function masterdata.tg_party_locks() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.kind is distinct from old.kind then raise exception 'The kind of a party never changes' using errcode = '42501'; end if;
  if coalesce(current_setting('app.change_request', true), '') = '' and (
       (old.legal_name_en is not null and new.legal_name_en is distinct from old.legal_name_en)
    or (old.legal_name_ar is not null and new.legal_name_ar is distinct from old.legal_name_ar)) then
    raise exception 'The legal name is locked; raise a change request' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger party_locks before update on masterdata.party for each row execute function masterdata.tg_party_locks();

create table masterdata.party_role (
  party_id uuid not null,
  role text not null check (role in ('customer', 'supplier', 'contact', 'employee', 'partner')),
  party_group_id uuid,
  status text not null default 'draft' check (status in ('draft', 'active', 'blocked')),
  blocks text[] not null default '{}' check (blocks <@ array['order', 'delivery', 'invoicing', 'payment', 'posting']),
  block_reason text,
  currency char(3) references core.currency (code),
  payment_terms_id uuid,
  payment_method text check (payment_method in ('bank_transfer', 'cash', 'cheque', 'card', 'direct_debit')),
  tax_status text references tax.party_tax_status (key),
  price_list_id uuid,
  salesperson_party_id uuid,
  include_parent_credit boolean not null default false,
  user_id uuid references core.app_user (id),
  department_id uuid,
  manager_party_id uuid,
  is_salesperson boolean not null default false,
  branch_id uuid,
  check (status <> 'blocked' or block_reason is not null or cardinality(blocks) > 0)
);
select core.add_standard_columns('masterdata.party_role', 'masterdata.party', true, 'branch_id');
create unique index party_role_key on masterdata.party_role (company_id, party_id, role);
select core.add_link('masterdata.party_role', 'party_id', 'masterdata.party');
select core.add_link('masterdata.party_role', 'party_group_id', 'masterdata.party_group');
select core.add_link('masterdata.party_role', 'payment_terms_id', 'masterdata.payment_terms');
select core.add_link('masterdata.party_role', 'salesperson_party_id', 'masterdata.party');
select core.add_link('masterdata.party_role', 'department_id', 'org.department');
select core.add_link('masterdata.party_role', 'manager_party_id', 'masterdata.party');
select core.add_link('masterdata.party_role', 'branch_id', 'core.branch');
create index party_role_user_idx on masterdata.party_role (user_id);
create index party_role_tax_idx on masterdata.party_role (tax_status);
create index party_role_currency_idx on masterdata.party_role (currency);

select core.add_link('org.business_line', 'manager_party_id', 'masterdata.party');
select core.add_link('org.department', 'manager_party_id', 'masterdata.party');
select core.add_link('org.cost_centre', 'responsible_party_id', 'masterdata.party');
select core.add_link('org.project', 'customer_party_id', 'masterdata.party');
select core.add_link('org.project', 'manager_party_id', 'masterdata.party');
select core.add_link('org.warehouse', 'responsible_party_id', 'masterdata.party');
select core.add_link('org.department_period', 'manager_party_id', 'masterdata.party');

create table masterdata.party_relationship (
  from_party_id uuid not null,
  to_party_id uuid not null,
  kind text not null check (kind in ('parent_of', 'invoice_to', 'deliver_to', 'end_client_of', 'contact_of', 'employee_of', 'partner_of')),
  job_title_en text,
  job_title_ar text,
  department text,
  purposes text[] not null default '{}' check (purposes <@ array['sales', 'finance', 'technical', 'legal', 'management']),
  is_primary boolean not null default false,
  valid_from date not null default date '2000-01-01',
  valid_to date,
  check (from_party_id <> to_party_id),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('masterdata.party_relationship', 'masterdata.party');
select core.add_link('masterdata.party_relationship', 'from_party_id', 'masterdata.party');
select core.add_link('masterdata.party_relationship', 'to_party_id', 'masterdata.party');
alter table masterdata.party_relationship add constraint party_relationship_no_overlap exclude using gist (
  company_id with =, from_party_id with =, to_party_id with =, kind with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

-- A parent chain does not loop and is at most 5 deep (§4.3).
create or replace function masterdata.tg_party_parent() returns trigger language plpgsql set search_path = '' as $$
declare v_id uuid := new.from_party_id; v_depth int := 1;
begin
  if new.kind <> 'parent_of' then return new; end if;
  while v_id is not null loop
    if v_id = new.to_party_id then raise exception 'A parent chain cannot loop' using errcode = '23514'; end if;
    v_depth := v_depth + 1;
    if v_depth > 5 then raise exception 'A parent chain is limited to 5 levels' using errcode = '23514'; end if;
    select r.from_party_id into v_id from masterdata.party_relationship r
     where r.company_id = new.company_id and r.kind = 'parent_of' and r.to_party_id = v_id and r.active limit 1;
  end loop;
  return new;
end $$;
create trigger party_parent before insert or update on masterdata.party_relationship
  for each row execute function masterdata.tg_party_parent();

create table masterdata.party_address (
  party_id uuid not null,
  purposes text[] not null default '{}' check (purposes <@ array['registered', 'billing', 'delivery', 'mailing']),
  country char(2) not null,
  region text, city text, district text, street text,
  building_no text check (building_no is null or building_no ~ '^[0-9]{4}$'),
  additional_no text check (additional_no is null or additional_no ~ '^[0-9]{4}$'),
  unit_no text,
  postal_code text check (postal_code is null or country <> 'SA' or postal_code ~ '^[0-9]{5}$'),
  short_address text check (short_address is null or country <> 'SA' or short_address ~ '^[A-Za-z]{4}[0-9]{4}$'),
  line1 text, line2 text,
  latitude numeric(9, 6), longitude numeric(9, 6),
  is_default boolean not null default false,
  valid_from date not null default date '2000-01-01',
  valid_to date
);
select core.add_standard_columns('masterdata.party_address', 'masterdata.party');
select core.add_link('masterdata.party_address', 'party_id', 'masterdata.party');

create table masterdata.party_identifier (
  party_id uuid not null,
  type text not null check (type in ('cr', 'vat', 'national_id', 'iqama', 'passport', 'unified_700', 'gln', 'other')),
  number text not null,
  issuing_country char(2),
  issuing_city text,
  issued_on date,
  expires_on date,
  attachment_id uuid,
  check (expires_on is null or issued_on is null or expires_on >= issued_on),
  check (type <> 'iqama' or number ~ '^[0-9]{10}$'),
  check (type <> 'national_id' or number ~ '^[0-9]{10}$')
);
select core.add_standard_columns('masterdata.party_identifier', 'masterdata.party');
select core.add_link('masterdata.party_identifier', 'party_id', 'masterdata.party');
select core.add_link('masterdata.party_identifier', 'attachment_id', 'collab.attachment');
-- One real-world entity once (§5 rule 1): the same VAT, CR, national ID or iqama cannot be held by two live parties.
create unique index party_identifier_unique on masterdata.party_identifier (company_id, type, number)
  where active and type in ('cr', 'vat', 'national_id', 'iqama');
create or replace function masterdata.tg_identifier_lock() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.number is distinct from old.number and coalesce(current_setting('app.change_request', true), '') = '' then
    raise exception 'An identifier number is locked once filled; raise a change request' using errcode = '42501';
  end if;
  if new.type is distinct from old.type or new.party_id is distinct from old.party_id then
    raise exception 'An identifier never changes type or party' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger identifier_lock before update on masterdata.party_identifier for each row execute function masterdata.tg_identifier_lock();
-- Person identifiers are sensitive (§3.4): a restrictive policy on top of the company policies.
create policy sensitive_identifiers on masterdata.party_identifier as restrictive for select to authenticated using (
  type not in ('national_id', 'iqama', 'passport')
  or (select core.has_permission(core.current_company_id(), 'masterdata.party.view_sensitive')));

create table masterdata.party_channel (
  party_id uuid not null,
  kind text not null check (kind in ('email', 'mobile', 'phone', 'fax', 'whatsapp')),
  value text not null,
  purposes text[] not null default '{general}' check (purposes <@ array['general', 'orders', 'invoices', 'statements', 'notifications']),
  is_default boolean not null default false,
  do_not_contact boolean not null default false,
  check (kind <> 'email' or value ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  check (kind not in ('mobile', 'phone', 'whatsapp') or value ~ '^\+[0-9]{8,15}$')
);
select core.add_standard_columns('masterdata.party_channel', 'masterdata.party');
select core.add_link('masterdata.party_channel', 'party_id', 'masterdata.party');
create index party_channel_value on masterdata.party_channel (company_id, kind, value);

create table masterdata.party_bank_account (
  party_id uuid not null,
  bank text,
  iban text not null check (iban ~ '^[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}$' and (iban !~ '^SA' or length(iban) = 24)),
  account_name text,
  swift text,
  currency char(3) references core.currency (code),
  state text not null default 'pending_confirmation' check (state in ('pending_confirmation', 'confirmed', 'rejected', 'closed')),
  requested_by uuid not null,
  confirmed_by uuid,
  confirmed_at timestamptz,
  evidence_attachment_id uuid,
  is_default boolean not null default false,
  -- The second-person rule (§3.6): a confirmed account has a confirmer other than the requester, and the bank letter.
  check (state <> 'confirmed' or (confirmed_by is not null and confirmed_by <> requested_by
         and confirmed_at is not null and evidence_attachment_id is not null))
);
select core.add_standard_columns('masterdata.party_bank_account', 'masterdata.party_bank_account');
select core.add_link('masterdata.party_bank_account', 'party_id', 'masterdata.party');
select core.add_link('masterdata.party_bank_account', 'evidence_attachment_id', 'collab.attachment');
create unique index party_bank_account_default on masterdata.party_bank_account (company_id, party_id, coalesce(currency, '   '))
  where is_default and state = 'confirmed' and active;
create index party_bank_account_currency_idx on masterdata.party_bank_account (currency);
create or replace function masterdata.tg_bank_account() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and old.state = 'confirmed' and (new.iban is distinct from old.iban or new.party_id is distinct from old.party_id) then
    raise exception 'A confirmed bank account is never edited; add a new one' using errcode = '42501';
  end if;
  if new.state = 'confirmed' and new.confirmed_by is not distinct from new.requested_by then
    raise exception 'The requester cannot confirm their own bank account' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger bank_account_rules before insert or update on masterdata.party_bank_account
  for each row execute function masterdata.tg_bank_account();

create table masterdata.credit_limit (
  party_role_id uuid not null,
  amount numeric(19, 4) not null check (amount >= 0),
  currency char(3) not null references core.currency (code),
  tolerance_pct numeric(7, 4) not null default 0 check (tolerance_pct >= 0),
  valid_from date not null,
  valid_to date,
  reason text,
  approved_by uuid,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('masterdata.credit_limit', 'masterdata.credit_limit');
select core.add_link('masterdata.credit_limit', 'party_role_id', 'masterdata.party_role');
create index credit_limit_currency_idx on masterdata.credit_limit (currency);
alter table masterdata.credit_limit add constraint credit_limit_no_overlap exclude using gist (
  company_id with =, party_role_id with =, daterange(valid_from, valid_to, '[]') with &&) where (active);

create table masterdata.party_name_history (
  party_id uuid not null,
  legal_name_en text,
  legal_name_ar text,
  valid_from date not null,
  valid_to date
);
select core.add_standard_columns('masterdata.party_name_history', 'masterdata.party');
select core.add_link('masterdata.party_name_history', 'party_id', 'masterdata.party');

create table masterdata.party_change_request (
  party_id uuid not null,
  field text not null check (field in ('legal_name_en', 'legal_name_ar', 'vat', 'cr', 'national_id')),
  old_value text,
  new_value text not null,
  reason text not null,
  attachment_id uuid,
  status text not null default 'requested' check (status in ('requested', 'approved', 'rejected', 'applied')),
  requested_by uuid not null,
  decided_by uuid,
  check (status not in ('approved', 'applied') or (decided_by is not null and decided_by <> requested_by))
);
select core.add_standard_columns('masterdata.party_change_request', 'masterdata.party');
select core.add_link('masterdata.party_change_request', 'party_id', 'masterdata.party');
select core.add_link('masterdata.party_change_request', 'attachment_id', 'collab.attachment');

create table masterdata.party_merge (
  kept_party_id uuid not null,
  merged_party_id uuid not null,
  moved jsonb not null default '{}'::jsonb,
  approved_by uuid,
  check (kept_party_id <> merged_party_id)
);
select core.add_standard_columns('masterdata.party_merge', 'masterdata.party');
select core.add_link('masterdata.party_merge', 'kept_party_id', 'masterdata.party');
select core.add_link('masterdata.party_merge', 'merged_party_id', 'masterdata.party');

-- Duplicate check (§5 rule 4): blocks on identifiers, warns on folded name similarity, email and mobile.
create or replace function masterdata.find_duplicates(
  p_company uuid, p_name text, p_vat text default null, p_cr text default null,
  p_national_id text default null, p_email text default null, p_mobile text default null)
returns table (party_id uuid, severity text, reason text, score numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_fold text; v_threshold numeric; v_words text[] := array['co', 'ltd', 'llc', 'inc', 'company', 'limited', 'establishment', 'est', 'شركة', 'مؤسسة', 'المحدودة'];
begin
  if not (p_company = any (core.my_company_ids())) then raise exception 'No access to this company' using errcode = '42501'; end if;
  v_threshold := coalesce((core.config_value('masterdata.duplicate_name_threshold', p_company) #>> '{}')::numeric, 0.6);
  select coalesce(string_agg(w, ' '), '') into v_fold from unnest(string_to_array(core.fold_text(p_name), ' ')) w where w <> '' and not (w = any (v_words));
  return query
    select i.party_id, 'block'::text, 'same ' || i.type, 1::numeric from masterdata.party_identifier i
     where i.company_id = p_company and i.active and (
       (i.type = 'vat' and i.number = p_vat) or (i.type = 'cr' and i.number = p_cr) or (i.type in ('national_id', 'iqama') and i.number = p_national_id))
    union
    select c.party_id, 'warn', 'same ' || c.kind, 1::numeric from masterdata.party_channel c
     where c.company_id = p_company and c.active and ((c.kind = 'email' and lower(c.value) = lower(p_email)) or (c.kind = 'mobile' and c.value = p_mobile))
    union
    select p.id, 'warn', 'similar name', extensions.similarity(p.search_fold, v_fold)::numeric from masterdata.party p
     where p.company_id = p_company and p.active and p.merged_into_id is null and v_fold <> ''
       and extensions.similarity(p.search_fold, v_fold) > v_threshold;
end $$;

-- Blocks are checked by the owning modules through this function (§5 rule 8). Draft parties only on draft documents.
create or replace function masterdata.can_use(p_company uuid, p_party uuid, p_role text, p_purpose text)
returns table (allowed boolean, reason text) language plpgsql stable security definer set search_path = '' as $$
declare v_party record; v_role record;
begin
  if not (p_company = any (core.my_company_ids())) then raise exception 'No access to this company' using errcode = '42501'; end if;
  select * into v_party from masterdata.party where company_id = p_company and id = p_party;
  if not found then return query select false, 'party not found'; return; end if;
  if v_party.merged_into_id is not null then return query select false, 'merged into another party'; return; end if;
  if v_party.status = 'blocked' then return query select false, coalesce(v_party.block_reason, 'party blocked'); return; end if;
  if v_party.status = 'draft' and p_purpose <> 'draft_document' then return query select false, 'party is still a draft'; return; end if;
  select * into v_role from masterdata.party_role where company_id = p_company and party_id = p_party and role = p_role and active;
  if not found then return query select false, 'party has no ' || p_role || ' role'; return; end if;
  if v_role.status = 'blocked' then return query select false, coalesce(v_role.block_reason, 'role blocked'); return; end if;
  if v_role.status = 'draft' and p_purpose <> 'draft_document' then return query select false, 'role is not active yet'; return; end if;
  if p_purpose = any (v_role.blocks) then return query select false, coalesce(v_role.block_reason, 'blocked for ' || p_purpose); return; end if;
  return query select true, null::text;
end $$;

-- Completeness (§5 rule 5): required items present / required items, per role.
create or replace function masterdata.party_completeness(p_company uuid, p_party uuid, p_role text)
returns table (present integer, required integer, missing text[]) language plpgsql stable security definer set search_path = '' as $$
declare v_miss text[] := '{}'; v_req int := 0; v_r record;
begin
  if not (p_company = any (core.my_company_ids())) then raise exception 'No access to this company' using errcode = '42501'; end if;
  select * into v_r from masterdata.party_role where company_id = p_company and party_id = p_party and role = p_role;
  if p_role in ('customer', 'supplier') then
    v_req := 3;
    if not exists (select 1 from masterdata.party_address a where a.company_id = p_company and a.party_id = p_party and a.active and 'registered' = any (a.purposes)) then v_miss := v_miss || 'registered_address'; end if;
    if v_r.payment_terms_id is null then v_miss := v_miss || 'payment_terms'; end if;
    if not exists (select 1 from masterdata.party_channel c where c.company_id = p_company and c.party_id = p_party and c.active and c.kind = 'email' and 'invoices' = any (c.purposes)) then v_miss := v_miss || 'invoice_email'; end if;
    if v_r.tax_status = 'registered' then
      v_req := v_req + 1;
      if not exists (select 1 from masterdata.party_identifier i where i.company_id = p_company and i.party_id = p_party and i.active and i.type = 'vat') then v_miss := v_miss || 'vat_number'; end if;
    end if;
    if p_role = 'supplier' then
      v_req := v_req + 2;
      if not exists (select 1 from masterdata.party_bank_account b where b.company_id = p_company and b.party_id = p_party and b.active and b.state = 'confirmed') then v_miss := v_miss || 'confirmed_bank_account'; end if;
      if not exists (select 1 from masterdata.party_identifier i where i.company_id = p_company and i.party_id = p_party and i.active and i.type = 'cr' and i.attachment_id is not null) then v_miss := v_miss || 'cr_attachment'; end if;
    end if;
  end if;
  return query select v_req - cardinality(v_miss), v_req, v_miss;
end $$;
grant execute on function masterdata.find_duplicates(uuid, text, text, text, text, text, text),
  masterdata.can_use(uuid, uuid, text, text), masterdata.party_completeness(uuid, uuid, text) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Units (global), then products and price lists.
create table core.unit (
  code text primary key,
  name_en text not null,
  name_ar text not null,
  symbol_en text, symbol_ar text,
  dimension text not null check (dimension in ('count', 'mass', 'length', 'area', 'volume', 'time', 'energy', 'service')),
  decimals_allowed smallint not null default 0 check (decimals_allowed between 0 and 6)
);
comment on table core.unit is 'global: unit catalogue (UN/ECE Recommendation 20 codes)';
create table core.unit_conversion (
  from_unit text not null references core.unit (code),
  to_unit text not null references core.unit (code),
  factor numeric(19, 6) not null check (factor > 0),
  primary key (from_unit, to_unit)
);
comment on table core.unit_conversion is 'global: fixed physical relations within one dimension';
create index unit_conversion_to_idx on core.unit_conversion (to_unit);
do $$ declare t text; begin
  foreach t in array array['unit', 'unit_conversion'] loop
    execute format('alter table core.%I enable row level security', t);
    execute format('create policy %I on core.%I for select to authenticated using (true)', t || '_read', t);
    execute format('grant select on core.%I to authenticated, service_role', t);
  end loop;
end $$;
insert into core.unit (code, name_en, name_ar, symbol_en, symbol_ar, dimension, decimals_allowed) values
  ('C62', 'Piece', 'قطعة', 'pc', 'قطعة', 'count', 0), ('SET', 'Set', 'طقم', 'set', 'طقم', 'count', 0),
  ('BX', 'Box', 'صندوق', 'box', 'صندوق', 'count', 0), ('HUR', 'Hour', 'ساعة', 'h', 'س', 'time', 2),
  ('DAY', 'Day', 'يوم', 'd', 'يوم', 'time', 2), ('MON', 'Month', 'شهر', 'mo', 'شهر', 'time', 0),
  ('ANN', 'Year', 'سنة', 'yr', 'سنة', 'time', 0), ('KGM', 'Kilogram', 'كيلوغرام', 'kg', 'كغ', 'mass', 3),
  ('GRM', 'Gram', 'غرام', 'g', 'غ', 'mass', 3), ('LTR', 'Litre', 'لتر', 'l', 'ل', 'volume', 3),
  ('MTR', 'Metre', 'متر', 'm', 'م', 'length', 3), ('MTK', 'Square metre', 'متر مربع', 'm²', 'م²', 'area', 3),
  ('E48', 'Service unit', 'وحدة خدمة', 'svc', 'خدمة', 'service', 0);
insert into core.unit_conversion (from_unit, to_unit, factor) values
  ('KGM', 'GRM', 1000), ('GRM', 'KGM', 0.001), ('DAY', 'HUR', 24), ('HUR', 'DAY', 0.041667);

create table masterdata.product_category (
  code text not null,
  name_en text not null,
  name_ar text not null,
  parent_id uuid,
  base_unit text references core.unit (code),
  tax_category text references tax.product_tax_category (key),
  tracking text check (tracking in ('none', 'batch', 'serial')),
  billing_pattern text check (billing_pattern in ('once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use')),
  posting_group_key text,
  numbering_series text,
  activation_requires_approval boolean,
  is_sold boolean,
  is_purchased boolean
);
select core.add_standard_columns('masterdata.product_category', 'masterdata.product_category', true);
create unique index product_category_code on masterdata.product_category (company_id, code);
select core.add_link('masterdata.product_category', 'parent_id', 'masterdata.product_category');
create index product_category_unit_idx on masterdata.product_category (base_unit);
create index product_category_tax_idx on masterdata.product_category (tax_category);

create or replace function masterdata.tg_category_tree() returns trigger language plpgsql set search_path = '' as $$
declare v_id uuid := new.parent_id;
begin
  while v_id is not null loop
    if v_id = new.id then raise exception 'A category cannot be its own ancestor' using errcode = '23514'; end if;
    select c.parent_id into v_id from masterdata.product_category c where c.id = v_id and c.company_id = new.company_id;
  end loop;
  return new;
end $$;
create trigger category_tree before insert or update of parent_id on masterdata.product_category
  for each row execute function masterdata.tg_category_tree();

-- The nearest filled ancestor decides each default (§4.2).
create or replace function masterdata.category_defaults(p_company uuid, p_category uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  with recursive up as (
    select c.*, 0 as depth from masterdata.product_category c where c.company_id = p_company and c.id = p_category
    union all
    select c.*, up.depth + 1 from masterdata.product_category c join up on c.id = up.parent_id and c.company_id = p_company)
  select jsonb_strip_nulls(jsonb_build_object(
    'base_unit', (select base_unit from up where base_unit is not null order by depth limit 1),
    'tax_category', (select tax_category from up where tax_category is not null order by depth limit 1),
    'tracking', (select tracking from up where tracking is not null order by depth limit 1),
    'billing_pattern', (select billing_pattern from up where billing_pattern is not null order by depth limit 1),
    'posting_group_key', (select posting_group_key from up where posting_group_key is not null order by depth limit 1),
    'numbering_series', (select numbering_series from up where numbering_series is not null order by depth limit 1),
    'activation_requires_approval', (select activation_requires_approval from up where activation_requires_approval is not null order by depth limit 1),
    'is_sold', (select is_sold from up where is_sold is not null order by depth limit 1),
    'is_purchased', (select is_purchased from up where is_purchased is not null order by depth limit 1)))
  where p_company = any (core.my_company_ids())
$$;
grant execute on function masterdata.category_defaults(uuid, uuid) to authenticated, service_role;

create table masterdata.product (
  code text,
  kind text not null check (kind in ('stock_item', 'non_stock_item', 'service', 'recurring_service')),
  category_id uuid not null,
  name_en text,
  name_ar text,
  description_en text,
  description_ar text,
  base_unit text not null references core.unit (code),
  sales_unit text references core.unit (code),
  purchase_unit text references core.unit (code),
  stock_unit text references core.unit (code),
  tax_category text not null references tax.product_tax_category (key),
  tracking text not null default 'none' check (tracking in ('none', 'batch', 'serial')),
  brand text,
  model text,
  manufacturer_party_id uuid,
  billing_pattern text check (billing_pattern in ('once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use')),
  validity_value integer check (validity_value is null or validity_value > 0),
  validity_unit text check (validity_unit in ('day', 'month', 'year')),
  warranty_months integer check (warranty_months is null or warranty_months >= 0),
  is_sold boolean not null default true,
  is_purchased boolean not null default false,
  status text not null default 'draft' check (status in ('draft', 'active', 'blocked')),
  posting_group_key text,
  used_on_posted boolean not null default false,
  check (name_en is not null or name_ar is not null),
  check (tracking = 'none' or kind = 'stock_item'),
  check (kind in ('service', 'recurring_service') or billing_pattern is null)
);
select core.add_standard_columns('masterdata.product', 'masterdata.product', true);
create unique index product_code on masterdata.product (company_id, code) where code is not null;
select core.add_link('masterdata.product', 'category_id', 'masterdata.product_category');
select core.add_link('masterdata.product', 'manufacturer_party_id', 'masterdata.party');
create index product_units_idx on masterdata.product (base_unit);
create index product_sales_unit_idx on masterdata.product (sales_unit);
create index product_purchase_unit_idx on masterdata.product (purchase_unit);
create index product_stock_unit_idx on masterdata.product (stock_unit);
create index product_tax_idx on masterdata.product (tax_category);
-- Kind and base unit lock once the product is used on a posted document (§5 rule 8); the document modules set the flag.
create or replace function masterdata.tg_product_lock() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.used_on_posted and (new.kind is distinct from old.kind or new.base_unit is distinct from old.base_unit) then
    raise exception 'Kind and base unit are locked once the product is used on a posted document' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger product_lock before update on masterdata.product for each row execute function masterdata.tg_product_lock();

create table masterdata.product_unit (
  product_id uuid not null,
  unit text not null references core.unit (code),
  factor_to_base numeric(19, 6) not null check (factor_to_base > 0),
  is_default_sales boolean not null default false,
  is_default_purchase boolean not null default false
);
select core.add_standard_columns('masterdata.product_unit', 'masterdata.product');
select core.add_link('masterdata.product_unit', 'product_id', 'masterdata.product');
create unique index product_unit_key on masterdata.product_unit (company_id, product_id, unit);
create index product_unit_unit_idx on masterdata.product_unit (unit);

create table masterdata.product_barcode (
  product_id uuid not null,
  unit text references core.unit (code),
  barcode text not null,
  type text not null default 'gtin' check (type in ('gtin', 'internal', 'supplier')),
  is_primary boolean not null default false
);
select core.add_standard_columns('masterdata.product_barcode', 'masterdata.product');
select core.add_link('masterdata.product_barcode', 'product_id', 'masterdata.product');
create unique index product_barcode_unique on masterdata.product_barcode (company_id, barcode) where active;
create index product_barcode_unit_idx on masterdata.product_barcode (unit);

create table masterdata.price_list (
  code text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null check (kind in ('standard', 'customer_group', 'customer', 'purchase')),
  currency char(3) not null references core.currency (code),
  tax_inclusive boolean not null default false,
  valid_from date not null,
  valid_to date,
  status text not null default 'draft' check (status in ('draft', 'in_approval', 'active', 'closed')),
  party_id uuid,
  party_group_id uuid,
  priority integer not null default 100,
  check (valid_to is null or valid_to >= valid_from),
  check (kind <> 'customer' or party_id is not null),
  check (kind <> 'customer_group' or party_group_id is not null)
);
select core.add_standard_columns('masterdata.price_list', 'masterdata.price_list');
create unique index price_list_code on masterdata.price_list (company_id, code);
select core.add_link('masterdata.price_list', 'party_id', 'masterdata.party');
select core.add_link('masterdata.price_list', 'party_group_id', 'masterdata.party_group');
create index price_list_currency_idx on masterdata.price_list (currency);
select core.add_link('masterdata.party_role', 'price_list_id', 'masterdata.price_list');

create table masterdata.price_list_line (
  price_list_id uuid not null,
  product_id uuid not null,
  unit text not null references core.unit (code),
  min_qty numeric(19, 6) not null default 0 check (min_qty >= 0),
  price numeric(19, 4) not null check (price >= 0),
  discount_pct numeric(7, 4) not null default 0 check (discount_pct between 0 and 100),
  valid_from date not null,
  valid_to date,
  line_source text not null default 'manual' check (line_source in ('manual', 'agreement', 'mass_change', 'import')),
  source_ref text,
  status text not null default 'draft' check (status in ('draft', 'approved', 'superseded')),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('masterdata.price_list_line', 'masterdata.price_list');
select core.add_link('masterdata.price_list_line', 'price_list_id', 'masterdata.price_list');
select core.add_link('masterdata.price_list_line', 'product_id', 'masterdata.product');
create index price_list_line_unit_idx on masterdata.price_list_line (unit);
-- Periods for the same list, product, unit and minimum quantity never overlap (§4.5).
alter table masterdata.price_list_line add constraint price_list_line_no_overlap exclude using gist (
  company_id with =, price_list_id with =, product_id with =, unit with =, min_qty with =,
  daterange(valid_from, valid_to, '[]') with &&) where (active and status <> 'superseded');

create table masterdata.product_cost (
  product_id uuid not null,
  unit text not null references core.unit (code),
  cost numeric(19, 4) not null check (cost >= 0),
  currency char(3) not null references core.currency (code),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('masterdata.product_cost', 'masterdata.product');
select core.add_link('masterdata.product_cost', 'product_id', 'masterdata.product');
create index product_cost_unit_idx on masterdata.product_cost (unit);
create index product_cost_currency_idx on masterdata.product_cost (currency);

-- Price determination (§3.5): the most specific active list (customer, then group, then standard) with an approved line
-- valid on the date and the largest minimum quantity not above the requested quantity. No currency conversion.
create or replace function masterdata.price_for(
  p_company uuid, p_product uuid, p_unit text, p_qty numeric, p_on date, p_party uuid default null, p_currency char(3) default null)
returns table (price_list_line_id uuid, price numeric, discount_pct numeric, currency char(3), list_kind text)
language sql stable security definer set search_path = '' as $$
  select l.id, l.price, l.discount_pct, pl.currency, pl.kind
  from masterdata.price_list_line l
  join masterdata.price_list pl on pl.company_id = l.company_id and pl.id = l.price_list_id
  left join masterdata.party_role r on r.company_id = pl.company_id and r.party_id = p_party and r.role = 'customer' and r.active
  where l.company_id = p_company and l.product_id = p_product and l.unit = p_unit and l.active and l.status = 'approved'
    and pl.active and pl.status = 'active' and pl.kind <> 'purchase'
    and (p_currency is null or pl.currency = p_currency)
    and l.valid_from <= p_on and (l.valid_to is null or l.valid_to >= p_on)
    and pl.valid_from <= p_on and (pl.valid_to is null or pl.valid_to >= p_on)
    and l.min_qty <= p_qty
    and (pl.kind = 'standard' or (pl.kind = 'customer' and pl.party_id = p_party)
         or (pl.kind = 'customer_group' and pl.party_group_id = r.party_group_id))
    and p_company = any (core.my_company_ids())
  order by (case pl.kind when 'customer' then 0 when 'customer_group' then 1 else 2 end), pl.priority, l.min_qty desc, l.valid_from desc
  limit 1
$$;
grant execute on function masterdata.price_for(uuid, uuid, text, numeric, date, uuid, char) to authenticated, service_role;

commit;
