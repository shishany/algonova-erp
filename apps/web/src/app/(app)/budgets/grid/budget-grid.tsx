'use client';
import {
  Button,
  EmptyState,
  Input,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
} from '@algonova/ui';
import { PiggyBank, Save } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BudgetGridData } from '../../../../lib/finance-forms';
import { usePreferences } from '../../../providers';
import { useMoney } from '../../consolidation/shared';
import { fromUnits, toUnits, useLocalText } from '../../fin/form-ui';
import { useAct } from '../../fin/ui';

/** "5100.0000" → "5100", "30000.5000" → "30000.5" (display only; the text stays exact). */
const trim = (v: string | null) => (v === null ? '' : v.includes('.') ? v.replace(/\.?0+$/, '') : v);
const MONTHS = Array.from({ length: 12 }, (_, i) => i + 1);

/**
 * The budget grid (budgets.md §3.2): one row per income or expense account, one column per month. A draft version
 * is edited and saved through `budget.line.save`; an approved version is shown as it stands, with the actual so far.
 */
export function BudgetGrid({ data }: { data: BudgetGridData | null }) {
  const t = useTranslations('financeScreens');
  const money = useMoney();
  const { locale } = usePreferences();
  const text = useLocalText();
  const { act, pending } = useAct();
  const [edits, setEdits] = React.useState<Record<string, string>>({});
  const [onlyPlanned, setOnlyPlanned] = React.useState(false);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const v = data.version;
  if (!v) return <EmptyState icon={PiggyBank} title={t('budgetsNone')} text={t('budgetsNoneText')} />;
  const cur = data.currency;
  const editable = v.status === 'draft';
  const cell = (accountId: string, m: number, saved: string | null) =>
    edits[`${accountId}|${m}`] ?? trim(saved);
  const num = (s: string) => (s.trim() === '' ? 0n : (toUnits(s) ?? 0n));
  const rowTotal = (a: BudgetGridData['accounts'][number]) =>
    MONTHS.reduce((x, m) => x + num(cell(a.id, m, a.months[m - 1] ?? null)), 0n);
  const bad = Object.values(edits).some((s) => s.trim() !== '' && (toUnits(s) ?? -1n) < 0n);
  const rows = data.accounts.filter((a) => (editable && !onlyPlanned) || rowTotal(a) > 0n);
  const filled = data.accounts.filter((a) => rowTotal(a) > 0n);
  const income = data.accounts.filter((a) => a.type === 'income').reduce((x, a) => x + rowTotal(a), 0n);
  const expense = data.accounts.filter((a) => a.type === 'expense').reduce((x, a) => x + rowTotal(a), 0n);
  const colTotal = (m: number) =>
    data.accounts
      .filter((a) => a.type === 'expense')
      .reduce((x, a) => x + num(cell(a.id, m, a.months[m - 1] ?? null)), 0n);
  const changed = Object.keys(edits).length;
  const plain = (n: bigint) =>
    new Intl.NumberFormat(locale, { maximumFractionDigits: 0 }).format(n / 10_000n);

  const save = () => {
    const lines = Object.entries(edits).flatMap(([k, val]) => {
      const [accountId, m] = k.split('|');
      const was = data.accounts.find((a) => a.id === accountId)?.months[Number(m) - 1] ?? null;
      if (val.trim() === '' && was === null) return [];
      return [{ accountId, periodNo: Number(m), amount: val.trim() === '' ? '0' : fromUnits(num(val)) }];
    });
    if (lines.length === 0) return;
    act('saveBudgetLines', { versionId: v.id, lines }, t('gridSaved'), (r) => r.ok && setEdits({}));
  };

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('gridTitle', { year: v.fiscalYear, number: v.number })}
        description={editable ? t('gridTextDraft') : t('gridTextLocked')}
        actions={
          <>
            <StatusPill tone={editable ? 'warning' : 'success'}>
              {t(editable ? 'bvDraft' : v.status === 'approved' ? 'bvApproved' : 'bvSuperseded')}
            </StatusPill>
            <Button variant="ghost" asChild>
              <Link href={`/budgets?version=${v.id}`}>{t('gridBack')}</Link>
            </Button>
            {editable ? (
              <Button variant="primary" disabled={pending || changed === 0 || bad} onClick={save}>
                <Save aria-hidden="true" />
                {t('gridSave', { count: changed })}
              </Button>
            ) : null}
          </>
        }
      />
      <WorkspaceGrid>
        <KpiCard label={t('gridIncome')} value={money(fromUnits(income), cur)} />
        <KpiCard label={t('gridExpense')} value={money(fromUnits(expense), cur)} />
        <KpiCard
          label={t('gridPlanned')}
          value={t('gridAccountsFilled', { filled: filled.length, total: data.accounts.length })}
          deltaText={data.dimensioned > 0 ? t('gridDimensioned', { count: data.dimensioned }) : undefined}
        />
      </WorkspaceGrid>
      {editable ? (
        <div className="flex gap-2">
          <Button size="sm" variant={onlyPlanned ? 'ghost' : 'soft'} onClick={() => setOnlyPlanned(false)}>
            {t('gridShowAll')}
          </Button>
          <Button size="sm" variant={onlyPlanned ? 'soft' : 'ghost'} onClick={() => setOnlyPlanned(true)}>
            {t('gridOnlyPlanned')}
          </Button>
        </div>
      ) : null}
      <WorkCard title={t('gridCardTitle')}>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1100px] border-separate border-spacing-0 text-sm">
            <thead>
              <tr className="text-ink-muted">
                <th scope="col" className="sticky start-0 z-10 min-w-56 bg-card p-2 text-start font-semibold">
                  {t('fAccount')}
                </th>
                {MONTHS.map((m) => (
                  <th key={m} scope="col" className="p-2 text-end font-semibold">
                    {t('gridMonth', { n: m })}
                  </th>
                ))}
                <th scope="col" className="p-2 text-end font-semibold">
                  {t('total')}
                </th>
                {!editable ? (
                  <th scope="col" className="p-2 text-end font-semibold">
                    {t('gridActual')}
                  </th>
                ) : null}
              </tr>
            </thead>
            <tbody>
              {rows.map((a) => (
                <tr key={a.id} className="border-t border-line">
                  <th
                    scope="row"
                    className="sticky start-0 z-10 bg-card p-2 text-start font-semibold text-ink"
                  >
                    {text(a)}
                    <span className="ms-2 text-xs font-normal text-ink-muted">
                      {t(a.type === 'income' ? 'gridIncomeTag' : 'gridExpenseTag')}
                    </span>
                  </th>
                  {MONTHS.map((m) => {
                    const val = cell(a.id, m, a.months[m - 1] ?? null);
                    return (
                      <td key={m} className="p-1">
                        {editable ? (
                          <Input
                            inputMode="decimal"
                            aria-label={`${text(a)} ${t('gridMonth', { n: m })}`}
                            className="num h-8 min-w-20 px-2 text-end text-sm"
                            value={val}
                            aria-invalid={val.trim() !== '' && toUnits(val) === null ? true : undefined}
                            onChange={(e) => setEdits((x) => ({ ...x, [`${a.id}|${m}`]: e.target.value }))}
                          />
                        ) : (
                          <span className="num block text-end">{val === '' ? '—' : plain(num(val))}</span>
                        )}
                      </td>
                    );
                  })}
                  <td className="num p-2 text-end font-semibold">{money(fromUnits(rowTotal(a)), cur)}</td>
                  {!editable ? (
                    <td className="num p-2 text-end">{money(data.actuals[a.id] ?? '0', cur)}</td>
                  ) : null}
                </tr>
              ))}
            </tbody>
            <tfoot>
              <tr className="border-t-2 border-line font-semibold">
                <th scope="row" className="sticky start-0 z-10 bg-card p-2 text-start">
                  {t('gridExpense')}
                </th>
                {MONTHS.map((m) => (
                  <td key={m} className="num p-2 text-end">
                    {plain(colTotal(m))}
                  </td>
                ))}
                <td className="num p-2 text-end">{money(fromUnits(expense), cur)}</td>
                {!editable ? <td /> : null}
              </tr>
            </tfoot>
          </table>
        </div>
      </WorkCard>
    </div>
  );
}
