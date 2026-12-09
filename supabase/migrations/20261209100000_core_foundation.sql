-- Phase 02 · core foundation: schemas, grants, reference data, standard columns, dated configuration.
-- data-model-conventions.md §3–§12. Forward-only.
begin;

create extension if not exists btree_gist with schema extensions;

create schema if not exists core;
create schema if not exists audit;
comment on schema core is 'Kernel and identity: companies, branches, users, roles, permissions, configuration.';
comment on schema audit is 'Append-only trail: command log, change history, access log.';

grant usage on schema core to anon, authenticated, service_role;
grant usage on schema audit to authenticated, service_role;

-- Application roles never delete or truncate (§7). Grants are given table by table below.
alter default privileges in schema core revoke all on tables from anon, authenticated, public;
alter default privileges in schema audit revoke all on tables from anon, authenticated, public;
alter default privileges in schema core revoke execute on functions from public;
alter default privileges in schema audit revoke execute on functions from public;

-- ---------------------------------------------------------------------------------------------------------------
-- Business date (§9): the calendar date in Riyadh time.
create or replace function core.business_date(p_at timestamptz default now())
returns date language sql stable set search_path = '' as $$
  select (p_at at time zone 'Asia/Riyadh')::date
$$;
grant execute on function core.business_date(timestamptz) to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Currencies (global reference data, §4.1).
create table core.currency (
  code char(3) primary key check (code ~ '^[A-Z]{3}$'),
  name_en text not null,
  name_ar text not null,
  decimals smallint not null check (decimals between 0 and 4),
  active boolean not null default true
);
comment on table core.currency is 'global: ISO 4217 currencies, the same for every company, maintained by Algonova';
alter table core.currency enable row level security;
create policy currency_read on core.currency for select to authenticated using (true);
grant select on core.currency to authenticated, service_role;

insert into core.currency (code, name_en, name_ar, decimals) values
  ('SAR', 'Saudi riyal', 'ريال سعودي', 2),
  ('JOD', 'Jordanian dinar', 'دينار أردني', 3),
  ('OMR', 'Omani rial', 'ريال عماني', 3),
  ('USD', 'US dollar', 'دولار أمريكي', 2),
  ('EUR', 'Euro', 'يورو', 2),
  ('AED', 'UAE dirham', 'درهم إماراتي', 2);

-- ---------------------------------------------------------------------------------------------------------------
-- Company (§5): the legal entity. Its company_id is its own id, so it follows every company rule.
create table core.company (
  id uuid primary key default gen_random_uuid(),
  company_id uuid generated always as (id) stored not null,
  code text not null unique check (code ~ '^[A-Z0-9][A-Z0-9-]{1,19}$'),
  name_en text not null,
  name_ar text not null,
  legal_name_en text not null,
  legal_name_ar text not null,
  country char(2) not null check (country ~ '^[A-Z]{2}$'),
  base_currency char(3) not null references core.currency (code) on delete restrict,
  time_zone text not null default 'Asia/Riyadh',
  default_language text not null default 'ar' check (default_language in ('ar', 'en')),
  fiscal_year_start_month smallint not null default 1 check (fiscal_year_start_month between 1 and 12),
  parent_company_id uuid references core.company (id) on delete restrict,
  cr_number text,
  vat_number text,
  status text not null default 'active' check (status in ('draft', 'active', 'blocked'))
);
create index company_parent_idx on core.company (parent_company_id);
create index company_base_currency_idx on core.company (base_currency);

-- ---------------------------------------------------------------------------------------------------------------
-- Standard-columns trigger (§4): sets who and when, bumps the version, protects identity columns.
create or replace function core.tg_standard_columns()
returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.created_at := now();
    new.created_by := auth.uid();
    new.updated_at := new.created_at;
    new.updated_by := new.created_by;
    new.version := 1;
    new.source := coalesce(new.source, 'manual');
    return new;
  end if;
  if new.id is distinct from old.id then
    raise exception 'The id of a record never changes' using errcode = '42501';
  end if;
  -- Global tables (users) have no company_id; core.company.company_id is generated from id and not yet computed here.
  if (tg_table_schema, tg_table_name) <> ('core', 'company')
     and (to_jsonb(new) -> 'company_id') is distinct from (to_jsonb(old) -> 'company_id') then
    raise exception 'A record never moves to another company' using errcode = '42501';
  end if;
  new.created_at := old.created_at;
  new.created_by := old.created_by;
  new.updated_at := now();
  new.updated_by := auth.uid();
  new.version := old.version + 1;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------------------------------------------
