'use client';
import { cn, controlClass, Field } from '@algonova/ui';
import * as React from 'react';
import { usePreferences } from '../../providers';

/** The look of a native select, the same as the funding dialog on the custody page. */
export const selectClass = cn(controlClass, 'h-10 text-sm');

export interface Choice {
  value: string;
  label: string;
}

/** A labelled native select with a blank first choice. */
export function SelectField({
  id,
  label,
  value,
  onChange,
  choices,
  required,
  hint,
  blank = true,
}: {
  id: string;
  label: string;
  value: string;
  onChange: (v: string) => void;
  choices: Choice[];
  required?: boolean;
  hint?: string;
  blank?: boolean;
}) {
  return (
    <Field id={id} label={label} required={required} hint={hint}>
      <select className={selectClass} value={value} onChange={(e) => onChange(e.target.value)}>
        {blank ? <option value="">—</option> : null}
        {choices.map((c) => (
          <option key={c.value} value={c.value}>
            {c.label}
          </option>
        ))}
      </select>
    </Field>
  );
}

/** Picks the English or Arabic text of an option by the person's language. */
export function useLocalText() {
  const { locale } = usePreferences();
  return (o: { en: string; ar: string }) => (locale === 'ar' ? o.ar || o.en : o.en || o.ar);
}

// Exact decimal arithmetic on text, four places (CLAUDE.md rule 5: never floats for money).
const SCALE = 10_000n;
/** `"12.5"` → 125000n. Anything that is not a plain decimal gives null. */
export function toUnits(v: string): bigint | null {
  const t = v.trim();
  if (!/^-?\d+(\.\d{1,4})?$/.test(t)) return null;
  const neg = t.startsWith('-');
  const [w = '0', f = ''] = t.replace('-', '').split('.');
  const n = BigInt(w) * SCALE + BigInt(f.padEnd(4, '0'));
  return neg ? -n : n;
}
export function fromUnits(n: bigint): string {
  const neg = n < 0n;
  const a = (neg ? -n : n).toString().padStart(5, '0');
  return `${neg ? '-' : ''}${a.slice(0, -4)}.${a.slice(-4)}`;
}
/** quantity × price − discount, then tax at a percentage rate; rounds half up to four places. */
export function lineAmounts(quantity: string, unitPrice: string, discount: string, ratePct: string) {
  const q = toUnits(quantity),
    p = toUnits(unitPrice),
    d = toUnits(discount || '0'),
    r = toUnits(ratePct || '0');
  if (q === null || p === null || d === null || r === null) return null;
  const gross = (q * p + SCALE / 2n) / SCALE;
  const net = gross - d;
  const tax = (net * r + 50n * SCALE) / (100n * SCALE);
  return { net, tax, total: net + tax };
}
