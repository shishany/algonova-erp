-- Phase 03 · numbering: the forward-only counter adjustment helper (numbering.md §4.4). Forward-only.
begin;

create or replace function numbering.adjust_counter(p_counter uuid, p_new bigint, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_company uuid := core.current_company_id();
  v_old bigint;
begin
  if v_company is null or not core.in_command() then
    raise exception 'Counters are adjusted only inside a command' using errcode = '42501';
  end if;
  if not core.has_permission(v_company, 'numbering.counter.adjust') then
    raise exception 'Missing permission numbering.counter.adjust' using errcode = '42501';
  end if;
  select last_value into v_old from numbering.counter where company_id = v_company and id = p_counter for update;
  if v_old is null then
    raise exception 'Unknown counter' using errcode = 'P0002';
  end if;
  if p_new <= v_old then
    raise exception 'A counter can only move forward' using errcode = '22023';
  end if;
  update numbering.counter set last_value = p_new where id = p_counter;
  insert into numbering.counter_adjustment (company_id, counter_id, old_value, new_value, reason, approved_by)
    values (v_company, p_counter, v_old, p_new, p_reason, auth.uid());
end;
$$;
revoke all on function numbering.adjust_counter from public, anon;
grant execute on function numbering.adjust_counter to authenticated, service_role;

commit;
