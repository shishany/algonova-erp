/** Definition types of the screen engine (screen-engine.md §3 and §5). Declared in code by each module. */
export interface Bilingual {
  en: string;
  ar: string;
}

export type FieldType =
  | 'text'
  | 'longtext'
  | 'richtext'
  | 'bilingual'
  | 'integer'
  | 'decimal'
  | 'quantity'
  | 'money'
  | 'percent'
  | 'date'
  | 'datetime'
  | 'time'
  | 'boolean'
  | 'choice'
  | 'multichoice'
  | 'link'
  | 'currency'
  | 'country'
  | 'unit'
  | 'email'
  | 'phone'
  | 'url'
  | 'address'
  | 'attachment'
  | 'image'
  | 'lines';

export const FIELD_TYPES: readonly FieldType[] = [
  'text',
  'longtext',
  'richtext',
  'bilingual',
  'integer',
  'decimal',
  'quantity',
  'money',
  'percent',
  'date',
  'datetime',
  'time',
  'boolean',
  'choice',
  'multichoice',
  'link',
  'currency',
  'country',
  'unit',
  'email',
  'phone',
  'url',
  'address',
  'attachment',
  'image',
  'lines',
];

export type Classification = 'normal' | 'personal' | 'sensitive';

export interface FieldDef {
  type: FieldType;
  label: Bilingual;
  help?: Bilingual;
  required?: boolean;
  readOnly?: boolean;
  lockOnceFilled?: boolean;
  default?: string;
  /** Value list key for `choice` and `multichoice`. */
  valueList?: string;
  /** Entity key for `link`. */
  to?: string;
  /** Money: the field that holds the currency. */
  currencyField?: string;
  maxLength?: number;
  /** An expression computing the field (read-only). */
  compute?: string;
  classification?: Classification;
  isCustom?: boolean;
  searchable?: boolean;
  /** DB column; defaults to the field code. */
  column?: string;
}

export type Moment = 'save' | 'submit' | 'status_change';

export interface RuleDef {
  key: string;
  on: Moment;
  /** For `status_change`: the status moved to. */
  to?: string;
  when: string;
  severity: 'error' | 'warning';
  message: Bilingual;
  mustAcknowledge?: boolean;
  requireAttachment?: boolean;
  requireNote?: boolean;
}

export type FieldActionKind =
  | 'set'
  | 'clear'
  | 'compute'
  | 'show'
  | 'hide'
  | 'require'
  | 'read_only'
  | 'warn'
  | 'reject';
export interface FieldActionDef {
  key: string;
  /** The field whose change triggers the action. */
  field: string;
  when?: string;
  action: FieldActionKind;
  target?: string;
  value?: string;
  message?: Bilingual;
}

export interface ButtonDef {
  key: string;
  label: Bilingual;
  /** A command the module declares in `commands`. */
  command: string;
  when?: string;
  /** Visual role, mapped to the Algonova button variants (ADR-0010): at most one `next` per page. */
  variant?: 'primary' | 'soft' | 'next' | 'quiet' | 'danger';
  confirm?: Bilingual;
}

export interface EntityDef {
  key: string;
  module: string;
  table: string;
  label: Bilingual;
  plural: Bilingual;
  numbering?: string;
  scenario?: string;
  statusField?: string;
  extendable?: boolean;
  searchFields?: string[];
  /** Commands the module declares; the only ones a button may call. */
  commands?: string[];
  fields: Record<string, FieldDef>;
  rules?: RuleDef[];
  fieldActions?: FieldActionDef[];
  buttons?: ButtonDef[];
}

export type PageType = 'overview' | 'list' | 'object' | 'worklist' | 'monitor' | 'job' | 'upload';
export type ViewType = 'table' | 'tree' | 'board' | 'calendar' | 'timeline';

export interface ColumnDef {
  field: string;
  /** Status columns render as an inline chip that is also a one-click filter (ADR-0010). */
  chip?: boolean;
  width?: number;
}
export interface SectionDef {
  key: string;
  label: Bilingual;
  fields: string[];
}
export interface CardDef {
  key: string;
  kind: 'kpi' | 'list' | 'chart' | 'action';
  label: Bilingual;
  /** KPI cards: whether a rise is good (colour follows good or bad, never up or down). */
  upIsGood?: boolean;
  action?: { label: Bilingual; command?: string; screen?: string };
  peek?: { screen: string; rows: number };
}

export interface ScreenDef {
  key: string;
  entity: string;
  pageType: PageType;
  viewTypes?: ViewType[];
  /** The screen renders for the Group context from group read models only (ADR-0010). */
  groupCapable?: boolean;
  title?: Bilingual;
  columns?: ColumnDef[];
  filters?: string[];
  sort?: { field: string; dir: 'asc' | 'desc' }[];
  sections?: SectionDef[];
  /** Board view: the choice field that makes the columns. */
  boardField?: string;
  cards?: CardDef[];
  /** Largest number of clicks to reach any number or finish a common task (ADR-0010); tested. */
  clickBudget?: number;
  buttons?: string[];
}

export interface ValueListDef {
  key: string;
  extendable?: boolean;
  values: { code: string; label: Bilingual; order?: number }[];
}

// ---------------------------------------------------------------------------------------------------------------
// The company layer: what a published change set produces for one entity.
export interface EntityLayer {
  customFields: Record<string, FieldDef & { archived?: boolean }>;
  relabel: Record<string, { label?: Bilingual; help?: Bilingual }>;
  hide: string[];
  require: string[];
  readOnly: string[];
  defaults: Record<string, string>;
  rules: RuleDef[];
  fieldActions: FieldActionDef[];
  buttons: ButtonDef[];
  values: Record<string, { code: string; label: Bilingual }[]>;
  sectionOrder: string[];
}
export type CompanyLayer = Record<string, EntityLayer>;

export const emptyEntityLayer = (): EntityLayer => ({
  customFields: {},
  relabel: {},
  hide: [],
  require: [],
  readOnly: [],
  defaults: {},
  rules: [],
  fieldActions: [],
  buttons: [],
  values: {},
  sectionOrder: [],
});

export type Change =
  | { kind: 'addCustomField'; code: string; field: FieldDef }
  | { kind: 'archiveCustomField'; code: string }
  | { kind: 'relabelField'; field: string; label?: Bilingual; help?: Bilingual }
  | { kind: 'hideField'; field: string }
  | { kind: 'requireField'; field: string }
  | { kind: 'readOnlyField'; field: string }
  | { kind: 'setDefault'; field: string; value: string }
  | { kind: 'addRule'; rule: RuleDef }
  | { kind: 'addFieldAction'; action: FieldActionDef }
  | { kind: 'addButton'; button: ButtonDef }
  | { kind: 'addValue'; list: string; code: string; label: Bilingual }
  | { kind: 'reorderSections'; order: string[] }
  // Forbidden by §6; recognised only so the validator can refuse them with a clear reason.
  | { kind: 'removeField'; field: string }
  | { kind: 'changeFieldType'; field: string; type: FieldType }
  | { kind: 'makeOptional'; field: string }
  | { kind: 'removeRule'; key: string };
