'use client';
import { EmptyState, PageHeader, StatusPill, WorkCard, Button } from '@algonova/ui';
import { Check, FileClock, X } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { ChangesPage, Pending } from '../../../lib/people';
import { Chip, useMoney } from '../consolidation/shared';
import { ReasonDialog, useLocalName } from '../fin/ui';
import { changeKindKey, changeStatusKey, changeTone, useDate, useHrAct, type ChangeKind } from '../hr/ui';

type Filter = Pending['status'];

/** The contract changes worklist (employees-and-contracts.md §3.4, §7): old and new side by side, approve or reject. */
export function ChangesView({ page }: { page: ChangesPage | null }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const money = useMoney();
  const { act, pending } = useHrAct();
  const [filter, setFilter] = React.useState<Filter | null>('pending_approval');
  const [rejecting, setRejecting] = React.useState<string | null>(null);
  if (!page) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const count = (s: Filter) => page.changes.filter((c) => c.status === s).length;
  const shown = page.changes.filter((c) => filter === null || c.status === filter);
  const lookup = (xs: { id: string; nameEn: string; nameAr: string }[], id: string | undefined) => {
    const x = xs.find((y) => y.id === id);
    return x ? name(x.nameEn, x.nameAr) : '—';
  };
  const { options } = page;

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('changesTitle')} description={t('changesText')} />
      <div role="group" aria-label={t('filterState')} className="flex flex-wrap gap-2">
        <Chip
          label={t('chipAll')}
          count={page.changes.length}
          active={filter === null}
          onClick={() => setFilter(null)}
        />
        {(['pending_approval', 'approved', 'rejected'] as const).map((s) => (
          <Chip
            key={s}
            label={t(changeStatusKey[s])}
            count={count(s)}
            active={filter === s}
            onClick={() => setFilter(filter === s ? null : s)}
          />
        ))}
      </div>
      {shown.length === 0 ? (
        <EmptyState icon={FileClock} title={t('changesNone')} text={t('changesNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('changesTitle')}>
          {shown.map((c) => {
            const old = page.current[c.employeeId] ?? [];
            const next = c.payload.payLines ?? [];
            return (
              <li key={c.id}>
                <WorkCard title={`${name(c.nameEn, c.nameAr)} · ${t(changeKindKey[c.kind as ChangeKind])}`}>
                  <div className="flex flex-col gap-3 text-sm">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="num text-ink-muted">
                        {c.number} · {t('effectiveOn')} {date(c.effectiveOn)}
                      </span>
                      <StatusPill tone={changeTone[c.status] ?? 'neutral'}>
                        {t(changeStatusKey[c.status])}
                      </StatusPill>
                    </div>
                    <p className="text-ink-2">{c.reason}</p>
                    {next.length > 0 && page.perms.salary ? (
                      <table className="w-full text-sm" aria-label={t('sideBySide')}>
                        <thead>
                          <tr className="text-ink-muted">
                            <th className="py-1 pe-3 text-start font-semibold">{t('payElement')}</th>
                            <th className="py-1 pe-3 text-end font-semibold">{t('before')}</th>
                            <th className="py-1 text-end font-semibold">{t('after')}</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-line-soft">
                          {next.map((l) => {
                            const before = old.find((o) => o.elementCode === l.elementCode);
                            const el = page.elements[l.elementCode];
                            return (
                              <tr key={l.elementCode}>
                                <td className="py-1 pe-3">
                                  {el ? name(el.nameEn, el.nameAr) : l.elementCode}
                                </td>
                                <td className="num py-1 pe-3 text-end">
                                  {before ? money(before.amount, before.currency) : '—'}
                                </td>
                                <td className="num py-1 text-end font-semibold">
                                  {money(l.amount, l.currency)}
                                </td>
                              </tr>
                            );
                          })}
                        </tbody>
                      </table>
                    ) : null}
                    {c.payload.endsOn ? (
                      <p>
                        <span className="text-ink-muted">{t('newEndDate')}: </span>
                        <span className="num font-semibold">{date(c.payload.endsOn)}</span>
                      </p>
                    ) : null}
                    {c.payload.assignment ? (
                      <dl className="grid grid-cols-3 gap-3">
                        <div>
                          <dt className="text-ink-muted">{t('department')}</dt>
                          <dd className="font-semibold">
                            {lookup(options.departments, c.payload.assignment.departmentId)}
                          </dd>
                        </div>
                        <div>
                          <dt className="text-ink-muted">{t('position')}</dt>
                          <dd className="font-semibold">
                            {lookup(options.positions, c.payload.assignment.positionId)}
                          </dd>
                        </div>
                        <div>
                          <dt className="text-ink-muted">{t('grade')}</dt>
                          <dd className="font-semibold">
                            {lookup(options.grades, c.payload.assignment.gradeId)}
                          </dd>
                        </div>
                      </dl>
                    ) : null}
                    {c.decisionNote ? <p className="text-ink-muted">{c.decisionNote}</p> : null}
                    <div className="flex flex-wrap items-center gap-2">
                      {c.status === 'pending_approval' && page.perms.contractApprove ? (
                        <>
                          <Button
                            variant="next"
                            size="sm"
                            disabled={pending}
                            onClick={() => act('approveContractChange', { changeId: c.id }, t('approveDone'))}
                          >
                            <Check aria-hidden="true" />
                            {t('approve')}
                          </Button>
                          <Button variant="quiet" size="sm" onClick={() => setRejecting(c.id)}>
                            <X aria-hidden="true" />
                            {t('reject')}
                          </Button>
                        </>
                      ) : null}
                      <Link
                        href={`/employees/${c.employeeId}`}
                        className="font-semibold text-link hover:underline"
                      >
                        {t('openEmployee')}
                      </Link>
                    </div>
                  </div>
                </WorkCard>
              </li>
            );
          })}
        </ul>
      )}
      <ReasonDialog
        open={rejecting !== null}
        title={t('reject')}
        label={t('reason')}
        confirm={t('reject')}
        pending={pending}
        onClose={() => setRejecting(null)}
        onConfirm={(note) =>
          act('rejectContractChange', { changeId: rejecting, note }, t('rejectDone'), () =>
            setRejecting(null),
          )
        }
      />
    </div>
  );
}
