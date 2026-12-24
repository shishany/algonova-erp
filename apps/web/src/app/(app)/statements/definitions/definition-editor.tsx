'use client';
import { Button, EmptyState, Field, Input, PageHeader, WorkCard } from '@algonova/ui';
import { ArrowDown, ArrowUp, Plus, Save, Trash2 } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DefinitionEditorData, EditorColumn, EditorRow } from '../../../../lib/finance-forms';
import { Chip } from '../../consolidation/shared';
import { SelectField } from '../../fin/form-ui';
import { useAct } from '../../fin/ui';

const ROW_KINDS = ['heading', 'accounts', 'formula', 'total', 'spacer'] as const;
const COL_KINDS = ['period', 'ytd', 'prior_period', 'prior_year', 'budget', 'variance'] as const;
const rowKindKey = {
  heading: 'rkHeading',
  accounts: 'rkAccounts',
  formula: 'rkFormula',
  total: 'rkTotal',
  spacer: 'rkSpacer',
} as const;
const colKindKey = {
  period: 'ckPeriod',
  ytd: 'ckYtd',
  prior_period: 'ckPriorPeriod',
  prior_year: 'ckPriorYear',
  budget: 'ckBudget',
  variance: 'ckVariance',
} as const;
const KEY = /^[a-z][a-z0-9_]*$/;
const ACCOUNT = /^[0-9A-Za-z_]+%?$/;

const newRow = (n: number): EditorRow => ({
  key: `row_${n}`,
  kind: 'accounts',
  labelEn: '',
  labelAr: '',
  groupAccounts: [],
  formula: '',
  sign: 1,
  level: 0,
});
const newColumn = (n: number): EditorColumn => ({
  key: `col_${n}`,
  kind: 'period',
  labelEn: '',
  labelAr: '',
  refA: '',
  refB: '',
});

/**
 * The statement definition editor (financial-statements.md §3.1). Rows name group account codes or prefixes such as
 * `41%`, never one company's account; saving makes the next version of the definition and keeps the earlier one
 * (`statements.definition.save`).
 */
