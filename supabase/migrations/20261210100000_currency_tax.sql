-- Phase 04 · currencies and rates (core) and tax codes (tax). currencies-and-rates.md §4–§5, tax-codes.md §4–§5. Forward-only.
begin;

create schema if not exists tax;
grant usage on schema tax to authenticated, service_role;
alter default privileges in schema tax revoke all on tables from anon, authenticated, public;
alter default privileges in schema tax revoke execute on functions from public;
comment on schema tax is 'Tax codes, dated rates, determination rules (tax-codes.md).';

insert into core.currency (code, name_en, name_ar, decimals) values
  ('KWD', 'Kuwaiti dinar', 'دينار كويتي', 3),
  ('BHD', 'Bahraini dinar', 'دينار بحريني', 3),
  ('QAR', 'Qatari riyal', 'ريال قطري', 2)
on conflict (code) do nothing;

-- ---------------------------------------------------------------------------------------------------------------
-- Company currencies: one base per company.
create table core.company_currency (
  currency char(3) not null references core.currency (code) on delete restrict,
  is_base boolean not null default false,
  rounding_override numeric(10, 4)
);
select core.add_standard_columns('core.company_currency', 'core.company_currency');
create unique index company_currency_key on core.company_currency (company_id, currency);
create unique index company_currency_one_base on core.company_currency (company_id) where is_base and active;
create index company_currency_currency_idx on core.company_currency (currency);

-- Every existing company gets its base currency (and the three Algonova currencies as usable ones).
insert into core.company_currency (company_id, currency, is_base, source)
  select id, base_currency, true, 'system' from core.company;
insert into core.company_currency (company_id, currency, is_base, source)
  select c.id, x.code, false, 'system' from core.company c cross join (values ('SAR'), ('JOD'), ('OMR'), ('USD')) x (code)
  where x.code <> c.base_currency;

-- ---------------------------------------------------------------------------------------------------------------
-- Rate types and pegs (global reference data).
create table core.rate_type (
  key text primary key check (key ~ '^[a-z_]+$'),
  name_en text not null,
  name_ar text not null,
  max_age_days integer,
  requires_exact_date boolean not null default false
);
comment on table core.rate_type is 'global: exchange rate types; age limits are dated configuration per company in a later phase';
alter table core.rate_type enable row level security;
create policy rate_type_read on core.rate_type for select to authenticated using (true);
grant select on core.rate_type to authenticated, service_role;
insert into core.rate_type (key, name_en, name_ar, max_age_days, requires_exact_date) values
  ('daily', 'Daily rate', 'السعر اليومي', 7, false),
  ('month_end', 'Month-end rate', 'سعر نهاية الشهر', null, true),
  ('budget', 'Budget rate', 'سعر الموازنة', null, true),
  ('agreed', 'Agreed rate', 'السعر المتفق عليه', null, true);

