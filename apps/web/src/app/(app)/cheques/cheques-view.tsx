'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  EmptyState,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
  type StatusTone,
} from '@algonova/ui';
import { FileCheck2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { ChequeRow } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, useMoney } from '../consolidation/shared';
import { ReasonDialog, sumByCurrency, todayRiyadh, useAct, useLocalName } from '../fin/ui';

const STATES = ['issued', 'presented', 'cleared', 'stopped', 'returned', 'cancelled'] as const;
const stateKey = {
  issued: 'csIssued',
  presented: 'csPresented',
  cleared: 'csCleared',
  stopped: 'csStopped',
  returned: 'csReturned',
  cancelled: 'csCancelled',
} as const;
const tone: Record<ChequeRow['state'], StatusTone> = {
  issued: 'info',
  presented: 'warning',
  cleared: 'success',
  stopped: 'danger',
  returned: 'danger',
  cancelled: 'neutral',
};

/** Issued cheques (cash-and-banks.md §3.5, §7): by state and date, with the next step on each card. */
export function ChequesView({ data }: { data: { today: string; cheques: ChequeRow[] } | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<ChequeRow['state'] | null>(null);
  const [asking, setAsking] = React.useState<{
    c: ChequeRow;
    kind: 'stopCheque' | 'cancelIssuedCheque';
  } | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { cheques, today } = data;
  const month = today.slice(0, 7);
  const live = cheques.filter((c) => c.state === 'issued' || c.state === 'presented');
  const dueMonth = live.filter((c) => c.chequeDate.slice(0, 7) === month);
  const fmt = (items: ChequeRow[]) =>
    sumByCurrency(items.map((c) => ({ amount: c.amount, currency: c.currency })))
      .map((x) => money(x.amount, x.currency))
      .join(' · ') || '—';
  const n = (s: ChequeRow['state']) => cheques.filter((c) => c.state === s).length;
  const shown = cheques.filter((c) => (filter ? c.state === filter : true));
  const run = (c: ChequeRow, cmd: 'presentIssuedCheque' | 'clearIssuedCheque') =>
    act(
      cmd,
      cmd === 'presentIssuedCheque'
        ? { chequeId: c.id, presentedOn: todayRiyadh() }
        : { chequeId: c.id, clearedOn: todayRiyadh() },
      t(cmd === 'presentIssuedCheque' ? 'chPresented' : 'chCleared'),
    );
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('chequesTitle')} description={t('chequesText')} />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiChequesOut')}
          value={fmt(live)}
          deltaText={t('chequesCount', { count: live.length })}
        />
        <KpiCard
          label={t('kpiChequesMonth')}
          value={fmt(dueMonth)}
          tone="warning"
          deltaText={t('chequesCount', { count: dueMonth.length })}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={cheques.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {STATES.map((s) => (
          <Chip
            key={s}
            label={t(stateKey[s])}
            count={n(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {cheques.length === 0 ? (
        <EmptyState icon={FileCheck2} title={t('chequesNone')} text={t('chequesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('chequesTitle')}>
          {shown.map((c) => (
            <li key={c.id}>
              <WorkCard
                title={`${t('chequeNo', { number: c.number })} · ${name(c.supplierEn, c.supplierAr)}`}
              >
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-lg font-semibold">{money(c.amount, c.currency)}</span>
                    <StatusPill tone={tone[c.state]}>{t(stateKey[c.state])}</StatusPill>
                  </div>
                  <p className="text-ink-muted">
                    {t('chequeDate', { date: formatDate(c.chequeDate, { locale }) })}
                  </p>
                  {c.reason ? <p className="text-ink-muted">{c.reason}</p> : null}
                  <div className="flex flex-wrap gap-2">
                    {c.state === 'issued' ? (
                      <Button
                        size="sm"
                        variant="next"
                        disabled={pending}
                        onClick={() => run(c, 'presentIssuedCheque')}
                      >
                        {t('present')}
                      </Button>
                    ) : null}
                    {c.state === 'issued' || c.state === 'presented' ? (
                      <Button
                        size="sm"
                        variant="primary"
                        disabled={pending}
                        onClick={() => run(c, 'clearIssuedCheque')}
                      >
                        {t('clear')}
                      </Button>
                    ) : null}
                    {c.state === 'issued' || c.state === 'presented' ? (
                      <Button size="sm" variant="soft" onClick={() => setAsking({ c, kind: 'stopCheque' })}>
                        {t('stop')}
                      </Button>
                    ) : null}
                    {c.state === 'issued' ? (
                      <Button
                        size="sm"
                        variant="ghost"
                        onClick={() => setAsking({ c, kind: 'cancelIssuedCheque' })}
                      >
                        {t('cancelCheque')}
                      </Button>
                    ) : null}
                  </div>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <ReasonDialog
        open={asking !== null}
        title={
          asking
            ? t(asking.kind === 'stopCheque' ? 'stopTitle' : 'cancelChequeTitle', { number: asking.c.number })
            : ''
        }
        label={t('reason')}
        confirm={asking ? t(asking.kind === 'stopCheque' ? 'stop' : 'cancelCheque') : ''}
        pending={pending}
        onClose={() => setAsking(null)}
        onConfirm={(reason) =>
          asking &&
          act(
            asking.kind,
            asking.kind === 'stopCheque'
              ? { chequeId: asking.c.id, stoppedOn: todayRiyadh(), reason }
              : { chequeId: asking.c.id, cancelledOn: todayRiyadh(), reason },
            t('done'),
            (r) => r.ok && setAsking(null),
          )
        }
      />
    </div>
  );
}
