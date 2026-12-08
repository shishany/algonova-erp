'use client';
import { ArrowDown, ArrowUp, ArrowUpDown, Columns3, Search } from 'lucide-react';
import * as React from 'react';
import { compareValues, type SortValue } from '../sort';
import { cn } from '../utils';
import { Button } from './button';
import {
  DropdownMenu,
  DropdownMenuCheckboxItem,
  DropdownMenuContent,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from './dropdown-menu';
import { EmptyState } from './empty-state';
import { Input } from './input';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from './table';

export interface DataTableColumn<Row> {
  id: string;
  header: string;
  cell: (row: Row) => React.ReactNode;
  /** Value used for sorting; omit to make the column unsortable. Decimal strings sort exactly. */
  sortValue?: (row: Row) => SortValue;
  /** Text searched by the filter box; omit to leave the column out of the search. */
  filterValue?: (row: Row) => string;
  /** End-aligned, tabular digits (amounts, quantities). */
  numeric?: boolean;
  /** False keeps the column always visible (not offered in the column chooser). Default true. */
  hideable?: boolean;
  /** Hidden until the user turns it on in the column chooser. */
  defaultHidden?: boolean;
}

export interface DataTableLabels {
  filterPlaceholder: string;
  filterLabel: string;
  columns: string;
  /** Accessible name of a sort button, e.g. (header) => `Sort by ${header}`. */
  sortBy: (header: string) => string;
  noResults: string;
  noResultsHint?: string;
  /** e.g. (shown, total) => `${shown} of ${total} rows`. */
  rowCount: (shown: number, total: number) => string;
}

type Sort = { id: string; dir: 'asc' | 'desc' } | null;

/**
 * Data table with sorting, a text filter and a column chooser. Sorting uses the locale's collation for text and
 * exact comparison for decimal amounts. Every label is passed in by the screen (no hard-coded text).
 */
export function DataTable<Row>({
  columns,
  rows,
  getRowId,
  labels,
  locale,
  caption,
  toolbar,
  className,
}: {
  columns: DataTableColumn<Row>[];
  rows: Row[];
  getRowId: (row: Row) => string;
  labels: DataTableLabels;
  locale: string;
  /** Accessible table caption (visually hidden). */
  caption?: string;
  /** Extra controls on the toolbar (filters, actions). */
  toolbar?: React.ReactNode;
  className?: string;
}) {
  const [query, setQuery] = React.useState('');
  const [sort, setSort] = React.useState<Sort>(null);
  const [hidden, setHidden] = React.useState<Set<string>>(
    () => new Set(columns.filter((c) => c.defaultHidden).map((c) => c.id)),
  );
  const filterId = React.useId();

  const collator = React.useMemo(
    () => new Intl.Collator(locale, { numeric: true, sensitivity: 'base' }),
    [locale],
  );
  const visible = columns.filter((c) => !hidden.has(c.id));

  const shown = React.useMemo(() => {
    const q = query.trim().toLocaleLowerCase(locale);
    let out = q
      ? rows.filter((r) =>
          columns.some((c) => c.filterValue?.(r).toLocaleLowerCase(locale).includes(q) ?? false),
        )
      : rows;
    const col = sort ? columns.find((c) => c.id === sort.id) : undefined;
    if (sort && col?.sortValue) {
      const get = col.sortValue;
      out = [...out].sort((a, b) => {
        const cmp = compareValues(get(a), get(b), collator);
        return sort.dir === 'asc' ? cmp : -cmp;
      });
    }
    return out;
  }, [rows, columns, query, sort, collator, locale]);

  function toggleSort(id: string) {
    setSort((s) => (s?.id !== id ? { id, dir: 'asc' } : s.dir === 'asc' ? { id, dir: 'desc' } : null));
  }

  return (
    <div className={cn('flex flex-col gap-3', className)}>
      <div className="flex flex-wrap items-center gap-2">
        <div className="relative min-w-56 flex-1">
          <Search
            className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-ink-muted"
            aria-hidden="true"
          />
          <label htmlFor={filterId} className="sr-only">
            {labels.filterLabel}
          </label>
          <Input
            id={filterId}
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={labels.filterPlaceholder}
            className="ps-9"
          />
        </div>
        {toolbar}
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <Button variant="secondary">
              <Columns3 aria-hidden="true" />
              {labels.columns}
            </Button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            <DropdownMenuLabel>{labels.columns}</DropdownMenuLabel>
            <DropdownMenuSeparator />
            {columns
              .filter((c) => c.hideable !== false)
              .map((c) => (
                <DropdownMenuCheckboxItem
                  key={c.id}
                  checked={!hidden.has(c.id)}
                  onSelect={(e) => e.preventDefault()}
                  onCheckedChange={(on) =>
                    setHidden((prev) => {
                      const next = new Set(prev);
                      if (on) next.delete(c.id);
                      else next.add(c.id);
                      return next;
                    })
                  }
                >
                  {c.header}
                </DropdownMenuCheckboxItem>
              ))}
          </DropdownMenuContent>
        </DropdownMenu>
      </div>

      <div className="overflow-hidden rounded-card border border-line bg-card">
        <Table>
          {caption ? <caption className="sr-only">{caption}</caption> : null}
          <TableHeader>
            <tr>
              {visible.map((c) => {
                const active = sort?.id === c.id ? sort.dir : undefined;
                const Icon = active === 'asc' ? ArrowUp : active === 'desc' ? ArrowDown : ArrowUpDown;
                return (
                  <TableHead
                    key={c.id}
                    numeric={c.numeric}
                    aria-sort={active === 'asc' ? 'ascending' : active === 'desc' ? 'descending' : undefined}
                  >
                    {c.sortValue ? (
                      <button
                        type="button"
                        onClick={() => toggleSort(c.id)}
                        aria-label={labels.sortBy(c.header)}
                        className={cn(
                          'inline-flex items-center gap-1 rounded-sm uppercase tracking-wide hover:text-ink focus-visible:shadow-focus focus-visible:outline-none',
                          active && 'text-ink',
                        )}
                      >
                        {c.header}
                        <Icon className={cn('size-3.5', !active && 'opacity-50')} aria-hidden="true" />
                      </button>
                    ) : (
                      c.header
                    )}
                  </TableHead>
                );
              })}
            </tr>
          </TableHeader>
          <TableBody>
            {shown.map((row) => (
              <TableRow key={getRowId(row)}>
                {visible.map((c) => (
                  <TableCell key={c.id} numeric={c.numeric}>
                    {c.cell(row)}
                  </TableCell>
                ))}
              </TableRow>
            ))}
          </TableBody>
        </Table>
        {shown.length === 0 ? <EmptyState title={labels.noResults} text={labels.noResultsHint} /> : null}
      </div>
      <p className="text-sm text-ink-muted" aria-live="polite">
        {labels.rowCount(shown.length, rows.length)}
      </p>
    </div>
  );
}
