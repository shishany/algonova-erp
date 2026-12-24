'use client';
import { Button, EmptyState, Field, Input, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { TrialBalancePage } from '../../../../lib/finance-screens';
import { usePreferences } from '../../../providers';
import { useMoney } from '../../consolidation/shared';

/** The trial balance (financial-statements.md §3.3): opening, movement and closing per account; debits equal credits. */
export function TrialBalanceView({ data }: { data: TrialBalancePage | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const router = useRouter();
  const money = useMoney();
  const [from, setFrom] = React.useState(data?.from ?? '');
  const [to, setTo] = React.useState(data?.to ?? '');
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const cur = data.currency;
  const balanced = Number(data.totals.debit) === Number(data.totals.credit);
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('trialBalance')}
        description={t('trialBalanceText', { currency: cur })}
        actions={
          <Button variant="soft" asChild>
            <Link href="/statements">{t('statementsTitle')}</Link>
          </Button>
        }
      />
      <div className="flex flex-wrap items-end gap-3">
        <Field id="tb-from" label={t('periodFrom')}>
          <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
        </Field>
        <Field id="tb-to" label={t('periodTo')}>
          <Input type="date" value={to} onChange={(e) => setTo(e.target.value)} />
        </Field>
        <Button
          variant="primary"
          onClick={() => router.push(`/statements/trial-balance?from=${from}&to=${to}`)}
        >
          {t('showStatement')}
        </Button>
      </div>
      <WorkCard title={t('trialBalance')} className="sm:col-span-2">
        <div className="mb-3">
          <StatusPill tone={balanced ? 'success' : 'danger'}>
            {balanced ? t('tbBalanced') : t('tbOut')}
          </StatusPill>
        </div>
        {data.rows.length === 0 ? (
          <p className="text-sm text-ink-muted">{t('tbNone')}</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-ink-muted">
                  <th className="py-2 pe-4 text-start font-semibold">{t('account')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('opening')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('debit')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('credit')}</th>
                  <th className="py-2 text-end font-semibold">{t('closing')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line-soft">
                {data.rows.map((r) => (
                  <tr key={r.code}>
                    <td className="py-2 pe-4">
                      <span className="num text-ink-muted">{r.code}</span>{' '}
                      {locale === 'ar' ? r.nameAr : r.nameEn}
                    </td>
                    <td className="num py-2 pe-4 text-end">{money(r.opening, cur)}</td>
                    <td className="num py-2 pe-4 text-end">{money(r.debit, cur)}</td>
                    <td className="num py-2 pe-4 text-end">{money(r.credit, cur)}</td>
                    <td className="num py-2 text-end">{money(r.closing, cur)}</td>
                  </tr>
                ))}
              </tbody>
              <tfoot>
                <tr className="font-semibold">
                  <td className="py-2 pe-4">{t('totals')}</td>
                  <td />
                  <td className="num py-2 pe-4 text-end">{money(data.totals.debit, cur)}</td>
                  <td className="num py-2 pe-4 text-end">{money(data.totals.credit, cur)}</td>
                  <td />
                </tr>
              </tfoot>
            </table>
          </div>
        )}
      </WorkCard>
    </div>
  );
}
