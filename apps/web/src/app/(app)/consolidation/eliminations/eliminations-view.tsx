'use client';
import { formatDate, formatNumber } from '@algonova/i18n';
import { EmptyState, PageHeader, StatusPill } from '@algonova/ui';
import { Scissors } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { EliminationsPage } from '../../../../lib/consolidation';
import { usePreferences } from '../../../providers';
import { Chip, monthLabel, useCompanyName, useMoney } from '../shared';
import { versionKey, versionTone } from '../versions/versions-view';

/** The elimination entries of the consolidation ledger (consolidation.md §3.5, §7), each with the pair behind it. */
export function EliminationsView({ page }: { page: EliminationsPage | null }) {
  const t = useTranslations('consolidation');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useCompanyName(page?.companies ?? []);
  const [filter, setFilter] = React.useState<'draft' | 'final' | 'superseded' | null>(null);
  if (!page) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={t('elTitle')} />
        <EmptyState title={t('notAllowed')} text={t('notInGroup')} />
      </div>
    );
  }
  const count = (s: string) => page.rows.filter((r) => r.versionState === s).length;
  const shown = page.rows.filter((r) => (filter ? r.versionState === filter : true));
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('elTitle')} description={t('elText')} />
      <div role="group" aria-label={t('elFilterVersion')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.rows.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {(['draft', 'final', 'superseded'] as const).map((s) => (
          <Chip
            key={s}
            label={t(versionKey[s])}
            count={count(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {page.rows.length === 0 ? (
        <EmptyState icon={Scissors} title={t('elNone')} text={t('elNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('elTitle')}>
          {shown.map((r) => (
            <li
              key={r.id}
              className="flex flex-col gap-3 rounded-card border border-line bg-card p-4 shadow-card"
            >
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h3 className="text-md font-semibold text-ink">
                  {t('elOf', { seller: name(r.sellerId), buyer: name(r.buyerId) })}
                </h3>
                <div className="flex flex-wrap items-center gap-2">
                  <Link href={`/consolidation/versions/${r.versionId}`}>
                    <StatusPill tone={versionTone[r.versionState as 'draft']}>
                      {t('vsVersion', { number: r.versionNumber })} ·{' '}
                      {t(versionKey[r.versionState as 'draft'])}
                    </StatusPill>
                  </Link>
                </div>
              </div>
              <p className="text-sm text-ink-muted">
                {monthLabel(r.period, locale)} · {formatDate(r.date, { locale })}
              </p>
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead>
                    <tr className="text-ink-muted">
                      <th className="py-1.5 pe-3 text-start font-semibold">{t('elAccount')}</th>
                      <th className="py-1.5 pe-3 text-end font-semibold">{t('elDebit')}</th>
                      <th className="py-1.5 pe-3 text-end font-semibold">{t('elCredit')}</th>
                      <th className="py-1.5 text-end font-semibold">{t('elRate')}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-line-soft">
                    {r.lines.map((l, i) => (
                      <tr key={i}>
                        <td className="py-1.5 pe-3 text-start">{l.account}</td>
                        <td className="num py-1.5 pe-3 text-end">
                          {Number(l.debit) ? money(l.debit, page.currency) : ''}
                        </td>
                        <td className="num py-1.5 pe-3 text-end">
                          {Number(l.credit) ? money(l.credit, page.currency) : ''}
                        </td>
                        <td className="num py-1.5 text-end">
                          {l.rate ? formatNumber(l.rate, { locale }) : ''}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
