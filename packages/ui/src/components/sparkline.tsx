import { cn } from '../utils';

/** Tiny trend line. Points are already-fetched series values (nulls are skipped); colour comes from a status token class. */
export function Sparkline({
  points,
  className,
  label,
}: {
  points: (number | null)[];
  className?: string;
  label?: string;
}) {
  const vals = points.filter((p): p is number => p !== null);
  if (vals.length < 2) return <span className="inline-block h-6 w-[74px]" aria-hidden="true" />;
  const min = Math.min(...vals);
  const span = Math.max(...vals) - min || 1;
  const step = 74 / (vals.length - 1);
  const d = vals
    .map((v, i) => `${(i * step).toFixed(1)},${(22 - ((v - min) / span) * 20).toFixed(1)}`)
    .join(' ');
  return (
    <svg
      width="74"
      height="24"
      viewBox="0 0 74 24"
      role={label ? 'img' : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
      className={cn('shrink-0 rtl:-scale-x-100', className)}
    >
      <polyline
        points={d}
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinejoin="round"
        strokeLinecap="round"
      />
    </svg>
  );
}
