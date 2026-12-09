-- Phase 03 · collaboration (collaboration.md §5) and notifications (notifications.md §5). Forward-only.
begin;

create schema if not exists collab;
create schema if not exists notify;
grant usage on schema collab, notify to authenticated, service_role;

-- ---------------------------------------------------------------------------------------------------------------
-- Collaboration: every item points to its record by (entity_key, record_id) and carries the record's company.
create table collab.comment (
  entity_key text not null,
  record_id uuid not null,
  parent_id uuid,
  body text not null check (length(trim(body)) > 0),
  acknowledged_by uuid[] not null default '{}',
  edited_at timestamptz
);
select core.add_standard_columns('collab.comment', 'collab.comment');
alter table collab.comment
  add constraint comment_parent_fk foreign key (company_id, parent_id)
    references collab.comment (company_id, id) on delete restrict;
create index comment_record_idx on collab.comment (company_id, entity_key, record_id, created_at);
create index comment_parent_idx on collab.comment (company_id, parent_id);

create table collab.note (
  entity_key text not null,
  record_id uuid not null,
  visibility text not null default 'private' check (visibility in ('private', 'shared')),
  body text not null check (length(trim(body)) > 0),
  remind_at timestamptz,
  done_at timestamptz
);
select core.add_standard_columns('collab.note', 'collab.note');
create index note_record_idx on collab.note (company_id, entity_key, record_id);
-- A private note is the author's alone, whatever the roles (collaboration.md §3).
create policy note_private on collab.note as restrictive for select to authenticated
  using (visibility = 'shared' or created_by = (select auth.uid()));

create table collab.mention (
  entity_key text not null,
  record_id uuid not null,
  comment_id uuid,
  note_id uuid,
  mentioned_user uuid not null,
  read_at timestamptz,
  check (comment_id is not null or note_id is not null)
);
select core.add_standard_columns('collab.mention', 'collab.comment', false, null, 'mentioned_user');
alter table collab.mention
  add constraint mention_comment_fk foreign key (company_id, comment_id)
    references collab.comment (company_id, id) on delete restrict,
  add constraint mention_note_fk foreign key (company_id, note_id)
    references collab.note (company_id, id) on delete restrict;
create index mention_user_idx on collab.mention (company_id, mentioned_user, read_at);
create index mention_comment_idx on collab.mention (company_id, comment_id);
create index mention_note_idx on collab.mention (company_id, note_id);

create table collab.attachment (
  entity_key text not null,
  record_id uuid not null,
  category text not null default 'general',
  name text not null,
  current_version integer not null default 1
);
select core.add_standard_columns('collab.attachment', 'collab.attachment');
create index attachment_record_idx on collab.attachment (company_id, entity_key, record_id);

create table collab.attachment_version (
  attachment_id uuid not null,
  version_no integer not null,
  storage_path text not null,
  size_bytes bigint not null check (size_bytes >= 0),
  content_type text not null,
  sha256 text not null,
  scan_status text not null default 'pending' check (scan_status in ('pending', 'clean', 'infected'))
);
select core.add_standard_columns('collab.attachment_version', 'collab.attachment');
alter table collab.attachment_version
  add constraint attachment_version_fk foreign key (company_id, attachment_id)
    references collab.attachment (company_id, id) on delete restrict;
create unique index attachment_version_key on collab.attachment_version (company_id, attachment_id, version_no);

create table collab.checklist_item (
  entity_key text not null,
  record_id uuid not null,
  name_en text not null,
  name_ar text not null,
  state text not null default 'required' check (state in ('required', 'received', 'not_needed')),
  attachment_id uuid
);
select core.add_standard_columns('collab.checklist_item', 'collab.attachment');
alter table collab.checklist_item
  add constraint checklist_item_attachment_fk foreign key (company_id, attachment_id)
    references collab.attachment (company_id, id) on delete restrict;
create index checklist_record_idx on collab.checklist_item (company_id, entity_key, record_id);
create index checklist_attachment_idx on collab.checklist_item (company_id, attachment_id);

create table collab.follower (
  entity_key text not null,
  record_id uuid not null,
  user_id uuid not null,
  last_seen_at timestamptz
);
select core.add_standard_columns('collab.follower', 'collab.follower', false, null, 'user_id');
create unique index follower_key on collab.follower (company_id, entity_key, record_id, user_id);
create index follower_user_idx on collab.follower (company_id, user_id);

-- ---------------------------------------------------------------------------------------------------------------
-- Notifications.
create table notify.category (
  key text primary key check (key ~ '^[a-z_]+$'),
  module text not null,
  name_en text not null,
  name_ar text not null,
  mandatory boolean not null default false,
  default_channels text[] not null default '{in_app}'
);
comment on table notify.category is 'global: notification categories declared in code (notifications.md §3)';
alter table notify.category enable row level security;
create policy system_read on notify.category for select to authenticated using (true);
revoke all on notify.category from anon, authenticated, public;
grant select on notify.category to authenticated, service_role;
grant insert, update on notify.category to service_role;

