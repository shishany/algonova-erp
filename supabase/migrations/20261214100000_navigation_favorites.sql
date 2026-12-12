-- Navigation shell (ADR-0011, core/navigation-shell.md): per-person, per-company favorite screens. Forward-only.
begin;

create table core.favorite (
  user_id uuid not null references core.app_user (id) on delete restrict,
  screen_key text not null check (screen_key ~ '^[a-z][a-z0-9_.-]{0,59}$'),
  pinned_at timestamptz not null default now()
);
-- Own policies below: a favorite is private to its person, whatever their row scope.
select core.add_standard_columns('core.favorite', 'core.favorite', false, null, 'user_id', false);
create unique index favorite_key on core.favorite (company_id, user_id, screen_key);
create index favorite_user_idx on core.favorite (user_id);

create policy company_read on core.favorite for select to authenticated using (
  company_id = (select core.current_company_id())
  and user_id = (select auth.uid())
  and (select core.has_permission(core.current_company_id(), 'core.favorite.view')));
create policy company_insert on core.favorite for insert to authenticated with check (
  (select core.in_command())
  and company_id = (select core.current_company_id())
  and user_id = (select auth.uid())
  and (select core.has_permission(core.current_company_id(), 'core.favorite.create')));
create policy company_update on core.favorite for update to authenticated
  using (
    (select core.in_command())
    and company_id = (select core.current_company_id())
    and user_id = (select auth.uid())
    and (select core.has_permission(core.current_company_id(), 'core.favorite.edit')))
  with check (company_id = (select core.current_company_id()) and user_id = (select auth.uid()));

insert into core.permission (key, module, object, action, name_en, name_ar)
select 'core.favorite.' || a.action, 'core', 'favorite', a.action, a.name_en || ' favorites', a.name_ar || ' المفضلة'
from (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

-- Every role may keep its holder's own favorites: a trigger, so roles and templates added later get it too.
create or replace function core.tg_role_favorite_grant() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into core.role_permission (company_id, role_id, permission_key)
  select new.company_id, new.id, p.key from core.permission p where p.module = 'core' and p.object = 'favorite'
  on conflict (company_id, role_id, permission_key) do nothing;
  return new;
end $$;
drop trigger if exists role_favorite_grant on core.role;
create trigger role_favorite_grant after insert on core.role
  for each row execute function core.tg_role_favorite_grant();

-- Roles that already exist.
insert into core.role_permission (company_id, role_id, permission_key)
select r.company_id, r.id, p.key
from core.role r cross join core.permission p
where p.module = 'core' and p.object = 'favorite'
on conflict (company_id, role_id, permission_key) do nothing;

commit;
