'use client';
import { BUSINESS_TIME_ZONE, dirFor, type Locale } from '@algonova/i18n/config';
import ar from '@algonova/i18n/messages/ar.json';
import en from '@algonova/i18n/messages/en.json';
import { Toaster } from '@algonova/ui';
import { NextIntlClientProvider, useTranslations } from 'next-intl';
import * as React from 'react';
import {
  DIR_COOKIE,
  type Dir,
  LOCALE_COOKIE,
  type Theme,
  THEME_COOKIE,
  writeCookie,
} from '../lib/preferences';

const catalogues = { en, ar } as const;

interface Preferences {
  locale: Locale;
  dir: Dir;
  theme: Theme;
  setLocale: (locale: Locale) => void;
  setDir: (dir: Dir) => void;
  setTheme: (theme: Theme) => void;
}

const PreferencesContext = React.createContext<Preferences | null>(null);

export function usePreferences(): Preferences {
  const ctx = React.useContext(PreferencesContext);
  if (!ctx) throw new Error('usePreferences must be used inside <Providers>');
  return ctx;
}

/**
 * Language, direction and theme for the preview. Switching updates <html lang/dir/class> in place: both font faces
 * are already loaded and the layout uses logical properties, so nothing reloads and the layout does not shift.
 */
export function Providers({
  initial,
  children,
}: {
  initial: { locale: Locale; dir: Dir; theme: Theme };
  children: React.ReactNode;
}) {
  const [locale, setLocaleState] = React.useState(initial.locale);
  const [dir, setDirState] = React.useState(initial.dir);
  const [theme, setThemeState] = React.useState(initial.theme);

  React.useLayoutEffect(() => {
    const html = document.documentElement;
    html.lang = locale;
    html.dir = dir;
    html.classList.toggle('dark', theme === 'dark');
  }, [locale, dir, theme]);

  const value = React.useMemo<Preferences>(
    () => ({
      locale,
      dir,
      theme,
      setLocale: (next) => {
        setLocaleState(next);
        setDirState(dirFor(next));
        writeCookie(LOCALE_COOKIE, next);
        writeCookie(DIR_COOKIE, dirFor(next));
      },
      setDir: (next) => {
        setDirState(next);
        writeCookie(DIR_COOKIE, next);
      },
      setTheme: (next) => {
        setThemeState(next);
        writeCookie(THEME_COOKIE, next);
      },
    }),
    [locale, dir, theme],
  );

  return (
    <PreferencesContext.Provider value={value}>
      <NextIntlClientProvider locale={locale} messages={catalogues[locale]} timeZone={BUSINESS_TIME_ZONE}>
        <LocalisedToaster>{children}</LocalisedToaster>
      </NextIntlClientProvider>
    </PreferencesContext.Provider>
  );
}

function LocalisedToaster({ children }: { children: React.ReactNode }) {
  const t = useTranslations('common');
  return <Toaster closeLabel={t('close')}>{children}</Toaster>;
}
