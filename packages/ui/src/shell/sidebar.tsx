import { PanelLeftClose, PanelLeftOpen, Star, type LucideIcon } from 'lucide-react';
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

/** Pinning items to favorites: a star on each item (core/navigation-shell.md §3.3). */
export interface SidebarPins {
  ids: ReadonlySet<string>;
  onToggle: (item: NavItem, pinned: boolean) => void;
  /** Accessible name of the star, e.g. "Pin Invoices to favorites". */
  label: (item: NavItem, pinned: boolean) => string;
}

const control =
  'rounded-control text-sidebar-fg hover:bg-sidebar-active focus-visible:shadow-focus focus-visible:outline-none';

/**
 * Sidebar with module groups. The active item has a sky marker on the start edge and a tinted background. It can
 * collapse to icons, where the names show as tooltips and stay available to screen readers.
 */
export function Sidebar({
  logo,
  mark,
  switcher,
  groups,
  activeId,
  label,
  footer,
  pins,
  collapse,
}: {
  logo: React.ReactNode;
  /** The logo for the collapsed width. */
  mark?: React.ReactNode;
  /** The module switcher, beside the logo. */
  switcher?: React.ReactNode;
  groups: NavGroup[];
  activeId?: string;
  /** Accessible name of the navigation, e.g. "Modules". */
  label: string;
  footer?: React.ReactNode;
  pins?: SidebarPins;
  /** Offers the collapse-to-icons button. */
  collapse?: {
    collapsed: boolean;
    onToggle: () => void;
    labels: { collapse: string; expand: string };
  };
}) {
  const collapsed = collapse?.collapsed ?? false;
  const CollapseIcon = collapsed ? PanelLeftOpen : PanelLeftClose;
  const collapseLabel = collapse && (collapsed ? collapse.labels.expand : collapse.labels.collapse);
  return (
    <div className="flex h-full flex-col bg-sidebar text-sidebar-fg">
      <div
        className={cn(
          'flex shrink-0 items-center gap-2',
          collapsed ? 'flex-col justify-center py-3' : 'h-16 justify-between pe-3 ps-5',
        )}
      >
        {collapsed ? (mark ?? logo) : logo}
        {switcher}
      </div>
      <nav aria-label={label} className={cn('flex-1 overflow-y-auto pb-4', collapsed ? 'px-2' : 'px-3')}>
        {groups.map((g) => (
          <div key={g.id} className="mt-4 first:mt-1">
            <h2
              className={cn(
                collapsed
                  ? 'sr-only'
                  : 'px-3 pb-1.5 text-xs font-semibold uppercase tracking-wide text-sidebar-muted',
              )}
            >
              {g.label}
            </h2>
            {collapsed ? <div className="mx-2 mb-2 h-px bg-sidebar-active" aria-hidden="true" /> : null}
            <ul className="flex flex-col gap-0.5">
              {g.items.map((item) => {
                const active = item.id === activeId;
                const Icon = item.icon;
                const pinned = pins?.ids.has(item.id) ?? false;
                return (
                  <li key={item.id} className="group relative">
                    <a
                      href={item.href}
                      aria-current={active ? 'page' : undefined}
                      title={collapsed ? item.label : undefined}
                      className={cn(
                        control,
                        'relative flex items-center gap-3 py-2 text-base transition-colors duration-fast',
                        collapsed ? 'justify-center px-2' : 'px-3',
                        pins && !collapsed && 'pe-9',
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
                      <span className={cn(collapsed ? 'sr-only' : 'min-w-0 flex-1 truncate')}>
                        {item.label}
                      </span>
                      {item.badge && !collapsed ? (
                        <span className="num rounded-pill bg-brand-sky px-2 text-xs font-semibold text-on-sky">
                          {item.badge}
                        </span>
                      ) : null}
                    </a>
                    {pins && !collapsed ? (
                      <button
                        type="button"
                        aria-pressed={pinned}
                        aria-label={pins.label(item, pinned)}
                        title={pins.label(item, pinned)}
                        onClick={() => pins.onToggle(item, !pinned)}
                        className={cn(
                          control,
                          'absolute end-1 top-1/2 -translate-y-1/2 p-1.5',
                          // Shown on hover and keyboard focus; always on touch screens.
                          'opacity-0 focus-visible:opacity-100 group-focus-within:opacity-100 group-hover:opacity-100',
                          '[@media(hover:none)]:opacity-100',
                        )}
                      >
                        <Star
                          className={cn('size-3.5', pinned && 'fill-current text-brand-gold')}
                          aria-hidden="true"
                        />
                      </button>
                    ) : null}
                  </li>
                );
              })}
            </ul>
          </div>
        ))}
      </nav>
      {footer ? <div className="border-t border-sidebar-active p-4">{footer}</div> : null}
      {collapse ? (
        <div className={cn('border-t border-sidebar-active p-2', collapsed && 'flex justify-center')}>
          <button
            type="button"
            onClick={collapse.onToggle}
            aria-label={collapseLabel}
            title={collapseLabel}
            className={cn(control, 'flex items-center gap-3 px-3 py-2 text-sm', !collapsed && 'w-full')}
          >
            <CollapseIcon className="size-4 shrink-0 rtl:-scale-x-100" aria-hidden="true" />
            {collapsed ? null : <span>{collapseLabel}</span>}
          </button>
        </div>
      ) : null}
    </div>
  );
}
