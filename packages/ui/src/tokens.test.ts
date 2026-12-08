import { describe, expect, it } from 'vitest';
import { cssVariables, themes, tokensCss } from './tokens';

describe('tokens', () => {
  it('define the same colour tokens in light and dark', () => {
    expect(Object.keys(themes.dark).sort()).toEqual(Object.keys(themes.light).sort());
  });
  it('use only valid colour values', () => {
    for (const theme of Object.values(themes))
      for (const v of Object.values(theme)) expect(v).toMatch(/^(#[0-9A-F]{6}|rgba\([\d.,\s]+\))$/);
  });
  it('expose CSS variables for both themes', () => {
    expect(cssVariables('light')['--primary']).toBe('#0A72AD');
    expect(cssVariables('dark')['--primary']).toBe('#1EA7E8');
    expect(cssVariables('light')['--radius-card']).toBe('16px');
    expect(tokensCss()).toContain('html.dark{');
  });
});
