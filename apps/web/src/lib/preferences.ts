import { isLocale, type Locale } from '@algonova/i18n/config';

/** Preview preferences, kept in cookies so the server renders the right language, direction and theme. */
export const LOCALE_COOKIE = 'ALGONOVA_LOCALE';
export const THEME_COOKIE = 'ALGONOVA_THEME';
export const DIR_COOKIE = 'ALGONOVA_DIR';

export type Theme = 'light' | 'dark';
export type Dir = 'ltr' | 'rtl';

export function readLocale(v: string | undefined | null): Locale | undefined {
  return isLocale(v) ? v : undefined;
}
export function readTheme(v: string | undefined | null): Theme | undefined {
  return v === 'dark' || v === 'light' ? v : undefined;
}
export function readDir(v: string | undefined | null): Dir | undefined {
  return v === 'rtl' || v === 'ltr' ? v : undefined;
}

export function writeCookie(name: string, value: string): void {
  document.cookie = `${name}=${value}; path=/; max-age=31536000; samesite=lax`;
}
