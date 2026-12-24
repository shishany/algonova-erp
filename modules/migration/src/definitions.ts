import { canonicalJson, type CommandContext, type CommandDefinition } from '@algonova/kernel';
import { createParty, createProduct, ROLES, rows } from '@algonova/masterdata';
import { createHash } from 'node:crypto';
import { cleanText, westernDigits, writeCsv } from './csv';

// The import definition each entity declares (data-import.md §4.1): key, importable fields, how a cell is read and which
// command loads the row. The engine holds no business rule of its own (§6 rule 1): it reads, checks shape and references,
// and hands a clean input to the entity's command.

export interface Bilingual {
  en: string;
  ar: string;
}

export const MESSAGES = {
  required: { en: 'A value is required', ar: 'القيمة مطلوبة' },
  invalid_value: { en: 'The value is not one of the accepted values', ar: 'القيمة ليست من القيم المقبولة' },
  name_required: {
    en: 'A name in English or Arabic is required',
    ar: 'مطلوب اسم بالإنجليزية أو بالعربية',
  },
  unknown_reference: {
    en: 'No record with this code exists; nothing is created on the side',
    ar: 'لا يوجد سجل بهذا الرمز؛ لا يتم إنشاء شيء جانبي',
  },
  duplicate_in_file: {
    en: 'The same external id appears earlier in this file',
    ar: 'المعرف الخارجي نفسه ظهر سابقا في هذا الملف',
  },
  exists_create_only: {
    en: 'The record already exists and the mode is create only',
    ar: 'السجل موجود والنمط هو الإنشاء فقط',
  },
  missing_update_only: {
    en: 'The record does not exist and the mode is update only',
    ar: 'السجل غير موجود والنمط هو التحديث فقط',
  },
  command_refused: { en: 'The record was refused', ar: 'تم رفض السجل' },
  language_assumed: {
    en: 'Language not in the file; Arabic assumed',
    ar: 'اللغة غير موجودة في الملف؛ تم افتراض العربية',
  },
} as const satisfies Record<string, Bilingual>;
export type MessageCode = keyof typeof MESSAGES;

export interface RowIssue {
  field: string | null;
  code: MessageCode | string;
  severity: 'error' | 'warning' | 'assumption';
  category?: string;
  messageEn?: string;
  messageAr?: string;
  original?: string;
}

export interface ImportField {
  key: string;
  labelEn: string;
  labelAr: string;
  required?: boolean;
  /** The accepted values, shown in the template. */
  values?: readonly string[];
}

export interface Normalised {
  values: Record<string, unknown>;
  issues: RowIssue[];
}

export interface ImportDefinition {
  entity: string;
  titleEn: string;
  titleAr: string;
  /** Load order among entities: parties and products first (§4.1, decision 5). */
  loadOrder: number;
  /** The right needed on the entity itself, in addition to the right to create it by hand (§6 rule 6). */
  importPermission: string;
  /** The natural key is the external id column (the conservative choice; recorded as a decision). */
  fields: readonly ImportField[];
  /** Pure: reads one raw row. */
  normalise(raw: Record<string, string>): Normalised;
  /** References to other records, by code within the company; never creates one. */
  resolve?(
    ctx: Pick<CommandContext, 'client' | 'companyId'>,
    values: Record<string, unknown>,
  ): Promise<RowIssue[]>;
  /** The entity command and its input for one clean row. */
  toCommand(
    values: Record<string, unknown>,
    source: string,
  ): { command: CommandDefinition<never, unknown>; input: unknown };
}

const field = (
  key: string,
  labelEn: string,
  labelAr: string,
  extra: Partial<ImportField> = {},
): ImportField => ({
  key,
  labelEn,
  labelAr,
  ...extra,
});

const text = (raw: Record<string, string>, key: string): string | undefined => {
  const v = cleanText(raw[key] ?? '');
  return v === '' ? undefined : v;
};

const req = (field: string): RowIssue => ({ field, code: 'required', severity: 'error' });

/** The version of a template: a hash of what the definition declares (§4.1 rule 3). */
export function templateVersion(def: ImportDefinition): string {
  return createHash('sha256')
    .update(canonicalJson({ entity: def.entity, fields: def.fields }))
    .digest('hex')
    .slice(0, 12);
}

