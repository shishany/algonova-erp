'use client';
import { otherLocale } from '@algonova/i18n/config';
import { LanguageToggle, Logo, ThemeToggle } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import { usePreferences } from '../providers';

/** The page around sign-in and two-factor: logo, language and theme, and the card. */
export function AuthFrame({ children }: { children: React.ReactNode }) {
  const t = useTranslations('shell');
  const tc = useTranslations('common');
  const { locale, setLocale, theme, setTheme } = usePreferences();
  const other = otherLocale(locale);
  return (
    <div className="flex min-h-dvh flex-col bg-page">
      <header className="flex items-center justify-between px-6 py-4">
        <Logo product={tc('product')} priority />
        <div className="flex items-center gap-1.5">
          <LanguageToggle
            otherName={tc(`languages.${other}`)}
            otherLang={other}
            label={t('switchLanguage', { language: tc(`languages.${other}`) })}
            onToggle={() => setLocale(other)}
          />
          <ThemeToggle
            mode={theme}
            onToggle={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
            labels={{ toLight: t('lightMode'), toDark: t('darkMode') }}
          />
        </div>
      </header>
      <main id="main" className="grid flex-1 place-items-center px-4 pb-16">
        <div className="w-full max-w-md">{children}</div>
      </main>
    </div>
  );
}
