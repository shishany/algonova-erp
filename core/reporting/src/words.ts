// Amount in words (report-designer.md §4.4 step 4). Exact: the amount is a decimal string, never a float. The unit and
// subunit names, the decimals and the Arabic singular, dual and plural forms come from dated configuration
// (`reporting.currency_words.<CODE>`); a currency without that configuration cannot print in words.

export interface ArabicNoun {
  /** One: "ريال" (printed as "ريال واحد"). */
  singular: string;
  dual: string;
  /** Three to ten. */
  plural: string;
  /** Eleven and above, accusative singular ("ريالاً"). */
  accusative: string;
  /** Grammatical gender of the noun; it decides the form of the number words. */
  feminine: boolean;
}

export interface CurrencyWords {
  decimals: number;
  unit: { en: [string, string]; ar: ArabicNoun };
  sub: { en: [string, string]; ar: ArabicNoun };
}

export class WordsUnavailableError extends Error {
  constructor(public readonly currency: string) {
    super(`Amount in words is not configured for ${currency}`);
  }
}

const EN_ONES = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const EN_TENS = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
const EN_SCALES = ['', 'thousand', 'million', 'billion', 'trillion'];

function enBelow1000(n: number): string {
  const parts: string[] = [];
  const h = Math.floor(n / 100);
  const r = n % 100;
  if (h) parts.push(`${EN_ONES[h]} hundred`);
  if (r) {
    const body =
      r < 20 ? EN_ONES[r]! : `${EN_TENS[Math.floor(r / 10)]}${r % 10 ? `-${EN_ONES[r % 10]}` : ''}`;
    parts.push(h ? `and ${body}` : body);
  }
  return parts.join(' ');
}

export function integerWordsEn(n: bigint): string {
  if (n === 0n) return 'zero';
  const groups: number[] = [];
  let rest = n;
  while (rest > 0n) {
    groups.push(Number(rest % 1000n));
    rest /= 1000n;
  }
  const out: string[] = [];
  for (let i = groups.length - 1; i >= 0; i--) {
    const g = groups[i]!;
    if (!g) continue;
    const scale = EN_SCALES[i] ?? '';
    // "and" before a last group below one hundred ("one thousand and five").
    const text = enBelow1000(g);
    const needsAnd = i === 0 && g < 100 && out.length > 0;
    out.push(`${needsAnd ? 'and ' : ''}${text}${scale ? ` ${scale}` : ''}`);
  }
  return out.join(' ');
}

const AR_M = [
  '',
  'واحد',
  'اثنان',
  'ثلاثة',
  'أربعة',
  'خمسة',
  'ستة',
  'سبعة',
  'ثمانية',
  'تسعة',
  'عشرة',
  'أحد عشر',
  'اثنا عشر',
  'ثلاثة عشر',
  'أربعة عشر',
  'خمسة عشر',
  'ستة عشر',
  'سبعة عشر',
  'ثمانية عشر',
  'تسعة عشر',
];
const AR_F = [
  '',
  'واحدة',
  'اثنتان',
  'ثلاث',
  'أربع',
  'خمس',
  'ست',
  'سبع',
  'ثماني',
  'تسع',
  'عشر',
  'إحدى عشرة',
  'اثنتا عشرة',
  'ثلاث عشرة',
  'أربع عشرة',
  'خمس عشرة',
  'ست عشرة',
  'سبع عشرة',
  'ثماني عشرة',
  'تسع عشرة',
];
const AR_TENS = ['', '', 'عشرون', 'ثلاثون', 'أربعون', 'خمسون', 'ستون', 'سبعون', 'ثمانون', 'تسعون'];
const AR_HUNDREDS = [
  '',
  'مائة',
  'مائتان',
  'ثلاثمائة',
  'أربعمائة',
  'خمسمائة',
  'ستمائة',
  'سبعمائة',
  'ثمانمائة',
  'تسعمائة',
];
// One, two, three to ten, eleven and above (accusative), and the construct form of two.
const AR_SCALES: Array<{ one: string; two: string; plural: string; acc: string; construct: string } | null> =
  [
    null,
    { one: 'ألف', two: 'ألفان', plural: 'آلاف', acc: 'ألفاً', construct: 'ألفا' },
    { one: 'مليون', two: 'مليونان', plural: 'ملايين', acc: 'مليوناً', construct: 'مليونا' },
    { one: 'مليار', two: 'ملياران', plural: 'مليارات', acc: 'ملياراً', construct: 'ملياري' },
    { one: 'تريليون', two: 'تريليونان', plural: 'تريليونات', acc: 'تريليوناً', construct: 'تريليوني' },
  ];

/** 1..999 in Arabic. `feminine` is the gender of the counted noun; `construct` is "مائتا" before the noun. */
function arBelow1000(n: number, feminine: boolean, construct: boolean): string {
  const ones = feminine ? AR_F : AR_M;
  const parts: string[] = [];
  const h = Math.floor(n / 100);
  const r = n % 100;
  if (h) parts.push(h === 2 && r === 0 && construct ? 'مائتا' : AR_HUNDREDS[h]!);
  if (r) {
    if (r < 20) parts.push(ones[r]!);
    else {
      const u = r % 10;
      parts.push(u ? `${ones[u]} و${AR_TENS[Math.floor(r / 10)]}` : AR_TENS[Math.floor(r / 10)]!);
    }
  }
  return parts.join(' و');
}

