'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  EmptyState,
  Field,
  Input,
  PageHeader,
  StatusPill,
  WorkCard,
  type StatusTone,
} from '@algonova/ui';
import { Scale } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type {
  BlockProposalRow,
  CreditApprovals,
  ExceptionRow,
  LimitRequestRow,
} from '../../../../lib/credit-screens';
import { usePreferences } from '../../../providers';
import { Chip, useMoney } from '../../consolidation/shared';
import { addDays, FormDialog, isAmount, isDate } from '../../fin/credit-ui';
import { ReasonDialog, todayRiyadh, useAct, useLocalName } from '../../fin/ui';

const requestTone: Record<LimitRequestRow['status'], StatusTone> = {
  draft: 'neutral',
  submitted: 'warning',
  approved: 'success',
  rejected: 'danger',
  withdrawn: 'neutral',
};
const exceptionTone: Record<ExceptionRow['status'], StatusTone> = {
  requested: 'warning',
  approved: 'success',
  rejected: 'danger',
  used: 'info',
  expired: 'neutral',
  cancelled: 'neutral',
};
const proposalTone: Record<BlockProposalRow['status'], StatusTone> = {
  open: 'warning',
  confirmed: 'danger',
  dismissed: 'neutral',
  expired: 'neutral',
};
const requestKey = {
  draft: 'rqDraft',
  submitted: 'rqSubmitted',
  approved: 'rqApproved',
  rejected: 'rqRejected',
  withdrawn: 'rqWithdrawn',
} as const;
const exceptionKey = {
  requested: 'exRequested',
  approved: 'exApproved',
  rejected: 'exRejected',
  used: 'exUsed',
  expired: 'exExpired',
  cancelled: 'exCancelled',
} as const;
const proposalKey = {
  open: 'bpOpen',
  confirmed: 'bpConfirmed',
  dismissed: 'bpDismissed',
  expired: 'bpExpired',
} as const;
const typeKey = {
  new: 'typeNew',
  increase: 'typeIncrease',
  decrease: 'typeDecrease',
  temporary: 'typeTemporary',
  review: 'typeReview',
} as const;
const kindKey = { document: 'kindDocument', standing: 'kindStanding', block_release: 'kindRelease' } as const;
const purposeKey = {
  order: 'purOrder',
  delivery: 'purDelivery',
  invoicing: 'purInvoicing',
  payment: 'purPayment',
  posting: 'purPosting',
} as const;

type Stage = 'open' | 'all';

/** The three credit worklists (credit-management.md §7): limit requests, exceptions, block proposals. */
export function ApprovalsView({ data }: { data: CreditApprovals | null }) {
  const t = useTranslations('creditScreens');
  const [stage, setStage] = React.useState<Stage>('open');
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const openRequests = data.limitRequests.filter((r) => r.status === 'submitted');
  const openExceptions = data.exceptions.filter((e) => e.status === 'requested');
  const openProposals = data.proposals.filter((b) => b.status === 'open');
  const total = openRequests.length + openExceptions.length + openProposals.length;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('approvalsTitle')}
        description={t('approvalsText')}
        actions={
          <Button asChild variant="soft">
            <Link href="/credit">{t('creditTitle')}</Link>
          </Button>
        }
      />
      <div role="group" aria-label={t('filterStage')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipWaiting')}
          count={total}
          active={stage === 'open'}
          onClick={() => setStage('open')}
        />
        <Chip
          label={t('chipEverything')}
          count={data.limitRequests.length + data.exceptions.length + data.proposals.length}
          active={stage === 'all'}
          onClick={() => setStage('all')}
        />
      </div>
      <ApprovalLists
        userId={data.userId}
        limitRequests={stage === 'open' ? openRequests : data.limitRequests}
        exceptions={stage === 'open' ? openExceptions : data.exceptions}
        proposals={stage === 'open' ? openProposals : data.proposals}
        showCustomer
      />
    </div>
  );
}

