'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  EmptyState,
  Field,
  Input,
  PageHeader,
  StatusPill,
  Textarea,
  controlClass,
  useToast,
  type StatusTone,
} from '@algonova/ui';
import { ArrowLeftRight, CheckCheck, RefreshCw } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PairView, Worklist } from '../../../../lib/consolidation';
import { usePreferences } from '../../../providers';
import { acceptDifferenceAction, acceptMirrorAction, rematchPairAction } from '../actions';
import { Chip, monthLabel, useCompanyName, useMoney } from '../shared';

const stateTone: Record<PairView['state'], StatusTone> = {
  open: 'warning',
  resolved: 'success',
  accepted: 'info',
};
const stateKey = { open: 'stateOpen', resolved: 'stateResolved', accepted: 'stateAccepted' } as const;
const causeKey = {
  none: 'causeNone',
  timing: 'causeTiming',
  rate: 'causeRate',
  missing_side: 'causeMissingSide',
  amount: 'causeAmount',
} as const;

type Dialogue = { kind: 'accept' | 'bill'; pair: PairView } | null;

/** The intercompany worklist (consolidation.md §3.3): every pair as a card, with chips that filter by state and cause. */
export function WorklistView({ worklist }: { worklist: Worklist | null }) {
  const t = useTranslations('consolidation');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const money = useMoney();
  const name = useCompanyName(worklist?.companies ?? []);
  const [state, setState] = React.useState<PairView['state'] | null>(null);
  const [cause, setCause] = React.useState<PairView['cause'] | null>(null);
  const [dialogue, setDialogue] = React.useState<Dialogue>(null);
  const [reason, setReason] = React.useState('');
  const [accountId, setAccountId] = React.useState('');
  const [taxCode, setTaxCode] = React.useState('');
  const [billDate, setBillDate] = React.useState(() => new Date().toISOString().slice(0, 10));
  const [pending, startTransition] = React.useTransition();

  if (!worklist) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={t('wsTitle')} />
        <EmptyState title={t('notAllowed')} text={t('notInGroup')} />
      </div>
    );
  }
  const pairs = worklist.pairs;
  const count = (s: PairView['state']) => pairs.filter((p) => p.state === s).length;
  const shown = pairs.filter((p) => (state ? p.state === state : true) && (cause ? p.cause === cause : true));
  const causes = (Object.keys(causeKey) as PairView['cause'][]).filter((c) =>
    pairs.some((p) => p.cause === c),
  );
  const openCount = count('open');
  const label = (k: keyof typeof stateKey) => t(stateKey[k]);

  function done(r: { ok: boolean; code?: string }, okTitle: string) {
    toast(
      r.ok
        ? { title: okTitle, tone: 'success' }
        : { title: te((r.code ?? 'failed') as 'failed'), tone: 'error' },
    );
    if (r.ok) setDialogue(null);
  }
  const accept = (p: PairView) =>
    startTransition(async () =>
      done(await acceptDifferenceAction({ pairId: p.id, reason }, crypto.randomUUID()), t('accepted')),
    );
  const rematch = (p: PairView) =>
    startTransition(async () => {
      const r = await rematchPairAction({ pairId: p.id }, crypto.randomUUID());
      done(
        r,
        t('rematched', {
          state: label(
            ((r.ok ? (r.data as { state: PairView['state'] }).state : 'open') as PairView['state']) ?? 'open',
          ),
        }),
      );
    });
  const enterBill = (p: PairView) =>
    startTransition(async () =>
      done(
        await acceptMirrorAction(
          { pairId: p.id, invoiceDate: billDate, accountId, taxCode },
          crypto.randomUUID(),
        ),
        t('billEntered'),
      ),
    );

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('wsTitle')}
        description={worklist.scope === 'group' ? t('wsGroup') : t('wsCompany')}
        actions={
          openCount > 0 ? (
            <StatusPill tone="warning">{t('wsCount', { count: openCount })}</StatusPill>
          ) : (
            <StatusPill tone="success">{t('wsClear')}</StatusPill>
          )
        }
      />
      <div className="flex flex-col gap-2">
        <div role="group" aria-label={t('filterByState')} className="flex flex-wrap gap-2">
          <Chip
            label={t('chipAll')}
            count={pairs.length}
            active={state === null}
            onClick={() => setState(null)}
          />
          {(['open', 'resolved', 'accepted'] as const).map((s) => (
            <Chip
              key={s}
              label={label(s)}
              count={count(s)}
              active={state === s}
              onClick={() => setState(state === s ? null : s)}
            />
          ))}
        </div>
        {causes.length > 0 ? (
          <div role="group" aria-label={t('filterByCause')} className="flex flex-wrap gap-2">
            {causes.map((c) => (
              <Chip
                key={c}
                label={t(causeKey[c])}
                active={cause === c}
                onClick={() => setCause(cause === c ? null : c)}
              />
            ))}
          </div>
        ) : null}
      </div>

      {pairs.length === 0 ? (
        <EmptyState icon={ArrowLeftRight} title={t('emptyTitle')} text={t('emptyText')} />
      ) : shown.length === 0 ? (
        <EmptyState
          title={t('emptyFiltered')}
          action={
            <Button variant="soft" onClick={() => (setState(null), setCause(null))}>
              {t('clearFilters')}
            </Button>
          }
        />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('wsTitle')}>
          {shown.map((p) => {
            const mine = worklist.companyId;
            const canAct = p.sellerId === mine || p.buyerId === mine;
            const buyerOffer = p.buyerId === mine && p.pendingLines !== null;
            const other = p.sellerId === mine ? p.buyerId : p.sellerId;
            const switchTo =
              p.state === 'open' && !canAct ? name(p.totalB === null ? p.buyerId : p.sellerId) : null;
            return (
              <li
                key={p.id}
                className="flex flex-col gap-3 rounded-card border border-line bg-card p-4 shadow-card"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h3 className="flex items-center gap-2 text-md font-semibold text-ink">
                    {name(p.sellerId)}
                    <ArrowLeftRight className="size-4 text-ink-muted rtl:-scale-x-100" aria-hidden="true" />
                    {name(p.buyerId)}
                  </h3>
                  <div className="flex flex-wrap items-center gap-2">
                    {p.cause !== 'none' ? (
                      <StatusPill tone="neutral">{t(causeKey[p.cause])}</StatusPill>
                    ) : null}
                    <StatusPill tone={stateTone[p.state]}>{label(p.state)}</StatusPill>
                  </div>
                </div>
                <p className="text-sm text-ink-muted">{monthLabel(p.period, locale)}</p>
                <dl className="grid grid-cols-3 gap-3 text-sm">
                  <div>
                    <dt className="text-ink-muted">{t('sellerSide')}</dt>
                    <dd className="num font-semibold">{money(p.totalA, p.currencyA)}</dd>
                  </div>
                  <div>
                    <dt className="text-ink-muted">{t('buyerSide')}</dt>
                    <dd className="num font-semibold">
                      {p.totalB === null ? (
                        <span className="font-normal text-ink-muted">{t('notEntered')}</span>
                      ) : (
                        money(p.totalB, p.currencyB)
                      )}
                    </dd>
                  </div>
                  <div>
                    <dt className="text-ink-muted">{t('difference')}</dt>
                    <dd className={`num font-semibold ${Number(p.difference) !== 0 ? 'text-danger' : ''}`}>
                      {p.totalB === null ? '—' : money(p.difference, p.currencyA)}
                    </dd>
                  </div>
                </dl>
                {p.reason ? (
                  <p className="text-sm">
                    <span className="text-ink-muted">{t('reason')}: </span>
                    {p.reason}
                  </p>
                ) : null}
                {p.state === 'open' ? (
                  <div className="flex flex-wrap items-center gap-2">
                    {canAct && buyerOffer ? (
                      <Button size="sm" variant="next" onClick={() => setDialogue({ kind: 'bill', pair: p })}>
                        {t('enterBill')}
                      </Button>
                    ) : null}
                    {canAct && p.totalB !== null ? (
                      <>
                        <Button
                          size="sm"
                          variant="primary"
                          onClick={() => (setReason(''), setDialogue({ kind: 'accept', pair: p }))}
                        >
                          <CheckCheck aria-hidden="true" />
                          {t('acceptDifference')}
                        </Button>
                        <Button size="sm" variant="quiet" disabled={pending} onClick={() => rematch(p)}>
                          <RefreshCw aria-hidden="true" />
                          {t('compareAgain')}
                        </Button>
                      </>
                    ) : null}
                    {canAct && p.totalB === null && !buyerOffer ? (
                      <span className="text-sm text-ink-muted">
                        {t('awaitingBill', { company: name(other) })}
                      </span>
                    ) : null}
                    {!canAct && switchTo ? (
                      <span className="text-sm text-ink-muted">{t('switchTo', { company: switchTo })}</span>
                    ) : null}
                  </div>
                ) : null}
              </li>
            );
          })}
        </ul>
      )}

      <Dialog open={dialogue?.kind === 'accept'} onOpenChange={(o) => !o && setDialogue(null)}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('acceptTitle')}</DialogTitle>
            <DialogDescription>{t('acceptText')}</DialogDescription>
          </DialogHeader>
          <Field id="ic-reason" label={t('reason')} hint={t('reasonHint')} required>
            <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
          </Field>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setDialogue(null)}>
              {t('cancel')}
            </Button>
            <Button
              variant="primary"
              disabled={pending || reason.trim().length < 3}
              onClick={() => dialogue && accept(dialogue.pair)}
            >
              {t('acceptDifference')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <Dialog open={dialogue?.kind === 'bill'} onOpenChange={(o) => !o && setDialogue(null)}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('enterBillTitle')}</DialogTitle>
            <DialogDescription>
              {t('enterBillText', { company: name(dialogue?.pair.sellerId ?? null) })}
            </DialogDescription>
          </DialogHeader>
          <Field id="ic-date" label={t('invoiceDate')} required>
            <Input type="date" value={billDate} onChange={(e) => setBillDate(e.target.value)} />
          </Field>
          <Field id="ic-account" label={t('account')} required>
            <select className={controlClass} value={accountId} onChange={(e) => setAccountId(e.target.value)}>
              <option value="" />
              {worklist.expenseAccounts.map((a) => (
                <option key={a.id} value={a.id}>
                  {a.code} · {locale === 'ar' ? a.nameAr : a.nameEn}
                </option>
              ))}
            </select>
          </Field>
          <Field id="ic-tax" label={t('taxCode')} required>
            <select className={controlClass} value={taxCode} onChange={(e) => setTaxCode(e.target.value)}>
              <option value="" />
              {worklist.taxCodes.map((a) => (
                <option key={a.key} value={a.key}>
                  {locale === 'ar' ? a.nameAr : a.nameEn}
                </option>
              ))}
            </select>
          </Field>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setDialogue(null)}>
              {t('cancel')}
            </Button>
            <Button
              variant="primary"
              disabled={pending || !accountId || !taxCode || !billDate}
              onClick={() => dialogue && enterBill(dialogue.pair)}
            >
              {t('enterBill')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
