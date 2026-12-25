import { describe, expect, it } from 'vitest';
import {
  type CurrencyWords,
  WordsUnavailableError,
  amountInWords,
  integerWordsAr,
  integerWordsEn,
  splitAmount,
} from './words';

// report-designer.md §10 check 2: amount in words in both languages for SAR (2 decimals) and JOD and OMR (3 decimals),
// including the dual and plural Arabic forms; a currency with no configuration refuses.
const SAR: CurrencyWords = {
  decimals: 2,
  unit: {
    en: ['Saudi riyal', 'Saudi riyals'],
    ar: {
      singular: 'ريال سعودي',
      dual: 'ريالان سعوديان',
      plural: 'ريالات سعودية',
      accusative: 'ريالاً سعودياً',
      feminine: false,
    },
  },
  sub: {
    en: ['halala', 'halalas'],
    ar: { singular: 'هللة', dual: 'هللتان', plural: 'هللات', accusative: 'هللة', feminine: true },
  },
};
const JOD: CurrencyWords = {
  decimals: 3,
  unit: {
    en: ['Jordanian dinar', 'Jordanian dinars'],
    ar: {
      singular: 'دينار أردني',
      dual: 'ديناران أردنيان',
      plural: 'دنانير أردنية',
      accusative: 'ديناراً أردنياً',
      feminine: false,
    },
  },
  sub: {
    en: ['fils', 'fils'],
    ar: { singular: 'فلس', dual: 'فلسان', plural: 'فلوس', accusative: 'فلساً', feminine: false },
  },
};
const OMR: CurrencyWords = {
  decimals: 3,
  unit: {
    en: ['Omani rial', 'Omani rials'],
    ar: {
      singular: 'ريال عماني',
      dual: 'ريالان عمانيان',
      plural: 'ريالات عمانية',
      accusative: 'ريالاً عمانياً',
      feminine: false,
    },
  },
  sub: {
    en: ['baisa', 'baisa'],
    ar: { singular: 'بيسة', dual: 'بيستان', plural: 'بيسات', accusative: 'بيسة', feminine: true },
  },
};

const ar = (a: string, c: CurrencyWords = SAR) => amountInWords(a, 'XXX', c).ar;
const en = (a: string, c: CurrencyWords = SAR) => amountInWords(a, 'XXX', c).en;

describe('amount in words', () => {
  it('English: whole and subunits', () => {
    expect(en('1250.50')).toBe('One thousand two hundred and fifty Saudi riyals and fifty halalas only');
    expect(en('1.00')).toBe('One Saudi riyal only');
    expect(en('0.01')).toBe('One halala only');
    expect(en('0.00')).toBe('Zero Saudi riyals only');
    expect(en('12.345', JOD)).toBe('Twelve Jordanian dinars and three hundred and forty-five fils only');
    expect(en('5.001', OMR)).toBe('Five Omani rials and one baisa only');
    expect(integerWordsEn(1_000_005n)).toBe('one million and five');
  });

  it('Arabic: one, two, three to ten, eleven and above, hundreds and thousands (SAR, 2 decimals)', () => {
    expect(ar('1.00')).toBe('فقط ريال سعودي واحد لا غير');
    expect(ar('2.00')).toBe('فقط ريالان سعوديان لا غير');
    expect(ar('3.00')).toBe('فقط ثلاثة ريالات سعودية لا غير');
    expect(ar('10.00')).toBe('فقط عشرة ريالات سعودية لا غير');
    expect(ar('11.00')).toBe('فقط أحد عشر ريالاً سعودياً لا غير');
    expect(ar('100.00')).toBe('فقط مائة ريال سعودي لا غير');
    expect(ar('200.00')).toBe('فقط مائتا ريال سعودي لا غير');
    expect(ar('2000.00')).toBe('فقط ألفا ريال سعودي لا غير');
    expect(ar('1250.50')).toBe('فقط ألف ومائتان وخمسون ريالاً سعودياً وخمسون هللة لا غير');
    expect(ar('3000.00')).toBe('فقط ثلاثة آلاف ريال سعودي لا غير');
    expect(ar('1000000.00')).toBe('فقط مليون ريال سعودي لا غير');
  });

  it('Arabic: a feminine subunit takes feminine number forms', () => {
    expect(ar('0.01')).toBe('فقط هللة واحدة لا غير');
    expect(ar('0.02')).toBe('فقط هللتان لا غير');
    expect(ar('0.03')).toBe('فقط ثلاث هللات لا غير');
    expect(ar('0.11')).toBe('فقط إحدى عشرة هللة لا غير');
    expect(ar('0.50')).toBe('فقط خمسون هللة لا غير');
  });

  it('JOD and OMR have three decimals', () => {
    expect(ar('12.345', JOD)).toBe('فقط اثنا عشر ديناراً أردنياً وثلاثمائة وخمسة وأربعون فلساً لا غير');
    expect(ar('2.500', JOD)).toBe('فقط ديناران أردنيان وخمسمائة فلس لا غير');
    expect(ar('0.001', OMR)).toBe('فقط بيسة واحدة لا غير');
    expect(ar('3.003', OMR)).toBe('فقط ثلاثة ريالات عمانية وثلاث بيسات لا غير');
  });

  it('a currency without configuration refuses; more decimals than the currency has are refused', () => {
    expect(() => amountInWords('1.00', 'EUR', null)).toThrow(WordsUnavailableError);
    expect(() => splitAmount('1.234', 2)).toThrow();
    expect(splitAmount('1.230', 2)).toEqual({ whole: 1n, sub: 23n });
    expect(splitAmount('7', 3)).toEqual({ whole: 7n, sub: 0n });
  });

  it('plain integers', () => {
    expect(integerWordsAr(0n)).toBe('صفر');
    expect(integerWordsAr(21n)).toBe('واحد وعشرون');
    expect(integerWordsAr(21n, true)).toBe('واحدة وعشرون');
  });
});
