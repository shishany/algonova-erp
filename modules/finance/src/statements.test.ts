import { describe, expect, it } from 'vitest';
import { formatDecimal, renderPack, type Pack } from './statements';

// The pack's printing is pure: exact decimal text in, direction and language out (financial-statements.md §3.7, §10 #6).
describe('formatDecimal', () => {
  it('groups thousands and keeps the exact digits, never touching a float', () => {
    expect(formatDecimal('1234567.8900', 2)).toBe('1,234,567.89');
    expect(formatDecimal('-86999.7500', 2)).toBe('-86,999.75');
    expect(formatDecimal('0.1000', 3)).toBe('0.100');
    expect(formatDecimal('12345678901234567.1234', 4)).toBe('12,345,678,901,234,567.1234');
  });
  it('shows zero without a sign and passes through what is not a number', () => {
    expect(formatDecimal('-0.0000', 2)).toBe('0.00');
    expect(formatDecimal(null)).toBe('');
    expect(formatDecimal('n/a')).toBe('n/a');
  });
});

const pack: Pack = {
  template: 'standard',
  context: 'company',
  company: {
    code: 'X',
    name_en: 'X',
    name_ar: 'X',
    legal_name_en: 'Algonova Test',
    legal_name_ar: 'ألغونوفا اختبار',
    currency: 'SAR',
  },
  from: '2027-03-01',
  to: '2027-03-31',
  provisional: true,
  statements: [
    {
      definition: {
        key: 'income',
        kind: 'income',
        version: 1,
        name_en: 'Income statement',
        name_ar: 'قائمة الدخل',
      },
      context: 'company',
      currency: 'SAR',
      from: '2027-03-01',
      to: '2027-03-31',
      computed_at: '2026-12-22T00:00:00Z',
      provisional: true,
      soft_closed: false,
      columns: [{ key: 'period', label_en: 'Period', label_ar: 'الفترة' }],
      rows: [
        {
          key: 'net',
          kind: 'total',
          level: 0,
          label_en: 'Net profit',
          label_ar: 'صافي الربح',
          amounts: { period: '18999.7500' },
        },
      ],
      blockers: [],
    },
  ],
  signoffs: [],
};

describe('renderPack', () => {
  it('prints English left to right, Arabic right to left, and both with each block in its own direction', () => {
    const en = renderPack(pack, 'en');
    const ar = renderPack(pack, 'ar');
    const both = renderPack(pack, 'both');
    expect(en).toContain('dir="ltr"');
    expect(en).not.toContain('dir="rtl"');
    expect(ar).toContain('dir="rtl"');
    expect(ar).toContain('صافي الربح');
    expect(ar).not.toContain('Net profit');
    expect(both).toContain('lang="en" dir="ltr"');
    expect(both).toContain('lang="ar" dir="rtl"');
    expect(en).toContain('18,999.75');
  });
  it('uses logical CSS only, no colour literals, and escapes what it prints', () => {
    const html = renderPack({ ...pack, company: { ...pack.company, legal_name_en: '<b>&' } }, 'both');
    expect(html).not.toMatch(/(?:margin|padding|border)-(?:left|right)|text-align:\s*(?:left|right)/);
    expect(html).not.toMatch(/[^&]#[0-9a-fA-F]{3,8}\b/);
    expect(html).toContain('&lt;b&gt;&amp;');
    expect(html).toContain('Provisional');
  });
});