-- core.add_standard_columns (§4): one call per table. Adds the standard columns, the (company_id, id) key, the import
-- key, the standard and audit triggers, RLS and the company policies.
--   p_permission  permission prefix, e.g. 'core.branch' → core.branch.view / .create / .edit / .deactivate
--   p_branch_col  column holding the row's branch for the Branches scope (null: the table has none)
--   p_owner_col   column holding the row's owner for the Own scope
--   p_policies    false for tables with their own policies (core.company, identity tables add extra ones)
create or replace function core.add_standard_columns(
  p_table regclass,
  p_permission text,
  p_extendable boolean default false,
  p_branch_col text default null,
  p_owner_col text default 'created_by',
  p_policies boolean default true
) returns void language plpgsql set search_path = '' as $$
declare
  v_schema text;
  v_name text;
  v_entity text;
begin
  select n.nspname, c.relname into v_schema, v_name
  from pg_class c join pg_namespace n on n.oid = c.relnamespace where c.oid = p_table;
  v_entity := v_schema || '.' || v_name;

  execute format('alter table %s add column if not exists id uuid not null default gen_random_uuid()', p_table);
  if not exists (select 1 from pg_constraint where conrelid = p_table and contype = 'p') then
    execute format('alter table %s add primary key (id)', p_table);
  end if;
  execute format('alter table %s add column if not exists company_id uuid not null references core.company (id) on delete restrict', p_table);
  execute format($f$
    alter table %1$s
      add column if not exists created_at timestamptz not null default now(),
      add column if not exists created_by uuid,
      add column if not exists updated_at timestamptz not null default now(),
      add column if not exists updated_by uuid,
      add column if not exists active boolean not null default true,
      add column if not exists source text not null default 'manual',
      add column if not exists external_id text,
      add column if not exists version integer not null default 1
  $f$, p_table);
  if p_extendable then
    execute format($f$alter table %s add column if not exists custom jsonb not null default '{}'::jsonb$f$, p_table);
  end if;

  if not exists (
    select 1 from pg_constraint where conrelid = p_table and conname = v_name || '_company_id_id_key'
  ) then
    execute format('alter table %s add constraint %I unique (company_id, id)', p_table, v_name || '_company_id_id_key');
  end if;
  execute format(
    'create unique index if not exists %I on %s (company_id, source, external_id) where external_id is not null',
    v_name || '_import_key', p_table);

  execute format('drop trigger if exists standard_columns on %s', p_table);
  execute format('create trigger standard_columns before insert or update on %s for each row execute function core.tg_standard_columns()', p_table);
  execute format('drop trigger if exists audit_change on %s', p_table);
  execute format('create trigger audit_change after insert or update on %s for each row execute function audit.tg_capture_change()', p_table);

  execute format('alter table %s enable row level security', p_table);
  execute format('revoke all on %s from anon, authenticated, public', p_table);
  execute format('grant select, insert, update on %s to authenticated', p_table);
  execute format('grant select, insert, update on %s to service_role', p_table);

  if p_policies then
    execute format('drop policy if exists company_read on %s', p_table);
    execute format($f$
      create policy company_read on %1$s for select to authenticated using (
        company_id = (select core.current_company_id())
        and (select core.has_permission(core.current_company_id(), %2$L))
        and core.scope_allows((select core.scope_for(core.current_company_id(), %3$L)), %4$s, %5$s)
      )$f$, p_table, p_permission || '.view', v_entity,
      coalesce(quote_ident(p_branch_col), 'null::uuid'), coalesce(quote_ident(p_owner_col), 'null::uuid'));
    execute format('drop policy if exists company_insert on %s', p_table);
    execute format($f$
      create policy company_insert on %1$s for insert to authenticated with check (
        (select core.in_command())
        and company_id = (select core.current_company_id())
        and (select core.has_permission(core.current_company_id(), %2$L))
      )$f$, p_table, p_permission || '.create');
    execute format('drop policy if exists company_update on %s', p_table);
    execute format($f$
      create policy company_update on %1$s for update to authenticated
      using (
        (select core.in_command())
        and company_id = (select core.current_company_id())
        and (select core.has_permission(core.current_company_id(), %2$L)
                 or core.has_permission(core.current_company_id(), %3$L))
        and core.scope_allows((select core.scope_for(core.current_company_id(), %4$L)), %5$s, %6$s)
      )
      with check (company_id = (select core.current_company_id()))$f$,
      p_table, p_permission || '.edit', p_permission || '.deactivate', v_entity,
      coalesce(quote_ident(p_branch_col), 'null::uuid'), coalesce(quote_ident(p_owner_col), 'null::uuid'));
  end if;
end;
$$;
comment on function core.add_standard_columns is
  'Applies the standard columns, keys, triggers, RLS and company policies to a company table (data-model-conventions.md §4).';

commit;
