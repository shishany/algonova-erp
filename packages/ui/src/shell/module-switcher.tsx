'use client';
import { LayoutGrid, type LucideIcon } from 'lucide-react';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuTrigger,
} from '../components/dropdown-menu';

export interface ModuleOption {
  id: string;
  name: string;
  icon: LucideIcon;
}

/** The grid button beside the logo: every module the person may open, the current one marked. */
export function ModuleSwitcher({
  modules,
  activeId,
  onSelect,
  label,
  dir,
}: {
  modules: ModuleOption[];
  activeId: string;
  onSelect: (id: string) => void;
  /** e.g. "Switch module". */
  label: string;
  dir: 'ltr' | 'rtl';
}) {
  return (
    <DropdownMenu dir={dir}>
      <DropdownMenuTrigger
        aria-label={label}
        title={label}
        className="grid size-9 shrink-0 place-items-center rounded-control text-sidebar-fg hover:bg-sidebar-active focus-visible:shadow-focus focus-visible:outline-none"
      >
        <LayoutGrid className="size-5" aria-hidden="true" />
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start" className="w-56">
        <DropdownMenuLabel>{label}</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={activeId} onValueChange={onSelect}>
          {modules.map((m) => {
            const Icon = m.icon;
            return (
              <DropdownMenuRadioItem key={m.id} value={m.id}>
                <Icon className="size-4 shrink-0 text-ink-muted" aria-hidden="true" />
                {m.name}
              </DropdownMenuRadioItem>
            );
          })}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
