/** WCAG 2.2 contrast ratio helpers, and the list of text/background pairs the design system promises. */
import { type ColorToken, type ThemeName, themes } from './tokens';

function channel(c: number): number {
  const s = c / 255;
  return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
}

/** Relative luminance of a `#RRGGBB` or `#RGB` colour. */
export function luminance(hex: string): number {
  const h = hex.replace('#', '');
  const full = h.length === 3 ? h.replace(/./g, (c) => c + c) : h;
  const [r, g, b] = [0, 2, 4].map((i) => parseInt(full.slice(i, i + 2), 16)) as [number, number, number];
  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b);
}

/** Contrast ratio between two opaque colours (1 to 21). */
export function contrastRatio(a: string, b: string): number {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x) as [number, number];
  return (hi + 0.05) / (lo + 0.05);
}

/** WCAG AA for normal text. */
export const AA_TEXT = 4.5;

/** Every text colour the system puts on a background, per theme: [text token, background token]. */
export const textPairs: readonly [ColorToken, ColorToken][] = [
  // Body text on surfaces
  ['text-primary', 'surface-page'],
  ['text-primary', 'surface-card'],
  ['text-primary', 'surface-subtle'],
  ['text-primary', 'surface-hover'],
  ['text-secondary', 'surface-card'],
  ['text-secondary', 'surface-page'],
  ['text-muted', 'surface-card'],
  ['text-muted', 'surface-page'],
  ['text-muted', 'surface-subtle'],
  ['link', 'surface-card'],
  ['link', 'surface-page'],
  // Text on every brand colour
  ['on-primary', 'primary'],
  ['on-primary', 'primary-hover'],
  ['primary-strong', 'primary-tint'],
  ['on-navy', 'brand-navy'],
  ['on-sky', 'brand-sky'],
  ['on-gold', 'brand-gold'],
  ['on-charcoal', 'brand-charcoal'],
  // Shell
  ['text-on-sidebar', 'surface-sidebar'],
  ['text-on-sidebar-muted', 'surface-sidebar'],
  ['text-on-sidebar', 'surface-sidebar-active'],
  ['text-primary', 'surface-header'],
  ['primary-strong', 'surface-header'],
  ['text-on-toast', 'surface-toast'],
  // Status pills
  ['success', 'success-bg'],
  ['warning', 'warning-bg'],
  ['danger', 'danger-bg'],
  ['info', 'info-bg'],
  ['neutral', 'neutral-bg'],
  ['on-danger-solid', 'danger-solid'],
  ['danger', 'surface-card'],
];

export interface PairResult {
  theme: ThemeName;
  text: ColorToken;
  background: ColorToken;
  ratio: number;
  pass: boolean;
}

export function checkPairs(): PairResult[] {
  return (['light', 'dark'] as const).flatMap((theme) =>
    textPairs.map(([text, background]) => {
      const ratio = contrastRatio(themes[theme][text], themes[theme][background]);
      return { theme, text, background, ratio, pass: ratio >= AA_TEXT };
    }),
  );
}
