'use client';
import * as DrawerPrimitive from '@radix-ui/react-dialog';
import { cva, type VariantProps } from 'class-variance-authority';
import { X } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';

/** Side drawer (executive-intelligence `Sheet`). `side` is logical: start/end flip in RTL. */
export const Drawer = DrawerPrimitive.Root;
export const DrawerTrigger = DrawerPrimitive.Trigger;
export const DrawerClose = DrawerPrimitive.Close;

const drawerVariants = cva('fixed z-50 flex flex-col gap-4 overflow-y-auto bg-card p-6 shadow-overlay', {
  variants: {
    side: {
      end: 'inset-y-0 end-0 h-full w-full max-w-xl border-s border-line',
      start: 'inset-y-0 start-0 h-full w-full max-w-sm border-e border-line',
      bottom: 'inset-x-0 bottom-0 max-h-[85vh] rounded-t-dialog border-t border-line',
    },
  },
  defaultVariants: { side: 'end' },
});

export const DrawerContent = React.forwardRef<
  React.ComponentRef<typeof DrawerPrimitive.Content>,
  React.ComponentPropsWithoutRef<typeof DrawerPrimitive.Content> &
    VariantProps<typeof drawerVariants> & { closeLabel: string }
>(({ side, className, children, closeLabel, ...props }, ref) => (
  <DrawerPrimitive.Portal>
    <DrawerPrimitive.Overlay className="fixed inset-0 z-50 bg-overlay" />
    <DrawerPrimitive.Content ref={ref} className={cn(drawerVariants({ side }), className)} {...props}>
      {children}
      <DrawerPrimitive.Close
        className="absolute end-4 top-4 rounded-pill p-1 text-ink-muted hover:bg-hover hover:text-ink focus-visible:shadow-focus focus-visible:outline-none"
        aria-label={closeLabel}
      >
        <X className="size-4" aria-hidden="true" />
      </DrawerPrimitive.Close>
    </DrawerPrimitive.Content>
  </DrawerPrimitive.Portal>
));
DrawerContent.displayName = 'DrawerContent';

export const DrawerTitle = React.forwardRef<
  React.ComponentRef<typeof DrawerPrimitive.Title>,
  React.ComponentPropsWithoutRef<typeof DrawerPrimitive.Title>
>(({ className, ...props }, ref) => (
  <DrawerPrimitive.Title ref={ref} className={cn('pe-8 text-lg font-bold text-ink', className)} {...props} />
));
DrawerTitle.displayName = 'DrawerTitle';
export const DrawerDescription = React.forwardRef<
  React.ComponentRef<typeof DrawerPrimitive.Description>,
  React.ComponentPropsWithoutRef<typeof DrawerPrimitive.Description>
>(({ className, ...props }, ref) => (
  <DrawerPrimitive.Description ref={ref} className={cn('text-base text-ink-muted', className)} {...props} />
));
DrawerDescription.displayName = 'DrawerDescription';
