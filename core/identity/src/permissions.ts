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
];

export const PERMISSION_KEYS = PERMISSIONS.map((p) => p.key);
