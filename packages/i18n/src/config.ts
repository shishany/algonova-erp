/** Locale configuration shared by every app (harvested from executive-intelligence). English first, Arabic second (RTL). */
export const locales = ['en', 'ar'] as const;
export type Locale = (typeof locales)[number];
export const defaultLocale: Locale = 'en';

export function isLocale(value: unknown): value is Locale {
  return typeof value === 'string' && (locales as readonly string[]).includes(value);
}

export function dirFor(locale: Locale): 'ltr' | 'rtl' {
  return locale === 'ar' ? 'rtl' : 'ltr';
}

/** The other locale, used by the one-click language switch. */
export function otherLocale(locale: Locale): Locale {
  return locale === 'ar' ? 'en' : 'ar';
}

/** Business dates are in Riyadh time (CLAUDE.md rule 6). */
export const BUSINESS_TIME_ZONE = 'Asia/Riyadh';
