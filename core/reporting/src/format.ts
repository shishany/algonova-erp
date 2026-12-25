// Formatting for printed documents. Exact decimals only (strings and BigInt, never floats). Business dates are
// Gregorian in Riyadh time; Hijri (Umm al-Qura) is computed for display only (report-designer.md §4.4).

export type DigitSetting = 'western' | 'arabic_indic';
export type Language = 'en' | 'ar' | 'both';

/** A bilingual text value. */
export interface Bilingual {
  en: string;
  ar: string;
}
/** An amount that keeps its currency and the currency's decimals (platform rule 5). */
export interface Money {
  amount: string;
  currency: string;
  decimals: number;
}

const ARABIC_INDIC = '٠١٢٣٤٥٦٧٨٩';

export function applyDigits(text: string, setting: DigitSetting): string {
  if (setting === 'western') return text;
  return text
    .replace(/[0-9]/g, (d) => ARABIC_INDIC[Number(d)]!)
    .replace(/\./g, '٫')
    .replace(/,/g, '٬');
}

/** Rounds a decimal string half away from zero to `decimals` places, without floats. */
export function roundDecimal(value: string, decimals: number): string {
  const m = /^(-?)(\d+)(?:\.(\d*))?$/.exec(value.trim());
  if (!m) throw new Error(`Not a decimal: ${value}`);
  const sign = m[1] ?? '';
  const frac = (m[3] ?? '').padEnd(decimals + 1, '0');
  let digits = BigInt(m[2]! + frac.slice(0, decimals));
  if (frac.charCodeAt(decimals) >= 53) digits += 1n; // the next digit is 5 or more
  const text = digits.toString().padStart(decimals + 1, '0');
  const whole = decimals ? text.slice(0, -decimals) : text;
  const out = decimals ? `${whole}.${text.slice(-decimals)}` : whole;
  return /^[0.]*$/.test(out) ? out : `${sign}${out}`;
}

/** "1,234.50" for a decimal string at the given decimals. */
export function groupDecimal(value: string, decimals: number): string {
  const rounded = roundDecimal(value, decimals);
  const neg = rounded.startsWith('-');
  const [whole, frac] = (neg ? rounded.slice(1) : rounded).split('.');
  const grouped = whole!.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  return `${neg ? '-' : ''}${grouped}${frac !== undefined ? `.${frac}` : ''}`;
}

export function formatMoney(m: Money, digits: DigitSetting, withCurrency = true): string {
  const text = groupDecimal(m.amount, m.decimals);
  return applyDigits(withCurrency ? `${text} ${m.currency}` : text, digits);
}

export function formatQuantity(value: string, digits: DigitSetting): string {
  const trimmed = value.includes('.') ? value.replace(/0+$/, '').replace(/\.$/, '') : value;
  return applyDigits(groupDecimal(trimmed, (trimmed.split('.')[1] ?? '').length), digits);
}

export function formatPercent(value: string, digits: DigitSetting): string {
  const trimmed = value.includes('.') ? value.replace(/0+$/, '').replace(/\.$/, '') : value;
  return applyDigits(`${trimmed}%`, digits);
}

/** 2027-03-05 for a business date string; never parsed through the machine's own zone. */
export function formatDate(iso: string, digits: DigitSetting): string {
  return applyDigits(iso, digits);
}

/** The Umm al-Qura date of a Gregorian business date, for display only. */
export function hijriOf(iso: string, language: 'en' | 'ar', digits: DigitSetting): string {
  const [y, m, d] = iso.split('-').map(Number);
  const at = new Date(Date.UTC(y!, m! - 1, d!, 12));
  const locale =
    language === 'ar' ? 'ar-SA-u-ca-islamic-umalqura-nu-latn' : 'en-US-u-ca-islamic-umalqura-nu-latn';
  const text = new Intl.DateTimeFormat(locale, {
    timeZone: 'UTC',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(at);
  // The locale's own pattern already ends with the era (AH / هـ).
  return applyDigits(text, digits);
}

/** A date and time in Riyadh, "2027-03-05 14:30". */
export function riyadhStamp(at: Date, digits: DigitSetting): string {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Riyadh',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  }).formatToParts(at);
  const g = (t: string) => parts.find((p) => p.type === t)!.value;
  return applyDigits(`${g('year')}-${g('month')}-${g('day')} ${g('hour')}:${g('minute')}`, digits);
}

export function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}