/** Which of the noun's forms follows a count of three or more (one and two are handled by the caller). */
function formFor(n: bigint, noun: ArabicNoun): string {
  const r = Number(n % 100n);
  if (r >= 3 && r <= 10) return noun.plural;
  if (r === 0) return noun.singular;
  return noun.accusative; // eleven to ninety-nine, and a count ending in one or two inside a larger number
}

/** A whole count with its noun, e.g. "ثلاثة ريالات", "ريالان", "ريال واحد", "مائة ريال", "أحد عشر ريالاً". */
export function countedNounAr(n: bigint, noun: ArabicNoun): string {
  if (n === 1n) return `${noun.singular} ${noun.feminine ? 'واحدة' : 'واحد'}`;
  if (n === 2n) return noun.dual;
  const groups: number[] = [];
  let rest = n;
  while (rest > 0n) {
    groups.push(Number(rest % 1000n));
    rest /= 1000n;
  }
  const units = groups[0] ?? 0;
  const pieces: string[] = [];
  for (let i = groups.length - 1; i >= 1; i--) {
    const g = groups[i]!;
    if (!g) continue;
    const s = AR_SCALES[i]!;
    // The construct form ("ألفا ريال") only when nothing but the noun follows.
    const lastScaleBeforeNoun = units === 0 && groups.slice(1, i).every((x) => !x);
    if (g === 1) pieces.push(s.one);
    else if (g === 2) pieces.push(lastScaleBeforeNoun ? s.construct : s.two);
    else {
      const r = g % 100;
      const form = r >= 3 && r <= 10 ? s.plural : r >= 11 ? s.acc : s.one;
      pieces.push(`${arBelow1000(g, false, false)} ${form}`);
    }
  }
  if (units) pieces.push(arBelow1000(units, noun.feminine, units % 100 === 0));
  const final = formFor(n, noun);
  return `${pieces.join(' و')} ${final}`;
}

export function integerWordsAr(n: bigint, feminine = false): string {
  if (n === 0n) return 'صفر';
  const groups: number[] = [];
  let rest = n;
  while (rest > 0n) {
    groups.push(Number(rest % 1000n));
    rest /= 1000n;
  }
  const out: string[] = [];
  for (let i = groups.length - 1; i >= 0; i--) {
    const g = groups[i]!;
    if (!g) continue;
    if (i === 0) {
      out.push(arBelow1000(g, feminine, false));
      continue;
    }
    const s = AR_SCALES[i]!;
    if (g === 1) out.push(s.one);
    else if (g === 2) out.push(s.two);
    else {
      const r = g % 100;
      out.push(`${arBelow1000(g, false, false)} ${r >= 3 && r <= 10 ? s.plural : r >= 11 ? s.acc : s.one}`);
    }
  }
  return out.join(' و');
}

/** Splits "1234.50" into whole and subunit counts at the currency's decimals; refuses a value with more decimals. */
export function splitAmount(amount: string, decimals: number): { whole: bigint; sub: bigint } {
  const m = /^(\d+)(?:\.(\d+))?$/.exec(amount.trim());
  if (!m) throw new Error(`Not a non-negative decimal amount: ${amount}`);
  const frac = m[2] ?? '';
  const extra = frac.slice(decimals);
  if (/[^0]/.test(extra)) throw new Error(`${amount} has more than ${decimals} decimals`);
  return {
    whole: BigInt(m[1]!),
    sub: BigInt((frac.slice(0, decimals) + '0'.repeat(decimals)).slice(0, decimals) || '0'),
  };
}

export interface AmountWords {
  en: string;
  ar: string;
}

/** The words of an amount in one currency, in both languages. */
export function amountInWords(
  amount: string,
  currency: string,
  config: CurrencyWords | null | undefined,
): AmountWords {
  if (!config) throw new WordsUnavailableError(currency);
  const { whole, sub } = splitAmount(amount, config.decimals);
  const en: string[] = [];
  const ar: string[] = [];
  if (whole > 0n || sub === 0n) {
    en.push(`${integerWordsEn(whole)} ${whole === 1n ? config.unit.en[0] : config.unit.en[1]}`);
    ar.push(whole === 0n ? `صفر ${config.unit.ar.plural}` : countedNounAr(whole, config.unit.ar));
  }
  if (sub > 0n) {
    en.push(`${integerWordsEn(sub)} ${sub === 1n ? config.sub.en[0] : config.sub.en[1]}`);
    ar.push(countedNounAr(sub, config.sub.ar));
  }
  const cap = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);
  return { en: `${cap(en.join(' and '))} only`, ar: `فقط ${ar.join(' و')} لا غير` };
}
