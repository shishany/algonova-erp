'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  Field,
  Input,
  PageHeader,
  StatusPill,
  WorkCard,
  useToast,
} from '@algonova/ui';
import { Banknote } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BillDetail } from '../../../../lib/finance-screens';
import { usePreferences } from '../../../providers';
import { useMoney } from '../../consolidation/shared';
import { financeAction } from '../../fin/actions';
import { todayRiyadh, useLocalName } from '../../fin/ui';
import { billStatusKey, billTone } from '../bills-view';

const METHODS = ['bank_transfer', 'cash', 'cheque', 'card', 'other'] as const;
const methodKey = {
  bank_transfer: 'mTransfer',
  cash: 'mCash',
  cheque: 'mCheque',
  card: 'mCard',
  other: 'mOther',
} as const;

/** One bill (payables.md §3.1, §3.3): header, lines, payments, and the "Pay" action. */
export function BillView({ detail }: { detail: BillDetail }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const te = useTranslations('errors');
  const { toast } = useToast();
  const [pending, start] = React.useTransition();
  const { bill: b } = detail;
  const remaining = (Number(b.total) - Number(b.paid)).toFixed(4);
  const payable = (b.status === 'approved' || b.status === 'partly_paid') && b.kind === 'bill';
  const banks = detail.banks.filter((x) => x.currency === b.currency);
  const [paying, setPaying] = React.useState(false);
  const [amount, setAmount] = React.useState(remaining);
  const [date, setDate] = React.useState(todayRiyadh());
  const [method, setMethod] = React.useState<(typeof METHODS)[number]>('bank_transfer');
  const [bank, setBank] = React.useState(banks[0]?.id ?? '');
  const [reference, setReference] = React.useState('');

  // Paying is two commands: record the payment, then allocate it to this bill (payables.md §3.3).
  const pay = () =>
    start(async () => {
      const made = await financeAction(
        'recordPayment',
        {
          supplierId: b.supplierId,
          paymentDate: date,
          amount,
          currency: b.currency,
          method,
          bankAccountId: bank,
          reference: reference || undefined,
        },
        crypto.randomUUID(),
      );
      if (!made.ok) {
        toast({ title: te((made.code ?? 'failed') as 'failed'), description: made.message, tone: 'error' });
        return;
      }
      const paymentId = (made.data as { id: string }).id;
      const allocated = await financeAction(
        'allocatePayment',
        {
          paymentId,
          allocatedOn: date,
          allocations: [{ billId: b.id, amount: Math.min(Number(amount), Number(remaining)).toFixed(4) }],
        },
        crypto.randomUUID(),
      );
      toast(
        allocated.ok
          ? { title: t('paid'), tone: 'success' }
          : {
              title: te((allocated.code ?? 'failed') as 'failed'),
              description: allocated.message,
              tone: 'error',
            },
      );
      setPaying(false);
    });

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={`${t('bill')} ${b.number}`}
        description={name(b.supplierEn, b.supplierAr)}
        actions={
          <>
            <StatusPill tone={billTone[b.status]}>{t(billStatusKey[b.status])}</StatusPill>
            {payable ? (
              <Button variant="next" onClick={() => setPaying(true)}>
                <Banknote aria-hidden="true" />
                {t('pay')}
              </Button>
            ) : null}
          </>
        }
      />
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        <WorkCard title={t('amounts')}>
          <dl className="grid grid-cols-2 gap-3 text-sm">
            <div>
              <dt className="text-ink-muted">{t('net')}</dt>
              <dd className="num font-semibold">{money(b.net, b.currency)}</dd>
            </div>
            <div>
              <dt className="text-ink-muted">{t('tax')}</dt>
              <dd className="num font-semibold">{money(b.tax, b.currency)}</dd>
            </div>
            <div>
              <dt className="text-ink-muted">{t('total')}</dt>
              <dd className="num font-semibold">{money(b.total, b.currency)}</dd>
            </div>
            <div>
              <dt className="text-ink-muted">{t('remaining')}</dt>
              <dd className="num font-semibold">{money(remaining, b.currency)}</dd>
            </div>
          </dl>
        </WorkCard>
        <WorkCard title={t('dates')}>
          <dl className="grid grid-cols-2 gap-3 text-sm">
            <div>
              <dt className="text-ink-muted">{t('invoiceDate')}</dt>
              <dd className="num font-semibold">{formatDate(b.invoiceDate, { locale })}</dd>
            </div>
            <div>
              <dt className="text-ink-muted">{t('due')}</dt>
              <dd className="num font-semibold">{formatDate(b.dueDate, { locale })}</dd>
            </div>
            <div>
              <dt className="text-ink-muted">{t('supplierInvoice')}</dt>
              <dd className="num font-semibold">{b.supplierInvoiceNo ?? '—'}</dd>
            </div>
          </dl>
        </WorkCard>
        <WorkCard title={t('payments')}>
          {detail.payments.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('noPaymentsYet')}</p>
          ) : (
            <ul className="flex flex-col gap-2 text-sm">
              {detail.payments.map((p) => (
                <li key={p.paymentId} className="flex items-center justify-between gap-2">
                  <span className="num">
                    {p.number} · {formatDate(p.date, { locale })}
                  </span>
                  <span className="num font-semibold">{money(p.amount, b.currency)}</span>
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
      </div>
      <WorkCard title={t('lines')}>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-ink-muted">
                <th className="py-2 pe-4 text-start font-semibold">{t('description')}</th>
                <th className="py-2 pe-4 text-start font-semibold">{t('account')}</th>
                <th className="py-2 pe-4 text-end font-semibold">{t('net')}</th>
                <th className="py-2 text-end font-semibold">{t('tax')}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-line-soft">
              {detail.lines.map((l) => (
                <tr key={l.lineNo}>
                  <td className="py-2 pe-4">{l.description}</td>
                  <td className="py-2 pe-4">{name(l.accountEn, l.accountAr)}</td>
                  <td className="num py-2 pe-4 text-end">{money(l.net, b.currency)}</td>
                  <td className="num py-2 text-end">{money(l.taxAmount, b.currency)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </WorkCard>
      <Link href="/bills" className="text-sm font-semibold text-link hover:underline">
        {t('backToBills')}
      </Link>

      <Dialog open={paying} onOpenChange={setPaying}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('payTitle', { number: b.number })}</DialogTitle>
          </DialogHeader>
          <div className="flex flex-col gap-3">
            <Field id="pay-amount" label={t('amount')} required>
              <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
            </Field>
            <Field id="pay-date" label={t('paymentDate')} required>
              <Input type="date" value={date} onChange={(e) => setDate(e.target.value)} />
            </Field>
            <Field id="pay-method" label={t('method')} required>
              <select
                className="h-10 w-full rounded-control border border-line-control bg-card px-3 text-sm"
                value={method}
                onChange={(e) => setMethod(e.target.value as typeof method)}
              >
                {METHODS.map((m) => (
                  <option key={m} value={m}>
                    {t(methodKey[m])}
                  </option>
                ))}
              </select>
            </Field>
            <Field
              id="pay-bank"
              label={t('payFrom')}
              required
              hint={banks.length === 0 ? t('noBankInCurrency', { currency: b.currency }) : undefined}
            >
              <select
                className="h-10 w-full rounded-control border border-line-control bg-card px-3 text-sm"
                value={bank}
                onChange={(e) => setBank(e.target.value)}
              >
                {banks.map((x) => (
                  <option key={x.id} value={x.id}>
                    {name(x.nameEn, x.nameAr)}
                  </option>
                ))}
              </select>
            </Field>
            <Field id="pay-ref" label={t('reference')}>
              <Input value={reference} onChange={(e) => setReference(e.target.value)} />
            </Field>
          </div>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setPaying(false)}>
              {t('cancel')}
            </Button>
            <Button variant="primary" disabled={pending || !bank || Number(amount) <= 0} onClick={pay}>
              {t('pay')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