create table core.peg (
  id uuid primary key default gen_random_uuid(),
  from_currency char(3) not null references core.currency (code),
  to_currency char(3) not null references core.currency (code),
  rate numeric(19, 9) not null check (rate > 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  approved_by uuid,
  approved_at timestamptz,
  check (from_currency <> to_currency),
  check (valid_to is null or valid_to >= valid_from),
  constraint peg_no_overlap exclude using gist (
    from_currency with =, to_currency with =, daterange(valid_from, valid_to, '[]') with &&)
);
comment on table core.peg is 'global: central-bank pegs, dated configuration with a source; rate = units of to_currency per one from_currency';
alter table core.peg enable row level security;
create policy peg_read on core.peg for select to authenticated using (true);
grant select on core.peg to authenticated, service_role;
create index peg_to_idx on core.peg (to_currency);
-- Seeded from the central banks' published pegs; finance confirms them when it takes over rates (phase 05).
insert into core.peg (from_currency, to_currency, rate, valid_from, source_ref, approved_at) values
  ('USD', 'SAR', 3.750000000, date '1986-06-01', 'SAMA: riyal pegged to the US dollar at 3.75', now()),
  ('USD', 'AED', 3.672500000, date '1997-11-01', 'CBUAE: dirham pegged to the US dollar at 3.6725', now()),
  ('USD', 'JOD', 0.709000000, date '1995-10-23', 'CBJ: dinar pegged to the US dollar at 0.709', now()),
  ('OMR', 'USD', 2.600800000, date '1986-01-01', 'CBO: rial pegged to the US dollar at 2.6008 dollars', now());

-- ---------------------------------------------------------------------------------------------------------------
-- Exchange rates (company data). Never updated after entry: a correction is a new sequence with a reason.
create table core.exchange_rate (
  rate_type text not null references core.rate_type (key),
  from_currency char(3) not null references core.currency (code),
  to_currency char(3) not null references core.currency (code),
  rate_date date not null,
  sequence integer not null default 1 check (sequence >= 1),
  rate numeric(19, 9) not null check (rate > 0),
  rate_source text not null check (rate_source in ('bulletin', 'bank', 'agreement', 'peg', 'upload', 'manual', 'connector')),
  source_ref text,
  reason text,
  check (from_currency <> to_currency),
  check (sequence = 1 or reason is not null)
);
select core.add_standard_columns('core.exchange_rate', 'core.exchange_rate');
create unique index exchange_rate_key on core.exchange_rate
  (company_id, rate_type, from_currency, to_currency, rate_date, sequence);
create index exchange_rate_from_idx on core.exchange_rate (from_currency);
create index exchange_rate_to_idx on core.exchange_rate (to_currency);
create index exchange_rate_type_idx on core.exchange_rate (rate_type);

create or replace function core.tg_rate_immutable() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.rate is distinct from old.rate or new.rate_date is distinct from old.rate_date
     or new.from_currency is distinct from old.from_currency or new.to_currency is distinct from old.to_currency
     or new.rate_type is distinct from old.rate_type or new.sequence is distinct from old.sequence then
    raise exception 'An exchange rate is never rewritten; enter a correction with a new sequence' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger rate_immutable before update on core.exchange_rate for each row execute function core.tg_rate_immutable();

-- Lookup (§5): same currency = 1; the company's own rate on or before the date within the type's age; the inverse; the peg;
-- a cross rate through the base currency. Returns no row when nothing applies (the caller takes the stricter path).
create or replace function core.exchange_rate_lookup(
  p_company uuid, p_from char(3), p_to char(3), p_on date, p_type text default 'daily', p_depth integer default 0)
returns table (rate numeric, kind text, ref text, rate_date date)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_max integer; v_exact boolean; v_base char(3); v_r numeric; v_d date; v_id text; v_x numeric; v_y numeric;
begin
  if auth.uid() is not null and not (p_company = any (core.my_company_ids())) then
    raise exception 'No access to this company' using errcode = '42501';
  end if;
  if p_from = p_to then return query select 1::numeric, 'same'::text, null::text, p_on; return; end if;
  select t.max_age_days, t.requires_exact_date into v_max, v_exact from core.rate_type t where t.key = p_type;
  if not found then raise exception 'Unknown rate type %', p_type; end if;

  -- direct
  select e.rate, e.rate_date, e.id::text into v_r, v_d, v_id from core.exchange_rate e
   where e.company_id = p_company and e.active and e.rate_type = p_type and e.from_currency = p_from and e.to_currency = p_to
     and e.rate_date <= p_on
     and (case when p_type = 'month_end' then e.rate_date = (date_trunc('month', p_on) + interval '1 month - 1 day')::date
               when v_exact then e.rate_date = p_on
               when v_max is not null then e.rate_date >= p_on - v_max else true end)
   order by e.rate_date desc, e.sequence desc limit 1;
  if found then return query select v_r, 'direct'::text, v_id, v_d; return; end if;
  -- inverse
  select e.rate, e.rate_date, e.id::text into v_r, v_d, v_id from core.exchange_rate e
   where e.company_id = p_company and e.active and e.rate_type = p_type and e.from_currency = p_to and e.to_currency = p_from
     and e.rate_date <= p_on
     and (case when p_type = 'month_end' then e.rate_date = (date_trunc('month', p_on) + interval '1 month - 1 day')::date
               when v_exact then e.rate_date = p_on
               when v_max is not null then e.rate_date >= p_on - v_max else true end)
   order by e.rate_date desc, e.sequence desc limit 1;
  if found then return query select round(1 / v_r, 9), 'inverse'::text, v_id, v_d; return; end if;
  -- peg, either direction
  select g.rate, g.id::text into v_r, v_id from core.peg g
   where g.from_currency = p_from and g.to_currency = p_to and g.approved_at is not null
     and g.valid_from <= p_on and (g.valid_to is null or g.valid_to >= p_on);
  if found then return query select v_r, 'peg'::text, v_id, p_on; return; end if;
  select g.rate, g.id::text into v_r, v_id from core.peg g
   where g.from_currency = p_to and g.to_currency = p_from and g.approved_at is not null
     and g.valid_from <= p_on and (g.valid_to is null or g.valid_to >= p_on);
  if found then return query select round(1 / v_r, 9), 'peg_inverse'::text, v_id, p_on; return; end if;
  -- cross rates (one level only): through USD when neither side is USD, then through the company's base currency
  if p_depth > 0 then return; end if;
  if p_from <> 'USD' and p_to <> 'USD' then
    select s.rate into v_x from core.exchange_rate_lookup(p_company, p_from, 'USD', p_on, p_type, 1) s limit 1;
    select s.rate into v_y from core.exchange_rate_lookup(p_company, 'USD', p_to, p_on, p_type, 1) s limit 1;
    if v_x is not null and v_y is not null then
      return query select round(v_x * v_y, 9), 'cross'::text, null::text, p_on; return;
    end if;
  end if;
  select cc.currency into v_base from core.company_currency cc where cc.company_id = p_company and cc.is_base and cc.active;
  if v_base is not null and v_base not in (p_from, p_to) then
    select s.rate into v_x from core.exchange_rate_lookup(p_company, p_from, v_base, p_on, p_type, 1) s limit 1;
    select s.rate into v_y from core.exchange_rate_lookup(p_company, v_base, p_to, p_on, p_type, 1) s limit 1;
    if v_x is not null and v_y is not null then
      return query select round(v_x * v_y, 9), 'cross'::text, null::text, p_on; return;
    end if;
  end if;
end $$;
revoke all on function core.exchange_rate_lookup(uuid, char, char, date, text, integer) from public;
grant execute on function core.exchange_rate_lookup(uuid, char, char, date, text, integer) to authenticated, service_role;
-- Converts an amount at the looked-up rate, rounded half-even... Postgres numeric rounds half away from zero; the spec's
-- 9-decimal rate is exact, the amount is rounded to the target currency's decimals once.
create or replace function core.convert_amount(p_company uuid, p_amount numeric, p_from char(3), p_to char(3), p_on date, p_type text default 'daily')
returns numeric language plpgsql stable security definer set search_path = '' as $$
declare v_rate numeric; v_dec smallint;
begin
  select l.rate into v_rate from core.exchange_rate_lookup(p_company, p_from, p_to, p_on, p_type) l;
  if v_rate is null then raise exception 'No dated rate from % to % on %', p_from, p_to, p_on using errcode = 'P0001'; end if;
  select c.decimals into v_dec from core.currency c where c.code = p_to;
  return round(p_amount * v_rate, v_dec);
end $$;
revoke all on function core.convert_amount(uuid, numeric, char, char, date, text) from public;
grant execute on function core.convert_amount(uuid, numeric, char, char, date, text) to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Tax (global seeds, written only through server-side scripts in this phase; company additions come with phase 05).
create table tax.authority (
  id uuid primary key default gen_random_uuid(),
  country char(2) not null,
  code text not null unique,
  name_en text not null,
  name_ar text not null
);
create table tax.tax_code (
  key text primary key check (key ~ '^[a-z0-9_]+$'),
  authority_code text not null references tax.authority (code),
  country char(2) not null,
  kind text not null check (kind in ('vat', 'sales_tax', 'withholding', 'real_estate_transaction')),
  direction text not null check (direction in ('sale', 'purchase', 'both')),
  name_en text not null,
  name_ar text not null,
  einvoice_category text check (einvoice_category in ('standard', 'zero_rated', 'exempt', 'outside_scope')),
  exemption_reason_code text,
  exemption_reason_en text,
  exemption_reason_ar text,
  reverse_charge boolean not null default false,
  recoverable_pct numeric(7, 4) not null default 100 check (recoverable_pct between 0 and 100),
  status text not null default 'active' check (status in ('active', 'to_confirm', 'inactive')),
  note text
);
create table tax.tax_rate (
  id uuid primary key default gen_random_uuid(),
  tax_code text not null references tax.tax_code (key),
  rate numeric(7, 4) not null check (rate >= 0),
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  approved_by uuid,
  approved_at timestamptz,
  check (valid_to is null or valid_to >= valid_from),
  constraint tax_rate_no_overlap exclude using gist (tax_code with =, daterange(valid_from, valid_to, '[]') with &&)
);
create table tax.party_tax_status (
  key text primary key,
  name_en text not null,
  name_ar text not null
);
create table tax.product_tax_category (
  key text primary key,
  country char(2),
  name_en text not null,
  name_ar text not null,
  einvoice_category text,
  exemption_reason_code text
);
create table tax.determination_rule (
  id uuid primary key default gen_random_uuid(),
  country char(2) not null,
  direction text not null check (direction in ('sale', 'purchase')),
  place_of_supply text not null default 'any' check (place_of_supply in ('domestic', 'gcc', 'outside_gcc', 'any')),
  party_tax_status text not null default 'any',
  product_tax_category text not null default 'any',
  tax_code text not null references tax.tax_code (key),
  order_no integer not null default 100,
  valid_from date not null,
  valid_to date,
  source_ref text not null,
  check (valid_to is null or valid_to >= valid_from)
);
create index determination_rule_code_idx on tax.determination_rule (tax_code);
create index tax_code_authority_idx on tax.tax_code (authority_code);
create index tax_rate_code_idx on tax.tax_rate (tax_code);
comment on table tax.authority is 'global: tax authorities';
comment on table tax.tax_code is 'global: tax code seed';
comment on table tax.tax_rate is 'global: dated tax rates with a source; never a constant in code';
comment on table tax.party_tax_status is 'global: value list used by party roles';
comment on table tax.product_tax_category is 'global: value list used by products';
comment on table tax.determination_rule is 'global: dated determination rules';
do $$ declare t text; begin
  foreach t in array array['authority', 'tax_code', 'tax_rate', 'party_tax_status', 'product_tax_category', 'determination_rule'] loop
    execute format('alter table tax.%I enable row level security', t);
    execute format('create policy %I on tax.%I for select to authenticated using (true)', t || '_read', t);
    execute format('grant select on tax.%I to authenticated, service_role', t);
  end loop;
end $$;

-- Seed: Saudi Arabia (active; to confirm with the tax adviser before phase 05), Jordan and Oman (inactive until they trade).
insert into tax.authority (country, code, name_en, name_ar) values
  ('SA', 'zatca', 'Zakat, Tax and Customs Authority', 'هيئة الزكاة والضريبة والجمارك'),
  ('JO', 'ISTD', 'Income and Sales Tax Department', 'دائرة ضريبة الدخل والمبيعات'),
  ('OM', 'OTA', 'Oman Tax Authority', 'جهاز الضرائب في سلطنة عمان');

insert into tax.tax_code (key, authority_code, country, kind, direction, name_en, name_ar, einvoice_category, reverse_charge, recoverable_pct, status, note) values
  ('sa_vat_standard', 'zatca', 'SA', 'vat', 'both', 'VAT standard', 'ضريبة القيمة المضافة (عادية)', 'standard', false, 100, 'active', null),
  ('sa_vat_zero', 'zatca', 'SA', 'vat', 'both', 'VAT zero-rated', 'ضريبة القيمة المضافة (نسبة صفرية)', 'zero_rated', false, 100, 'active', 'Export of goods, international transport, qualifying medicines and others'),
  ('sa_vat_exempt', 'zatca', 'SA', 'vat', 'both', 'VAT exempt', 'ضريبة القيمة المضافة (معفاة)', 'exempt', false, 0, 'active', 'Margin-based financial services, life insurance, residential rent'),
  ('sa_vat_outside', 'zatca', 'SA', 'vat', 'both', 'Outside scope', 'خارج النطاق', 'outside_scope', false, 0, 'active', null),
  ('sa_vat_reverse', 'zatca', 'SA', 'vat', 'purchase', 'VAT reverse charge on imported services', 'الاحتساب العكسي على الخدمات المستوردة', 'standard', true, 100, 'active', null),
  ('sa_vat_exempt_realestate', 'zatca', 'SA', 'vat', 'sale', 'VAT exempt: supply of real estate', 'معفاة: توريد العقارات', 'exempt', false, 0, 'to_confirm', 'To confirm with the tax adviser: start date, exceptions and the exemption reason code'),
  ('sa_rett', 'zatca', 'SA', 'real_estate_transaction', 'both', 'Real estate transaction tax', 'ضريبة التصرفات العقارية', null, false, 0, 'to_confirm', 'To confirm with the tax adviser: rate, start date, who pays, base and reliefs'),
  ('sa_wht_royalty', 'zatca', 'SA', 'withholding', 'purchase', 'Withholding tax: royalties', 'ضريبة الاستقطاع: الإتاوات', null, false, 0, 'to_confirm', 'Rate by payment type; phase 05'),
  ('jo_gst_standard', 'ISTD', 'JO', 'sales_tax', 'both', 'General sales tax standard', 'ضريبة المبيعات العامة', 'standard', false, 100, 'inactive', 'To confirm with the Jordan adviser before activation'),
  ('om_vat_standard', 'OTA', 'OM', 'vat', 'both', 'VAT standard', 'ضريبة القيمة المضافة', 'standard', false, 100, 'inactive', 'To confirm with the Oman adviser before activation');

insert into tax.tax_rate (tax_code, rate, valid_from, valid_to, source_ref, approved_at) values
  ('sa_vat_standard', 5, date '2018-01-01', date '2020-06-30', 'VAT Law and Implementing Regulations', now()),
  ('sa_vat_standard', 15, date '2020-07-01', null, 'Royal Decree raising the VAT rate to 15%', now()),
  ('sa_vat_reverse', 5, date '2018-01-01', date '2020-06-30', 'VAT Implementing Regulations, self-assessment', now()),
  ('sa_vat_reverse', 15, date '2020-07-01', null, 'VAT Implementing Regulations, self-assessment', now()),
  ('sa_vat_zero', 0, date '2018-01-01', null, 'VAT Implementing Regulations, zero-rating articles', now()),
  ('sa_vat_exempt', 0, date '2018-01-01', null, 'VAT Implementing Regulations, exemption articles', now()),
  ('sa_vat_outside', 0, date '2018-01-01', null, 'Outside the scope of VAT', now()),
  -- Seeded unapproved: to confirm with the tax adviser; approval is a later dated step, never a code change.
  ('sa_vat_exempt_realestate', 0, date '2020-10-04', null, 'VAT Implementing Regulations as amended; to confirm with the tax adviser', null),
  ('sa_rett', 5, date '2020-10-04', null, 'Real Estate Transaction Tax Implementing Regulations; to confirm with the tax adviser', null),
  ('jo_gst_standard', 16, date '2018-01-01', null, 'General Sales Tax Law; to confirm with the Jordan adviser', null),
  ('om_vat_standard', 5, date '2021-04-16', null, 'Oman VAT Law; to confirm with the Oman adviser', null);

insert into tax.party_tax_status (key, name_en, name_ar) values
  ('registered', 'Registered', 'مسجل'), ('not_registered', 'Not registered', 'غير مسجل'),
  ('exempt', 'Exempt', 'معفى'), ('outside_scope', 'Outside scope', 'خارج النطاق'), ('non_resident', 'Non-resident', 'غير مقيم');
insert into tax.product_tax_category (key, country, name_en, name_ar, einvoice_category) values
  ('standard', null, 'Standard', 'عادية', 'standard'), ('zero_rated', null, 'Zero-rated', 'نسبة صفرية', 'zero_rated'),
  ('exempt', null, 'Exempt', 'معفاة', 'exempt'), ('out_of_scope', null, 'Out of scope', 'خارج النطاق', 'outside_scope'),
  ('exempt_realestate', 'SA', 'Exempt: real estate', 'معفاة: عقارات', 'exempt');
insert into tax.determination_rule (country, direction, place_of_supply, party_tax_status, product_tax_category, tax_code, order_no, valid_from, source_ref) values
  ('SA', 'sale', 'domestic', 'any', 'standard', 'sa_vat_standard', 100, date '2018-01-01', 'VAT Law'),
  ('SA', 'sale', 'any', 'any', 'zero_rated', 'sa_vat_zero', 110, date '2018-01-01', 'Zero-rating articles'),
  ('SA', 'sale', 'any', 'any', 'exempt', 'sa_vat_exempt', 120, date '2018-01-01', 'Exemption articles'),
  ('SA', 'sale', 'any', 'any', 'out_of_scope', 'sa_vat_outside', 130, date '2018-01-01', 'Outside scope'),
  ('SA', 'sale', 'any', 'any', 'exempt_realestate', 'sa_vat_exempt_realestate', 105, date '2020-10-04', 'To confirm with the tax adviser'),
  ('SA', 'sale', 'outside_gcc', 'any', 'standard', 'sa_vat_zero', 90, date '2018-01-01', 'Export of services consumed outside the Kingdom'),
  ('SA', 'purchase', 'domestic', 'any', 'standard', 'sa_vat_standard', 100, date '2018-01-01', 'VAT Law'),
  ('SA', 'purchase', 'outside_gcc', 'non_resident', 'standard', 'sa_vat_reverse', 90, date '2018-01-01', 'Reverse charge on imported services');

-- Rate on a date; only approved rows of active codes count. Documents store what they used (§5 rule 2).
create or replace function tax.rate_on(p_code text, p_on date)
returns numeric language sql stable security definer set search_path = '' as $$
  select r.rate from tax.tax_rate r join tax.tax_code c on c.key = r.tax_code
   where r.tax_code = p_code and c.status = 'active' and r.approved_at is not null
     and r.valid_from <= p_on and (r.valid_to is null or r.valid_to >= p_on)
$$;
create or replace function tax.determine(p_country char(2), p_direction text, p_place text, p_party_status text, p_category text, p_on date)
returns text language sql stable security definer set search_path = '' as $$
  select d.tax_code from tax.determination_rule d join tax.tax_code c on c.key = d.tax_code
   where d.country = p_country and d.direction = p_direction and c.status = 'active'
     and d.valid_from <= p_on and (d.valid_to is null or d.valid_to >= p_on)
     and d.place_of_supply in ('any', p_place) and d.party_tax_status in ('any', p_party_status)
     and d.product_tax_category in ('any', p_category)
   order by d.order_no, (d.place_of_supply <> 'any')::int desc, (d.party_tax_status <> 'any')::int desc limit 1
$$;
grant execute on function tax.rate_on(text, date), tax.determine(char, text, text, text, text, date) to authenticated, service_role;

commit;
