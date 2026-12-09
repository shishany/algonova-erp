'use client';
import { formatDate, formatMoney, formatNumber, isCurrency, type Currency } from '@algonova/i18n';
import { StatusPill, type StatusTone } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import Link from 'next/link';
import * as React from 'react';
import type { Cell, Option } from '../../../lib/objects';
import { usePreferences } from '../../providers';

type Row = Record<string, unknown>;
type Links = Record<string, { t: { en: string; ar: string }; href?: string }>;
export interface FieldInfo {
  code: string;
  type: string;
  label: string;
  valueList?: string;
  currencyField?: string;
}

const TONES: Record<string, StatusTone> = {
  draft: 'neutral',
  not_started: 'neutral',
  submitted: 'info',
  in_progress: 'info',
  in_approval: 'info',
  waiting: 'warning',
  active: 'success',
  approved: 'success',
  completed: 'success',
  blocked: 'danger',
  cancelled: 'neutral',
  expired: 'warning',
  ended: 'neutral',
  needs_review: 'warning',
  incomplete: 'warning',
  valid: 'success',
};

export function Chip({ code, label }: { code: string; label: string }) {
  return <StatusPill tone={TONES[code] ?? 'neutral'}>{label}</StatusPill>;
}

/** One value of a record, shown by its field type in the chosen language; a missing value shows "not available". */
export function useValue(lists: Record<string, Option[]>, links: Links) {
  const { locale } = usePreferences();
  const tc = useTranslations('common');
  const na = <span className="text-ink-muted">{tc('notAvailable')}</span>;
  const labelOf = (list: string | undefined, code: unknown) =>
    (list ? lists[list]?.find((o) => o.code === code)?.label : undefined) ?? String(code ?? '');
  return {
    na,
    render(f: FieldInfo, row: Row): React.ReactNode {
      const v = row[f.code];
      if (v === null || v === undefined || v === '') return na;
      switch (f.type) {
        case 'link': {
          const l = links[String(v)];
          if (!l) return na;
          const text = l.t[locale];
          return l.href ? (
            <Link href={l.href} className="text-link hover:text-link-hover hover:underline">
              {text}
            </Link>
          ) : (
            text
          );
        }
        case 'choice':
          return f.code === 'status' || f.code === 'data_quality' ? (
            <Chip code={String(v)} label={labelOf(f.valueList, v)} />
          ) : (
            labelOf(f.valueList, v)
          );
        case 'money': {
          const cur = String(row[f.currencyField ?? 'currency']);
          return isCurrency(cur) ? (
            <bdi className="num">
              {formatMoney({ amount: String(v), currency: cur as Currency }, { locale })}
            </bdi>
          ) : (
            na
          );
        }
        case 'date':
          return <bdi className="num">{formatDate(String(v), { locale })}</bdi>;
        case 'percent':
        case 'decimal':
        case 'integer':
          return (
            <bdi className="num">
              {formatNumber(String(v), { locale })}
              {f.type === 'percent' ? '%' : ''}
            </bdi>
          );
        default:
          return <bdi>{String(v)}</bdi>;
      }
    },
    cell(c: Cell | undefined): React.ReactNode {
      if (c === null || c === undefined) return na;
      if (typeof c === 'number') return <bdi className="num">{c}</bdi>;
      if (typeof c === 'string') return <bdi>{c}</bdi>;
      if ('t' in c)
        return c.href ? (
          <Link href={c.href} className="text-link hover:text-link-hover hover:underline">
            <bdi>{c.t[locale]}</bdi>
          </Link>
        ) : (
          <bdi>{c.t[locale]}</bdi>
        );
      if ('money' in c)
        return isCurrency(c.money.currency) ? (
          <bdi className="num">
            {formatMoney({ amount: c.money.amount, currency: c.money.currency as Currency }, { locale })}
          </bdi>
        ) : (
          na
        );
      if ('date' in c) return <bdi className="num">{formatDate(c.date, { locale })}</bdi>;
      return <Chip code={c.choice} label={labelOf(c.list, c.choice)} />;
    },
  };
}
