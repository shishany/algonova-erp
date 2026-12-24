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
import { ClipboardList } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BankAccount, ClaimRow, CustodyRow } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { ReasonDialog, sumByCurrency, todayRiyadh, useAct, useLocalName } from '../fin/ui';

const STATES = ['draft', 'submitted', 'manager_approved', 'approved', 'rejected', 'cancelled'] as const;
const stateKey = {
  draft: 'clDraft',
  submitted: 'clSubmitted',
  manager_approved: 'clManager',
  approved: 'clApproved',
  rejected: 'clRejected',
  cancelled: 'clCancelled',
} as const;
const tone: Record<ClaimRow['status'], StatusTone> = {
  draft: 'neutral',
  submitted: 'info',
  manager_approved: 'warning',
  approved: 'success',
  rejected: 'danger',
  cancelled: 'neutral',
};

/** Expense claims (payables.md §3.4, §7): chips by step, and the next approval on the card. */
export function ClaimsView({
  data,
}: {
  data: { custody: CustodyRow[]; claims: ClaimRow[]; banks: BankAccount[] } | null;
}) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<ClaimRow['status'] | null>(null);
  const [rejecting, setRejecting] = React.useState<ClaimRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { claims } = data;
  const waiting = claims.filter((c) => c.status === 'submitted' || c.status === 'manager_approved');
  const fmt =
    sumByCurrency(waiting.map((c) => ({ amount: c.total, currency: c.currency })))
      .map((x) => money(x.amount, x.currency))
      .join(' · ') || '—';
  const shown = claims.filter((c) => (filter ? c.status === filter : true));
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('claimsTitle')} description={t('claimsText')} />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiClaimsPending')}
          value={fmt}
          tone={waiting.length > 0 ? 'warning' : 'success'}
          deltaText={t('claimsCount', { count: waiting.length })}
          action={
            waiting.length > 0 ? { label: t('show'), onClick: () => setFilter('submitted') } : undefined
          }
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={claims.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {STATES.map((s) => (
          <Chip
            key={s}
            label={t(stateKey[s])}
            count={claims.filter((c) => c.status === s).length}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {claims.length === 0 ? (
        <EmptyState icon={ClipboardList} title={t('claimsNone')} text={t('claimsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('claimsTitle')}>
          {shown.map((c) => (
            <li key={c.id}>
              <WorkCard title={`${c.number} · ${name(c.employeeEn, c.employeeAr)}`}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">{money(c.total, c.currency)}</span>
                    <div className="flex items-center gap-2">
                      {c.origin === 'custody' ? (
                        <StatusPill tone="neutral">{t('fromCustody')}</StatusPill>
                      ) : null}
                      <StatusPill tone={tone[c.status]}>{t(stateKey[c.status])}</StatusPill>
                    </div>
                  </div>
                  <p className="text-ink-muted">
                    {formatDate(c.periodStart, { locale })} → {formatDate(c.periodEnd, { locale })} ·{' '}
                    {t('claimLines', { count: c.lines })}
                  </p>
                  {c.reason ? <p className="text-ink-muted">{c.reason}</p> : null}
                  <div className="flex flex-wrap gap-2">
                    {c.status === 'draft' ? (
                      <Button
                        size="sm"
                        variant="next"
                        disabled={pending}
                        onClick={() => act('submitClaim', { claimId: c.id }, t('clSubmittedDone'))}
                      >
                        {t('submit')}
                      </Button>
                    ) : null}
                    {c.status === 'submitted' ? (
                      <Button
                        size="sm"
                        variant="primary"
                        disabled={pending}
                        onClick={() => act('approveClaimAsManager', { claimId: c.id }, t('approvedDone'))}
                      >
                        {t('approveManager')}
                      </Button>
                    ) : null}
                    {c.status === 'manager_approved' ? (
                      <Button
                        size="sm"
                        variant="primary"
                        disabled={pending}
                        onClick={() =>
                          act(
                            'approveClaimAsFinance',
                            { claimId: c.id, approvedOn: todayRiyadh() },
                            t('approvedDone'),
                          )
                        }
                      >
                        {t('approveFinance')}
                      </Button>
                    ) : null}
                    {c.status === 'submitted' || c.status === 'manager_approved' ? (
                      <Button size="sm" variant="soft" onClick={() => setRejecting(c)}>
                        {t('rejectClaim')}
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
        open={rejecting !== null}
        title={t('rejectClaimTitle', { number: rejecting?.number ?? '' })}
        label={t('reason')}
        confirm={t('rejectClaim')}
        pending={pending}
        onClose={() => setRejecting(null)}
        onConfirm={(reason) =>
          rejecting &&
          act('rejectClaim', { claimId: rejecting.id, reason }, t('done'), (r) => r.ok && setRejecting(null))
        }
      />
    </div>
  );
}
