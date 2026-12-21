'use client';
import { formatMoney, isCurrency, type Currency } from '@algonova/i18n';
import { cn } from '@algonova/ui';
import * as React from 'react';
import type { GroupCompany } from '../../../lib/consolidation';
import { usePreferences } from '../../providers';

/** Money in the person's language; an unknown currency code is shown as the plain amount and code. */
export function useMoney() {
  const { locale } = usePreferences();
  return (amount: string | null, currency: string | null) => {
    if (amount === null || currency === null) return '—';
    return isCurrency(currency)
      ? formatMoney({ amount, currency: currency as Currency }, { locale })
      : `${amount} ${currency}`;
  };
}

export function useCompanyName(companies: GroupCompany[]) {
  const { locale } = usePreferences();
  return (id: string | null) => {
    const c = companies.find((x) => x.id === id);
    if (!c) return '—';
    return locale === 'ar' ? c.nameAr : c.nameEn;
  };
}

/** A status chip that filters: a toggle button with its count, never colour alone (ADR-0010). */
export function Chip({
  label,
  count,
  active,
  onClick,
}: {
  label: string;
  count?: number;
  active: boolean;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      aria-pressed={active}
      onClick={onClick}
      className={cn(
        'inline-flex h-8 items-center gap-2 rounded-pill border px-3 text-sm font-semibold transition-colors focus-visible:shadow-focus focus-visible:outline-none',
        active
          ? 'border-primary bg-primary text-primary-fg'
          : 'border-line-control bg-card text-ink-2 hover:border-primary hover:bg-hover',
      )}
    >
      {label}
      {count !== undefined ? <span className="num text-xs opacity-80">{count}</span> : null}
    </button>
  );
}

export const monthLabel = (iso: string, locale: string) =>
  new Intl.DateTimeFormat(locale, { month: 'long', year: 'numeric', timeZone: 'UTC' }).format(
    new Date(`${iso.slice(0, 10)}T00:00:00Z`),
  );
