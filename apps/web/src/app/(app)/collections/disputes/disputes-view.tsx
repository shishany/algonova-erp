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
import { Swords } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DisputeList, DisputeRow } from '../../../../lib/credit-screens';
import { usePreferences } from '../../../providers';
import { Chip, useMoney } from '../../consolidation/shared';
import { useLocalName } from '../../fin/ui';

const STATES = ['open', 'in_review', 'awaiting_customer', 'resolved', 'closed'] as const;
export const disputeKey = {
  open: 'dsOpen',
  in_review: 'dsReview',
  awaiting_customer: 'dsAwaiting',
  resolved: 'dsResolved',
  closed: 'dsClosed',
} as const;
export const disputeTone: Record<DisputeRow['state'], StatusTone> = {
  open: 'info',
  in_review: 'info',
  awaiting_customer: 'warning',
  resolved: 'success',
  closed: 'neutral',
};

/** Dispute cases (collections-and-disputes.md §7): the state and the late flag are chips that filter. */
export function DisputesView({ data }: { data: DisputeList | null }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const [filter, setFilter] = React.useState<DisputeRow['state'] | 'late' | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { disputes } = data;
  const late = disputes.filter((d) => d.late && d.state !== 'closed');
  const open = disputes.filter((d) => d.state !== 'closed' && d.state !== 'resolved');
  const shown = disputes.filter((d) =>
    filter === null ? true : filter === 'late' ? late.includes(d) : d.state === filter,
  );
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('disputesTitle')}
        description={t('disputesText')}
        breadcrumb={
          <Link href="/collections" className="text-sm text-link hover:text-link-hover hover:underline">
            {t('collectionsTitle')}
          </Link>
        }
      />
      <WorkspaceGrid>
        <KpiCard label={t('kpiOpenDisputes')} value={String(open.length)} />
        <KpiCard
          label={t('kpiLateDisputes')}
          value={String(late.length)}
          tone={late.length > 0 ? 'danger' : 'success'}
          action={late.length > 0 ? { label: t('show'), onClick: () => setFilter('late') } : undefined}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={disputes.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        <Chip
          label={t('late')}
          count={late.length}
          active={filter === 'late'}
          onClick={() => setFilter(filter === 'late' ? null : 'late')}
        />
        {STATES.map((s) => (
          <Chip
            key={s}
            label={t(disputeKey[s])}
            count={disputes.filter((d) => d.state === s).length}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {disputes.length === 0 ? (
        <EmptyState icon={Swords} title={t('disputesNone')} text={t('disputesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('disputesTitle')}>
          {shown.map((d) => (
            <li key={d.id}>
              <WorkCard title={`${d.number} · ${name(d.customerEn, d.customerAr)}`}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">
                      {d.disputed.map((g) => money(g.amount, g.currency)).join(' · ') || '—'}
                    </span>
                    <div className="flex items-center gap-2">
                      {d.late && d.state !== 'closed' ? (
                        <StatusPill tone="danger">{t('late')}</StatusPill>
                      ) : null}
                      <StatusPill tone={disputeTone[d.state]}>{t(disputeKey[d.state])}</StatusPill>
                    </div>
                  </div>
                  <p className="text-ink-muted">
                    {name(d.reasonEn, d.reasonAr)} · {t('dueLine', { date: formatDate(d.dueOn, { locale }) })}{' '}
                    · {d.ownerEn ? name(d.ownerEn, d.ownerAr) : t('unassigned')}
                  </p>
                  <p className="text-ink-muted">
                    {t('linesLine', { open: d.pendingLines, total: d.lineCount })}
                  </p>
                  <div className="flex flex-wrap gap-2">
                    <Button asChild size="sm" variant="soft">
                      <Link href={`/collections/disputes/${d.id}`}>{t('openCase')}</Link>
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