create table notify.template (
  key text not null,
  subject_en text not null,
  subject_ar text not null,
  body_en text not null,
  body_ar text not null,
  short_en text,
  short_ar text,
  external boolean not null default false
);
select core.add_standard_columns('notify.template', 'notify.template');
create unique index template_key on notify.template (company_id, key);

create table notify.rule (
  key text not null,
  name_en text not null,
  name_ar text not null,
  category text not null,
  trigger_kind text not null check (trigger_kind in ('event', 'schedule', 'date_offset')),
  event_key text,
  schedule text,
  date_field text,
  offsets jsonb,
  entity_key text,
  condition jsonb,
  recipients jsonb not null default '[]'::jsonb,
  template_key text not null,
  channels text[] not null default '{in_app}',
  urgent boolean not null default false,
  dedup_minutes integer not null default 10 check (dedup_minutes >= 0),
  order_no integer not null default 100,
  valid_from date,
  valid_to date,
  stats jsonb not null default '{}'::jsonb
);
select core.add_standard_columns('notify.rule', 'notify.rule');
create unique index rule_key on notify.rule (company_id, key);
create index rule_event_idx on notify.rule (company_id, event_key) where trigger_kind = 'event';

create table notify.preference (
  user_id uuid not null,
  category text not null,
  channels text[] not null default '{in_app,email}',
  digest_time time,
  digest_on boolean not null default true
);
select core.add_standard_columns('notify.preference', 'notify.preference', false, null, 'user_id');
create unique index preference_key on notify.preference (company_id, user_id, category);

create table notify.quiet_hours (
  from_time time not null default '22:00',
  to_time time not null default '07:00',
  days smallint[] not null default '{}',
  valid_from date not null default '2026-01-01',
  valid_to date
);
select core.add_standard_columns('notify.quiet_hours', 'notify.rule');

create table notify.device (
  user_id uuid not null,
  kind text not null check (kind in ('ios', 'android', 'web')),
  token_hash text not null,
  label text,
  last_used_at timestamptz,
  ended_at timestamptz
);
select core.add_standard_columns('notify.device', 'notify.preference', false, null, 'user_id');
create index device_user_idx on notify.device (company_id, user_id);

create table notify.message (
  rule_id uuid,
  user_id uuid,
  external_address text,
  channel text not null check (channel in ('in_app', 'email', 'push', 'sms', 'whatsapp')),
  language text not null check (language in ('ar', 'en')),
  entity_key text,
  record_id uuid,
  category text not null,
  subject text not null,
  body text not null,
  dedup_key text,
  status text not null default 'queued'
    check (status in ('queued', 'held', 'sending', 'sent', 'delivered', 'read', 'failed', 'cancelled')),
  tries integer not null default 0,
  next_try_at timestamptz not null default now(),
  provider_id text,
  error text,
  urgent boolean not null default false,
  read_at timestamptz,
  check (user_id is not null or external_address is not null)
);
select core.add_standard_columns('notify.message', 'notify.message', false, null, 'user_id');
alter table notify.message
  add constraint message_rule_fk foreign key (company_id, rule_id)
    references notify.rule (company_id, id) on delete restrict;
create index message_rule_idx on notify.message (company_id, rule_id);
create index message_user_idx on notify.message (company_id, user_id, channel, status);
create index message_queue_idx on notify.message (status, next_try_at) where status in ('queued', 'held');
create index message_dedup_idx on notify.message (company_id, dedup_key, created_at);

create table notify.digest_run (
  user_id uuid not null,
  day date not null,
  items jsonb not null default '[]'::jsonb,
  group_section jsonb,
  message_id uuid
);
select core.add_standard_columns('notify.digest_run', 'notify.message', false, null, 'user_id');
alter table notify.digest_run
  add constraint digest_run_message_fk foreign key (company_id, message_id)
    references notify.message (company_id, id) on delete restrict;
create unique index digest_run_key on notify.digest_run (company_id, user_id, day);
create index digest_run_message_idx on notify.digest_run (company_id, message_id);

create table notify.one_tap_token (
  task_id uuid not null,
  user_id uuid not null,
  action text not null check (action in ('approve', 'reject')),
  token_hash text not null,
  expires_at timestamptz not null,
  used_at timestamptz
);
select core.add_standard_columns('notify.one_tap_token', 'notify.message', false, null, 'user_id');
alter table notify.one_tap_token
  add constraint one_tap_task_fk foreign key (company_id, task_id)
    references workflow.task (company_id, id) on delete restrict;
create unique index one_tap_hash on notify.one_tap_token (token_hash);
create index one_tap_task_idx on notify.one_tap_token (company_id, task_id);

create table notify.consent (
  user_id uuid,
  address text,
  channel text not null check (channel in ('sms', 'whatsapp')),
  given_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  check (user_id is not null or address is not null)
);
select core.add_standard_columns('notify.consent', 'notify.preference', false, null, 'user_id');

-- Application roles never write the bell's delivery columns of another person: users may only mark their own messages read
-- (the policy already scopes updates to the company; the command checks the owner).
commit;
