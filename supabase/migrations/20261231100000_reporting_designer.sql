-- Phase 02 · report and print designer, slice b (report-designer.md §4.3, §4.8, §5; ADR-0014 decision 5b).
-- Forward-only and additive: company templates with immutable versions, brand profiles with their image files, the
-- permissions to design and publish, and the dated setting for a second approver. Applied locally only; never run against
-- a hosted database (ADR-0001). Delivered templates stay in code (a key and a version); a company template is a copy of
-- one, edited in the designer and published as a new immutable version with an effective-from date (Riyadh).
begin;

-- A brand image (logo, white logo, mark, stamp, signature). Immutable: a new upload is a new row, so a published template
-- version that names it always reprints the same way (§4.8 step 3: size and type checked, never an outside address).
create table reporting.brand_asset (
  kind text not null check (kind in ('logo', 'logo_white', 'mark', 'stamp', 'signature')),
  mime text not null check (mime in ('image/png', 'image/jpeg')),
  name text not null,
  size_bytes integer not null check (size_bytes > 0 and size_bytes <= 500000),
  sha256 text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  content bytea not null
);
select core.add_standard_columns('reporting.brand_asset', 'reporting.brand_asset');

-- A brand profile belongs to a company (§4.8). Colours are token names, never raw colours (platform rule 8).
create table reporting.brand_profile (
  code text not null check (code ~ '^[a-z][a-z0-9_]{1,30}$'),
  name_en text not null check (length(trim(name_en)) > 0),
  name_ar text not null check (length(trim(name_ar)) > 0),
  accent_token text not null default 'primary' check (accent_token in ('ink', 'ink-muted', 'primary', 'navy', 'accent')),
  text_token text not null default 'ink' check (text_token in ('ink', 'ink-muted', 'primary', 'navy', 'accent')),
  footer_en text,
  footer_ar text,
  legal jsonb not null default '{}'::jsonb,
  bank jsonb not null default '{}'::jsonb,
  logo_id uuid,
  logo_white_id uuid,
  mark_id uuid,
  stamp_id uuid,
  signature_id uuid
);
select core.add_standard_columns('reporting.brand_profile', 'reporting.brand_profile');
create unique index brand_profile_code on reporting.brand_profile (company_id, code);
select core.add_link('reporting.brand_profile', 'logo_id', 'reporting.brand_asset');
select core.add_link('reporting.brand_profile', 'logo_white_id', 'reporting.brand_asset');
select core.add_link('reporting.brand_profile', 'mark_id', 'reporting.brand_asset');
select core.add_link('reporting.brand_profile', 'stamp_id', 'reporting.brand_asset');
select core.add_link('reporting.brand_profile', 'signature_id', 'reporting.brand_asset');

-- A company template: a copy of a delivered one, or a new one for a document type.
create table reporting.print_template (
  code text not null check (code ~ '^[a-z][a-z0-9_]{1,40}$'),
  document_type text not null,
  kind text not null check (kind in ('document', 'statement', 'list', 'form', 'letter', 'label')),
  title_en text not null check (length(trim(title_en)) > 0),
  title_ar text not null check (length(trim(title_ar)) > 0),
  copied_from text,
  brand_profile_id uuid
);
select core.add_standard_columns('reporting.print_template', 'reporting.template');
create unique index print_template_code on reporting.print_template (company_id, code);
select core.add_link('reporting.print_template', 'brand_profile_id', 'reporting.brand_profile');

