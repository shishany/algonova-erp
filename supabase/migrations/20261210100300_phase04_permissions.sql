-- Phase 04 · permissions and role templates for master data and operations. Forward-only.
-- The same list is declared in core/identity/src/permissions.ts; `pnpm test:db` fails when they differ.
begin;

insert into core.permission (key, module, object, action, name_en, name_ar)
select o.module || '.' || o.object || '.' || a.action, o.module, o.object, a.action,
       a.name_en || ' ' || o.name_en, a.name_ar || ' ' || o.name_ar
from (values
  ('core', 'company_currency', 'company currencies', 'عملات الشركة'),
  ('core', 'exchange_rate', 'exchange rates', 'أسعار الصرف'),
  ('org', 'business_line', 'business lines', 'خطوط الأعمال'),
  ('org', 'department', 'departments', 'الإدارات'),
  ('org', 'cost_centre', 'cost centres', 'مراكز التكلفة'),
  ('org', 'project', 'projects', 'المشاريع'),
  ('org', 'calendar', 'calendars', 'التقاويم'),
  ('masterdata', 'party', 'parties', 'الأطراف'),
  ('masterdata', 'party_group', 'party groups', 'مجموعات الأطراف'),
  ('masterdata', 'payment_terms', 'payment terms', 'شروط الدفع'),
  ('masterdata', 'party_bank_account', 'party bank accounts', 'الحسابات البنكية للأطراف'),
  ('masterdata', 'credit_limit', 'credit limits', 'حدود الائتمان'),
  ('masterdata', 'product', 'products and services', 'المنتجات والخدمات'),
  ('masterdata', 'product_category', 'product categories', 'تصنيفات المنتجات'),
  ('masterdata', 'price_list', 'price lists', 'قوائم الأسعار'),
  ('crm', 'lead', 'leads', 'العملاء المحتملون'),
  ('crm', 'deal', 'deals', 'الصفقات'),
  ('crm', 'activity', 'activities', 'الأنشطة'),
  ('crm', 'quotation', 'quotations', 'عروض الأسعار'),
  ('crm', 'config', 'CRM settings', 'إعدادات إدارة العملاء'),
  ('agreements', 'agreement', 'agreements', 'الاتفاقيات'),
  ('agreements', 'config', 'agreement settings', 'إعدادات الاتفاقيات'),
  ('work', 'request', 'requests', 'الطلبات'),
  ('work', 'job', 'jobs', 'المهام'),
  ('work', 'time_entry', 'time entries', 'سجلات الوقت'),
  ('work', 'billing', 'job billing and receipts', 'فوترة المهام والمقبوضات'),
  ('work', 'config', 'work settings', 'إعدادات العمل'),
  ('commission', 'plan', 'commission plans', 'خطط العمولات'),
  ('commission', 'line', 'commission lines', 'بنود العمولات'),
  ('commission', 'statement', 'commission statements', 'كشوف العمولات'),
  ('conformity', 'record', 'conformity records', 'سجلات المطابقة'),
  ('conformity', 'certificate', 'certificates', 'الشهادات'),
  ('conformity', 'config', 'conformity settings', 'إعدادات المطابقة'),
  ('conformity', 'reference', 'conformity reference data', 'بيانات المطابقة المرجعية')
) as o (module, object, name_en, name_ar)
cross join (values
  ('view', 'View', 'عرض'), ('create', 'Create', 'إنشاء'), ('edit', 'Edit', 'تعديل'), ('deactivate', 'Deactivate', 'إيقاف')
) as a (action, name_en, name_ar);

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('masterdata.party.merge', 'masterdata', 'party', 'merge', 'Merge parties', 'دمج الأطراف'),
  ('masterdata.party.view_sensitive', 'masterdata', 'party', 'view_sensitive', 'View sensitive party data', 'عرض بيانات الأطراف الحساسة'),
  ('masterdata.party_bank_account.confirm', 'masterdata', 'party_bank_account', 'confirm', 'Confirm party bank accounts', 'تأكيد الحسابات البنكية للأطراف'),
  ('crm.deal.move', 'crm', 'deal', 'move', 'Move deals between stages', 'نقل الصفقات بين المراحل'),
  ('agreements.agreement.approve', 'agreements', 'agreement', 'approve', 'Approve agreements', 'اعتماد الاتفاقيات'),
  ('commission.statement.approve', 'commission', 'statement', 'approve', 'Approve commission statements', 'اعتماد كشوف العمولات'),
  ('conformity.record.administer', 'conformity', 'record', 'administer', 'Administer verified conformity records', 'إدارة سجلات المطابقة الموثقة');

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('sales_user', 'Sales user', 'مستخدم المبيعات', 'Leads, deals, quotations, customers and agreements.', 'العملاء المحتملون والصفقات وعروض الأسعار والعملاء والاتفاقيات.'),
  ('operations_user', 'Operations user', 'مستخدم العمليات', 'Requests, jobs, time and conformity records.', 'الطلبات والمهام والوقت وسجلات المطابقة.'),
  ('finance_user', 'Finance user', 'مستخدم المالية', 'Rates, bank accounts, credit limits, billing, receipts and commission statements.', 'الأسعار والحسابات البنكية وحدود الائتمان والفوترة والمقبوضات وكشوف العمولات.'),
  ('master_data_steward', 'Master data steward', 'مسؤول البيانات الرئيسية', 'All party, product and organisation data; merges.', 'كل بيانات الأطراف والمنتجات والمنظمة والدمج.'),
  ('conformity_admin', 'Conformity administrator', 'مسؤول المطابقة', 'Verified conformity records and reference data.', 'سجلات المطابقة الموثقة والبيانات المرجعية.');

