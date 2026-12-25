import { brand, neutral } from '@algonova/ui/tokens';
import {
  type Bilingual,
  type DigitSetting,
  type Language,
  type Money,
  applyDigits,
  escapeHtml as esc,
  formatDate,
  formatMoney,
  formatPercent,
  formatQuantity,
  hijriOf,
} from './format';
import type { Block, Brand, Column, Format, Template, TextStyle } from './model';

// Compiles a template model and a filled data contract into one HTML page with a print stylesheet (§4.2, §4.4).
// Pure and deterministic: the same inputs give the same string, which is what the golden checks compare (§4.12).
// Fonts and images are placeholders (`font:<name>`, `asset:<name>`); the render step swaps them for embedded data, so the
// page never needs a network address (§4.4 step 7).

/** The marking the engine adds to a legal document; a template cannot remove it (§4.5 step 4). */
export interface PrintMark {
  kind: 'original' | 'copy' | 'draft';
  copyNumber?: number;
  /** A cancelled or reversed document prints with its status. */
  cancelled?: boolean;
  /** Already formatted in Riyadh time. */
  printedAt: string;
  printedBy: string;
}

export interface CompileOptions {
  language: Language;
  digits: DigitSetting;
  /** Direction of a bilingual document; a single-language document follows its language. */
  bilingualDirection?: 'ltr' | 'rtl';
  /** Show the Hijri date beside each date. */
  hijri?: boolean;
  mark?: PrintMark | null;
  /** A brand profile: token names for accent and text colours, a footer, legal and bank lines, and the image files. */
  brand?: Brand | null;
  /** The image files of the brand profile as data addresses, by asset kind. */
  brandImages?: Partial<Record<string, string>>;
}

export interface Compiled {
  html: string;
  direction: 'ltr' | 'rtl';
  /** Fields that were empty and printed as a dash. */
  dashed: string[];
}

export const FONT_FACES = [
  { family: 'Plex Latin', weight: 400, file: 'IBMPlexSans-latin-400' },
  { family: 'Plex Latin', weight: 600, file: 'IBMPlexSans-latin-600' },
  { family: 'Plex Latin', weight: 700, file: 'IBMPlexSans-latin-700' },
  { family: 'Plex Arabic', weight: 400, file: 'IBMPlexSansArabic-arabic-400' },
  { family: 'Plex Arabic', weight: 600, file: 'IBMPlexSansArabic-arabic-600' },
  { family: 'Plex Arabic', weight: 700, file: 'IBMPlexSansArabic-arabic-700' },
] as const;

// Token names resolved from packages/ui/tokens (the single source); screens and templates never hold a colour of their own.
const COLOURS_BASE = {
  ink: brand.charcoal,
  'ink-muted': neutral[500],
  primary: brand.ocean,
  navy: brand.navy,
  accent: brand.gold,
} as const;
/** The colours a brand profile may change: the accent (headings, rules) and the body text, chosen by token name. */
export function palette(brand?: Brand | null): Record<keyof typeof COLOURS_BASE, string> {
  if (!brand) return COLOURS_BASE;
  return { ...COLOURS_BASE, primary: COLOURS_BASE[brand.accent], ink: COLOURS_BASE[brand.text] };
}
const FILLS = { none: 'transparent', soft: neutral[50], box: neutral[0] } as const;
const RULE = neutral[300];

const SIZES: Record<TextStyle, { size: string; weight: number; colour: keyof typeof COLOURS_BASE }> = {
  title: { size: '20pt', weight: 700, colour: 'navy' },
  heading: { size: '11pt', weight: 600, colour: 'primary' },
  body: { size: '9.5pt', weight: 400, colour: 'ink' },
  muted: { size: '9pt', weight: 400, colour: 'ink-muted' },
  strong: { size: '9.5pt', weight: 600, colour: 'ink' },
  small: { size: '8pt', weight: 400, colour: 'ink-muted' },
};

function cssString(text: string): string {
  return `"${text.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, ' ')}"`;
}

function read(data: unknown, path: string): unknown {
  let cur: unknown = data;
  for (const part of path.split('.')) {
    if (cur === null || typeof cur !== 'object') return undefined;
    cur = (cur as Record<string, unknown>)[part];
  }
  return cur;
}

const isBilingual = (v: unknown): v is Bilingual =>
  typeof v === 'object' && v !== null && 'en' in v && 'ar' in v;
const isMoney = (v: unknown): v is Money =>
  typeof v === 'object' && v !== null && 'amount' in v && 'currency' in v;
const isEmpty = (v: unknown) =>
  v === undefined || v === null || v === '' || (isBilingual(v) && !v.en?.trim() && !v.ar?.trim());

