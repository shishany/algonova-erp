-- Phase 03 · numbering: series, counters, number log, gaps (numbering.md §5). Forward-only.
-- Numbers are issued only by numbering.issue(), a security-definer function that works inside a command's transaction:
-- the counter row is locked, incremented and logged together with the document, so a failure rolls all of it back.
begin;

create schema if not exists numbering;
grant usage on schema numbering to authenticated, service_role;

create table numbering.series (
  key text not null check (key ~ '^[a-z_]+\.[a-z_]+$'),
  document_type text not null,
  name_en text not null,
  name_ar text not null,
  kind text not null check (kind in ('gapless', 'standard', 'external')),
  assign_at text not null default 'create' check (assign_at in ('create', 'final')),
  scope text not null default 'company' check (scope in ('company', 'branch', 'group')),
  selection_rule jsonb,
  is_fallback boolean not null default true,
  counts_as_invoice boolean not null default false,
  order_no integer not null default 100,
  check (kind <> 'gapless' or assign_at = 'final')
);
select core.add_standard_columns('numbering.series', 'numbering.series');
create unique index series_key on numbering.series (company_id, key);

create table numbering.series_version (
  series_id uuid not null,
  valid_from date not null,
  pattern text not null,
  prefix text not null default '',
  reset text not null default 'never' check (reset in ('never', 'yearly', 'monthly', 'hijri_yearly')),
  external_format text,
  first_issued_at timestamptz,
  -- Every pattern holds the counter; a pattern that could repeat after a reset holds the period (§6 rule 5).
  check (pattern ~ '\{seq:[0-9]+\}'),
  check (reset = 'never' or pattern ~ '\{(yyyy|yy|hyyyy)\}'),
  check (reset <> 'monthly' or pattern ~ '\{mm\}')
);
select core.add_standard_columns('numbering.series_version', 'numbering.series');
alter table numbering.series_version
  add constraint series_version_series_fk foreign key (company_id, series_id)
    references numbering.series (company_id, id) on delete restrict;
create unique index series_version_key on numbering.series_version (company_id, series_id, valid_from);

create table numbering.counter (
  series_id uuid not null,
  branch_id uuid,
  period_key text not null,
  last_value bigint not null default 0 check (last_value >= 0),
  last_doc_date date,
  last_issued_at timestamptz
);
select core.add_standard_columns('numbering.counter', 'numbering.counter');
alter table numbering.counter
  add constraint counter_series_fk foreign key (company_id, series_id)
    references numbering.series (company_id, id) on delete restrict,
  add constraint counter_branch_fk foreign key (company_id, branch_id)
    references core.branch (company_id, id) on delete restrict;
create unique index counter_key on numbering.counter (company_id, series_id, coalesce(branch_id, '00000000-0000-0000-0000-000000000000'::uuid), period_key);
create index counter_branch_idx on numbering.counter (company_id, branch_id);

create table numbering.number_log (
  series_id uuid not null,
  series_key text not null,
  counter_id uuid,
  value bigint,
  formatted_number text not null,
  document_type text not null,
  document_id uuid,
  doc_date date not null,
  issued_by uuid,
  issued_at timestamptz not null default clock_timestamp()
);
select core.add_standard_columns('numbering.number_log', 'numbering.number_log');
alter table numbering.number_log
  add constraint number_log_series_fk foreign key (company_id, series_id)
    references numbering.series (company_id, id) on delete restrict,
  add constraint number_log_counter_fk foreign key (company_id, counter_id)
    references numbering.counter (company_id, id) on delete restrict;
create unique index number_log_unique_number on numbering.number_log (company_id, series_key, formatted_number);
create index number_log_counter_idx on numbering.number_log (company_id, counter_id, value);
create index number_log_series_idx on numbering.number_log (company_id, series_id);
create index number_log_document_idx on numbering.number_log (company_id, document_type, document_id);

create or replace function numbering.tg_append_only()
returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception '% is append-only', tg_table_name using errcode = '42501';
end;
$$;
create trigger number_log_append_only before update on numbering.number_log
  for each row execute function numbering.tg_append_only();

create table numbering.gap (
  series_id uuid not null,
  counter_id uuid not null,
  from_value bigint not null,
  to_value bigint not null,
  detected_at timestamptz not null default now(),
  reason text,
  reason_by uuid,
  reason_at timestamptz,
  check (to_value >= from_value)
);
select core.add_standard_columns('numbering.gap', 'numbering.gap');
alter table numbering.gap
  add constraint gap_series_fk foreign key (company_id, series_id)
    references numbering.series (company_id, id) on delete restrict,
  add constraint gap_counter_fk foreign key (company_id, counter_id)
    references numbering.counter (company_id, id) on delete restrict;
