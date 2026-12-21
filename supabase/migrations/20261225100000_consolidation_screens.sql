-- Phase 05 · consolidation part 9: read functions for the consolidation screens, and the Group overview net of
-- matched intercompany (design/modules/consolidation.md §3.6 "Management view: eliminations — matched pairs only;
-- unmatched differences shown"). Forward-only and additive: two new functions and one replaced function. No table
-- changes, so the RLS of part 8 still covers everything these functions read.
begin;

-- The group's reconciliation worklist for the parent: every pair with both sides as amounts, never as documents
-- (§8: a group user sees amounts per company, not documents).
create or replace function consol.group_pairs(p_parent uuid)
returns table (pair_id uuid, seller_company_id uuid, seller_code text, seller_name_en text, seller_name_ar text,
               buyer_company_id uuid, buyer_code text, buyer_name_en text, buyer_name_ar text, period date,
               currency_a char(3), total_a numeric, currency_b char(3), total_b numeric,
               difference numeric, cause text, state text, reason text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.intercompany.view') then
    raise exception 'No permission to see intercompany transactions' using errcode = '42501';
  end if;
  return query
  select p.id, p.seller_company_id, s.code, s.name_en, s.name_ar, p.buyer_company_id, b.code, b.name_en, b.name_ar,
         p.period, p.currency_a, p.total_a, p.currency_b, p.total_b, p.difference, p.cause, p.state, p.reason
    from consol.intercompany_pair p
    join core.company s on s.id = p.seller_company_id
    join core.company b on b.id = p.buyer_company_id
   where p.company_id = p_parent and p.active
   order by (p.state = 'open') desc, p.period desc, p.created_at desc;
end $$;
revoke all on function consol.group_pairs(uuid) from public;
grant execute on function consol.group_pairs(uuid) to authenticated, service_role;

-- What the matched pairs take out of one company's live figures (this month's income or cost, and what is still
-- owed on the invoice), in that company's base currency. Open pairs are not eliminated: they are shown instead.
create or replace function consol.matched_intercompany(p_parent uuid, p_company uuid, p_month date)
returns table (owed numeric, overdue numeric, revenue numeric, cost numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_today date := (now() at time zone 'Asia/Riyadh')::date;
begin
  return query
  select coalesce(sum(o.outstanding * i.rate_to_base) filter (where p.seller_company_id = p_company and o.outstanding > 0), 0),
         coalesce(sum(o.outstanding * i.rate_to_base) filter (where p.seller_company_id = p_company and o.outstanding > 0 and o.due_date < v_today), 0),
         coalesce(sum((select sum(l.credit - l.debit) from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
                        where l.company_id = i.company_id and l.entry_id = i.entry_id and a.type = 'income'))
                  filter (where p.seller_company_id = p_company and date_trunc('month', i.issue_date) = p_month), 0),
         coalesce(sum((select sum(l.debit - l.credit) from ledger.line l join ledger.account a on a.id = l.account_id and a.company_id = l.company_id
                        where l.company_id = bl.company_id and l.entry_id = bl.entry_id and a.type = 'expense'))
                  filter (where p.buyer_company_id = p_company and date_trunc('month', bl.invoice_date) = p_month), 0)
    from consol.intercompany_pair p
    left join ar.invoice i on i.company_id = p.seller_company_id and i.id = p.invoice_id
    left join ar.invoice_open o on o.company_id = i.company_id and o.invoice_id = i.id
    left join ap.bill bl on bl.company_id = p.buyer_company_id and bl.id = p.bill_id
   where p.company_id = p_parent and p.active and p.state in ('resolved', 'accepted') and p.bill_id is not null
     and p_company in (p.seller_company_id, p.buyer_company_id);
end $$;
revoke all on function consol.matched_intercompany(uuid, uuid, date) from public;

-- The Group overview is now net of matched intercompany (what the management view eliminates, §3.6). The gross
-- figures stay in the result so the page can show how much was removed. The return type gains columns, so the
-- function is dropped and created again.
drop function if exists consol.group_overview(uuid);
create function consol.group_overview(p_parent uuid)
returns table (
  member_id uuid, code text, name_en text, name_ar text, base_currency char(3), reporting_currency char(3),
  rate numeric, rate_date date, provisional boolean,
  owed numeric, overdue numeric, overdue_count integer, revenue numeric, cost numeric,
  owed_reporting numeric, overdue_reporting numeric, revenue_reporting numeric, cost_reporting numeric,
  intercompany_unresolved integer,
  eliminated_revenue_reporting numeric, eliminated_cost_reporting numeric, eliminated_owed_reporting numeric)
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_today date := (now() at time zone 'Asia/Riyadh')::date;
  v_month date := date_trunc('month', (now() at time zone 'Asia/Riyadh')::date)::date;
  v_rep char(3);
  r record; v_rate numeric; v_rdate date;
  v_owed numeric; v_over numeric; v_n integer; v_rev numeric; v_cost numeric; v_unres integer;
  m record;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.group.view') then
    raise exception 'No access to the Group context' using errcode = '42501';
  end if;
  select c.base_currency into v_rep from core.company c where c.id = p_parent;
  if v_rep is null then raise exception 'Unknown group' using errcode = '42501'; end if;
  insert into audit.command_log (company_id, command, user_id, channel, result)
    values (p_parent, 'consol.group.view', auth.uid(), 'web', 'done');
  select count(*)::integer into v_unres from consol.intercompany_pair where company_id = p_parent and active and state = 'open';
  for r in
    with recursive tree as (
      select c.id from core.company c where c.id = p_parent
      union all select k.id from core.company k join tree t on k.parent_company_id = t.id)
    select c.id, c.code as ccode, c.name_en as nen, c.name_ar as nar, c.base_currency as bc
      from core.company c join tree t on t.id = c.id order by c.code
  loop
    v_rate := null; v_rdate := null;
    if r.bc = v_rep then v_rate := 1; v_rdate := v_today;
    else
      begin
        select l.rate, l.rate_date into v_rate, v_rdate from core.exchange_rate_lookup(p_parent, r.bc, v_rep, v_today, 'daily') l;
      exception when others then v_rate := null; v_rdate := null;
      end;
    end if;
    select coalesce(sum(o.outstanding * i.rate_to_base), 0),
           coalesce(sum(o.outstanding * i.rate_to_base) filter (where o.due_date < v_today), 0),
           (count(*) filter (where o.due_date < v_today))::integer
      into v_owed, v_over, v_n
      from ar.invoice_open o join ar.invoice i on i.company_id = o.company_id and i.id = o.invoice_id
     where o.company_id = r.id and o.outstanding > 0;
    select coalesce(sum(l.credit - l.debit) filter (where a.type = 'income'), 0),
           coalesce(sum(l.debit - l.credit) filter (where a.type = 'expense'), 0)
      into v_rev, v_cost
      from ledger.line l
      join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
      join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
     where l.company_id = r.id and date_trunc('month', e.entry_date) = date_trunc('month', v_today);
    select * into m from consol.matched_intercompany(p_parent, r.id, v_month);
    member_id := r.id; code := r.ccode; name_en := r.nen; name_ar := r.nar; base_currency := r.bc;
    reporting_currency := v_rep; rate := v_rate; rate_date := v_rdate;
    intercompany_unresolved := v_unres;
    provisional := v_rate is null or v_unres > 0;
    -- Gross company figures, then net of the matched pairs.
    owed := v_owed; overdue := v_over; overdue_count := v_n; revenue := v_rev; cost := v_cost;
    owed_reporting := round((v_owed - m.owed) * v_rate, 4);
    overdue_reporting := round((v_over - m.overdue) * v_rate, 4);
    revenue_reporting := round((v_rev - m.revenue) * v_rate, 4);
    cost_reporting := round((v_cost - m.cost) * v_rate, 4);
    eliminated_owed_reporting := round(m.owed * v_rate, 4);
    eliminated_revenue_reporting := round(m.revenue * v_rate, 4);
    eliminated_cost_reporting := round(m.cost * v_rate, 4);
    return next;
  end loop;
end $$;
revoke all on function consol.group_overview(uuid) from public;
grant execute on function consol.group_overview(uuid) to authenticated, service_role;

-- The companies of the group a company belongs to, by name: what the worklist and the partner setup need to label
-- the other side. Names and codes only, and only to a person who may see intercompany transactions.
create or replace function consol.group_companies(p_company uuid)
returns table (id uuid, code text, name_en text, name_ar text, base_currency char(3), is_parent boolean)
language plpgsql stable security definer set search_path = '' as $$
declare v_parent uuid;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'consol.intercompany.view') then
    raise exception 'No permission to see intercompany transactions' using errcode = '42501';
  end if;
  v_parent := consol.group_parent(p_company);
  if v_parent is null then return; end if;
  return query
  select c.id, c.code, c.name_en, c.name_ar, c.base_currency, c.id = v_parent
    from core.company c
   where c.id = v_parent or exists (
           select 1 from consol.perimeter_company m
            where m.company_id = v_parent and m.member_company_id = c.id and m.active and m.method = 'full')
   order by c.code;
end $$;
revoke all on function consol.group_companies(uuid) from public;
grant execute on function consol.group_companies(uuid) to authenticated, service_role;

commit;
