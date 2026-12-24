'use client';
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
import { PiggyBank } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BudgetsPage, ExceptionRow } from '../../../lib/finance-screens';
import { Chip, useMoney } from '../consolidation/shared';
import { NewBudgetButton, NewForecastButton } from './budget-forms';
import { ReasonDialog, useAct, useLocalName } from '../fin/ui';

const vTone: Record<string, StatusTone> = { draft: 'warning', approved: 'success', superseded: 'neutral' };
const vKey = { draft: 'bvDraft', approved: 'bvApproved', superseded: 'bvSuperseded' } as const;
const kindKey = { original: 'kindOriginal', revised: 'kindRevised', forecast: 'kindForecast' } as const;
const exTone: Record<ExceptionRow['state'], StatusTone> = {
  requested: 'warning',
  approved: 'success',
  rejected: 'danger',
  used: 'neutral',
};
const exKey = {
  requested: 'exRequested',
  approved: 'exApproved',
  rejected: 'exRejected',
  used: 'exUsed',
} as const;
const modeKey = { none: 'modeNone', warn: 'modeWarn', block: 'modeBlock' } as const;

/** Budgets (budgets.md §3, §7): versions, actual against budget with the variance, exceptions waiting, control. */
export function BudgetsView({ data }: { data: BudgetsPage | null }) {
  const t = useTranslations('financeScreens');
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [tab, setTab] = React.useState<'variance' | 'versions' | 'exceptions' | 'control'>('variance');
  const [rejecting, setRejecting] = React.useState<ExceptionRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const cur = data.currency;
  const sel = data.versions.find((v) => v.id === data.selected) ?? null;
  const totals = data.variance.reduce(
    (a, r) => ({ budget: a.budget + Number(r.budget), actual: a.actual + Number(r.actual) }),
    { budget: 0, actual: 0 },
  );
  const over = data.variance.filter((r) => Number(r.variance) > 0 && Number(r.budget) > 0);
  const pendingEx = data.exceptions.filter((e) => e.state === 'requested');
  const used = totals.budget > 0 ? Math.round((totals.actual / totals.budget) * 100) : 0;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('budgetsTitle')}
        description={
          sel ? t('budgetsSelected', { year: sel.fiscalYear, number: sel.number }) : t('budgetsText')
        }
        actions={
          <>
            {sel ? (
              <Button variant="soft" asChild>
                <Link href={`/budgets/grid?version=${sel.id}`}>{t('gridOpen')}</Link>
              </Button>
            ) : null}
            <NewBudgetButton />
          </>
        }
      />
      {data.versions.length === 0 ? (
        <EmptyState icon={PiggyBank} title={t('budgetsNone')} text={t('budgetsNoneText')} />
      ) : (
        <>
          <WorkspaceGrid>
            <KpiCard
              label={t('kpiBudgetUsed')}
              value={`${used}%`}
              tone={used > 100 ? 'danger' : used > 85 ? 'warning' : 'success'}
              targetPct={Math.min(used, 100)}
              targetLabel={t('ofBudget', { amount: money(totals.budget.toFixed(4), cur) })}
            />
            <KpiCard
              label={t('kpiOverLines')}
              value={String(over.length)}
              tone={over.length > 0 ? 'danger' : 'success'}
              deltaText={t('overLinesText')}
            />
            <KpiCard
              label={t('kpiExceptions')}
              value={String(pendingEx.length)}
              tone={pendingEx.length > 0 ? 'warning' : 'success'}
              action={
                pendingEx.length > 0 ? { label: t('show'), onClick: () => setTab('exceptions') } : undefined
              }
            />
          </WorkspaceGrid>
          <div role="group" aria-label={t('budgetsTitle')} className="flex flex-wrap gap-2">
            <Chip label={t('tabVariance')} active={tab === 'variance'} onClick={() => setTab('variance')} />
            <Chip
              label={t('tabVersions')}
              count={data.versions.length}
              active={tab === 'versions'}
              onClick={() => setTab('versions')}
            />
            <Chip
              label={t('tabExceptions')}
              count={data.exceptions.length}
              active={tab === 'exceptions'}
              onClick={() => setTab('exceptions')}
            />
            <Chip
              label={t('tabControl')}
              count={data.controls.length}
              active={tab === 'control'}
              onClick={() => setTab('control')}
            />
          </div>
          {tab === 'variance' ? (
            <WorkCard
              title={t('tabVariance')}
              info={t('varianceInfo', { currency: cur })}
              className="sm:col-span-2"
            >
              {data.variance.length === 0 ? (
                <p className="text-sm text-ink-muted">{t('varianceNone')}</p>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-sm">
                    <thead>
                      <tr className="text-ink-muted">
                        <th className="py-2 pe-4 text-start font-semibold">{t('account')}</th>
                        <th className="py-2 pe-4 text-end font-semibold">{t('budget')}</th>
                        <th className="py-2 pe-4 text-end font-semibold">{t('actual')}</th>
                        <th className="py-2 text-end font-semibold">{t('variance')}</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-line-soft">
                      {data.variance.map((r) => (
                        <tr key={r.accountId}>
                          <td className="py-2 pe-4">{name(r.accountEn, r.accountAr)}</td>
                          <td className="num py-2 pe-4 text-end">{money(r.budget, cur)}</td>
                          <td className="num py-2 pe-4 text-end">{money(r.actual, cur)}</td>
                          <td className="num py-2 text-end">
                            <span className={Number(r.variance) > 0 ? 'font-semibold text-danger' : ''}>
                              {money(r.variance, cur)}
                            </span>
                            {Number(r.variance) > 0 && Number(r.budget) > 0 ? (
                              <StatusPill tone="danger" className="ms-2">
                                {t('overBudget')}
                              </StatusPill>
                            ) : null}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </WorkCard>
          ) : null}
          {tab === 'versions' ? (
            <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('tabVersions')}>
              {data.versions.map((v) => (
                <li key={v.id}>
                  <WorkCard title={`${v.fiscalYear} · ${t(kindKey[v.kind])} ${v.number}`}>
                    <div className="flex flex-col gap-3 text-sm">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <span className="num text-lg font-semibold">{money(v.total, cur)}</span>
                        <StatusPill tone={vTone[v.status]}>{t(vKey[v.status])}</StatusPill>
                      </div>
                      <p className="text-ink-muted">
                        {t('versionLines', { count: v.lines })} · {v.budgetName}
                      </p>
                      <div className="flex flex-wrap gap-2">
                        <Button size="sm" variant="soft" asChild>
                          <Link href={`/budgets?version=${v.id}`}>{t('compareActual')}</Link>
                        </Button>
                        <Button size="sm" variant="soft" asChild>
                          <Link href={`/budgets/grid?version=${v.id}`}>
                            {t(v.status === 'draft' ? 'gridEdit' : 'gridView')}
                          </Link>
                        </Button>
                        {v.status === 'approved' ? (
                          <NewForecastButton budgetId={v.budgetId} fiscalYear={v.fiscalYear} />
                        ) : null}
                        {v.status === 'draft' ? (
                          <Button
                            size="sm"
                            variant="next"
                            disabled={pending}
                            onClick={() =>
                              act('approveBudgetVersion', { versionId: v.id }, t('versionApproved'))
                            }
                          >
                            {t('approveVersion')}
                          </Button>
                        ) : null}
                      </div>
                    </div>
                  </WorkCard>
                </li>
              ))}
            </ul>
          ) : null}
          {tab === 'exceptions' ? (
            data.exceptions.length === 0 ? (
              <EmptyState title={t('exceptionsNone')} text={t('exceptionsNoneText')} />
            ) : (
              <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('tabExceptions')}>
                {data.exceptions.map((e) => (
                  <li key={e.id}>
                    <WorkCard title={name(e.accountEn, e.accountAr)}>
                      <div className="flex flex-col gap-3 text-sm">
                        <div className="flex flex-wrap items-center justify-between gap-2">
                          <span className="num text-lg font-semibold">{money(e.amountOver, cur)}</span>
                          <StatusPill tone={exTone[e.state]}>{t(exKey[e.state])}</StatusPill>
                        </div>
                        <p className="text-ink-muted">{e.reason}</p>
                        {e.state === 'requested' ? (
                          <div className="flex gap-2">
                            <Button
                              size="sm"
                              variant="primary"
                              disabled={pending}
                              onClick={() =>
                                act(
                                  'decideBudgetException',
                                  { exceptionId: e.id, approve: true },
                                  t('exApprovedDone'),
                                )
                              }
                            >
                              {t('approveException')}
                            </Button>
                            <Button size="sm" variant="soft" onClick={() => setRejecting(e)}>
                              {t('rejectException')}
                            </Button>
                          </div>
                        ) : null}
                      </div>
                    </WorkCard>
                  </li>
                ))}
              </ul>
            )
          ) : null}
          {tab === 'control' ? (
            <WorkCard title={t('tabControl')} info={t('controlInfo')} className="sm:col-span-2">
              {data.controls.length === 0 ? (
                <p className="text-sm text-ink-muted">{t('controlNone')}</p>
              ) : (
                <ul className="flex flex-col gap-2 text-sm">
                  {data.controls.map((c) => (
                    <li
                      key={`${c.accountType}-${c.validFrom}`}
                      className="flex flex-wrap items-center justify-between gap-2"
                    >
                      <span>
                        {t(`type_${c.accountType}` as 'type_expense')} · {c.validFrom}
                      </span>
                      <StatusPill
                        tone={c.mode === 'block' ? 'danger' : c.mode === 'warn' ? 'warning' : 'neutral'}
                      >
                        {t(modeKey[c.mode])}
                      </StatusPill>
                    </li>
                  ))}
                </ul>
              )}
            </WorkCard>
          ) : null}
        </>
      )}
      <ReasonDialog
        open={rejecting !== null}
        title={t('rejectExceptionTitle')}
        label={t('reason')}
        confirm={t('rejectException')}
        pending={pending}
        onClose={() => setRejecting(null)}
        onConfirm={(note) =>
          rejecting &&
          act(
            'decideBudgetException',
            { exceptionId: rejecting.id, approve: false, note },
            t('done'),
            (r) => r.ok && setRejecting(null),
          )
        }
      />
    </div>
  );
}
