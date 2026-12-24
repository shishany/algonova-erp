'use client';
import { formatDate, formatNumber } from '@algonova/i18n';
import { EmptyState, PageHeader, StatusPill, WorkCard, WorkspaceGrid } from '@algonova/ui';
import { ArrowLeft, CheckCircle2, CircleDashed } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import type { VersionDetail } from '../../../../../lib/consolidation';
import { usePreferences } from '../../../../providers';
import { monthLabel, useCompanyName, useMoney } from '../../shared';
import { versionKey, versionTone } from '../versions-view';

/** One run (consolidation.md §3.6): its steps, the rates it used, what it eliminated and what is left over. */
export function VersionDetailView({ detail }: { detail: VersionDetail | null }) {
  const t = useTranslations('consolidation');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useCompanyName(detail?.companies ?? []);
  if (!detail) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={t('vsTitle')} />
        <EmptyState title={t('dtNotFound')} />
      </div>
    );
  }
  const v = detail.version;
  const cur = detail.reportingCurrency;
  const within = detail.tolerance !== null && Number(v.residual) <= Number(detail.tolerance);
  const kindKey = {
    translated: 'dtKindTranslated',
    elimination: 'dtKindElimination',
    reserve: 'dtKindReserve',
    carried: 'dtKindCarried',
  } as const;
  const steps = [
    { label: t('dtStepTranslate'), done: detail.entries.some((e) => e.kind === 'translated') },
    { label: t('dtStepEliminate'), done: true },
    { label: t('dtStepReserve'), done: detail.entries.some((e) => e.kind === 'reserve') },
    { label: t('dtStepSign'), done: v.state === 'final' || v.state === 'superseded' },
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={`${monthLabel(v.period, locale)} · ${t('vsVersion', { number: v.number })}`}
        description={v.forceReason ? t('vsForcedBy', { reason: v.forceReason }) : undefined}
        actions={
          <>
            <Link
              href="/consolidation/versions"
              className="inline-flex items-center gap-1 text-sm font-semibold text-link hover:underline"
            >
              <ArrowLeft className="size-4 rtl:-scale-x-100" aria-hidden="true" />
              {t('dtBack')}
            </Link>
            {v.forced ? <StatusPill tone="danger">{t('vsForced')}</StatusPill> : null}
            <StatusPill tone={versionTone[v.state]}>{t(versionKey[v.state])}</StatusPill>
          </>
        }
      />
      <WorkspaceGrid>
        <WorkCard title={t('vsResidual')} info={t('dtResidualText')}>
          <p className="num text-xl font-semibold">{money(v.residual, cur)}</p>
          <div className="mt-2">
            <StatusPill tone={within ? 'success' : 'warning'}>
              {within ? t('dtWithin') : t('dtAbove', { amount: money(detail.tolerance ?? '0', cur) })}
            </StatusPill>
          </div>
        </WorkCard>
        <WorkCard title={t('vsEliminations')}>
          <p className="num text-xl font-semibold">{formatNumber(v.eliminations, { locale })}</p>
          <Link
            href="/consolidation/eliminations"
            className="text-sm font-semibold text-link hover:underline"
          >
            {t('elTitle')}
          </Link>
        </WorkCard>
        <WorkCard title={t('vsOpenAtRun')}>
          <p className="num text-xl font-semibold">{formatNumber(v.openPairs, { locale })}</p>
        </WorkCard>
        <WorkCard title={t('dtSteps')} span={2}>
          <ol className="flex flex-col gap-1.5 text-sm">
            {steps.map((s) => (
              <li key={s.label} className="flex items-center gap-2">
                {s.done ? (
                  <CheckCircle2 className="size-4 text-success" aria-hidden="true" />
                ) : (
                  <CircleDashed className="size-4 text-ink-muted" aria-hidden="true" />
                )}
                {s.label}
              </li>
            ))}
          </ol>
        </WorkCard>
      </WorkspaceGrid>

      <WorkCard title={t('dtRates')} span={2} className="sm:col-span-2">
        {detail.rates.length === 0 ? (
          <p className="text-sm text-ink-muted">{t('dtRatesNone')}</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-ink-muted">
                  <th className="py-2 pe-4 text-start font-semibold">{t('company')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('dtRate')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('dtRateDate')}</th>
                  <th className="py-2 text-end font-semibold">{t('dtLinesHeader')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line-soft">
                {detail.rates.map((r) => (
                  <tr key={`${r.memberId}${r.rate}${r.rateDate}`}>
                    <td className="py-2 pe-4">{r.memberId ? name(r.memberId) : t('dtGroupLevel')}</td>
                    <td className="num py-2 pe-4 text-end">{formatNumber(r.rate, { locale })}</td>
                    <td className="num py-2 pe-4 text-end">
                      {r.rateDate ? formatDate(r.rateDate, { locale }) : '—'}
                    </td>
                    <td className="num py-2 text-end">{formatNumber(r.lines, { locale })}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </WorkCard>

      <h2 className="text-md font-semibold text-ink">{t('dtEntries')}</h2>
      <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2">
        {detail.entries.map((e) => (
          <li
            key={e.id}
            className="flex flex-col gap-2 rounded-card border border-line bg-card p-4 shadow-card"
          >
            <div className="flex items-center justify-between gap-2">
              <span className="text-sm font-semibold text-ink">
                {e.memberId ? name(e.memberId) : t('dtGroupLevel')}
              </span>
              <StatusPill tone={e.kind === 'elimination' ? 'info' : 'neutral'}>
                {t(kindKey[e.kind])}
              </StatusPill>
            </div>
            <table className="w-full text-sm">
              <tbody className="divide-y divide-line-soft">
                {e.lines.map((l, i) => (
                  <tr key={i}>
                    <td className="py-1.5 pe-3 text-start">{l.account}</td>
                    <td className="num py-1.5 pe-3 text-end">{Number(l.debit) ? money(l.debit, cur) : ''}</td>
                    <td className="num py-1.5 text-end">{Number(l.credit) ? money(l.credit, cur) : ''}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </li>
        ))}
      </ul>
    </div>
  );
}
