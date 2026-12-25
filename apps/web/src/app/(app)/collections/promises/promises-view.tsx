'use client';
import { formatDate } from '@algonova/i18n';
import { Button, EmptyState, PageHeader, StatusPill, WorkCard, type StatusTone } from '@algonova/ui';
import { HandCoins } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PromiseRow } from '../../../../lib/credit-screens';
import { usePreferences } from '../../../providers';
import { Chip, useMoney } from '../../consolidation/shared';
import { ReasonDialog, useAct, useLocalName } from '../../fin/ui';

const STATES = ['open', 'kept', 'partly_kept', 'broken', 'cancelled'] as const;
const stateKey = {
  open: 'prOpen',
  kept: 'prKept',
  partly_kept: 'prPartly',
  broken: 'prBroken',
  cancelled: 'prCancelled',
} as const;
const tone: Record<PromiseRow['state'], StatusTone> = {
  open: 'info',
  kept: 'success',
  partly_kept: 'warning',
  broken: 'danger',
  cancelled: 'neutral',
};

/** Promises to pay (collections-and-disputes.md §7): lines, received, state; the state is also the filter. */
export function PromisesView({ data }: { data: { today: string; promises: PromiseRow[] } | null }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<PromiseRow['state'] | null>(null);
  const [cancelling, setCancelling] = React.useState<PromiseRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { promises } = data;
  const shown = promises.filter((p) => filter === null || p.state === filter);
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('promisesTitle')}
        description={t('promisesText')}
        breadcrumb={
          <Link href="/collections" className="text-sm text-link hover:text-link-hover hover:underline">
            {t('collectionsTitle')}
          </Link>
        }
      />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={promises.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {STATES.map((s) => (
          <Chip
            key={s}
            label={t(stateKey[s])}
            count={promises.filter((p) => p.state === s).length}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {promises.length === 0 ? (
        <EmptyState icon={HandCoins} title={t('promisesNone')} text={t('promisesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('promisesTitle')}>
          {shown.map((p) => (
            <li key={p.id}>
              <WorkCard title={`${p.number} · ${name(p.customerEn, p.customerAr)}`}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="text-ink-muted">
                      {t('recordedOn', { date: formatDate(p.recordedOn, { locale }) })}
                      {p.promisedBy ? ` · ${p.promisedBy}` : ''}
                    </span>
                    <StatusPill tone={tone[p.state]}>{t(stateKey[p.state])}</StatusPill>
                  </div>
                  <ul className="flex flex-col gap-1">
                    {p.lines.map((l) => (
                      <li
                        key={`${l.dueOn}-${l.amount}`}
                        className="flex flex-wrap items-center justify-between gap-2"
                      >
                        <span>{formatDate(l.dueOn, { locale })}</span>
                        <span className="num">
                          {money(l.received, l.currency)} / {money(l.amount, l.currency)}
                        </span>
                      </li>
                    ))}
                  </ul>
                  <div className="flex flex-wrap gap-2">
                    <Button asChild size="sm" variant="soft">
                      <Link href={`/collections/${p.customerId}`}>{t('openAccount')}</Link>
                    </Button>
                    {p.state === 'open' ? (
                      <Button size="sm" variant="ghost" onClick={() => setCancelling(p)}>
                        {t('cancelPromise')}
                      </Button>
                    ) : null}
                  </div>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <ReasonDialog
        open={cancelling !== null}
        title={t('cancelPromiseTitle', { number: cancelling?.number ?? '' })}
        label={t('reason')}
        confirm={t('cancelPromise')}
        pending={pending}
        onClose={() => setCancelling(null)}
        onConfirm={(reason) =>
          cancelling &&
          act(
            'cancelPromise',
            { promiseId: cancelling.id, reason },
            t('done'),
            (r) => r.ok && setCancelling(null),
          )
        }
      />
    </div>
  );
}
