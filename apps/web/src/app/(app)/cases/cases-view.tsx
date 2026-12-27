'use client';
import { EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { ClipboardList } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CaseCard, CasesPage } from '../../../lib/people-cases';
import { Chip } from '../consolidation/shared';
import { useLocalName } from '../fin/ui';
import { useDate } from '../hr/ui';
import { ProgressBar, caseStatusKey, caseTone, progressOf } from './case-ui';

type Filter = 'onboarding' | 'offboarding' | 'overdue' | 'cleared';
const matches = (c: CaseCard, f: Filter | null) =>
  f === null
    ? c.status !== 'closed'
    : f === 'overdue'
      ? c.status !== 'closed' && (c.overdueItems > 0 || c.pastProbation)
      : f === 'cleared'
        ? c.status === 'cleared'
        : c.direction === f && c.status !== 'closed';

/** The cases worklist (onboarding-and-offboarding.md §7): one card per case with progress and the next item. */
export function CasesView({ page }: { page: CasesPage | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const [filter, setFilter] = React.useState<Filter | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const shown = page.cases.filter((c) => matches(c, filter));
  const chips: [Filter, string][] = [
    ['onboarding', t('chipOnboarding')],
    ['offboarding', t('chipOffboarding')],
    ['overdue', t('chipOverdue')],
    ['cleared', t('chipCleared')],
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('caseTitle')} description={t('caseText')} />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAllOpen')}
          count={page.cases.filter((c) => matches(c, null)).length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {chips.map(([f, label]) => (
          <Chip
            key={f}
            label={label}
            count={page.cases.filter((c) => matches(c, f)).length}
            active={filter === f}
            onClick={() => setFilter(filter === f ? null : f)}
          />
        ))}
      </div>
      {shown.length === 0 ? (
        <EmptyState icon={ClipboardList} title={t('caseNone')} text={t('caseNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('caseTitle')}>
          {shown.map((c) => (
            <li key={c.id}>
              <WorkCard
                title={`${name(c.nameEn, c.nameAr)} · ${t(c.direction === 'onboarding' ? 'dirOnboarding' : 'dirOffboarding')}`}
              >
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="text-ink-muted">
                      <span className="num">{c.number ?? t('noNumber')}</span> ·{' '}
                      {t(c.direction === 'onboarding' ? 'caseAnchorStart' : 'caseAnchorLast')}{' '}
                      {date(c.anchorDate)}
                    </span>
                    <span className="flex flex-wrap gap-2">
                      {c.pastProbation ? (
                        <StatusPill tone="danger">{t('casePastProbation')}</StatusPill>
                      ) : null}
                      {c.overdueItems > 0 && c.status !== 'closed' ? (
                        <StatusPill tone="danger">
                          {t('caseOverdueItems', { count: c.overdueItems })}
                        </StatusPill>
                      ) : null}
                      <StatusPill tone={caseTone[c.status]}>{t(caseStatusKey[c.status])}</StatusPill>
                    </span>
                  </div>
                  <ProgressBar value={progressOf(c)} label={t('caseProgressLabel')} />
                  <p className="text-ink-2">
                    {t('caseProgress', { done: c.requiredDone, total: c.requiredTotal })}
                  </p>
                  {c.next && c.status !== 'closed' ? (
                    <p>
                      <span className="text-ink-muted">{t('caseNext')}: </span>
                      <span className="font-semibold">{name(c.next.titleEn, c.next.titleAr)}</span>{' '}
                      <span className="text-ink-muted">· {date(c.next.dueOn)}</span>
                    </p>
                  ) : null}
                  <Link href={`/cases/${c.id}`} className="font-semibold text-link hover:underline">
                    {t('caseOpen')}
                  </Link>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
