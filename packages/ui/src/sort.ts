/** Sorting helpers for tables. Decimal strings are compared exactly (never through floating point). */

const DECIMAL = /^-?\d+(\.\d+)?$/;

/** Compares two exact decimal strings ("-12.50" < "3" < "10.001"). */
export function compareDecimal(a: string, b: string): number {
  const neg = (s: string) => s.startsWith('-') && /[1-9]/.test(s);
  const parts = (s: string): [string, string] => {
    const [i = '0', f = ''] = s.replace(/^-/, '').split('.');
    return [i.replace(/^0+(?=\d)/, ''), f.replace(/0+$/, '')];
  };
  const na = neg(a);
  const nb = neg(b);
  if (na !== nb) return na ? -1 : 1;
  const [ia, fa] = parts(a);
  const [ib, fb] = parts(b);
  let cmp = ia.length !== ib.length ? ia.length - ib.length : ia < ib ? -1 : ia > ib ? 1 : 0;
  if (cmp === 0) {
    const len = Math.max(fa.length, fb.length);
    const pa = fa.padEnd(len, '0');
    const pb = fb.padEnd(len, '0');
    cmp = pa < pb ? -1 : pa > pb ? 1 : 0;
  }
  return Math.sign(na ? -cmp : cmp);
}

export type SortValue = string | number | bigint | Date | null | undefined;

/** Compares two cell values: nulls last, decimals exactly, numbers and dates by value, text by locale collation. */
export function compareValues(a: SortValue, b: SortValue, collator: Intl.Collator): number {
  if (a === null || a === undefined || a === '') return b === null || b === undefined || b === '' ? 0 : 1;
  if (b === null || b === undefined || b === '') return -1;
  if (a instanceof Date && b instanceof Date) return Math.sign(a.getTime() - b.getTime());
  if (typeof a === 'number' && typeof b === 'number') return Math.sign(a - b);
  if (typeof a === 'bigint' && typeof b === 'bigint') return a < b ? -1 : a > b ? 1 : 0;
  const sa = String(a);
  const sb = String(b);
  if (DECIMAL.test(sa) && DECIMAL.test(sb)) return compareDecimal(sa, sb);
  return collator.compare(sa, sb);
}
