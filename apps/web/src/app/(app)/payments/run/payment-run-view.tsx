'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  Checkbox,
  EmptyState,
  Field,
  Input,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
  useToast,
} from '@algonova/ui';
import { Banknote } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PaymentRunData, RunBill } from '../../../../lib/finance-forms';
import { usePreferences } from '../../../providers';
import { Chip, useMoney } from '../../consolidation/shared';
import { financeAction } from '../../fin/actions';
import { SelectField, fromUnits, toUnits, useLocalText } from '../../fin/form-ui';
import { sumByCurrency, todayRiyadh, useLocalName } from '../../fin/ui';

const addDays = (d: string, n: number) => {
  const x = new Date(`${d}T00:00:00Z`);
  x.setUTCDate(x.getUTCDate() + n);
  return x.toISOString().slice(0, 10);
};
const METHODS = ['bank_transfer', 'cheque', 'cash', 'card', 'other'] as const;
const methodKey = {
  bank_transfer: 'mTransfer',
  cash: 'mCash',
  cheque: 'mCheque',
  card: 'mCard',
  other: 'mOther',
} as const;

interface Group {
  key: string;
  supplierId: string;
  supplierEn: string;
  supplierAr: string;
  currency: string;
  bills: RunBill[];
}

/**
 * The payment run (payables.md §3.3): pick what is due, choose the bank per currency, and pay. Each supplier and
 * currency is one payment (`ap.payment.record`) allocated to its bills (`ap.payment.allocate`); nothing else is
 * written. A run record with approval is not built; every payment is audited on its own.
 */
