import * as React from 'react';
import { cn } from '../utils';

export function Table({ className, ...props }: React.TableHTMLAttributes<HTMLTableElement>) {
  return (
    <div className="w-full overflow-x-auto">
      <table className={cn('w-full border-collapse text-base', className)} {...props} />
    </div>
  );
}
export function TableHeader(props: React.HTMLAttributes<HTMLTableSectionElement>) {
  return <thead {...props} />;
}
export function TableBody(props: React.HTMLAttributes<HTMLTableSectionElement>) {
  return <tbody {...props} />;
}
export function TableRow({ className, ...props }: React.HTMLAttributes<HTMLTableRowElement>) {
  return <tr className={cn('hover:bg-subtle', className)} {...props} />;
}
/** Numeric columns: pass `numeric` to end-align (right in LTR, left in RTL) with tabular digits. */
export function TableHead({
  className,
  numeric,
  ...props
}: React.ThHTMLAttributes<HTMLTableCellElement> & { numeric?: boolean }) {
  return (
    <th
      className={cn(
        'border-b border-line px-3 py-2.5 text-start text-xs uppercase tracking-wide font-semibold text-ink-muted',
        numeric && 'text-end',
        className,
      )}
      {...props}
    />
  );
}
export function TableCell({
  className,
  numeric,
  ...props
}: React.TdHTMLAttributes<HTMLTableCellElement> & { numeric?: boolean }) {
  return (
    <td
      className={cn(
        'border-b border-line-soft px-3 py-3 text-ink',
        numeric && 'text-end font-latin tabular-nums',
        className,
      )}
      {...props}
    />
  );
}
