'use client';
import {
  Button,
  EmptyState,
  Field,
  Input,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
  type StatusTone,
} from '@algonova/ui';
import { CalendarCheck, Lock, RefreshCw } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CloseTask, ClosePage } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, monthLabel } from '../consolidation/shared';
import { ReasonDialog, useAct, useLocalName } from '../fin/ui';

const tTone: Record<CloseTask['state'], StatusTone> = {
  pending: 'warning',
  passed: 'success',
  failed: 'danger',
  accepted: 'info',
  done: 'success',
};
const tKey = {
  pending: 'tsPending',
  passed: 'tsPassed',
  failed: 'tsFailed',
  accepted: 'tsAccepted',
  done: 'tsDone',
} as const;
const areaKey = {
  ledger: 'arLedger',
  ar: 'arAr',
  ap: 'arAp',
  banks: 'arBanks',
  assets: 'arAssets',
  tax: 'arTax',
} as const;
type Area = keyof typeof areaKey;

/** The close monitor (financial-statements.md §3.6, §7): live checks, who is blocking, sign-offs, soft close and close. */
export function CloseView({ data }: { data: ClosePage | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const router = useRouter();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [area, setArea] = React.useState<string | null>(null);
  const [accepting, setAccepting] = React.useState<CloseTask | null>(null);
  const [closing, setClosing] = React.useState<'softCloseMonth' | 'closeMonth' | null>(null);
  const [month, setMonth] = React.useState((data?.month ?? '').slice(0, 7));
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const id = data.checklistId;
  const open = data.state === 'open';
  const frozen = data.state === 'closed';
  const shown = data.tasks.filter((x) => (area ? x.area === area : true));
  const stateKey =
    data.state === 'closed' ? 'cstClosed' : data.state === 'soft_closed' ? 'cstSoft' : 'cstOpen';
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('closeTitle')}
        description={t('closeText', { month: monthLabel(data.month, locale) })}
        actions={
          data.state ? (
            <StatusPill tone={frozen ? 'neutral' : data.state === 'soft_closed' ? 'info' : 'warning'}>
              {t(stateKey)}
            </StatusPill>
          ) : null
        }
      />
      <div className="flex flex-wrap items-end gap-3">
        <Field id="close-month" label={t('closeMonth')}>
          <Input type="month" value={month} onChange={(e) => setMonth(e.target.value)} />
        </Field>
        <Button variant="soft" onClick={() => router.push(`/close?month=${month}-01`)}>
          {t('showStatement')}
        </Button>
        {data.months.slice(0, 4).map((m) => (
          <Chip
            key={m}
            label={monthLabel(m, locale)}
            active={m === data.month}
            onClick={() => router.push(`/close?month=${m}`)}
          />
        ))}
      </div>
      {!id ? (
        <EmptyState
          icon={CalendarCheck}
          title={t('closeNone')}
          text={t('closeNoneText')}
          action={
            <Button
              variant="primary"
              disabled={pending}
              onClick={() =>
                act('startClose', { month: data.month }, t('closeStarted'), (r) => r.ok && router.refresh())
              }
            >
              {t('startClose')}
            </Button>
          }
        />
      ) : (
        <>
          <WorkspaceGrid>
            <KpiCard
              label={t('kpiCloseProgress')}
              value={`${data.progress.percent}%`}
              targetPct={data.progress.percent}
              targetLabel={t('tasksDone', { done: data.progress.done, total: data.progress.total })}
              tone={data.progress.percent === 100 ? 'success' : 'info'}
            />
            <KpiCard
              label={t('kpiBlockers')}
              value={String(data.blockersOpen)}
              tone={data.blockersOpen > 0 ? 'danger' : 'success'}
              deltaText={data.blockersOpen > 0 ? t('blockersText') : t('noBlockers')}
            />
          </WorkspaceGrid>
          <WorkCard title={t('areasTitle')} info={t('areasInfo')}>
            <ul className="grid grid-cols-1 gap-3 text-sm sm:grid-cols-2 xl:grid-cols-3">
              {data.areas.map((a) => (
                <li key={a.area} className="flex flex-col gap-2 rounded-card border border-line p-3">
                  <div className="flex items-center justify-between gap-2">
                    <button
                      type="button"
                      className="font-semibold text-link hover:underline"
                      aria-pressed={area === a.area}
                      onClick={() => setArea(area === a.area ? null : a.area)}
                    >
                      {t(areaKey[a.area as Area])}
                    </button>
                    <StatusPill tone={a.signed ? 'success' : a.blocking > 0 ? 'warning' : 'neutral'}>
                      {a.signed
                        ? t('signed')
                        : a.blocking > 0
                          ? t('areaBlocking', { count: a.blocking })
                          : t('areaReady')}
                    </StatusPill>
                  </div>
                  {a.signed ? <p className="text-ink-muted">{name(a.signedByEn, a.signedByAr)}</p> : null}
                  {!a.signed && !frozen ? (
                    <div>
                      <Button
                        size="sm"
                        variant="soft"
                        disabled={pending || a.blocking > 0}
                        onClick={() => act('signOffArea', { checklistId: id, area: a.area }, t('signedDone'))}
                      >
                        {t('signOff')}
                      </Button>
                    </div>
                  ) : null}
                </li>
              ))}
            </ul>
          </WorkCard>
          {area ? (
            <div>
              <Chip label={t(areaKey[area as Area])} active onClick={() => setArea(null)} />
            </div>
          ) : null}
          <ul className="grid grid-cols-1 gap-3 xl:grid-cols-2" aria-label={t('closeTitle')}>
            {shown.map((x) => (
              <li
                key={x.key}
                className="flex flex-col gap-2 rounded-card border border-line bg-card p-4 shadow-card"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h3 className="text-md font-semibold text-ink">{name(x.nameEn, x.nameAr)}</h3>
                  <StatusPill tone={tTone[x.state]}>{t(tKey[x.state])}</StatusPill>
                </div>
                <p className="text-sm text-ink-muted">
                  {t(areaKey[x.area as Area])} · {t(x.kind === 'check' ? 'kindCheck' : 'kindManual')}
                </p>
                {x.acceptedReason ? (
                  <p className="text-sm text-ink-muted">
                    {t('acceptedBecause', { reason: x.acceptedReason })}
                  </p>
                ) : null}
                {!frozen ? (
                  <div className="flex flex-wrap gap-2">
                    {x.kind === 'manual' && x.state !== 'done' ? (
                      <Button
                        size="sm"
                        variant="next"
                        disabled={pending}
                        onClick={() =>
                          act('markCloseTaskDone', { checklistId: id, taskKey: x.key }, t('taskDone'))
                        }
                      >
                        {t('markDone')}
                      </Button>
                    ) : null}
                    {x.kind === 'check' && (x.state === 'failed' || x.state === 'pending') ? (
                      <Button size="sm" variant="soft" onClick={() => setAccepting(x)}>
                        {t('acceptCheck')}
                      </Button>
                    ) : null}
                  </div>
                ) : null}
              </li>
            ))}
          </ul>
          {!frozen ? (
            <div className="flex flex-wrap gap-2">
              <Button
                variant="soft"
                disabled={pending}
                onClick={() => act('refreshClose', { checklistId: id }, t('refreshed'))}
              >
                <RefreshCw aria-hidden="true" />
                {t('refreshChecks')}
              </Button>
              {open ? (
                <Button variant="next" onClick={() => setClosing('softCloseMonth')}>
                  <Lock aria-hidden="true" />
                  {t('softClose')}
                </Button>
              ) : null}
              {data.state === 'soft_closed' ? (
                <Button variant="primary" onClick={() => setClosing('closeMonth')}>
                  <Lock aria-hidden="true" />
                  {t('closeMonthBtn')}
                </Button>
              ) : null}
            </div>
          ) : null}
        </>
      )}
      <ReasonDialog
        open={accepting !== null}
        title={t('acceptTitle')}
        text={t('acceptText')}
        label={t('reason')}
        confirm={t('acceptCheck')}
        pending={pending}
        onClose={() => setAccepting(null)}
        onConfirm={(reason) =>
          accepting &&
          id &&
          act(
            'acceptCheck',
            { checklistId: id, taskKey: accepting.key, reason },
            t('done'),
            (r) => r.ok && setAccepting(null),
          )
        }
      />
      <ReasonDialog
        open={closing !== null}
        title={closing === 'closeMonth' ? t('closeMonthBtn') : t('softClose')}
        text={t('closeConfirmText')}
        label={t('reason')}
        confirm={closing === 'closeMonth' ? t('closeMonthBtn') : t('softClose')}
        pending={pending}
        onClose={() => setClosing(null)}
        onConfirm={(reason) =>
          closing &&
          id &&
          act(closing, { checklistId: id, reason }, t('done'), (r) => {
            if (r.ok) setClosing(null);
          })
        }
      />
    </div>
  );
}
