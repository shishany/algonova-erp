-- Phase 05 · the Group context: group permission, group scope function and the group overview read model.
-- consolidation.md §3.1, §8; ADR-0010. Forward-only. Applied locally only; never run against a hosted database.
begin;

create schema if not exists consol;
grant usage on schema consol to authenticated, service_role;

-- Group permissions. They are granted per person by the owner (a script or the platform owner), never by a company
-- administrator (§8): the trigger below refuses a grant made through a signed-in session.
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('consol.group.view', 'consol', 'group', 'view', 'See the Group context', 'عرض سياق المجموعة'),
  ('consol.group.drill', 'consol', 'group', 'drill', 'Drill from group figures to entries', 'التعمق من أرقام المجموعة إلى القيود')
on conflict (key) do nothing;

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('group_viewer', 'Group viewer', 'مطلع على المجموعة', 'Sees the Group context: aggregates of every company of the group, by company.', 'يرى سياق المجموعة: مجاميع كل شركات المجموعة حسب الشركة.')
on conflict (code) do nothing;
insert into core.role_template_permission (template_code, permission_key) values
  ('group_viewer', 'consol.group.view')
on conflict do nothing;

create or replace function core.tg_group_permission_grant() returns trigger language plpgsql set search_path = '' as $$
begin
  if new.permission_key like 'consol.group.%' and auth.uid() is not null then
    raise exception 'The group permission is granted by the owner, not by a company administrator' using errcode = '42501';
  end if;
  return new;
end $$;
drop trigger if exists group_permission_grant on core.role_permission;
create trigger group_permission_grant before insert on core.role_permission
  for each row execute function core.tg_group_permission_grant();

-- Parent companies whose group the caller may see (holds the group permission in the parent and the parent has members).
create or replace function core.my_group_ids() returns uuid[] language sql stable security definer set search_path = '' as $$
  select coalesce(array_agg(c.id), '{}'::uuid[]) from core.company c
   where core.has_permission(c.id, 'consol.group.view')
     and exists (select 1 from core.company k where k.parent_company_id = c.id)
$$;
grant execute on function core.my_group_ids() to authenticated, service_role;

-- Group overview: one row per company of the group (the parent and its descendants), aggregates only, never company
-- rows (§3.1 rule 4). Figures are in each company's base currency and again in the parent's currency at the dated rate
-- of today; a missing rate leaves the converted figures empty and the row provisional. Every call is logged.
create or replace function consol.group_overview(p_parent uuid)
returns table (
  member_id uuid, code text, name_en text, name_ar text, base_currency char(3), reporting_currency char(3),
  rate numeric, rate_date date, provisional boolean,
  owed numeric, overdue numeric, overdue_count integer, revenue numeric, cost numeric,
  owed_reporting numeric, overdue_reporting numeric, revenue_reporting numeric, cost_reporting numeric)
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_today date := (now() at time zone 'Asia/Riyadh')::date;
  v_rep char(3);
  r record; v_rate numeric; v_rdate date;
  v_owed numeric; v_over numeric; v_n integer; v_rev numeric; v_cost numeric;
begin
  if auth.uid() is not null and not core.has_permission(p_parent, 'consol.group.view') then
    raise exception 'No access to the Group context' using errcode = '42501';
  end if;
  select c.base_currency into v_rep from core.company c where c.id = p_parent;
  if v_rep is null then raise exception 'Unknown group' using errcode = '42501'; end if;
  insert into audit.command_log (company_id, command, user_id, channel, result)
    values (p_parent, 'consol.group.view', auth.uid(), 'web', 'done');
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
    reporting_currency := v_rep; rate := v_rate; rate_date := v_rdate; provisional := true;
    owed := v_owed; overdue := v_over; overdue_count := v_n; revenue := v_rev; cost := v_cost;
    owed_reporting := round(v_owed * v_rate, 4); overdue_reporting := round(v_over * v_rate, 4);
    revenue_reporting := round(v_rev * v_rate, 4); cost_reporting := round(v_cost * v_rate, 4);
    return next;
  end loop;
end $$;
revoke all on function consol.group_overview(uuid) from public;
grant execute on function consol.group_overview(uuid) to authenticated, service_role;

commit;