export function compile(delivered: Template, data: unknown, options: CompileOptions): Compiled {
  const COLOURS = palette(options.brand);
  // The brand profile's footer, when it has one, replaces the template's (decision: the profile is the company's identity).
  const template: Template = options.brand?.footer
    ? { ...delivered, footer: options.brand.footer }
    : delivered;
  const lang = options.language;
  const direction = lang === 'en' ? 'ltr' : lang === 'ar' ? 'rtl' : (options.bilingualDirection ?? 'rtl');
  const digits = options.digits;
  const dashed: string[] = [];

  const label = (b: Bilingual, extra = ''): string =>
    lang === 'en'
      ? esc(b.en)
      : lang === 'ar'
        ? esc(b.ar)
        : `<span class="l l-en" lang="en" dir="ltr"${extra}>${esc(b.en)}</span><span class="l l-ar" lang="ar" dir="rtl"${extra}>${esc(b.ar)}</span>`;

  /** A bilingual value from the data (a party's name): the language asked for, the other as a fallback. */
  const bilingualValue = (v: Bilingual): string => {
    const en = v.en?.trim() ?? '';
    const ar = v.ar?.trim() ?? '';
    if (lang === 'en') return esc(en || ar);
    if (lang === 'ar') return esc(ar || en);
    if (en && ar && en !== ar)
      return `<span class="l l-en" lang="en" dir="ltr">${esc(en)}</span><span class="l l-ar" lang="ar" dir="rtl">${esc(ar)}</span>`;
    return esc(en || ar);
  };

  const dateText = (iso: string): string => {
    const base = `<span class="num">${esc(formatDate(iso, digits))}</span>`;
    if (!options.hijri) return base;
    const hl = lang === 'en' ? 'en' : 'ar';
    return `${base} <span class="hijri" lang="${hl}">${esc(hijriOf(iso, hl, digits))}</span>`;
  };

  function value(raw: unknown, fmt: Format, path: string): string {
    if (isEmpty(raw)) {
      dashed.push(path);
      return '<span class="dash">—</span>';
    }
    switch (fmt) {
      case 'bilingual':
        return isBilingual(raw) ? bilingualValue(raw) : `<bdi>${esc(String(raw))}</bdi>`;
      case 'money':
        return isMoney(raw)
          ? `<span class="num">${esc(formatMoney(raw, digits))}</span>`
          : `<bdi>${esc(String(raw))}</bdi>`;
      case 'amount':
        return isMoney(raw)
          ? `<span class="num">${esc(formatMoney(raw, digits, false))}</span>`
          : `<span class="num">${esc(String(raw))}</span>`;
      case 'date':
        return dateText(String(raw));
      case 'quantity':
        return `<span class="num">${esc(formatQuantity(String(raw), digits))}</span>`;
      case 'percent':
        return `<span class="num">${esc(formatPercent(String(raw), digits))}</span>`;
      default:
        return `<bdi>${esc(isBilingual(raw) ? (lang === 'ar' ? raw.ar || raw.en : raw.en || raw.ar) : String(raw))}</bdi>`;
    }
  }

  const alignClass = (a?: string) => (a ? ` a-${a}` : '');

  function conditionHolds(b: Extract<Block, { type: 'condition' }>): boolean {
    if (b.language && lang !== 'both' && lang !== b.language) return false;
    const v = read(data, b.when.field);
    if (b.when.op === 'exists') return !isEmpty(v);
    const text = isMoney(v) ? v.amount : isBilingual(v) ? v.en : String(v ?? '');
    return b.when.op === 'equals' ? text === b.when.value : text !== b.when.value;
  }

  function cell(c: Column, row: unknown, source: string): string {
    return `<td class="${alignClass(c.align).trim()}">${value(read(row, c.field), c.format, `${source}.${c.field}`)}</td>`;
  }

  function render(b: Block): string {
    switch (b.type) {
      case 'text': {
        const s = b.style ?? 'body';
        return `<p class="t t-${s}${alignClass(b.align)}"${b.colour ? ` style="color:${COLOURS[b.colour]}"` : ''}>${label(b.text)}</p>`;
      }
      case 'field': {
        const v = value(read(data, b.field), b.format, b.field);
        const s = b.style ?? 'body';
        return b.label
          ? `<div class="f t-${s}${alignClass(b.align)}"><span class="fl">${label(b.label)}</span><span class="fv">${v}</span></div>`
          : `<div class="f t-${s}${alignClass(b.align)}"><span class="fv">${v}</span></div>`;
      }
      case 'table': {
        const rows = read(data, b.source);
        const list = Array.isArray(rows) ? rows : [];
        const total = b.columns.reduce((n, c) => n + (c.width ?? 1), 0);
        const colgroup = b.columns
          .map((c) => `<col style="width:${(((c.width ?? 1) / total) * 100).toFixed(2)}%">`)
          .join('');
        const head = b.columns
          .map((c) => `<th class="${alignClass(c.align).trim()}">${label(c.label)}</th>`)
          .join('');
        const body = list
          .map((row) => `<tr>${b.columns.map((c) => cell(c, row, b.source)).join('')}</tr>`)
          .join('');
        const foot = (b.footerRows ?? [])
          .map(
            (f) =>
              `<tr class="foot"><td colspan="${Math.max(1, b.columns.length - 2)}" class="a-end">${label(f.label)}</td><td colspan="2" class="a-end">${value(read(data, f.field), f.format, f.field)}</td></tr>`,
          )
          .join('');
        return `<table><colgroup>${colgroup}</colgroup><thead><tr>${head}</tr></thead><tbody>${body}</tbody>${foot ? `<tfoot>${foot}</tfoot>` : ''}</table>`;
      }
      case 'image': {
        const own = options.brandImages?.[b.asset];
        // A stamp or signature exists only in a brand profile; the three logos fall back to Algonova's own files.
        if (!own && (b.asset === 'stamp' || b.asset === 'signature')) return '';
        return `<div class="img${alignClass(b.align)}"><img src="${own ?? `asset:${b.asset}`}" alt="" style="width:${b.widthMm}mm"></div>`;
      }
      case 'brand': {
        const lines = (b.part === 'legal' ? options.brand?.legal : options.brand?.bank) ?? [];
        if (lines.length === 0) return '';
        const s = b.style ?? 'small';
        return `<div class="br t-${s}">${lines.map((l) => `<p class="t">${label(l)}</p>`).join('')}</div>`;
      }
      case 'group': {
        const inner = b.children.map(render).join('');
        if (b.layout === 'columns')
          return `<div class="g g-cols" style="grid-template-columns:repeat(${b.columns ?? b.children.length},1fr)">${inner}</div>`;
        const fill = b.fill && b.fill !== 'none' ? ` fill-${b.fill}` : '';
        return `<div class="g g-${b.layout}${fill}">${inner}</div>`;
      }
      case 'condition':
        return conditionHolds(b) ? b.children.map(render).join('') : '';
      case 'page_break':
        return '<div class="pb"></div>';
    }
  }

  const body = template.blocks.map(render).join('\n');
  const mark = options.mark ?? null;
  const html = [
    '<!doctype html>',
    `<html lang="${lang === 'both' ? 'ar' : lang}" dir="${direction}">`,
    '<head>',
    '<meta charset="utf-8">',
    // No scripts, no outside address: only embedded fonts and images (§4.4 step 7, rule 8).
    `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; font-src data:; img-src data:">`,
    `<title>${esc(lang === 'ar' ? template.title.ar : template.title.en)}</title>`,
    `<style>${stylesheet(template, direction, lang, mark, digits, COLOURS)}</style>`,
    '</head>',
    `<body class="doc doc-${lang}">`,
    mark ? markHtml(mark, lang) : '',
    body,
    '</body>',
    '</html>',
  ]
    .filter(Boolean)
    .join('\n');
  return { html, direction, dashed: [...new Set(dashed)] };
}

