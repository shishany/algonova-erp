import { describe, expect, it } from 'vitest';
import {
  applyDigits,
  formatMoney,
  formatPercent,
  formatQuantity,
  groupDecimal,
  hijriOf,
  riyadhStamp,
  roundDecimal,
} from './format';

describe('exact formatting', () => {
  it('rounds half away from zero without floats', () => {
    expect(roundDecimal('1234.5678', 2)).toBe('1234.57');
    expect(roundDecimal('0.005', 2)).toBe('0.01');
    expect(roundDecimal('0.1', 3)).toBe('0.100');
    expect(roundDecimal('2.675', 2)).toBe('2.68');
    expect(roundDecimal('-1.005', 2)).toBe('-1.01');
    expect(roundDecimal('-0.004', 2)).toBe('0.00');
    expect(roundDecimal('9.995', 2)).toBe('10.00');
    expect(roundDecimal('12', 0)).toBe('12');
  });
  it('groups thousands and keeps the currency decimals', () => {
    expect(groupDecimal('1234567.5', 2)).toBe('1,234,567.50');
    expect(formatMoney({ amount: '1234.5000', currency: 'JOD', decimals: 3 }, 'western')).toBe(
      '1,234.500 JOD',
    );
    expect(formatMoney({ amount: '115.0000', currency: 'SAR', decimals: 2 }, 'western', false)).toBe(
      '115.00',
    );
  });
  it('digit setting: Western by default, Arabic-Indic on request', () => {
    expect(applyDigits('12.5', 'western')).toBe('12.5');
    expect(applyDigits('1,234.50', 'arabic_indic')).toBe('١٬٢٣٤٫٥٠');
    expect(formatMoney({ amount: '10', currency: 'SAR', decimals: 2 }, 'arabic_indic')).toBe('١٠٫٠٠ SAR');
    expect(formatPercent('15.0000', 'western')).toBe('15%');
    expect(formatQuantity('2.0000', 'western')).toBe('2');
    expect(formatQuantity('1.5000', 'western')).toBe('1.5');
  });
  it('Hijri is for display, from the Gregorian business date', () => {
    expect(hijriOf('2027-03-05', 'en', 'western')).toMatch(/AH$/);
    expect(hijriOf('2027-03-05', 'ar', 'western')).toMatch(/هـ$/);
  });
  it('time is shown in Riyadh', () => {
    expect(riyadhStamp(new Date('2027-03-05T21:30:00Z'), 'western')).toBe('2027-03-06 00:30');
  });
});
