'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  EmptyState,
  Field,
  Input,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
} from '@algonova/ui';
import { Wallet } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BankAccount, ClaimRow, CustodyRow } from '../../../lib/finance-screens';
import { useMoney } from '../consolidation/shared';
import { sumByCurrency, todayRiyadh, useAct, useLocalName } from '../fin/ui';

/** Custody and petty cash (payables.md §3.5, §7): one card per holder with the balance against the limit. */
export function CustodyView({
  data,
}: {
  data: { custody: CustodyRow[]; claims: ClaimRow[]; banks: BankAccount[] } | null;
}) {
  const t = useTranslations('financeScreens');
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [funding, setFunding] = React.useState<CustodyRow | null>(null);
  const [amount, setAmount] = React.useState('');
  const [from, setFrom] = React.useState('');
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const active = data.custody.filter((c) => c.state === 'active');
  const full = (c: CustodyRow) => Math.min(100, Math.round((Number(c.balance) / Number(c.limit)) * 100));
  const banks = funding ? data.banks.filter((b) => b.currency === funding.currency) : [];
  const total =
    sumByCurrency(active.map((c) => ({ amount: c.balance, currency: c.currency })))
      .map((x) => money(x.amount, x.currency))
      .join(' · ') || '—';
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('custodyTitle')} description={t('custodyText')} />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiCustodyHeld')}
          value={total}
          deltaText={t('custodyCount', { count: active.length })}
        />
      </WorkspaceGrid>
      {data.custody.length === 0 ? (
        <EmptyState icon={Wallet} title={t('custodyNone')} text={t('custodyNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('custodyTitle')}>
          {data.custody.map((c) => (
            <li key={c.id}>
              <WorkCard title={name(c.holderEn, c.holderAr)}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">{money(c.balance, c.currency)}</span>
                    <StatusPill tone={c.state === 'active' ? 'success' : 'neutral'}>
                      {t(c.state === 'active' ? 'custActive' : 'custClosed')}
                    </StatusPill>
                  </div>
                  <div
                    role="progressbar"
                    aria-valuenow={full(c)}
                    aria-valuemin={0}
                    aria-valuemax={100}
                    aria-label={t('custodyUsed')}
                    className="h-2 overflow-hidden rounded-pill bg-hover"
                  >
                    <div className="h-full bg-primary" style={{ inlineSize: `${full(c)}%` }} />
                  </div>
                  <p className="text-ink-muted">
                    {t('custodyLimit', { amount: money(c.limit, c.currency) })}
                  </p>
                  {c.state === 'active' ? (
                    <div>
                      <Button
                        size="sm"
                        variant="next"
                        onClick={() => {
                          setFunding(c);
                          setAmount('');
                          setFrom('');
                        }}
                      >
                        {t('fund')}
                      </Button>
                    </div>
                  ) : null}
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <Dialog open={funding !== null} onOpenChange={(o) => !o && setFunding(null)}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>
              {t('fundTitle', { name: funding ? name(funding.holderEn, funding.holderAr) : '' })}
            </DialogTitle>
          </DialogHeader>
          <div className="flex flex-col gap-3">
            <Field id="fund-amount" label={t('amount')} required>
              <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
            </Field>
            <Field
              id="fund-from"
              label={t('payFrom')}
              required
              hint={
                banks.length === 0 ? t('noBankInCurrency', { currency: funding?.currency ?? '' }) : undefined
              }
            >
              <select
                className="h-10 w-full rounded-control border border-line-control bg-card px-3 text-sm"
                value={from}
                onChange={(e) => setFrom(e.target.value)}
              >
                <option value="">—</option>
                {banks.map((b) => (
                  <option key={b.bankId} value={b.bankId}>
                    {name(b.nameEn, b.nameAr)}
                  </option>
                ))}
              </select>
            </Field>
          </div>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setFunding(null)}>
              {t('cancel')}
            </Button>
            <Button
              variant="primary"
              disabled={pending || !from || Number(amount) <= 0}
              onClick={() =>
                funding &&
                act(
                  'fundCustody',
                  { custodyId: funding.id, fundedOn: todayRiyadh(), amount, fromAccountId: from },
                  t('funded'),
                  (r) => r.ok && setFunding(null),
                )
              }
            >
              {t('fund')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
