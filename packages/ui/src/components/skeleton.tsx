import * as React from 'react';
import { cn } from '../utils';

export function Skeleton({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return (
    <div aria-hidden="true" className={cn('animate-pulse rounded-sm bg-line-soft', className)} {...props} />
  );
}
