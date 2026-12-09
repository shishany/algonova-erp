import { describe, expect, it } from 'vitest';
import {
  addBusinessDays,
  businessDaysBetween,
  checkExpression,
  Decimal,
  evaluateCondition,
  run,
  type Env,
  type Value,
} from './index';

const record: Record<string, Value> = {
  net_amount: Decimal.parse('1200.50'),
  delivery_date: '2026-12-01',
  order_date: '2026-12-10',
  status: 'draft',
  lines: [Decimal.parse('10.10'), Decimal.parse('20.20')],
  empty: null,
};
const env: Env = {
  today: '2026-12-09',
  get: (p) => (p.length === 1 ? record[p[0]!] : p[0] === 'lines' ? record.lines : undefined),
  config: (k) => (k === 'vat.standard_rate' ? Decimal.parse('15') : undefined),
};

describe('expression language', () => {
  it('computes exact decimals, never floats', () => {
    expect(run('0.1 + 0.2', env)?.toString()).toBe('0.3');
    expect(run('net_amount * 3', env)?.toString()).toBe('3601.5');
    expect(run('round(10 / 3, 2)', env)?.toString()).toBe('3.33');
  });
  it('compares, combines and tests membership', () => {
    expect(run('delivery_date < order_date', env)).toBe(true);
    expect(run("status in ('draft', 'sent') and net_amount between 1000 and 2000", env)).toBe(true);
    expect(run('not (net_amount > 5000)', env)).toBe(true);
  });
  it('treats every comparison with an empty value as false, except is empty', () => {
    expect(run('empty = 1', env)).toBe(false);
    expect(run('empty != 1', env)).toBe(false);
    expect(run('empty < 1', env)).toBe(false);
    expect(run('empty is empty', env)).toBe(true);
    expect(run('net_amount is not empty', env)).toBe(true);
  });
  it('aggregates lines and reads dated configuration', () => {
    expect(run('sum(lines.qty)', env)?.toString()).toBe('30.3');
    expect(run('count(lines.qty)', env)?.toString()).toBe('2');
    expect(run("config('vat.standard_rate', order_date)", env)?.toString()).toBe('15');
  });
  it('counts business days on the Saudi calendar (Friday and Saturday off)', () => {
    // Thu 10 Dec 2026 → Sun 13 Dec is one working day; the next Thursday is five.
    expect(businessDaysBetween('2026-12-10', '2026-12-13')).toBe(1);
    expect(businessDaysBetween('2026-12-10', '2026-12-17')).toBe(5);
    expect(businessDaysBetween('2026-12-10', '2026-12-17', new Set(['2026-12-14']))).toBe(4);
    expect(addBusinessDays('2026-12-10', 1)).toBe('2026-12-13');
  });
  it('rejects bad syntax and unknown names before anything runs', () => {
    expect(checkExpression('net_amount >', { fields: { net_amount: { type: 'money' } } })).not.toEqual([]);
    expect(checkExpression('nope > 1', { fields: {} })).toContain('Unknown field nope');
    expect(checkExpression('wat(1)', { fields: {} })).toContain('Unknown function wat');
    expect(
      checkExpression('a + b', {
        fields: { a: { type: 'money', currencyField: 'ca' }, b: { type: 'money', currencyField: 'cb' } },
      }),
    ).toContain('Amounts in different currencies cannot be added or subtracted');
    expect(checkExpression('a + 1', { fields: { a: { type: 'money', currencyField: 'ca' } } })).toEqual([]);
  });
});

describe('condition builder', () => {
  const cond = {
    any: [
      { all: [{ field: 'netAmount', currency: 'SAR', op: '>' as const, value: '100000' }] },
      { all: [{ field: 'netAmount', currency: 'USD', op: '>' as const, value: '27000' }] },
    ],
  };
  it('matches an empty condition and groups with or of and', () => {
    expect(evaluateCondition(undefined, { fields: {} })).toBe(true);
    expect(
      evaluateCondition(
        { any: [{ all: [{ field: 'g', op: 'in', value: ['202', '204'] }] }] },
        { fields: { g: '204' } },
      ),
    ).toBe(true);
    expect(
      evaluateCondition(
        {
          any: [
            {
              all: [
                { field: 'g', op: '=', value: 'a' },
                { field: 'h', op: '=', value: 'b' },
              ],
            },
          ],
        },
        { fields: { g: 'a', h: 'x' } },
      ),
    ).toBe(false);
  });
  it('compares an amount in its own currency', () => {
    expect(evaluateCondition(cond, { fields: { netAmount: '150000' }, currency: 'SAR' })).toBe(true);
    expect(
      evaluateCondition(cond, { fields: { netAmount: '90000' }, currency: 'SAR', rateFor: () => '0.2666' }),
    ).toBe(false);
  });
  it('takes the stricter path when the currency matches no threshold and no dated rate exists', () => {
    expect(evaluateCondition(cond, { fields: { netAmount: '10' }, currency: 'JOD' })).toBe(true);
  });
  it('converts at the dated rate when one exists', () => {
    // 100,000 JOD at 5.29 SAR/JOD = 529,000 SAR > 100,000; 1,000 JOD = 5,290 SAR < 100,000 (and < 27,000 USD at 1.41).
    const rate = (from: string, to: string) =>
      from === 'JOD' && to === 'SAR' ? '5.29' : from === 'JOD' && to === 'USD' ? '1.41' : undefined;
    expect(evaluateCondition(cond, { fields: { netAmount: '100000' }, currency: 'JOD', rateFor: rate })).toBe(
      true,
    );
    expect(evaluateCondition(cond, { fields: { netAmount: '1000' }, currency: 'JOD', rateFor: rate })).toBe(
      false,
    );
  });
});
