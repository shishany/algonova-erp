import { type LucideIcon } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';

export interface NavItem {
  id: string;
  label: string;
  href: string;
  icon: LucideIcon;
  /** Optional count shown on the end side (e.g. items awaiting approval). */
  badge?: string;
}

export interface NavGroup {
  id: string;
  label: string;
  items: NavItem[];
}

/** Sidebar with module groups. The active item has a sky marker on the start edge and a tinted background. */
export function Sidebar({
  logo,
  groups,
  activeId,
  label,
  footer,
}: {
  logo: React.ReactNode;
  groups: NavGroup[];
  activeId?: string;
  /** Accessible name of the navigation, e.g. "Modules". */
  label: string;
  footer?: React.ReactNode;
}) {
  return (
    <div className="flex h-full flex-col bg-sidebar text-sidebar-fg">
      <div className="flex h-16 shrink-0 items-center px-5">{logo}</div>
      <nav aria-label={label} className="flex-1 overflow-y-auto px-3 pb-4">
        {groups.map((g) => (
          <div key={g.id} className="mt-4 first:mt-1">
            <h2 className="px-3 pb-1.5 text-xs font-semibold uppercase tracking-wide text-sidebar-muted">
              {g.label}
            </h2>
            <ul className="flex flex-col gap-0.5">
              {g.items.map((item) => {
                const active = item.id === activeId;
                const Icon = item.icon;
                return (
                  <li key={item.id}>
                    <a
                      href={item.href}
                      aria-current={active ? 'page' : undefined}
                      className={cn(
                        'relative flex items-center gap-3 rounded-control px-3 py-2 text-base text-sidebar-fg transition-colors duration-fast',
                        'hover:bg-sidebar-active focus-visible:shadow-focus focus-visible:outline-none',
                        active && 'bg-sidebar-active font-semibold',
                      )}
                    >
                      {active ? (
                        <span
                          className="absolute inset-y-1.5 start-0 w-1 rounded-pill bg-brand-sky"
                          aria-hidden="true"
                        />
                      ) : null}
                      <Icon className="size-4 shrink-0" aria-hidden="true" />
                      <span className="min-w-0 flex-1 truncate">{item.label}</span>
                      {item.badge ? (
                        <span className="num rounded-pill bg-brand-sky px-2 text-xs font-semibold text-on-sky">
                          {item.badge}
                        </span>
                      ) : null}
                    </a>
                  </li>
                );
              })}
            </ul>
          </div>
        ))}
      </nav>
      {footer ? <div className="border-t border-sidebar-active p-4">{footer}</div> : null}
    </div>
  );
}
