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
  /** At most one action, e.g. "Chase 12" (ADR-0010). Runs from the card without leaving the page. */
  action?: { label: string; onClick: () => void };
  /** Progress toward a target, 0 to 100 (values above 100 fill the bar). Shown with `targetLabel`. */
  targetPct?: number;
  targetLabel?: string;
  /** The top rows behind the card, opened in place. Rows are already formatted by the caller. */
  peek?: { label: string; value: string }[];
  /** Words for the peek toggle, already translated. */
  peekLabel?: string;
  /** When the figure was computed, already formatted ("Updated 09:15"). */
  computedAt?: string;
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
  action,
  targetPct,
  targetLabel,
  peek,
  peekLabel,
  computedAt,
}: KpiCardProps) {
  const [open, setOpen] = React.useState(false);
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
          {targetPct !== undefined ? (
            <div className="flex flex-col gap-1">
              <div
                className="h-1.5 overflow-hidden rounded-pill bg-neutral-bg"
                role="progressbar"
                aria-valuemin={0}
                aria-valuemax={100}
                aria-valuenow={Math.min(100, Math.max(0, Math.round(targetPct)))}
                aria-label={targetLabel ?? label}
              >
                <div
                  className={cn('h-full rounded-pill', targetPct > 100 ? 'bg-danger' : 'bg-primary')}
                  style={{ inlineSize: `${Math.min(100, Math.max(0, targetPct))}%` }}
                />
              </div>
              {targetLabel ? <span className="text-xs text-ink-muted">{targetLabel}</span> : null}
            </div>
          ) : null}
          {action || peek?.length || computedAt ? (
            <div className="flex items-center justify-between gap-2">
              {peek?.length ? (
                <button
                  type="button"
                  className="rounded-pill px-2 text-xs font-semibold text-primary-strong hover:bg-primary-tint focus-visible:outline-none focus-visible:shadow-focus"
                  aria-expanded={open}
                  onClick={() => setOpen((o) => !o)}
                >
                  {peekLabel ?? label}
                </button>
              ) : computedAt ? (
                <span className="text-xs text-ink-muted">{computedAt}</span>
              ) : (
                <span />
              )}
              {action ? (
                <button
                  type="button"
                  className="inline-flex h-8 items-center rounded-pill bg-primary-tint px-3 text-sm font-semibold text-primary-strong hover:bg-hover focus-visible:outline-none focus-visible:shadow-focus"
                  onClick={action.onClick}
                >
                  {action.label}
                </button>
              ) : null}
            </div>
          ) : null}
          {open && peek?.length ? (
            <ul className="flex flex-col divide-y divide-line-soft border-t border-line-soft text-sm">
              {peek.map((r) => (
                <li key={r.label} className="flex items-center justify-between gap-2 py-1.5">
                  <span className="min-w-0 truncate text-ink-2">{r.label}</span>
                  <span className="num shrink-0 text-ink">{r.value}</span>
                </li>
              ))}
            </ul>
          ) : null}
        </>
      )}
    </div>
  );
}
