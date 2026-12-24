'use client';
import { EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { Briefcase } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PositionsPage } from '../../../lib/people';
import { Chip, useMoney } from '../consolidation/shared';
import { useLocalName } from '../fin/ui';

type Filter = 'vacant' | 'full' | 'over';

/** Positions and the grade ladder (employees-and-contracts.md §3.8, §7): planned headcount against who is in the post. */
export function PositionsView({ page }: { page: PositionsPage | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const money = useMoney();
  const [filter, setFilter] = React.useState<Filter | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const state = (p: { planned: number; occupied: number }): Filter =>
    p.occupied < p.planned ? 'vacant' : p.occupied > p.planned ? 'over' : 'full';
  const count = (f: Filter) => page.positions.filter((p) => state(p) === f).length;
  const shown = page.positions.filter((p) => filter === null || state(p) === filter);
  const tone = { vacant: 'info', full: 'success', over: 'warning' } as const;
  const labelKey = { vacant: 'posVacant', full: 'posFull', over: 'posOver' } as const;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('positionsTitle')} description={t('positionsText')} />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.positions.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {(['vacant', 'full', 'over'] as const).map((f) => (
          <Chip
            key={f}
            label={t(labelKey[f])}
            count={count(f)}
            active={filter === f}
            onClick={() => setFilter(filter === f ? null : f)}
          />
        ))}
      </div>
      {page.positions.length === 0 ? (
        <EmptyState icon={Briefcase} title={t('positionsNone')} text={t('positionsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('positionsTitle')}>
          {shown.map((p) => (
            <li key={p.id}>
              <WorkCard title={name(p.nameEn, p.nameAr)}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="text-ink-muted">
                      {p.code} · {name(p.departmentEn, p.departmentAr)}
                    </span>
                    <StatusPill tone={tone[state(p)]}>{t(labelKey[state(p)])}</StatusPill>
                  </div>
                  <dl className="grid grid-cols-3 gap-3">
                    <div>
                      <dt className="text-ink-muted">{t('planned')}</dt>
                      <dd className="num font-semibold">{p.planned}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('occupied')}</dt>
                      <dd className="num font-semibold">{p.occupied}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('gradeRange')}</dt>
                      <dd className="num font-semibold">
                        {p.gradeFrom ?? '—'}
                        {p.gradeTo && p.gradeTo !== p.gradeFrom ? ` – ${p.gradeTo}` : ''}
                      </dd>
                    </div>
                  </dl>
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <WorkCard title={t('gradesTitle')}>
        {page.grades.length === 0 ? (
          <p className="text-sm text-ink-muted">{t('gradesNone')}</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-ink-muted">
                  <th className="py-2 pe-4 text-start font-semibold">{t('grade')}</th>
                  {page.perms.salary ? (
                    <th className="py-2 text-end font-semibold">{t('bandBasic')}</th>
                  ) : null}
                </tr>
              </thead>
              <tbody className="divide-y divide-line-soft">
                {page.grades.map((g) => (
                  <tr key={g.id}>
                    <td className="py-2 pe-4">
                      <span className="num text-ink-muted">{g.code}</span> {name(g.nameEn, g.nameAr)}
                    </td>
                    {page.perms.salary ? (
                      <td className="num py-2 text-end">
                        {g.bands
                          .map((b) => `${money(b.min, b.currency)} – ${money(b.max, b.currency)}`)
                          .join(' · ') || '—'}
                      </td>
                    ) : null}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        {!page.perms.salary ? <p className="mt-3 text-xs text-ink-muted">{t('bandsHidden')}</p> : null}
      </WorkCard>
    </div>
  );
}
