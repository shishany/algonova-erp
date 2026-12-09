-- Phase 03 · workflow engine: scenarios, definitions, versions, instances, tasks (workflow-engine.md §5). Forward-only.
-- The interpreter lives in core/workflow (TypeScript); every change of state is a command, so these tables are written
-- only inside commands. Scenarios are declared in code and synced here; companies cannot change them.
begin;

create schema if not exists workflow;
grant usage on schema workflow to authenticated, service_role;

create table workflow.scenario (
  code text primary key check (code ~ '^[a-z_]+\.[a-z_]+(\.[a-z_]+)?$'),
  module text not null,
  name_en text not null,
  name_ar text not null,
  version integer not null default 1,
  document_type text not null,
  condition_fields jsonb not null default '[]'::jsonb,
  recipient_rules jsonb not null default '[]'::jsonb,
  editable_fields jsonb not null default '[]'::jsonb,
  actions jsonb not null default '[]'::jsonb,
  events jsonb not null default '[]'::jsonb,
  predelivered jsonb not null default '[]'::jsonb,
  synced_at timestamptz not null default now()
);
comment on table workflow.scenario is 'global: scenarios declared by modules in code; read-only to companies (workflow-engine.md §3)';

create table workflow.guard_rail (
  id uuid primary key default gen_random_uuid(),
  scenario_code text not null,
  rule jsonb not null,
  note_en text not null,
  note_ar text not null
);
comment on table workflow.guard_rail is 'global: rules set by the platform owner that no company can remove (workflow-engine.md §4.3 step 6)';
create index guard_rail_scenario_idx on workflow.guard_rail (scenario_code);

do $$
declare t text;
begin
  foreach t in array array['workflow.scenario', 'workflow.guard_rail'] loop
    execute format('alter table %s enable row level security', t);
    execute format('create policy system_read on %s for select to authenticated using (true)', t);
    execute format('revoke all on %s from anon, authenticated, public', t);
    execute format('grant select on %s to authenticated, service_role', t);
    execute format('grant insert, update on %s to service_role', t);
  end loop;
end $$;

-- ---------------------------------------------------------------------------------------------------------------
create table workflow.definition (
  scenario_code text not null,
  name_en text not null,
  name_ar text not null,
  order_no integer not null default 100,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'active', 'inactive')),
  valid_from date,
  valid_to date,
  is_predelivered boolean not null default false,
  is_fallback boolean not null default false,
  is_read_only boolean not null default false,
  current_version integer,
  draft_json jsonb,
  check (valid_to is null or valid_from is null or valid_to >= valid_from)
);
select core.add_standard_columns('workflow.definition', 'workflow.definition');
create index definition_scenario_idx on workflow.definition (company_id, scenario_code, order_no);
create unique index definition_one_fallback on workflow.definition (company_id, scenario_code) where is_fallback and active;

create table workflow.version (
  definition_id uuid not null,
  version_no integer not null check (version_no > 0),
  definition_json jsonb not null,
  hash text not null,
  published_at timestamptz not null default now(),
  published_by uuid,
  approved_by uuid,
  approval_expires_at timestamptz
);
select core.add_standard_columns('workflow.version', 'workflow.version');
alter table workflow.version
  add constraint version_definition_fk foreign key (company_id, definition_id)
    references workflow.definition (company_id, id) on delete restrict;
create unique index version_key on workflow.version (company_id, definition_id, version_no);
create trigger version_immutable before update on workflow.version
  for each row execute function meta.tg_immutable();

create table workflow.instance (
  scenario_code text not null,
  document_type text not null,
  document_id uuid not null,
  definition_id uuid not null,
  version_no integer not null,
  version_hash text not null,
  status text not null default 'running' check (status in ('running', 'approved', 'rejected', 'cancelled', 'reversed')),
  requester_id uuid not null,
  context jsonb not null default '{}'::jsonb,
  position jsonb not null default '{}'::jsonb,
  adhoc_steps jsonb not null default '[]'::jsonb,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  outcome_reason text
);
select core.add_standard_columns('workflow.instance', 'workflow.instance');
alter table workflow.instance
  add constraint instance_definition_fk foreign key (company_id, definition_id)
    references workflow.definition (company_id, id) on delete restrict;
create index instance_definition_idx on workflow.instance (company_id, definition_id);
create index instance_document_idx on workflow.instance (company_id, document_type, document_id);
-- One running approval per document (§6 rule 6).
create unique index instance_one_running on workflow.instance (company_id, document_type, document_id) where status = 'running';

