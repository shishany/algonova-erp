-- Phase 05 · consolidation, first slice (design/modules/consolidation.md §3.4-§3.7, §4-§8). Builds on the Group
-- context (20261212100000_group_context.sql): a formal perimeter and group settings, a versioned consolidation
-- ledger with real translation (closing rate for the balance sheet, a new monthly average rate for the income
-- statement), sign-off, and the immutability of a final version.
--
-- Deliberately out of this slice: real intercompany mirroring, matching and elimination (acceptance checks #2,
-- #3, #7 of the spec). Those need a document on both sides of an intercompany transaction, and the receiving
-- side is a purchase document, which only exists once payables (phase 05 item 4) is built. The partner_account
-- and elimination_rule tables are created now as plain configuration so that setup is not blocked later, but no
-- function reads elimination_rule yet, and consol.intercompany_pair is not created in this slice.
begin;

-- A monthly average rate, entered once per month, for translating income and expense lines (§3.4 rule 2).
-- 'month_end' (already seeded) stands in for the closing rate used on assets, liabilities and equity.
insert into core.rate_type (key, name_en, name_ar, max_age_days, requires_exact_date)
values ('average', 'Monthly average rate', 'متوسط السعر الشهري', null, true)
on conflict (key) do nothing;

-- Dated: the reporting currency and which rate types stand for "closing" and "average" (§3.4, §4, §11).
create table consol.group_setting (
  reporting_currency char(3) not null references core.currency (code),
  closing_rate_type text not null references core.rate_type (key),
  average_rate_type text not null references core.rate_type (key),
  translation_reserve_group_account text not null,
  tolerance numeric(19, 2) not null default 0,
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('consol.group_setting', 'consol.perimeter');
alter table consol.group_setting
  add constraint group_setting_no_overlap
  exclude using gist (company_id with =, daterange(valid_from, coalesce(valid_to, 'infinity'), '[]') with &&);

-- The formal perimeter: which companies are in the group, and since when (§3.1, §3.7, rule 5 "perimeter dates
-- decide inclusion"). The parent itself is always included and does not need a row here.
create table consol.perimeter_company (
  member_company_id uuid not null references core.company (id),
  method text not null default 'full' check (method in ('full', 'not_consolidated')),
  ownership_pct numeric(5, 2) not null default 100 check (ownership_pct between 0 and 100),
  valid_from date not null,
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('consol.perimeter_company', 'consol.perimeter');
alter table consol.perimeter_company add constraint perimeter_company_not_self check (member_company_id <> company_id);
alter table consol.perimeter_company
  add constraint perimeter_company_no_overlap
  exclude using gist (
    company_id with =, member_company_id with =,
    daterange(valid_from, coalesce(valid_to, 'infinity'), '[]') with &&
  );

-- Which account in a member company's own chart is the receivable/payable against which other member company
-- (§3.2, §4). Plain codes, not uuids: the account lives in the member's own chart, the row lives on the parent.
create table consol.partner_account (
  member_company_id uuid not null references core.company (id),
  partner_company_id uuid not null references core.company (id),
  receivable_account_code text not null,
  payable_account_code text not null,
  valid_from date not null default date '2000-01-01',
  valid_to date,
  check (member_company_id <> partner_company_id),
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('consol.partner_account', 'consol.partner_account');
create unique index partner_account_pair on consol.partner_account (company_id, member_company_id, partner_company_id)
  where active;

-- Elimination rules: configuration only in this slice (§3.5, §4). No function reads this table yet; it waits
-- for real intercompany pairs, which wait for payables.
create table consol.elimination_rule (
  key text not null,
  kind text not null check (kind in ('intercompany_balance', 'intercompany_margin', 'investment_equity')),
  source_group_accounts text[] not null default '{}',
  target_group_accounts text[] not null default '{}',
  sequence integer not null default 1,
  valid_from date not null default date '2000-01-01',
  valid_to date,
  check (valid_to is null or valid_to >= valid_from)
);
select core.add_standard_columns('consol.elimination_rule', 'consol.elimination_rule');
create unique index elimination_rule_key on consol.elimination_rule (company_id, key);

-- One run of the group, for one period, as a version (§3.6, §5 "final versions are immutable", §10 #6 #7).
create table consol.version (
  period date not null,
  number integer not null check (number >= 1),
  state text not null default 'draft' check (state in ('draft', 'final', 'superseded')),
  rates_snapshot jsonb not null default '{}'::jsonb,
  forced boolean not null default false,
  force_reason text,
  signed_off_by uuid,
  signed_off_at timestamptz,
  check (not forced or force_reason is not null),
  check (state <> 'final' or (signed_off_by is not null and signed_off_at is not null))
);
select core.add_standard_columns('consol.version', 'consol.version');
create unique index version_period_number on consol.version (company_id, period, number);

-- The consolidation ledger: translated company lines, plus the reserve line that absorbs the translation
-- difference (§3.4 rule 1, §10 #5 "the reserve is the only balancing difference").
create table consol.entry (
  version_id uuid not null,
  entry_date date not null,
  member_company_id uuid, -- null for a group-level entry (the translation reserve)
  kind text not null check (kind in ('translated', 'reserve')),
  memo text not null
);
select core.add_standard_columns('consol.entry', 'consol.version');
select core.add_link('consol.entry', 'version_id', 'consol.version');

create table consol.line (
  entry_id uuid not null,
  group_account_code text not null,
  debit numeric(19, 2) not null default 0 check (debit >= 0),
  credit numeric(19, 2) not null default 0 check (credit >= 0),
  source_rate numeric(19, 9),
  source_rate_date date,
  check (debit = 0 or credit = 0)
);
select core.add_standard_columns('consol.line', 'consol.version');
select core.add_link('consol.line', 'entry_id', 'consol.entry');

-- A final version never changes (§5, §10 #6). Only the sign-off function may move draft -> final, and only its
-- own later re-run may move a once-final version to superseded; nothing else may touch a final/superseded row,
-- and entries/lines of a non-draft version are frozen outright.
create or replace function consol.tg_version_immutable() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.state = 'final' and new.state = 'final' then
    if old.* is distinct from new.* then
      raise exception 'A signed-off consolidation version cannot be changed' using errcode = '55000';
    end if;
  elsif old.state = 'final' and new.state <> 'superseded' then
    raise exception 'A signed-off consolidation version can only become superseded by a later run' using errcode = '55000';
  elsif old.state = 'superseded' and old.* is distinct from new.* then
    raise exception 'A superseded consolidation version cannot be changed' using errcode = '55000';
  end if;
  return new;
end;
$$;
drop trigger if exists version_immutable on consol.version;
create trigger version_immutable before update on consol.version for each row execute function consol.tg_version_immutable();

create or replace function consol.tg_entry_frozen() returns trigger language plpgsql set search_path = '' as $$
declare v_state text;
begin
  select state into v_state from consol.version where id = coalesce(new.version_id, old.version_id);
  if v_state is not null and v_state <> 'draft' then
    raise exception 'This consolidation version is no longer a draft' using errcode = '55000';
  end if;
  return coalesce(new, old);
end;
$$;
drop trigger if exists entry_frozen on consol.entry;
create trigger entry_frozen before update or delete on consol.entry for each row execute function consol.tg_entry_frozen();

create or replace function consol.tg_line_frozen() returns trigger language plpgsql set search_path = '' as $$
declare v_state text;
begin
  select v.state into v_state from consol.version v
    join consol.entry e on e.version_id = v.id
   where e.id = coalesce(new.entry_id, old.entry_id);
  if v_state is not null and v_state <> 'draft' then
    raise exception 'This consolidation version is no longer a draft' using errcode = '55000';
  end if;
  return coalesce(new, old);
end;
$$;
drop trigger if exists line_frozen on consol.line;
create trigger line_frozen before update or delete on consol.line for each row execute function consol.tg_line_frozen();

-- Runs the consolidation for one period: translates every perimeter company's trial balance into the reporting
-- currency and books the single reserve line that absorbs the difference. Security definer: a finance manager
-- of the parent is not necessarily a member of every subsidiary, and must still be able to read their ledgers
-- for this purpose (same pattern as consol.group_overview).
create or replace function consol.run(p_parent uuid, p_period date, p_force boolean default false, p_force_reason text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_setting consol.group_setting%rowtype;
  v_period_start date; v_period_end date;
  v_version_id uuid; v_number integer;
  v_company record; v_line record;
  v_rate numeric; v_rdate date; v_rate_type text;
  v_total_debit numeric := 0; v_total_credit numeric := 0;
  v_reserve_entry uuid;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.run.execute') then
    raise exception 'No permission to run the consolidation' using errcode = '42501';
  end if;
  if p_force and p_force_reason is null then
    raise exception 'A forced run needs a reason';
  end if;

  v_period_start := date_trunc('month', p_period)::date;
  v_period_end := (date_trunc('month', p_period) + interval '1 month - 1 day')::date;

  select * into v_setting from consol.group_setting
   where company_id = p_parent and valid_from <= v_period_end and (valid_to is null or valid_to >= v_period_start)
   order by valid_from desc limit 1;
  if not found then
    raise exception 'The group settings for % are not configured for this period', p_parent;
  end if;

  select coalesce(max(number), 0) + 1 into v_number from consol.version where company_id = p_parent and period = v_period_start;
  insert into consol.version (company_id, period, number, forced, force_reason)
  values (p_parent, v_period_start, v_number, p_force, p_force_reason)
  returning id into v_version_id;

  for v_company in
    select p_parent as id from core.company where id = p_parent
    union
    select member_company_id as id from consol.perimeter_company
     where company_id = p_parent and method = 'full'
       and valid_from <= v_period_end and (valid_to is null or valid_to >= v_period_start)
  loop
    declare v_entry_id uuid; v_base char(3);
    begin
      insert into consol.entry (company_id, version_id, entry_date, member_company_id, kind, memo)
      values (p_parent, v_version_id, v_period_end, v_company.id, 'translated', 'Translated trial balance')
      returning id into v_entry_id;
      select c.base_currency into v_base from core.company c where c.id = v_company.id;

      -- Asset, liability and equity accounts carry a cumulative balance to the period end; income and expense
      -- accounts carry only this period's movement (§3.4: closing rate for the balance sheet, average for the
      -- income statement is meaningless unless each side sums the right rows).
      -- Netted to one side per account: a trial balance line is debit XOR credit (the line_check constraint),
      -- and an account touched by several postings can otherwise sum a nonzero amount on both sides.
      for v_line in
        select code as group_account_code, type,
               greatest(sum(debit) - sum(credit), 0) as debit, greatest(sum(credit) - sum(debit), 0) as credit
          from (
          select ga.code, a.type, l.debit, l.credit
            from ledger.line l
            join ledger.entry en on en.id = l.entry_id and en.company_id = v_company.id
            join ledger.account a on a.id = l.account_id and a.company_id = v_company.id
            join ledger.group_account ga on ga.id = a.group_account_id
           where en.company_id = v_company.id and en.status = 'posted' and a.type in ('asset', 'liability', 'equity')
             and en.entry_date <= v_period_end
          union all
          select ga.code, a.type, l.debit, l.credit
            from ledger.line l
            join ledger.entry en on en.id = l.entry_id and en.company_id = v_company.id
            join ledger.account a on a.id = l.account_id and a.company_id = v_company.id
            join ledger.group_account ga on ga.id = a.group_account_id
           where en.company_id = v_company.id and en.status = 'posted' and a.type in ('income', 'expense')
             and en.entry_date between v_period_start and v_period_end
        ) x
        group by code, type
        having sum(debit) <> sum(credit)
      loop
        if v_base = v_setting.reporting_currency then
          v_rate := 1; v_rdate := v_period_end;
        else
          v_rate_type := case when v_line.type in ('income', 'expense') then v_setting.average_rate_type
                               else v_setting.closing_rate_type end;
          select l.rate, l.rate_date into v_rate, v_rdate
            from core.exchange_rate_lookup(p_parent, v_base, v_setting.reporting_currency,
                 case when v_line.type in ('income', 'expense') then v_period_start else v_period_end end,
                 v_rate_type) l;
          if not found or v_rate is null then
            raise exception 'No % rate from % to % for % %', v_rate_type, v_base, v_setting.reporting_currency,
              v_company.id, v_period_end using errcode = 'P0001';
          end if;
        end if;
        insert into consol.line (company_id, entry_id, group_account_code, debit, credit, source_rate, source_rate_date)
        values (p_parent, v_entry_id, v_line.group_account_code, round(v_line.debit * v_rate, 2),
                round(v_line.credit * v_rate, 2), v_rate, v_rdate);
        v_total_debit := v_total_debit + round(v_line.debit * v_rate, 2);
        v_total_credit := v_total_credit + round(v_line.credit * v_rate, 2);
      end loop;
    end;
  end loop;

  insert into consol.entry (company_id, version_id, entry_date, member_company_id, kind, memo)
  values (p_parent, v_version_id, v_period_end, null, 'reserve', 'Translation reserve (the only balancing difference)')
  returning id into v_reserve_entry;
  if v_total_debit > v_total_credit then
    insert into consol.line (company_id, entry_id, group_account_code, credit)
    values (p_parent, v_reserve_entry, v_setting.translation_reserve_group_account, v_total_debit - v_total_credit);
  elsif v_total_credit > v_total_debit then
    insert into consol.line (company_id, entry_id, group_account_code, debit)
    values (p_parent, v_reserve_entry, v_setting.translation_reserve_group_account, v_total_credit - v_total_debit);
  end if;

  insert into audit.command_log (company_id, command, user_id, channel, result) values
    (p_parent, 'consol.run', auth.uid(), 'web', 'done');
  return v_version_id;
end;
$$;
comment on function consol.run is 'Translates every perimeter company''s trial balance for a period and books it as a new draft consolidation version (consolidation.md §3.4, §3.6).';

-- Signs a draft version off as final. Owner-only in practice: the permission is granted per person, the same
-- way as consol.group.view (see the trigger extended below), not through company_administrator.
create or replace function consol.sign_off(p_parent uuid, p_version uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v_period date; v_state text;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.run.signoff') then
    raise exception 'No permission to sign off the consolidation' using errcode = '42501';
  end if;
  select period, state into v_period, v_state from consol.version where id = p_version and company_id = p_parent;
  if not found then raise exception 'Consolidation version not found'; end if;
  if v_state <> 'draft' then raise exception 'Only a draft version can be signed off'; end if;

  update consol.version set state = 'superseded'
   where company_id = p_parent and period = v_period and state = 'final' and id <> p_version;
  update consol.version set state = 'final', signed_off_by = auth.uid(), signed_off_at = now()
   where id = p_version and company_id = p_parent;

  insert into audit.command_log (company_id, command, user_id, channel, result) values
    (p_parent, 'consol.sign_off', auth.uid(), 'web', 'done');
end;
$$;
comment on function consol.sign_off is 'Marks a draft consolidation version final and immutable, superseding any earlier final version of the same period.';

-- Permissions: the four CRUD actions for each new consol object, plus the two bespoke run actions.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('consol', 'perimeter', 'the group perimeter and settings', 'نطاق التوحيد وإعداداته'),
  ('consol', 'partner_account', 'intercompany partner accounts', 'حسابات الأطراف البينية'),
  ('consol', 'elimination_rule', 'elimination rules', 'قواعد الاستبعاد'),
  ('consol', 'version', 'consolidation versions', 'نسخ التوحيد')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar)
on conflict do nothing;
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('consol.run.execute', 'consol', 'run', 'execute', 'Run the consolidation', 'تنفيذ التوحيد'),
  ('consol.run.signoff', 'consol', 'run', 'signoff', 'Sign off or force a consolidation run', 'اعتماد أو فرض تنفيذ التوحيد')
on conflict do nothing;

-- Finance manager (parent): perimeter, mapping, rules, run (§8). Not consol.run.signoff: that one is granted by
-- the owner outside the app, like consol.group.view, enforced by the trigger extended below.
insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.module = 'consol' and p.object <> 'group' and p.key <> 'consol.run.signoff'
on conflict do nothing;

-- A dedicated template for the owner-only sign-off permission, parallel to group_viewer: granted to a person
-- directly, never bundled into company_administrator or finance_manager.
insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('consol_signoff', 'Consolidation sign-off', 'اعتماد التوحيد', 'Signs off or forces a consolidation run.', 'يعتمد أو يفرض تنفيذ التوحيد.')
on conflict (code) do nothing;
insert into core.role_template_permission (template_code, permission_key) values
  ('consol_signoff', 'consol.run.signoff')
on conflict do nothing;

-- The group permission trigger (20261212100000) already refuses a signed-in grant of consol.group.*; extend it
-- to the same owner-only treatment for signing off a consolidation run.
create or replace function core.tg_group_permission_grant() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.permission_key like 'consol.group.%' or new.permission_key = 'consol.run.signoff') and auth.uid() is not null then
    raise exception 'This permission is granted by the owner outside the app, not through a role' using errcode = '42501';
  end if;
  return new;
end;
$$;

commit;
