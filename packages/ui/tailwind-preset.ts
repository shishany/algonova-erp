import type { Config } from 'tailwindcss';
import plugin from 'tailwindcss/plugin';
import { cssVariables, motion, radius, typeScale } from './src/tokens';

/**
 * Algonova Tailwind preset. Every colour is a CSS variable generated from `src/tokens.ts`, so screens use token
 * classes (`bg-card`, `text-ink`, `bg-primary`) and never a raw hex value. Light is the default; `html.dark`
 * switches to the dark theme.
 */
const v = (name: string) => `var(--${name})`;

const preset: Omit<Config, 'content'> = {
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        brand: {
          ocean: v('brand-ocean'),
          navy: v('brand-navy'),
          sky: v('brand-sky'),
          gold: v('brand-gold'),
          charcoal: v('brand-charcoal'),
        },
        primary: {
          DEFAULT: v('primary'),
          hover: v('primary-hover'),
          fg: v('on-primary'),
          tint: v('primary-tint'),
          strong: v('primary-strong'),
        },
        on: {
          navy: v('on-navy'),
          sky: v('on-sky'),
          gold: v('on-gold'),
          charcoal: v('on-charcoal'),
        },
        page: v('surface-page'),
        card: v('surface-card'),
        subtle: v('surface-subtle'),
        hover: v('surface-hover'),
        header: v('surface-header'),
        sidebar: {
          DEFAULT: v('surface-sidebar'),
          active: v('surface-sidebar-active'),
          fg: v('text-on-sidebar'),
          muted: v('text-on-sidebar-muted'),
        },
        toast: { DEFAULT: v('surface-toast'), fg: v('text-on-toast') },
        overlay: v('surface-overlay'),
        ink: { DEFAULT: v('text-primary'), 2: v('text-secondary'), muted: v('text-muted') },
        link: { DEFAULT: v('link'), hover: v('link-hover') },
        line: { DEFAULT: v('line'), soft: v('line-soft'), control: v('line-control') },
        success: { DEFAULT: v('success'), bg: v('success-bg') },
        warning: { DEFAULT: v('warning'), bg: v('warning-bg') },
        danger: {
          DEFAULT: v('danger'),
          bg: v('danger-bg'),
          solid: v('danger-solid'),
          fg: v('on-danger-solid'),
        },
        info: { DEFAULT: v('info'), bg: v('info-bg') },
        neutral: { DEFAULT: v('neutral'), bg: v('neutral-bg') },
        chart: {
          1: v('chart-1'),
          2: v('chart-2'),
          3: v('chart-3'),
          4: v('chart-4'),
          5: v('chart-5'),
          6: v('chart-6'),
        },
      },
      fontFamily: {
        sans: ['var(--font-sans)', 'system-ui', 'sans-serif'],
        latin: ['var(--font-latin)', 'system-ui', 'sans-serif'],
        arabic: ['var(--font-arabic)', 'Tahoma', 'sans-serif'],
      },
      fontSize: Object.fromEntries(
        Object.entries(typeScale).map(([k, [size, lineHeight]]) => [k, [size, { lineHeight }]]),
      ),
      borderRadius: radius,
      boxShadow: {
        sm: v('shadow-sm'),
        card: v('shadow-card'),
        overlay: v('shadow-overlay'),
        focus: v('shadow-focus'),
      },
      transitionDuration: motion.duration,
      keyframes: {
        'slide-across': { from: { insetInlineStart: '0%' }, to: { insetInlineStart: '66.666%' } },
      },
      animation: { 'slide-across': `slide-across 1s ${motion.easing.standard} both` },
      transitionTimingFunction: motion.easing,
    },
  },
  plugins: [
    plugin(({ addBase, addComponents }) => {
      addBase({
        ':root': {
          ...cssVariables('light'),
          colorScheme: 'light',
          '--font-sans': 'var(--font-latin), system-ui, sans-serif',
        },
        'html.dark': { ...cssVariables('dark'), colorScheme: 'dark' },
        // Arabic first in the ar locale, IBM Plex Sans for Latin text and numbers. Both faces are always loaded.
        "html[lang='ar']": { '--font-sans': 'var(--font-arabic), var(--font-latin), Tahoma, sans-serif' },
        html: {
          fontFamily: 'var(--font-sans)',
          background: 'var(--surface-page)',
          color: 'var(--text-primary)',
          '-webkit-font-smoothing': 'antialiased',
          // A fixed scrollbar gutter: content changes never shift the layout sideways.
          scrollbarGutter: 'stable',
        },
        body: { fontSize: 'var(--text-base)', lineHeight: 'var(--leading-base)' },
        '@media (prefers-reduced-motion: reduce)': {
          '*, *::before, *::after': {
            animationDuration: '0.01ms !important',
            transitionDuration: '0.01ms !important',
          },
        },
      });
      addComponents({
        // Numbers, amounts and codes: Latin digits, tabular, isolated left-to-right inside Arabic text.
        '.num': {
          fontFamily: 'var(--font-latin), system-ui, sans-serif',
          fontVariantNumeric: 'tabular-nums',
          direction: 'ltr',
          unicodeBidi: 'isolate',
        },
        // Product label next to the logo ("ERP").
        '.product-label': {
          fontSize: 'var(--text-xs)',
          fontWeight: '700',
          letterSpacing: '0.14em',
          textTransform: 'uppercase',
          whiteSpace: 'nowrap',
          color: 'var(--primary-strong)',
        },
        "html[lang='ar'] .product-label": { letterSpacing: '0' },
      });
    }),
  ],
};

export default preset;
