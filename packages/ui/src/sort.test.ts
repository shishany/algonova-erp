import { describe, expect, it } from 'vitest';
import { compareDecimal, compareValues } from './sort';

describe('compareDecimal', () => {
  it('orders exact decimals without floating point', () => {
    const values = ['10.001', '-12.50', '3', '0', '-0.5', '10.0009', '0.30', '0.3', '1000000000000000000.01'];
    expect([...values].sort(compareDecimal)).toEqual([
      '-12.50',
      '-0.5',
      '0',
      '0.30',
      '0.3',
      '3',
      '10.0009',
      '10.001',
      '1000000000000000000.01',
    ]);
    expect(compareDecimal('0.30', '0.3')).toBe(0);
    expect(compareDecimal('-0', '0')).toBe(0);
    expect(compareDecimal('9007199254740993', '9007199254740992')).toBe(1);
  });
});

describe('compareValues', () => {
  const collator = new Intl.Collator('ar');
  it('puts empty values last and collates text', () => {
    expect(compareValues(null, 'a', collator)).toBe(1);
    expect(compareValues('أحمد', 'باسم', collator)).toBeLessThan(0);
    expect(compareValues(2, 10, collator)).toBe(-1);
    expect(compareValues('2.50', '10', collator)).toBe(-1);
  });
});
