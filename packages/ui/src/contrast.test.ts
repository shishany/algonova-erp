import { describe, expect, it } from 'vitest';
import { AA_TEXT, checkPairs, contrastRatio } from './contrast';
import { brand } from './tokens';

describe('contrastRatio', () => {
  it('matches known WCAG values', () => {
    expect(contrastRatio('#000000', '#FFFFFF')).toBeCloseTo(21, 5);
    expect(contrastRatio('#FFFFFF', '#FFFFFF')).toBeCloseTo(1, 5);
    expect(contrastRatio(brand.ocean, '#FFFFFF')).toBeGreaterThan(AA_TEXT);
  });
});

describe('design tokens meet WCAG AA for text', () => {
  for (const r of checkPairs()) {
    it(`${r.theme}: ${r.text} on ${r.background} (${r.ratio.toFixed(2)}:1)`, () => {
      expect(r.ratio).toBeGreaterThanOrEqual(AA_TEXT);
    });
  }
});
