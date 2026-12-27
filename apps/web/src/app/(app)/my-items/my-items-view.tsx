'use client';
import { Button, EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { Check, ListChecks, SkipForward } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { MyItem, loadMyItems } from '../../../lib/people-cases';
import { ReasonDialog, useLocalName } from '../fin/ui';
import { useDate, useHrAct } from '../hr/ui';
import { actionKey, useAreaName } from '../cases/case-ui';

type Page = Awaited<ReturnType<typeof loadMyItems>>;

/**
 * My items (onboarding-and-offboarding.md §7): what was given to me or to a queue I hold, across every case, soonest first.
 * Until personal tasks exist (personal-tasks.md) this list stands in for the task each item would create.
 */
export function MyItemsView({ page }: { page: Page | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const area = useAreaName();
  const { act, pending } = useHrAct();
  const [skipping, setSkipping] = React.useState<MyItem | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('myItemsTitle')} description={t('myItemsText')} />
      {page.items.length === 0 ? (
        <EmptyState icon={ListChecks} title={t('myItemsNone')} text={t('myItemsNoneText')} />
      ) : (
        <WorkCard title={t('myItemsTitle')}>
          <ul className="flex flex-col divide-y divide-line-soft text-sm" aria-label={t('myItemsTitle')}>
            {page.items.map((it) => {
              // Items that need a record first (equipment, the exit interview) are done from the case page.
              const direct =
                it.action === 'task' ||
                it.action === 'collect_document' ||
                (it.direction === 'offboarding' && it.action === 'issue_item');
              return (
                <li
                  key={it.id}
                  className="flex flex-wrap items-center justify-between gap-3 py-3 first:pt-0 last:pb-0"
                >
                  <span>
                    <span className="font-semibold text-ink">{name(it.titleEn, it.titleAr)}</span>
                    <span className="block text-ink-muted">
                      {name(it.nameEn, it.nameAr)} ·{' '}
                      {t(it.direction === 'onboarding' ? 'dirOnboarding' : 'dirOffboarding')}
                      {it.area ? ` · ${area(it.area)}` : ''} · {t(actionKey[it.action])}
                    </span>
                  </span>
                  <span className="flex flex-wrap items-center gap-2">
                    <StatusPill tone={it.dueOn < page.today ? 'danger' : 'warning'}>
                      {t('itemDue')} {date(it.dueOn)}
                    </StatusPill>
                    {direct ? (
                      <Button
                        variant="next"
                        size="sm"
                        disabled={pending}
                        onClick={() => act('completeItem', { itemId: it.id }, t('itemDoneDone'))}
                      >
                        <Check aria-hidden="true" />
                        {t('itemDone')}
                      </Button>
                    ) : null}
                    {!it.required || page.perms.edit ? (
                      <Button variant="quiet" size="sm" onClick={() => setSkipping(it)}>
                        <SkipForward aria-hidden="true" />
                        {t('itemSkip')}
                      </Button>
                    ) : null}
                    <Link href={`/cases/${it.caseId}`} className="font-semibold text-link hover:underline">
                      {t('caseOpen')}
                    </Link>
                  </span>
                </li>
              );
            })}
          </ul>
        </WorkCard>
      )}
      <ReasonDialog
        open={skipping !== null}
        title={t('itemSkip')}
        text={t('itemSkipText')}
        label={t('reason')}
        confirm={t('itemSkip')}
        pending={pending}
        onClose={() => setSkipping(null)}
        onConfirm={(reason) =>
          act(
            'skipItem',
            { itemId: skipping?.id, reason },
            t('itemSkipDone'),
            (r) => r.ok && setSkipping(null),
          )
        }
      />
    </div>
  );
}
