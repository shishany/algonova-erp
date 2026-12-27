'use client';
import {
  Button,
  Checkbox,
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  EmptyState,
  Field,
  Input,
  PageHeader,
  StatusPill,
  WorkCard,
} from '@algonova/ui';
import { CopyPlus, ListChecks, Plus, Trash2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { TemplateRow, loadTemplates } from '../../../lib/people-cases';
import { SelectField } from '../fin/form-ui';
import { todayRiyadh, useLocalName } from '../fin/ui';
import { useDate, useHrAct } from '../hr/ui';
import { actionKey, useAreaName } from '../cases/case-ui';

type Page = Awaited<ReturnType<typeof loadTemplates>>;
type Item = TemplateRow['items'][number];
const LEAVING = ['resignation', 'termination', 'contract_end', 'retirement', 'death', 'other'] as const;
const pascal = (s: string) => s.replace(/(^|_)([a-z])/g, (_, __, c: string) => c.toUpperCase());

/**
 * Checklist templates (onboarding-and-offboarding.md §4, §7): every dated version with its items. Editing saves a new
 * version from a date; a version a case already used is never rewritten, so running cases keep their own copy.
 */
export function ChecklistsView({ page }: { page: Page | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const area = useAreaName();
  const [editing, setEditing] = React.useState<TemplateRow | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const current = (x: TemplateRow) => x.validFrom <= page.today && (!x.validTo || x.validTo >= page.today);
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('tplTitle')} description={t('tplText')} />
      {page.templates.length === 0 ? (
        <EmptyState icon={ListChecks} title={t('tplNone')} text={t('tplNoneText')} />
      ) : (
        <div className="grid grid-cols-1 gap-4 xl:grid-cols-2">
          {page.templates.map((x) => (
            <WorkCard key={x.id} title={name(x.nameEn, x.nameAr)}>
              <div className="flex flex-col gap-3 text-sm">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="text-ink-muted">
                    {t(x.direction === 'onboarding' ? 'dirOnboarding' : 'dirOffboarding')}
                    {x.leavingKind ? ` · ${t(`end${pascal(x.leavingKind)}` as 'endOther')}` : ''}
                    {x.departmentEn ? ` · ${name(x.departmentEn, x.departmentAr)}` : ''} · {date(x.validFrom)}{' '}
                    → {x.validTo ? date(x.validTo) : t('openEnded')}
                  </span>
                  <span className="flex gap-2">
                    {x.used > 0 ? (
                      <StatusPill tone="neutral">{t('tplUsed', { count: x.used })}</StatusPill>
                    ) : null}
                    <StatusPill tone={current(x) ? 'success' : 'neutral'}>
                      {t(current(x) ? 'tplCurrent' : 'tplNotCurrent')}
                    </StatusPill>
                  </span>
                </div>
                <ol className="flex list-decimal flex-col gap-1 ps-5">
                  {x.items.map((it, n) => (
                    <li key={n}>
                      <span className="font-semibold">{name(it.titleEn, it.titleAr)}</span>
                      <span className="text-ink-muted">
                        {' '}
                        · {t(`ok_${it.ownerKind}` as 'ok_hr')}
                        {it.ownerRole && it.ownerKind === 'role' ? ` (${it.ownerRole})` : ''} ·{' '}
                        {it.offsetDays < 0
                          ? t('tplOffsetBefore', { count: -it.offsetDays })
                          : t('tplOffset', { count: it.offsetDays })}
                        {it.area ? ` · ${area(it.area)}` : ''} ·{' '}
                        {t(actionKey[it.action as keyof typeof actionKey])}
                        {it.required ? '' : ` · ${t('itemOptional')}`}
                      </span>
                    </li>
                  ))}
                </ol>
                <p className="text-ink-muted">
                  {t('source')}: {x.sourceRef}
                </p>
                {page.perms.checklistCreate ? (
                  <Button variant="quiet" size="sm" onClick={() => setEditing(x)}>
                    <CopyPlus aria-hidden="true" />
                    {t('tplNewVersion')}
                  </Button>
                ) : null}
              </div>
            </WorkCard>
          ))}
        </div>
      )}
      <TemplateEditor base={editing} today={page.today} onClose={() => setEditing(null)} />
    </div>
  );
}

