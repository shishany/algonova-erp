import { describe, expect, it } from 'vitest';
import { defaultLocale, dirFor, isLocale, otherLocale } from './config';
import {
  formatDate,
  formatDateTime,
  formatHijri,
  formatMoney,
  formatNA,
  formatNumber,
  formatPct,
  formatQuantity,
  isDecimal,
  todayInRiyadh,
} from './format';

/** Intl uses no-break spaces between number and unit; compare with plain spaces. */
const sp = (s: string) => s.replace(/[\u00a0\u202f]/g, ' ');

describe('locale config', () => {
  it('defaults to English and maps direction', () => {
    expect(defaultLocale).toBe('en');
    expect(dirFor('en')).toBe('ltr');
    expect(dirFor('ar')).toBe('rtl');
    expect(otherLocale('en')).toBe('ar');
    expect(isLocale('fr')).toBe(false);
  });
});

describe('formatMoney', () => {
  it('keeps each currency with its decimals: SAR 2, JOD 3, OMR 3', () => {
    expect(formatMoney({ amount: '1234567.5', currency: 'SAR' })).toBe('SAR 1,234,567.50');
    expect(formatMoney({ amount: '8450.75', currency: 'JOD' })).toBe('JOD 8,450.750');
    expect(formatMoney({ amount: '3120.5', currency: 'OMR' })).toBe('OMR 3,120.500');
  });
  it('writes the Arabic currency label after the amount, with Latin digits by default', () => {
    expect(formatMoney({ amount: '1234567.5', currency: 'SAR' }, { locale: 'ar' })).toBe('1,234,567.50 ر.س');
    expect(formatMoney({ amount: '8450.75', currency: 'JOD' }, { locale: 'ar' })).toBe('8,450.750 د.أ');
    expect(formatMoney({ amount: '3120.5', currency: 'OMR' }, { locale: 'ar' })).toBe('3,120.500 ر.ع');
  });
  it('never goes through floating point', () => {
    // 2^53 + 1 and 20 significant digits survive exactly.
    expect(formatMoney({ amount: '9007199254740993.00', currency: 'SAR' })).toBe(
      'SAR 9,007,199,254,740,993.00',
    );
    expect(formatMoney({ amount: '90071992547409931.15', currency: 'SAR' })).toBe(
      'SAR 90,071,992,547,409,931.15',
    );
    expect(formatMoney({ amount: 125n, currency: 'OMR' })).toBe('OMR 125.000');
  });
  it('rounds half away from zero to the currency decimals', () => {
    expect(formatMoney({ amount: '0.005', currency: 'SAR' })).toBe('SAR 0.01');
    expect(formatMoney({ amount: '1.0005', currency: 'JOD' })).toBe('JOD 1.001');
  });
  it('keeps a leading minus for negatives and no sign for zero', () => {
    expect(formatMoney({ amount: '-3120.5', currency: 'OMR' })).toBe('-OMR 3,120.500');
    expect(formatMoney({ amount: '-3120.5', currency: 'OMR' }, { locale: 'ar' })).toBe('-3,120.500 ر.ع');
    expect(formatMoney({ amount: '-0.00', currency: 'SAR' })).toBe('SAR 0.00');
  });
  it('has a compact form for dashboards', () => {
    expect(formatMoney({ amount: '12400000', currency: 'SAR' }, { compact: true })).toBe('SAR 12.4M');
    expect(sp(formatMoney({ amount: '12400000', currency: 'SAR' }, { compact: true, locale: 'ar' }))).toBe(
      '12.4 مليون ر.س',
    );
  });
  it('supports Arabic-Indic digits when a company asks for them', () => {
    expect(formatMoney({ amount: '1234567.5', currency: 'SAR' }, { locale: 'ar', digits: 'arab' })).toBe(
      '١٬٢٣٤٬٥٦٧٫٥٠ ر.س',
    );
  });
  it('shows N/A for missing or invalid values, never 0', () => {
    expect(formatMoney(null)).toBe('N/A');
    expect(formatMoney({ amount: 'abc', currency: 'SAR' }, { locale: 'ar' })).toBe('غير متاح');
    // @ts-expect-error — unknown currency at runtime
    expect(formatMoney({ amount: '1', currency: 'USD' })).toBe('N/A');
    expect(formatNA({ locale: 'ar' })).toBe('غير متاح');
  });
});

describe('numbers, quantities and percentages', () => {
  it('formats in both locales', () => {
    expect(formatNumber(1234.567)).toBe('1,234.57');
    expect(formatNumber('1234.567', { locale: 'ar' })).toBe('1,234.57');
    expect(formatNumber(850_000, { compact: true })).toBe('850K');
    expect(formatNumber(null)).toBe('N/A');
    expect(formatNumber(Number.NaN)).toBe('N/A');
  });
  it('formats quantities exactly with the unit precision', () => {
    expect(formatQuantity('42.5', { decimals: 3 })).toBe('42.500');
    expect(formatQuantity('1000')).toBe('1,000');
  });
  it('reads percentages from fractions', () => {
    expect(formatPct('0.15', { decimals: 0 })).toBe('15%');
    expect(formatPct(0.15, { locale: 'ar', decimals: 0 })).toBe('15٪');
    expect(formatPct(0.14, { signed: true, decimals: 0 })).toBe('+14%');
    expect(formatPct(null)).toBe('N/A');
  });
  it('recognises exact decimals', () => {
    expect(isDecimal('-12.50')).toBe(true);
    expect(isDecimal(10n)).toBe(true);
    expect(isDecimal('1e5')).toBe(false);
    expect(isDecimal(1.5)).toBe(false);
  });
});

describe('dates', () => {
  it('formats Gregorian calendar dates in Riyadh time without drift', () => {
    expect(formatDate('2026-12-08')).toBe('8 Dec 2026');
    expect(formatDate('2026-12-08', { style: 'full' })).toBe('Tuesday, 8 December 2026');
    expect(formatDate('2026-12-08', { locale: 'ar' })).toBe('8 ديسمبر 2026');
    // 23:30 UTC on 7 Dec is already 8 Dec in Riyadh.
    expect(formatDate('2026-12-07T23:30:00Z')).toBe('8 Dec 2026');
    expect(formatDate('not a date')).toBe('N/A');
  });
  it('formats date and time on a 24-hour clock', () => {
    expect(formatDateTime('2026-12-08T11:05:00Z')).toBe('8 Dec 2026, 14:05');
    expect(formatDateTime('2026-12-08T11:05:00Z', { locale: 'ar' })).toBe('8 ديسمبر 2026، 14:05');
  });
  it('shows the Hijri (Umm al-Qura) form', () => {
    expect(formatHijri('2026-12-08')).toBe('28 Jumada II 1448 AH');
    expect(formatHijri('2026-12-08', { locale: 'ar' })).toBe('28 جمادى الآخرة 1448 هـ');
  });
  it("gives today's date in Riyadh", () => {
    expect(todayInRiyadh(new Date('2026-12-07T22:00:00Z'))).toBe('2026-12-08');
  });
});