function markHtml(mark: PrintMark, lang: Language): string {
  const bi = (en: string, ar: string) =>
    lang === 'en' ? en : lang === 'ar' ? ar : `${en} · <span dir="rtl" lang="ar">${ar}</span>`;
  if (mark.kind === 'draft') return `<div class="wm wm-draft">${bi('DRAFT', 'مسودة')}</div>`;
  if (mark.cancelled) return `<div class="wm wm-cancelled">${bi('CANCELLED', 'ملغاة')}</div>`;
  return '';
}

// Each part of the footer is isolated in its own direction, so a time stamp or a number keeps its reading order inside Arabic text.
const LRI = '\u2066';
const RLI = '\u2067';
const PDI = '\u2069';
const ltr = (t: string) => `${LRI}${t}${PDI}`;
const rtl = (t: string) => `${RLI}${t}${PDI}`;

function footerText(
  template: Template,
  mark: PrintMark | null,
  lang: Language,
  digits: DigitSetting,
): string {
  const parts: string[] = [];
  if (template.footer) parts.push(lang === 'ar' ? rtl(template.footer.ar) : ltr(template.footer.en));
  if (mark) {
    const n = mark.copyNumber ?? 0;
    const en = mark.kind === 'copy' ? `Copy ${n}` : mark.kind === 'original' ? 'Original' : 'Draft';
    const ar =
      mark.kind === 'copy'
        ? `نسخة ${applyDigits(String(n), digits)}`
        : mark.kind === 'original'
          ? 'أصل'
          : 'مسودة';
    const label = lang === 'en' ? ltr(en) : lang === 'ar' ? rtl(ar) : `${ltr(en)} / ${rtl(ar)}`;
    parts.push(`${label} · ${ltr(mark.printedAt)} · ${ltr(mark.printedBy)}`);
  }
  return parts.join('  |  ');
}

