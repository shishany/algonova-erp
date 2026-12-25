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
  // Navigation shell (migration 20261214100000): every role manages its holder's own favorites.
  { module: 'core', object: 'favorite', en: 'favorites', ar: 'المفضلة' },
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
 track-d-engine
 track-d-engine
  // Data import (migration 20261229100000): staged jobs, rows, errors and links share one object.
  { module: 'integration', object: 'import_job', en: 'data import jobs', ar: 'مهام استيراد البيانات' },

 track-d-gateway

 main
  // API gateway (migration 20261229110000): clients and their keys share one object.
  { module: 'integration', object: 'api_client', en: 'API clients and keys', ar: 'عملاء الواجهة ومفاتيحها' },

  // Integration hub (migration 20261229120000).
  { module: 'integration', object: 'connection', en: 'connections', ar: 'الاتصالات' },
  { module: 'integration', object: 'provider_approval', en: 'provider approvals', ar: 'موافقات المزودين' },
 track-d-engine
 main
 main

 main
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
  // Phase 05 · payables, first slice (migration 20261222100000).
  { module: 'ap', object: 'bill', en: 'vendor bills', ar: 'فواتير الموردين' },
  { module: 'ap', object: 'payment', en: 'payments', ar: 'المدفوعات' },
  { module: 'ap', object: 'allocation', en: 'payment allocations', ar: 'تخصيص المدفوعات' },
  // Phase 05 · cheques, custody and claims (migration 20261223100000).
  { module: 'bank', object: 'cheque_book', en: 'cheque books', ar: 'دفاتر الشيكات' },
  { module: 'bank', object: 'issued_cheque', en: 'issued cheques', ar: 'الشيكات الصادرة' },
  { module: 'bank', object: 'guarantee', en: 'letters of guarantee', ar: 'خطابات الضمان' },
  { module: 'ap', object: 'custody_account', en: 'custody accounts', ar: 'حسابات العهد' },
  { module: 'ap', object: 'claim', en: 'expense claims', ar: 'مطالبات المصروفات' },
  { module: 'bank', object: 'account', en: 'bank and cash accounts', ar: 'الحسابات البنكية والنقدية' },
  { module: 'bank', object: 'account_detail', en: 'bank account details', ar: 'تفاصيل الحسابات البنكية' },
  { module: 'bank', object: 'format_mapping', en: 'statement formats', ar: 'صيغ كشوف الحساب' },
  { module: 'bank', object: 'statement', en: 'bank statements', ar: 'كشوف الحساب البنكية' },
  { module: 'bank', object: 'statement_line', en: 'statement lines', ar: 'حركات كشف الحساب' },
  { module: 'bank', object: 'line_match', en: 'bank matches', ar: 'المطابقات البنكية' },
  { module: 'bank', object: 'reconciliation', en: 'bank reconciliations', ar: 'التسويات البنكية' },
  { module: 'bank', object: 'transfer', en: 'transfers', ar: 'التحويلات' },
  { module: 'bank', object: 'cheque', en: 'cheques', ar: 'الشيكات' },
  { module: 'bank', object: 'forecast_item', en: 'forecast items', ar: 'بنود التدفق المتوقع' },
  { module: 'bank', object: 'setting', en: 'cash settings', ar: 'إعدادات النقد' },
  { module: 'tax', object: 'filing_profile', en: 'VAT filing profiles', ar: 'ملفات تقديم الإقرار' },
  { module: 'tax', object: 'return_period', en: 'VAT return periods', ar: 'فترات الإقرار الضريبي' },
  { module: 'tax', object: 'register_row', en: 'tax register lines', ar: 'سطور سجل الضريبة' },
  { module: 'tax', object: 'return_box_value', en: 'return box figures', ar: 'أرقام خانات الإقرار' },
  { module: 'tax', object: 'adjustment', en: 'tax adjustments', ar: 'التسويات الضريبية' },
  { module: 'tax', object: 'recovery_factor', en: 'recovery factors', ar: 'نسب الاسترداد' },
  // Consolidation foundations (migration 20261221100000).
  {
    module: 'consol',
    object: 'perimeter',
    en: 'the group perimeter and settings',
    ar: 'نطاق التوحيد وإعداداته',
  },
  {
    module: 'consol',
    object: 'partner_account',
    en: 'intercompany partner accounts',
    ar: 'حسابات الأطراف البينية',
  },
  { module: 'consol', object: 'elimination_rule', en: 'elimination rules', ar: 'قواعد الاستبعاد' },
  { module: 'consol', object: 'version', en: 'consolidation versions', ar: 'نسخ التوحيد' },
  // Budgets and fixed assets (migration 20261226100000).
  { module: 'budget', object: 'budget', en: 'budgets', ar: 'الموازنات' },
  { module: 'budget', object: 'version', en: 'budget versions', ar: 'إصدارات الموازنة' },
  { module: 'budget', object: 'line', en: 'budget lines', ar: 'بنود الموازنة' },
  {
    module: 'budget',
    object: 'control_setting',
    en: 'budget control settings',
    ar: 'إعدادات رقابة الموازنة',
  },
  { module: 'budget', object: 'exception', en: 'budget exceptions', ar: 'استثناءات الموازنة' },
  { module: 'assets', object: 'category', en: 'asset categories', ar: 'فئات الأصول' },
  // Report and print service (migration 20261230100000).
  { module: 'reporting', object: 'stored_file', en: 'stored documents', ar: 'المستندات المحفوظة' },
  { module: 'reporting', object: 'snapshot', en: 'document snapshots', ar: 'لقطات المستندات' },
  { module: 'reporting', object: 'print_log', en: 'the print log', ar: 'سجل الطباعة' },
  // Report and print designer, slice b (migration 20261231100000).
  { module: 'reporting', object: 'template', en: 'print templates', ar: 'قوالب الطباعة' },
  { module: 'reporting', object: 'brand_profile', en: 'brand profiles', ar: 'الهويات البصرية' },
  { module: 'reporting', object: 'brand_asset', en: 'brand images', ar: 'صور الهوية البصرية' },
  { module: 'assets', object: 'asset', en: 'fixed assets', ar: 'الأصول الثابتة' },
  { module: 'assets', object: 'depreciation', en: 'depreciation runs', ar: 'تشغيلات الإهلاك' },
  { module: 'assets', object: 'revaluation', en: 'asset revaluations', ar: 'إعادة تقييم الأصول' },
  { module: 'assets', object: 'transfer', en: 'asset transfers', ar: 'تحويلات الأصول' },
  { module: 'assets', object: 'disposal', en: 'asset disposals', ar: 'استبعاد الأصول' },
  { module: 'assets', object: 'handover', en: 'asset handovers', ar: 'تسليم الأصول' },
  { module: 'assets', object: 'count', en: 'asset counts', ar: 'جرد الأصول' },
  // Financial statements and the close (migration 20261227100000).
  { module: 'statements', object: 'definition', en: 'statement definitions', ar: 'تعريفات القوائم' },
  { module: 'statements', object: 'run_log', en: 'statement runs', ar: 'تشغيلات القوائم' },
  { module: 'statements', object: 'checklist', en: 'close checklists', ar: 'قوائم الإقفال' },
  { module: 'statements', object: 'signoff', en: 'close sign-offs', ar: 'اعتمادات الإقفال' },
  { module: 'statements', object: 'pack', en: 'statement packs', ar: 'حزم القوائم' },
  { module: 'statements', object: 'scope', en: 'business line scopes', ar: 'نطاقات خطوط الأعمال' },

  // People: employees and contracts (migration 20261230100000).
  { module: 'hr', object: 'employee', en: 'employees', ar: 'الموظفين' },
  { module: 'hr', object: 'assignment', en: 'assignments', ar: 'التكليفات الوظيفية' },
  { module: 'hr', object: 'position', en: 'positions', ar: 'الوظائف' },
  { module: 'hr', object: 'grade', en: 'grades', ar: 'الدرجات' },
  { module: 'hr', object: 'contract', en: 'contracts', ar: 'العقود' },
  { module: 'hr', object: 'document', en: 'employee documents', ar: 'وثائق الموظفين' },
  { module: 'hr', object: 'setting', en: 'HR settings', ar: 'إعدادات الموارد البشرية' },

  // Credit management and collections (migrations 20261229100000 and 20261229100100).
  { module: 'credit', object: 'config', en: 'credit configuration', ar: 'إعدادات الائتمان' },
  { module: 'credit', object: 'check', en: 'credit checks', ar: 'الفحوصات الائتمانية' },
  { module: 'credit', object: 'limit_request', en: 'limit requests', ar: 'طلبات الحد الائتماني' },
  { module: 'credit', object: 'exception', en: 'credit exceptions', ar: 'الاستثناءات الائتمانية' },
  { module: 'credit', object: 'block', en: 'credit blocks', ar: 'الإيقافات الائتمانية' },
  { module: 'credit', object: 'cover', en: 'credit cover', ar: 'الضمانات الائتمانية' },
  { module: 'credit', object: 'rating', en: 'risk ratings', ar: 'تصنيفات المخاطر' },
  { module: 'collections', object: 'config', en: 'collections configuration', ar: 'إعدادات التحصيل' },
  { module: 'collections', object: 'account', en: 'collection accounts', ar: 'حسابات التحصيل' },
  { module: 'collections', object: 'contact', en: 'collection contacts', ar: 'تواصل التحصيل' },
  { module: 'collections', object: 'reminder', en: 'reminders', ar: 'التذكيرات' },
  { module: 'collections', object: 'promise', en: 'promises to pay', ar: 'وعود السداد' },
  { module: 'collections', object: 'dispute', en: 'dispute cases', ar: 'حالات النزاع' },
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
 track-d-engine
  { key: 'masterdata.party.import', nameEn: 'Import parties', nameAr: 'استيراد الأطراف' },
  {
    key: 'masterdata.product.import',
    nameEn: 'Import products and services',
    nameAr: 'استيراد المنتجات والخدمات',
  },
  {
    key: 'integration.opening.load',
    nameEn: 'Load opening balances',
    nameAr: 'تحميل الأرصدة الافتتاحية',

  { key: 'integration.connection.go_live', nameEn: 'Set a connection live', nameAr: 'تشغيل الاتصال الفعلي' },
  {
    key: 'integration.connection.approve_live',
    nameEn: 'Second approval to set a connection live',
    nameAr: 'الموافقة الثانية على التشغيل الفعلي',
 main
  },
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
  { key: 'ap.payment.reverse', nameEn: 'Reverse payments', nameAr: 'عكس المدفوعات' },
  { key: 'consol.group.view', nameEn: 'See the Group context', nameAr: 'عرض سياق المجموعة' },
  {
    key: 'consol.group.drill',
    nameEn: 'Drill from group figures to entries',
    nameAr: 'التعمق من أرقام المجموعة إلى القيود',
  },
  {
    key: 'consol.intercompany.view',
    nameEn: 'View intercompany transactions',
    nameAr: 'عرض المعاملات بين الشركات',
  },
  {
    key: 'consol.intercompany.create',
    nameEn: 'Offer a mirror of intercompany transactions',
    nameAr: 'عرض نسخة مقابلة من المعاملات بين الشركات',
  },
  {
    key: 'consol.intercompany.edit',
    nameEn: 'Accept the mirror of intercompany transactions',
    nameAr: 'قبول النسخة المقابلة من المعاملات بين الشركات',
  },
  {
    key: 'consol.intercompany.deactivate',
    nameEn: 'Deactivate intercompany transactions',
    nameAr: 'إيقاف المعاملات بين الشركات',
  },
  {
    key: 'consol.intercompany.reconcile',
    nameEn: 'Reconcile intercompany differences',
    nameAr: 'تسوية فروقات المعاملات بين الشركات',
  },
  { key: 'consol.run.execute', nameEn: 'Run the consolidation', nameAr: 'تنفيذ التوحيد' },
  {
    key: 'consol.run.signoff',
    nameEn: 'Sign off or force a consolidation run',
    nameAr: 'اعتماد أو فرض تنفيذ التوحيد',
  },
  { key: 'tax.return_period.prepare', nameEn: 'Prepare the VAT return', nameAr: 'إعداد الإقرار الضريبي' },
  {
    key: 'tax.return_period.file',
    nameEn: 'Record the VAT return as filed and settle it',
    nameAr: 'تسجيل تقديم الإقرار وتسويته',
  },
  {
    key: 'bank.reconciliation.sign_off',
    nameEn: 'Sign off bank reconciliations',
    nameAr: 'اعتماد التسويات البنكية',
  },
  { key: 'bank.transfer.approve', nameEn: 'Approve large transfers', nameAr: 'اعتماد التحويلات الكبيرة' },
  {
    key: 'ap.claim.approve_manager',
    nameEn: 'Approve expense claims as line manager',
    nameAr: 'اعتماد مطالبات المصروفات كمدير مباشر',
  },
  {
    key: 'ap.claim.approve_finance',
    nameEn: 'Approve expense claims as finance',
    nameAr: 'اعتماد مطالبات المصروفات ماليا',
  },
  { key: 'ap.custody_account.fund', nameEn: 'Fund custody accounts', nameAr: 'تمويل حسابات العهد' },
  { key: 'ap.custody_account.spend', nameEn: 'Record custody spending', nameAr: 'تسجيل الصرف من العهدة' },
  { key: 'ap.custody_account.settle', nameEn: 'Settle custody accounts', nameAr: 'تسوية حسابات العهد' },
  {
    key: 'budget.line.view_own',
    nameEn: "View own cost centres' budget lines",
    nameAr: 'عرض بنود موازنة مراكز تكلفتي',
  },
  {
    key: 'budget.line.create_own',
    nameEn: 'Create budget lines for own cost centres',
    nameAr: 'إنشاء بنود موازنة لمراكز تكلفتي',
  },
  {
    key: 'budget.line.edit_own',
    nameEn: 'Edit budget lines of own cost centres',
    nameAr: 'تعديل بنود موازنة مراكز تكلفتي',
  },
  { key: 'budget.version.approve', nameEn: 'Approve budget versions', nameAr: 'اعتماد إصدارات الموازنة' },
  {
    key: 'budget.exception.approve',
    nameEn: 'Approve budget exceptions',
    nameAr: 'اعتماد استثناءات الموازنة',
  },
  { key: 'assets.asset.activate', nameEn: 'Activate fixed assets', nameAr: 'تفعيل الأصول الثابتة' },
  { key: 'assets.depreciation.run', nameEn: 'Run depreciation', nameAr: 'تشغيل الإهلاك' },
  { key: 'assets.depreciation.reverse', nameEn: 'Reverse depreciation runs', nameAr: 'عكس تشغيلات الإهلاك' },
  {
    key: 'assets.revaluation.approve',
    nameEn: 'Approve asset revaluations',
    nameAr: 'اعتماد إعادة تقييم الأصول',
  },
  { key: 'assets.disposal.approve', nameEn: 'Approve asset disposals', nameAr: 'اعتماد استبعاد الأصول' },
  { key: 'statements.run.execute', nameEn: 'Run financial statements', nameAr: 'تشغيل القوائم المالية' },
  {
    key: 'statements.run.business_line',
    nameEn: 'Run statements for own business lines',
    nameAr: 'تشغيل القوائم لخطوط أعمالي',
  },
  { key: 'statements.check.accept', nameEn: 'Accept a failing close check', nameAr: 'قبول فحص إقفال فاشل' },
  {
    key: 'statements.close.execute',
    nameEn: 'Soft-close and close the month',
    nameAr: 'الإقفال المبدئي والنهائي للشهر',
  },
  {
    key: 'statements.signoff.sign_ledger',
    nameEn: 'Sign off the ledger area',
    nameAr: 'اعتماد منطقة دفتر الأستاذ',
  },
  {
    key: 'statements.signoff.sign_ar',
    nameEn: 'Sign off the receivables area',
    nameAr: 'اعتماد منطقة الذمم المدينة',
  },
  {
    key: 'statements.signoff.sign_ap',
    nameEn: 'Sign off the payables area',
    nameAr: 'اعتماد منطقة الذمم الدائنة',
  },
  { key: 'statements.signoff.sign_banks', nameEn: 'Sign off the banks area', nameAr: 'اعتماد منطقة البنوك' },
  {
    key: 'statements.signoff.sign_assets',
    nameEn: 'Sign off the assets area',
    nameAr: 'اعتماد منطقة الأصول',
  },
  { key: 'statements.signoff.sign_tax', nameEn: 'Sign off the tax area', nameAr: 'اعتماد منطقة الضريبة' },

  {
    key: 'hr.employee.view_identity',
    nameEn: 'View employee identity numbers',
    nameAr: 'عرض أرقام هوية الموظفين',
    sensitive: true,
  },
  { key: 'hr.employee.view_own', nameEn: 'View own employee record', nameAr: 'عرض سجلي الوظيفي' },
  {
    key: 'hr.employee.view_team',
    nameEn: 'View the reduced card of the team',
    nameAr: 'عرض البطاقة المختصرة للفريق',
  },
  { key: 'hr.employee.approve', nameEn: 'Approve employee activation', nameAr: 'اعتماد تفعيل الموظفين' },
  { key: 'hr.contract.approve', nameEn: 'Approve contract changes', nameAr: 'اعتماد تعديلات العقود' },
  { key: 'hr.salary.view', nameEn: 'View employee pay', nameAr: 'عرض أجور الموظفين', sensitive: true },
  {
    key: 'hr.health.view',
    nameEn: 'View health-restricted attachments',
    nameAr: 'عرض المرفقات الصحية المقيدة',
    sensitive: true,
  },
  {
    key: 'hr.access_log.view',
    nameEn: 'View the access log of sensitive HR data',
    nameAr: 'عرض سجل الاطلاع على بيانات الموارد البشرية الحساسة',
  },

  {
    key: 'credit.limit_request.approve',
    nameEn: 'Approve limit requests',
    nameAr: 'اعتماد طلبات الحد الائتماني',
  },
  {
    key: 'credit.exception.approve',
    nameEn: 'Approve credit exceptions',
    nameAr: 'اعتماد الاستثناءات الائتمانية',
  },
  {
    key: 'credit.exception.approve_standing',
    nameEn: 'Approve standing credit exceptions',
    nameAr: 'اعتماد الاستثناءات الائتمانية الدائمة',
  },
  {
    key: 'credit.block.confirm',
    nameEn: 'Confirm credit block proposals',
    nameAr: 'تأكيد مقترحات الإيقاف الائتماني',
  },
  { key: 'credit.block.release', nameEn: 'Release credit blocks', nameAr: 'رفع الإيقاف الائتماني' },
  { key: 'collections.account.reassign', nameEn: 'Reassign collectors', nameAr: 'إعادة تعيين المحصلين' },
  {
    key: 'collections.promise.approve_far',
    nameEn: 'Approve promises beyond the dated limit',
    nameAr: 'اعتماد وعود تتجاوز الحد المحدد',
  },
  {
    key: 'collections.step.run',
    nameEn: 'Run collection steps and checks',
    nameAr: 'تشغيل خطوات التحصيل والفحوصات',
  },
  // Multi-currency revaluation (migration 20261231110000).
  { key: 'ledger.revaluation.view', nameEn: 'View currency revaluations', nameAr: 'عرض إعادة تقييم العملات' },
  {
    key: 'ledger.revaluation.create',
    nameEn: 'Run and reverse currency revaluations',
    nameAr: 'تشغيل وعكس إعادة تقييم العملات',
  },
  {
    key: 'ledger.revaluation.edit',
    nameEn: 'Mark currency revaluations as reversed',
    nameAr: 'تعليم إعادة تقييم العملات كمعكوسة',
  },
  // Printing (migration 20261230100000): who may print which finance document, through the one print path.
  {
    key: 'ar.invoice.print',
    nameEn: 'Print invoices and credit notes',
    nameAr: 'طباعة الفواتير وإشعارات الدائن',
  },
  { key: 'ar.receipt.print', nameEn: 'Print receipts', nameAr: 'طباعة سندات القبض' },
  { key: 'ar.statement.print', nameEn: 'Print statements of account', nameAr: 'طباعة كشوف الحساب' },
  { key: 'ap.payment.print', nameEn: 'Print payment vouchers', nameAr: 'طباعة سندات الصرف' },
  // Designing and publishing print templates (migration 20261231100000).
  { key: 'reporting.template.design', nameEn: 'Design print templates', nameAr: 'تصميم قوالب الطباعة' },
  { key: 'reporting.template.publish', nameEn: 'Publish print templates', nameAr: 'نشر قوالب الطباعة' },
];

export const PERMISSION_KEYS = PERMISSIONS.map((p) => p.key);
