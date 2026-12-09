-- Phase 03 · the sample module (Purchase request) and the permissions of the engine. Forward-only.
-- The sample proves the engine end to end (prompts/phase-03-engine.md). It is a real table of a sample module so that the
-- same conventions apply; the procurement module of phase 06 replaces it.
begin;

create schema if not exists sample;
grant usage on schema sample to authenticated, service_role;

create table sample.purchase_request (
  doc_no text,
  title text not null,
  description text,
  department text,
  request_date date not null,
  delivery_date date,
  currency char(3) not null references core.currency (code) on delete restrict,
  net_amount numeric(18, 3) not null default 0 check (net_amount >= 0),
  priority text not null default 'normal' check (priority in ('low', 'normal', 'high')),
  internal_cost_rate numeric(18, 6),
  status text not null default 'draft'
    check (status in ('draft', 'in_approval', 'approved', 'rejected', 'cancelled')),
  branch_id uuid
);
select core.add_standard_columns('sample.purchase_request', 'sample.purchase_request', true, 'branch_id');
alter table sample.purchase_request
  add constraint purchase_request_branch_fk foreign key (company_id, branch_id)
    references core.branch (company_id, id) on delete restrict;
create index purchase_request_branch_idx on sample.purchase_request (company_id, branch_id);
create index purchase_request_currency_idx on sample.purchase_request (currency);
create unique index purchase_request_doc_no on sample.purchase_request (company_id, doc_no) where doc_no is not null;
create index purchase_request_status_idx on sample.purchase_request (company_id, status);

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions: four standard actions per object, plus the extra actions the engine needs.
insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('meta', 'change_set', 'screen change sets', 'مجموعات تغيير الشاشات'),
  ('meta', 'saved_view', 'saved views', 'العروض المحفوظة'),
  ('numbering', 'series', 'numbering series', 'سلاسل الترقيم'),
  ('numbering', 'counter', 'numbering counters', 'عدادات الترقيم'),
  ('numbering', 'number_log', 'the number log', 'سجل الأرقام'),
  ('numbering', 'gap', 'numbering gaps', 'فجوات الترقيم'),
  ('workflow', 'definition', 'workflows', 'مسارات العمل'),
  ('workflow', 'version', 'workflow versions', 'نسخ مسارات العمل'),
  ('workflow', 'instance', 'approvals', 'الاعتمادات'),
  ('workflow', 'step_run', 'approval steps', 'خطوات الاعتماد'),
  ('workflow', 'task', 'approval tasks', 'مهام الاعتماد'),
  ('workflow', 'substitution', 'substitutions', 'التفويضات'),
  ('workflow', 'team', 'workflow teams', 'فرق مسارات العمل'),
  ('workflow', 'sla_policy', 'approval deadlines', 'مواعيد الاعتماد'),
  ('collab', 'comment', 'comments', 'التعليقات'),
  ('collab', 'note', 'notes', 'الملاحظات'),
  ('collab', 'attachment', 'attachments', 'المرفقات'),
  ('collab', 'follower', 'followers', 'المتابعون'),
  ('notify', 'rule', 'notification rules', 'قواعد الإشعارات'),
  ('notify', 'template', 'notification templates', 'قوالب الإشعارات'),
  ('notify', 'preference', 'notification preferences', 'تفضيلات الإشعارات'),
  ('notify', 'message', 'notifications', 'الإشعارات'),
  ('sample', 'purchase_request', 'purchase requests', 'طلبات الشراء')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'),
  ('create', 'Create', 'إنشاء'),
  ('edit', 'Edit', 'تعديل'),
  ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('numbering.gap.explain', 'numbering', 'gap', 'explain', 'Explain numbering gaps', 'تفسير فجوات الترقيم'),
  ('numbering.counter.adjust', 'numbering', 'counter', 'adjust', 'Adjust numbering counters', 'تعديل عدادات الترقيم'),
  ('workflow.definition.publish', 'workflow', 'definition', 'publish', 'Publish workflows', 'نشر مسارات العمل'),
  ('workflow.instance.administer', 'workflow', 'instance', 'administer', 'Administer running approvals', 'إدارة الاعتمادات الجارية'),
  ('workflow.task.act', 'workflow', 'task', 'act', 'Act on approval tasks', 'اتخاذ إجراء على مهام الاعتماد'),
  ('meta.change_set.publish', 'meta', 'change_set', 'publish', 'Publish screen changes', 'نشر تغييرات الشاشات');

-- Roles: the administrator gets everything; the auditor every view; staff may work with documents, approvals,
-- collaboration and their own notifications.
insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view'
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'staff_member', key from core.permission
  where key in (
    'sample.purchase_request.view', 'sample.purchase_request.create', 'sample.purchase_request.edit',
    'workflow.instance.view', 'workflow.instance.create', 'workflow.instance.edit',
    'workflow.step_run.view', 'workflow.step_run.create', 'workflow.step_run.edit',
    'workflow.task.view', 'workflow.task.create', 'workflow.task.edit', 'workflow.task.act',
    'workflow.definition.view', 'workflow.version.view',
    'workflow.substitution.view', 'workflow.substitution.create', 'workflow.substitution.edit',
    'collab.comment.view', 'collab.comment.create', 'collab.comment.edit',
    'collab.note.view', 'collab.note.create', 'collab.note.edit',
    'collab.attachment.view', 'collab.attachment.create',
    'collab.follower.view', 'collab.follower.create', 'collab.follower.edit',
    'notify.message.view', 'notify.message.edit',
    'notify.preference.view', 'notify.preference.create', 'notify.preference.edit',
    'meta.saved_view.view', 'meta.saved_view.create', 'meta.saved_view.edit',
    'meta.change_set.view', 'numbering.series.view'
  )
  on conflict do nothing;

commit;
