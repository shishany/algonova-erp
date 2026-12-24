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
import { HandCoins } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { AccountRow, CollectionsWorkspace, OverdueByCurrency } from '../../../lib/credit-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { classTone, useClassLabel } from '../fin/credit-ui';
import { useLocalName } from '../fin/ui';

export const accountTone: Record<AccountRow['state'], StatusTone> = {
  active: 'info',
  clear: 'success',
  referred: 'warning',
  on_hold: 'neutral',
};
export const accountKey = {
  active: 'acActive',
  clear: 'acClear',
  referred: 'acReferred',
  on_hold: 'acOnHold',
} as const;
export const actionKey = {
  call_task: 'nextCall',
  escalation: 'nextEscalation',
  proposal: 'nextProposal',
  review: 'nextReview',
} as const;

const stepKey = {
  reminder: 'stepReminder',
  call_task: 'nextCall',
  letter: 'stepLetter',
  escalation: 'nextEscalation',
  block_proposal: 'stepBlock',
  writeoff_proposal: 'stepWriteOff',
  referral: 'stepReferral',
} as const;
/** The plain name of a strategy step kind (the kind is the stored code). */
export function useStepLabel() {
  const t = useTranslations('creditScreens');
  return (kind: string | null) =>
    kind === null ? '—' : kind in stepKey ? t(stepKey[kind as keyof typeof stepKey]) : kind;
}

/** "1,200.00 SAR · 300.00 JOD": one amount per currency, never a total across currencies (CLAUDE.md rule 5). */
export function useOverdueText() {
  const money = useMoney();
  return (rows: OverdueByCurrency[], field: 'overdue' | 'disputed' | 'collectable' = 'overdue') =>
    rows.length === 0 ? '—' : rows.map((r) => money(r[field], r.currency)).join(' · ');
}

type Filter = { kind: 'state'; value: AccountRow['state'] } | { kind: 'mine' } | { kind: 'late' } | null;

/** The collections workspace (collections-and-disputes.md §7): tiles for today, then the worklist by priority. */
export function CollectionsView({ data }: { data: CollectionsWorkspace | null }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const name = useLocalName();
  const overdueText = useOverdueText();
  const step = useStepLabel();
  const classLabel = useClassLabel();
  const [filter, setFilter] = React.useState<Filter>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { accounts } = data;
  const mine = accounts.filter((a) => a.collectorId === data.userId);
  const late = accounts.filter((a) => a.nextActionOn !== null && a.nextActionOn <= data.today);
  const shown = accounts.filter((a) =>
    filter === null
      ? true
      : filter.kind === 'state'
        ? a.state === filter.value
        : filter.kind === 'mine'
          ? a.collectorId === data.userId
          : late.includes(a),
  );
  const states: AccountRow['state'][] = ['active', 'referred', 'on_hold'];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('collectionsTitle')}
        description={t('collectionsText')}
        actions={
          <>
            <Button asChild variant="soft">
              <Link href="/collections/promises">{t('promisesTitle')}</Link>
            </Button>
            <Button asChild variant="soft">
              <Link href="/collections/disputes">{t('disputesTitle')}</Link>
            </Button>
          </>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiOverdue')}
          value={overdueText(data.overdueTotal)}
          tone={data.overdueTotal.length > 0 ? 'warning' : 'success'}
          deltaText={t('kpiCollectable', { amount: overdueText(data.overdueTotal, 'collectable') })}
        />
        <KpiCard
          label={t('kpiActionsDue')}
          value={String(data.actionsDueToday)}
          tone={data.actionsDueToday > 0 ? 'warning' : 'success'}
          deltaText={t('openActionsCount', { count: data.openActions })}
          action={
            late.length > 0 ? { label: t('show'), onClick: () => setFilter({ kind: 'late' }) } : undefined
          }
        />
        <KpiCard
          label={t('kpiPromisesDue')}
          value={String(data.promisesDue)}
          tone={data.promisesDue > 0 ? 'warning' : 'success'}
        />
        <KpiCard
          label={t('kpiLateDisputes')}
          value={String(data.lateDisputes)}
          tone={data.lateDisputes > 0 ? 'danger' : 'success'}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterAccounts')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={accounts.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        <Chip
          label={t('chipMine')}
          count={mine.length}
          active={filter?.kind === 'mine'}
          onClick={() => setFilter(filter?.kind === 'mine' ? null : { kind: 'mine' })}
        />
        <Chip
          label={t('chipActionDue')}
          count={late.length}
          active={filter?.kind === 'late'}
          onClick={() => setFilter(filter?.kind === 'late' ? null : { kind: 'late' })}
        />
        {states.map((s) => (
          <Chip
            key={s}
            label={t(accountKey[s])}
            count={accounts.filter((a) => a.state === s).length}
            active={filter?.kind === 'state' && filter.value === s}
            onClick={() =>
              setFilter(filter?.kind === 'state' && filter.value === s ? null : { kind: 'state', value: s })
            }
          />
        ))}
      </div>
      {accounts.length === 0 ? (
        <EmptyState icon={HandCoins} title={t('collectionsNone')} text={t('collectionsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('collectionsTitle')}>
          {shown.map((a) => (
            <li key={a.id}>
              <WorkCard title={`${a.code} · ${name(a.customerEn, a.customerAr)}`}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">{overdueText(a.overdue)}</span>
                    <div className="flex items-center gap-2">
                      <StatusPill tone={classTone[a.riskClass]}>{classLabel(a.riskClass)}</StatusPill>
                      <StatusPill tone={accountTone[a.state]}>{t(accountKey[a.state])}</StatusPill>
                    </div>
                  </div>
                  <p className="text-ink-muted">
                    {t('oldestLine', { days: a.oldestDays })} ·{' '}
                    {a.strategyEn ? name(a.strategyEn, a.strategyAr) : t('noStrategy')} ·{' '}
                    {a.collectorEn ? name(a.collectorEn, a.collectorAr) : t('unassigned')}
                  </p>
                  {a.priorityReason ? <p className="text-ink-muted">{a.priorityReason}</p> : null}
                  <p className="text-ink-muted">
                    {a.nextAction
                      ? t('nextLine', {
                          action: step(a.nextAction),
                          date: a.nextActionOn ? formatDate(a.nextActionOn, { locale }) : '—',
                        })
                      : t('noNext')}
                    {a.doNotChaseBefore
                      ? ` · ${t('holdUntil', { date: formatDate(a.doNotChaseBefore, { locale }) })}`
                      : ''}
                  </p>
                  <div className="flex flex-wrap gap-2">
                    <Button asChild size="sm" variant="soft">
                      <Link href={`/collections/${a.customerId}`}>{t('openAccount')}</Link>
                    </Button>
                  </div>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