/** The template: English keys, then the Arabic labels, then one example row marked as such. */
export function templateCsv(def: ImportDefinition, example: Record<string, string> = {}): string {
  return writeCsv([
    def.fields.map((f) => f.key),
    def.fields.map((f) => f.labelAr),
    def.fields.map((f) =>
      f.key === 'external_id' ? '(example) ' + (example.external_id ?? 'A-001') : (example[f.key] ?? ''),
    ),
  ]);
}

// ---------------------------------------------------------------------------------------------------------------
// Parties
export const PARTY_IMPORT: ImportDefinition = {
  entity: 'masterdata.party',
  titleEn: 'Parties',
  titleAr: 'الأطراف',
  loadOrder: 10,
  importPermission: 'masterdata.party.import',
  fields: [
    field('external_id', 'External id', 'المعرف الخارجي', { required: true }),
    field('kind', 'Kind', 'النوع', { required: true, values: ['organisation', 'person'] }),
    field('name_en', 'Name (English)', 'الاسم بالإنجليزية'),
    field('name_ar', 'Name (Arabic)', 'الاسم بالعربية'),
    field('country', 'Country (2 letters)', 'الدولة', { required: true }),
    field('language', 'Language', 'اللغة', { values: ['ar', 'en'] }),
    field('roles', 'Roles (separated by ;)', 'الأدوار', { required: true, values: ROLES }),
    field('vat', 'VAT number', 'الرقم الضريبي'),
    field('cr', 'Commercial register', 'السجل التجاري'),
    field('email', 'Email', 'البريد الإلكتروني'),
    field('mobile', 'Mobile', 'الجوال'),
  ],
  normalise(raw) {
    const issues: RowIssue[] = [];
    const values: Record<string, unknown> = {};
    const externalId = text(raw, 'external_id');
    if (!externalId) issues.push(req('external_id'));
    else values.externalId = externalId;
    const kind = text(raw, 'kind')?.toLowerCase();
    if (!kind) issues.push(req('kind'));
    else if (kind !== 'organisation' && kind !== 'person')
      issues.push({ field: 'kind', code: 'invalid_value', severity: 'error', original: kind });
    else values.kind = kind;
    const nameEn = text(raw, 'name_en');
    const nameAr = text(raw, 'name_ar');
    if (!nameEn && !nameAr) issues.push({ field: 'name_en', code: 'name_required', severity: 'error' });
    if (nameEn) values.nameEn = nameEn;
    if (nameAr) values.nameAr = nameAr;
    const country = text(raw, 'country')?.toUpperCase();
    if (!country) issues.push(req('country'));
    else if (!/^[A-Z]{2}$/.test(country))
      issues.push({ field: 'country', code: 'invalid_value', severity: 'error', original: country });
    else values.country = country;
    const language = text(raw, 'language')?.toLowerCase();
    if (!language) {
      values.language = 'ar';
      issues.push({
        field: 'language',
        code: 'language_assumed',
        severity: 'assumption',
        category: 'language_assumed',
      });
    } else if (language !== 'ar' && language !== 'en')
      issues.push({ field: 'language', code: 'invalid_value', severity: 'error', original: language });
    else values.language = language;
    const roles = (text(raw, 'roles') ?? '')
      .split(/[;|]/)
      .map((r) => r.trim().toLowerCase())
      .filter(Boolean);
    if (roles.length === 0) issues.push(req('roles'));
    else if (roles.some((r) => !(ROLES as readonly string[]).includes(r)))
      issues.push({ field: 'roles', code: 'invalid_value', severity: 'error', original: roles.join(';') });
    else values.roles = [...new Set(roles)].sort();
    for (const [k, v] of [
      ['vat', 'vat'],
      ['cr', 'cr'],
      ['mobile', 'mobile'],
    ] as const) {
      const t = text(raw, k);
      if (t) values[v] = westernDigits(t).replace(/\s+/g, '');
    }
    const email = text(raw, 'email');
    if (email) values.email = email.toLowerCase();
    return { values, issues };
  },
  toCommand(values, source) {
    return {
      command: createParty as unknown as CommandDefinition<never, unknown>,
      input: { ...values, source, confirmNew: false },
    };
  },
};

