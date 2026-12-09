begin;

-- Who holds a role or sits in a team is needed to route a task, but the person submitting a document may not read
-- memberships. These two functions answer that one question for the current company, only inside a command.
create or replace function workflow.role_holders(p_role text)
returns setof uuid language plpgsql stable security definer set search_path = '' as $$
begin
  if not core.in_command() then
    raise exception 'workflow.role_holders runs only inside a command' using errcode = '42501';
  end if;
  return query
    select distinct m.user_id from core.membership m
      join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
      join core.role r on r.company_id = mr.company_id and r.id = mr.role_id and r.code = p_role
     where m.company_id = core.current_company_id() and m.active and m.status = 'active';
end;
$$;

create or replace function workflow.team_members_of(p_team text)
returns setof uuid language plpgsql stable security definer set search_path = '' as $$
begin
  if not core.in_command() then
    raise exception 'workflow.team_members_of runs only inside a command' using errcode = '42501';
  end if;
  return query
    select tm.user_id from workflow.team_member tm
      join workflow.team t on t.company_id = tm.company_id and t.id = tm.team_id
     where tm.company_id = core.current_company_id() and t.code = p_team and tm.active and t.active;
end;
$$;

revoke all on function workflow.role_holders(text), workflow.team_members_of(text) from public, anon;
grant execute on function workflow.role_holders(text), workflow.team_members_of(text) to authenticated, service_role;

commit;
