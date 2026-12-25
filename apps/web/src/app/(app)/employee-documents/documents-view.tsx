'use client';
import { Button, EmptyState, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { IdCard } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DocumentRow, DocumentsPage } from '../../../lib/people';
import { Chip } from '../consolidation/shared';
import { useLocalName } from '../fin/ui';
import { RenewDialog } from '../hr/dialogs';
import { documentStateKey, documentTone, useDate, useDaysLeft } from '../hr/ui';

type Filter = DocumentRow['state'] | 'renewal';

/** The documents worklist (employees-and-contracts.md §3.5, §7): by days left, expiring, lapsed, renewal in progress. */
export function DocumentsView({ page }: { page: DocumentsPage | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const daysLeft = useDaysLeft();
  const [filter, setFilter] = React.useState<Filter | null>(null);
  const [renewing, setRenewing] = React.useState<string | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const matches = (d: DocumentRow, f: Filter) =>
    f === 'renewal' ? d.status === 'renewal_in_progress' : d.state === f;
  const count = (f: Filter) => page.documents.filter((d) => matches(d, f)).length;
  const shown = page.documents.filter((d) => filter === null || matches(d, filter));
  const chips: { id: Filter; label: string }[] = [
    { id: 'lapsed', label: t('docLapsed') },
    { id: 'expiring', label: t('docExpiring') },
    { id: 'valid', label: t('docValid') },
    { id: 'renewal', label: t('docRenewal') },
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('documentsTitle')} description={t('documentsText')} />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.documents.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {chips.map((c) => (
          <Chip
            key={c.id}
            label={c.label}
            count={count(c.id)}
            active={filter === c.id}
            onClick={() => setFilter(filter === c.id ? null : c.id)}
          />
        ))}
      </div>
      {shown.length === 0 ? (
        <EmptyState icon={IdCard} title={t('documentsNone')} text={t('documentsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('documentsTitle')}>
          {shown.map((d) => (
            <li key={d.documentId}>
              <WorkCard title={name(d.typeEn, d.typeAr)}>
                <div className="flex flex-col gap-3 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <Link
                      href={`/employees/${d.employeeId}`}
                      className="font-semibold text-ink hover:underline"
                    >
                      {name(d.nameEn, d.nameAr)}
                    </Link>
                    <StatusPill tone={documentTone[d.state]}>{t(documentStateKey[d.state])}</StatusPill>
                  </div>
                  <dl className="grid grid-cols-2 gap-3">
                    <div>
                      <dt className="text-ink-muted">{t('expiresOn')}</dt>
                      <dd className="num font-semibold">{date(d.expiresOn)}</dd>
                    </div>
                    <div>
                      <dt className="text-ink-muted">{t('daysLeftLabel')}</dt>
                      <dd className="num font-semibold">{daysLeft(d.daysLeft)}</dd>
                    </div>
                  </dl>
                  {page.perms.documentCreate ? (
                    <div>
                      <Button variant="soft" size="sm" onClick={() => setRenewing(d.documentId)}>
                        {t('renew')}
                      </Button>
                    </div>
                  ) : null}
                </div>
              </WorkCard>
            </li>
          ))}
        </ul>
      )}
      <RenewDialog
        documentId={renewing}
        title={t('renewTitle')}
        currency={page.currency}
        onClose={() => setRenewing(null)}
      />
    </div>
  );
}
