'use client';
import { Button, EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { UserPlus, Users } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { EmployeeRow, EmployeesPage, EmployeeStatus } from '../../../lib/people';
import { LEFT_STATUS } from '../../../lib/people-status';
import { Chip } from '../consolidation/shared';
import { useLocalName } from '../fin/ui';
import { documentTone, employeeStatusKey, employeeTone, useDate } from '../hr/ui';

type View = 'active' | 'on_notice' | 'gone' | 'draft' | 'ending' | 'nodocs';

const daysBetween = (from: string, to: string) =>
  Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);

/** The employees list (employees-and-contracts.md §7): saved views as chips that filter, one card per person. */
export function EmployeesView({ page }: { page: EmployeesPage | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const [view, setView] = React.useState<View | null>(null);
  const [query, setQuery] = React.useState('');
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { today } = page;
  const ending = (e: EmployeeRow) => e.contractEnd !== null && daysBetween(today, e.contractEnd) <= 90;
  const matches: Record<View, (e: EmployeeRow) => boolean> = {
    active: (e) => e.status === 'active',
    on_notice: (e) => e.status === 'on_notice',
    gone: (e) => e.status === LEFT_STATUS,
    draft: (e) => e.status === 'draft',
    ending: (e) => (e.status === 'active' || e.status === 'on_notice') && ending(e),
    nodocs: (e) => (e.status === 'active' || e.status === 'on_notice') && e.documents === 0,
  };
  const count = (v: View) => page.employees.filter(matches[v]).length;
  const q = query.trim().toLowerCase();
  const shown = page.employees.filter(
    (e) =>
      (view === null || matches[view](e)) &&
      (q === '' || `${e.nameEn} ${e.nameAr} ${e.number ?? ''}`.toLowerCase().includes(q)),
  );
  const chips: { id: View; label: string }[] = [
    { id: 'active', label: t('stActive') },
    { id: 'on_notice', label: t('stOnNotice') },
    { id: 'gone', label: t('stLeft') },
    { id: 'draft', label: t('stDraft') },
    { id: 'ending', label: t('chipEnding') },
    { id: 'nodocs', label: t('chipNoDocs') },
  ];

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('employeesTitle')}
        description={t('employeesText')}
        actions={
          page.perms.create ? (
            <Button variant="primary" asChild>
              <Link href="/employees/new">
                <UserPlus aria-hidden="true" />
                {t('hire')}
              </Link>
            </Button>
          ) : undefined
        }
      />
      <div className="flex flex-wrap items-center gap-3">
        <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
          <Chip
            label={t('chipAll')}
            count={page.employees.length}
            active={view === null}
            onClick={() => setView(null)}
          />
          {chips.map((c) => (
            <Chip
              key={c.id}
              label={c.label}
              count={count(c.id)}
              active={view === c.id}
              onClick={() => setView(view === c.id ? null : c.id)}
            />
          ))}
        </div>
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder={t('search')}
          aria-label={t('search')}
          className="h-8 w-56 rounded-control border border-line-control bg-card px-3 text-sm"
        />
      </div>

      {page.employees.length === 0 ? (
        <EmptyState icon={Users} title={t('employeesNone')} text={t('employeesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('employeesTitle')}>
          {shown.map((e) => (
            <li key={e.id}>
              <WorkCard title={name(e.nameEn, e.nameAr)}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="num text-ink-muted">{e.number ?? t('noNumber')}</span>
                    <div className="flex items-center gap-2">
                      {e.nextExpiry && daysBetween(today, e.nextExpiry) < 0 ? (
                        <StatusPill tone={documentTone.lapsed}>{t('docLapsed')}</StatusPill>
                      ) : null}
                      <StatusPill tone={employeeTone[e.status as EmployeeStatus]}>
                        {t(employeeStatusKey[e.status as EmployeeStatus])}
                      </StatusPill>
                    </div>
                  </div>
                  <dl className="grid grid-cols-2 gap-3 sm:grid-cols-3">
                    <div>
                      <dt className="text-ink-muted">{t('department')}</dt>
                      <dd className="font-semibold">{name(e.departmentEn, e.departmentAr)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('position')}</dt>
                      <dd className="font-semibold">{name(e.positionEn, e.positionAr)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('manager')}</dt>
                      <dd className="font-semibold">{name(e.managerEn, e.managerAr)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('contractEnd')}</dt>
                      <dd className="num font-semibold">
                        {e.contractEnd ? date(e.contractEnd) : t('openEnded')}
                      </dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('nextExpiry')}</dt>
                      <dd className="num font-semibold">{date(e.nextExpiry)}</dd>
                    </div>
                  </dl>
                  <Link href={`/employees/${e.id}`} className="font-semibold text-link hover:underline">
                    {t('open')}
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
