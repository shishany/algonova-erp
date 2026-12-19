'use client';
import { Menu } from 'lucide-react';
import * as React from 'react';
import { Button } from '../components/button';
import { Drawer, DrawerContent, DrawerTitle } from '../components/drawer';
import { cn } from '../utils';

/**
 * The back-office frame: navy sidebar on the start side (a drawer below the `lg` breakpoint), a top bar, and the
 * page. The sidebar has a fixed width (full or icons), so changing language or direction never shifts the layout.
 */
export function AppShell({
  sidebar,
  drawerSidebar,
  collapsed = false,
  closeKey,
  topBar,
  children,
  labels,
  className,
}: {
  sidebar: React.ReactNode;
  /** The sidebar for the small-screen drawer, when it differs (the drawer never collapses to icons). */
  drawerSidebar?: React.ReactNode;
  /** True when the sidebar is narrowed to icons. */
  collapsed?: boolean;
  /** The drawer closes when this changes (e.g. the path, after a module switch). */
  closeKey?: string;
  topBar: React.ReactNode;
  children: React.ReactNode;
  labels: { skipToContent: string; openMenu: string; closeMenu: string; menu: string };
  className?: string;
}) {
  const [open, setOpen] = React.useState(false);
  React.useEffect(() => setOpen(false), [closeKey]);
  return (
    <div className={cn('min-h-dvh bg-page', className)}>
      <a
        href="#main"
        className="sr-only z-[60] rounded-control bg-primary px-4 py-2 text-primary-fg focus:not-sr-only focus:fixed focus:start-4 focus:top-4"
      >
        {labels.skipToContent}
      </a>
      <aside className={cn('fixed inset-y-0 start-0 z-30 hidden lg:block', collapsed ? 'w-16' : 'w-64')}>
        {sidebar}
      </aside>
      <Drawer open={open} onOpenChange={setOpen}>
        <DrawerContent
          side="start"
          closeLabel={labels.closeMenu}
          className="w-64 bg-sidebar p-0 text-sidebar-fg"
        >
          <DrawerTitle className="sr-only">{labels.menu}</DrawerTitle>
          <div className="h-full" onClick={(e) => (e.target as HTMLElement).closest('a') && setOpen(false)}>
            {drawerSidebar ?? sidebar}
          </div>
        </DrawerContent>
      </Drawer>
      <div className={cn('flex min-h-dvh flex-col', collapsed ? 'lg:ps-16' : 'lg:ps-64')}>
        <div className="sticky top-0 z-20 flex h-16 items-center gap-2 border-b border-line bg-header px-4 lg:px-6">
          <Button
            variant="ghost"
            size="icon"
            className="lg:hidden"
            aria-label={labels.openMenu}
            onClick={() => setOpen(true)}
          >
            <Menu aria-hidden="true" />
          </Button>
          {topBar}
        </div>
        <main id="main" className="flex-1 px-4 py-6 lg:px-8">
          {children}
        </main>
      </div>
    </div>
  );
}
