import { ChevronRight } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';

export interface BreadcrumbItem {
  label: string;
  href?: string;
}

/** Breadcrumb trail. The separator chevron mirrors in RTL; the last item is the current page. */
export function Breadcrumb({
  items,
  label,
  className,
}: {
  items: BreadcrumbItem[];
  /** Accessible name of the nav, e.g. "Breadcrumb" / "مسار التنقل". */
  label: string;
  className?: string;
}) {
  return (
    <nav aria-label={label} className={className}>
      <ol className="flex flex-wrap items-center gap-1 text-sm text-ink-muted">
        {items.map((item, i) => {
          const last = i === items.length - 1;
          return (
            <li key={`${item.label}-${i}`} className="flex items-center gap-1">
              {item.href && !last ? (
                <a href={item.href} className="text-link hover:text-link-hover hover:underline">
                  {item.label}
                </a>
              ) : (
                <span
                  className={cn(last && 'font-semibold text-ink')}
                  aria-current={last ? 'page' : undefined}
                >
                  {item.label}
                </span>
              )}
              {last ? null : <ChevronRight className="size-3.5 rtl:-scale-x-100" aria-hidden="true" />}
            </li>
          );
        })}
      </ol>
    </nav>
  );
}
