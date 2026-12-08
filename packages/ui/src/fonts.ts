import localFont from 'next/font/local';

/** Latin: IBM Plex Sans 400–700, self-hosted (no CDN). Same family as the Arabic face. */
export const fontLatin = localFont({
  src: [
    { path: '../fonts/IBMPlexSans-latin-400.woff2', weight: '400', style: 'normal' },
    { path: '../fonts/IBMPlexSans-latin-500.woff2', weight: '500', style: 'normal' },
    { path: '../fonts/IBMPlexSans-latin-600.woff2', weight: '600', style: 'normal' },
    { path: '../fonts/IBMPlexSans-latin-700.woff2', weight: '700', style: 'normal' },
  ],
  display: 'swap',
  variable: '--font-latin',
  fallback: ['system-ui', 'sans-serif'],
});

/** Arabic: IBM Plex Sans Arabic 400–700 (Arabic subset; Latin glyphs fall through to IBM Plex Sans). */
export const fontArabic = localFont({
  src: [
    { path: '../fonts/IBMPlexSansArabic-arabic-400.woff2', weight: '400', style: 'normal' },
    { path: '../fonts/IBMPlexSansArabic-arabic-500.woff2', weight: '500', style: 'normal' },
    { path: '../fonts/IBMPlexSansArabic-arabic-600.woff2', weight: '600', style: 'normal' },
    { path: '../fonts/IBMPlexSansArabic-arabic-700.woff2', weight: '700', style: 'normal' },
  ],
  display: 'swap',
  variable: '--font-arabic',
  fallback: ['Tahoma', 'sans-serif'],
});

/**
 * Class names for <html>. Both faces are always loaded, so switching language never swaps fonts mid-page
 * (no layout shift); the stack order changes with `lang` in base.css.
 */
export const fontVariables = `${fontLatin.variable} ${fontArabic.variable}`;
