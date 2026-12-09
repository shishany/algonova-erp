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
];

export const PERMISSION_KEYS = PERMISSIONS.map((p) => p.key);