function TemplateEditor({
  base,
  today,
  onClose,
}: {
  base: TemplateRow | null;
  today: string;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [nameEn, setNameEn] = React.useState('');
  const [nameAr, setNameAr] = React.useState('');
  const [leavingKind, setLeavingKind] = React.useState('');
  const [validFrom, setValidFrom] = React.useState(today);
  const [sourceRef, setSourceRef] = React.useState('');
  const [items, setItems] = React.useState<Item[]>([]);
  React.useEffect(() => {
    if (!base) return;
    setNameEn(base.nameEn);
    setNameAr(base.nameAr);
    setLeavingKind(base.leavingKind ?? '');
    setValidFrom(todayRiyadh() > base.validFrom ? todayRiyadh() : base.validFrom);
    setSourceRef('');
    setItems(base.items.map((x) => ({ ...x })));
  }, [base]);
  const off = base?.direction === 'offboarding';
  const set = (n: number, patch: Partial<Item>) =>
    setItems((xs) => xs.map((x, i) => (i === n ? { ...x, ...patch } : x)));
  const valid =
    nameEn.trim() &&
    nameAr.trim() &&
    validFrom &&
    sourceRef.trim() &&
    items.length > 0 &&
    items.every(
      (x) =>
        x.titleEn.trim() &&
        x.titleAr.trim() &&
        (x.ownerKind !== 'role' || /^[a-z_]+$/.test(x.ownerRole ?? '')),
    );
  const save = () =>
    act(
      'saveChecklist',
      {
        code: base?.code,
        direction: base?.direction,
        nameEn,
        nameAr,
        leavingKind: off && leavingKind ? leavingKind : undefined,
        departmentId: base?.departmentId ?? undefined,
        validFrom,
        sourceRef,
        items: items.map((x) => ({
          titleEn: x.titleEn,
          titleAr: x.titleAr,
          ownerKind: x.ownerKind,
          ownerRole: x.ownerKind === 'role' ? x.ownerRole : undefined,
          offsetDays: Number(x.offsetDays) || 0,
          required: x.required,
          clearanceArea: off && x.area ? x.area : undefined,
          action: x.action,
        })),
      },
      t('tplSaved'),
      (r) => r.ok && onClose(),
    );
  return (
    <Dialog open={base !== null} onOpenChange={(o) => !o && onClose()}>
      <DialogContent closeLabel={t('cancel')} className="max-w-4xl">
        <DialogHeader>
          <DialogTitle>{t('tplNewVersion')}</DialogTitle>
        </DialogHeader>
        <div className="flex max-h-[65vh] flex-col gap-4 overflow-y-auto">
          <p className="text-sm text-ink-muted">{t('tplEditorText')}</p>
          <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
            <Field id="tp-en" label={t('nameEn')} required>
              <Input dir="ltr" value={nameEn} onChange={(e) => setNameEn(e.target.value)} />
            </Field>
            <Field id="tp-ar" label={t('nameAr')} required>
              <Input dir="rtl" value={nameAr} onChange={(e) => setNameAr(e.target.value)} />
            </Field>
            <Field id="tp-from" label={t('validFrom')} required>
              <Input type="date" value={validFrom} onChange={(e) => setValidFrom(e.target.value)} />
            </Field>
            <Field id="tp-src" label={t('source')} required hint={t('tplSourceHint')}>
              <Input value={sourceRef} onChange={(e) => setSourceRef(e.target.value)} />
            </Field>
            {off ? (
              <SelectField
                id="tp-lk"
                label={t('endKind')}
                value={leavingKind}
                onChange={setLeavingKind}
                choices={LEAVING.map((k) => ({ value: k, label: t(`end${pascal(k)}` as 'endOther') }))}
                hint={t('tplLeavingHint')}
              />
            ) : null}
          </div>
          <ol className="flex flex-col gap-3">
            {items.map((x, n) => (
              <li key={n} className="flex flex-col gap-3 rounded-md border border-line-soft p-3">
                <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
                  <Field id={`ti-en-${n}`} label={t('tplItemEn', { n: n + 1 })} required>
                    <Input
                      dir="ltr"
                      value={x.titleEn}
                      onChange={(e) => set(n, { titleEn: e.target.value })}
                    />
                  </Field>
                  <Field id={`ti-ar-${n}`} label={t('tplItemAr', { n: n + 1 })} required>
                    <Input
                      dir="rtl"
                      value={x.titleAr}
                      onChange={(e) => set(n, { titleAr: e.target.value })}
                    />
                  </Field>
                </div>
                <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
                  <SelectField
                    id={`ti-ok-${n}`}
                    label={t('ownerKind')}
                    value={x.ownerKind === 'user' ? 'hr' : x.ownerKind}
                    onChange={(v) => set(n, { ownerKind: v })}
                    blank={false}
                    choices={(['hr', 'manager', 'role'] as const).map((k) => ({
                      value: k,
                      label: t(`ok_${k}`),
                    }))}
                  />
                  {x.ownerKind === 'role' ? (
                    <Field id={`ti-role-${n}`} label={t('assignRole')} required>
                      <Input
                        dir="ltr"
                        value={x.ownerRole ?? ''}
                        onChange={(e) => set(n, { ownerRole: e.target.value })}
                      />
                    </Field>
                  ) : null}
                  <Field id={`ti-off-${n}`} label={t('tplOffsetLabel')}>
                    <Input
                      type="number"
                      value={String(x.offsetDays)}
                      onChange={(e) => set(n, { offsetDays: Number(e.target.value) })}
                    />
                  </Field>
                  <SelectField
                    id={`ti-act-${n}`}
                    label={t('tplAction')}
                    value={x.action}
                    onChange={(v) => set(n, { action: v })}
                    blank={false}
                    choices={(
                      ['task', 'issue_item', 'collect_document', ...(off ? ['exit_interview'] : [])] as const
                    ).map((a) => ({
                      value: a,
                      label: t(actionKey[a as keyof typeof actionKey]),
                    }))}
                  />
                  {off ? (
                    <Field id={`ti-area-${n}`} label={t('caseArea')}>
                      <Input
                        dir="ltr"
                        value={x.area ?? ''}
                        onChange={(e) => set(n, { area: e.target.value || null })}
                      />
                    </Field>
                  ) : null}
                </div>
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <label className="flex items-center gap-2 text-sm">
                    <Checkbox
                      checked={x.required}
                      onCheckedChange={(v) => set(n, { required: v === true })}
                    />
                    {t('itemRequired')}
                  </label>
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => setItems((xs) => xs.filter((_, i) => i !== n))}
                  >
                    <Trash2 aria-hidden="true" />
                    {t('tplRemoveItem')}
                  </Button>
                </div>
              </li>
            ))}
          </ol>
          <Button
            variant="quiet"
            size="sm"
            onClick={() =>
              setItems((xs) => [
                ...xs,
                {
                  titleEn: '',
                  titleAr: '',
                  ownerKind: 'hr',
                  ownerRole: null,
                  offsetDays: 0,
                  required: true,
                  area: null,
                  action: 'task',
                },
              ])
            }
          >
            <Plus aria-hidden="true" />
            {t('tplAddItem')}
          </Button>
        </div>
        <DialogFooter>
          <Button variant="ghost" onClick={onClose}>
            {t('cancel')}
          </Button>
          <Button variant="primary" disabled={pending || !valid} onClick={save}>
            {t('tplSave')}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
