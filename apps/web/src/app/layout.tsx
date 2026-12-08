import { dirFor, defaultLocale } from '@algonova/i18n/config';
import { fontVariables } from '@algonova/ui/fonts';
import type { Metadata } from 'next';
import { cookies } from 'next/headers';
import { DIR_COOKIE, LOCALE_COOKIE, readDir, readLocale, readTheme, THEME_COOKIE } from '../lib/preferences';
import { Providers } from './providers';
import './globals.css';

export const metadata: Metadata = { title: 'Algonova ERP' };

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const jar = await cookies();
  const locale = readLocale(jar.get(LOCALE_COOKIE)?.value) ?? defaultLocale;
  const dir = readDir(jar.get(DIR_COOKIE)?.value) ?? dirFor(locale);
  const theme = readTheme(jar.get(THEME_COOKIE)?.value) ?? 'light';
  return (
    <html lang={locale} dir={dir} className={`${fontVariables} ${theme === 'dark' ? 'dark' : ''}`}>
      <body>
        <Providers initial={{ locale, dir, theme }}>{children}</Providers>
      </body>
    </html>
  );
}
