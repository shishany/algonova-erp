/**
 * Algonova design tokens — the single source of truth.
 *
 * Everything else is generated from this file: the CSS variables (`cssVariables`, injected by the Tailwind
 * preset and exported as `tokensCss`), the Tailwind preset's colour, type, radius, shadow and motion scales, and
 * the WCAG contrast test (`contrast.test.ts`). Screens never use these hex values directly: they use the Tailwind
 * token classes (`bg-card`, `text-ink`, `bg-primary`…), which resolve to the CSS variables below.
 *
 * Brand values come from CLAUDE.md (Ocean, Navy, Sky, Gold, Charcoal). Dark mode follows the executive-intelligence
 * brand dark (navy family), adapted to the ERP palette.
 */

/** Raw brand colours. */
export const brand = {
  ocean: '#0A72AD', // primary
  navy: '#0C3A5C',
  sky: '#1EA7E8', // logo mark
  gold: '#D4A64C', // accent
  charcoal: '#404041', // text
} as const;

/** Neutral scale (cool grey, anchored on Algonova charcoal at 700). */
export const neutral = {
  0: '#FFFFFF',
  50: '#F5F7F9',
  100: '#EDF0F3',
  200: '#DFE4E9',
  300: '#C5CDD5',
  400: '#98A2AD',
  500: '#6E7781',
  600: '#575C63',
  700: '#404041',
  800: '#2A2B2D',
  900: '#17181A',
} as const;

export type ThemeName = 'light' | 'dark';

/**
 * Semantic colour tokens. Names are the CSS variable names without the leading `--`.
 * Each theme defines every key (checked by `tokens.test.ts`).
 */
export const themes = {
  light: {
    // Brand
    'brand-ocean': brand.ocean,
    'brand-navy': brand.navy,
    'brand-sky': brand.sky,
    'brand-gold': brand.gold,
    'brand-charcoal': brand.charcoal,
    // Primary action (buttons, selected states, links)
    primary: brand.ocean,
    'primary-hover': '#085C8C',
    'on-primary': '#FFFFFF',
    'primary-tint': '#E6F2F9', // selected row / active nav background
    'primary-strong': '#075783', // brand-coloured text on the tint
    // Text on the other brand colours
    'on-navy': '#FFFFFF',
    'on-sky': '#06263D',
    'on-gold': brand.navy,
    'on-charcoal': '#FFFFFF',
    // Surfaces
    'surface-page': '#F4F6F8',
    'surface-card': '#FFFFFF',
    'surface-subtle': '#F8FAFB',
    'surface-hover': '#EEF3F7',
    'surface-header': '#FFFFFF',
    'surface-sidebar': brand.navy,
    'surface-sidebar-active': '#14507D',
    'surface-toast': '#0A2A43',
    'surface-overlay': 'rgba(10, 30, 48, 0.5)',
    // Text
    'text-primary': brand.charcoal,
    'text-secondary': neutral[600],
    'text-muted': '#636970',
    'text-on-sidebar': '#FFFFFF',
    'text-on-sidebar-muted': '#C4D3E0',
    'text-on-toast': '#FFFFFF',
    link: brand.ocean,
    'link-hover': '#085C8C',
    // Lines
    line: neutral[200],
    'line-soft': neutral[100],
    'line-control': '#A7B0BA',
    // Status — always paired with a word or icon, never colour alone
    success: '#1D6B3E',
    'success-bg': '#E5F4EA',
    warning: '#8A5300',
    'warning-bg': '#FFF3DC',
    danger: '#B42318',
    'danger-bg': '#FDECEA',
    info: '#075783',
    'info-bg': '#E6F2F9',
    neutral: neutral[600],
    'neutral-bg': neutral[100],
    'danger-solid': '#B42318',
    'on-danger-solid': '#FFFFFF',
    // Charts
    'chart-1': brand.ocean,
    'chart-2': brand.sky,
    'chart-3': brand.navy,
    'chart-4': brand.gold,
    'chart-5': '#2E9E5B',
    'chart-6': neutral[400],
  },
  dark: {
    'brand-ocean': brand.ocean,
    'brand-navy': brand.navy,
    'brand-sky': brand.sky,
    'brand-gold': brand.gold,
    'brand-charcoal': brand.charcoal,
    primary: brand.sky,
    'primary-hover': '#5CC2F0',
    'on-primary': '#06263D',
    'primary-tint': '#123F5E',
    'primary-strong': '#8FD6F5',
    'on-navy': '#FFFFFF',
    'on-sky': '#06263D',
    'on-gold': brand.navy,
    'on-charcoal': '#FFFFFF',
    'surface-page': '#082339',
    'surface-card': '#0E304C',
    'surface-subtle': '#0B2A43',
    'surface-hover': '#133A59',
    'surface-header': '#0A2840',
    'surface-sidebar': '#061C2E',
    'surface-sidebar-active': '#123F5E',
    'surface-toast': '#021321',
    'surface-overlay': 'rgba(2, 10, 18, 0.65)',
    'text-primary': '#FFFFFF',
    'text-secondary': '#D3DEE7',
    'text-muted': '#A9BCCB',
    'text-on-sidebar': '#FFFFFF',
    'text-on-sidebar-muted': '#A9BCCB',
    'text-on-toast': '#FFFFFF',
    link: '#5CC2F0',
    'link-hover': '#8FD6F5',
    line: '#1D4A6B',
    'line-soft': '#163D5B',
    'line-control': '#3A6688',
    success: '#4ADE80',
    'success-bg': '#11382A',
    warning: '#F2B84B',
    'warning-bg': '#3B2F12',
    danger: '#FF8A80',
    'danger-bg': '#43202A',
    info: '#8FD6F5',
    'info-bg': '#123F5E',
    neutral: '#C4D3E0',
    'neutral-bg': '#163D5B',
    'danger-solid': '#E5484D',
    'on-danger-solid': '#17181A',
    'chart-1': brand.sky,
    'chart-2': '#8FD6F5',
    'chart-3': '#D3DEE7',
    'chart-4': brand.gold,
    'chart-5': '#4ADE80',
    'chart-6': '#7A93A8',
  },
} as const satisfies Record<ThemeName, Record<string, string>>;

