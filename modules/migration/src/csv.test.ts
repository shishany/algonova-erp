import { describe, expect, it } from 'vitest';
import { normaliseNumberText, parseCsv, safeCell, westernDigits, writeCsv } from './csv';
import { PARTY_IMPORT, PRODUCT_IMPORT, rowHash, templateCsv, templateVersion } from './definitions';

describe('reading a file', () => {
  it('reads quotes, line breaks inside quotes, a byte-order mark and a semicolon delimiter', () => {
    expect(parseCsv('\uFEFFa;b\r\n"x;1";"he said ""hi"""\r\n"two\nlines";z')).toEqual([
      ['a', 'b'],
      ['x;1', 'he said "hi"'],
      ['two\nlines', 'z'],
    ]);
  });
  it('refuses a file with an open quote and a file that is not text', () => {
    expect(() => parseCsv('a,b\n"open,1')).toThrow();
    expect(() => parseCsv('a,b\u0000\n1,2')).toThrow();
  });
  it('reads Arabic-Indic digits and separators as exact decimal text', () => {
    expect(westernDigits('\u0661\u0662\u0663')).toBe('123');
    expect(normaliseNumberText('\u0661\u066C\u0662\u0663\u0664\u066B\u0665\u0660')).toBe('1234.50');
  });
  it('writes a cell that starts with = + - or @ as text', () => {
    expect(safeCell('=1+1')).toBe("'=1+1");
    expect(safeCell('-5')).toBe("'-5");
    expect(writeCsv([['=cmd', 'ok, fine']])).toBe(`'=cmd,"ok, fine"`);
  });
});

describe('import definitions', () => {
  it('a party row is read, defaulted with an assumption and hashed by content', () => {
    const n = PARTY_IMPORT.normalise({
      external_id: ' A-1 ',
      kind: 'Organisation',
      name_en: 'Acme',
      country: 'sa',
      roles: 'customer; supplier',
      mobile: '\u0660\u0665\u0660 123',
    });
    expect(n.issues.filter((i) => i.severity === 'error')).toEqual([]);
    expect(n.values).toMatchObject({
      externalId: 'A-1',
      country: 'SA',
      language: 'ar',
      roles: ['customer', 'supplier'],
      mobile: '050123',
    });
    expect(n.issues.map((i) => i.category)).toContain('language_assumed');
    expect(rowHash(n.values)).toBe(rowHash({ ...n.values }));
    expect(rowHash(n.values)).not.toBe(rowHash({ ...n.values, nameEn: 'Acme 2' }));
  });
  it('rejects a bad kind, no name and an unknown role', () => {
    const n = PARTY_IMPORT.normalise({ external_id: 'x', kind: 'thing', country: 'SAU', roles: 'king' });
    expect(
      n.issues
        .filter((i) => i.severity === 'error')
        .map((i) => i.code)
        .sort(),
    ).toEqual(['invalid_value', 'invalid_value', 'invalid_value', 'name_required']);
  });
  it('the template has English keys, Arabic labels and an example, and its version changes with the fields', () => {
    const csv = parseCsv(templateCsv(PRODUCT_IMPORT));
    expect(csv[0]).toContain('category_code');
    expect(csv[1]).toContain('\u0631\u0645\u0632 \u0627\u0644\u062A\u0635\u0646\u064A\u0641');
    expect(csv[2]![0]).toMatch(/^\(example\)/);
    expect(templateVersion(PRODUCT_IMPORT)).not.toBe(templateVersion(PARTY_IMPORT));
  });
});