function stylesheet(
  template: Template,
  direction: 'ltr' | 'rtl',
  lang: Language,
  mark: PrintMark | null,
  digits: DigitSetting,
  COLOURS: Record<keyof typeof COLOURS_BASE, string>,
): string {
  const m = template.page.marginMm;
  const start = direction === 'rtl' ? 'right' : 'left';
  const end = direction === 'rtl' ? 'left' : 'right';
  const faces = FONT_FACES.map(
    (f) =>
      `@font-face{font-family:"${f.family}";font-weight:${f.weight};font-style:normal;src:url(font:${f.file}) format("woff2")}`,
  ).join('');
  const stack = lang === 'en' ? '"Plex Latin","Plex Arabic"' : '"Plex Arabic","Plex Latin"';
  const counter = digits === 'arabic_indic' ? 'arabic-indic' : 'decimal';
  const classes = (Object.keys(SIZES) as TextStyle[])
    .map((k) => {
      const s = SIZES[k];
      return `.t-${k}{font-size:${s.size};font-weight:${s.weight};color:${COLOURS[s.colour]}}`;
    })
    .join('');
  return [
    faces,
    `@page{size:${template.page.size} ${template.page.orientation};margin:${m}mm ${m}mm ${m + 8}mm;`,
    `@bottom-${start}{content:${cssString(footerText(template, mark, lang, digits))};font:7.5pt ${stack};color:${COLOURS['ink-muted']}}`,
    `@bottom-${end}{content:counter(page, ${counter}) " / " counter(pages, ${counter});font:7.5pt ${stack};color:${COLOURS['ink-muted']};direction:ltr}}`,
    `*{box-sizing:border-box}html,body{margin:0;padding:0}`,
    `body{font-family:${stack};font-size:9.5pt;color:${COLOURS.ink};line-height:1.45;font-kerning:normal}`,
    classes,
    `p{margin:0 0 2mm}`,
    // Physical sides, decided by the page direction, so that a bilingual label whose English half is left-to-right still aligns with the page.
    `.a-start{text-align:${start}}.a-center{text-align:center}.a-end{text-align:${end}}.f.a-end{justify-content:flex-end}.f.a-center{justify-content:center}`,
    `.num{direction:ltr;unicode-bidi:isolate;white-space:nowrap}`,
    `.hijri{color:${COLOURS['ink-muted']};font-size:.9em}`,
    `.dash{color:${COLOURS['ink-muted']}}`,
    `.l{display:block}.l-ar{font-family:"Plex Arabic","Plex Latin"}.l-en{font-family:"Plex Latin","Plex Arabic"}`,
    `.f{margin:0 0 1mm;display:flex;gap:2mm;align-items:baseline}.fl{color:${COLOURS['ink-muted']};min-width:30mm}.fl .l{display:inline}.fl .l+.l::before{content:" / "}`,
    `.g{margin:0 0 4mm}.g-cols{display:grid;gap:6mm}.g-box{border:.3mm solid ${RULE};padding:3mm;border-radius:1mm}`,
    `.fill-soft{background:${FILLS.soft}}.fill-box{background:${FILLS.box}}`,
    `.img{margin:0 0 3mm}.img img{display:block}.img.a-end img{margin-inline-start:auto}`,
    `table{width:100%;border-collapse:collapse;table-layout:fixed;margin:0 0 4mm}`,
    `th{font-weight:600;color:${COLOURS.navy};background:${FILLS.soft};border-bottom:.4mm solid ${COLOURS.primary};padding:1.6mm 2mm;text-align:${start};vertical-align:bottom}`,
    `td{padding:1.6mm 2mm;border-bottom:.2mm solid ${RULE};vertical-align:top;overflow-wrap:anywhere}`,
    `thead{display:table-header-group}tr{break-inside:avoid}tfoot td{border-bottom:none;font-weight:600}`,
    `th.a-end,td.a-end{text-align:${end}}th.a-center,td.a-center{text-align:center}`,
    `.pb{break-after:page}`,
    `.wm{position:fixed;inset-block-start:45%;inset-inline:0;text-align:center;font-size:72pt;font-weight:700;letter-spacing:4mm;transform:rotate(-20deg);opacity:.13;pointer-events:none;z-index:9}`,
    `.wm-draft{color:${COLOURS['ink-muted']}}.wm-cancelled{color:${COLOURS.primary}}`,
  ].join('');
}
