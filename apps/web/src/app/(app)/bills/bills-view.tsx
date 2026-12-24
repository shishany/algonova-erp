'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  EmptyState,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
  type StatusTone,
} from '@algonova/ui';
import { Banknote, Plus, ReceiptText } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BillRow, BillsPage } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { sumByCurrency, useLocalName } from '../fin/ui';

export const billTone: Record<BillRow['status'], StatusTone> = {
  draft: 'neutral',
  approved: 'info',
  partly_paid: 'warning',
  paid: 'success',
  written_off: 'neutral',
  cancelled: 'neutral',
};
export const billStatusKey = {
  draft: 'bsDraft',
  approved: 'bsApproved',
  partly_paid: 'bsPartly',
  paid: 'bsPaid',
  written_off: 'bsWrittenOff',
  cancelled: 'bsCancelled',
} as const;

const left = (b: BillRow) => (Number(b.total) - Number(b.paid)).toFixed(4);
const isOpen = (b: BillRow) => b.status === 'approved' || b.status === 'partly_paid';

/** The bills list (payables.md §3.1, §7): KPI tiles, chips that filter, one card per bill. */
export function BillsView({ page }: { page: BillsPage | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const [filter, setFilter] = React.useState<'overdue' | 'week' | BillRow['status'] | null>(null);

  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { today } = page;
  const weekEnd = new Date(`${today}T00:00:00Z`);
  weekEnd.setUTCDate(weekEnd.getUTCDate() + 7);
  const week = weekEnd.toISOString().slice(0, 10);
  const open = page.bills.filter((b) => b.kind === 'bill' && isOpen(b));
  const overdue = open.filter((b) => b.dueDate < today);
  const dueWeek = open.filter((b) => b.dueDate >= today && b.dueDate <= week);
  const list = (items: BillRow[]) =>
    sumByCurrency(items.map((b) => ({ amount: left(b), currency: b.currency })))
      .map((x) => money(x.amount, x.currency))
      .join(' · ') || money('0', page.banks[0]?.currency ?? 'SAR');
  const shown = page.bills.filter((b) => {
    if (filter === null) return true;
    if (filter === 'overdue') return overdue.includes(b);
    if (filter === 'week') return dueWeek.includes(b);
    return b.status === filter;
  });
  const count = (s: BillRow['status']) => page.bills.filter((b) => b.status === s).length;

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('billsTitle')}
        description={t('billsText')}
        actions={
          <>
            <Button variant="soft" asChild>
              <Link href="/payments/run">
                <Banknote aria-hidden="true" />
                {t('payRunOpen')}
              </Link>
            </Button>
            <Button variant="primary" asChild>
              <Link href="/bills/new">
                <Plus aria-hidden="true" />
                {t('billNew')}
              </Link>
            </Button>
          </>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiOverdue')}
          value={list(overdue)}
          tone={overdue.length > 0 ? 'danger' : 'success'}
          deltaText={t('billsCount', { count: overdue.length })}
          action={overdue.length > 0 ? { label: t('show'), onClick: () => setFilter('overdue') } : undefined}
        />
        <KpiCard
          label={t('kpiDueWeek')}
          value={list(dueWeek)}
          tone="warning"
          deltaText={t('billsCount', { count: dueWeek.length })}
          action={dueWeek.length > 0 ? { label: t('show'), onClick: () => setFilter('week') } : undefined}
        />
        <KpiCard
          label={t('kpiOpen')}
          value={list(open)}
          deltaText={t('billsCount', { count: open.length })}
        />
      </WorkspaceGrid>

      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.bills.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        <Chip
          label={t('chipOverdue')}
          count={overdue.length}
          active={filter === 'overdue'}
          onClick={() => setFilter(filter === 'overdue' ? null : 'overdue')}
        />
        {(['approved', 'partly_paid', 'paid'] as const).map((s) => (
          <Chip
            key={s}
            label={t(billStatusKey[s])}
            count={count(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>

      {page.bills.length === 0 ? (
        <EmptyState icon={ReceiptText} title={t('billsNone')} text={t('billsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('billsTitle')}>
          {shown.map((b) => (
            <li key={b.id}>
              <WorkCard
                title={`${b.number}${b.kind !== 'bill' ? ` · ${t(b.kind === 'credit_note' ? 'kindCredit' : 'kindDebit')}` : ''}`}
              >
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-semibold text-ink">{name(b.supplierEn, b.supplierAr)}</span>
                    <div className="flex items-center gap-2">
                      {isOpen(b) && b.dueDate < today ? (
                        <StatusPill tone="danger">{t('chipOverdue')}</StatusPill>
                      ) : null}
                      <StatusPill tone={billTone[b.status]}>{t(billStatusKey[b.status])}</StatusPill>
                    </div>
                  </div>
                  <dl className="grid grid-cols-3 gap-3">
                    <div>
                      <dt className="text-ink-muted">{t('total')}</dt>
                      <dd className="num font-semibold">{money(b.total, b.currency)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('remaining')}</dt>
                      <dd className="num font-semibold">{money(left(b), b.currency)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('due')}</dt>
                      <dd className="num font-semibold">{formatDate(b.dueDate, { locale })}</dd>
                    </div>
                  </dl>
                  <Link href={`/bills/${b.id}`} className="font-semibold text-link hover:underline">
                    {t('open')}
                  </Link>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
