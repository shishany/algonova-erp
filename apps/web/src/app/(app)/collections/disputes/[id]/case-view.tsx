'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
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
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DisputeCase, DisputeLineRow } from '../../../../../lib/credit-screens';
import { usePreferences } from '../../../../providers';
import { useMoney } from '../../../consolidation/shared';
import { FormDialog, isAmount } from '../../../fin/credit-ui';
import { fromUnits, SelectField, toUnits } from '../../../fin/form-ui';
import { useAct, useLocalName } from '../../../fin/ui';
import { disputeKey, disputeTone } from '../disputes-view';

const outcomeKey = {
  pending: 'ocPending',
  accepted: 'ocAccepted',
  partly_accepted: 'ocPartly',
  rejected: 'ocRejected',
  withdrawn: 'ocWithdrawn',
} as const;
const outcomeTone: Record<DisputeLineRow['outcome'], StatusTone> = {
  pending: 'warning',
  accepted: 'info',
  partly_accepted: 'info',
  rejected: 'neutral',
  withdrawn: 'neutral',
};
const directionKey = { to_customer: 'dirTo', from_customer: 'dirFrom', internal: 'dirInternal' } as const;
const DIRECTIONS = ['internal', 'to_customer', 'from_customer'] as const;

/** One dispute case (collections-and-disputes.md §7): lines, outcome per line, credit note link, messages, close. */
export function CaseView({ data }: { data: DisputeCase }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const d = data.dispute;
  const [resolving, setResolving] = React.useState<DisputeLineRow | null>(null);
  const [accepted, setAccepted] = React.useState('0');
  const [rejected, setRejected] = React.useState('0');
  const [withdrawn, setWithdrawn] = React.useState('0');
  const [note, setNote] = React.useState('');
  const [linking, setLinking] = React.useState<DisputeLineRow | null>(null);
  const [creditNote, setCreditNote] = React.useState('');
  const [closing, setClosing] = React.useState(false);
  const [cause, setCause] = React.useState('');
  const [change, setChange] = React.useState('');
  const [messaging, setMessaging] = React.useState(false);
  const [direction, setDirection] = React.useState<(typeof DIRECTIONS)[number]>('internal');
  const [body, setBody] = React.useState('');
  const closed = d.state === 'closed';
  const sum =
    resolving && isAmount(accepted) && isAmount(rejected) && isAmount(withdrawn)
      ? (toUnits(accepted) ?? 0n) + (toUnits(rejected) ?? 0n) + (toUnits(withdrawn) ?? 0n)
      : null;
  const balanced = resolving !== null && sum !== null && sum === toUnits(resolving.disputed);
  const allResolved = data.lines.length > 0 && data.lines.every((l) => l.outcome !== 'pending');
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={`${d.number} · ${name(d.customerEn, d.customerAr)}`}
        description={d.description}
        breadcrumb={
          <Link
            href="/collections/disputes"
            className="text-sm text-link hover:text-link-hover hover:underline"
          >
            {t('disputesTitle')}
          </Link>
        }
        actions={
          closed ? null : (
            <>
              {allResolved ? (
                <Button variant="next" onClick={() => setClosing(true)}>
                  {t('closeCase')}
                </Button>
              ) : null}
              {d.state === 'open' || d.state === 'awaiting_customer' ? (
                <Button
                  variant="soft"
                  disabled={pending}
                  onClick={() => act('setDisputeState', { caseId: d.id, state: 'in_review' }, t('done'))}
                >
                  {t('startReview')}
                </Button>
              ) : null}
              {d.state === 'open' || d.state === 'in_review' ? (
                <Button
                  variant="soft"
                  disabled={pending}
                  onClick={() =>
                    act('setDisputeState', { caseId: d.id, state: 'awaiting_customer' }, t('done'))
                  }
                >
                  {t('awaitCustomer')}
                </Button>
              ) : null}
              <Button variant="ghost" onClick={() => setMessaging(true)}>
                {t('addMessage')}
              </Button>
            </>
          )
        }
      />
      <WorkspaceGrid>
        <KpiCard label={t('kpiState')} value={t(disputeKey[d.state])} tone={disputeTone[d.state]} />
        <KpiCard
          label={t('kpiDueOn')}
          value={formatDate(d.dueOn, { locale })}
          tone={d.late && !closed ? 'danger' : 'info'}
          deltaText={d.late && !closed ? t('late') : undefined}
        />
        <KpiCard
          label={t('kpiDisputed')}
          value={d.disputed.map((g) => money(g.amount, g.currency)).join(' · ') || '—'}
          deltaText={name(d.reasonEn, d.reasonAr)}
        />
        <KpiCard
          label={t('kpiOwner')}
          value={d.ownerEn ? name(d.ownerEn, d.ownerAr) : t('unassigned')}
          deltaText={data.rootCauseCode ? t('rootCauseLine', { code: data.rootCauseCode }) : undefined}
        />
      </WorkspaceGrid>
      <WorkCard title={t('secLines')}>
        <ul className="flex flex-col gap-4 text-sm">
          {data.lines.map((l) => (
            <li key={l.id} className="flex flex-col gap-2">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <Link
                  href={`/invoices/${l.invoiceId}`}
                  className="text-link hover:text-link-hover hover:underline"
                >
                  {l.invoiceNumber}
                </Link>
                <span className="flex items-center gap-2">
                  <span className="num font-semibold">{money(l.disputed, l.currency)}</span>
                  <StatusPill tone={outcomeTone[l.outcome]}>{t(outcomeKey[l.outcome])}</StatusPill>
                </span>
              </div>
              {l.outcome !== 'pending' ? (
                <p className="text-ink-muted">
                  {t('splitLine', {
                    accepted: money(l.accepted, l.currency),
                    rejected: money(l.rejected, l.currency),
                    withdrawn: money(l.withdrawn, l.currency),
                  })}
                  {l.note ? ` · ${l.note}` : ''}
                </p>
              ) : null}
              {l.creditNoteNumber ? (
                <p className="text-ink-muted">
                  {t('creditNoteLinked')}{' '}
                  <Link
                    href={`/invoices/${l.creditNoteId}`}
                    className="text-link hover:text-link-hover hover:underline"
                  >
                    {l.creditNoteNumber}
                  </Link>
                </p>
              ) : null}
              {!closed ? (
                <div className="flex flex-wrap gap-2">
                  {l.outcome === 'pending' ? (
                    <Button
                      size="sm"
                      variant="primary"
                      onClick={() => {
                        setResolving(l);
                        setAccepted(l.disputed);
                        setRejected('0');
                        setWithdrawn('0');
                        setNote('');
                      }}
                    >
                      {t('resolveLine')}
                    </Button>
                  ) : null}
                  {(l.outcome === 'accepted' || l.outcome === 'partly_accepted') && !l.creditNoteId ? (
                    <Button
                      size="sm"
                      variant="next"
                      disabled={l.creditNotes.length === 0}
                      onClick={() => {
                        setLinking(l);
                        setCreditNote(l.creditNotes[0]?.id ?? '');
                      }}
                    >
                      {t('linkCreditNote')}
                    </Button>
                  ) : null}
                  {(l.outcome === 'accepted' || l.outcome === 'partly_accepted') &&
                  !l.creditNoteId &&
                  l.creditNotes.length === 0 ? (
                    <span className="self-center text-ink-muted">{t('issueCreditNoteFirst')}</span>
                  ) : null}
                </div>
              ) : null}
            </li>
          ))}
        </ul>
      </WorkCard>
      <WorkCard title={t('secMessages')}>
        {data.messages.length === 0 ? (
          <p className="text-sm text-ink-muted">{t('noMessages')}</p>
        ) : (
          <ul className="flex flex-col gap-3 text-sm">
            {data.messages.map((m) => (
              <li key={m.id} className="flex flex-col gap-1">
                <span className="flex items-center gap-2">
                  <StatusPill tone={m.direction === 'internal' ? 'neutral' : 'info'}>
                    {t(directionKey[m.direction])}
                  </StatusPill>
                  <span className="text-ink-muted">{formatDate(m.sentAt, { locale })}</span>
                </span>
                <span>{m.body}</span>
              </li>
            ))}
          </ul>
        )}
      </WorkCard>

      <FormDialog
        open={resolving !== null}
        title={t('resolveTitle', { invoice: resolving?.invoiceNumber ?? '' })}
        text={
          resolving ? t('resolveText', { amount: money(resolving.disputed, resolving.currency) }) : undefined
        }
        confirm={t('save')}
        pending={pending}
        disabled={!balanced}
        onClose={() => setResolving(null)}
        onConfirm={() =>
          resolving &&
          act(
            'resolveDisputeLine',
            {
              lineId: resolving.id,
              acceptedAmount: accepted.trim(),
              rejectedAmount: rejected.trim(),
              withdrawnAmount: withdrawn.trim(),
              ...(note.trim() ? { note: note.trim() } : {}),
            },
            t('done'),
            (r) => r.ok && setResolving(null),
          )
        }
      >
        <Field id="res-accepted" label={t('accepted')} required>
          <Input inputMode="decimal" value={accepted} onChange={(e) => setAccepted(e.target.value)} />
        </Field>
        <Field id="res-rejected" label={t('rejected')} required>
          <Input inputMode="decimal" value={rejected} onChange={(e) => setRejected(e.target.value)} />
        </Field>
        <Field
          id="res-withdrawn"
          label={t('withdrawnLabel')}
          required
          error={sum !== null && !balanced ? t('mustAddUp', { sum: fromUnits(sum) }) : undefined}
        >
          <Input inputMode="decimal" value={withdrawn} onChange={(e) => setWithdrawn(e.target.value)} />
        </Field>
        <Field id="res-note" label={t('note')}>
          <Textarea value={note} onChange={(e) => setNote(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={linking !== null}
        title={t('linkTitle', { invoice: linking?.invoiceNumber ?? '' })}
        text={t('linkText')}
        confirm={t('linkCreditNote')}
        pending={pending}
        disabled={!creditNote}
        onClose={() => setLinking(null)}
        onConfirm={() =>
          linking &&
          act(
            'linkCreditNote',
            { lineId: linking.id, creditNoteId: creditNote },
            t('done'),
            (r) => r.ok && setLinking(null),
          )
        }
      >
        <SelectField
          id="link-note"
          label={t('creditNote')}
          required
          blank={false}
          value={creditNote}
          onChange={setCreditNote}
          choices={(linking?.creditNotes ?? []).map((k) => ({
            value: k.id,
            label: `${k.number} · ${money(k.total, linking?.currency ?? null)}`,
          }))}
        />
      </FormDialog>

      <FormDialog
        open={closing}
        title={t('closeTitle')}
        text={t('closeText')}
        confirm={t('closeCase')}
        pending={pending}
        disabled={!cause}
        onClose={() => setClosing(false)}
        onConfirm={() =>
          act(
            'closeDispute',
            { caseId: d.id, rootCauseCode: cause, ...(change.trim() ? { changeNote: change.trim() } : {}) },
            t('done'),
            (r) => r.ok && setClosing(false),
          )
        }
      >
        <SelectField
          id="close-cause"
          label={t('rootCause')}
          required
          value={cause}
          onChange={setCause}
          choices={data.rootCauses.map((o) => ({ value: o.code, label: name(o.en, o.ar) }))}
        />
        <Field id="close-change" label={t('changeNote')} hint={t('changeNoteHint')}>
          <Textarea value={change} onChange={(e) => setChange(e.target.value)} />
        </Field>
      </FormDialog>

      <FormDialog
        open={messaging}
        title={t('addMessage')}
        confirm={t('save')}
        pending={pending}
        disabled={body.trim().length < 1}
        onClose={() => setMessaging(false)}
        onConfirm={() =>
          act('addDisputeMessage', { caseId: d.id, direction, body: body.trim() }, t('done'), (r) => {
            if (r.ok) {
              setMessaging(false);
              setBody('');
            }
          })
        }
      >
        <SelectField
          id="msg-direction"
          label={t('direction')}
          required
          blank={false}
          value={direction}
          onChange={(v) => setDirection(v as (typeof DIRECTIONS)[number])}
          choices={DIRECTIONS.map((v) => ({ value: v, label: t(directionKey[v]) }))}
        />
        <Field id="msg-body" label={t('message')} required>
          <Textarea value={body} onChange={(e) => setBody(e.target.value)} />
        </Field>
      </FormDialog>
    </div>
  );
}
