'use client';
import { Button, EmptyState, Field, Input, PageHeader, Textarea, WorkCard } from '@algonova/ui';
import { Plus, Trash2 } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { InvoiceFormData } from '../../../../lib/finance-forms';
import { useMoney } from '../../consolidation/shared';
import { SelectField, fromUnits, lineAmounts, useLocalText } from '../../fin/form-ui';
import { todayRiyadh, useAct } from '../../fin/ui';

interface Line {
  description: string;
  quantity: string;
  unitPrice: string;
  discount: string;
  taxCode: string;
  costCentreId: string;
}
const blank = (taxCode: string): Line => ({
  description: '',
  quantity: '1',
  unitPrice: '',
  discount: '0',
  taxCode,
  costCentreId: '',
});

/** New customer invoice (invoicing-and-receivables.md §3.1), the mirror of the bill form: the ledger's posting rules choose the revenue account, so a line names none. Totals are exact. */
export function InvoiceForm({ data }: { data: InvoiceFormData | null }) {
  const t = useTranslations('financeScreens');
  const router = useRouter();
  const money = useMoney();
  const text = useLocalText();
  const { act, pending } = useAct();
  const [customer, setCustomer] = React.useState('');
  const [issueDate, setIssueDate] = React.useState(todayRiyadh());
  const [supplyDate, setSupplyDate] = React.useState('');
  const [businessLine, setBusinessLine] = React.useState('');
  const [dueDate, setDueDate] = React.useState('');
  const [currency, setCurrency] = React.useState(data?.baseCurrency ?? 'SAR');
  const [memo, setMemo] = React.useState('');
  const defaultTax = (data?.taxCodes.find((x) => x.key.includes('standard')) ?? data?.taxCodes[0])?.key ?? '';
  const [lines, setLines] = React.useState<Line[]>([blank(defaultTax)]);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const rateOf = (key: string) => data.taxCodes.find((x) => x.key === key)?.rate ?? '0';
  const amounts = lines.map((l) => lineAmounts(l.quantity, l.unitPrice, l.discount, rateOf(l.taxCode)));
  const sum = (pick: 'net' | 'tax' | 'total') => amounts.reduce((a, x) => a + (x ? x[pick] : 0n), 0n);
  const valid =
    customer !== '' &&
    issueDate !== '' &&
    lines.every(
      (l, i) =>
        l.description.trim() !== '' &&
        l.taxCode !== '' &&
        amounts[i] !== null &&
        Number(l.unitPrice) >= 0 &&
        l.unitPrice !== '',
    );
  const set = (i: number, patch: Partial<Line>) =>
    setLines((ls) => ls.map((l, j) => (j === i ? { ...l, ...patch } : l)));

  const save = () =>
    act(
      'issueInvoice',
      {
        customerId: customer,
        issueDate,
        supplyDate: supplyDate || undefined,
        dueDate: dueDate || undefined,
        businessLineId: businessLine || undefined,
        currency,
        memo: memo.trim() || undefined,
        lines: lines.map((l) => ({
          description: l.description.trim(),
          quantity: l.quantity,
          unitPrice: l.unitPrice,
          discount: l.discount || '0',
          taxCode: l.taxCode,
          costCentreId: l.costCentreId || undefined,
        })),
      },
      t('invSaved'),
      (r) => {
        const id = r.ok ? (r.data as { id?: string } | undefined)?.id : undefined;
        if (id) router.push(`/invoices/${id}`);
      },
    );

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('invNewTitle')}
        description={t('invNewText')}
        actions={
          <Button variant="ghost" asChild>
            <Link href="/invoices">{t('cancel')}</Link>
          </Button>
        }
      />
      <WorkCard title={t('invHeader')}>
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-3">
          <SelectField
            id="inv-customer"
            label={t('fCustomer')}
            required
            value={customer}
            onChange={setCustomer}
            choices={data.customers.map((s) => ({ value: s.id, label: text(s) }))}
          />
          <SelectField
            id="inv-bl"
            label={t('fBusinessLine')}
            value={businessLine}
            onChange={setBusinessLine}
            choices={data.businessLines.map((b) => ({ value: b.id, label: text(b) }))}
          />
          <SelectField
            id="inv-currency"
            label={t('fCurrency')}
            required
            blank={false}
            value={currency}
            onChange={setCurrency}
            choices={data.currencies.map((c) => ({ value: c, label: c }))}
            hint={currency !== data.baseCurrency ? t('fRateNote', { base: data.baseCurrency }) : undefined}
          />
          <Field id="inv-date" label={t('fIssueDate')} required>
            <Input type="date" value={issueDate} onChange={(e) => setIssueDate(e.target.value)} />
          </Field>
          <Field id="inv-supply" label={t('fSupplyDate')} hint={t('fSupplyHint')}>
            <Input type="date" value={supplyDate} onChange={(e) => setSupplyDate(e.target.value)} />
          </Field>
          <Field id="inv-due" label={t('fDueDate')} hint={t('fDueHintCustomer')}>
            <Input type="date" value={dueDate} onChange={(e) => setDueDate(e.target.value)} />
          </Field>
          <Field id="inv-memo" label={t('fMemo')}>
            <Textarea rows={1} value={memo} onChange={(e) => setMemo(e.target.value)} />
          </Field>
        </div>
      </WorkCard>

      <ul className="flex flex-col gap-4" aria-label={t('fLines')}>
        {lines.map((l, i) => (
          <li key={i}>
            <WorkCard title={t('fLineN', { n: i + 1 })}>
              <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-4">
                <Field id={`l${i}-desc`} label={t('fDescription')} required className="xl:col-span-2">
                  <Input value={l.description} onChange={(e) => set(i, { description: e.target.value })} />
                </Field>
                <SelectField
                  id={`l${i}-cc`}
                  label={t('fCostCentre')}
                  value={l.costCentreId}
                  onChange={(v) => set(i, { costCentreId: v })}
                  choices={data.costCentres.map((a) => ({ value: a.id, label: text(a) }))}
                />
                <Field id={`l${i}-qty`} label={t('fQuantity')} required>
                  <Input
                    inputMode="decimal"
                    className="num"
                    value={l.quantity}
                    onChange={(e) => set(i, { quantity: e.target.value })}
                  />
                </Field>
                <Field id={`l${i}-price`} label={t('fUnitPrice')} required>
                  <Input
                    inputMode="decimal"
                    className="num"
                    value={l.unitPrice}
                    onChange={(e) => set(i, { unitPrice: e.target.value })}
                  />
                </Field>
                <Field id={`l${i}-disc`} label={t('fDiscount')}>
                  <Input
                    inputMode="decimal"
                    className="num"
                    value={l.discount}
                    onChange={(e) => set(i, { discount: e.target.value })}
                  />
                </Field>
                <SelectField
                  id={`l${i}-tax`}
                  label={t('fTaxCode')}
                  required
                  blank={false}
                  value={l.taxCode}
                  onChange={(v) => set(i, { taxCode: v })}
                  choices={data.taxCodes.map((x) => ({
                    value: x.key,
                    label: `${text({ en: x.en, ar: x.ar })} · ${Number(x.rate)}%`,
                  }))}
                />
              </div>
              <div className="mt-3 flex flex-wrap items-center justify-between gap-2 text-sm">
                <span className="num text-ink-muted">
                  {amounts[i]
                    ? `${t('fNet')} ${money(fromUnits(amounts[i].net), currency)} · ${t('fTax')} ${money(fromUnits(amounts[i].tax), currency)}`
                    : '—'}
                </span>
                {lines.length > 1 ? (
                  <Button
                    size="sm"
                    variant="ghost"
                    onClick={() => setLines((ls) => ls.filter((_, j) => j !== i))}
                  >
                    <Trash2 aria-hidden="true" />
                    {t('fRemoveLine')}
                  </Button>
                ) : null}
              </div>
            </WorkCard>
          </li>
        ))}
      </ul>
      <div>
        <Button variant="soft" onClick={() => setLines((ls) => [...ls, blank(defaultTax)])}>
          <Plus aria-hidden="true" />
          {t('fAddLine')}
        </Button>
      </div>

      <WorkCard title={t('fTotals')}>
        <dl className="grid grid-cols-3 gap-4 text-sm">
          <div>
            <dt className="text-ink-muted">{t('fNet')}</dt>
            <dd className="num text-lg font-semibold">{money(fromUnits(sum('net')), currency)}</dd>
          </div>
          <div>
            <dt className="text-ink-muted">{t('fTax')}</dt>
            <dd className="num text-lg font-semibold">{money(fromUnits(sum('tax')), currency)}</dd>
          </div>
          <div>
            <dt className="text-ink-muted">{t('total')}</dt>
            <dd className="num text-lg font-semibold">{money(fromUnits(sum('total')), currency)}</dd>
          </div>
        </dl>
        <p className="mt-3 text-xs text-ink-muted">{t('fTotalsNote')}</p>
      </WorkCard>
      <div className="flex justify-end gap-2">
        <Button variant="ghost" asChild>
          <Link href="/invoices">{t('cancel')}</Link>
        </Button>
        <Button variant="primary" disabled={pending || !valid} onClick={save}>
          {t('fSaveInvoice')}
        </Button>
      </div>
    </div>
  );
}
