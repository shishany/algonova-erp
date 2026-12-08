import { cn } from '../utils';
import { Badge, type BadgeTone } from './badge';

export type StatusTone = Exclude<BadgeTone, 'outline' | 'accent'>;

const dot: Record<StatusTone, string> = {
  success: 'bg-success',
  warning: 'bg-warning',
  danger: 'bg-danger',
  info: 'bg-info',
  neutral: 'bg-neutral',
};

/** A record's status (from NextComply): always a coloured dot plus its words, never colour alone. */
export function StatusPill({
  tone = 'neutral',
  children,
  className,
}: {
  tone?: StatusTone;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <Badge tone={tone} className={className}>
      <span className={cn('size-1.5 shrink-0 rounded-pill', dot[tone])} aria-hidden="true" />
      {children}
    </Badge>
  );
}