// ---------------------------------------------------------------------------------------------------------------
// Products and services
const KINDS = ['stock_item', 'non_stock_item', 'service', 'recurring_service'] as const;
const PATTERNS = ['once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use'] as const;

export const PRODUCT_IMPORT: ImportDefinition = {
  entity: 'masterdata.product',
  titleEn: 'Products and services',
  titleAr: 'المنتجات والخدمات',
  loadOrder: 20,
  importPermission: 'masterdata.product.import',
  fields: [
    field('external_id', 'External id', 'المعرف الخارجي', { required: true }),
    field('kind', 'Kind', 'النوع', { required: true, values: KINDS }),
    field('category_code', 'Category code', 'رمز التصنيف', { required: true }),
    field('name_en', 'Name (English)', 'الاسم بالإنجليزية'),
    field('name_ar', 'Name (Arabic)', 'الاسم بالعربية'),
    field('base_unit', 'Base unit', 'الوحدة الأساسية'),
    field('tax_category', 'Tax category', 'فئة الضريبة'),
    field('billing_pattern', 'Billing pattern', 'نمط الفوترة', { values: PATTERNS }),
    field('code', 'Product code (optional)', 'رمز المنتج'),
  ],
  normalise(raw) {
    const issues: RowIssue[] = [];
    const values: Record<string, unknown> = {};
    const externalId = text(raw, 'external_id');
    if (!externalId) issues.push(req('external_id'));
    else values.externalId = externalId;
    const kind = text(raw, 'kind')?.toLowerCase();
    if (!kind) issues.push(req('kind'));
    else if (!(KINDS as readonly string[]).includes(kind))
      issues.push({ field: 'kind', code: 'invalid_value', severity: 'error', original: kind });
    else values.kind = kind;
    const category = text(raw, 'category_code');
    if (!category) issues.push(req('category_code'));
    else values.categoryCode = category;
    const nameEn = text(raw, 'name_en');
    const nameAr = text(raw, 'name_ar');
    if (!nameEn && !nameAr) issues.push({ field: 'name_en', code: 'name_required', severity: 'error' });
    if (nameEn) values.nameEn = nameEn;
    if (nameAr) values.nameAr = nameAr;
    for (const [k, v] of [
      ['base_unit', 'baseUnit'],
      ['tax_category', 'taxCategory'],
      ['code', 'code'],
    ] as const) {
      const t = text(raw, k);
      if (t) values[v] = t;
    }
    const pattern = text(raw, 'billing_pattern')?.toLowerCase();
    if (pattern) {
      if (!(PATTERNS as readonly string[]).includes(pattern))
        issues.push({
          field: 'billing_pattern',
          code: 'invalid_value',
          severity: 'error',
          original: pattern,
        });
      else values.billingPattern = pattern;
    }
    return { values, issues };
  },
  async resolve(ctx, values) {
    const code = values.categoryCode as string | undefined;
    if (!code) return [];
    const found = await rows<{ id: string }>(
      ctx as CommandContext,
      'select id from masterdata.product_category where company_id=$1 and code=$2 and active',
      [ctx.companyId, code],
    );
    if (!found[0])
      return [{ field: 'category_code', code: 'unknown_reference', severity: 'error', original: code }];
    values.categoryId = found[0].id;
    return [];
  },
  toCommand(values, source) {
    const { categoryCode: _code, ...rest } = values;
    void _code;
    return {
      command: createProduct as unknown as CommandDefinition<never, unknown>,
      input: { ...rest, source },
    };
  },
};

/** Entities in the order they must be loaded: parties and products first (decision 5). */
export const IMPORT_DEFINITIONS: readonly ImportDefinition[] = [PARTY_IMPORT, PRODUCT_IMPORT].sort(
  (a, b) => a.loadOrder - b.loadOrder,
);

export const definitionFor = (entity: string): ImportDefinition | undefined =>
  IMPORT_DEFINITIONS.find((d) => d.entity === entity);

/** The hash of a clean row: what decides "unchanged" (§4.7 rule 4). Derived ids are left out. */
export function rowHash(values: Record<string, unknown>): string {
  const { categoryId: _id, ...rest } = values;
  void _id;
  return createHash('sha256').update(canonicalJson(rest)).digest('hex');
}