-- The versions of a company template. A draft is edited in place; a submitted version is waiting for an approver; a
-- published version is immutable (§4.3 step 4). `brand` is the profile as resolved at publish (token names, footer, legal
-- and bank text, and the ids of the immutable images), so a reprint from a snapshot looks exactly as it did.
create table reporting.print_template_version (
  template_id uuid not null,
  number integer not null check (number > 0),
  status text not null default 'draft' check (status in ('draft', 'submitted', 'published')),
  model jsonb not null,
  contract_version integer not null check (contract_version > 0),
  effective_from date,
  brand jsonb,
  change_summary jsonb,
  submitted_by uuid,
  submitted_at timestamptz,
  published_by uuid,
  published_at timestamptz,
  review_note text,
  check (status <> 'published' or (effective_from is not null and published_by is not null and published_at is not null))
);
select core.add_standard_columns('reporting.print_template_version', 'reporting.template');
create unique index print_template_version_number on reporting.print_template_version (company_id, template_id, number);
select core.add_link('reporting.print_template_version', 'template_id', 'reporting.print_template');

create or replace function reporting.tg_published_immutable() returns trigger language plpgsql set search_path = '' as $$
begin
  if old.status = 'published' then
    raise exception 'A published template version is immutable (report-designer.md §4.3 step 4)' using errcode = '42501';
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;
create trigger print_template_version_immutable before update or delete on reporting.print_template_version
  for each row execute function reporting.tg_published_immutable();

create trigger brand_asset_immutable before update or delete on reporting.brand_asset for each row execute function reporting.tg_immutable();
revoke update on reporting.brand_asset from authenticated, service_role;

-- How many other people in the company may publish templates: the second-approver rule is waived when nobody else can,
-- so a company with one administrator is never locked out. Security definer: the caller cannot read memberships directly.
create or replace function reporting.other_publishers(p_company uuid) returns integer
language sql stable security definer set search_path = '' as $$
  select count(distinct m.user_id)::integer
    from core.membership m
    join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
    join core.role_permission rp on rp.company_id = m.company_id and rp.role_id = mr.role_id and rp.active
   where m.company_id = p_company and m.active and m.status = 'active'
     and rp.permission_key = 'reporting.template.publish'
     and m.user_id is distinct from (select auth.uid())
$$;
revoke all on function reporting.other_publishers(uuid) from public;
grant execute on function reporting.other_publishers(uuid) to authenticated;

-- ---------------------------------------------------------------------------------------------------------------
-- Dated configuration: whether a template's publisher must differ from its submitter (a company with only one person who
-- may publish is not blocked; the command checks that).
insert into core.config_default (key, value, valid_from, source_ref) values
  ('reporting.template.second_approver', 'true', date '2026-01-01',
   'report-designer.md §4.3 step 4 (publish goes through a change set): a second person approves, unless only one person holds the right');

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates, additive. The same list is in core/identity/src/permissions.ts.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('reporting', 'template', 'print templates', 'قوالب الطباعة'),
  ('reporting', 'brand_profile', 'brand profiles', 'الهويات البصرية'),
  ('reporting', 'brand_asset', 'brand images', 'صور الهوية البصرية')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('reporting.template.design', 'reporting', 'template', 'design', 'Design print templates', 'تصميم قوالب الطباعة'),
  ('reporting.template.publish', 'reporting', 'template', 'publish', 'Publish print templates', 'نشر قوالب الطباعة');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission
   where key like 'reporting.template.%' or key like 'reporting.brand_profile.%' or key like 'reporting.brand_asset.%'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission
   where (key like 'reporting.template.%' or key like 'reporting.brand_profile.%' or key like 'reporting.brand_asset.%') and action = 'view'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.key from (values ('accountant'), ('finance_manager')) t (code)
  cross join core.permission p
  where (p.key like 'reporting.template.%' and p.action in ('view', 'create', 'edit', 'design'))
     or p.key in ('reporting.brand_profile.view', 'reporting.brand_asset.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', p.key from core.permission p where p.key = 'reporting.template.publish'
  on conflict do nothing;

insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, tp.permission_key
    from core.role r join core.role_template_permission tp on tp.template_code = r.template_code
   where tp.permission_key like 'reporting.template.%' or tp.permission_key like 'reporting.brand_profile.%' or tp.permission_key like 'reporting.brand_asset.%'
  on conflict (company_id, role_id, permission_key) do nothing;

commit;
