'use client';
import { formatDate } from '@algonova/i18n';
import { Button, EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import Link from 'next/link';
import { Banknote, Plus, Undo2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PaymentRow } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { ReasonDialog, useAct, useLocalName } from '../fin/ui';

const methodKey = {
  bank_transfer: 'mTransfer',
  cash: 'mCash',
  cheque: 'mCheque',
  card: 'mCard',
  other: 'mOther',
} as const;

/** Supplier payments (payables.md §3.3): every payment as a card, chips that filter, reverse with a reason. */
export function PaymentsView({ data }: { data: PaymentRow[] | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<PaymentRow['status'] | null>(null);
  const [reversing, setReversing] = React.useState<PaymentRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const n = (s: PaymentRow['status']) => data.filter((p) => p.status === s).length;
  const shown = data.filter((p) => (filter ? p.status === filter : true));
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('paymentsTitle')}
        description={t('paymentsText')}
        actions={
          <Button variant="primary" asChild>
            <Link href="/payments/run">
              <Plus aria-hidden="true" />
              {t('payRunOpen')}
            </Link>
          </Button>
        }
      />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={data.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        <Chip
          label={t('psRecorded')}
          count={n('recorded')}
          active={filter === 'recorded'}
          onClick={() => setFilter(filter === 'recorded' ? null : 'recorded')}
        />
        <Chip
          label={t('psReversed')}
          count={n('reversed')}
          active={filter === 'reversed'}
          onClick={() => setFilter(filter === 'reversed' ? null : 'reversed')}
        />
      </div>
      {data.length === 0 ? (
        <EmptyState icon={Banknote} title={t('paymentsNone')} text={t('paymentsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('paymentsTitle')}>
          {shown.map((p) => (
            <li key={p.id}>
              <WorkCard title={`${p.number} · ${name(p.supplierEn, p.supplierAr)}`}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">{money(p.amount, p.currency)}</span>
                    <StatusPill tone={p.status === 'recorded' ? 'success' : 'neutral'}>
                      {t(p.status === 'recorded' ? 'psRecorded' : 'psReversed')}
                    </StatusPill>
                  </div>
                  <p className="text-ink-muted">
                    {formatDate(p.date, { locale })} ·{' '}
                    {t(methodKey[p.method as keyof typeof methodKey] ?? 'mOther')}
                    {p.reference ? ` · ${p.reference}` : ''}
                  </p>
                  {p.status === 'recorded' ? (
                    <div>
                      <Button size="sm" variant="soft" onClick={() => setReversing(p)}>
                        <Undo2 aria-hidden="true" />
                        {t('reverse')}
                      </Button>
                    </div>
                  ) : null}
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <ReasonDialog
        open={reversing !== null}
        title={t('reversePaymentTitle', { number: reversing?.number ?? '' })}
        text={t('reversePaymentText')}
        label={t('reason')}
        confirm={t('reverse')}
        pending={pending}
        onClose={() => setReversing(null)}
        onConfirm={(reason) =>
          reversing &&
          act(
            'reversePayment',
            { paymentId: reversing.id, reason },
            t('reversed'),
            (r) => r.ok && setReversing(null),
          )
        }
      />
    </div>
  );
}
