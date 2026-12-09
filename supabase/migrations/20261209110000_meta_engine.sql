-- Phase 03 · screen engine: the `meta` schema (screen-engine.md §5.5). Forward-only.
-- System definitions are global, written by the sync script (service role) from the modules' code. Company layers, custom
-- fields and saved views are company tables written only through commands.
begin;

create schema if not exists meta;
grant usage on schema meta to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- System layer (global, read-only to companies).
create table meta.entity (
  key text primary key check (key ~ '^[a-z_]+\.[a-z_]+$'),
  module text not null,
  table_name text not null,
  label_en text not null,
  label_ar text not null,
  plural_en text not null,
  plural_ar text not null,
  status_field text,
  numbering_series text,
  scenario text,
  extendable boolean not null default false,
  search_fields text[] not null default '{}',
  definition jsonb not null,
  synced_at timestamptz not null default now()
);
comment on table meta.entity is 'global: system entity definitions, synced from the modules'' code (screen-engine.md §5.1)';

create table meta.screen (
  key text primary key,
  entity_key text not null,
  page_type text not null check (page_type in ('overview', 'list', 'object', 'worklist', 'monitor', 'job', 'upload')),
  group_capable boolean not null default false,
  definition jsonb not null,
  synced_at timestamptz not null default now()
);
create index screen_entity_idx on meta.screen (entity_key);
comment on table meta.screen is 'global: system screen and page definitions, synced from the modules'' code';

create table meta.value_list (
  key text primary key,
  extendable boolean not null default false,
  values jsonb not null
);
comment on table meta.value_list is 'global: system value lists (statuses, reasons) with bilingual labels';

do $$
declare t text;
begin
  foreach t in array array['meta.entity', 'meta.screen', 'meta.value_list'] loop
    execute format('alter table %s enable row level security', t);
    execute format('create policy system_read on %s for select to authenticated using (true)', t);
    execute format('revoke all on %s from anon, authenticated, public', t);
    execute format('grant select on %s to authenticated, service_role', t);
    execute format('grant insert, update on %s to service_role', t);
  end loop;
end $$;

-- ---------------------------------------------------------------------------------------------------------------
-- Company layer: change sets (drafts, approvals) and immutable published versions (§4.3).
create table meta.change_set (
  entity_key text not null,
  title text not null default '',
  status text not null default 'draft'
    check (status in ('draft', 'in_approval', 'approved', 'rejected', 'published', 'superseded')),
  changes jsonb not null default '[]'::jsonb,
  hash text,
  submitted_by uuid,
  submitted_at timestamptz,
  approved_by uuid,
  approved_at timestamptz,
  approved_hash text,
  workflow_instance_id uuid
);
select core.add_standard_columns('meta.change_set', 'meta.change_set');
create unique index change_set_one_draft on meta.change_set (company_id, entity_key) where status = 'draft' and active;
create index change_set_status_idx on meta.change_set (company_id, status);

create table meta.layer_version (
  version_no integer not null check (version_no > 0),
  change_set_id uuid,
  snapshot jsonb not null,
  published_at timestamptz not null default now(),
  published_by uuid,
  rolled_back_to integer
);
select core.add_standard_columns('meta.layer_version', 'meta.change_set');
alter table meta.layer_version
  add constraint layer_version_change_set_fk foreign key (company_id, change_set_id)
    references meta.change_set (company_id, id) on delete restrict;
create unique index layer_version_key on meta.layer_version (company_id, version_no);
create index layer_version_change_set_idx on meta.layer_version (company_id, change_set_id);

-- A published version never changes (screen-engine.md §4.3 step 5).
create or replace function meta.tg_immutable()
returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception '% is immutable once published', tg_table_name using errcode = '42501';
end;
$$;
create trigger layer_version_immutable before update on meta.layer_version
  for each row execute function meta.tg_immutable();

create table meta.custom_field (
  entity_key text not null,
  code text not null check (code ~ '^x_[a-z0-9_]+$'),
  type text not null,
  label_en text not null,
  label_ar text not null,
  help_en text,
  help_ar text,
  required boolean not null default false,
  searchable boolean not null default false,
  archived boolean not null default false,
  definition jsonb not null default '{}'::jsonb,
  added_in_version integer not null,
  archived_in_version integer
);
select core.add_standard_columns('meta.custom_field', 'meta.change_set');
create unique index custom_field_key on meta.custom_field (company_id, entity_key, code);

create table meta.saved_view (
  entity_key text not null,
  owner_user_id uuid,
  shared_role text,
  name_en text not null,
  name_ar text not null,
  view_type text not null default 'table' check (view_type in ('table', 'tree', 'board', 'calendar', 'timeline')),
  definition jsonb not null default '{}'::jsonb,
  is_default boolean not null default false,
  check (owner_user_id is not null or shared_role is not null)
);
select core.add_standard_columns('meta.saved_view', 'meta.saved_view', false, null, 'owner_user_id');
create index saved_view_entity_idx on meta.saved_view (company_id, entity_key);
-- A personal view is visible to its owner only; a shared one to the role it is shared with (checked in queries).
create policy saved_view_visibility on meta.saved_view as restrictive for select to authenticated
  using (owner_user_id = (select auth.uid()) or shared_role is not null);

commit;
