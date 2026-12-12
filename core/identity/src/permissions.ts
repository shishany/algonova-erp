/**
 * The permission catalogue for phase 02, declared in code. The database holds the same list in `core.permission`;
 * `pnpm test:db` fails when they differ. Code checks permissions, never role names.
 */
export interface PermissionDef {
  key: string;
  nameEn: string;
  nameAr: string;
  sensitive?: boolean;
}

const objects = [
  { module: 'core', object: 'branch', en: 'branches', ar: 'الفروع' },
  { module: 'core', object: 'config', en: 'configuration', ar: 'الإعدادات' },
  { module: 'identity', object: 'membership', en: 'memberships', ar: 'العضويات' },
  { module: 'identity', object: 'role', en: 'roles', ar: 'الأدوار' },
  // Phase 03 engine (migration 20261209110400).
  { module: 'meta', object: 'change_set', en: 'screen change sets', ar: 'مجموعات تغيير الشاشات' },
  { module: 'meta', object: 'saved_view', en: 'saved views', ar: 'العروض المحفوظة' },
  { module: 'numbering', object: 'series', en: 'numbering series', ar: 'سلاسل الترقيم' },
  { module: 'numbering', object: 'counter', en: 'numbering counters', ar: 'عدادات الترقيم' },
  { module: 'numbering', object: 'number_log', en: 'the number log', ar: 'سجل الأرقام' },
  { module: 'numbering', object: 'gap', en: 'numbering gaps', ar: 'فجوات الترقيم' },
  { module: 'workflow', object: 'definition', en: 'workflows', ar: 'مسارات العمل' },
  { module: 'workflow', object: 'version', en: 'workflow versions', ar: 'نسخ مسارات العمل' },
  { module: 'workflow', object: 'instance', en: 'approvals', ar: 'الاعتمادات' },
  { module: 'workflow', object: 'step_run', en: 'approval steps', ar: 'خطوات الاعتماد' },
  { module: 'workflow', object: 'task', en: 'approval tasks', ar: 'مهام الاعتماد' },
  { module: 'workflow', object: 'substitution', en: 'substitutions', ar: 'التفويضات' },
  { module: 'workflow', object: 'team', en: 'workflow teams', ar: 'فرق مسارات العمل' },
  { module: 'workflow', object: 'sla_policy', en: 'approval deadlines', ar: 'مواعيد الاعتماد' },
  { module: 'collab', object: 'comment', en: 'comments', ar: 'التعليقات' },
  { module: 'collab', object: 'note', en: 'notes', ar: 'الملاحظات' },
  { module: 'collab', object: 'attachment', en: 'attachments', ar: 'المرفقات' },
  { module: 'collab', object: 'follower', en: 'followers', ar: 'المتابعون' },
  { module: 'notify', object: 'rule', en: 'notification rules', ar: 'قواعد الإشعارات' },
  { module: 'notify', object: 'template', en: 'notification templates', ar: 'قوالب الإشعارات' },
  { module: 'notify', object: 'preference', en: 'notification preferences', ar: 'تفضيلات الإشعارات' },
  { module: 'notify', object: 'message', en: 'notifications', ar: 'الإشعارات' },
  { module: 'sample', object: 'purchase_request', en: 'purchase requests', ar: 'طلبات الشراء' },
  // Phase 04 master data and operations (migration 20261210100300).
  { module: 'core', object: 'company_currency', en: 'company currencies', ar: 'عملات الشركة' },
  { module: 'core', object: 'exchange_rate', en: 'exchange rates', ar: 'أسعار الصرف' },
  { module: 'org', object: 'business_line', en: 'business lines', ar: 'خطوط الأعمال' },
  { module: 'org', object: 'department', en: 'departments', ar: 'الإدارات' },
  { module: 'org', object: 'cost_centre', en: 'cost centres', ar: 'مراكز التكلفة' },
  { module: 'org', object: 'project', en: 'projects', ar: 'المشاريع' },
  { module: 'org', object: 'calendar', en: 'calendars', ar: 'التقاويم' },
  { module: 'masterdata', object: 'party', en: 'parties', ar: 'الأطراف' },
  { module: 'masterdata', object: 'party_group', en: 'party groups', ar: 'مجموعات الأطراف' },
  { module: 'masterdata', object: 'payment_terms', en: 'payment terms', ar: 'شروط الدفع' },
  {
    module: 'masterdata',
    object: 'party_bank_account',
    en: 'party bank accounts',
    ar: 'الحسابات البنكية للأطراف',
  },
  { module: 'masterdata', object: 'credit_limit', en: 'credit limits', ar: 'حدود الائتمان' },
  { module: 'masterdata', object: 'product', en: 'products and services', ar: 'المنتجات والخدمات' },
  { module: 'masterdata', object: 'product_category', en: 'product categories', ar: 'تصنيفات المنتجات' },
  { module: 'masterdata', object: 'price_list', en: 'price lists', ar: 'قوائم الأسعار' },
  { module: 'crm', object: 'lead', en: 'leads', ar: 'العملاء المحتملون' },
  { module: 'crm', object: 'deal', en: 'deals', ar: 'الصفقات' },
  { module: 'crm', object: 'activity', en: 'activities', ar: 'الأنشطة' },
  { module: 'crm', object: 'quotation', en: 'quotations', ar: 'عروض الأسعار' },
  { module: 'crm', object: 'config', en: 'CRM settings', ar: 'إعدادات إدارة العملاء' },
  { module: 'agreements', object: 'agreement', en: 'agreements', ar: 'الاتفاقيات' },
  { module: 'agreements', object: 'config', en: 'agreement settings', ar: 'إعدادات الاتفاقيات' },
  { module: 'work', object: 'request', en: 'requests', ar: 'الطلبات' },
  { module: 'work', object: 'job', en: 'jobs', ar: 'المهام' },
  { module: 'work', object: 'time_entry', en: 'time entries', ar: 'سجلات الوقت' },
  { module: 'work', object: 'billing', en: 'job billing and receipts', ar: 'فوترة المهام والمقبوضات' },
  { module: 'work', object: 'config', en: 'work settings', ar: 'إعدادات العمل' },
  { module: 'commission', object: 'plan', en: 'commission plans', ar: 'خطط العمولات' },
  { module: 'commission', object: 'line', en: 'commission lines', ar: 'بنود العمولات' },
  { module: 'commission', object: 'statement', en: 'commission statements', ar: 'كشوف العمولات' },
  { module: 'conformity', object: 'record', en: 'conformity records', ar: 'سجلات المطابقة' },
  { module: 'conformity', object: 'certificate', en: 'certificates', ar: 'الشهادات' },
  { module: 'conformity', object: 'config', en: 'conformity settings', ar: 'إعدادات المطابقة' },
  {
    module: 'conformity',
    object: 'reference',
    en: 'conformity reference data',
    ar: 'بيانات المطابقة المرجعية',
  },
  // Phase 05 finance (migration 20261211100100).
  { module: 'ledger', object: 'group_account', en: 'group accounts', ar: 'الحسابات المجمعة' },
  { module: 'ledger', object: 'account', en: 'accounts', ar: 'الحسابات' },
  { module: 'ledger', object: 'journal_type', en: 'journal types', ar: 'أنواع القيود' },
  { module: 'ledger', object: 'setting', en: 'ledger settings', ar: 'إعدادات الأستاذ' },
  { module: 'ledger', object: 'posting_rule', en: 'posting rules', ar: 'قواعد الترحيل' },
  { module: 'ledger', object: 'period', en: 'periods', ar: 'الفترات' },
  { module: 'ledger', object: 'entry', en: 'journal entries', ar: 'قيود اليومية' },
  { module: 'ledger', object: 'deferral', en: 'deferral schedules', ar: 'جداول التأجيل' },
  { module: 'ar', object: 'invoice', en: 'invoices', ar: 'الفواتير' },
  { module: 'ar', object: 'receipt', en: 'receipts', ar: 'سندات القبض' },
  { module: 'ar', object: 'allocation', en: 'receipt allocations', ar: 'تخصيص سندات القبض' },
  { module: 'tax', object: 'filing_profile', en: 'VAT filing profiles', ar: 'ملفات تقديم الإقرار' },
  { module: 'tax', object: 'return_period', en: 'VAT return periods', ar: 'فترات الإقرار الضريبي' },
  { module: 'tax', object: 'register_row', en: 'tax register lines', ar: 'سطور سجل الضريبة' },
  { module: 'tax', object: 'return_box_value', en: 'return box figures', ar: 'أرقام خانات الإقرار' },
  { module: 'tax', object: 'adjustment', en: 'tax adjustments', ar: 'التسويات الضريبية' },
  { module: 'tax', object: 'recovery_factor', en: 'recovery factors', ar: 'نسب الاسترداد' },
] as const;

