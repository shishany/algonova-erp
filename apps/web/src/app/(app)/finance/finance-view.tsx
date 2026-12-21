'use client';
import { formatDate, formatMoney, formatNumber, isCurrency, type Currency } from '@algonova/i18n';
import type { GroupFigures, WorkspaceFigures } from '@algonova/finance';
import { Button, KpiCard, PageHeader, StatusPill, WorkCard, WorkspaceGrid } from '@algonova/ui';
import { Gauge } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import { usePreferences } from '../../providers';

// The finance workspace (finance-workspace.md §3.1, §7.3): the finance manager's cards on real figures, or the
// Group's cards in the Group context. A card whose module is not built shows an honest empty state, never a number.
type Props =
  | { mode: 'company'; figures: WorkspaceFigures; name: string }
  | { mode: 'group'; group: GroupFigures; name: string };

export function FinanceView(props: Props) {
  const t = useTranslations('financeWorkspace');
  const tg = useTranslations('financeGroup');
  const tc = useTranslations('consolidation');
  const { locale } = usePreferences();
  const router = useRouter();
  const money = (amount: string, currency: string) =>
    isCurrency(currency) ? formatMoney({ amount, currency: currency as Currency }, { locale }) : amount;
  const time = (iso: string) =>
    new Intl.DateTimeFormat(locale, { timeStyle: 'short', timeZone: 'Asia/Riyadh' }).format(new Date(iso));

  if (props.mode === 'group') {
    const g = props.group;
    const cur = g.reportingCurrency;
    const label = (r: (typeof g.rows)[number]) => (locale === 'ar' ? r.nameAr : r.nameEn);
    return (
      <div className="flex flex-col gap-6">
        <PageHeader
          title={tg('title')}
          description={tg('subtitle', { currency: cur })}
          actions={
            <>
              <StatusPill tone="info">
                {tg('rateDate', { date: g.rateDate ? formatDate(g.rateDate, { locale }) : '—' })}
              </StatusPill>
              {g.provisional ? (
                <StatusPill tone="warning">
                  {g.intercompanyUnresolved > 0
                    ? tg('provisionalIntercompany', { count: g.intercompanyUnresolved })
                    : tg('provisionalRate')}
                </StatusPill>
              ) : (
                <StatusPill tone="success">{tg('intercompanyMatched')}</StatusPill>
              )}
            </>
          }
        />
        <WorkspaceGrid>
          <KpiCard
            label={tc('ovOwedNet')}
            value={money(g.totals.owed, cur)}
            tone="neutral"
            icon={<Gauge />}
            deltaText={
              Number(g.eliminated.owed) > 0
                ? tc('ovEliminated', { amount: money(g.eliminated.owed, cur) })
                : tc('ovNetNone')
            }
          />
          <KpiCard
            label={tg('overdue')}
            value={money(g.totals.overdue, cur)}
            tone={Number(g.totals.overdue) > 0 ? 'danger' : 'success'}
            deltaText={Number(g.totals.overdue) > 0 ? tg('needsChasing') : t('overdueNone')}
          />
          <KpiCard
            label={tc('ovRevenueNet')}
            value={money(g.totals.revenue, cur)}
            deltaText={
              Number(g.eliminated.revenue) > 0
                ? tc('ovEliminated', { amount: money(g.eliminated.revenue, cur) })
                : tc('ovNetNone')
            }
          />
          <KpiCard
            label={tc('ovCostNet')}
            value={money(g.totals.cost, cur)}
            deltaText={
              Number(g.eliminated.cost) > 0
                ? tc('ovEliminated', { amount: money(g.eliminated.cost, cur) })
                : tc('ovNetNone')
            }
          />
        </WorkspaceGrid>
        <WorkCard title={tg('byCompany')} info={tg('byCompanyInfo')} span={2} className="sm:col-span-2">
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-start text-ink-muted">
                  <th className="py-2 pe-4 text-start font-semibold">{tg('company')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('owed')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{tg('overdue')}</th>
                  <th className="py-2 pe-4 text-end font-semibold">{t('revenue')}</th>
                  <th className="py-2 text-end font-semibold">{tg('rate')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line-soft">
                {g.rows.map((r) => (
                  <tr key={r.code}>
                    <td className="py-2 pe-4">{label(r)}</td>
                    <td className="num py-2 pe-4 text-end">
                      {r.owedReporting ? money(r.owedReporting, cur) : tg('noRate')}
                    </td>
                    <td className="num py-2 pe-4 text-end">
                      {r.overdueReporting ? money(r.overdueReporting, cur) : tg('noRate')}
                    </td>
                    <td className="num py-2 pe-4 text-end">
                      {r.revenueReporting ? money(r.revenueReporting, cur) : tg('noRate')}
                    </td>
                    <td className="num py-2 text-end">
                      {r.rate
                        ? `1 ${r.baseCurrency} = ${formatNumber(r.rate, { locale })} ${cur}`
                        : tg('noRate')}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </WorkCard>
      </div>
    );
  }

  const f = props.figures;
  const cur = f.baseCurrency;
  const recv = f.receivables;
  const noRights = (title: string, info?: string) => (
    <WorkCard key={title} title={title} info={info} state="empty" stateText={t('noRights')} />
  );
  const later = (title: string) => (
    <WorkCard key={title} title={title} state="empty" stateText={t('notBuilt')} />
  );
  const updated = t('updated', { time: time(f.computedAt) });
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('greeting', { name: props.name })}
        actions={
          recv && recv.overdueCount > 0 ? (
            <Button variant="next" onClick={() => router.push('/invoices')}>
              {t('chase', { count: formatNumber(recv.overdueCount, { locale }) })}
            </Button>
          ) : (
            <Button variant="soft" asChild>
              <Link href="/invoices">{t('openInvoices')}</Link>
            </Button>
          )
        }
      />
      <WorkspaceGrid>
        {recv ? (
          <KpiCard
            label={t('owed')}
            value={money(recv.outstanding, cur)}
            tone={Number(recv.overdue) > 0 ? 'danger' : 'success'}
            deltaText={
              Number(recv.overdue) > 0 ? t('overdue', { amount: money(recv.overdue, cur) }) : t('overdueNone')
            }
            action={
              recv.overdueCount > 0
                ? {
                    label: t('chase', { count: formatNumber(recv.overdueCount, { locale }) }),
                    onClick: () => router.push('/invoices'),
                  }
                : undefined
            }
            peek={recv.top.map((r) => ({ label: r.label, value: money(r.value, cur) }))}
            peekLabel={t('peek')}
            computedAt={updated}
          />
        ) : (
          noRights(t('owed'), t('owedInfo'))
        )}
        {f.revenueThisMonth !== null ? (
          <KpiCard label={t('revenue')} value={money(f.revenueThisMonth, cur)} computedAt={updated} />
        ) : (
          noRights(t('revenue'))
        )}
        {f.costThisMonth !== null ? (
          <KpiCard label={t('cost')} value={money(f.costThisMonth, cur)} computedAt={updated} />
        ) : (
          noRights(t('cost'))
        )}
        {f.periodsOpen ? (
          <KpiCard
            label={t('close')}
            value={`${formatNumber(f.periodsOpen.open, { locale })}/${formatNumber(f.periodsOpen.total, { locale })}`}
            deltaText={t('closeOf', {
              open: formatNumber(f.periodsOpen.open, { locale }),
              total: formatNumber(f.periodsOpen.total, { locale }),
            })}
            targetPct={
              f.periodsOpen.total
                ? ((f.periodsOpen.total - f.periodsOpen.open) / f.periodsOpen.total) * 100
                : 0
            }
            targetLabel={t('closeInfo')}
          />
        ) : (
          noRights(t('close'))
        )}
        {later(t('bills'))}
        {later(t('cash'))}
        {later(t('budget'))}
        {later(t('tax'))}
      </WorkspaceGrid>
    </div>
  );
}
