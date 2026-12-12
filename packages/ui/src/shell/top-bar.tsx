'use client';
import { Bell, Building2, ChevronDown, Languages, Moon, Sun, UserRound, type LucideIcon } from 'lucide-react';
import * as React from 'react';
import { Button } from '../components/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '../components/dropdown-menu';
import { cn } from '../utils';

/** Top bar layout: page context on the start side, controls on the end side. */
export function TopBar({ start, end }: { start?: React.ReactNode; end?: React.ReactNode }) {
  return (
    <div className="flex min-w-0 flex-1 items-center justify-between gap-3">
      <div className="flex min-w-0 items-center gap-2">{start}</div>
      <div className="flex shrink-0 items-center gap-1.5">{end}</div>
    </div>
  );
}

export interface CompanyOption {
  id: string;
  name: string;
}

/** Company switcher (from executive-intelligence OrgSwitcher). */
export function CompanySwitcher({
  companies,
  activeId,
  onSelect,
  labels,
  group,
}: {
  companies: CompanyOption[];
  activeId: string;
  onSelect: (id: string) => void;
  labels: { switchCompany: string; companies: string };
  /** The Group choice (consolidation.md §3.1): present only for people who hold the group permission. */
  group?: CompanyOption;
}) {
  const active = group && activeId === group.id ? group : companies.find((c) => c.id === activeId);
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button
          variant="secondary"
          aria-label={`${labels.switchCompany}: ${active?.name ?? ''}`}
          className="max-w-64"
        >
          <Building2 aria-hidden="true" />
          <span className="hidden truncate sm:inline">{active?.name}</span>
          <ChevronDown aria-hidden="true" />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start">
        <DropdownMenuLabel>{labels.companies}</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={activeId} onValueChange={onSelect}>
          {companies.map((c) => (
            <DropdownMenuRadioItem key={c.id} value={c.id}>
              {c.name}
            </DropdownMenuRadioItem>
          ))}
          {group ? (
            <>
              <DropdownMenuSeparator />
              <DropdownMenuRadioItem value={group.id}>{group.name}</DropdownMenuRadioItem>
            </>
          ) : null}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}

/** One-click switch to the other language. `otherName` is shown in its own language ("العربية" / "English"). */
export function LanguageToggle({
  otherName,
  otherLang,
  label,
  onToggle,
}: {
  otherName: string;
  otherLang: string;
  label: string;
  onToggle: () => void;
}) {
  return (
    <Button variant="ghost" onClick={onToggle} aria-label={label} title={label}>
      <Languages aria-hidden="true" />
      <span lang={otherLang} className="hidden sm:inline">
        {otherName}
      </span>
    </Button>
  );
}

export function ThemeToggle({
  mode,
  onToggle,
  labels,
}: {
  mode: 'light' | 'dark';
  onToggle: () => void;
  labels: { toLight: string; toDark: string };
}) {
  const label = mode === 'dark' ? labels.toLight : labels.toDark;
  return (
    <Button variant="ghost" size="icon" onClick={onToggle} aria-label={label} title={label}>
      {mode === 'dark' ? <Sun aria-hidden="true" /> : <Moon aria-hidden="true" />}
    </Button>
  );
}

export interface NotificationItem {
  id: string;
  title: string;
  time: string;
  unread?: boolean;
}

export function NotificationsBell({
  items,
  labels,
}: {
  items: NotificationItem[];
  labels: { button: string; title: string; empty: string; viewAll: string };
}) {
  const unread = items.filter((i) => i.unread).length;
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="ghost" size="icon" aria-label={labels.button} className="relative">
          <Bell aria-hidden="true" />
          {unread > 0 ? (
            <span
              className="num absolute end-1 top-1 grid min-w-4 place-items-center rounded-pill bg-danger-solid px-1 text-[10px] font-bold leading-4 text-danger-fg"
              aria-hidden="true"
            >
              {unread}
            </span>
          ) : null}
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-80">
        <DropdownMenuLabel>{labels.title}</DropdownMenuLabel>
        <DropdownMenuSeparator />
        {items.length === 0 ? (
          <p className="px-3 py-4 text-sm text-ink-muted">{labels.empty}</p>
        ) : (
          items.map((n) => (
            <DropdownMenuItem key={n.id} className="items-start">
              <span
                className={cn(
                  'mt-1.5 size-2 shrink-0 rounded-pill',
                  n.unread ? 'bg-primary' : 'bg-transparent',
                )}
                aria-hidden="true"
              />
              <span className="flex min-w-0 flex-col">
                <span className={cn('text-base', n.unread && 'font-semibold')}>{n.title}</span>
                <span className="text-xs text-ink-muted">{n.time}</span>
              </span>
            </DropdownMenuItem>
          ))
        )}
        <DropdownMenuSeparator />
        <DropdownMenuItem className="justify-center font-semibold text-link">
          {labels.viewAll}
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}

export interface AccountMenuItem {
  id: string;
  label: string;
  icon: LucideIcon;
  onSelect?: () => void;
  danger?: boolean;
}

export function AccountMenu({
  name,
  email,
  items,
  label,
}: {
  name: string;
  email: string;
  items: AccountMenuItem[];
  label: string;
}) {
  // First letter of the first two words; the Arabic article "ال" is skipped (منير الششاني → م ش).
  const initials = name
    .split(/\s+/)
    .map((p) => p.replace(/^ال(?=.{2})/, '')[0])
    .slice(0, 2)
    .join(name.match(/[ء-ي]/) ? ' ' : '');
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="ghost" className="gap-2 px-1.5" aria-label={label}>
          <span
            className="grid size-8 place-items-center rounded-pill bg-brand-navy text-xs font-bold text-on-navy"
            aria-hidden="true"
          >
            {initials || <UserRound className="size-4" />}
          </span>
          <ChevronDown className="hidden sm:block" aria-hidden="true" />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-64">
        <div className="px-3 py-2">
          <p className="truncate text-base font-semibold text-ink">{name}</p>
          <p className="truncate font-latin text-sm text-ink-muted">
            <bdi>{email}</bdi>
          </p>
        </div>
        <DropdownMenuSeparator />
        {items.map((item) => {
          const Icon = item.icon;
          return (
            <DropdownMenuItem
              key={item.id}
              onSelect={item.onSelect}
              className={cn(item.danger && 'text-danger')}
            >
              <Icon className="size-4" aria-hidden="true" />
              {item.label}
            </DropdownMenuItem>
          );
        })}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
