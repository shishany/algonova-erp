'use client';
import { otherLocale } from '@algonova/i18n/config';
import { LanguageToggle, Logo, ThemeToggle } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import { usePreferences } from '../providers';

/**
 * The page around sign-in and two-factor: a branded panel beside the card (the same split layout as the
 * Tracker and NextComply sign-in screens — navy-to-sky gradient, logo and tagline on the start side; the
 * card, language/theme toggles and a footer on the other). The brand panel is hidden below `md`, where the
 * logo moves to the top of the form side instead.
 */
export function AuthFrame({ children }: { children: React.ReactNode }) {
  const t = useTranslations('shell');
  const tc = useTranslations('common');
  const ta = useTranslations('auth');
  const { locale, setLocale, theme, setTheme } = usePreferences();
  const other = otherLocale(locale);
  return (
    <div className="grid min-h-dvh md:grid-cols-2">
      <div className="hidden flex-col justify-between bg-gradient-to-br from-brand-navy via-brand-ocean to-brand-sky p-10 text-on-navy md:order-1 md:flex rtl:md:order-2">
        <Logo tone="white" product={tc('product')} height={36} priority />
        <p className="max-w-sm text-2xl font-semibold leading-snug">{ta('brandTagline')}</p>
        <span aria-hidden="true" />
      </div>
      <div className="flex flex-col bg-page md:order-2 rtl:md:order-1">
        <header className="flex items-center justify-between px-6 py-4">
          <span className="md:hidden">
            <Logo product={tc('product')} priority />
          </span>
          <div className="flex items-center gap-1.5 md:ms-auto">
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
        <main id="main" className="grid flex-1 place-items-center px-4 pb-6">
          <div className="w-full max-w-md">{children}</div>
        </main>
        <footer className="flex flex-col items-center gap-1 px-6 pb-6 text-center text-xs text-ink-muted">
          <span>{ta('staffOnly')}</span>
          <span>{tc('poweredBy')}</span>
        </footer>
      </div>
    </div>
  );
}
