import { createHash } from 'node:crypto';
import { z, type ZodType } from 'zod';
import {
  emptyEntityLayer,
  type Bilingual,
  type ButtonDef,
  type EntityDef,
  type EntityLayer,
  type FieldActionDef,
  type FieldDef,
  type RuleDef,
  type ScreenDef,
} from './types';

export type Language = 'en' | 'ar';
export type Scope = 'company' | 'group';

export interface FieldRights {
  hidden: ReadonlySet<string>;
  readOnly: ReadonlySet<string>;
}

export interface ResolveInput {
  entity: EntityDef;
  screen: ScreenDef;
  layer?: EntityLayer;
  layerVersion: number;
  /** The person's saved view (columns, sort, filters), applied last and never widening what permissions allow. */
  view?: { columns?: string[]; sort?: ScreenDef['sort']; filters?: string[] };
  rights: FieldRights;
  /** Permissions the person holds; buttons name the permission of their command in `buttonPermissions`. */
  can: (permission: string) => boolean;
  buttonPermissions?: Record<string, string>;
  language: Language;
  scope: Scope;
  companyId: string;
}

export interface ResolvedField {
  code: string;
  type: FieldDef['type'];
  label: string;
  help?: string;
  required: boolean;
  readOnly: boolean;
  valueList?: string;
  to?: string;
  currencyField?: string;
  isCustom: boolean;
  classification: NonNullable<FieldDef['classification']>;
  default?: string;
  compute?: string;
}

export interface ResolvedScreen {
  key: string;
  entity: string;
  pageType: ScreenDef['pageType'];
  scope: Scope;
  title: string;
  fields: ResolvedField[];
  columns: { field: string; chip: boolean }[];
  filters: string[];
  sort: NonNullable<ScreenDef['sort']>;
  sections: { key: string; label: string; fields: string[] }[];
  boardField?: string;
  viewTypes: NonNullable<ScreenDef['viewTypes']>;
  rules: RuleDef[];
  fieldActions: FieldActionDef[];
  buttons: (ButtonDef & { labelText: string })[];
  statusField?: string;
  clickBudget?: number;
  /** A page that is not group capable asks for a company when the Group is chosen. */
  needsCompany: boolean;
  cacheKey: string;
}

const text = (b: Bilingual | undefined, lang: Language, fallback = '') => (b ? b[lang] : fallback);

/**
 * Resolves a screen for one person (screen-engine.md §4.1): the system definition, the company layer, the person's view, and
 * permissions last. Hidden fields are removed from the definition; read-only fields are marked. Pure and cacheable.
 */
export function resolveScreen(input: ResolveInput): ResolvedScreen {
  const { entity, screen, rights, language } = input;
  const layer = input.layer ?? emptyEntityLayer();
  const all: Record<string, FieldDef> = { ...entity.fields };
  for (const [code, f] of Object.entries(layer.customFields)) if (!f.archived) all[code] = f;

  const fields: ResolvedField[] = [];
  for (const [code, f] of Object.entries(all)) {
    if (rights.hidden.has(code)) continue;
    if (layer.hide.includes(code) && !f.required) continue;
    fields.push({
      code,
      type: f.type,
      label: text(layer.relabel[code]?.label ?? f.label, language),
      help: text(layer.relabel[code]?.help ?? f.help, language) || undefined,
      required: !!f.required || layer.require.includes(code),
      readOnly: !!f.readOnly || !!f.compute || layer.readOnly.includes(code) || rights.readOnly.has(code),
      valueList: f.valueList,
      to: f.to,
      currencyField: f.currencyField,
      isCustom: !!f.isCustom,
      classification: f.classification ?? 'normal',
      default: layer.defaults[code] ?? f.default,
      compute: f.compute,
    });
  }
  const visible = new Set(fields.map((f) => f.code));

  const baseColumns =
    input.view?.columns?.map((field) => ({
      field,
      chip: !!screen.columns?.find((c) => c.field === field)?.chip,
    })) ??
    screen.columns?.map((c) => ({ field: c.field, chip: !!c.chip })) ??
    [];
  const columns = baseColumns.filter((c) => visible.has(c.field));

  let sections = (screen.sections ?? []).map((s) => ({
    key: s.key,
    label: text(s.label, language),
    fields: s.fields.filter((f) => visible.has(f)),
  }));
  if (layer.sectionOrder.length) {
    const rank = (k: string) => (layer.sectionOrder.includes(k) ? layer.sectionOrder.indexOf(k) : 999);
    sections = [...sections].sort((a, b) => rank(a.key) - rank(b.key));
  }
  // Custom fields go to a section of their own unless a system screen placed them.
  const placed = new Set(sections.flatMap((s) => s.fields));
  const extra = fields.filter((f) => f.isCustom && !placed.has(f.code)).map((f) => f.code);
  if (extra.length && screen.pageType === 'object')
    sections.push({
      key: 'custom',
      label: language === 'ar' ? 'حقول إضافية' : 'Additional fields',
      fields: extra,
    });

  const declared = [...(entity.buttons ?? []), ...layer.buttons];
  const buttons = declared
    .filter((b) => !screen.buttons || screen.buttons.includes(b.key) || layer.buttons.includes(b))
    .filter((b) => {
      const perm = input.buttonPermissions?.[b.command];
      return perm ? input.can(perm) : true;
    })
    .map((b) => ({ ...b, labelText: text(b.label, language) }));

  const needsCompany = input.scope === 'group' && !screen.groupCapable;
  const resolved: Omit<ResolvedScreen, 'cacheKey'> = {
    key: screen.key,
    entity: entity.key,
    pageType: screen.pageType,
    scope: input.scope,
    title: text(screen.title ?? entity.plural, language),
    // A Group render exposes no document-level fields or actions (consolidation.md §7.1).
    fields: input.scope === 'group' ? [] : fields,
    columns: input.scope === 'group' ? [] : columns,
    filters: (input.view?.filters ?? screen.filters ?? []).filter((f) => visible.has(f)),
    sort: input.view?.sort ?? screen.sort ?? [],
    sections: input.scope === 'group' ? [] : sections,
    boardField: screen.boardField && visible.has(screen.boardField) ? screen.boardField : undefined,
    viewTypes: screen.viewTypes ?? ['table'],
    rules: [...(entity.rules ?? []), ...layer.rules],
    fieldActions: [...(entity.fieldActions ?? []), ...layer.fieldActions],
    buttons: input.scope === 'group' ? [] : buttons,
    statusField: entity.statusField,
    clickBudget: screen.clickBudget,
    needsCompany,
  };
  const profile =
    [...rights.hidden].sort().join(',') +
    '|' +
    [...rights.readOnly].sort().join(',') +
    '|' +
    buttons.map((b) => b.key).join(',');
  const cacheKey = createHash('sha1')
    .update(
      [
        input.companyId,
        screen.key,
        input.layerVersion,
        profile,
        language,
        input.scope,
        JSON.stringify(input.view ?? {}),
      ].join('#'),
    )
    .digest('hex');
  return { ...resolved, cacheKey };
}

