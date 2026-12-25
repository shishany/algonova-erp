'use client';
import { Button, DataTable, type DataTableColumn, PageHeader } from '@algonova/ui';
import { Plus } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { ListPage } from '../../../lib/objects';
import { usePreferences } from '../../providers';
import { Chip, useValue, type FieldInfo } from './object-parts';

type Row = Record<string, unknown>;

/** A list drawn from the screen definition: columns, labels and filters come from it; the first column opens the record. */
export function ListView({
  page,
  basePath,
  newHref,
}: {
  page: ListPage;
  basePath: string;
  /** The form that creates a record, when there is one: shows the primary "New" action. */
  newHref?: string;
}) {
  const t = useTranslations('objects');
  const tf = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const v = useValue(page.lists, page.links);
  const [status, setStatus] = React.useState<string | null>(null);
  const statusField = page.screen.statusField;
  const statusOptions = statusField
    ? (page.lists[page.screen.fields.find((f) => f.code === statusField)?.valueList ?? ''] ?? [])
    : [];
  const text = (f: FieldInfo, r: Row) => {
    const x = r[f.code];
    if (x === null || x === undefined) return '';
    if (f.type === 'link') return page.links[String(x)]?.t[locale] ?? '';
    if (f.type === 'choice')
      return page.lists[f.valueList ?? '']?.find((o) => o.code === x)?.label ?? String(x);
    return String(x);
  };
  const cols = page.screen.columns
    .map((c, k) => ({ c, f: page.screen.fields.find((x) => x.code === c.field) as FieldInfo | undefined, k }))
    .filter((x): x is { c: (typeof x)['c']; f: FieldInfo; k: number } => !!x.f);
  const columns: DataTableColumn<Row>[] = cols.map(({ f, k }) => ({
    id: f.code,
    header: f.label,
    cell: (r: Row) =>
      k === 0 ? (
        <Link
          href={`${basePath}/${String(r['id'])}`}
          className="text-link hover:text-link-hover hover:underline"
        >
          <bdi className="num">{text(f, r) || String(r['id']).slice(0, 8)}</bdi>
        </Link>
      ) : (
        v.render(f, r)
      ),
    sortValue: (r: Row) => text(f, r),
    filterValue: (r: Row) => text(f, r),
    hideable: k !== 0,
    numeric: f.type === 'money',
  }));
  const rows = (page.rows as Row[]).filter((r) => !status || r[statusField ?? ''] === status);
  return (
    <div className="flex flex-col gap-4">
      <PageHeader
        title={page.screen.title}
        description={t('listText')}
        actions={
          newHref ? (
            <Button variant="primary" asChild>
              <Link href={newHref}>
                <Plus aria-hidden="true" />
                {tf('invNew')}
              </Link>
            </Button>
          ) : undefined
        }
      />
      {statusOptions.length ? (
        <div className="flex flex-wrap gap-2" role="group" aria-label={t('statusFilter')}>
          {[{ code: null as string | null, label: t('all') }, ...statusOptions].map((o) => (
            <button
              key={o.code ?? 'all'}
              type="button"
              aria-pressed={status === o.code}
              onClick={() => setStatus(o.code)}
              className="rounded-pill border border-line px-3 py-1 text-sm aria-pressed:border-primary aria-pressed:bg-hover"
            >
              {o.code ? <Chip code={o.code} label={o.label} /> : o.label}{' '}
              <bdi className="num text-ink-muted">
                {o.code ? (page.counts[o.code] ?? 0) : Object.values(page.counts).reduce((a, b) => a + b, 0)}
              </bdi>
            </button>
          ))}
        </div>
      ) : null}
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => String(r['id'])}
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
    </div>
  );
}
