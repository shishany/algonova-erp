import * as React from 'react';
import { cn } from '../utils';

export const controlClass = cn(
  'w-full rounded-control border border-line-control bg-card px-3 text-base text-ink placeholder:text-ink-muted',
  'transition-colors duration-fast focus-visible:border-primary focus-visible:shadow-focus focus-visible:outline-none',
  'aria-[invalid=true]:border-danger disabled:cursor-not-allowed disabled:bg-subtle disabled:opacity-70',
);

export const Input = React.forwardRef<HTMLInputElement, React.InputHTMLAttributes<HTMLInputElement>>(
  ({ className, type, ...props }, ref) => (
    <input ref={ref} type={type} className={cn(controlClass, 'h-10', className)} {...props} />
  ),
);
Input.displayName = 'Input';
