'use client';
import { Search, Star, type LucideIcon } from 'lucide-react';
import * as React from 'react';
import { Button } from '../components/button';
import { Dialog, DialogContent, DialogTitle, DialogTrigger } from '../components/dialog';
import { cn } from '../utils';
import { matchesSearch } from './nav-model';

export interface PaletteItem {
  id: string;
  label: string;
  /** Heading the item sits under, usually its module. */
  group: string;
  icon: LucideIcon;
  /** Extra names to match: the other language, the module name. */
  keywords?: string[];
  /** Position among the favorites (0 first); absent when not pinned. */
  pinned?: number;
}

export interface PaletteLabels {
  /** Text of the button that opens the palette. */
  open: string;
  title: string;
  placeholder: string;
  empty: string;
  close: string;
  favorites: string;
}

/**
 * Ctrl/Cmd+K search over every screen the person may open (core/navigation-shell.md §3.2). Renders its own button.
 * The caller passes only permitted items; favorites come first while the box is empty.
 */
export function CommandPalette({
  items,
  onSelect,
  labels,
}: {
  items: PaletteItem[];
  onSelect: (id: string) => void;
  labels: PaletteLabels;
}) {
  const [open, setOpen] = React.useState(false);
  const [query, setQuery] = React.useState('');
  const [index, setIndex] = React.useState(0);
  const [shortcut, setShortcut] = React.useState('Ctrl K');
  const listId = React.useId();

  React.useEffect(() => {
    if (/Mac|iPhone|iPad/.test(navigator.userAgent)) setShortcut('⌘ K');
    const onKey = (e: KeyboardEvent) => {
      // `code` is the physical key, so the shortcut also works on an Arabic keyboard layout.
      if ((e.ctrlKey || e.metaKey) && !e.shiftKey && !e.altKey && e.code === 'KeyK') {
        e.preventDefault();
        setOpen((v) => !v);
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);

  React.useEffect(() => {
    setQuery('');
    setIndex(0);
  }, [open]);

  // Groups in the order they first appear; the results are numbered across groups for the arrow keys.
  const groups = React.useMemo(() => {
    const found = items.filter((i) => matchesSearch([i.label, ...(i.keywords ?? [])], query));
    const byName = new Map<string, PaletteItem[]>();
    for (const item of found) {
      const name = !query && item.pinned !== undefined ? labels.favorites : item.group;
      byName.set(name, [...(byName.get(name) ?? []), item]);
    }
    byName.get(labels.favorites)?.sort((a, b) => (a.pinned ?? 0) - (b.pinned ?? 0));
    const ordered = [...byName].sort(([a], [b]) =>
      a === labels.favorites ? -1 : b === labels.favorites ? 1 : 0,
    );
    return ordered;
  }, [items, query, labels.favorites]);
  const flat = groups.flatMap(([, list]) => list);
  const active = flat[Math.min(index, flat.length - 1)];
  const optionId = (id: string) => `${listId}-${id}`;

  React.useEffect(() => {
    if (open && active) document.getElementById(optionId(active.id))?.scrollIntoView({ block: 'nearest' });
  });

  const choose = (id: string) => {
    setOpen(false);
    onSelect(id);
  };

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="secondary" aria-label={labels.open} title={labels.open}>
          <Search aria-hidden="true" />
          <span className="hidden text-ink-muted md:inline">{labels.open}</span>
          <kbd className="hidden rounded-sm border border-line px-1.5 font-latin text-xs text-ink-muted md:inline">
            <bdi>{shortcut}</bdi>
          </kbd>
        </Button>
      </DialogTrigger>
      <DialogContent
        closeLabel={labels.close}
        aria-describedby={undefined}
        className="top-[10vh] mb-auto max-w-xl gap-0 overflow-hidden p-0"
      >
        <DialogTitle className="sr-only">{labels.title}</DialogTitle>
        <div className="flex items-center gap-3 border-b border-line pe-12 ps-4">
          <Search className="size-4 shrink-0 text-ink-muted" aria-hidden="true" />
          <input
            autoFocus
            role="combobox"
            aria-expanded="true"
            aria-controls={listId}
            aria-activedescendant={active ? optionId(active.id) : undefined}
            aria-label={labels.title}
            placeholder={labels.placeholder}
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setIndex(0);
            }}
            onKeyDown={(e) => {
              if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
                e.preventDefault();
                const step = e.key === 'ArrowDown' ? 1 : -1;
                if (flat.length)
                  setIndex((i) => (Math.min(i, flat.length - 1) + step + flat.length) % flat.length);
              } else if (e.key === 'Enter' && active) {
                e.preventDefault();
                choose(active.id);
              }
            }}
            className="h-12 min-w-0 flex-1 bg-transparent text-base text-ink outline-none placeholder:text-ink-muted"
          />
        </div>
        <div
          id={listId}
          role="listbox"
          aria-label={labels.title}
          className="max-h-[50vh] overflow-y-auto p-2"
        >
          {flat.length === 0 ? <p className="px-3 py-6 text-center text-ink-muted">{labels.empty}</p> : null}
          {groups.map(([name, list]) => (
            <div key={name} role="group" aria-label={name}>
              <p className="px-3 pb-1 pt-2 text-xs font-semibold text-ink-muted" aria-hidden="true">
                {name}
              </p>
              {list.map((item) => {
                const Icon = item.icon;
                const selected = item.id === active?.id;
                return (
                  <div
                    key={item.id}
                    id={optionId(item.id)}
                    role="option"
                    aria-selected={selected}
                    onMouseMove={() => setIndex(flat.indexOf(item))}
                    onClick={() => choose(item.id)}
                    className={cn(
                      'flex cursor-pointer items-center gap-3 rounded-control px-3 py-2 text-base',
                      selected && 'bg-hover',
                    )}
                  >
                    <Icon className="size-4 shrink-0 text-ink-muted" aria-hidden="true" />
                    <span className="min-w-0 flex-1 truncate">{item.label}</span>
                    {item.pinned !== undefined ? (
                      <Star className="size-3.5 shrink-0 fill-current text-brand-gold" aria-hidden="true" />
                    ) : null}
                  </div>
                );
              })}
            </div>
          ))}
        </div>
      </DialogContent>
    </Dialog>
  );
}