create unique index gap_key on numbering.gap (company_id, counter_id, from_value);
create index gap_series_idx on numbering.gap (company_id, series_id);

create table numbering.counter_adjustment (
  counter_id uuid not null,
  old_value bigint not null,
  new_value bigint not null,
  reason text not null check (length(trim(reason)) > 0),
  approved_by uuid,
  check (new_value > old_value)
);
select core.add_standard_columns('numbering.counter_adjustment', 'numbering.counter');
alter table numbering.counter_adjustment
  add constraint counter_adjustment_counter_fk foreign key (company_id, counter_id)
    references numbering.counter (company_id, id) on delete restrict;
create index counter_adjustment_counter_idx on numbering.counter_adjustment (company_id, counter_id);

create table numbering.invoice_counter (
  last_value bigint not null default 0 check (last_value >= 0)
);
select core.add_standard_columns('numbering.invoice_counter', 'numbering.counter');
create unique index invoice_counter_company on numbering.invoice_counter (company_id);

-- Only the functions below write counters, the log and the invoice counter.
revoke insert, update on numbering.counter, numbering.number_log, numbering.invoice_counter from authenticated;

-- ---------------------------------------------------------------------------------------------------------------
-- Formatting (§3): tokens joined with literal text.
create or replace function numbering.format_number(
  p_pattern text, p_prefix text, p_company_code text, p_branch_code text, p_doc_date date, p_hijri_year integer, p_seq bigint
) returns text language plpgsql immutable set search_path = '' as $$
declare
  v_out text := p_pattern;
  v_m text[];
begin
  v_out := replace(v_out, '{prefix}', p_prefix);
  v_out := replace(v_out, '{company}', coalesce(p_company_code, ''));
  v_out := replace(v_out, '{branch}', coalesce(p_branch_code, ''));
  v_out := replace(v_out, '{yyyy}', to_char(p_doc_date, 'YYYY'));
  v_out := replace(v_out, '{yy}', to_char(p_doc_date, 'YY'));
  v_out := replace(v_out, '{mm}', to_char(p_doc_date, 'MM'));
  v_out := replace(v_out, '{hyyyy}', coalesce(p_hijri_year::text, ''));
  v_m := regexp_match(v_out, '\{seq:([0-9]+)\}');
  if v_m is not null then
    v_out := regexp_replace(v_out, '\{seq:[0-9]+\}', lpad(p_seq::text, v_m[1]::int, '0'));
  end if;
  return v_out;
end;
$$;

