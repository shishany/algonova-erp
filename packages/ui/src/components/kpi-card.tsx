import { TrendingDown, TrendingUp } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';
import { Skeleton } from './skeleton';
import { Sparkline } from './sparkline';
import { type StatusTone } from './status-pill';

const pill: Record<StatusTone, string> = {
  success: 'bg-success-bg text-success',
  warning: 'bg-warning-bg text-warning',
  danger: 'bg-danger-bg text-danger',
  info: 'bg-info-bg text-info',
  neutral: 'bg-neutral-bg text-neutral',
};
const stroke: Record<StatusTone, string> = {
  success: 'text-success',
  warning: 'text-warning',
  danger: 'text-danger',
  info: 'text-chart-1',
  neutral: 'text-chart-1',
};

export interface KpiCardProps {
  label: string;
  /** Already formatted by the caller (formatMoney / formatNumber). */
  value: string;
  /** Comparison in words, e.g. "▲ 14.3% vs last month" — never colour alone. */
  deltaText?: string;
  trend?: 'up' | 'down';
  tone?: StatusTone;
  spark?: (number | null)[];
  loading?: boolean;
  className?: string;
  /** Optional icon shown in the corner. */
  icon?: React.ReactNode;
}

/** KPI card (adapted from executive-intelligence): label, value, comparison pill and sparkline. */
export function KpiCard({
  label,
  value,
  deltaText,
  trend,
  tone = 'neutral',
  spark,
  loading,
  className,
  icon,
}: KpiCardProps) {
  const TrendIcon = trend === 'down' ? TrendingDown : TrendingUp;
  return (
    <div
      className={cn(
        'flex min-w-0 flex-col gap-2 rounded-card border bg-card p-4 shadow-card',
        tone === 'danger' ? 'border-danger' : 'border-line',
        className,
      )}
    >
      <div className="flex items-center justify-between gap-2">
        <span className="min-w-0 truncate text-sm font-semibold text-ink-muted">{label}</span>
        {icon ? <span className="shrink-0 text-ink-muted [&_svg]:size-4">{icon}</span> : null}
      </div>
      {loading ? (
        <>
          <Skeleton className="h-8 w-28" />
          <Skeleton className="h-5 w-32" />
        </>
      ) : (
        <>
          <div className="text-start text-3xl font-bold text-ink">
            <span className="num">{value}</span>
          </div>
          <div className="flex items-center justify-between gap-2">
            {deltaText ? (
              <span
                className={cn(
                  'inline-flex items-center gap-1 rounded-pill px-2.5 py-0.5 text-xs font-semibold',
                  pill[tone],
                )}
              >
                {trend ? <TrendIcon className="size-3.5" aria-hidden="true" /> : null}
                {deltaText}
              </span>
            ) : (
              <span />
            )}
            {spark ? <Sparkline points={spark} className={stroke[tone]} /> : null}
          </div>
        </>
      )}
    </div>
  );
}
