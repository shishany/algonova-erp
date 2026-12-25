'use client';
import { Button, EmptyState, KpiCard, PageHeader, StatusPill, WorkCard, WorkspaceGrid } from '@algonova/ui';
import { Scale } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CreditCustomer, CreditMonitor, CreditStatus } from '../../../lib/credit-screens';
import { Chip, useMoney } from '../consolidation/shared';
import { classTone, useClassLabel, creditKey, creditTone } from '../fin/credit-ui';
import { useLocalName } from '../fin/ui';

const STATUSES: CreditStatus[] = ['ok', 'within_tolerance', 'over_limit', 'blocked', 'no_limit'];

/** The exposure monitor (credit-management.md §7): customers by utilisation, the chip is also the filter. */
export function CreditView({ data }: { data: CreditMonitor | null }) {
  const t = useTranslations('creditScreens');
  const money = useMoney();
  const name = useLocalName();
  const [filter, setFilter] = React.useState<CreditStatus | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { customers, pending } = data;
  const count = (s: CreditStatus) => customers.filter((c) => c.status === s).length;
  const withLimit = customers.filter((c) => c.limit !== null).length;
  const waiting = pending.limitRequests + pending.exceptions + pending.proposals;
  const shown = [...customers]
    .filter((c) => filter === null || c.status === filter)
    .sort((a, b) => (b.utilisationPct ?? -1) - (a.utilisationPct ?? -1));
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('creditTitle')}
        description={t('creditText')}
        actions={
          <Button asChild variant="soft">
            <Link href="/credit/approvals">{t('approvalsTitle')}</Link>
          </Button>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiWithLimit')}
          value={String(withLimit)}
          deltaText={t('customersCount', { count: customers.length })}
        />
        <KpiCard
          label={t('kpiOver')}
          value={String(count('over_limit'))}
          tone={count('over_limit') > 0 ? 'danger' : 'success'}
          action={
            count('over_limit') > 0 ? { label: t('show'), onClick: () => setFilter('over_limit') } : undefined
          }
        />
        <KpiCard
          label={t('kpiBlocked')}
          value={String(count('blocked'))}
          tone={count('blocked') > 0 ? 'warning' : 'success'}
          action={
            count('blocked') > 0 ? { label: t('show'), onClick: () => setFilter('blocked') } : undefined
          }
        />
        <KpiCard
          label={t('kpiWaiting')}
          value={String(waiting)}
          tone={waiting > 0 ? 'warning' : 'success'}
          deltaText={t('waitingSplit', {
            requests: pending.limitRequests,
            exceptions: pending.exceptions,
            proposals: pending.proposals,
          })}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterStatus')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={customers.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {STATUSES.map((s) => (
          <Chip
            key={s}
            label={t(creditKey[s])}
            count={count(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {customers.length === 0 ? (
        <EmptyState icon={Scale} title={t('creditNone')} text={t('creditNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('creditTitle')}>
          {shown.map((c) => (
            <li key={c.id}>
              <CustomerCard c={c} title={name(c.nameEn, c.nameAr)} money={money} />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

function CustomerCard({
  c,
  title,
  money,
}: {
  c: CreditCustomer;
  title: string;
  money: (a: string | null, cur: string | null) => string;
}) {
  const t = useTranslations('creditScreens');
  const classLabel = useClassLabel();
  const pct = Math.min(100, Math.max(0, c.utilisationPct ?? 0));
  return (
    <WorkCard title={`${c.code} · ${title}`}>
      <div className="flex flex-col gap-3 text-sm">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <span className="num text-lg font-semibold">{money(c.exposure, c.currency)}</span>
          <div className="flex items-center gap-2">
            <StatusPill tone={classTone[c.riskClass]}>{classLabel(c.riskClass)}</StatusPill>
            <StatusPill tone={creditTone[c.status]}>{t(creditKey[c.status])}</StatusPill>
          </div>
        </div>
        {c.limit !== null ? (
          <>
            <div
              role="progressbar"
              aria-valuenow={Math.round(pct)}
              aria-valuemin={0}
              aria-valuemax={100}
              aria-label={t('utilisation')}
              className="h-2 overflow-hidden rounded-pill bg-hover"
            >
              <div
                className={c.status === 'ok' ? 'h-full bg-primary' : 'h-full bg-danger-solid'}
                style={{ inlineSize: `${pct}%` }}
              />
            </div>
            <p className="text-ink-muted">
              {t('limitLine', {
                limit: money(c.limit, c.currency),
                used: c.utilisationPct === null ? '—' : `${Math.round(c.utilisationPct)}%`,
              })}
              {c.remaining !== null
                ? ` · ${t('remainingLine', { amount: money(c.remaining, c.currency) })}`
                : ''}
            </p>
          </>
        ) : (
          <p className="text-ink-muted">{t('noLimitLine')}</p>
        )}
        {c.blockReason ? <p className="text-danger">{c.blockReason}</p> : null}
        <div className="flex flex-wrap gap-2">
          <Button asChild size="sm" variant="soft">
            <Link href={`/credit/${c.id}`}>{t('openPosition')}</Link>
          </Button>
        </div>
      </div>
    </WorkCard>
  );
}