export function DefinitionEditor({ data }: { data: DefinitionEditorData | null }) {
  const t = useTranslations('financeScreens');
  const router = useRouter();
  const { act, pending } = useAct();
  const sel = data?.selected ?? null;
  const [isNew, setIsNew] = React.useState(false);
  const [key, setKey] = React.useState(sel?.key ?? '');
  const [kind, setKind] = React.useState<'balance_sheet' | 'income' | 'custom'>(sel?.kind ?? 'custom');
  const [nameEn, setNameEn] = React.useState(sel?.nameEn ?? '');
  const [nameAr, setNameAr] = React.useState(sel?.nameAr ?? '');
  const [validFrom, setValidFrom] = React.useState(data?.today ?? '');
  const [rows, setRows] = React.useState<EditorRow[]>(sel?.rows ?? []);
  const [cols, setCols] = React.useState<EditorColumn[]>(sel?.columns ?? []);
  React.useEffect(() => {
    setIsNew(false);
    setKey(sel?.key ?? '');
    setKind(sel?.kind ?? 'custom');
    setNameEn(sel?.nameEn ?? '');
    setNameAr(sel?.nameAr ?? '');
    setValidFrom(data?.today ?? '');
    setRows(sel?.rows ?? []);
    setCols(sel?.columns ?? []);
  }, [sel, data?.today]);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;

  const editing = sel !== null || isNew;
  const setRow = (i: number, p: Partial<EditorRow>) =>
    setRows((r) => r.map((x, j) => (j === i ? { ...x, ...p } : x)));
  const setCol = (i: number, p: Partial<EditorColumn>) =>
    setCols((r) => r.map((x, j) => (j === i ? { ...x, ...p } : x)));
  const move = (i: number, d: -1 | 1) =>
    setRows((r) => {
      const n = [...r];
      const j = i + d;
      const a = n[i];
      const c = n[j];
      if (!a || !c) return r;
      n[i] = c;
      n[j] = a;
      return n;
    });
  const rowKeys = rows.map((r) => r.key);
  const colKeys = cols.map((c) => c.key);
  const problems: string[] = [];
  if (!KEY.test(key)) problems.push(t('defErrKey'));
  if (!nameEn.trim() || !nameAr.trim()) problems.push(t('defErrName'));
  if (rows.length === 0) problems.push(t('defErrNoRows'));
  if (cols.length === 0) problems.push(t('defErrNoColumns'));
  if (rows.some((r) => !KEY.test(r.key)) || new Set(rowKeys).size !== rowKeys.length)
    problems.push(t('defErrRowKeys'));
  if (cols.some((c) => !KEY.test(c.key)) || new Set(colKeys).size !== colKeys.length)
    problems.push(t('defErrColKeys'));
  if (rows.some((r) => r.kind === 'accounts' && r.groupAccounts.length === 0))
    problems.push(t('defErrAccounts'));
  if (rows.some((r) => r.groupAccounts.some((a) => !ACCOUNT.test(a)))) problems.push(t('defErrAccountCode'));
  if (rows.some((r) => (r.kind === 'formula' || r.kind === 'total') && !r.formula.trim()))
    problems.push(t('defErrFormula'));
  if (cols.some((c) => !c.labelEn.trim() || !c.labelAr.trim())) problems.push(t('defErrColLabels'));
  if (cols.some((c) => c.kind === 'variance' && (!colKeys.includes(c.refA) || !colKeys.includes(c.refB))))
    problems.push(t('defErrVariance'));

  const save = () =>
    act(
      'saveStatementDefinition',
      {
        key,
        kind,
        nameEn: nameEn.trim(),
        nameAr: nameAr.trim(),
        validFrom,
        rows: rows.map((r) => ({
          key: r.key,
          kind: r.kind,
          labelEn: r.labelEn,
          labelAr: r.labelAr,
          groupAccounts: r.kind === 'accounts' ? r.groupAccounts : [],
          formula: r.kind === 'formula' || r.kind === 'total' ? r.formula.trim() : undefined,
          sign: r.sign,
          level: r.level,
        })),
        columns: cols.map((c) => ({
          key: c.key,
          kind: c.kind,
          labelEn: c.labelEn.trim(),
          labelAr: c.labelAr.trim(),
          refA: c.kind === 'variance' ? c.refA : undefined,
          refB: c.kind === 'variance' ? c.refB : undefined,
        })),
      },
      t('defSaved'),
      (r) => {
        if (r.ok) router.push(`/statements/definitions?key=${key}`);
      },
    );

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('defEditorTitle')}
        description={t('defEditorText')}
        actions={
          <Button variant="ghost" asChild>
            <Link href="/statements">{t('defBack')}</Link>
          </Button>
        }
      />
      <div role="group" aria-label={t('defPick')} className="flex flex-wrap gap-2">
        {data.definitions.map((d) => (
          <Chip
            key={d.key}
            label={`${d.key} · v${d.number}`}
            active={!isNew && sel?.key === d.key}
            onClick={() => router.push(`/statements/definitions?key=${d.key}`)}
          />
        ))}
        <Chip
          label={t('defNew')}
          active={isNew}
          onClick={() => {
            setIsNew(true);
            setKey('');
            setNameEn('');
            setNameAr('');
            setKind('custom');
            setRows([newRow(1)]);
            setCols([{ ...newColumn(1), labelEn: 'Period', labelAr: 'الفترة' }]);
          }}
        />
      </div>
      {!editing ? (
        <EmptyState title={t('defPickTitle')} text={t('defPickText')} />
      ) : (
        <>
          <WorkCard
            title={isNew ? t('defNew') : t('defVersion', { key: sel?.key ?? '', n: (sel?.number ?? 0) + 1 })}
          >
            <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-3">
              <Field id="d-key" label={t('defKey')} required hint={t('defKeyHint')}>
                <Input value={key} disabled={!isNew} onChange={(e) => setKey(e.target.value)} />
              </Field>
              <SelectField
                id="d-kind"
                label={t('defKind')}
                blank={false}
                required
                value={kind}
                onChange={(v) => setKind(v as typeof kind)}
                choices={[
                  { value: 'balance_sheet', label: t('defKindBalance') },
                  { value: 'income', label: t('defKindIncome') },
                  { value: 'custom', label: t('defKindCustom') },
                ]}
              />
              <Field id="d-from" label={t('defValidFrom')} required>
                <Input type="date" value={validFrom} onChange={(e) => setValidFrom(e.target.value)} />
              </Field>
              <Field id="d-en" label={t('defNameEn')} required>
                <Input value={nameEn} onChange={(e) => setNameEn(e.target.value)} />
              </Field>
              <Field id="d-ar" label={t('defNameAr')} required>
                <Input dir="rtl" value={nameAr} onChange={(e) => setNameAr(e.target.value)} />
              </Field>
            </div>
            {!isNew ? <p className="mt-3 text-xs text-ink-muted">{t('defVersionNote')}</p> : null}
          </WorkCard>

          <WorkCard title={t('defRows')}>
            <ul className="flex flex-col gap-3">
              {rows.map((r, i) => (
                <li key={i} className="rounded-control border border-line p-3">
                  <div className="grid grid-cols-2 gap-3 md:grid-cols-4 xl:grid-cols-6">
                    <Field id={`r${i}-key`} label={t('defRowKey')}>
                      <Input dir="ltr" value={r.key} onChange={(e) => setRow(i, { key: e.target.value })} />
                    </Field>
                    <SelectField
                      id={`r${i}-kind`}
                      label={t('defRowKind')}
                      blank={false}
                      value={r.kind}
                      onChange={(v) => setRow(i, { kind: v as EditorRow['kind'] })}
                      choices={ROW_KINDS.map((k) => ({ value: k, label: t(rowKindKey[k]) }))}
                    />
                    <Field id={`r${i}-en`} label={t('defLabelEn')} className="xl:col-span-2">
                      <Input value={r.labelEn} onChange={(e) => setRow(i, { labelEn: e.target.value })} />
                    </Field>
                    <Field id={`r${i}-ar`} label={t('defLabelAr')} className="xl:col-span-2">
                      <Input
                        dir="rtl"
                        value={r.labelAr}
                        onChange={(e) => setRow(i, { labelAr: e.target.value })}
                      />
                    </Field>
                    {r.kind === 'accounts' ? (
                      <Field
                        id={`r${i}-acc`}
                        label={t('defGroupAccounts')}
                        hint={t('defGroupAccountsHint')}
                        className="md:col-span-2 xl:col-span-3"
                      >
                        <Input
                          dir="ltr"
                          list="group-accounts"
                          value={r.groupAccounts.join(', ')}
                          onChange={(e) =>
                            setRow(i, {
                              groupAccounts: e.target.value
                                .split(/[,\s]+/)
                                .map((x) => x.trim())
                                .filter(Boolean),
                            })
                          }
                        />
                      </Field>
                    ) : null}
                    {r.kind === 'formula' || r.kind === 'total' ? (
                      <Field
                        id={`r${i}-formula`}
                        label={t('defFormula')}
                        hint={t('defFormulaHint')}
                        className="md:col-span-2 xl:col-span-3"
                      >
                        <Input
                          dir="ltr"
                          value={r.formula}
                          onChange={(e) => setRow(i, { formula: e.target.value })}
                        />
                      </Field>
                    ) : null}
                    <SelectField
                      id={`r${i}-sign`}
                      label={t('defSign')}
                      blank={false}
                      value={String(r.sign)}
                      onChange={(v) => setRow(i, { sign: v === '-1' ? -1 : 1 })}
                      choices={[
                        { value: '1', label: t('defSignKeep') },
                        { value: '-1', label: t('defSignFlip') },
                      ]}
                    />
                    <Field id={`r${i}-level`} label={t('defLevel')}>
                      <Input
                        inputMode="numeric"
                        value={String(r.level)}
                        onChange={(e) =>
                          setRow(i, { level: Math.min(5, Math.max(0, Number(e.target.value) || 0)) })
                        }
                      />
                    </Field>
                  </div>
                  <div className="mt-2 flex gap-1">
                    <Button size="sm" variant="ghost" aria-label={t('defMoveUp')} onClick={() => move(i, -1)}>
                      <ArrowUp aria-hidden="true" />
                    </Button>
                    <Button
                      size="sm"
                      variant="ghost"
                      aria-label={t('defMoveDown')}
                      onClick={() => move(i, 1)}
                    >
                      <ArrowDown aria-hidden="true" />
                    </Button>
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => setRows((x) => x.filter((_, j) => j !== i))}
                    >
                      <Trash2 aria-hidden="true" />
                      {t('fRemoveLine')}
                    </Button>
                  </div>
                </li>
              ))}
            </ul>
            <datalist id="group-accounts">
              {data.groupAccounts.map((g) => (
                <option key={g.code} value={g.code}>
                  {g.en}
                </option>
              ))}
            </datalist>
            <Button
              className="mt-3"
              variant="soft"
              onClick={() => setRows((x) => [...x, newRow(x.length + 1)])}
            >
              <Plus aria-hidden="true" />
              {t('defAddRow')}
            </Button>
          </WorkCard>

          <WorkCard title={t('defColumns')}>
            <ul className="flex flex-col gap-3">
              {cols.map((c, i) => (
                <li key={i} className="rounded-control border border-line p-3">
                  <div className="grid grid-cols-2 gap-3 md:grid-cols-4 xl:grid-cols-6">
                    <Field id={`c${i}-key`} label={t('defRowKey')}>
                      <Input dir="ltr" value={c.key} onChange={(e) => setCol(i, { key: e.target.value })} />
                    </Field>
                    <SelectField
                      id={`c${i}-kind`}
                      label={t('defColKind')}
                      blank={false}
                      value={c.kind}
                      onChange={(v) => setCol(i, { kind: v as EditorColumn['kind'] })}
                      choices={COL_KINDS.map((k) => ({ value: k, label: t(colKindKey[k]) }))}
                    />
                    <Field id={`c${i}-en`} label={t('defLabelEn')} className="xl:col-span-2">
                      <Input value={c.labelEn} onChange={(e) => setCol(i, { labelEn: e.target.value })} />
                    </Field>
                    <Field id={`c${i}-ar`} label={t('defLabelAr')} className="xl:col-span-2">
                      <Input
                        dir="rtl"
                        value={c.labelAr}
                        onChange={(e) => setCol(i, { labelAr: e.target.value })}
                      />
                    </Field>
                    {c.kind === 'variance' ? (
                      <>
                        <SelectField
                          id={`c${i}-a`}
                          label={t('defRefA')}
                          value={c.refA}
                          onChange={(v) => setCol(i, { refA: v })}
                          choices={colKeys.filter((k) => k !== c.key).map((k) => ({ value: k, label: k }))}
                        />
                        <SelectField
                          id={`c${i}-b`}
                          label={t('defRefB')}
                          value={c.refB}
                          onChange={(v) => setCol(i, { refB: v })}
                          choices={colKeys.filter((k) => k !== c.key).map((k) => ({ value: k, label: k }))}
                        />
                      </>
                    ) : null}
                  </div>
                  <Button
                    className="mt-2"
                    size="sm"
                    variant="ghost"
                    onClick={() => setCols((x) => x.filter((_, j) => j !== i))}
                  >
                    <Trash2 aria-hidden="true" />
                    {t('fRemoveLine')}
                  </Button>
                </li>
              ))}
            </ul>
            <Button
              className="mt-3"
              variant="soft"
              onClick={() => setCols((x) => [...x, newColumn(x.length + 1)])}
            >
              <Plus aria-hidden="true" />
              {t('defAddColumn')}
            </Button>
          </WorkCard>

          {problems.length > 0 ? (
            <ul className="list-disc ps-5 text-sm text-danger" aria-label={t('defProblems')}>
              {problems.map((p) => (
                <li key={p}>{p}</li>
              ))}
            </ul>
          ) : null}
          <div className="flex justify-end">
            <Button variant="primary" disabled={pending || problems.length > 0} onClick={save}>
              <Save aria-hidden="true" />
              {t('defSave')}
            </Button>
          </div>
        </>
      )}
    </div>
  );
}
