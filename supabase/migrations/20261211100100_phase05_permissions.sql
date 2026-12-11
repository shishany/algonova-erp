-- Phase 05 · permissions and role templates for the ledger and receivables. Forward-only.
-- The same list is declared in core/identity/src/permissions.ts; `pnpm test:db` fails when they differ.
begin;

insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('ledger', 'group_account', 'group accounts', 'الحسابات المجمعة'),
  ('ledger', 'account', 'accounts', 'الحسابات'),
  ('ledger', 'journal_type', 'journal types', 'أنواع القيود'),
  ('ledger', 'setting', 'ledger settings', 'إعدادات الأستاذ'),
  ('ledger', 'posting_rule', 'posting rules', 'قواعد الترحيل'),
  ('ledger', 'period', 'periods', 'الفترات'),
  ('ledger', 'entry', 'journal entries', 'قيود اليومية'),
  ('ledger', 'deferral', 'deferral schedules', 'جداول التأجيل'),
  ('ar', 'invoice', 'invoices', 'الفواتير'),
  ('ar', 'receipt', 'receipts', 'سندات القبض'),
  ('ar', 'allocation', 'receipt allocations', 'تخصيص سندات القبض')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ledger.entry.post_manual', 'ledger', 'entry', 'post_manual', 'Post manual journals', 'ترحيل قيود يدوية'),
  ('ledger.entry.approve', 'ledger', 'entry', 'approve', 'Approve large manual journals', 'اعتماد القيود اليدوية الكبيرة'),
  ('ledger.entry.reverse', 'ledger', 'entry', 'reverse', 'Reverse journal entries', 'عكس قيود اليومية'),
  ('ledger.period.post_soft_closed', 'ledger', 'period', 'post_soft_closed', 'Post into soft-closed periods', 'الترحيل في الفترات المقفلة مبدئيا'),
  ('ledger.period.close', 'ledger', 'period', 'close', 'Soft-close and close periods', 'إقفال الفترات'),
  ('ledger.period.reopen', 'ledger', 'period', 'reopen', 'Reopen closed periods', 'إعادة فتح الفترات المقفلة'),
  ('ar.receipt.reverse', 'ar', 'receipt', 'reverse', 'Reverse receipts', 'عكس سندات القبض');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('accountant', 'Accountant', 'محاسب', 'Posts manual journals, issues invoices, records receipts, reads all finance data.', 'يرحل القيود اليدوية ويصدر الفواتير ويسجل سندات القبض ويقرأ كل البيانات المالية.'),
  ('finance_manager', 'Finance manager', 'مدير مالي', 'Everything an accountant does, plus approvals, posting rules, accounts and period close.', 'كل ما يفعله المحاسب مع الاعتمادات وقواعد الترحيل والحسابات وإقفال الفترات.');

insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module in ('ledger', 'ar') on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view' and module in ('ledger', 'ar') on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'accountant', key from core.permission where
    (module in ('ledger', 'ar') and action = 'view')
    or key in ('ledger.entry.create', 'ledger.entry.post_manual', 'ledger.deferral.create', 'ledger.deferral.edit',
               'ar.invoice.create', 'ar.invoice.edit', 'ar.receipt.create', 'ar.receipt.edit', 'ar.allocation.create', 'ar.allocation.edit',
               'masterdata.party.view', 'masterdata.product.view', 'org.business_line.view', 'org.cost_centre.view', 'org.project.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where module in ('ledger', 'ar')
    or key in ('masterdata.party.view', 'masterdata.product.view', 'org.business_line.view', 'org.cost_centre.view', 'org.project.view')
  on conflict do nothing;

commit;
