-- Phase 03 · field rights (security-and-roles.md §3, §4.4): for a role and a field, hidden or read-only. Forward-only.
-- A person holding several roles gets the most restrictive right any of them sets (hidden beats read-only beats none).
begin;

create table core.field_right (
  role_id uuid not null,
  entity_key text not null,
  field_code text not null,
  access text not null check (access in ('hidden', 'read_only'))
);
select core.add_standard_columns('core.field_right', 'identity.role');
alter table core.field_right
  add constraint field_right_role_fk foreign key (company_id, role_id)
    references core.role (company_id, id) on delete restrict;
create unique index field_right_key on core.field_right (company_id, role_id, entity_key, field_code);

-- The signed-in user's field rights on an entity in the current company.
create or replace function core.my_field_rights(p_entity text)
returns table (field_code text, access text) language sql stable security definer set search_path = '' as $$
  select fr.field_code, case when bool_or(fr.access = 'hidden') then 'hidden' else 'read_only' end
  from core.field_right fr
  join core.membership_role mr on mr.company_id = fr.company_id and mr.role_id = fr.role_id and mr.active
  join core.membership m on m.company_id = mr.company_id and m.id = mr.membership_id and m.active and m.status = 'active'
  where fr.company_id = core.current_company_id() and fr.entity_key = p_entity and fr.active
    and m.user_id = auth.uid()
  group by fr.field_code
$$;
grant execute on function core.my_field_rights to authenticated, service_role;

commit;