/** Removes hidden fields from a record before it leaves the server (security-and-roles.md §4.4). */
export function stripHidden<T extends Record<string, unknown>>(
  row: T,
  screen: Pick<ResolvedScreen, 'fields'>,
): Partial<T> {
  const allowed = new Set(screen.fields.map((f) => f.code));
  const system = new Set(['id', 'version', 'active', 'doc_no', 'created_at', 'updated_at', 'custom']);
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(row)) {
    if (k === 'custom' && v && typeof v === 'object') {
      out.custom = Object.fromEntries(Object.entries(v as object).filter(([code]) => allowed.has(code)));
    } else if (allowed.has(k) || system.has(k) || (k.endsWith('_id') && allowed.has(k))) out[k] = v;
  }
  return out as Partial<T>;
}

/** The Zod schema a command validates with, generated from the resolved definition, custom fields included (§4.2). */
export function zodFromResolved(
  screen: Pick<ResolvedScreen, 'fields'>,
  mode: 'create' | 'edit' = 'create',
): ZodType<Record<string, unknown>> {
  const shape: Record<string, ZodType> = {};
  const custom: Record<string, ZodType> = {};
  for (const f of screen.fields) {
    if (f.readOnly) continue;
    let t = zodFor(f);
    if (!f.required || mode === 'edit') t = t.optional();
    if (!f.isCustom) shape[f.code] = f.required && mode === 'create' ? zodFor(f) : t.nullish();
    else custom[f.code] = f.required && mode === 'create' ? zodFor(f) : t.nullish();
  }
  if (Object.keys(custom).length) {
    const obj = z.object(custom).strict();
    shape.custom =
      screen.fields.some((f) => f.isCustom && f.required) && mode === 'create' ? obj : obj.optional();
  }
  return z.object(shape).strip() as unknown as ZodType<Record<string, unknown>>;
}

function zodFor(f: ResolvedField): ZodType {
  switch (f.type) {
    case 'integer':
      return z
        .number()
        .int()
        .or(z.string().regex(/^-?\d+$/));
    case 'decimal':
    case 'quantity':
    case 'money':
    case 'percent':
      // Exact decimals travel as strings; a float is refused (CLAUDE.md rule 5).
      return z.string().regex(/^-?\d+(\.\d+)?$/, 'Not a decimal');
    case 'date':
      return z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Not a date');
    case 'datetime':
      return z.string().min(10);
    case 'boolean':
      return z.boolean();
    case 'email':
      return z.string().email();
    case 'url':
      return z.string().url();
    case 'link':
      return z.string().uuid();
    case 'multichoice':
      return z.array(z.string());
    case 'currency':
      return z.string().regex(/^[A-Z]{3}$/);
    default:
      return z
        .string()
        .trim()
        .min(f.required ? 1 : 0);
  }
}
