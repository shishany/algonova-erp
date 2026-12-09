'use client';
import { Badge, Button, PageHeader, useToast } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import Link from 'next/link';
import * as React from 'react';
import type { DealsPage } from '../../../lib/master';
import { usePreferences } from '../../providers';
import { moveDealAction } from '../parties/actions';

/** The pipeline board: one column per stage. A deal moves only through the move command (the database refuses anything else). */
export function DealsView({ page }: { page: DealsPage }) {
  const t = useTranslations('deals');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const [pending, start] = React.useTransition();
  const stageName = (s: DealsPage['stages'][number]) => (locale === 'ar' ? s.nameAr : s.nameEn);
  const open = page.stages.filter((s) => s.outcome === 'open');
  function move(dealId: string, stageKey: string) {
    start(async () => {
      const r = await moveDealAction({ dealId, stageKey }, crypto.randomUUID());
      toast(
        r.ok
          ? { title: t('moved'), tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
    });
  }
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('title')} description={t('description')} />
      <ul className="flex flex-wrap gap-3" aria-label={t('totals')}>
        {page.totals.map((x) => (
          <li key={x.currency} className="rounded-lg border border-line bg-surface px-4 py-2 text-sm">
            <bdi className="num">{x.currency}</bdi>: {t('open')} <bdi className="num">{x.open}</bdi> ·{' '}
            {t('weighted')} <bdi className="num">{x.weighted}</bdi>
          </li>
        ))}
      </ul>
      <div className="grid gap-4 md:grid-cols-3 xl:grid-cols-4">
        {open.map((s, i) => {
          const next = open[i + 1];
          return (
            <section
              key={s.key}
              className="rounded-lg border border-line bg-surface p-3"
              aria-label={stageName(s)}
            >
              <h2 className="mb-2 flex items-center justify-between text-sm font-semibold">
                {stageName(s)}
                <Badge tone="outline">{page.deals.filter((d) => d.stageKey === s.key).length}</Badge>
              </h2>
              <ul className="flex flex-col gap-2">
                {page.deals
                  .filter((d) => d.stageKey === s.key)
                  .map((d) => (
                    <li key={d.id} className="rounded-md border border-line p-2 text-sm">
                      <p className="font-medium">
                        <Link
                          href={`/deals/${d.id}`}
                          className="text-link hover:text-link-hover hover:underline"
                        >
                          {d.title}
                        </Link>
                      </p>
                      <p className="text-ink-muted">
                        {(locale === 'ar' ? d.accountAr || d.accountEn : d.accountEn || d.accountAr) ?? ''}
                      </p>
                      <p className="num">
                        <bdi>
                          {d.value ?? '—'} {d.currency}
                        </bdi>
                      </p>
                      {next ? (
                        <Button
                          size="sm"
                          variant="secondary"
                          disabled={pending}
                          onClick={() => move(d.id, next.key)}
                        >
                          {t('moveTo', { stage: stageName(next) })}
                        </Button>
                      ) : null}
                    </li>
                  ))}
              </ul>
            </section>
          );
        })}
      </div>
    </div>
  );
}
