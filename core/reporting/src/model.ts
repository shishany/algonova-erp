import { z } from 'zod';
import type { Bilingual } from './format';

// The template model (report-designer.md §4.2): page set-up and blocks, described as data. No scripts, no outside
// addresses, no free HTML; styles are token names and nothing else (platform rule 8). The model compiles to HTML.

// ---------------------------------------------------------------------------------------------------------------
// Data contract (§4.1): the typed, bilingual tree of fields a document type offers to templates.
export type FieldType = 'text' | 'bilingual' | 'money' | 'date' | 'quantity' | 'percent' | 'list';

export interface ContractField {
  /** Dotted path into the contract data, e.g. `header.number`. A list field's items use paths relative to the row. */
  key: string;
  label: Bilingual;
  type: FieldType;
  /** Required by law on a tax document: a template of a legal type must place it (§4.3 step 3). */
  requiredByLaw?: boolean;
  /** Confidential types are never attached to an email (§4.7). */
  confidential?: boolean;
  /** For a list: the fields of one row. */
  item?: ContractField[];
}

export interface DataContract {
  documentType: string;
  /** Adding a field is compatible; removing or renaming one is breaking (§4.1 step 2). */
  version: number;
  fields: ContractField[];
}

// ---------------------------------------------------------------------------------------------------------------
// Blocks (§4.2). First slice: text, field, table, image, group, condition, page break.
export const TEXT_STYLES = ['title', 'heading', 'body', 'muted', 'strong', 'small'] as const;
export const COLOUR_TOKENS = ['ink', 'ink-muted', 'primary', 'navy', 'accent'] as const;
export const FILL_TOKENS = ['none', 'soft', 'box'] as const;
export const FORMATS = ['text', 'bilingual', 'money', 'amount', 'date', 'quantity', 'percent'] as const;
export const ASSETS = ['logo', 'logo_white', 'mark', 'stamp', 'signature'] as const;
export const BRAND_PARTS = ['legal', 'bank'] as const;

export type TextStyle = (typeof TEXT_STYLES)[number];
export type Format = (typeof FORMATS)[number];

const bilingual = z.object({ en: z.string().min(1), ar: z.string().min(1) });
const align = z.enum(['start', 'center', 'end']);

export interface Column {
  field: string;
  label: Bilingual;
  format: Format;
  align?: 'start' | 'center' | 'end';
  /** Relative width (fr). */
  width?: number;
}

export type Block =
  | {
      type: 'text';
      text: Bilingual;
      style?: TextStyle;
      colour?: (typeof COLOUR_TOKENS)[number];
      align?: 'start' | 'center' | 'end';
    }
  | {
      type: 'field';
      field: string;
      format: Format;
      label?: Bilingual;
      style?: TextStyle;
      /** For `amount`: the field that carries the currency code to print beside it. */
      align?: 'start' | 'center' | 'end';
    }
  | {
      type: 'table';
      source: string;
      columns: Column[];
      footerRows?: Array<{ label: Bilingual; field: string; format: Format }>;
    }
  | { type: 'image'; asset: (typeof ASSETS)[number]; widthMm: number; align?: 'start' | 'center' | 'end' }
  /** The legal or bank block of the brand profile (report-designer.md §4.8); prints nothing when the profile has none. */
  | { type: 'brand'; part: (typeof BRAND_PARTS)[number]; style?: TextStyle }
  | {
      type: 'group';
      layout: 'columns' | 'stack' | 'box';
      fill?: (typeof FILL_TOKENS)[number];
      columns?: number;
      children: Block[];
    }
  | {
      type: 'condition';
      when: { field: string; op: 'exists' | 'equals' | 'not_equals'; value?: string };
      /** Show only in this language variant (a bilingual document counts as both). */
      language?: 'en' | 'ar';
      children: Block[];
    }
  | { type: 'page_break' };

