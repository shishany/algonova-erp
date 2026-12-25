'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  EmptyState,
  Field,
  Input,
  KpiCard,
  PageHeader,
  StatusPill,
  Textarea,
  WorkCard,
  WorkspaceGrid,
  type StatusTone,
} from '@algonova/ui';
import { HandCoins } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CollectionAccountPage } from '../../../../lib/credit-screens';
import { usePreferences } from '../../../providers';
import { useMoney } from '../../consolidation/shared';
import { classTone, useClassLabel, FormDialog, isAmount, isDate } from '../../fin/credit-ui';
import { SelectField } from '../../fin/form-ui';
import { ReasonDialog, todayRiyadh, useAct, useLocalName } from '../../fin/ui';
import { accountKey, accountTone, actionKey, useOverdueText, useStepLabel } from '../collections-view';

const CHANNELS = ['call', 'email', 'visit', 'message', 'note'] as const;
const channelKey = {
  call: 'chCall',
  email: 'chEmail',
  visit: 'chVisit',
  message: 'chMessage',
  note: 'chNote',
} as const;
const promiseTone: Record<string, StatusTone> = {
  open: 'info',
  kept: 'success',
  partly_kept: 'warning',
  broken: 'danger',
  cancelled: 'neutral',
};
const promiseKey = {
  open: 'prOpen',
  kept: 'prKept',
  partly_kept: 'prPartly',
  broken: 'prBroken',
  cancelled: 'prCancelled',
} as const;
const disputeKey = {
  open: 'dsOpen',
  in_review: 'dsReview',
  awaiting_customer: 'dsAwaiting',
  resolved: 'dsResolved',
  closed: 'dsClosed',
} as const;

type Dialogs = null | 'contact' | 'promise' | 'dispute' | 'hold' | 'assign' | 'refer';

