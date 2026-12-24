'use client';
import {
  Button,
  EmptyState,
  KpiCard,
  PageHeader,
  StatusPill,
  WorkCard,
  WorkspaceGrid,
  type StatusTone,
} from '@algonova/ui';
import { Boxes, Play } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { AssetFormsData } from '../../../lib/finance-forms';
import type { AssetRow, AssetsPage, DepreciationRunRow } from '../../../lib/finance-screens';
import { usePreferences } from '../../providers';
import { Chip, monthLabel, useMoney } from '../consolidation/shared';
import { AddAssetButton, DisposeAssetDialog, TransferAssetDialog } from './asset-forms';
import { ReasonDialog, useAct, useLocalName } from '../fin/ui';

const aTone: Record<AssetRow['status'], StatusTone> = {
  draft: 'warning',
  in_service: 'success',
  disposed: 'neutral',
};
const aKey = { draft: 'asDraft', in_service: 'asInService', disposed: 'asDisposed' } as const;
const rTone: Record<DepreciationRunRow['status'], StatusTone> = {
  posted: 'success',
  blocked: 'warning',
  reversed: 'neutral',
};
const rKey = { posted: 'drPosted', blocked: 'drBlocked', reversed: 'drReversed' } as const;

/** Fixed assets (fixed-assets.md §3, §7): the register with net book value, and the monthly depreciation run. */
export function AssetsView({ data, forms }: { data: AssetsPage | null; forms: AssetFormsData | null }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const money = useMoney();
  const name = useLocalName();
  const { act, pending } = useAct();
  const [filter, setFilter] = React.useState<AssetRow['status'] | 'nocustodian' | null>(null);
  const [tab, setTab] = React.useState<'register' | 'depreciation'>('register');
  const [reversing, setReversing] = React.useState<DepreciationRunRow | null>(null);
  const [transferring, setTransferring] = React.useState<AssetRow | null>(null);
  const [disposing, setDisposing] = React.useState<AssetRow | null>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const cur = data.currency;
  const live = data.assets.filter((a) => a.status === 'in_service');
  const sameCur = live.filter((a) => a.currency === cur);
  const nbv = sameCur.reduce((x, a) => x + Number(a.nbv), 0).toFixed(4);
  const month = new Date().toISOString().slice(0, 7);
  const thisMonth = data.runs.find((r) => r.month.slice(0, 7) === month && r.status === 'posted');
  const noCustodian = live.filter((a) => !a.custodianEn && !a.location);
  const ran = new Set(data.runs.filter((r) => r.status !== 'reversed').map((r) => r.month.slice(0, 7)));
  const runnable = data.periods.filter((p) => !ran.has(p.month.slice(0, 7)) && p.assetsState === 'open');
  const shown = data.assets.filter((a) =>
    filter === null ? true : filter === 'nocustodian' ? noCustodian.includes(a) : a.status === filter,
  );
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('assetsTitle')}
        description={t('assetsText')}
        actions={<AddAssetButton forms={forms} />}
      />
      <WorkspaceGrid>
        <KpiCard
          label={t('kpiNbv')}
          value={money(nbv, cur)}
          deltaText={t('assetsCount', { count: live.length })}
        />
        <KpiCard
          label={t('kpiDepMonth')}
          value={money(thisMonth?.total ?? '0', cur)}
          tone={thisMonth ? 'success' : 'warning'}
          deltaText={thisMonth ? t('depDone') : t('depNotYet')}
          action={
            !thisMonth && runnable[0]
              ? {
                  label: t('runNow'),
                  onClick: () => act('runDepreciation', { periodId: runnable[0]?.id }, t('depRan')),
                }
              : undefined
          }
        />
        <KpiCard
          label={t('kpiNoCustodian')}
          value={String(noCustodian.length)}
          tone={noCustodian.length > 0 ? 'warning' : 'success'}
          action={
            noCustodian.length > 0
              ? {
                  label: t('show'),
                  onClick: () => {
                    setTab('register');
                    setFilter('nocustodian');
                  },
                }
              : undefined
          }
        />
        <KpiCard
          label={t('kpiCountDiff')}
          value={String(data.countDifferences)}
          tone={data.countDifferences > 0 ? 'danger' : 'success'}
        />
      </WorkspaceGrid>
      <div role="group" aria-label={t('assetsTitle')} className="flex flex-wrap gap-2">
        <Chip
          label={t('tabRegister')}
          count={data.assets.length}
          active={tab === 'register'}
          onClick={() => setTab('register')}
        />
        <Chip
          label={t('tabDepreciation')}
          count={data.runs.length}
          active={tab === 'depreciation'}
          onClick={() => setTab('depreciation')}
        />
      </div>
      {tab === 'register' ? (
        <>
          <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
            <Chip
              label={t('chipAll')}
              count={data.assets.length}
              active={filter === null}
              onClick={() => setFilter(null)}
            />
            {(['draft', 'in_service', 'disposed'] as const).map((s) => (
              <Chip
                key={s}
                label={t(aKey[s])}
                count={data.assets.filter((a) => a.status === s).length}
                active={filter === s}
                onClick={() => setFilter(filter === s ? null : s)}
              />
            ))}
            <Chip
              label={t('chipNoCustodian')}
              count={noCustodian.length}
              active={filter === 'nocustodian'}
              onClick={() => setFilter(filter === 'nocustodian' ? null : 'nocustodian')}
            />
          </div>
          {data.assets.length === 0 ? (
            <EmptyState icon={Boxes} title={t('assetsNone')} text={t('assetsNoneText')} />
          ) : (
            <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('tabRegister')}>
              {shown.map((a) => (
                <li key={a.id}>
                  <WorkCard title={`${a.number} · ${name(a.nameEn, a.nameAr)}`}>
                    <div className="flex flex-col gap-3 text-sm">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <span className="text-ink-muted">{name(a.categoryEn, a.categoryAr)}</span>
                        <StatusPill tone={aTone[a.status]}>{t(aKey[a.status])}</StatusPill>
                      </div>
                      <dl className="grid grid-cols-3 gap-3">
                        <div>
                          <dt className="text-ink-muted">{t('cost')}</dt>
                          <dd className="num font-semibold">{money(a.cost, a.currency)}</dd>
                        </div>
                        <div>
                          <dt className="text-ink-muted">{t('accumulated')}</dt>
                          <dd className="num font-semibold">{money(a.accumulated, a.currency)}</dd>
                        </div>
                        <div>
                          <dt className="text-ink-muted">{t('nbv')}</dt>
                          <dd className="num font-semibold">{money(a.nbv, a.currency)}</dd>
                        </div>
                      </dl>
                      <p className="text-ink-muted">
                        {[a.location, a.custodianEn ? name(a.custodianEn, a.custodianAr) : null]
                          .filter(Boolean)
                          .join(' · ') || t('noCustodianNote')}
                      </p>
                      {a.status === 'in_service' ? (
                        <div className="flex flex-wrap gap-2">
                          <Button size="sm" variant="soft" onClick={() => setTransferring(a)}>
                            {t('assetTransfer')}
                          </Button>
                          <Button size="sm" variant="soft" onClick={() => setDisposing(a)}>
                            {t('assetDispose')}
                          </Button>
                        </div>
                      ) : null}
                      {a.status === 'draft' ? (
                        <div>
                          <Button
                            size="sm"
                            variant="next"
                            disabled={pending}
                            onClick={() => act('activateAsset', { assetId: a.id }, t('assetActivated'))}
                          >
                            {t('activateAsset')}
                          </Button>
                        </div>
                      ) : null}
                    </div>
                  </WorkCard>
                </li>
              ))}
            </ul>
          )}
        </>
      ) : (
        <>
          {runnable.length > 0 ? (
            <WorkCard title={t('runDepTitle')}>
              <div className="flex flex-wrap items-center gap-2 text-sm">
                {runnable.slice(0, 6).map((p) => (
                  <Button
                    key={p.id}
                    size="sm"
                    variant="next"
                    disabled={pending}
                    onClick={() => act('runDepreciation', { periodId: p.id }, t('depRan'))}
                  >
                    <Play aria-hidden="true" />
                    {monthLabel(p.month, locale)}
                  </Button>
                ))}
              </div>
            </WorkCard>
          ) : null}
          {data.runs.length === 0 ? (
            <EmptyState title={t('runsNone')} text={t('runsNoneText')} />
          ) : (
            <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('tabDepreciation')}>
              {data.runs.map((r) => (
                <li key={r.id}>
                  <WorkCard title={monthLabel(r.month, locale)}>
                    <div className="flex flex-col gap-3 text-sm">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <span className="num text-lg font-semibold">{money(r.total, cur)}</span>
                        <StatusPill tone={rTone[r.status]}>{t(rKey[r.status])}</StatusPill>
                      </div>
                      <p className="text-ink-muted">
                        {t('assetsCount', { count: r.assetCount })}
                        {r.reason ? ` · ${r.reason}` : ''}
                      </p>
                      {r.status === 'posted' ? (
                        <div>
                          <Button size="sm" variant="soft" onClick={() => setReversing(r)}>
                            {t('reverse')}
                          </Button>
                        </div>
                      ) : null}
                    </div>
                  </WorkCard>
                </li>
              ))}
            </ul>
          )}
        </>
      )}
      <ReasonDialog
        open={reversing !== null}
        title={t('reverseRunTitle', { month: reversing ? monthLabel(reversing.month, locale) : '' })}
        text={t('reverseRunText')}
        label={t('reason')}
        confirm={t('reverse')}
        pending={pending}
        onClose={() => setReversing(null)}
        onConfirm={(reason) =>
          reversing &&
          act(
            'reverseDepreciationRun',
            { runId: reversing.id, reason },
            t('reversed'),
            (r) => r.ok && setReversing(null),
          )
        }
      />
      <TransferAssetDialog
        forms={forms}
        asset={
          transferring ? { id: transferring.id, name: name(transferring.nameEn, transferring.nameAr) } : null
        }
        onClose={() => setTransferring(null)}
      />
      <DisposeAssetDialog
        forms={forms}
        asset={disposing ? { id: disposing.id, name: name(disposing.nameEn, disposing.nameAr) } : null}
        onClose={() => setDisposing(null)}
      />
    </div>
  );
}