const format = z.enum(FORMATS);
const column: z.ZodType<Column> = z.object({
  field: z.string().min(1),
  label: bilingual,
  format,
  align: align.optional(),
  width: z.number().positive().optional(),
});

const block: z.ZodType<Block> = z.lazy(() =>
  z.discriminatedUnion('type', [
    z.object({
      type: z.literal('text'),
      text: bilingual,
      style: z.enum(TEXT_STYLES).optional(),
      colour: z.enum(COLOUR_TOKENS).optional(),
      align: align.optional(),
    }),
    z.object({
      type: z.literal('field'),
      field: z.string().min(1),
      format,
      label: bilingual.optional(),
      style: z.enum(TEXT_STYLES).optional(),
      align: align.optional(),
    }),
    z.object({
      type: z.literal('table'),
      source: z.string().min(1),
      columns: z.array(column).min(1),
      footerRows: z.array(z.object({ label: bilingual, field: z.string().min(1), format })).optional(),
    }),
    z.object({
      type: z.literal('image'),
      asset: z.enum(ASSETS),
      widthMm: z.number().min(5).max(120),
      align: align.optional(),
    }),
    z.object({ type: z.literal('brand'), part: z.enum(BRAND_PARTS), style: z.enum(TEXT_STYLES).optional() }),
    z.object({
      type: z.literal('group'),
      layout: z.enum(['columns', 'stack', 'box']),
      fill: z.enum(FILL_TOKENS).optional(),
      columns: z.number().int().min(1).max(4).optional(),
      children: z.array(block),
    }),
    z.object({
      type: z.literal('condition'),
      when: z.object({
        field: z.string().min(1),
        op: z.enum(['exists', 'equals', 'not_equals']),
        value: z.string().optional(),
      }),
      language: z.enum(['en', 'ar']).optional(),
      children: z.array(block),
    }),
    z.object({ type: z.literal('page_break') }),
  ]),
);

export const templateSchema = z.object({
  /** Delivered templates are identified by key and version; a version never changes once delivered. */
  key: z.string().regex(/^[a-z][a-z0-9_.]*$/),
  version: z.number().int().positive(),
  documentType: z.string().min(1),
  kind: z.enum(['document', 'statement', 'list', 'form', 'letter', 'label']),
  contractVersion: z.number().int().positive(),
  title: bilingual,
  page: z.object({
    size: z.enum(['A4', 'A5']),
    orientation: z.enum(['portrait', 'landscape']),
    marginMm: z.number().min(5).max(40),
  }),
  /** Footer text of every page; the page count and the copy marking are added by the engine. */
  footer: bilingual.optional(),
  blocks: z.array(block).min(1),
});

export type Template = z.infer<typeof templateSchema>;

/** The stored model of a company template: a template without its key and version, which the version row carries. */
export type StoredModel = Omit<Template, 'key' | 'version'>;

/** Every field path a block tree uses, with the list it reads from for table columns. */
export function usedFields(blocks: Block[]): string[] {
  const out: string[] = [];
  const walk = (list: Block[]) => {
    for (const b of list) {
      if (b.type === 'field') out.push(b.field);
      else if (b.type === 'table') {
        out.push(b.source);
        for (const c of b.columns) out.push(`${b.source}.${c.field}`);
        for (const f of b.footerRows ?? []) out.push(f.field);
      } else if (b.type === 'group') walk(b.children);
      else if (b.type === 'condition') {
        out.push(b.when.field);
        walk(b.children);
      }
    }
  };
  walk(blocks);
  return [...new Set(out)];
}

/** The brand profile as a template version carries it: token names, texts and the ids of the immutable images (§4.8). */
export interface Brand {
  accent: (typeof COLOUR_TOKENS)[number];
  text: (typeof COLOUR_TOKENS)[number];
  footer?: Bilingual;
  /** Printed by a `brand` block: lines of text, each in both languages. */
  legal?: Bilingual[];
  bank?: Bilingual[];
  assets: Partial<Record<(typeof ASSETS)[number], string>>;
}