export type ColorToken = keyof (typeof themes)['light'];

/** Type scale: [font size, line height]. Line heights are generous so Arabic diacritics never clip. */
export const typeScale = {
  xs: ['0.75rem', '1.125rem'], // 12 / 18
  sm: ['0.8125rem', '1.25rem'], // 13 / 20
  base: ['0.875rem', '1.375rem'], // 14 / 22
  md: ['1rem', '1.5rem'], // 16 / 24
  lg: ['1.125rem', '1.75rem'], // 18 / 28
  xl: ['1.25rem', '1.875rem'], // 20 / 30
  '2xl': ['1.5rem', '2.125rem'], // 24 / 34
  '3xl': ['1.875rem', '2.5rem'], // 30 / 40
  '4xl': ['2.25rem', '2.875rem'], // 36 / 46
} as const;

export const fontWeight = { regular: '400', medium: '500', semibold: '600', bold: '700' } as const;

/** Spacing on a 4 px grid (the Tailwind default scale uses the same steps: p-1 = 4 px … p-16 = 64 px). */
export const spacing = {
  0: '0',
  1: '0.25rem',
  2: '0.5rem',
  3: '0.75rem',
  4: '1rem',
  5: '1.25rem',
  6: '1.5rem',
  8: '2rem',
  10: '2.5rem',
  12: '3rem',
  16: '4rem',
} as const;

export const radius = {
  sm: '6px',
  control: '10px',
  card: '16px',
  dialog: '20px',
  pill: '999px',
} as const;

export const shadow = {
  light: {
    sm: '0 1px 2px rgba(23, 24, 26, 0.06)',
    card: '0 1px 2px rgba(23, 24, 26, 0.05), 0 6px 20px rgba(23, 24, 26, 0.06)',
    overlay: '0 12px 40px rgba(10, 30, 48, 0.22)',
    focus: '0 0 0 3px rgba(10, 114, 173, 0.35)',
  },
  dark: {
    sm: '0 1px 2px rgba(0, 0, 0, 0.35)',
    card: '0 1px 2px rgba(0, 0, 0, 0.3), 0 6px 20px rgba(0, 0, 0, 0.25)',
    overlay: '0 12px 40px rgba(0, 0, 0, 0.5)',
    focus: '0 0 0 3px rgba(30, 167, 232, 0.45)',
  },
} as const satisfies Record<ThemeName, Record<string, string>>;

export const motion = {
  duration: { fast: '120ms', base: '200ms', slow: '320ms' },
  easing: {
    standard: 'cubic-bezier(0.2, 0, 0, 1)',
    emphasized: 'cubic-bezier(0.3, 0, 0, 1)',
    exit: 'cubic-bezier(0.4, 0, 1, 1)',
  },
} as const;

/** All CSS variables of one theme, as a flat `{ '--name': value }` map. */
export function cssVariables(theme: ThemeName): Record<string, string> {
  const vars: Record<string, string> = {};
  for (const [k, v] of Object.entries(themes[theme])) vars[`--${k}`] = v;
  for (const [k, v] of Object.entries(shadow[theme])) vars[`--shadow-${k}`] = v;
  if (theme === 'light') {
    for (const [k, [size, lh]] of Object.entries(typeScale)) {
      vars[`--text-${k}`] = size;
      vars[`--leading-${k}`] = lh;
    }
    for (const [k, v] of Object.entries(neutral)) vars[`--neutral-${k}`] = v;
    for (const [k, v] of Object.entries(spacing)) vars[`--space-${k}`] = v;
    for (const [k, v] of Object.entries(radius)) vars[`--radius-${k}`] = v;
    for (const [k, v] of Object.entries(motion.duration)) vars[`--duration-${k}`] = v;
    for (const [k, v] of Object.entries(motion.easing)) vars[`--ease-${k}`] = v;
  }
  return vars;
}

/** The tokens as a stylesheet, for consumers without Tailwind (emails, print templates). */
export function tokensCss(): string {
  const block = (sel: string, vars: Record<string, string>) =>
    `${sel}{${Object.entries(vars)
      .map(([k, v]) => `${k}:${v}`)
      .join(';')}}`;
  return [
    block(':root', { ...cssVariables('light'), 'color-scheme': 'light' }),
    block('html.dark', { ...cssVariables('dark'), 'color-scheme': 'dark' }),
  ].join('\n');
}
