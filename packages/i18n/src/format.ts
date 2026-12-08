/**
 * Locale-aware formatters for numbers, money and dates (adapted from executive-intelligence `@ei/i18n/format`).
 *
 * - Latin digits are the default in both languages; a company can opt into Arabic-Indic digits via `digits`.
 * - Money and quantities are exact decimals (CLAUDE.md rule 5): they are passed as decimal strings (as Postgres
 *   `numeric` arrives over JSON) or bigint, and are formatted without ever becoming a floating-point number.
 * - Every amount carries its currency. SAR has 2 decimals, JOD and OMR have 3 (ISO 4217).
 * - Missing values (null, undefined, '') render as "N/A", never as 0.
 * - Dates are shown in Riyadh time (CLAUDE.md rule 6), Gregorian by default with an optional Hijri (Umm al-Qura) form.
 */
import { BUSINESS_TIME_ZONE, type Locale } from './config';

export type Digits = 'latn' | 'arab';
/** An exact decimal: a string such as "1234.500" or "-12.5", or a bigint for whole units. */
export type Decimal = string | bigint;

export interface FormatOptions {
  locale?: Locale;
  digits?: Digits;
}

const NA_LABEL: Record<Locale, string> = { en: 'N/A', ar: 'غير متاح' };

export function formatNA(opts: FormatOptions = {}): string {
  return NA_LABEL[opts.locale ?? 'en'];
}

function intlLocale(locale: Locale, digits: Digits, region: 'number' | 'date' = 'number'): string {
  const base = locale === 'ar' ? 'ar-SA' : region === 'date' ? 'en-GB' : 'en-US';
  return `${base}-u-nu-${digits}`;
}

const DECIMAL = /^-?\d+(\.\d+)?$/;

/** True when `value` is an exact decimal string ("12", "-0.125") or a bigint. */
export function isDecimal(value: unknown): value is Decimal {
  return typeof value === 'bigint' || (typeof value === 'string' && DECIMAL.test(value.trim()));
}

/** Intl formats decimal strings exactly (ECMA-402 NumberFormat v3): no float conversion, no rounding drift. */
type IntlInput = Parameters<Intl.NumberFormat['format']>[0];
function exact(value: Decimal): IntlInput {
  return (typeof value === 'bigint' ? value : value.trim()) as IntlInput;
}

/** Strips Intl's invisible direction marks so outputs are stable; callers isolate numbers with the `.num` class. */
function clean(text: string): string {
  return text.replace(/[\u200e\u200f\u061c]/g, '');
}

// ---------------------------------------------------------------- numbers

export interface NumberOptions extends FormatOptions {
  compact?: boolean;
  /** Fixed number of decimals. Defaults: 1 when compact, otherwise 0–2 as needed. */
  decimals?: number;
}

/** Plain numbers (counts, KPIs). Accepts a JS number for non-monetary values, or an exact decimal. */
export function formatNumber(value: number | Decimal | null | undefined, opts: NumberOptions = {}): string {
  const { locale = 'en', digits = 'latn', compact = false, decimals } = opts;
  if (value === null || value === undefined || value === '') return formatNA({ locale });
  if (typeof value === 'number' ? !Number.isFinite(value) : !isDecimal(value)) return formatNA({ locale });
  const fmt = new Intl.NumberFormat(intlLocale(locale, digits), {
    notation: compact ? 'compact' : 'standard',
    minimumFractionDigits: decimals ?? 0,
    maximumFractionDigits: decimals ?? (compact ? 1 : 2),
  });
  return clean(fmt.format(typeof value === 'number' ? value : exact(value)));
}

/** Quantities: exact decimals with a fixed number of places (unit precision comes from the product's unit). */
export function formatQuantity(
  value: Decimal | null | undefined,
  opts: FormatOptions & { decimals?: number } = {},
): string {
  return formatNumber(value, { ...opts, decimals: opts.decimals ?? 0 });
}

export interface PctOptions extends FormatOptions {
  decimals?: number;
  /** Prefix positive values with "+" (for deltas). */
  signed?: boolean;
}

/** Percentages are stored as fractions (0.271 → "27.1%"). */
export function formatPct(fraction: number | Decimal | null | undefined, opts: PctOptions = {}): string {
  const { locale = 'en', digits = 'latn', decimals = 1, signed = false } = opts;
  if (fraction === null || fraction === undefined || fraction === '') return formatNA({ locale });
  if (typeof fraction === 'number' ? !Number.isFinite(fraction) : !isDecimal(fraction))
    return formatNA({ locale });
  return clean(
    new Intl.NumberFormat(intlLocale(locale, digits), {
      style: 'percent',
      minimumFractionDigits: decimals,
      maximumFractionDigits: decimals,
      signDisplay: signed ? 'exceptZero' : 'auto',
    }).format(typeof fraction === 'number' ? fraction : exact(fraction)),
  );
}

// ---------------------------------------------------------------- money

export const currencies = ['SAR', 'JOD', 'OMR'] as const;
export type Currency = (typeof currencies)[number];