/** The collection account page (collections-and-disputes.md §7): what is owed, what was done, what comes next. */
export function AccountView({ data }: { data: CollectionAccountPage }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const overdueText = useOverdueText();
  const step = useStepLabel();
  const classLabel = useClassLabel();
  const { act, pending } = useAct();
  const a = data.account;
  const [dialog, setDialog] = React.useState<Dialogs>(null);
  const [channel, setChannel] = React.useState<(typeof CHANNELS)[number]>('call');
  const [summary, setSummary] = React.useState('');
  const [outcome, setOutcome] = React.useState('');
  const [nextOn, setNextOn] = React.useState('');
  const [dueOn, setDueOn] = React.useState('');
  const [amount, setAmount] = React.useState('');
  const [currency, setCurrency] = React.useState(data.overdue[0]?.currency ?? 'SAR');
  const [promisedBy, setPromisedBy] = React.useState('');
  const [reasonCode, setReasonCode] = React.useState('');
  const [invoiceId, setInvoiceId] = React.useState('');
  const [description, setDescription] = React.useState('');
  const [until, setUntil] = React.useState('');
  const [collector, setCollector] = React.useState('');
  const [text, setText] = React.useState('');
  const [skipping, setSkipping] = React.useState<string | null>(null);
  const close = () => {
    setDialog(null);
    setSummary('');
    setText('');
    setDescription('');
    setAmount('');
  };
  const invoice = data.invoices.find((i) => i.id === invoiceId);
  const hasOpenPromise = data.promises.some((p) => p.state === 'open');
  const next = a?.nextAction;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={name(data.customerEn, data.customerAr)}
        description={t('accountText', { date: formatDate(data.today, { locale }) })}
        breadcrumb={
          <Link href="/collections" className="text-sm text-link hover:text-link-hover hover:underline">
            {t('collectionsTitle')}
          </Link>
        }
        actions={
          <>
            <Button variant="next" onClick={() => setDialog('contact')}>
              {t('recordContact')}
            </Button>
            <Button variant="soft" onClick={() => setDialog('promise')} disabled={data.invoices.length === 0}>
              {t('recordPromise')}
            </Button>
            <Button variant="soft" onClick={() => setDialog('dispute')} disabled={data.invoices.length === 0}>
              {t('openDispute')}
            </Button>
            <Button variant="ghost" onClick={() => setDialog('hold')} disabled={a === null}>
              {t('holdAccount')}
            </Button>
            <Button variant="ghost" onClick={() => setDialog('assign')} disabled={a === null}>
              {t('assignCollector')}
            </Button>
            <Button variant="ghost" onClick={() => setDialog('refer')} disabled={a === null}>
              {a?.state === 'referred' ? t('returnAccount') : t('referAccount')}
            </Button>
          </>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiOverdue')}
          value={overdueText(data.overdue)}
          tone={data.overdue.length > 0 ? 'warning' : 'success'}
        />
        <KpiCard
          label={t('kpiCollectableOnly')}
          value={overdueText(data.overdue, 'collectable')}
          deltaText={t('kpiDisputedLine', { amount: overdueText(data.overdue, 'disputed') })}
        />
        <KpiCard
          label={t('kpiOldest')}
          value={t('daysCount', { count: a?.oldestDays ?? 0 })}
          tone={(a?.oldestDays ?? 0) > 60 ? 'danger' : (a?.oldestDays ?? 0) > 30 ? 'warning' : 'success'}
        />
        <KpiCard
          label={t('kpiNext')}
          value={step(next ?? null)}
          deltaText={a?.nextActionOn ? formatDate(a.nextActionOn, { locale }) : undefined}
        />
      </WorkspaceGrid>
      {a ? (
        <div className="flex flex-wrap items-center gap-2 text-sm">
          <StatusPill tone={accountTone[a.state]}>{t(accountKey[a.state])}</StatusPill>
          <StatusPill tone={classTone[a.riskClass]}>{classLabel(a.riskClass)}</StatusPill>
          <span className="text-ink-muted">
            {a.strategyEn ? name(a.strategyEn, a.strategyAr) : t('noStrategy')} ·{' '}
            {a.collectorEn ? name(a.collectorEn, a.collectorAr) : t('unassigned')}
            {a.priorityReason ? ` · ${a.priorityReason}` : ''}
            {a.doNotChaseBefore
              ? ` · ${t('holdUntil', { date: formatDate(a.doNotChaseBefore, { locale }) })}`
              : ''}
            {a.referredTo ? ` · ${t('referredTo', { to: a.referredTo })}` : ''}
          </span>
          <Button asChild size="sm" variant="quiet">
            <Link href={`/credit/${data.customerId}`}>{t('openPosition')}</Link>
          </Button>
        </div>
      ) : null}
      <WorkCard title={t('secInvoices')}>
        {data.invoices.length === 0 ? (
          <EmptyState icon={HandCoins} title={t('noOverdue')} text={t('noOverdueText')} />
        ) : (
          <ul className="flex flex-col gap-2 text-sm">
            {data.invoices.map((i) => (
              <li key={i.id} className="flex flex-wrap items-center justify-between gap-2">
                <span className="flex items-center gap-2">
                  <Link
                    href={`/invoices/${i.id}`}
                    className="text-link hover:text-link-hover hover:underline"
                  >
                    {i.number}
                  </Link>
                  <span className="text-ink-muted">
                    {formatDate(i.dueDate, { locale })} · {t('daysLate', { count: i.daysPastDue })}
                  </span>
                </span>
                <span className="flex items-center gap-2">
                  <span className="num">{money(i.outstanding, i.currency)}</span>
                  {i.disputed !== '0.0000' && i.disputed !== '0' ? (
                    <StatusPill tone="warning">
                      {t('disputedAmount', { amount: money(i.disputed, i.currency) })}
                    </StatusPill>
                  ) : null}
                </span>
              </li>
            ))}
          </ul>
        )}
      </WorkCard>
      {data.actions.length > 0 ? (
        <WorkCard title={t('secActions')}>
          <ul className="flex flex-col gap-2 text-sm">
            {data.actions.map((x) => (
              <li key={x.id} className="flex flex-wrap items-center justify-between gap-2">
                <span>
                  {t(actionKey[x.kind])} · {formatDate(x.dueOn, { locale })}
                  {x.note ? ` · ${x.note}` : ''}
                </span>
                <span className="flex gap-2">
                  <Button
                    size="sm"
                    variant="primary"
                    disabled={pending}
                    onClick={() => act('completeAction', { actionId: x.id }, t('done'))}
                  >
                    {t('markDone')}
                  </Button>
                  <Button size="sm" variant="ghost" disabled={pending} onClick={() => setSkipping(x.id)}>
                    {t('skip')}
                  </Button>
                </span>
              </li>
            ))}
          </ul>
        </WorkCard>
      ) : null}
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-2">
        <WorkCard title={t('secContacts')}>
          {data.contacts.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('noContacts')}</p>
          ) : (
            <ul className="flex flex-col gap-3 text-sm">
              {data.contacts.map((c) => (
                <li key={c.id} className="flex flex-col gap-1">
                  <span className="flex flex-wrap items-center gap-2">
                    <StatusPill tone="neutral">
                      {t(channelKey[c.channel as keyof typeof channelKey] ?? 'chNote')}
                    </StatusPill>
                    <span className="text-ink-muted">{formatDate(c.happenedAt, { locale })}</span>
                    {c.outcomeEn ? (
                      <span className="text-ink-muted">· {name(c.outcomeEn, c.outcomeAr)}</span>
                    ) : null}
                  </span>
                  <span>{c.summary}</span>
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
        <WorkCard title={t('secPromises')}>
          {data.promises.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('noPromises')}</p>
          ) : (
            <ul className="flex flex-col gap-3 text-sm">
              {data.promises.map((p) => (
                <li key={p.id} className="flex flex-col gap-1">
                  <span className="flex flex-wrap items-center justify-between gap-2">
                    <span>{p.number}</span>
                    <StatusPill tone={promiseTone[p.state] ?? 'neutral'}>{t(promiseKey[p.state])}</StatusPill>
                  </span>
                  {p.lines.map((l) => (
                    <span key={`${l.dueOn}-${l.amount}`} className="num text-ink-muted">
                      {formatDate(l.dueOn, { locale })} · {money(l.received, l.currency)} /{' '}
                      {money(l.amount, l.currency)}
                    </span>
                  ))}
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
      </div>
      <WorkCard title={t('secDisputes')}>
        {data.disputes.length === 0 ? (
          <p className="text-sm text-ink-muted">{t('noDisputes')}</p>
        ) : (
          <ul className="flex flex-col gap-2 text-sm">
            {data.disputes.map((d) => (
              <li key={d.id} className="flex flex-wrap items-center justify-between gap-2">
                <Link
                  href={`/collections/disputes/${d.id}`}
                  className="text-link hover:text-link-hover hover:underline"
                >
                  {d.number} · {name(d.reasonEn, d.reasonAr)}
                </Link>
                <span className="flex items-center gap-2">
                  <span className="num">
                    {d.disputed.map((g) => money(g.amount, g.currency)).join(' · ')}
                  </span>
                  {d.late ? <StatusPill tone="danger">{t('late')}</StatusPill> : null}
                  <StatusPill tone={d.state === 'closed' ? 'neutral' : 'info'}>
                    {t(disputeKey[d.state])}
                  </StatusPill>
                </span>
              </li>
            ))}
          </ul>
        )}
      </WorkCard>

      <FormDialog
        open={dialog === 'contact'}
        title={t('recordContactTitle')}
        confirm={t('save')}
        pending={pending}
        disabled={summary.trim().length < 2 || (nextOn !== '' && !isDate(nextOn))}
        onClose={close}
        onConfirm={() =>
          act(
            'recordContact',
            {
              customerId: data.customerId,
              channel,
              summary: summary.trim(),
              ...(outcome ? { outcomeCode: outcome } : {}),
              ...(isDate(nextOn) ? { nextActionOn: nextOn } : {}),
            },
            t('contactSaved'),
            (r) => r.ok && close(),
          )
        }
      >
        <SelectField
          id="contact-channel"
          label={t('channel')}
          required
          blank={false}
          value={channel}
          onChange={(v) => setChannel(v as (typeof CHANNELS)[number])}
          choices={CHANNELS.map((v) => ({ value: v, label: t(channelKey[v]) }))}
        />
        <Field id="contact-summary" label={t('summary')} required>
          <Textarea value={summary} onChange={(e) => setSummary(e.target.value)} />
        </Field>
        <SelectField
          id="contact-outcome"
          label={t('outcome')}
          value={outcome}
          onChange={setOutcome}
          choices={data.outcomes.map((o) => ({ value: o.code, label: name(o.en, o.ar) }))}
        />
        <Field id="contact-next" label={t('nextActionOn')}>
          <Input type="date" value={nextOn} onChange={(e) => setNextOn(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={dialog === 'promise'}
        title={t('recordPromiseTitle')}
        text={hasOpenPromise ? t('promiseHasOpen') : t('recordPromiseText')}
        confirm={t('save')}
        pending={pending}
        disabled={!isDate(dueOn) || !isAmount(amount)}
        onClose={close}
        onConfirm={() =>
          act(
            'recordPromise',
            {
              customerId: data.customerId,
              invoiceIds: data.invoices.filter((i) => i.currency === currency).map((i) => i.id),
              ...(promisedBy.trim() ? { promisedBy: promisedBy.trim() } : {}),
              lines: [{ dueOn, amount: amount.trim(), currency }],
            },
            t('promiseSaved'),
            (r) => r.ok && close(),
          )
        }
      >
        <Field id="promise-by" label={t('promisedBy')}>
          <Input value={promisedBy} onChange={(e) => setPromisedBy(e.target.value)} />
        </Field>
        <Field id="promise-due" label={t('promiseDue')} required hint={t('promiseDueHint')}>
          <Input type="date" min={todayRiyadh()} value={dueOn} onChange={(e) => setDueOn(e.target.value)} />
        </Field>
        <SelectField
          id="promise-currency"
          label={t('currency')}
          required
          blank={false}
          value={currency}
          onChange={setCurrency}
          choices={[...new Set(data.invoices.map((i) => i.currency))].map((v) => ({ value: v, label: v }))}
        />
        <Field id="promise-amount" label={t('amount')} required>
          <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={dialog === 'dispute'}
        title={t('openDisputeTitle')}
        text={t('openDisputeText')}
        confirm={t('save')}
        pending={pending}
        disabled={!reasonCode || !invoice || !isAmount(amount) || description.trim().length < 3}
        onClose={close}
        onConfirm={() =>
          invoice &&
          act(
            'openDispute',
            {
              customerId: data.customerId,
              reasonCode,
              description: description.trim(),
              lines: [{ invoiceId: invoice.id, amount: amount.trim() }],
            },
            t('disputeOpened'),
            (r) => r.ok && close(),
          )
        }
      >
        <SelectField
          id="dispute-reason"
          label={t('reasonCode')}
          required
          value={reasonCode}
          onChange={setReasonCode}
          choices={data.reasons.map((o) => ({ value: o.code, label: name(o.en, o.ar) }))}
        />
        <SelectField
          id="dispute-invoice"
          label={t('invoice')}
          required
          value={invoiceId}
          onChange={(v) => {
            setInvoiceId(v);
            const i = data.invoices.find((x) => x.id === v);
            if (i) setAmount(i.collectable);
          }}
          choices={data.invoices.map((i) => ({
            value: i.id,
            label: `${i.number} · ${money(i.outstanding, i.currency)}`,
          }))}
        />
        <Field id="dispute-amount" label={t('disputedAmountLabel')} required>
          <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
        </Field>
        <Field id="dispute-description" label={t('description')} required>
          <Textarea value={description} onChange={(e) => setDescription(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={dialog === 'hold'}
        title={t('holdTitle')}
        text={t('holdText')}
        confirm={t('save')}
        pending={pending}
        disabled={until !== '' && !isDate(until)}
        onClose={close}
        onConfirm={() =>
          act(
            'holdAccount',
            { customerId: data.customerId, ...(isDate(until) ? { until } : {}) },
            t('done'),
            (r) => r.ok && close(),
          )
        }
      >
        <Field id="hold-until" label={t('holdUntilLabel')}>
          <Input type="date" min={todayRiyadh()} value={until} onChange={(e) => setUntil(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={dialog === 'assign'}
        title={t('assignTitle')}
        text={t('assignText')}
        confirm={t('save')}
        pending={pending}
        disabled={!collector || text.trim().length < 3}
        onClose={close}
        onConfirm={() =>
          act(
            'assignCollector',
            { customerId: data.customerId, collectorId: collector, reason: text.trim() },
            t('done'),
            (r) => r.ok && close(),
          )
        }
      >
        <SelectField
          id="assign-collector"
          label={t('collector')}
          required
          value={collector}
          onChange={setCollector}
          choices={data.collectors.map((u) => ({ value: u.id, label: name(u.en, u.ar) }))}
        />
        <Field id="assign-reason" label={t('reason')} required>
          <Textarea value={text} onChange={(e) => setText(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={dialog === 'refer'}
        title={a?.state === 'referred' ? t('returnTitle') : t('referTitle')}
        text={a?.state === 'referred' ? undefined : t('referText')}
        confirm={t('save')}
        pending={pending}
        disabled={a?.state !== 'referred' && (summary.trim().length < 2 || text.trim().length < 3)}
        onClose={close}
        onConfirm={() =>
          act(
            'referAccount',
            a?.state === 'referred'
              ? { customerId: data.customerId, returned: true }
              : { customerId: data.customerId, referredTo: summary.trim(), note: text.trim() },
            t('done'),
            (r) => r.ok && close(),
          )
        }
      >
        {a?.state === 'referred' ? (
          <p className="text-sm text-ink-muted">{t('returnText')}</p>
        ) : (
          <>
            <Field id="refer-to" label={t('referredToLabel')} required>
              <Input value={summary} onChange={(e) => setSummary(e.target.value)} />
            </Field>
            <Field id="refer-note" label={t('handOffNote')} required>
              <Textarea value={text} onChange={(e) => setText(e.target.value)} />
            </Field>
          </>
        )}
      </FormDialog>

      <ReasonDialog
        open={skipping !== null}
        title={t('skipTitle')}
        label={t('reason')}
        confirm={t('skip')}
        pending={pending}
        onClose={() => setSkipping(null)}
        onConfirm={(outcome) =>
          skipping &&
          act(
            'completeAction',
            { actionId: skipping, skip: true, outcome },
            t('done'),
            (r) => r.ok && setSkipping(null),
          )
        }
      />
    </div>
  );
}
