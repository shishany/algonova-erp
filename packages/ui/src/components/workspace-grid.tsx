import * as React from 'react';
import { cn } from '../utils';

/** Responsive grid of workspace cards: 1, 2, 3 or 4 columns (ADR-0010). A card may span two with `WorkCard span={2}`. */
export function WorkspaceGrid({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return (
    <div
      className={cn('grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-4', className)}
      {...props}
    />
  );
}

export interface WorkCardProps extends Omit<React.HTMLAttributes<HTMLElement>, 'title'> {
  title: string;
  /** Info text shown as a tooltip on the header icon; the accounting term goes here. */
  info?: string;
  /** One action at most, shown in the footer. */
  action?: React.ReactNode;
  /** Footer line, e.g. computed time. */
  footer?: React.ReactNode;
  span?: 1 | 2;
  /** Dense variant: tighter padding for list and chart cards. */
  dense?: boolean;
  /** Designed states. */
  state?: 'ready' | 'loading' | 'empty' | 'stale' | 'error';
  /** Words for the non-ready states, already translated. */
  stateText?: string;
}

/** The card shell (ADR-0010): header, body, footer and an optional action; one shell for the four card kinds. */
export function WorkCard({
  title,
  info,
  action,
  footer,
  span = 1,
  dense,
  state = 'ready',
  stateText,
  className,
  children,
  ...props
}: WorkCardProps) {
  return (
    <section
      className={cn(
        'flex min-w-0 flex-col rounded-card border bg-card shadow-card',
        state === 'error' ? 'border-danger' : 'border-line',
        span === 2 && 'sm:col-span-2',
        dense ? 'gap-2 p-3' : 'gap-3 p-4',
        className,
      )}
      aria-busy={state === 'loading'}
      {...props}
    >
      <header className="flex items-center justify-between gap-2">
        <h3 className="min-w-0 truncate text-sm font-semibold text-ink-muted" title={info}>
          {title}
        </h3>
        {state === 'stale' ? (
          <span className="shrink-0 rounded-pill bg-warning-bg px-2 py-0.5 text-xs font-semibold text-warning">
            {stateText}
          </span>
        ) : null}
      </header>
      {state === 'loading' ? (
        <div className="h-16 animate-pulse rounded-control bg-neutral-bg" aria-hidden="true" />
      ) : state === 'empty' || state === 'error' ? (
        <p className={cn('text-sm', state === 'error' ? 'text-danger' : 'text-ink-muted')}>{stateText}</p>
      ) : (
        <div className="min-w-0 flex-1">{children}</div>
      )}
      {action || footer ? (
        <footer className="flex items-center justify-between gap-2 text-xs text-ink-muted">
          <span>{footer}</span>
          {action}
        </footer>
      ) : null}
    </section>
  );
}
