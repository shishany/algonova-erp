'use client';
import {
  Badge,
  Button,
  DataTable,
  type DataTableColumn,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  Field,
  Input,
  PageHeader,
  StatusPill,
  type StatusTone,
  Textarea,
  useToast,
} from '@algonova/ui';
import { LayoutGrid, Plus, Table2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { RequestsPage } from '../../../lib/engine';
import { usePreferences } from '../../providers';
import { cancelRequestAction, createRequestAction, submitRequestAction } from './actions';

type Row = Record<string, unknown>;
const TONES: Record<string, StatusTone> = {
  draft: 'neutral',
  in_approval: 'info',
  approved: 'success',
  rejected: 'danger',
  cancelled: 'neutral',
};

/** The list, board and create form are drawn from the resolved definition: fields, labels, order and options come from it. */
export function RequestsView({ page }: { page: RequestsPage }) {
  const t = useTranslations('purchasing');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const [view, setView] = React.useState<'table' | 'board'>('table');
  const [pending, startTransition] = React.useTransition();
  const fieldOf = (code: string) => page.screen.fields.find((f) => f.code === code);
  const label = (list: string | undefined, code: unknown) =>
    (list ? page.lists[list]?.find((o) => o.code === code)?.label : undefined) ?? String(code ?? '');
  const statusList = fieldOf('status')?.valueList;

  function act(
    fn: (i: unknown, k: string) => Promise<{ ok: boolean; code?: string; message?: string }>,
    input: unknown,
    done: string,
  ) {
    startTransition(async () => {
      const r = await fn(input, crypto.randomUUID());
      toast(
        r.ok
          ? { title: done, tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
    });
  }

  const cell = (row: Row, code: string, chip?: boolean): React.ReactNode => {
    const f = fieldOf(code);
    const v = row[code];
    if (v === null || v === undefined || v === '') return tc('notAvailable');
    if (chip && code === 'status')
      return <StatusPill tone={TONES[String(v)] ?? 'neutral'}>{label(statusList, v)}</StatusPill>;
    if (f?.type === 'money')
      return (
        <bdi className="num">
          {String(v)} {String(row[f.currencyField ?? 'currency'] ?? '')}
        </bdi>
      );
    if (f?.valueList) return label(f.valueList, v);
    if (f?.type === 'date') return <bdi className="num">{String(v).slice(0, 10)}</bdi>;
    return String(v);
  };

  const columns: DataTableColumn<Row>[] = [
    ...page.screen.columns.map(({ field, chip }) => {
      const f = fieldOf(field);
      return {
        id: field,
        header: f?.label ?? field,
        cell: (r: Row) => cell(r, field, chip),
        sortValue: (r: Row) => String(r[field] ?? ''),
        filterValue: (r: Row) => String(r[field] ?? ''),
        numeric: f?.type === 'money',
        hideable: field !== 'title',
      } satisfies DataTableColumn<Row>;
    }),
    {
      id: 'actions',
      header: t('actions'),
      hideable: false,
      cell: (r) =>
        r.status === 'draft' ? (
          <span className="flex gap-1">
            <Button
              size="sm"
              disabled={pending}
              onClick={() => act(submitRequestAction, { id: r.id }, t('submitted'))}
            >
              {t('submit')}
            </Button>
            <Button
              size="sm"
              variant="ghost"
              disabled={pending}
              onClick={() => act(cancelRequestAction, { id: r.id }, t('cancelled'))}
            >
              {t('cancel')}
            </Button>
          </span>
        ) : null,
    },
  ];

  const statuses = page.lists[statusList ?? '']?.map((o) => o.code) ?? [];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={page.screen.title}
        description={t('description')}
        actions={
          <>
            <Button variant="secondary" onClick={() => setView(view === 'table' ? 'board' : 'table')}>
              {view === 'table' ? <LayoutGrid aria-hidden="true" /> : <Table2 aria-hidden="true" />}
              {view === 'table' ? t('showBoard') : t('showTable')}
            </Button>
            <CreateRequest page={page} />
          </>
        }
      />
      {view === 'table' ? (
        <DataTable
          columns={columns}
          rows={page.rows}
          getRowId={(r) => String(r.id)}
          locale={locale}
          caption={page.screen.title}
          labels={{
            filterPlaceholder: t('filterPlaceholder'),
            filterLabel: t('filterLabel'),
            columns: t('columns'),
            sortBy: (header) => t('sortBy', { header }),
            noResults: t('noResults'),
            rowCount: (shown, total) => t('rowCount', { shown, total }),
          }}
        />
      ) : (
        <div className="grid gap-4 md:grid-cols-3 xl:grid-cols-5">
          {statuses.map((s) => (
            <section
              key={s}
              className="rounded-lg border border-line bg-surface p-3"
              aria-label={label(statusList, s)}
            >
              <h2 className="mb-2 flex items-center justify-between text-sm font-semibold">
                {label(statusList, s)}
                <Badge tone="outline">{page.rows.filter((r) => r.status === s).length}</Badge>
              </h2>
              <ul className="flex flex-col gap-2">
                {page.rows
                  .filter((r) => r.status === s)
                  .map((r) => (
                    <li key={String(r.id)} className="rounded-md border border-line p-2 text-sm">
                      <bdi className="num text-xs text-ink-muted">{String(r.doc_no ?? '')}</bdi>
                      <div>{String(r.title)}</div>
                      <div className="text-ink-muted">{cell(r, 'net_amount')}</div>
                    </li>
                  ))}
              </ul>
            </section>
          ))}
        </div>
      )}
    </div>
  );
}

function CreateRequest({ page }: { page: RequestsPage }) {
  const t = useTranslations('purchasing');
  const te = useTranslations('errors');
  const { toast } = useToast();
  const [open, setOpen] = React.useState(false);
  const [values, setValues] = React.useState<Record<string, string>>({});
  const [pending, startTransition] = React.useTransition();
  // The form is the object screen's own fields: whatever the definition (and the company's custom fields) say.
  const fields = page.form.fields.filter((f) => !f.readOnly && f.code !== 'status' && f.code !== 'doc_no');

  function save() {
    startTransition(async () => {
      const clean = Object.fromEntries(Object.entries(values).filter(([, v]) => v !== ''));
      const custom = Object.fromEntries(Object.entries(clean).filter(([k]) => k.startsWith('x_')));
      const base = Object.fromEntries(Object.entries(clean).filter(([k]) => !k.startsWith('x_')));
      const r = await createRequestAction(
        { values: { ...base, ...(Object.keys(custom).length ? { custom } : {}) } },
        crypto.randomUUID(),
      );
      if (r.ok) {
        toast({ title: t('created'), tone: 'success' });
        setOpen(false);
        setValues({});
      } else toast({ title: te(r.code as 'failed'), description: r.message, tone: 'error' });
    });
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button>
          <Plus aria-hidden="true" />
          {t('add')}
        </Button>
      </DialogTrigger>
      <DialogContent closeLabel={t('close')}>
        <DialogHeader>
          <DialogTitle>{t('add')}</DialogTitle>
          <DialogDescription>{t('addText')}</DialogDescription>
        </DialogHeader>
        <div className="grid gap-4 sm:grid-cols-2">
          {fields.map((f) => {
            const options = f.valueList ? page.lists[f.valueList] : undefined;
            return (
              <Field
                key={f.code}
                id={`f_${f.code}`}
                label={f.label}
                required={f.required}
                requiredLabel={t('required')}
              >
                {f.type === 'longtext' ? (
                  <Textarea
                    value={values[f.code] ?? ''}
                    onChange={(e) => setValues({ ...values, [f.code]: e.target.value })}
                  />
                ) : options ? (
                  <select
                    id={`f_${f.code}`}
                    className="h-10 w-full rounded-md border border-line bg-surface px-3 text-base"
                    value={values[f.code] ?? ''}
                    onChange={(e) => setValues({ ...values, [f.code]: e.target.value })}
                  >
                    <option value="">{t('choose')}</option>
                    {options.map((o) => (
                      <option key={o.code} value={o.code}>
                        {o.label}
                      </option>
                    ))}
                  </select>
                ) : (
                  <Input
                    type={f.type === 'date' ? 'date' : 'text'}
                    inputMode={f.type === 'money' || f.type === 'decimal' ? 'decimal' : undefined}
                    value={values[f.code] ?? ''}
                    onChange={(e) => setValues({ ...values, [f.code]: e.target.value })}
                  />
                )}
              </Field>
            );
          })}
        </div>
        <DialogFooter>
          <Button disabled={pending} onClick={save}>
            {t('save')}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