-- numbering.issue: the one way a number is drawn (§4.1). Runs only inside a command, for the current company.
--   p_series_key   the series chosen by the caller (selection rules run in core/numbering)
--   p_doc_date     the document date in Riyadh time; it decides year, month and the date control
--   p_hijri_year   supplied by the caller for {hyyyy} patterns
--   p_external     the typed number for external series
-- Returns {number, value, counter_id}.
create or replace function numbering.issue(
  p_series_key text, p_branch uuid, p_doc_date date, p_document_type text, p_document_id uuid,
  p_hijri_year integer default null, p_external text default null
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_company uuid := core.current_company_id();
  v_series numbering.series%rowtype;
  v_ver numbering.series_version%rowtype;
  v_counter numbering.counter%rowtype;
  v_period text;
  v_branch uuid;
  v_number text;
  v_company_code text;
  v_branch_code text;
  v_value bigint;
begin
  if v_company is null then
    raise exception 'No current company' using errcode = '42501';
  end if;
  if not core.in_command() then
    raise exception 'Numbers are issued only inside a command' using errcode = '42501';
  end if;
  select * into v_series from numbering.series where company_id = v_company and key = p_series_key and active;
  if not found then
    raise exception 'Unknown series %', p_series_key using errcode = 'P0002';
  end if;
  select * into v_ver from numbering.series_version
    where company_id = v_company and series_id = v_series.id and active and valid_from <= p_doc_date
    order by valid_from desc limit 1;
  if not found then
    raise exception 'Series % has no version valid on %', p_series_key, p_doc_date using errcode = 'P0002';
  end if;

  v_branch := case when v_series.scope = 'branch' then p_branch end;
  if v_series.scope = 'branch' and v_branch is null then
    raise exception 'Series % counts per branch: a branch is needed', p_series_key using errcode = '22023';
  end if;
  select code into v_company_code from core.company where id = v_company;
  select code into v_branch_code from core.branch where company_id = v_company and id = p_branch;

  if v_series.kind = 'external' then
    if p_external is null or (v_ver.external_format is not null and p_external !~ v_ver.external_format) then
      raise exception 'The number % does not match the format of series %', p_external, p_series_key using errcode = '22023';
    end if;
    insert into numbering.number_log (company_id, series_id, series_key, formatted_number, document_type, document_id, doc_date, issued_by)
      values (v_company, v_series.id, v_series.key, p_external, p_document_type, p_document_id, p_doc_date, auth.uid());
    return jsonb_build_object('number', p_external, 'value', null, 'counter_id', null);
  end if;

  v_period := case v_ver.reset
    when 'yearly' then to_char(p_doc_date, 'YYYY')
    when 'monthly' then to_char(p_doc_date, 'YYYY-MM')
    when 'hijri_yearly' then coalesce(p_hijri_year::text, '-')
    else '-' end;

  insert into numbering.counter (company_id, series_id, branch_id, period_key)
    values (v_company, v_series.id, v_branch, v_period)
    on conflict (company_id, series_id, coalesce(branch_id, '00000000-0000-0000-0000-000000000000'::uuid), period_key) do nothing;
  select * into v_counter from numbering.counter
    where company_id = v_company and series_id = v_series.id
      and branch_id is not distinct from v_branch and period_key = v_period
    for update;

  if v_series.kind = 'gapless' and v_counter.last_doc_date is not null and p_doc_date < v_counter.last_doc_date then
    raise exception 'Date control: % is earlier than the last numbered document of series % (%)',
      p_doc_date, p_series_key, v_counter.last_doc_date using errcode = '22023';
  end if;

  v_value := v_counter.last_value + 1;
  v_number := numbering.format_number(v_ver.pattern, v_ver.prefix, v_company_code, v_branch_code, p_doc_date, p_hijri_year, v_value);
  update numbering.counter
    set last_value = v_value, last_doc_date = greatest(coalesce(last_doc_date, p_doc_date), p_doc_date), last_issued_at = now()
    where id = v_counter.id;
  update numbering.series_version set first_issued_at = coalesce(first_issued_at, now()) where id = v_ver.id;
  insert into numbering.number_log (company_id, series_id, series_key, counter_id, value, formatted_number, document_type, document_id, doc_date, issued_by)
    values (v_company, v_series.id, v_series.key, v_counter.id, v_value, v_number, p_document_type, p_document_id, p_doc_date, auth.uid());

  if v_series.counts_as_invoice then
    insert into numbering.invoice_counter (company_id, last_value) values (v_company, 1)
      on conflict (company_id) do update set last_value = numbering.invoice_counter.last_value + 1;
  end if;
  return jsonb_build_object('number', v_number, 'value', v_value, 'counter_id', v_counter.id);
end;
$$;
revoke all on function numbering.issue from public, anon;
grant execute on function numbering.issue to authenticated, service_role;

-- A series version that has issued numbers never changes (§4.4); a change is a new version valid from a later date.
create or replace function numbering.tg_version_frozen()
returns trigger language plpgsql set search_path = '' as $$
begin
  if old.first_issued_at is not null
     and (new.pattern, new.prefix, new.reset, new.valid_from, new.external_format)
         is distinct from (old.pattern, old.prefix, old.reset, old.valid_from, old.external_format) then
    raise exception 'A series version that has issued numbers cannot change; add a version valid from a later date'
      using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger series_version_frozen before update on numbering.series_version
  for each row execute function numbering.tg_version_frozen();

-- Gap detection (§4.3): compares the log with each counter. Never fills a gap. Gapless gaps are incidents.
create or replace function numbering.detect_gaps(p_company uuid)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_found integer := 0;
  r record;
begin
  if p_company is distinct from core.current_company_id() and current_user not in ('postgres', 'service_role') then
    raise exception 'Not allowed' using errcode = '42501';
  end if;
  for r in
    select c.id as counter_id, c.series_id, s.kind, g.from_value, g.to_value
    from numbering.counter c
    join numbering.series s on s.company_id = c.company_id and s.id = c.series_id
    cross join lateral (
      select min(v) as from_value, max(v) as to_value from (
        select v, v - row_number() over (order by v) as grp
        from generate_series(1, c.last_value) v
        where not exists (select 1 from numbering.number_log l
                          where l.company_id = c.company_id and l.counter_id = c.id and l.value = v)
      ) m group by grp
    ) g
    where c.company_id = p_company and g.from_value is not null
  loop
    insert into numbering.gap (company_id, series_id, counter_id, from_value, to_value)
      values (p_company, r.series_id, r.counter_id, r.from_value, r.to_value)
      on conflict (company_id, counter_id, from_value) do nothing;
    if found then
      v_found := v_found + 1;
      perform core.emit_event(p_company, 'numbering.gap.detected', jsonb_build_object('counterId', r.counter_id, 'from', r.from_value, 'to', r.to_value, 'kind', r.kind));
    end if;
  end loop;
  return v_found;
end;
$$;
grant execute on function numbering.detect_gaps to authenticated, service_role;

commit;
