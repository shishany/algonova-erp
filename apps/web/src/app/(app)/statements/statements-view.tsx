'use client';
import { formatDate } from '@algonova/i18n';
import { Button, EmptyState, Field, Input, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { FileBarChart } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { StatementsPage } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';

const BLOCKERS = [
  'balance_sheet_imbalance',
  'uncovered_accounts',
  'unmapped_accounts',
  'missing_consolidation_version',
] as const;

/** The statements page (financial-statements.md §3.2, §7): choose the statement and the period, read the numbers. */
export function StatementsView({ data }: { data: StatementsPage | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const router = useRouter();
  const money = useMoney();
  const [from, setFrom] = React.useState(data?.from ?? '');
  const [to, setTo] = React.useState(data?.to ?? '');
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const go = (def: string | null, f = from, e = to) =>
    router.push(`/statements?def=${def ?? ''}&from=${f}&to=${e}`);
  const r = data.run;
  const label = (en: string, ar: string) => (locale === 'ar' ? ar : en);
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('statementsTitle')}
        description={data.scope === 'group' ? t('statementsGroupText') : t('statementsText')}
        actions={
          <>
            <Button variant="soft" asChild>
              <Link href="/statements/definitions">{t('defEditorOpen')}</Link>
            </Button>
            <Button variant="soft" asChild>
              <Link href="/statements/pack">{t('packOpen')}</Link>
            </Button>
            <Button variant="soft" asChild>
              <Link href="/statements/trial-balance">{t('trialBalance')}</Link>
            </Button>
          </>
        }
      />
      <div role="group" aria-label={t('statementsTitle')} className="flex flex-wrap gap-2">
        {data.definitions.map((d) => (
          <Chip
            key={d.id}
            label={label(d.nameEn, d.nameAr)}
            active={d.id === data.definitionId}
            onClick={() => go(d.id)}
          />
        ))}
      </div>
      <div className="flex flex-wrap items-end gap-3">
        <Field id="st-from" label={t('periodFrom')}>
          <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
        </Field>
        <Field id="st-to" label={t('periodTo')}>
          <Input type="date" value={to} onChange={(e) => setTo(e.target.value)} />
        </Field>
        <Button variant="primary" onClick={() => go(data.definitionId)}>
          {t('showStatement')}
        </Button>
      </div>
      {data.error ? <EmptyState title={t('statementFailed')} text={t('statementFailedText')} /> : null}
      {!r && !data.error ? (
        <EmptyState icon={FileBarChart} title={t('statementsNone')} text={t('statementsNoneText')} />
      ) : null}
      {r ? (
        <WorkCard
          title={`${formatDate(r.from, { locale })} → ${formatDate(r.to, { locale })}`}
          info={t('statementInfo', { currency: r.currency })}
          className="sm:col-span-2"
        >
          <div className="mb-3 flex flex-wrap gap-2">
            {r.provisional ? (
              <StatusPill tone="warning">{t('provisional')}</StatusPill>
            ) : (
              <StatusPill tone="success">{t('periodClosed')}</StatusPill>
            )}
            {r.softClosed ? <StatusPill tone="info">{t('softClosed')}</StatusPill> : null}
            {r.prior ? <StatusPill tone="neutral">{t('definitionChanged')}</StatusPill> : null}
            {r.blockers.map((b) => (
              <StatusPill key={b} tone="danger">
                {(BLOCKERS as readonly string[]).includes(b)
                  ? t(`blocker_${b}` as 'blocker_unmapped_accounts')
                  : b}
              </StatusPill>
            ))}
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-ink-muted">
                  <th className="py-2 pe-4 text-start font-semibold">{t('line')}</th>
                  {r.columns.map((c) => (
                    <th key={c.key} className="py-2 pe-4 text-end font-semibold">
                      {label(c.en, c.ar)}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-line-soft">
                {r.rows.map((row) => (
                  <tr
                    key={row.key}
                    className={
                      row.kind === 'heading'
                        ? 'bg-hover font-semibold'
                        : row.kind === 'total'
                          ? 'font-semibold'
                          : ''
                    }
                  >
                    <td className="py-2 pe-4" style={{ paddingInlineStart: `${row.level * 16}px` }}>
                      {label(row.en, row.ar)}
                    </td>
                    {r.columns.map((c) => (
                      <td key={c.key} className="num py-2 pe-4 text-end">
                        {row.kind === 'heading' || row.kind === 'spacer'
                          ? ''
                          : money(row.amounts[c.key] ?? null, r.currency)}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </WorkCard>
      ) : null}
    </div>
  );
}
