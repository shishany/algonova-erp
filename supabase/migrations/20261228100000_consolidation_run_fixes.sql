begin;

-- Phase 05 part 13: two fixes to the consolidation run (found in part 11). Forward-only and additive: the run is
-- replaced, the entry kinds learn 'carried', and the Group readers of the statements ignore carried lines for movement.
--
-- 1. consol.run counted only entries with status 'posted', so a reversed original was dropped while its reversal still
--    counted. It now counts 'posted' and 'reversed', so an original and its reversal net to zero (as in the company).
-- 2. The run carried only the month's income and expense, so the profit of earlier months landed in the translation
--    reserve. It now also carries the result of every earlier month as income and expense lines of a 'carried' entry,
--    each month at its own average rate, so the reserve holds only genuine rate differences (consolidation.md §3.4).

alter table consol.entry drop constraint if exists entry_kind_check;
alter table consol.entry add constraint entry_kind_check check (kind in ('translated', 'reserve', 'elimination', 'carried'));

create or replace function consol.run(p_parent uuid, p_period date, p_force boolean default false, p_force_reason text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_setting consol.group_setting%rowtype;
  v_period_start date; v_period_end date;
  v_version_id uuid; v_number integer;
  v_company record; v_line record; v_pair record;
  v_rate numeric; v_rdate date; v_rate_type text;
  v_total_debit numeric := 0; v_total_credit numeric := 0;
  v_reserve_entry uuid; v_open integer; v_residual numeric := 0;
  v_entry uuid; v_base_a char(3); v_base_b char(3);
  v_recv_code text; v_pay_code text; v_ra numeric; v_rb numeric; v_out_a numeric; v_out_b numeric;
  v_inc numeric; v_exp numeric; x1 numeric; x2 numeric; x3 numeric; x4 numeric; v_inc_code text; v_exp_code text; v_amt numeric;
  v_inv ar.invoice%rowtype; v_bill ap.bill%rowtype;
  v_carry record; v_carry_entry uuid; v_crate numeric; v_crdate date;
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

  select count(*) into v_open from consol.intercompany_pair
   where company_id = p_parent and active and state = 'open' and period <= v_period_start;
  if v_open > 0 and not p_force then
    raise exception '% unresolved intercompany differences: resolve them or force the run with a reason', v_open using errcode = 'P0001';
  end if;

  select coalesce(max(number), 0) + 1 into v_number from consol.version where company_id = p_parent and period = v_period_start;
  insert into consol.version (company_id, period, number, forced, force_reason, open_pairs)
  values (p_parent, v_period_start, v_number, p_force, p_force_reason, v_open)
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

      for v_line in
        select code as group_account_code, type,
               greatest(sum(debit) - sum(credit), 0) as debit, greatest(sum(credit) - sum(debit), 0) as credit
          from (
          select ga.code, a.type, l.debit, l.credit
            from ledger.line l
            join ledger.entry en on en.id = l.entry_id and en.company_id = v_company.id
            join ledger.account a on a.id = l.account_id and a.company_id = v_company.id
            join ledger.group_account ga on ga.id = a.group_account_id
           where en.company_id = v_company.id and en.status in ('posted', 'reversed') and a.type in ('asset', 'liability', 'equity')
             and en.entry_date <= v_period_end
          union all
          select ga.code, a.type, l.debit, l.credit
            from ledger.line l
            join ledger.entry en on en.id = l.entry_id and en.company_id = v_company.id
            join ledger.account a on a.id = l.account_id and a.company_id = v_company.id
            join ledger.group_account ga on ga.id = a.group_account_id
           where en.company_id = v_company.id and en.status in ('posted', 'reversed') and a.type in ('income', 'expense')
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

      -- The result of the earlier months (year to date and before) is carried as income and expense lines of its own
      -- entry kind, each earlier month translated at that month's average rate, so the group balance sheet shows it as
      -- profit and loss to date and the reserve keeps only the genuine rate difference. The statements read these
      -- lines for balances only (never as the movement of a month).
      v_carry_entry := null;
      for v_carry in
        select date_trunc('month', en.entry_date)::date as m, ga.code as group_account_code,
               greatest(sum(l.debit) - sum(l.credit), 0) as debit, greatest(sum(l.credit) - sum(l.debit), 0) as credit
          from ledger.line l
          join ledger.entry en on en.id = l.entry_id and en.company_id = v_company.id
          join ledger.account a on a.id = l.account_id and a.company_id = v_company.id
          join ledger.group_account ga on ga.id = a.group_account_id
         where en.company_id = v_company.id and en.status in ('posted', 'reversed') and a.type in ('income', 'expense')
           and en.entry_date < v_period_start
         group by date_trunc('month', en.entry_date)::date, ga.code
        having sum(l.debit) <> sum(l.credit)
         order by 1, 2
      loop
        if v_base = v_setting.reporting_currency then
          v_crate := 1; v_crdate := v_carry.m;
        else
          select l.rate, l.rate_date into v_crate, v_crdate
            from core.exchange_rate_lookup(p_parent, v_base, v_setting.reporting_currency, v_carry.m, v_setting.average_rate_type) l;
          if not found or v_crate is null then
            raise exception 'No % rate from % to % for % %', v_setting.average_rate_type, v_base, v_setting.reporting_currency,
              v_company.id, v_carry.m using errcode = 'P0001';
          end if;
        end if;
        if v_carry_entry is null then
          insert into consol.entry (company_id, version_id, entry_date, member_company_id, kind, memo)
          values (p_parent, v_version_id, v_period_end, v_company.id, 'carried', 'Result of earlier months carried')
          returning id into v_carry_entry;
        end if;
        insert into consol.line (company_id, entry_id, group_account_code, debit, credit, source_rate, source_rate_date)
        values (p_parent, v_carry_entry, v_carry.group_account_code, round(v_carry.debit * v_crate, 2),
                round(v_carry.credit * v_crate, 2), v_crate, v_crdate);
        v_total_debit := v_total_debit + round(v_carry.debit * v_crate, 2);
        v_total_credit := v_total_credit + round(v_carry.credit * v_crate, 2);
      end loop;
    end;
  end loop;

  -- Eliminations: one entry per matched or accepted pair, in the consolidation ledger only.
  for v_pair in
    select * from consol.intercompany_pair
     where company_id = p_parent and active and state in ('resolved', 'accepted') and bill_id is not null
       and period <= v_period_start
       and consol.group_parent(seller_company_id) = p_parent and consol.group_parent(buyer_company_id) = p_parent
     order by period, created_at
  loop
    select * into v_inv from ar.invoice where company_id = v_pair.seller_company_id and id = v_pair.invoice_id;
    select * into v_bill from ap.bill where company_id = v_pair.buyer_company_id and id = v_pair.bill_id;
    select c.base_currency into v_base_a from core.company c where c.id = v_pair.seller_company_id;
    select c.base_currency into v_base_b from core.company c where c.id = v_pair.buyer_company_id;

    -- What is still open at the period end, in each company's base currency.
    v_out_a := round((v_inv.total
      - coalesce((select sum(c.total) from ar.invoice c where c.company_id = v_inv.company_id and c.original_invoice_id = v_inv.id and c.kind = 'credit_note' and c.status <> 'cancelled' and c.issue_date <= v_period_end), 0)
      - coalesce((select sum(a.amount) from ar.allocation a where a.company_id = v_inv.company_id and a.invoice_id = v_inv.id and a.active and a.allocated_on <= v_period_end), 0)
      ) * v_inv.rate_to_base, 4);
    v_out_b := round((v_bill.total
      - coalesce((select sum(c.total) from ap.bill c where c.company_id = v_bill.company_id and c.original_bill_id = v_bill.id and c.kind = 'credit_note' and c.status <> 'cancelled' and c.invoice_date <= v_period_end), 0)
      - coalesce((select sum(a.amount) from ap.allocation a where a.company_id = v_bill.company_id and a.bill_id = v_bill.id and a.active and a.allocated_on <= v_period_end), 0)
      ) * v_bill.rate_to_base, 4);
    if v_inv.issue_date > v_period_end then v_out_a := 0; end if;
    if v_bill.invoice_date > v_period_end then v_out_b := 0; end if;

    -- This month's income and cost on each side (only the month's movement is translated for the income statement).
    v_inc := 0; v_exp := 0; v_inc_code := null; v_exp_code := null;
    if v_inv.issue_date between v_period_start and v_period_end then
      select coalesce(sum(l.credit - l.debit), 0), min(ga.code) into v_inc, v_inc_code
        from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
        join ledger.group_account ga on ga.id = a.group_account_id
       where l.company_id = v_inv.company_id and l.entry_id = v_inv.entry_id and a.type = 'income';
    end if;
    if v_bill.invoice_date between v_period_start and v_period_end then
      select coalesce(sum(l.debit - l.credit), 0), min(ga.code) into v_exp, v_exp_code
        from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
        join ledger.group_account ga on ga.id = a.group_account_id
       where l.company_id = v_bill.company_id and l.entry_id = v_bill.entry_id and a.type = 'expense';
    end if;

    select ga.code into v_recv_code from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
      join ledger.group_account ga on ga.id = a.group_account_id
     where l.company_id = v_inv.company_id and l.entry_id = v_inv.entry_id and l.party_id = v_inv.customer_id and l.debit > 0 limit 1;
    select ga.code into v_pay_code from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
      join ledger.group_account ga on ga.id = a.group_account_id
     where l.company_id = v_bill.company_id and l.entry_id = v_bill.entry_id and l.party_id = v_bill.supplier_id and l.credit > 0 limit 1;

    if (v_out_a <> 0 and v_recv_code is null) or (v_out_b <> 0 and v_pay_code is null)
       or (v_inc <> 0 and v_inc_code is null) or (v_exp <> 0 and v_exp_code is null) then
      raise exception 'Intercompany pair %: an account is not mapped to a group account', v_pair.mirror_key using errcode = 'P0001';
    end if;
    if v_out_a = 0 and v_out_b = 0 and v_inc = 0 and v_exp = 0 then continue; end if;
    x1 := 0; x2 := 0; x3 := 0; x4 := 0;

    insert into consol.entry (company_id, version_id, entry_date, member_company_id, kind, memo, pair_id)
    values (p_parent, v_version_id, v_period_end, null, 'elimination', 'Intercompany elimination ' || v_pair.mirror_key, v_pair.id)
    returning id into v_entry;

    -- Receivable (seller) and payable (buyer) at the closing rate, each in its own company's currency.
    if v_out_a <> 0 then
      select t.rate, t.rate_date into v_ra, v_rdate from consol.translation_rate(p_parent, v_pair.seller_company_id, v_base_a, v_setting.reporting_currency, v_period_end, v_setting.closing_rate_type) t;
      v_amt := round(v_out_a * v_ra, 2);
      insert into consol.line (company_id, entry_id, group_account_code, credit, source_rate, source_rate_date) values (p_parent, v_entry, v_recv_code, v_amt, v_ra, v_rdate);
      v_total_credit := v_total_credit + v_amt;
      x1 := v_amt;
    end if;
    if v_out_b <> 0 then
      select t.rate, t.rate_date into v_rb, v_rdate from consol.translation_rate(p_parent, v_pair.buyer_company_id, v_base_b, v_setting.reporting_currency, v_period_end, v_setting.closing_rate_type) t;
      v_amt := round(v_out_b * v_rb, 2);
      insert into consol.line (company_id, entry_id, group_account_code, debit, source_rate, source_rate_date) values (p_parent, v_entry, v_pay_code, v_amt, v_rb, v_rdate);
      v_total_debit := v_total_debit + v_amt;
      x2 := v_amt;
    end if;
    -- Income and cost of the month at the average rate.
    if v_inc <> 0 then
      select t.rate, t.rate_date into v_ra, v_rdate from consol.translation_rate(p_parent, v_pair.seller_company_id, v_base_a, v_setting.reporting_currency, v_period_start, v_setting.average_rate_type) t;
      v_amt := round(v_inc * v_ra, 2);
      insert into consol.line (company_id, entry_id, group_account_code, debit, source_rate, source_rate_date) values (p_parent, v_entry, v_inc_code, v_amt, v_ra, v_rdate);
      v_total_debit := v_total_debit + v_amt;
      x3 := v_amt;
    end if;
    if v_exp <> 0 then
      select t.rate, t.rate_date into v_rb, v_rdate from consol.translation_rate(p_parent, v_pair.buyer_company_id, v_base_b, v_setting.reporting_currency, v_period_start, v_setting.average_rate_type) t;
      v_amt := round(v_exp * v_rb, 2);
      insert into consol.line (company_id, entry_id, group_account_code, credit, source_rate, source_rate_date) values (p_parent, v_entry, v_exp_code, v_amt, v_rb, v_rdate);
      v_total_credit := v_total_credit + v_amt;
      x4 := v_amt;
    end if;
    v_residual := v_residual + abs(x1 - x2) + abs(x3 - x4);
  end loop;

  -- The residual of the eliminations: what each pair's two sides left over, in the reporting currency.
  update consol.version set intercompany_residual = v_residual where id = v_version_id;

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
comment on function consol.run is 'Translates every perimeter company''s trial balance for a period (counting posted and reversed entries), carries the result of earlier months, eliminates matched intercompany pairs, and books it as a new draft consolidation version (consolidation.md §3.4, §3.5, §3.6).';

create or replace function statements.group_map(p_parent uuid, p_from date, p_to date, p_basis text) returns jsonb
language sql stable security definer set search_path = '' as $$
  with vs as (
    select version_id from statements.group_versions(p_parent, p_from, p_to) gv
     where p_basis = 'movement' or gv.period = date_trunc('month', p_to)::date)
  select coalesce(jsonb_object_agg(x.code, jsonb_build_object('net', x.net::text, 'type', x.type)), '{}'::jsonb)
    from (
      select l.group_account_code as code, coalesce(max(ga.type), 'unknown') as type, sum(l.debit - l.credit) as net
        from consol.line l
        join consol.entry e on e.id = l.entry_id and e.company_id = l.company_id
        left join ledger.group_account ga on ga.company_id = p_parent and ga.code = l.group_account_code
       where l.company_id = p_parent and e.version_id in (select version_id from vs)
         and (p_basis = 'balance' or e.kind <> 'carried')
         and (p_basis = 'balance' or coalesce(ga.type, 'unknown') in ('income', 'expense'))
       group by l.group_account_code
      having sum(l.debit - l.credit) <> 0) x
$$;

create or replace function statements.group_breakdown(p_parent uuid, p_definition uuid, p_row_key text, p_from date, p_to date)
returns table (member_company_id uuid, group_account_code text, amount numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_row statements.def_row%rowtype; v_def statements.definition%rowtype; v_basis text;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.group.view') then
    raise exception 'No access to the Group context' using errcode = '42501';
  end if;
  select * into v_def from statements.definition where company_id = p_parent and id = p_definition;
  select * into v_row from statements.def_row where company_id = p_parent and definition_id = p_definition and row_key = p_row_key and active;
  if v_row.id is null or v_row.kind <> 'accounts' then raise exception 'Only a row of accounts can be broken down'; end if;
  v_basis := coalesce(v_row.basis, case when v_def.kind = 'balance_sheet' then 'balance' else 'movement' end);
  return query
  select e.member_company_id, l.group_account_code, sum(l.debit - l.credit) * v_row.sign
    from consol.line l
    join consol.entry e on e.id = l.entry_id and e.company_id = l.company_id
    left join ledger.group_account ga on ga.company_id = p_parent and ga.code = l.group_account_code
   where l.company_id = p_parent
     and e.version_id in (select gv.version_id from statements.group_versions(p_parent, p_from, p_to) gv
                           where v_basis = 'movement' or gv.period = date_trunc('month', p_to)::date)
     and (v_basis = 'balance' or (coalesce(ga.type, 'unknown') in ('income', 'expense') and e.kind <> 'carried'))
     and exists (select 1 from unnest(v_row.group_accounts) pat where l.group_account_code like pat)
   group by e.member_company_id, l.group_account_code
  having sum(l.debit - l.credit) <> 0
   order by 2, 1;
end $$;

commit;