create table workflow.step_run (
  instance_id uuid not null,
  step_key text not null,
  status text not null default 'active' check (status in ('active', 'done', 'skipped', 'cancelled')),
  outcome text,
  started_at timestamptz not null default now(),
  due_at timestamptz,
  completed_at timestamptz
);
select core.add_standard_columns('workflow.step_run', 'workflow.step_run');
alter table workflow.step_run
  add constraint step_run_instance_fk foreign key (company_id, instance_id)
    references workflow.instance (company_id, id) on delete restrict;
create index step_run_instance_idx on workflow.step_run (company_id, instance_id);

create table workflow.task (
  instance_id uuid not null,
  step_run_id uuid not null,
  step_key text not null,
  assignee_user uuid,
  candidate_group text,
  status text not null default 'open' check (status in ('open', 'claimed', 'info_requested', 'done', 'cancelled')),
  due_at timestamptz,
  snoozed_until timestamptz,
  on_behalf_of uuid,
  decision text,
  decided_at timestamptz,
  first_seen_at timestamptz,
  title_en text not null default '',
  title_ar text not null default '',
  check (assignee_user is not null or candidate_group is not null)
);
select core.add_standard_columns('workflow.task', 'workflow.task', false, null, 'assignee_user');
alter table workflow.task
  add constraint task_instance_fk foreign key (company_id, instance_id)
    references workflow.instance (company_id, id) on delete restrict,
  add constraint task_step_run_fk foreign key (company_id, step_run_id)
    references workflow.step_run (company_id, id) on delete restrict;
create index task_instance_idx on workflow.task (company_id, instance_id);
create index task_step_run_idx on workflow.task (company_id, step_run_id);
create index task_inbox_idx on workflow.task (company_id, assignee_user, status);

create table workflow.action_log (
  instance_id uuid not null,
  task_id uuid,
  action text not null,
  by_user uuid,
  on_behalf_of uuid,
  channel text not null default 'web',
  comment text,
  attachments jsonb not null default '[]'::jsonb,
  from_step text,
  to_step text,
  at timestamptz not null default clock_timestamp()
);
select core.add_standard_columns('workflow.action_log', 'workflow.instance');
alter table workflow.action_log
  add constraint action_log_instance_fk foreign key (company_id, instance_id)
    references workflow.instance (company_id, id) on delete restrict,
  add constraint action_log_task_fk foreign key (company_id, task_id)
    references workflow.task (company_id, id) on delete restrict;
create index action_log_instance_idx on workflow.action_log (company_id, instance_id, at);
create index action_log_task_idx on workflow.action_log (company_id, task_id);
create trigger action_log_append_only before update on workflow.action_log
  for each row execute function numbering.tg_append_only();

create table workflow.substitution (
  user_id uuid not null,
  deputy_id uuid not null,
  from_date date not null,
  to_date date not null,
  scenarios text[],
  kind text not null default 'planned' check (kind in ('planned', 'unplanned')),
  check (to_date >= from_date and deputy_id <> user_id)
);
select core.add_standard_columns('workflow.substitution', 'workflow.substitution', false, null, 'user_id');
create index substitution_user_idx on workflow.substitution (company_id, user_id, from_date);

create table workflow.team (
  code text not null,
  name_en text not null,
  name_ar text not null
);
select core.add_standard_columns('workflow.team', 'workflow.team');
create unique index team_code_key on workflow.team (company_id, code);

create table workflow.team_member (
  team_id uuid not null,
  user_id uuid not null,
  function text not null default 'member'
);
select core.add_standard_columns('workflow.team_member', 'workflow.team');
alter table workflow.team_member
  add constraint team_member_team_fk foreign key (company_id, team_id)
    references workflow.team (company_id, id) on delete restrict;
create unique index team_member_key on workflow.team_member (company_id, team_id, user_id);

create table workflow.sla_policy (
  definition_id uuid not null,
  step_key text not null,
  hours numeric(8, 2) not null check (hours > 0),
  calendar text not null default 'SA',
  actions jsonb not null default '[]'::jsonb
);
select core.add_standard_columns('workflow.sla_policy', 'workflow.definition');
alter table workflow.sla_policy
  add constraint sla_policy_definition_fk foreign key (company_id, definition_id)
    references workflow.definition (company_id, id) on delete restrict;
create index sla_policy_definition_idx on workflow.sla_policy (company_id, definition_id);

commit;
