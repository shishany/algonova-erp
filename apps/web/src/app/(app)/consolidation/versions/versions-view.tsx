'use client';
import {
  Button,
  Checkbox,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  EmptyState,
  Field,
  Input,
  PageHeader,
  StatusPill,
  Textarea,
  WorkCard,
  useToast,
  type StatusTone,
} from '@algonova/ui';
import { formatDate } from '@algonova/i18n';
import { FileCheck2, Layers, Play } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { VersionRow, VersionsPage } from '../../../../lib/consolidation';
import { usePreferences } from '../../../providers';
import { runConsolidationAction, signOffAction } from '../actions';
import { Chip, monthLabel, useMoney } from '../shared';

export const versionTone: Record<VersionRow['state'], StatusTone> = {
  draft: 'warning',
  final: 'success',
  superseded: 'neutral',
};
export const versionKey = { draft: 'vsDraft', final: 'vsFinal', superseded: 'vsSuperseded' } as const;

/** The versions list and the run page (consolidation.md §3.6, §7): blockers first, then every version as a card. */
export function VersionsView({ page }: { page: VersionsPage | null }) {
  const t = useTranslations('consolidation');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const money = useMoney();
  const [filter, setFilter] = React.useState<VersionRow['state'] | null>(null);
  const [period, setPeriod] = React.useState(() => new Date().toISOString().slice(0, 7));
  const [force, setForce] = React.useState(false);
  const [forceReason, setForceReason] = React.useState('');
  const [signing, setSigning] = React.useState<VersionRow | null>(null);
  const [pending, startTransition] = React.useTransition();

  if (!page || !page.isParent) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={t('vsTitle')} />
        <EmptyState title={t('notAllowed')} text={t('notInGroup')} />
      </div>
    );
  }
  const cur = page.reportingCurrency;
  const blocked = page.openPairs > 0;
  const shown = page.versions.filter((v) => (filter ? v.state === filter : true));
  const n = (s: VersionRow['state']) => page.versions.filter((v) => v.state === s).length;
  const canRun = period.length === 7 && (!blocked || !force || forceReason.trim().length >= 3);

  const run = () =>
    startTransition(async () => {
      const r = await runConsolidationAction(
        {
          period: `${period}-01`,
          force: blocked && force,
          forceReason: blocked && force ? forceReason : undefined,
        },
        crypto.randomUUID(),
      );
      toast(
        r.ok
          ? { title: t('vsRunDone'), tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
    });
  const signOff = (v: VersionRow) =>
    startTransition(async () => {
      const r = await signOffAction({ versionId: v.id }, crypto.randomUUID());
      toast(
        r.ok
          ? { title: t('vsSignedOff'), tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
      if (r.ok) setSigning(null);
    });

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('vsTitle')} description={t('vsText')} />
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <WorkCard title={t('vsBlockers')}>
          <div className="flex flex-col gap-2 text-sm">
            {blocked ? (
              <>
                <StatusPill tone="warning">{t('vsOpenPairs', { count: page.openPairs })}</StatusPill>
                <Link href="/consolidation/intercompany" className="font-semibold text-link hover:underline">
                  {t('vsOpenPairsLink')}
                </Link>
              </>
            ) : (
              <StatusPill tone="success">{t('vsNoBlockers')}</StatusPill>
            )}
            {page.tolerance !== null ? (
              <p className="text-ink-muted">{t('vsTolerance', { amount: money(page.tolerance, cur) })}</p>
            ) : null}
          </div>
        </WorkCard>
        <WorkCard title={t('vsRunTitle')}>
          <div className="flex flex-col gap-3">
            <Field id="run-period" label={t('vsPeriod')} required>
              <Input type="month" value={period} onChange={(e) => setPeriod(e.target.value)} />
            </Field>
            {blocked ? (
              <div className="flex flex-col gap-2">
                <label className="flex items-center gap-2 text-sm">
                  <Checkbox checked={force} onCheckedChange={(c) => setForce(c === true)} />
                  {t('vsForce')}
                </label>
                {force ? (
                  <Field id="run-force" label={t('vsForceReason')} hint={t('vsForceHint')} required>
                    <Textarea value={forceReason} onChange={(e) => setForceReason(e.target.value)} />
                  </Field>
                ) : null}
              </div>
            ) : null}
            <div>
              <Button variant="primary" disabled={pending || !canRun || (blocked && !force)} onClick={run}>
                <Play aria-hidden="true" />
                {pending ? t('vsRunning') : t('vsRun')}
              </Button>
            </div>
          </div>
        </WorkCard>
      </div>

      <div role="group" aria-label={t('vsFilterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.versions.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {(['draft', 'final', 'superseded'] as const).map((s) => (
          <Chip
            key={s}
            label={t(versionKey[s])}
            count={n(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>

      {page.versions.length === 0 ? (
        <EmptyState icon={Layers} title={t('vsNone')} text={t('vsNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('vsTitle')}>
          {shown.map((v) => (
            <li
              key={v.id}
              className="flex flex-col gap-3 rounded-card border border-line bg-card p-4 shadow-card"
            >
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h3 className="text-md font-semibold text-ink">
                  {monthLabel(v.period, locale)} · {t('vsVersion', { number: v.number })}
                </h3>
                <div className="flex flex-wrap items-center gap-2">
                  {v.forced ? <StatusPill tone="danger">{t('vsForced')}</StatusPill> : null}
                  <StatusPill tone={versionTone[v.state]}>{t(versionKey[v.state])}</StatusPill>
                </div>
              </div>
              <dl className="grid grid-cols-3 gap-3 text-sm">
                <div>
                  <dt className="text-ink-muted">{t('vsEliminations')}</dt>
                  <dd className="num font-semibold">{v.eliminations}</dd>
                </div>
                <div>
                  <dt className="text-ink-muted">{t('vsOpenAtRun')}</dt>
                  <dd className="num font-semibold">{v.openPairs}</dd>
                </div>
                <div>
                  <dt className="text-ink-muted">{t('vsResidual')}</dt>
                  <dd className="num font-semibold">{money(v.residual, cur)}</dd>
                </div>
              </dl>
              {v.forceReason ? (
                <p className="text-sm text-ink-muted">{t('vsForcedBy', { reason: v.forceReason })}</p>
              ) : null}
              {v.signedOffAt ? (
                <p className="text-sm text-ink-muted">
                  {t('vsSignedAt', { date: formatDate(v.signedOffAt.slice(0, 10), { locale }) })}
                </p>
              ) : null}
              <div className="flex flex-wrap items-center gap-2">
                <Button size="sm" variant="soft" asChild>
                  <Link href={`/consolidation/versions/${v.id}`}>{t('vsOpen')}</Link>
                </Button>
                {v.state === 'draft' ? (
                  <Button size="sm" variant="next" onClick={() => setSigning(v)}>
                    <FileCheck2 aria-hidden="true" />
                    {t('vsSignOff')}
                  </Button>
                ) : null}
              </div>
            </li>
          ))}
        </ul>
      )}

      <Dialog open={signing !== null} onOpenChange={(o) => !o && setSigning(null)}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('vsSignOffTitle', { number: signing?.number ?? 0 })}</DialogTitle>
            <DialogDescription>{t('vsSignOffText')}</DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setSigning(null)}>
              {t('cancel')}
            </Button>
            <Button variant="primary" disabled={pending} onClick={() => signing && signOff(signing)}>
              {t('vsSignOff')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
