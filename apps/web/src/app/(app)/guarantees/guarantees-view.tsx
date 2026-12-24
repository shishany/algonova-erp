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
import { ShieldCheck } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { GuaranteeRow } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { ReasonDialog, sumByCurrency, todayRiyadh, useAct } from '../fin/ui';

const STATES = ['requested', 'active', 'released', 'encashed', 'cancelled'] as const;
const stateKey = {
  requested: 'gsRequested',
  active: 'gsActive',
  released: 'gsReleased',
  encashed: 'gsEncashed',
  cancelled: 'gsCancelled',
} as const;
const tone: Record<GuaranteeRow['state'], StatusTone> = {
  requested: 'neutral',
  active: 'success',
  released: 'info',
  encashed: 'danger',
  cancelled: 'neutral',
};
const daysBetween = (a: string, b: string) =>
  Math.round((Date.parse(`${b}T00:00:00Z`) - Date.parse(`${a}T00:00:00Z`)) / 86400000);

/** Letters of guarantee with the expiry first (cash-and-banks.md §3.6, §7): who, how much, how many days are left. */
export function GuaranteesView({ data }: { data: { today: string; guarantees: GuaranteeRow[] } | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<GuaranteeRow['state'] | 'soon' | null>(null);
  const [cancelling, setCancelling] = React.useState<GuaranteeRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { guarantees, today } = data;
  const soon = guarantees.filter((g) => g.state === 'active' && daysBetween(today, g.expiresOn) <= 60);
  const active = guarantees.filter((g) => g.state === 'active');
  const fmt = (items: GuaranteeRow[]) =>
    sumByCurrency(items.map((g) => ({ amount: g.amount, currency: g.currency })))
      .map((x) => money(x.amount, x.currency))
      .join(' · ') || '—';
  const shown = guarantees.filter((g) =>
    filter === null ? true : filter === 'soon' ? soon.includes(g) : g.state === filter,
  );
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('guaranteesTitle')} description={t('guaranteesText')} />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiGuaranteesActive')}
          value={fmt(active)}
          deltaText={t('guaranteesCount', { count: active.length })}
        />
        <KpiCard
          label={t('kpiGuaranteesSoon')}
          value={fmt(soon)}
          tone={soon.length > 0 ? 'warning' : 'success'}
          deltaText={t('guaranteesCount', { count: soon.length })}
          action={soon.length > 0 ? { label: t('show'), onClick: () => setFilter('soon') } : undefined}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={guarantees.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        <Chip
          label={t('chipExpiring')}
          count={soon.length}
          active={filter === 'soon'}
          onClick={() => setFilter(filter === 'soon' ? null : 'soon')}
        />
        {STATES.map((s) => (
          <Chip
            key={s}
            label={t(stateKey[s])}
            count={guarantees.filter((g) => g.state === s).length}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {guarantees.length === 0 ? (
        <EmptyState icon={ShieldCheck} title={t('guaranteesNone')} text={t('guaranteesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('guaranteesTitle')}>
          {shown.map((g) => {
            const left = daysBetween(today, g.expiresOn);
            return (
              <li key={g.id}>
                <WorkCard title={`${g.reference} · ${g.bankName}`}>
                  <div className="flex flex-col gap-3 text-sm">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="num text-lg font-semibold">{money(g.amount, g.currency)}</span>
                      <div className="flex items-center gap-2">
                        {g.state === 'active' && left <= 60 ? (
                          <StatusPill tone={left < 0 ? 'danger' : 'warning'}>
                            {left < 0 ? t('expired') : t('daysLeft', { count: left })}
                          </StatusPill>
                        ) : null}
                        <StatusPill tone={tone[g.state]}>{t(stateKey[g.state])}</StatusPill>
                      </div>
                    </div>
                    <p className="text-ink-muted">
                      {g.beneficiary} · {g.purpose}
                    </p>
                    <p className="text-ink-muted">
                      {formatDate(g.startsOn, { locale })} → {formatDate(g.expiresOn, { locale })} ·{' '}
                      {t('margin', { amount: money(g.margin, g.currency) })}
                    </p>
                    <div className="flex flex-wrap gap-2">
                      {g.state === 'requested' ? (
                        <Button
                          size="sm"
                          variant="next"
                          disabled={pending}
                          onClick={() =>
                            act(
                              'activateGuarantee',
                              { guaranteeId: g.id, issuedOn: todayRiyadh() },
                              t('gActivated'),
                            )
                          }
                        >
                          {t('activate')}
                        </Button>
                      ) : null}
                      {g.state === 'active' ? (
                        <Button
                          size="sm"
                          variant="primary"
                          disabled={pending}
                          onClick={() =>
                            act(
                              'releaseGuarantee',
                              { guaranteeId: g.id, releasedOn: todayRiyadh() },
                              t('gReleased'),
                            )
                          }
                        >
                          {t('release')}
                        </Button>
                      ) : null}
                      {g.state === 'requested' || g.state === 'active' ? (
                        <Button size="sm" variant="ghost" onClick={() => setCancelling(g)}>
                          {t('cancelGuarantee')}
                        </Button>
                      ) : null}
                    </div>
                  </div>
                </WorkCard>
              </li>
            );
          })}
        </ul>
      )}
      <ReasonDialog
        open={cancelling !== null}
        title={t('cancelGuaranteeTitle', { reference: cancelling?.reference ?? '' })}
        label={t('reason')}
        confirm={t('cancelGuarantee')}
        pending={pending}
        onClose={() => setCancelling(null)}
        onConfirm={(reason) =>
          cancelling &&
          act(
            'cancelGuarantee',
            { guaranteeId: cancelling.id, cancelledOn: todayRiyadh(), reason },
            t('done'),
            (r) => r.ok && setCancelling(null),
          )
        }
      />
    </div>
  );
}