/** Minor-unit decimals and labels per currency (ISO 4217). */
export const CURRENCY: Record<Currency, { decimals: number; label: Record<Locale, string> }> = {
  SAR: { decimals: 2, label: { en: 'SAR', ar: 'ر.س' } },
  JOD: { decimals: 3, label: { en: 'JOD', ar: 'د.أ' } },
  OMR: { decimals: 3, label: { en: 'OMR', ar: 'ر.ع' } },
};

export function isCurrency(value: unknown): value is Currency {
  return typeof value === 'string' && (currencies as readonly string[]).includes(value);
}

/** An amount always travels with its currency. */
export interface Money {
  amount: Decimal;
  currency: Currency;
}

export interface MoneyOptions extends FormatOptions {
  /** Show the currency label ("SAR" / "ر.س"). Default true. */
  symbol?: boolean;
  /** Compact form for dashboards ("SAR 12.4M"). Default false: full amount with the currency's decimals. */
  compact?: boolean;
}

/**
 * Money: "SAR 1,234.50" / "1,234.50 ر.س", "JOD 12.345" / "12.345 د.أ". The amount is never converted to a float.
 * Negative amounts keep a leading minus: "-SAR 10.00" / "-10.00 ر.س".
 */
export function formatMoney(money: Money | null | undefined, opts: MoneyOptions = {}): string {
  const { locale = 'en', digits = 'latn', symbol = true, compact = false } = opts;
  if (!money || !isCurrency(money.currency) || !isDecimal(money.amount)) return formatNA({ locale });
  const { decimals, label } = CURRENCY[money.currency];
  const raw = typeof money.amount === 'bigint' ? money.amount.toString() : money.amount.trim();
  const negative = raw.startsWith('-') && !/^-0*(\.0*)?$/.test(raw);
  const abs = raw.replace(/^-/, '');
  const body = clean(
    new Intl.NumberFormat(intlLocale(locale, digits), {
      notation: compact ? 'compact' : 'standard',
      minimumFractionDigits: compact ? 0 : decimals,
      maximumFractionDigits: compact ? 1 : decimals,
    }).format(exact(abs)),
  );
  const sign = negative ? '-' : '';
  if (!symbol) return `${sign}${body}`;
  return locale === 'ar' ? `${sign}${body} ${label.ar}` : `${sign}${label.en} ${body}`;
}

// ---------------------------------------------------------------- dates

export type DateInput = string | Date | null | undefined;

/** A bare `YYYY-MM-DD` is a calendar date: anchor it at Riyadh noon so no time zone can shift the day. */
export function toDate(value: DateInput): Date | null {
  if (value === null || value === undefined || value === '') return null;
  const date =
    typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value)
      ? new Date(`${value}T12:00:00+03:00`)
      : new Date(value);
  return Number.isNaN(date.getTime()) ? null : date;
}

export interface DateOptions extends FormatOptions {
  style?: 'short' | 'medium' | 'long' | 'full';
}

function dateShape(style: NonNullable<DateOptions['style']>): Intl.DateTimeFormatOptions {
  switch (style) {
    case 'short':
      return { day: 'numeric', month: 'short' };
    case 'medium':
      return { day: 'numeric', month: 'short', year: 'numeric' };
    case 'long':
      return { day: 'numeric', month: 'long', year: 'numeric' };
    case 'full':
      return { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' };
  }
}

/** Gregorian dates in Riyadh time: "16 Nov 2026" / "16 نوفمبر 2026". */
export function formatDate(value: DateInput, opts: DateOptions = {}): string {
  const { locale = 'en', digits = 'latn', style = 'medium' } = opts;
  const date = toDate(value);
  if (!date) return formatNA({ locale });
  return clean(
    new Intl.DateTimeFormat(intlLocale(locale, digits, 'date'), {
      ...dateShape(style),
      timeZone: BUSINESS_TIME_ZONE,
    }).format(date),
  );
}

/** Date and time in Riyadh time, 24-hour clock: "16 Nov 2026, 14:05". */
export function formatDateTime(value: DateInput, opts: FormatOptions = {}): string {
  const { locale = 'en', digits = 'latn' } = opts;
  const date = toDate(value);
  if (!date) return formatNA({ locale });
  return clean(
    new Intl.DateTimeFormat(intlLocale(locale, digits, 'date'), {
      day: 'numeric',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
      timeZone: BUSINESS_TIME_ZONE,
    }).format(date),
  );
}

/** Hijri (Umm al-Qura) form of a date, for display next to the Gregorian date: "6 Jumada II 1448 AH". */
export function formatHijri(value: DateInput, opts: DateOptions = {}): string {
  const { locale = 'en', digits = 'latn', style = 'long' } = opts;
  const date = toDate(value);
  if (!date) return formatNA({ locale });
  const base = locale === 'ar' ? 'ar-SA' : 'en-GB';
  return clean(
    new Intl.DateTimeFormat(`${base}-u-ca-islamic-umalqura-nu-${digits}`, {
      ...dateShape(style),
      era: style === 'short' ? undefined : 'short',
      timeZone: BUSINESS_TIME_ZONE,
    }).format(date),
  );
}

/** Today's calendar date in Riyadh as `YYYY-MM-DD`. */
export function todayInRiyadh(now: Date = new Date()): string {
  return new Intl.DateTimeFormat('en-CA', { timeZone: BUSINESS_TIME_ZONE }).format(now);
}
