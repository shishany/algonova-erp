'use client';
import type { StatusTone } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import type { CaseCard, CaseItemRow, CaseStatus } from '../../../lib/people-cases';

// Shared labels and tones for the onboarding and offboarding screens (onboarding-and-offboarding.md §7).
export const caseTone: Record<CaseStatus, StatusTone> = {
  open: 'info',
  completed: 'success',
  cleared: 'success',
  closed: 'neutral',
};
export const caseStatusKey = {
  open: 'caseStOpen',
  completed: 'caseStCompleted',
  cleared: 'caseStCleared',
  closed: 'caseStClosed',
} as const;
export const itemTone: Record<CaseItemRow['status'], StatusTone> = {
  open: 'warning',
  done: 'success',
  skipped: 'neutral',
};
export const itemStatusKey = { open: 'itemStOpen', done: 'itemStDone', skipped: 'itemStSkipped' } as const;
export const actionKey = {
  task: 'actTask',
  issue_item: 'actIssue',
  collect_document: 'actDocument',
  exit_interview: 'actExit',
} as const;
export const EXIT_REASONS = [
  'pay',
  'career',
  'manager',
  'workload',
  'location',
  'family',
  'health',
  'study',
  'relocation',
  'contract_end',
  'other',
] as const;
const KNOWN_AREAS = ['manager', 'it', 'assets', 'finance', 'hr'] as const;

/** A clearance area in words: the five seeded ones are translated; a company's own area shows its code. */
export function useAreaName() {
  const t = useTranslations('people');
  return (area: string | null) =>
    area === null
      ? t('caseAreaNone')
      : (KNOWN_AREAS as readonly string[]).includes(area)
        ? t(`area_${area as (typeof KNOWN_AREAS)[number]}`)
        : area;
}

/** Who owns an item: a named person, the manager, HR, or a role queue. */
export function useOwnerName() {
  const t = useTranslations('people');
  return (
    it: Pick<CaseItemRow, 'ownerKind' | 'ownerRole' | 'ownerName'>,
    local: (en: string, ar: string) => string,
  ) =>
    it.ownerName
      ? local(it.ownerName.en, it.ownerName.ar)
      : it.ownerRole === 'hr'
        ? t('ownerHr')
        : it.ownerRole
          ? t('ownerRoleQueue', { role: it.ownerRole })
          : it.ownerKind === 'manager'
            ? t('ownerManager')
            : '—';
}

/** "3 of 5 required done", with the share for a progress bar. */
export function progressOf(c: Pick<CaseCard, 'requiredDone' | 'requiredTotal'>) {
  return c.requiredTotal === 0 ? 100 : Math.round((c.requiredDone / c.requiredTotal) * 100);
}

export function ProgressBar({ value, label }: { value: number; label: string }) {
  return (
    <div
      role="progressbar"
      aria-label={label}
      aria-valuenow={value}
      aria-valuemin={0}
      aria-valuemax={100}
      className="h-2 w-full overflow-hidden rounded-full bg-line-soft"
    >
      <div className="h-full rounded-full bg-primary" style={{ inlineSize: `${value}%` }} />
    </div>
  );
}
