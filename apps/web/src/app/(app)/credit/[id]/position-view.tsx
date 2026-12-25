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
} from '@algonova/ui';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CreditPosition } from '../../../../lib/credit-screens';
import { usePreferences } from '../../../providers';
import { useMoney } from '../../consolidation/shared';
import { classTone, creditKey, creditTone, FormDialog, isAmount, isDate } from '../../fin/credit-ui';
import { Fact, todayRiyadh, useAct, useLocalName } from '../../fin/ui';
import { SelectField } from '../../fin/form-ui';
import { ApprovalLists } from '../approvals/approvals-view';

const CLASSES = ['A', 'B', 'C', 'D', 'unrated'] as const;
const TYPES = ['new', 'increase', 'decrease', 'temporary', 'review'] as const;
const typeKey = {
  new: 'typeNew',
  increase: 'typeIncrease',
  decrease: 'typeDecrease',
  temporary: 'typeTemporary',
  review: 'typeReview',
} as const;
const docKey = {
  invoice: 'docInvoice',
  credit_note: 'docCreditNote',
  order: 'docOrder',
  delivery: 'docDelivery',
  other: 'docOther',
} as const;

type Dialogs = null | 'limit' | 'class' | 'exception' | 'block';

/** The credit position of one customer (credit-management.md §7): limit, exposure with its parts, then the records. */
export function PositionView({ data }: { data: CreditPosition }) {
  const t = useTranslations('creditScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const { customer: c, components: k } = data;
  const [dialog, setDialog] = React.useState<Dialogs>(null);
  const [type, setType] = React.useState<(typeof TYPES)[number]>(c.limit === null ? 'new' : 'increase');
  const [amount, setAmount] = React.useState('');
  const [tolerance, setTolerance] = React.useState(c.tolerancePct ?? '0');
  const [validFrom, setValidFrom] = React.useState(todayRiyadh());
  const [validTo, setValidTo] = React.useState('');
  const [reason, setReason] = React.useState('');
  const [riskClass, setRiskClass] = React.useState<(typeof CLASSES)[number]>(c.riskClass);
  const [override, setOverride] = React.useState('');
  const close = () => setDialog(null);
  const title = name(c.nameEn, c.nameAr);
  const reasonOk = reason.trim().length >= 3;
  const lines: [string, string, boolean][] = [
    [t('compOpen'), k.openInvoices, k.counted.open_invoices !== false],
    [t('compAdvances'), k.advances, k.counted.advances !== false],
    [t('compDisputed'), k.disputed, k.counted.disputed !== false],
    [t('compCover'), k.cover, k.counted.cover === true],
    [t('compUnbilled'), k.unbilledWork, k.counted.unbilled_work === true],
    [t('compCheques'), k.postDatedCheques, k.counted.post_dated_cheques === true],
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={`${c.code} · ${title}`}
        description={t('positionText', { date: formatDate(data.today, { locale }) })}
        breadcrumb={
          <Link href="/credit" className="text-sm text-link hover:text-link-hover hover:underline">
            {t('creditTitle')}
          </Link>
        }
        actions={
          <>
            <Button variant="primary" onClick={() => setDialog('limit')}>
              {t('requestLimit')}
            </Button>
            <Button variant="soft" onClick={() => setDialog('class')}>
              {t('setClass')}
            </Button>
            <Button variant="soft" onClick={() => setDialog('exception')}>
              {t('requestException')}
            </Button>
            <Button variant="ghost" onClick={() => setDialog('block')}>
              {t('proposeBlock')}
            </Button>
          </>
        }
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiLimit')}
          value={c.limit === null ? t('noLimitShort') : money(c.limit, c.currency)}
          deltaText={
            c.limit === null
              ? undefined
              : t('toleranceLine', {
                  pct: Number(c.tolerancePct ?? '0'),
                  until: c.limitValidTo
                    ? t('untilDate', { date: formatDate(c.limitValidTo, { locale }) })
                    : t('openEnded'),
                })
          }
        />
        <KpiCard
          label={t('kpiExposure')}
          value={money(c.exposure, c.currency)}
          tone={c.status === 'over_limit' || c.status === 'blocked' ? 'danger' : 'info'}
          deltaText={
            c.utilisationPct === null ? undefined : t('usedPct', { pct: Math.round(c.utilisationPct) })
          }
        />
        <KpiCard
          label={t('kpiRemaining')}
          value={c.remaining === null ? '—' : money(c.remaining, c.currency)}
          tone={c.remaining !== null && c.remaining.startsWith('-') ? 'danger' : 'success'}
        />
        <KpiCard
          label={t('kpiClass')}
          value={c.riskClass === 'unrated' ? t('unrated') : c.riskClass}
          tone={classTone[c.riskClass]}
          deltaText={data.analystRating === null ? undefined : t('analystRating', { n: data.analystRating })}
        />
      </WorkspaceGrid>
      <div className="flex flex-wrap items-center gap-2">
        <StatusPill tone={creditTone[c.status]}>{t(creditKey[c.status])}</StatusPill>
        {c.blockReason ? <span className="text-sm text-danger">{c.blockReason}</span> : null}
        <Button asChild size="sm" variant="quiet">
          <Link href={`/collections/${c.id}`}>{t('openCollections')}</Link>
        </Button>
      </div>
      <WorkCard title={t('exposureParts')}>
        <dl className="grid grid-cols-2 gap-3 text-sm md:grid-cols-3">
          {lines.map(([label, value, counted]) => (
            <Fact key={label} label={counted ? label : `${label} · ${t('notCounted')}`}>
              {money(value, c.currency)}
            </Fact>
          ))}
        </dl>
        {Object.keys(k.rates).length > 0 ? (
          <p className="mt-3 text-sm text-ink-muted">
            {t('ratesUsed', {
              rates: Object.entries(k.rates)
                .map(([cur, r]) => `${cur} → ${c.currency} ${r}`)
                .join(' · '),
            })}
          </p>
        ) : null}
      </WorkCard>
      {k.cover !== '0' || data.covers.length > 0 ? (
        <WorkCard title={t('secCovers')}>
          <ul className="flex flex-col gap-2 text-sm">
            {data.covers.map((v) => (
              <li key={v.id} className="flex flex-wrap items-center justify-between gap-2">
                <span>
                  {v.kind}
                  {v.issuer ? ` · ${v.issuer}` : ''}
                </span>
                <span className="num">
                  {money(v.amount, v.currency)} ·{' '}
                  {t('expiresLine', { date: formatDate(v.validTo, { locale }) })}
                </span>
              </li>
            ))}
          </ul>
        </WorkCard>
      ) : null}
      <ApprovalLists
        userId={data.userId}
        limitRequests={data.limitRequests}
        exceptions={data.exceptions}
        proposals={data.proposals}
        showCustomer={false}
      />
      {data.checks.length > 0 ? (
        <WorkCard title={t('secChecks')}>
          <ul className="flex flex-col gap-2 text-sm">
            {data.checks.map((x) => (
              <li key={x.id} className="flex flex-wrap items-center justify-between gap-2">
                <span>
                  {t(docKey[x.documentType as keyof typeof docKey] ?? 'docOther')} · {x.documentKey} ·{' '}
                  {formatDate(x.checkedOn, { locale })}
                </span>
                <span className="flex items-center gap-2">
                  <span className="num">{money(x.amount, x.currency)}</span>
                  <StatusPill tone={creditTone[x.result]}>{t(creditKey[x.result])}</StatusPill>
                </span>
              </li>
            ))}
          </ul>
        </WorkCard>
      ) : null}
      <FormDialog
        open={dialog === 'limit'}
        title={t('requestLimitTitle')}
        text={t('requestLimitText')}
        confirm={t('submit')}
        pending={pending}
        disabled={
          !isAmount(amount) ||
          !isAmount(tolerance) ||
          !isDate(validFrom) ||
          (type === 'temporary' && !isDate(validTo)) ||
          !reasonOk
        }
        onClose={close}
        onConfirm={() =>
          act(
            'submitLimitRequest',
            {
              customerId: c.id,
              type,
              amount: amount.trim(),
              currency: c.currency,
              tolerancePct: tolerance.trim(),
              validFrom,
              ...(isDate(validTo) ? { validTo } : {}),
              reason: reason.trim(),
            },
            t('requestSent'),
            (r) => r.ok && close(),
          )
        }
      >
        <SelectField
          id="limit-type"
          label={t('requestType')}
          required
          blank={false}
          value={type}
          onChange={(v) => setType(v as (typeof TYPES)[number])}
          choices={TYPES.map((v) => ({ value: v, label: t(typeKey[v]) }))}
        />
        <Field id="limit-amount" label={t('amountIn', { currency: c.currency })} required>
          <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
        </Field>
        <Field id="limit-tolerance" label={t('tolerancePct')} required>
          <Input inputMode="decimal" value={tolerance} onChange={(e) => setTolerance(e.target.value)} />
        </Field>
        <Field id="limit-from" label={t('validFrom')} required>
          <Input type="date" value={validFrom} onChange={(e) => setValidFrom(e.target.value)} />
        </Field>
        <Field id="limit-to" label={t('validTo')} required={type === 'temporary'}>
          <Input type="date" value={validTo} onChange={(e) => setValidTo(e.target.value)} />
        </Field>
        <Field id="limit-reason" label={t('reason')} required>
          <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
        </Field>
      </FormDialog>
      <FormDialog
        open={dialog === 'class'}
        title={t('setClassTitle')}
        text={t('setClassText')}
        confirm={t('save')}
        pending={pending}
        disabled={riskClass !== c.riskClass && override.trim().length < 3}
        onClose={close}
        onConfirm={() =>
          act(
            'rateCustomer',
            {
              customerId: c.id,
              riskClass,
              ...(override.trim().length >= 3 ? { overrideReason: override.trim() } : {}),
            },
            t('classSaved'),
            (r) => r.ok && close(),
          )
        }
      >
        <SelectField
          id="risk-class"
          label={t('kpiClass')}
          required
          blank={false}
          value={riskClass}
          onChange={(v) => setRiskClass(v as (typeof CLASSES)[number])}
          choices={CLASSES.map((v) => ({ value: v, label: v === 'unrated' ? t('unrated') : v }))}
        />
        <Field id="risk-override" label={t('overrideReason')} required={riskClass !== c.riskClass}>
          <Textarea value={override} onChange={(e) => setOverride(e.target.value)} />
        </Field>
      </FormDialog>
      <FormDialog
        open={dialog === 'exception'}
        title={t('requestExceptionTitle')}
        text={t('requestExceptionText')}
        confirm={t('submit')}
        pending={pending}
        disabled={!isAmount(amount) || !reasonOk}
        onClose={close}
        onConfirm={() =>
          act(
            'requestException',
            {
              customerId: c.id,
              kind: 'document',
              amount: amount.trim(),
              currency: c.currency,
              reason: reason.trim(),
            },
            t('requestSent'),
            (r) => r.ok && close(),
          )
        }
      >
        <Field
          id="exc-amount"
          label={t('amountIn', { currency: c.currency })}
          required
          hint={t('excessHint')}
        >
          <Input inputMode="decimal" value={amount} onChange={(e) => setAmount(e.target.value)} />
        </Field>
        <Field id="exc-reason" label={t('reason')} required>
          <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
        </Field>
      </FormDialog>
      <FormDialog
        open={dialog === 'block'}
        title={t('proposeBlockTitle')}
        text={t('proposeBlockText')}
        confirm={t('submit')}
        pending={pending}
        disabled={!reasonOk}
        onClose={close}
        onConfirm={() =>
          act(
            'proposeBlock',
            { customerId: c.id, evidence: { note: reason.trim() } },
            t('proposalSent'),
            (r) => r.ok && close(),
          )
        }
      >
        <Field id="block-reason" label={t('reason')} required>
          <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
        </Field>
      </FormDialog>
    </div>
  );
}