export function PaymentRunView({ data }: { data: PaymentRunData | null }) {
  const t = useTranslations('financeScreens');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const money = useMoney();
  const name = useLocalName();
  const text = useLocalText();
  const [pending, startTransition] = React.useTransition();
  const [dueBy, setDueBy] = React.useState(() => addDays(todayRiyadh(), 7));
  const [payDate, setPayDate] = React.useState(todayRiyadh());
  const [method, setMethod] = React.useState<(typeof METHODS)[number]>('bank_transfer');
  const [reference, setReference] = React.useState('');
  const [picked, setPicked] = React.useState<Set<string>>(new Set());
  const [bankFor, setBankFor] = React.useState<Record<string, string>>({});
  const [overdueOnly, setOverdueOnly] = React.useState(false);
  const [done, setDone] = React.useState<{ ok: number; failed: string[] } | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;

  const today = data.today;
  const due = data.bills.filter((b) => b.dueDate <= dueBy && (!overdueOnly || b.dueDate < today));
  const groups: Group[] = [];
  for (const b of due) {
    const key = `${b.supplierId}|${b.currency}`;
    let g = groups.find((x) => x.key === key);
    if (!g) {
      g = {
        key,
        supplierId: b.supplierId,
        supplierEn: b.supplierEn,
        supplierAr: b.supplierAr,
        currency: b.currency,
        bills: [],
      };
      groups.push(g);
    }
    g.bills.push(b);
  }
  const chosen = due.filter((b) => picked.has(b.id));
  const totals = sumByCurrency(chosen.map((b) => ({ amount: b.outstanding, currency: b.currency })));
  const bankOf = (currency: string) =>
    bankFor[currency] ?? data.banks.find((x) => x.currency === currency)?.id;
  const payable = chosen.filter((b) => bankOf(b.currency));
  const missing = [...new Set(chosen.filter((b) => !bankOf(b.currency)).map((b) => b.currency))];
  const toggle = (id: string, on: boolean) =>
    setPicked((p) => {
      const n = new Set(p);
      if (on) n.add(id);
      else n.delete(id);
      return n;
    });
  const overdueCount = data.bills.filter((b) => b.dueDate < today).length;

  const pay = () =>
    startTransition(async () => {
      let ok = 0;
      const failed: string[] = [];
      const paid = new Set<string>();
      for (const g of groups) {
        const bills = payable.filter((b) => b.supplierId === g.supplierId && b.currency === g.currency);
        if (bills.length === 0) continue;
        const amount = fromUnits(bills.reduce((a, b) => a + (toUnits(b.outstanding) ?? 0n), 0n));
        const rec = await financeAction(
          'recordPayment',
          {
            supplierId: g.supplierId,
            paymentDate: payDate,
            amount,
            currency: g.currency,
            method,
            bankAccountId: bankOf(g.currency),
            reference: reference.trim() || undefined,
          },
          crypto.randomUUID(),
        );
        const id = rec.ok ? (rec.data as { id?: string } | undefined)?.id : undefined;
        const alloc = id
          ? await financeAction(
              'allocatePayment',
              {
                paymentId: id,
                allocatedOn: payDate,
                allocations: bills.map((b) => ({ billId: b.id, amount: b.outstanding })),
              },
              crypto.randomUUID(),
            )
          : rec;
        if (alloc.ok) {
          ok++;
          for (const b of bills) paid.add(b.id);
        } else
          failed.push(
            `${name(g.supplierEn, g.supplierAr)}: ${te((alloc.code ?? 'failed') as 'failed')}${alloc.message ? ` (${alloc.message})` : ''}`,
          );
      }
      setDone({ ok, failed });
      toast(
        failed.length === 0
          ? { title: t('runDone', { count: ok }), tone: 'success' }
          : { title: t('runPartial', { ok, failed: failed.length }), tone: 'error' },
      );
      setPicked((p) => new Set([...p].filter((id) => !paid.has(id))));
    });

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('payRunTitle')}
        description={t('payRunText')}
        actions={
          <Button variant="ghost" asChild>
            <Link href="/payments">{t('payRunBack')}</Link>
          </Button>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('payRunDue')}
          value={
            sumByCurrency(due.map((b) => ({ amount: b.outstanding, currency: b.currency })))
              .map((x) => money(x.amount, x.currency))
              .join(' · ') || '—'
          }
          deltaText={t('billsCount', { count: due.length })}
        />
        <KpiCard
          label={t('payRunSelected')}
          value={totals.map((x) => money(x.amount, x.currency)).join(' · ') || '—'}
          tone={chosen.length > 0 ? 'success' : undefined}
          deltaText={t('billsCount', { count: chosen.length })}
        />
      </WorkspaceGrid>

      <WorkCard title={t('payRunSettings')}>
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-4">
          <Field id="run-due" label={t('payRunDueBy')} hint={t('payRunDueByHint')}>
            <Input type="date" value={dueBy} onChange={(e) => setDueBy(e.target.value)} />
          </Field>
          <Field id="run-date" label={t('payRunDate')} required>
            <Input type="date" value={payDate} onChange={(e) => setPayDate(e.target.value)} />
          </Field>
          <SelectField
            id="run-method"
            label={t('payRunMethod')}
            blank={false}
            required
            value={method}
            onChange={(v) => setMethod(v as (typeof METHODS)[number])}
            choices={METHODS.map((m) => ({ value: m, label: t(methodKey[m]) }))}
          />
          <Field id="run-ref" label={t('payRunReference')}>
            <Input value={reference} onChange={(e) => setReference(e.target.value)} />
          </Field>
        </div>
      </WorkCard>

      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={data.bills.filter((b) => b.dueDate <= dueBy).length}
          active={!overdueOnly}
          onClick={() => setOverdueOnly(false)}
        />
        <Chip
          label={t('chipOverdue')}
          count={overdueCount}
          active={overdueOnly}
          onClick={() => setOverdueOnly(!overdueOnly)}
        />
        <Chip
          label={t('payRunPickAll')}
          active={due.length > 0 && chosen.length === due.length}
          onClick={() => setPicked(chosen.length === due.length ? new Set() : new Set(due.map((b) => b.id)))}
        />
      </div>

      {groups.length === 0 ? (
        <EmptyState icon={Banknote} title={t('payRunNone')} text={t('payRunNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('payRunTitle')}>
          {groups.map((g) => {
            const banks = data.banks.filter((b) => b.currency === g.currency);
            const sel = g.bills.filter((b) => picked.has(b.id));
            return (
              <li key={g.key}>
                <WorkCard title={name(g.supplierEn, g.supplierAr)}>
                  <div className="flex flex-col gap-3 text-sm">
                    <ul className="flex flex-col gap-2">
                      {g.bills.map((b) => (
                        <li key={b.id} className="flex items-center justify-between gap-3">
                          <label className="flex items-center gap-2">
                            <Checkbox
                              checked={picked.has(b.id)}
                              onCheckedChange={(c) => toggle(b.id, c === true)}
                              aria-label={b.number}
                            />
                            <span className="font-semibold">{b.number}</span>
                            <span className="text-ink-muted">{formatDate(b.dueDate, { locale })}</span>
                            {b.dueDate < today ? (
                              <StatusPill tone="danger">{t('chipOverdue')}</StatusPill>
                            ) : null}
                          </label>
                          <span className="num font-semibold">{money(b.outstanding, b.currency)}</span>
                        </li>
                      ))}
                    </ul>
                    {sel.length > 0 ? (
                      <SelectField
                        id={`bank-${g.key}`}
                        label={t('payFrom')}
                        blank={false}
                        value={bankOf(g.currency) ?? ''}
                        onChange={(v) => setBankFor((m) => ({ ...m, [g.currency]: v }))}
                        choices={banks.map((b) => ({ value: b.id, label: text(b) }))}
                        hint={
                          banks.length === 0 ? t('noBankInCurrency', { currency: g.currency }) : undefined
                        }
                      />
                    ) : null}
                  </div>
                </WorkCard>
              </li>
            );
          })}
        </ul>
      )}

      {done ? (
        <WorkCard title={t('payRunResult')}>
          <p className="text-sm text-ink">{t('runDone', { count: done.ok })}</p>
          {done.failed.map((f) => (
            <p key={f} className="text-sm text-danger">
              {f}
            </p>
          ))}
          <Button variant="soft" asChild className="mt-3">
            <Link href="/payments">{t('payRunSeePayments')}</Link>
          </Button>
        </WorkCard>
      ) : null}

      <div className="flex flex-wrap items-center justify-end gap-3">
        {missing.length > 0 ? (
          <span className="text-sm text-danger">{t('payRunNoBank', { currency: missing.join(', ') })}</span>
        ) : null}
        <Button variant="primary" disabled={pending || payable.length === 0} onClick={pay}>
          <Banknote aria-hidden="true" />
          {t('payRunPay', { count: payable.length })}
        </Button>
      </div>
    </div>
  );
}
