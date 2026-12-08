'use client';
import * as SwitchPrimitive from '@radix-ui/react-switch';
import * as React from 'react';
import { cn } from '../utils';

/** On/off switch. The thumb moves to the end side, so it flips correctly in RTL. */
export const Switch = React.forwardRef<
  React.ComponentRef<typeof SwitchPrimitive.Root>,
  React.ComponentPropsWithoutRef<typeof SwitchPrimitive.Root>
>(({ className, ...props }, ref) => (
  <SwitchPrimitive.Root
    ref={ref}
    className={cn(
      'peer inline-flex h-6 w-11 shrink-0 cursor-pointer items-center rounded-pill border-2 border-transparent bg-line-control p-0.5 transition-colors duration-base',
      'focus-visible:shadow-focus focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 data-[state=checked]:bg-primary',
      className,
    )}
    {...props}
  >
    <SwitchPrimitive.Thumb
      className={cn(
        'block size-4 rounded-pill bg-card shadow-sm transition-transform duration-base ease-standard',
        'data-[state=checked]:translate-x-5 rtl:data-[state=checked]:-translate-x-5',
      )}
    />
  </SwitchPrimitive.Root>
));
Switch.displayName = 'Switch';
