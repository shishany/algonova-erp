import { Inbox, type LucideIcon } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';

/** Shown when a list or page has nothing yet (from NextComply): icon, title, one plain line and the next action. */
export function EmptyState({
  icon: Icon = Inbox,
  title,
  text,
  action,
  className,
}: {
  icon?: LucideIcon;
  title: string;
  text?: string;
  action?: React.ReactNode;
  className?: string;
}) {
  return (
    <div className={cn('flex flex-col items-center gap-3 px-6 py-10 text-center', className)}>
      <div className="grid size-12 place-items-center rounded-pill bg-primary-tint text-primary-strong">
        <Icon className="size-6" aria-hidden="true" />
      </div>
      <h3 className="text-md font-semibold text-ink">{title}</h3>
      {text ? <p className="max-w-md text-sm text-ink-muted">{text}</p> : null}
      {action}
    </div>
  );
}