export function ApprovalLists({
  userId,
  limitRequests,
  exceptions,
  proposals,
  showCustomer,
}: {
  userId: string;
  limitRequests: LimitRequestRow[];
  exceptions: ExceptionRow[];
  proposals: BlockProposalRow[];
  showCustomer: boolean;
}) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [rejectRequest, setRejectRequest] = React.useState<LimitRequestRow | null>(null);
  const [rejectException, setRejectException] = React.useState<ExceptionRow | null>(null);
  const [approveException, setApproveException] = React.useState<ExceptionRow | null>(null);
  const [amount, setAmount] = React.useState('');
  const [expires, setExpires] = React.useState('');
  const [dismissing, setDismissing] = React.useState<BlockProposalRow | null>(null);
  const [releasing, setReleasing] = React.useState<BlockProposalRow | null>(null);
  const [cancelling, setCancelling] = React.useState<ExceptionRow | null>(null);
  const who = (x: { customerEn: string; customerAr: string }) => name(x.customerEn, x.customerAr);
  const nothing = limitRequests.length + exceptions.length + proposals.length === 0;
  if (nothing) return <EmptyState icon={Scale} title={t('approvalsNone')} text={t('approvalsNoneText')} />;
  return (
    <div className="flex flex-col gap-6">
      {limitRequests.length > 0 ? (
        <section aria-label={t('secRequests')} className="flex flex-col gap-3">
          <h2 className="text-lg font-semibold text-ink">{t('secRequests')}</h2>
          <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2">
            {limitRequests.map((r) => (
              <li key={r.id}>
                <WorkCard title={`${r.number}${showCustomer ? ` · ${who(r)}` : ''}`}>
                  <div className="flex flex-col gap-3 text-sm">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="num text-lg font-semibold">{money(r.amount, r.currency)}</span>
                      <div className="flex items-center gap-2">
                        <StatusPill tone="info">{t(typeKey[r.type])}</StatusPill>
                        <StatusPill tone={requestTone[r.status]}>{t(requestKey[r.status])}</StatusPill>
                      </div>
                    </div>
                    <p className="text-ink-muted">
                      {t('snapshotLine', {
                        limit: r.currentLimit === null ? '—' : money(r.currentLimit, r.currency),
                        exposure: r.exposure === null ? '—' : money(r.exposure, r.currency),
                      })}
                    </p>
                    <p className="text-ink-muted">
                      {formatDate(r.validFrom, { locale })}
                      {r.validTo ? ` → ${formatDate(r.validTo, { locale })}` : ''} · {r.reason}
                    </p>
                    {r.decisionNote ? <p className="text-ink-muted">{r.decisionNote}</p> : null}
                    {r.status === 'submitted' ? (
                      <div className="flex flex-wrap items-center gap-2">
                        {r.requestedBy === userId ? (
                          <>
                            <span className="text-ink-muted">{t('ownRequest')}</span>
                            <Button
                              size="sm"
                              variant="ghost"
                              disabled={pending}
                              onClick={() => act('withdrawLimitRequest', { requestId: r.id }, t('withdrawn'))}
                            >
                              {t('withdraw')}
                            </Button>
                          </>
                        ) : (
                          <>
                            <Button
                              size="sm"
                              variant="primary"
                              disabled={pending}
                              onClick={() => act('decideLimitRequest', { requestId: r.id }, t('decided'))}
                            >
                              {t('approve')}
                            </Button>
                            <Button size="sm" variant="ghost" onClick={() => setRejectRequest(r)}>
                              {t('reject')}
                            </Button>
                          </>
                        )}
                      </div>
                    ) : null}
                  </div>
                </WorkCard>
              </li>
            ))}
          </ul>
        </section>
      ) : null}
      {exceptions.length > 0 ? (
        <section aria-label={t('secExceptions')} className="flex flex-col gap-3">
          <h2 className="text-lg font-semibold text-ink">{t('secExceptions')}</h2>
          <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2">
            {exceptions.map((e) => (
              <li key={e.id}>
                <WorkCard title={`${e.number}${showCustomer ? ` · ${who(e)}` : ''}`}>
                  <div className="flex flex-col gap-3 text-sm">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="num text-lg font-semibold">
                        {money(e.approved ?? e.requested, e.currency)}
                      </span>
                      <div className="flex items-center gap-2">
                        <StatusPill tone="info">{t(kindKey[e.kind])}</StatusPill>
                        <StatusPill tone={exceptionTone[e.status]}>{t(exceptionKey[e.status])}</StatusPill>
                      </div>
                    </div>
                    <p className="text-ink-muted">
                      {e.reason} · {t('waitingSince', { date: formatDate(e.createdAt, { locale }) })}
                    </p>
                    {e.status === 'approved' ? (
                      <p className="text-ink-muted">
                        {t('usedLine', {
                          used: money(e.used, e.currency),
                          approved: money(e.approved, e.currency),
                        })}
                        {e.expiresOn
                          ? ` · ${t('expiresLine', { date: formatDate(e.expiresOn, { locale }) })}`
                          : ''}
                      </p>
                    ) : null}
                    {e.decisionNote ? <p className="text-ink-muted">{e.decisionNote}</p> : null}
                    {e.status === 'requested' ? (
                      <div className="flex flex-wrap items-center gap-2">
                        {e.requestedBy === userId ? (
                          <span className="text-ink-muted">{t('ownRequest')}</span>
                        ) : (
                          <>
                            <Button
                              size="sm"
                              variant="primary"
                              disabled={pending}
                              onClick={() => {
                                setAmount(e.requested);
                                setExpires(addDays(todayRiyadh(), 14));
                                setApproveException(e);
                              }}
                            >
                              {t('approve')}
                            </Button>
                            <Button size="sm" variant="ghost" onClick={() => setRejectException(e)}>
                              {t('reject')}
                            </Button>
                          </>
                        )}
                      </div>
                    ) : null}
                    {e.status === 'approved' ? (
                      <div className="flex flex-wrap gap-2">
                        <Button size="sm" variant="ghost" onClick={() => setCancelling(e)}>
                          {t('cancelException')}
                        </Button>
                      </div>
                    ) : null}
                  </div>
                </WorkCard>
              </li>
            ))}
          </ul>
        </section>
      ) : null}
      {proposals.length > 0 ? (
        <section aria-label={t('secProposals')} className="flex flex-col gap-3">
          <h2 className="text-lg font-semibold text-ink">{t('secProposals')}</h2>
          <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2">
            {proposals.map((b) => (
              <li key={b.id}>
                <WorkCard title={showCustomer ? who(b) : t('blockProposal')}>
                  <div className="flex flex-col gap-3 text-sm">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="text-ink-muted">
                        {b.purposes
                          .map((p) => t(purposeKey[p as keyof typeof purposeKey] ?? 'purOrder'))
                          .join(' · ')}
                      </span>
                      <div className="flex items-center gap-2">
                        <StatusPill tone="neutral">{b.byRule ? t('byRule') : t('byPerson')}</StatusPill>
                        <StatusPill tone={proposalTone[b.status]}>{t(proposalKey[b.status])}</StatusPill>
                      </div>
                    </div>
                    <p className="text-ink-muted">
                      {t('proposedOn', { date: formatDate(b.proposedOn, { locale }) })}
                      {typeof b.evidence.note === 'string' ? ` · ${b.evidence.note}` : ''}
                    </p>
                    {typeof b.evidence.overdue_days === 'number' ||
                    typeof b.evidence.overdueDays === 'number' ? (
                      <p className="text-ink-muted">
                        {t('evidenceDays', {
                          days: Number(b.evidence.overdue_days ?? b.evidence.overdueDays),
                        })}
                      </p>
                    ) : null}
                    {b.reason ? <p className="text-ink-muted">{b.reason}</p> : null}
                    <div className="flex flex-wrap gap-2">
                      {b.status === 'open' ? (
                        <>
                          <Button
                            size="sm"
                            variant="primary"
                            disabled={pending}
                            onClick={() => act('confirmBlock', { proposalId: b.id }, t('blockConfirmed'))}
                          >
                            {t('confirmBlock')}
                          </Button>
                          <Button size="sm" variant="ghost" onClick={() => setDismissing(b)}>
                            {t('dismiss')}
                          </Button>
                        </>
                      ) : null}
                      {b.status === 'confirmed' ? (
                        <Button size="sm" variant="soft" onClick={() => setReleasing(b)}>
                          {t('releaseBlock')}
                        </Button>
                      ) : null}
                    </div>
                  </div>
                </WorkCard>
              </li>
            ))}
          </ul>
        </section>
      ) : null}
      <ReasonDialog
        open={rejectRequest !== null}
        title={t('rejectRequestTitle', { number: rejectRequest?.number ?? '' })}
        label={t('reason')}
        confirm={t('reject')}
        pending={pending}
        onClose={() => setRejectRequest(null)}
        onConfirm={(note) =>
          rejectRequest &&
          act(
            'decideLimitRequest',
            { requestId: rejectRequest.id, reject: true, note },
            t('decided'),
            (r) => r.ok && setRejectRequest(null),
          )
        }
      />
      <ReasonDialog
        open={rejectException !== null}
        title={t('rejectExceptionTitle', { number: rejectException?.number ?? '' })}
        label={t('reason')}
        confirm={t('reject')}
        pending={pending}
        onClose={() => setRejectException(null)}
        onConfirm={(note) =>
          rejectException &&
          act(
            'decideException',
            { exceptionId: rejectException.id, reject: true, note },
            t('decided'),
            (r) => r.ok && setRejectException(null),
          )
        }
      />
      <ReasonDialog
        open={cancelling !== null}
        title={t('cancelExceptionTitle', { number: cancelling?.number ?? '' })}
        label={t('reason')}
        confirm={t('cancelException')}
        pending={pending}
        onClose={() => setCancelling(null)}
        onConfirm={(reason) =>
          cancelling &&
          act(
            'cancelException',
            { exceptionId: cancelling.id, reason },
            t('done'),
            (r) => r.ok && setCancelling(null),
          )
        }
      />
      <ReasonDialog
        open={dismissing !== null}
        title={t('dismissTitle')}
        label={t('reason')}
        confirm={t('dismiss')}
        pending={pending}
        onClose={() => setDismissing(null)}
        onConfirm={(note) =>
          dismissing &&
          act(
            'confirmBlock',
            { proposalId: dismissing.id, dismiss: true, note },
            t('done'),
            (r) => r.ok && setDismissing(null),
          )
        }
      />
      <ReasonDialog
        open={releasing !== null}
        title={t('releaseTitle')}
        text={t('releaseText')}
        label={t('reason')}
        confirm={t('releaseBlock')}
        pending={pending}
        onClose={() => setReleasing(null)}
        onConfirm={(note) =>
          releasing &&
          act(
            'releaseBlock',
            { proposalId: releasing.id, note },
            t('blockReleased'),
            (r) => r.ok && setReleasing(null),
          )
        }
      />
      <FormDialog
        open={approveException !== null}
        title={t('approveExceptionTitle', { number: approveException?.number ?? '' })}
        text={t('approveExceptionText')}
        confirm={t('approve')}
        pending={pending}
        disabled={!isAmount(amount) || !isDate(expires)}
        onClose={() => setApproveException(null)}
        onConfirm={() =>
          approveException &&
          act(
            'decideException',
            { exceptionId: approveException.id, approvedAmount: amount.trim(), expiresOn: expires },
            t('decided'),
            (r) => r.ok && setApproveException(null),
          )
        }
      >
        <Field id="approved-amount" label={t('approvedAmount')} required>
          <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
        </Field>
        <Field id="expires-on" label={t('expiresOn')} required hint={t('expiresHint')}>
          <Input type="date" value={expires} onChange={(e) => setExpires(e.target.value)} />
        </Field>
      </FormDialog>
    </div>
  );
}
