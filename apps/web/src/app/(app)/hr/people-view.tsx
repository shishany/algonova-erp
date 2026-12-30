'use client';
import { formatNumber } from '@algonova/i18n';
import { Button, EmptyState, KpiCard, PageHeader, StatusPill, WorkCard, WorkspaceGrid } from '@algonova/ui';
import { UserPlus } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import type { OverviewPage } from '../../../lib/people';
import type { CaseCounts } from '../../../lib/people-cases';
import { usePreferences } from '../../providers';
import { useMoney } from '../consolidation/shared';
import { useLocalName } from '../fin/ui';
import { changeKindKey, documentStateKey, documentTone, useDate, useDaysLeft } from './ui';

/** The People overview (employees-and-contracts.md §7): headcount, movement, what needs a decision, what is expiring. */
export function PeopleView({ page, cases = null }: { page: OverviewPage | null; cases?: CaseCounts | null }) {
  const t = useTranslations('people');
  const { locale } = usePreferences();
  const name = useLocalName();
  const money = useMoney();
  const date = useDate();
  const daysLeft = useDaysLeft();
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const n = (v: number) => formatNumber(v, { locale });
  const tone = (count: number, level: 'warning' | 'danger' = 'warning') => (count > 0 ? level : 'success');
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('overviewTitle')}
        description={t('overviewText')}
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
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiHeadcount')}
          value={n(page.headcount)}
          deltaText={t('kpiDrafts', { count: page.draftEmployees })}
        />
        <KpiCard
          label={t('kpiMovement')}
          value={`+${n(page.joiners)} / −${n(page.leavers)}`}
          deltaText={t('kpiMovementText')}
        />
        <KpiCard
          label={t('kpiWaiting')}
          value={n(page.waitingChanges)}
          tone={tone(page.waitingChanges)}
          deltaText={t('kpiWaitingText')}
        />
        <KpiCard
          label={t('kpiEnding')}
          value={n(page.endingSoon)}
          tone={tone(page.endingSoon)}
          deltaText={t('kpiEndingText')}
        />
        <KpiCard
          label={t('kpiExpiring')}
          value={n(page.expiring)}
          tone={tone(page.expiring)}
          deltaText={t('kpiLapsed', { count: page.lapsed })}
        />
        <KpiCard
          label={t('kpiVacancies')}
          value={n(page.vacancies)}
          tone={page.vacancies > 0 ? 'info' : 'success'}
          deltaText={t('kpiVacanciesText')}
        />
        {page.packages ? (
          <KpiCard
            label={t('kpiPackage')}
            value={page.packages.map((p) => money(p.amount, p.currency)).join(' · ') || '—'}
            deltaText={t('kpiPackageText')}
          />
        ) : null}
        {cases ? (
          <>
            <KpiCard
              label={t('kpiOnboarding')}
              value={n(cases.openOnboarding)}
              tone={cases.openOnboarding > 0 ? 'info' : 'success'}
              deltaText={t('kpiOnboardingText')}
            />
            <KpiCard
              label={t('kpiOffboarding')}
              value={n(cases.offboardingNotCleared)}
              tone={tone(cases.offboardingNotCleared)}
              deltaText={t('kpiOffboardingText')}
            />
            <KpiCard
              label={t('kpiOverdueItems')}
              value={n(cases.overdueItems)}
              tone={tone(cases.overdueItems, 'danger')}
              deltaText={t('kpiOverdueItemsText')}
            />
          </>
        ) : null}
      </WorkspaceGrid>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-3">
        <WorkCard title={t('cardChanges')}>
          {page.changes.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('cardChangesNone')}</p>
          ) : (
            <ul className="flex flex-col gap-3 text-sm">
              {page.changes.map((c) => (
                <li key={c.id} className="flex items-center justify-between gap-2">
                  <span>
                    <span className="font-semibold text-ink">{name(c.nameEn, c.nameAr)}</span>
                    <span className="block text-ink-muted">
                      {t(changeKindKey[c.kind as keyof typeof changeKindKey])} · {date(c.effectiveOn)}
                    </span>
                  </span>
                  <Link href="/contract-changes" className="font-semibold text-link hover:underline">
                    {t('open')}
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
        <WorkCard title={t('cardDocuments')}>
          {page.documents.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('cardDocumentsNone')}</p>
          ) : (
            <ul className="flex flex-col gap-3 text-sm">
              {page.documents.map((d) => (
                <li key={d.documentId} className="flex items-center justify-between gap-2">
                  <span>
                    <Link
                      href={`/employees/${d.employeeId}`}
                      className="font-semibold text-ink hover:underline"
                    >
                      {name(d.nameEn, d.nameAr)}
                    </Link>
                    <span className="block text-ink-muted">
                      {name(d.typeEn, d.typeAr)} · {daysLeft(d.daysLeft)}
                    </span>
                  </span>
                  <StatusPill tone={documentTone[d.state]}>{t(documentStateKey[d.state])}</StatusPill>
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
        <WorkCard title={t('cardVacancies')}>
          {page.vacant.length === 0 ? (
            <p className="text-sm text-ink-muted">{t('cardVacanciesNone')}</p>
          ) : (
            <ul className="flex flex-col gap-3 text-sm">
              {page.vacant.map((v) => (
                <li key={v.id} className="flex items-center justify-between gap-2">
                  <span>
                    <span className="font-semibold text-ink">{name(v.nameEn, v.nameAr)}</span>
                    <span className="block text-ink-muted">{name(v.departmentEn, v.departmentAr)}</span>
                  </span>
                  <span className="num font-semibold">
                    {n(v.occupied)} / {n(v.planned)}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </WorkCard>
      </div>
    </div>
  );
}