-- Administrator: everything. Auditor: every view. Staff: read the shared master data.
insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where module in ('core', 'org', 'masterdata', 'crm', 'agreements', 'work', 'commission', 'conformity')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where action = 'view' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'staff_member', key from core.permission where key in (
    'core.company_currency.view', 'core.exchange_rate.view', 'org.business_line.view', 'org.department.view', 'org.cost_centre.view',
    'org.project.view', 'org.calendar.view', 'masterdata.party.view', 'masterdata.product.view', 'masterdata.product_category.view')
  on conflict do nothing;

-- Sales: party and CRM work, agreements, referrals' read side.
insert into core.role_template_permission (template_code, permission_key)
  select 'sales_user', key from core.permission where
    (module in ('crm', 'agreements') and action in ('view', 'create', 'edit', 'move'))
    or key in ('masterdata.party.create', 'masterdata.party.edit', 'masterdata.party_group.view', 'masterdata.payment_terms.view',
               'masterdata.price_list.view', 'masterdata.credit_limit.view', 'commission.line.view', 'org.project.create', 'org.project.edit')
  on conflict do nothing;
-- Operations: requests, jobs, time, conformity records.
insert into core.role_template_permission (template_code, permission_key)
  select 'operations_user', key from core.permission where
    (module in ('work', 'conformity') and action in ('view', 'create', 'edit') and object <> 'config' and object <> 'billing')
    or key in ('work.billing.view', 'masterdata.price_list.view', 'agreements.agreement.view', 'masterdata.party.create', 'masterdata.party.edit')
  on conflict do nothing;
-- Finance: rates, bank accounts, credit, billing, commission.
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_user', key from core.permission where
    module in ('commission') or object in ('exchange_rate', 'company_currency', 'party_bank_account', 'credit_limit', 'billing', 'payment_terms')
    or key in ('masterdata.party.view_sensitive', 'masterdata.party.edit', 'masterdata.price_list.view', 'work.job.view', 'work.request.view', 'agreements.agreement.view')
  on conflict do nothing;
-- Steward: all master data and organisation.
insert into core.role_template_permission (template_code, permission_key)
  select 'master_data_steward', key from core.permission where module in ('masterdata', 'org') or key in ('core.company_currency.view', 'core.exchange_rate.view')
  on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'conformity_admin', key from core.permission where module = 'conformity' or key in ('work.job.view', 'work.request.view')
  on conflict do nothing;

commit;