const actions = [
  { action: 'view', en: 'View', ar: 'عرض' },
  { action: 'create', en: 'Create', ar: 'إنشاء' },
  { action: 'edit', en: 'Edit', ar: 'تعديل' },
  { action: 'deactivate', en: 'Deactivate', ar: 'إيقاف' },
] as const;

export const PERMISSIONS: readonly PermissionDef[] = [
  ...objects.flatMap((o) =>
    actions.map((a) => ({
      key: `${o.module}.${o.object}.${a.action}`,
      nameEn: `${a.en} ${o.en}`,
      nameAr: `${a.ar} ${o.ar}`,
    })),
  ),
  { key: 'core.company.view', nameEn: 'View company details', nameAr: 'عرض بيانات الشركة' },
  { key: 'audit.log.view', nameEn: 'View the audit log', nameAr: 'عرض سجل التدقيق' },
  { key: 'numbering.gap.explain', nameEn: 'Explain numbering gaps', nameAr: 'تفسير فجوات الترقيم' },
  { key: 'numbering.counter.adjust', nameEn: 'Adjust numbering counters', nameAr: 'تعديل عدادات الترقيم' },
  { key: 'workflow.definition.publish', nameEn: 'Publish workflows', nameAr: 'نشر مسارات العمل' },
  {
    key: 'workflow.instance.administer',
    nameEn: 'Administer running approvals',
    nameAr: 'إدارة الاعتمادات الجارية',
  },
  { key: 'workflow.task.act', nameEn: 'Act on approval tasks', nameAr: 'اتخاذ إجراء على مهام الاعتماد' },
  { key: 'meta.change_set.publish', nameEn: 'Publish screen changes', nameAr: 'نشر تغييرات الشاشات' },
  { key: 'masterdata.party.merge', nameEn: 'Merge parties', nameAr: 'دمج الأطراف' },
  {
    key: 'masterdata.party.view_sensitive',
    nameEn: 'View sensitive party data',
    nameAr: 'عرض بيانات الأطراف الحساسة',
  },
  {
    key: 'masterdata.party_bank_account.confirm',
    nameEn: 'Confirm party bank accounts',
    nameAr: 'تأكيد الحسابات البنكية للأطراف',
  },
  { key: 'crm.deal.move', nameEn: 'Move deals between stages', nameAr: 'نقل الصفقات بين المراحل' },
  { key: 'agreements.agreement.approve', nameEn: 'Approve agreements', nameAr: 'اعتماد الاتفاقيات' },
  {
    key: 'commission.statement.approve',
    nameEn: 'Approve commission statements',
    nameAr: 'اعتماد كشوف العمولات',
  },
  {
    key: 'conformity.record.administer',
    nameEn: 'Administer verified conformity records',
    nameAr: 'إدارة سجلات المطابقة الموثقة',
  },
  { key: 'ledger.entry.post_manual', nameEn: 'Post manual journals', nameAr: 'ترحيل قيود يدوية' },
  {
    key: 'ledger.entry.approve',
    nameEn: 'Approve large manual journals',
    nameAr: 'اعتماد القيود اليدوية الكبيرة',
  },
  { key: 'ledger.entry.reverse', nameEn: 'Reverse journal entries', nameAr: 'عكس قيود اليومية' },
  {
    key: 'ledger.period.post_soft_closed',
    nameEn: 'Post into soft-closed periods',
    nameAr: 'الترحيل في الفترات المقفلة مبدئيا',
  },
  { key: 'ledger.period.close', nameEn: 'Soft-close and close periods', nameAr: 'إقفال الفترات' },
  { key: 'ledger.period.reopen', nameEn: 'Reopen closed periods', nameAr: 'إعادة فتح الفترات المقفلة' },
  { key: 'ar.receipt.reverse', nameEn: 'Reverse receipts', nameAr: 'عكس سندات القبض' },
  { key: 'consol.group.view', nameEn: 'See the Group context', nameAr: 'عرض سياق المجموعة' },
  {
    key: 'consol.group.drill',
    nameEn: 'Drill from group figures to entries',
    nameAr: 'التعمق من أرقام المجموعة إلى القيود',
  },
  { key: 'tax.return_period.prepare', nameEn: 'Prepare the VAT return', nameAr: 'إعداد الإقرار الضريبي' },
  {
    key: 'tax.return_period.file',
    nameEn: 'Record the VAT return as filed and settle it',
    nameAr: 'تسجيل تقديم الإقرار وتسويته',
  },
];

export const PERMISSION_KEYS = PERMISSIONS.map((p) => p.key);
