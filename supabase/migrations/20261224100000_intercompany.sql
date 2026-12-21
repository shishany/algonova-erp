-- Phase 05 · consolidation part 8: real intercompany mirroring, matching and elimination
-- (design/modules/consolidation.md §3.2, §3.3, §3.5, §10 #3 and #7). Builds on payables (ap.bill) and the first
-- consolidation slice. Forward-only and additive; the one function it replaces (consol.run) and the one view-like
-- function (consol.group_overview) keep their signatures' meaning and only gain behaviour or an extra column.
--
-- Shape: a company never writes another company's tables. The seller's command issues its own invoice and
-- *offers* a mirror (consol.intercompany_pair, owned by the group's parent). The buyer's own command later
-- *accepts* the offer by entering its own bill. Matching compares the two documents; the consolidation run
-- eliminates matched pairs in the consolidation ledger only.
begin;

-- Which party in a member's books stands for another group company (§3.2 step 1: "a document to a group company
-- is flagged intercompany automatically when the party is a group company").
create table consol.partner_party (
  member_company_id uuid not null references core.company (id),
  partner_company_id uuid not null references core.company (id),
  party_id uuid not null, -- a party of member_company_id (checked by consol.register_partner_party)
  check (member_company_id <> partner_company_id)
);
select core.add_standard_columns('consol.partner_party', 'consol.partner_account');
create unique index partner_party_pair on consol.partner_party (company_id, member_company_id, partner_company_id) where active;
create unique index partner_party_party on consol.partner_party (member_company_id, party_id) where active;

-- Reconciliation read model plus resolutions (§4). One row per mirrored transaction. The parent owns it; a member
-- reaches its own side only through the functions below.
create table consol.intercompany_pair (
  mirror_key uuid not null default gen_random_uuid(),
  seller_company_id uuid not null references core.company (id),
  invoice_id uuid not null,
  buyer_company_id uuid not null references core.company (id),
  bill_id uuid,
  period date not null, -- first day of the month of the invoice
  currency_a char(3) not null references core.currency (code),
  net_a numeric(19, 4) not null,
  total_a numeric(19, 4) not null,
  currency_b char(3) references core.currency (code),
  total_b numeric(19, 4),
  memo text,
  offered_lines jsonb not null default '[]'::jsonb, -- what the buyer sees until it accepts: description and net per line
  difference numeric(19, 4) not null default 0, -- seller total less the buyer total in the seller's currency
  cause text not null default 'missing_side' check (cause in ('none', 'timing', 'rate', 'missing_side', 'amount')),
  state text not null default 'open' check (state in ('open', 'resolved', 'accepted')),
  reason text,
  resolved_by uuid,
  resolved_at timestamptz,
  check (seller_company_id <> buyer_company_id),
  check (state <> 'accepted' or (reason is not null and length(reason) >= 3)),
  check ((bill_id is null) = (total_b is null))
);
select core.add_standard_columns('consol.intercompany_pair', 'consol.intercompany');
create unique index intercompany_pair_key on consol.intercompany_pair (company_id, mirror_key);
create unique index intercompany_pair_invoice on consol.intercompany_pair (seller_company_id, invoice_id) where active;
create unique index intercompany_pair_bill on consol.intercompany_pair (buyer_company_id, bill_id) where bill_id is not null and active;
create index intercompany_pair_state on consol.intercompany_pair (company_id, state, period);

-- The consolidation ledger learns eliminations (§3.5) and the version records what is left over (§5 rule 4).
alter table consol.entry drop constraint if exists entry_kind_check;
alter table consol.entry add constraint entry_kind_check check (kind in ('translated', 'reserve', 'elimination'));
alter table consol.entry add column pair_id uuid;
alter table consol.version add column intercompany_residual numeric(19, 2) not null default 0;
alter table consol.version add column open_pairs integer not null default 0;

-- Permissions.
insert into core.permission (key, module, object, action, name_en, name_ar)
select 'consol.intercompany.' || a.action, 'consol', 'intercompany', a.action, a.name_en || ' intercompany transactions', a.name_ar || ' المعاملات بين الشركات'
from (values ('view', 'View', 'عرض'), ('create', 'Offer a mirror of', 'عرض نسخة مقابلة من'), ('edit', 'Accept the mirror of', 'قبول النسخة المقابلة من'), ('deactivate', 'Deactivate', 'إيقاف')) as a (action, name_en, name_ar)
on conflict do nothing;
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('consol.intercompany.reconcile', 'consol', 'intercompany', 'reconcile', 'Reconcile intercompany differences', 'تسوية فروقات المعاملات بين الشركات')
on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from core.permission p cross join (values ('company_administrator'), ('finance_manager')) as t (code)
   where p.key like 'consol.intercompany.%'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission where key like 'consol.intercompany.%' and action in ('view', 'create', 'edit', 'reconcile')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where key = 'consol.intercompany.view'
  on conflict do nothing;

-- The parent of the group a company belongs to: itself when it has group settings, else the parent whose perimeter
-- lists it. Null when the company is in no group.
create or replace function consol.group_parent(p_company uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select s.company_id from consol.group_setting s where s.company_id = p_company and s.active limit 1),
    (select m.company_id from consol.perimeter_company m where m.member_company_id = p_company and m.active and m.method = 'full'
      order by m.valid_from desc limit 1))
$$;
revoke all on function consol.group_parent(uuid) from public;
grant execute on function consol.group_parent(uuid) to authenticated, service_role;

-- Setup (finance manager of the parent): which party in a member's books stands for which other member.
create or replace function consol.register_partner_party(p_parent uuid, p_member uuid, p_partner uuid, p_party uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.partner_account.create') then
    raise exception 'No permission to set up intercompany partners' using errcode = '42501';
  end if;
  if consol.group_parent(p_member) is distinct from p_parent or consol.group_parent(p_partner) is distinct from p_parent then
    raise exception 'Both companies must belong to this group' using errcode = 'P0001';
  end if;
  if not exists (select 1 from masterdata.party where company_id = p_member and id = p_party and active) then
    raise exception 'The party does not belong to the member company' using errcode = 'P0001';
  end if;
  insert into consol.partner_party (company_id, member_company_id, partner_company_id, party_id)
  values (p_parent, p_member, p_partner, p_party) returning id into v_id;
  return v_id;
end $$;
revoke all on function consol.register_partner_party(uuid, uuid, uuid, uuid) from public;
grant execute on function consol.register_partner_party(uuid, uuid, uuid, uuid) to authenticated, service_role;

-- The party a member uses for another group company; null when the party is an ordinary customer or supplier.
create or replace function consol.partner_of(p_member uuid, p_party uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select partner_company_id from consol.partner_party where member_company_id = p_member and party_id = p_party and active
$$;
revoke all on function consol.partner_of(uuid, uuid) from public;
grant execute on function consol.partner_of(uuid, uuid) to authenticated, service_role;

create or replace function consol.partner_party_for(p_member uuid, p_partner uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select party_id from consol.partner_party where member_company_id = p_member and partner_company_id = p_partner and active
$$;
revoke all on function consol.partner_party_for(uuid, uuid) from public;
grant execute on function consol.partner_party_for(uuid, uuid) to authenticated, service_role;

-- Compares the two sides of one pair and records the difference and its cause (§3.3 step 1). Internal: callers
-- check their own permission first. The currency conversion is made in the acting company's name.
create or replace function consol.pair_match(p_pair uuid, p_acting uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare
  p consol.intercompany_pair%rowtype;
  v_setting consol.group_setting%rowtype;
  v_bill_date date; v_conv numeric; v_rate numeric; v_diff numeric; v_tol numeric := 0; v_cause text; v_state text;
begin
  select * into p from consol.intercompany_pair where id = p_pair;
  if p.bill_id is null then
    update consol.intercompany_pair set difference = total_a, cause = 'missing_side', state = 'open' where id = p_pair;
    return 'open';
  end if;
  select invoice_date into v_bill_date from ap.bill where company_id = p.buyer_company_id and id = p.bill_id;
  if p.currency_a = p.currency_b then v_conv := p.total_b;
  else
    select l.rate into v_rate from core.exchange_rate_lookup(p_acting, p.currency_b, p.currency_a, (select issue_date from ar.invoice where company_id = p.seller_company_id and id = p.invoice_id), 'daily') l;
    if v_rate is null then raise exception 'No % to % rate to compare the two sides', p.currency_b, p.currency_a; end if;
    v_conv := round(p.total_b * v_rate, 4);
  end if;
  v_diff := round(p.total_a - v_conv, 4);
  select * into v_setting from consol.group_setting where company_id = p.company_id and active
    and valid_from <= p.period + 31 and (valid_to is null or valid_to >= p.period) order by valid_from desc limit 1;
  if found and v_setting.tolerance > 0 then
    if v_setting.reporting_currency = p.currency_a then v_tol := v_setting.tolerance;
    else
      select l.rate into v_rate from core.exchange_rate_lookup(p_acting, v_setting.reporting_currency, p.currency_a, p.period, 'daily') l;
      v_tol := coalesce(round(v_setting.tolerance * v_rate, 4), 0);
    end if;
  end if;
  if abs(v_diff) > v_tol then
    v_cause := case when p.currency_a <> p.currency_b then 'rate' else 'amount' end;
    v_state := case when p.state = 'accepted' then 'accepted' else 'open' end;
  else
    v_cause := case when date_trunc('month', v_bill_date)::date <> p.period then 'timing' else 'none' end;
    v_state := 'resolved';
    v_diff := 0;
  end if;
  update consol.intercompany_pair set difference = v_diff, cause = v_cause, state = v_state,
         reason = case when v_state = 'accepted' then reason else null end where id = p_pair;
  return v_state;
end $$;
revoke all on function consol.pair_match(uuid, uuid) from public;

-- The seller offers the mirror of an invoice it has just issued to a group company (§3.2 step 2).
create or replace function consol.mirror_offer(p_seller uuid, p_invoice uuid, p_buyer uuid, p_lines jsonb, p_memo text default null) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_parent uuid; v_inv ar.invoice%rowtype; v_id uuid; v_party uuid;
begin
  if auth.uid() is not null and not core.has_permission(p_seller, 'consol.intercompany.create') then
    raise exception 'No permission to offer an intercompany mirror' using errcode = '42501';
  end if;
  v_parent := consol.group_parent(p_seller);
  if v_parent is null or consol.group_parent(p_buyer) is distinct from v_parent or p_seller = p_buyer then
    raise exception 'The two companies are not in the same group' using errcode = 'P0001';
  end if;
  select * into v_inv from ar.invoice where company_id = p_seller and id = p_invoice and kind = 'invoice' and status <> 'cancelled';
  if not found then raise exception 'Invoice not found' using errcode = 'P0001'; end if;
  v_party := consol.partner_party_for(p_seller, p_buyer);
  if v_party is null or v_inv.customer_id <> v_party then
    raise exception 'The invoice is not addressed to the partner party of that company' using errcode = 'P0001';
  end if;
  insert into consol.intercompany_pair (company_id, seller_company_id, invoice_id, buyer_company_id, period, currency_a, net_a, total_a, memo, offered_lines)
  values (v_parent, p_seller, p_invoice, p_buyer, date_trunc('month', v_inv.issue_date)::date, v_inv.currency, v_inv.net, v_inv.total, p_memo, coalesce(p_lines, '[]'::jsonb))
  returning id into v_id;
  perform consol.pair_match(v_id, p_seller);
  insert into audit.command_log (company_id, command, user_id, channel, result) values (p_seller, 'consol.mirror_offer', auth.uid(), 'web', 'done');
  return v_id;
end $$;
revoke all on function consol.mirror_offer(uuid, uuid, uuid, jsonb, text) from public;
grant execute on function consol.mirror_offer(uuid, uuid, uuid, jsonb, text) to authenticated, service_role;

-- The buyer links the bill it entered for an offered mirror (§3.2 step 2: "awaiting acceptance").
create or replace function consol.mirror_accept(p_buyer uuid, p_pair uuid, p_bill uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare p consol.intercompany_pair%rowtype; v_bill ap.bill%rowtype;
begin
  if auth.uid() is not null and not core.has_permission(p_buyer, 'consol.intercompany.edit') then
    raise exception 'No permission to accept an intercompany mirror' using errcode = '42501';
  end if;
  select * into p from consol.intercompany_pair where id = p_pair and buyer_company_id = p_buyer and active;
  if not found then raise exception 'Intercompany offer not found' using errcode = 'P0001'; end if;
  if p.bill_id is not null then raise exception 'This offer has already been accepted' using errcode = 'P0001'; end if;
  select * into v_bill from ap.bill where company_id = p_buyer and id = p_bill and kind = 'bill' and status <> 'cancelled';
  if not found then raise exception 'Bill not found' using errcode = 'P0001'; end if;
  if consol.partner_of(p_buyer, v_bill.supplier_id) is distinct from p.seller_company_id then
    raise exception 'The bill is not from the offering company' using errcode = 'P0001';
  end if;
  update consol.intercompany_pair set bill_id = p_bill, currency_b = v_bill.currency, total_b = v_bill.total where id = p_pair;
  insert into audit.command_log (company_id, command, user_id, channel, result) values (p_buyer, 'consol.mirror_accept', auth.uid(), 'web', 'done');
  return consol.pair_match(p_pair, p_buyer);
end $$;
revoke all on function consol.mirror_accept(uuid, uuid, uuid) from public;
grant execute on function consol.mirror_accept(uuid, uuid, uuid) to authenticated, service_role;

-- Marks an open difference as accepted, with a reason (§3.3 step 2). Needs the right in either company of the pair.
create or replace function consol.pair_accept_difference(p_company uuid, p_pair uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare p consol.intercompany_pair%rowtype;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'consol.intercompany.reconcile') then
    raise exception 'No permission to reconcile intercompany differences' using errcode = '42501';
  end if;
  if p_reason is null or length(trim(p_reason)) < 3 then raise exception 'An accepted difference needs a reason' using errcode = 'P0001'; end if;
  select * into p from consol.intercompany_pair where id = p_pair and active and p_company in (seller_company_id, buyer_company_id);
  if not found then raise exception 'Intercompany pair not found' using errcode = 'P0001'; end if;
  if p.state <> 'open' then raise exception 'Only an open difference can be accepted' using errcode = 'P0001'; end if;
  if p.bill_id is null then raise exception 'A pair whose other side is missing cannot be accepted: the mirror is still to be entered' using errcode = 'P0001'; end if;
  update consol.intercompany_pair set state = 'accepted', reason = trim(p_reason), resolved_by = auth.uid(), resolved_at = now() where id = p_pair;
  insert into audit.command_log (company_id, command, user_id, channel, result) values (p_company, 'consol.pair_accept_difference', auth.uid(), 'web', 'done');
end $$;
revoke all on function consol.pair_accept_difference(uuid, uuid, text) from public;
grant execute on function consol.pair_accept_difference(uuid, uuid, text) to authenticated, service_role;

-- After a correction in either company (a reversal-based fix, §3.3 step 2), compare the two sides again.
create or replace function consol.pair_rematch(p_company uuid, p_pair uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare p consol.intercompany_pair%rowtype; v_bill ap.bill%rowtype; v_inv ar.invoice%rowtype;
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'consol.intercompany.reconcile') then
    raise exception 'No permission to reconcile intercompany differences' using errcode = '42501';
  end if;
  select * into p from consol.intercompany_pair where id = p_pair and active and p_company in (seller_company_id, buyer_company_id);
  if not found then raise exception 'Intercompany pair not found' using errcode = 'P0001'; end if;
  select * into v_inv from ar.invoice where company_id = p.seller_company_id and id = p.invoice_id;
  update consol.intercompany_pair set net_a = v_inv.net, total_a = v_inv.total where id = p_pair;
  if p.bill_id is not null then
    select * into v_bill from ap.bill where company_id = p.buyer_company_id and id = p.bill_id;
    update consol.intercompany_pair set currency_b = v_bill.currency, total_b = v_bill.total where id = p_pair;
  end if;
  return consol.pair_match(p_pair, p_company);
end $$;
revoke all on function consol.pair_rematch(uuid, uuid) from public;
grant execute on function consol.pair_rematch(uuid, uuid) to authenticated, service_role;

-- A member's own view of the worklist: its side in full, the other side as an amount only (§3.3, §8).
create or replace function consol.my_pairs(p_company uuid)
returns table (pair_id uuid, mirror_key uuid, role text, partner_company_id uuid, period date, own_document_id uuid, own_currency char(3),
               own_total numeric, other_total numeric, other_currency char(3), difference numeric, cause text, state text, reason text,
               pending_lines jsonb)
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not core.has_permission(p_company, 'consol.intercompany.view') then
    raise exception 'No permission to see intercompany transactions' using errcode = '42501';
  end if;
  return query
  select p.id, p.mirror_key, case when p.seller_company_id = p_company then 'seller' else 'buyer' end,
         case when p.seller_company_id = p_company then p.buyer_company_id else p.seller_company_id end, p.period,
         case when p.seller_company_id = p_company then p.invoice_id else p.bill_id end,
         case when p.seller_company_id = p_company then p.currency_a else p.currency_b end,
         case when p.seller_company_id = p_company then p.total_a else p.total_b end,
         case when p.seller_company_id = p_company then p.total_b else p.total_a end,
         case when p.seller_company_id = p_company then p.currency_b else p.currency_a end,
         p.difference, p.cause, p.state, p.reason,
         case when p.buyer_company_id = p_company and p.bill_id is null then p.offered_lines else null end
    from consol.intercompany_pair p
   where p.active and p_company in (p.seller_company_id, p.buyer_company_id)
   order by p.period, p.created_at;
end $$;
revoke all on function consol.my_pairs(uuid) from public;
grant execute on function consol.my_pairs(uuid) to authenticated, service_role;

-- The rate used by the run, with the same error as before: a missing rate stops the run and names the pair and date.
create or replace function consol.translation_rate(p_parent uuid, p_company uuid, p_base char(3), p_rep char(3), p_on date, p_type text)
returns table (rate numeric, rate_date date)
language plpgsql security definer set search_path = '' as $$
declare v_rate numeric; v_rdate date;
begin
  if p_base = p_rep then return query select 1::numeric, p_on; return; end if;
  select l.rate, l.rate_date into v_rate, v_rdate from core.exchange_rate_lookup(p_parent, p_base, p_rep, p_on, p_type) l;
  if not found or v_rate is null then
    raise exception 'No % rate from % to % for % %', p_type, p_base, p_rep, p_company, p_on using errcode = 'P0001';
  end if;
  return query select v_rate, v_rdate;
end $$;
revoke all on function consol.translation_rate(uuid, uuid, char, char, date, text) from public;

-- The run, now with eliminations (§3.5). It refuses while open pairs exist unless forced (§3.3 step 3), eliminates
-- every matched or accepted pair as an entry of kind 'elimination' that links to the pair behind it, and records what
-- intercompany is left over so that sign-off can refuse a version above the tolerance (§5 rule 4).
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
comment on function consol.run is 'Translates every perimeter company''s trial balance for a period, eliminates matched intercompany pairs, and books it as a new draft consolidation version (consolidation.md §3.4, §3.5, §3.6).';

-- Sign-off refuses a version whose intercompany left-over is above the tolerance, unless the run was forced (§5 rule 4).
create or replace function consol.sign_off(p_parent uuid, p_version uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v_period date; v_state text; v_residual numeric; v_forced boolean; v_tol numeric;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.run.signoff') then
    raise exception 'No permission to sign off the consolidation' using errcode = '42501';
  end if;
  select period, state, intercompany_residual, forced into v_period, v_state, v_residual, v_forced
    from consol.version where id = p_version and company_id = p_parent;
  if not found then raise exception 'Consolidation version not found'; end if;
  if v_state <> 'draft' then raise exception 'Only a draft version can be signed off'; end if;
  select coalesce(max(tolerance), 0) into v_tol from consol.group_setting
   where company_id = p_parent and valid_from <= v_period + 31 and (valid_to is null or valid_to >= v_period);
  if v_residual > v_tol and not v_forced then
    raise exception 'Intercompany balances are not eliminated within the tolerance (% left): resolve them and run again, or force the run', v_residual using errcode = 'P0001';
  end if;

  update consol.version set state = 'superseded'
   where company_id = p_parent and period = v_period and state = 'final' and id <> p_version;
  update consol.version set state = 'final', signed_off_by = auth.uid(), signed_off_at = now()
   where id = p_version and company_id = p_parent;

  insert into audit.command_log (company_id, command, user_id, channel, result) values
    (p_parent, 'consol.sign_off', auth.uid(), 'web', 'done');
end;
$$;

-- The Group overview's provisional marking now reflects what is real: provisional while a rate is missing or any
-- intercompany difference is unresolved, final-looking only when neither is true (consolidation.md §3.1 rule 3).
-- The return type gains a column, so the function is dropped and created again.
drop function if exists consol.group_overview(uuid);
create function consol.group_overview(p_parent uuid)
returns table (
  member_id uuid, code text, name_en text, name_ar text, base_currency char(3), reporting_currency char(3),
  rate numeric, rate_date date, provisional boolean,
  owed numeric, overdue numeric, overdue_count integer, revenue numeric, cost numeric,
  owed_reporting numeric, overdue_reporting numeric, revenue_reporting numeric, cost_reporting numeric,
  intercompany_unresolved integer)
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_today date := (now() at time zone 'Asia/Riyadh')::date;
  v_rep char(3);
  r record; v_rate numeric; v_rdate date;
  v_owed numeric; v_over numeric; v_n integer; v_rev numeric; v_cost numeric; v_unres integer;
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
    member_id := r.id; code := r.ccode; name_en := r.nen; name_ar := r.nar; base_currency := r.bc;
    reporting_currency := v_rep; rate := v_rate; rate_date := v_rdate;
    intercompany_unresolved := v_unres;
    provisional := v_rate is null or v_unres > 0;
    owed := v_owed; overdue := v_over; overdue_count := v_n; revenue := v_rev; cost := v_cost;
    owed_reporting := round(v_owed * v_rate, 4); overdue_reporting := round(v_over * v_rate, 4);
    revenue_reporting := round(v_rev * v_rate, 4); cost_reporting := round(v_cost * v_rate, 4);
    return next;
  end loop;
end $$;
revoke all on function consol.group_overview(uuid) from public;
grant execute on function consol.group_overview(uuid) to authenticated, service_role;

commit;
