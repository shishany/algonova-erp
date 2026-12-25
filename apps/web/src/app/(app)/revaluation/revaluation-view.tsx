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
  WorkCard,
  WorkspaceGrid,
} from '@algonova/ui';
import { ArrowLeftRight } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { RevaluationPage, RevaluationRunRow } from '../../../lib/credit-screens';
import { usePreferences } from '../../providers';
import { useMoney } from '../consolidation/shared';
import { FormDialog, isDate } from '../fin/credit-ui';
import { todayRiyadh, useAct, useLocalName } from '../fin/ui';

/** The last day of the month before the given date: the usual period end to revalue at. */
const lastMonthEnd = (today: string) => {
  const [y = 1970, m = 1] = today.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, 0)).toISOString().slice(0, 10);
};

const sign = (v: string) => (v.startsWith('-') ? 'text-danger' : Number(v) > 0 ? 'text-success' : '');

/** Currency revaluation (general-ledger.md §3.6 rule 3): run at a period end, see what moved, reverse on the next day. */
export function RevaluationView({ data }: { data: RevaluationPage | null }) {
  const t = useTranslations('revaluation');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [open, setOpen] = React.useState(false);
  const [asOf, setAsOf] = React.useState('');
  const [reversing, setReversing] = React.useState<RevaluationRunRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { runs, base, canRun } = data;
  const last = runs[0];
  const waiting = runs.filter((r) => r.pendingReversals > 0).length;
  const date = (d: string) => formatDate(d, { locale });
  const startRun = () => {
    setAsOf(lastMonthEnd(data.today || todayRiyadh()));
    setOpen(true);
  };
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('text')}
        actions={
          canRun ? (
            <Button variant="next" onClick={startRun}>
              {t('run')}
            </Button>
          ) : null
        }
      />
      <WorkspaceGrid>
        <KpiCard label={t('kpiLast')} value={last ? date(last.asOf) : t('none')} />
        <KpiCard label={t('kpiDifference')} value={last ? money(last.totalDifference, base) : t('none')} />
        <KpiCard label={t('kpiWaiting')} value={String(waiting)} tone={waiting > 0 ? 'warning' : 'success'} />
      </WorkspaceGrid>
      {runs.length === 0 ? (
        <EmptyState icon={ArrowLeftRight} title={t('emptyTitle')} text={t('emptyText')} />
      ) : (
        <ul className="flex flex-col gap-4" aria-label={t('title')}>
          {runs.map((r) => (
            <li key={r.id}>
              <WorkCard title={t('runTitle', { date: date(r.asOf) })}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="text-ink-muted">
                      {t('reversalOn', { date: date(r.reversalDate) })} ·{' '}
                      {t('rateKind', {
                        type: r.rateType === 'month_end' ? t('rateMonthEnd') : t('rateDaily'),
                      })}
                    </span>
                    <StatusPill tone={r.state === 'reversed' ? 'success' : 'warning'}>
                      {r.state === 'reversed' ? t('stReversed') : t('stPosted')}
                    </StatusPill>
                  </div>
                  <p className={`num font-semibold ${sign(r.totalDifference)}`}>
                    {t('total')}: {money(r.totalDifference, base)}
                  </p>
                  {r.lines.length === 0 ? (
                    <p className="text-ink-muted">{t('noLines')}</p>
                  ) : (
                    <ul className="flex flex-col gap-2">
                      {r.lines.map((l) => (
                        <li
                          key={l.id}
                          className="flex flex-col gap-1 rounded-lg border border-line px-3 py-2 sm:flex-row sm:items-center sm:justify-between"
                        >
                          <span>
                            <span className="font-medium">
                              {l.accountCode} · {name(l.accountEn, l.accountAr)}
                            </span>
                            {l.partyEn ? (
                              <span className="text-ink-muted">
                                {' '}
                                · {name(l.partyEn, l.partyAr ?? l.partyEn)}
                              </span>
                            ) : null}
                          </span>
                          <span className="num text-ink-muted">
                            {money(l.balanceTx, l.currency)} × {Number(l.rate)} · {money(l.carriedBase, base)}{' '}
                            → {money(l.revaluedBase, base)}
                          </span>
                          <span className={`num font-semibold ${sign(l.difference)}`}>
                            {money(l.difference, base)}
                          </span>
                        </li>
                      ))}
                    </ul>
                  )}
                  {canRun && r.pendingReversals > 0 ? (
                    <div>
                      <Button size="sm" variant="soft" onClick={() => setReversing(r)}>
                        {t('reverseNow')}
                      </Button>
                    </div>
                  ) : null}
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <FormDialog
        open={open}
        title={t('runTitleDialog')}
        text={t('runHint')}
        confirm={t('run')}
        pending={pending}
        disabled={!isDate(asOf)}
        onClose={() => setOpen(false)}
        onConfirm={() => act('runRevaluation', { asOf }, t('done'), (r) => r.ok && setOpen(false))}
      >
        <Field id="reval-asof" label={t('asOf')} required hint={t('asOfHint')}>
          <Input type="date" value={asOf} onChange={(e) => setAsOf(e.target.value)} />
        </Field>
      </FormDialog>
      <FormDialog
        open={reversing !== null}
        title={t('reverseTitle', { date: reversing ? date(reversing.asOf) : '' })}
        text={t('reverseHint', { date: reversing ? date(reversing.reversalDate) : '' })}
        confirm={t('reverseNow')}
        pending={pending}
        onClose={() => setReversing(null)}
        onConfirm={() =>
          reversing &&
          act(
            'reverseRevaluation',
            { runId: reversing.id },
            t('doneReverse'),
            (r) => r.ok && setReversing(null),
          )
        }
      >
        <p className="text-sm text-ink-muted">{t('reverseNote')}</p>
      </FormDialog>
    </div>
  );
}
