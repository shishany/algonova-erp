'use client';
import { Button, Checkbox, Field, Input, PageHeader, StatusPill, Textarea, WorkCard } from '@algonova/ui';
import {
  Check,
  CornerDownLeft,
  PackagePlus,
  PenLine,
  ShieldAlert,
  SkipForward,
  UserRoundCog,
  X,
} from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CaseDetail, CaseItemRow } from '../../../../lib/people-cases';
import { SelectField } from '../../fin/form-ui';
import { Fact, ReasonDialog, todayRiyadh, useLocalName } from '../../fin/ui';
import { FormDialog, useDate, useHrAct } from '../../hr/ui';
import {
  EXIT_REASONS,
  ProgressBar,
  actionKey,
  caseStatusKey,
  caseTone,
  itemStatusKey,
  itemTone,
  progressOf,
  useAreaName,
  useOwnerName,
} from '../case-ui';

/** One case (onboarding-and-offboarding.md §7): items by area, issued items, clearance, the gate and the exit interview. */
export function CaseView({ detail: d }: { detail: CaseDetail }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const area = useAreaName();
  const owner = useOwnerName();
  const { act, pending } = useHrAct();
  const [skipping, setSkipping] = React.useState<string | null>(null);
  const [assigning, setAssigning] = React.useState<CaseItemRow | null>(null);
  const [issuing, setIssuing] = React.useState<string | null | false>(false);
  const [returning, setReturning] = React.useState<string | null>(null);
  const [withdrawing, setWithdrawing] = React.useState<string | null>(null);
  const [overriding, setOverriding] = React.useState(false);
  const [closing, setClosing] = React.useState(false);
  const [interview, setInterview] = React.useState(false);
  const live = d.status !== 'closed';
  const off = d.direction === 'offboarding';
  const groups = new Map<string | null, CaseItemRow[]>();
  for (const it of d.items) groups.set(it.area, [...(groups.get(it.area) ?? []), it]);
  const signed = (a: string) => d.signatures.find((s) => s.area === a && !s.withdrawnAt);
  const normalClose = d.status === 'completed' || (d.status === 'cleared' && d.today > d.anchorDate);

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={`${name(d.nameEn, d.nameAr)} · ${t(off ? 'dirOffboarding' : 'dirOnboarding')}`}
        description={t(off ? 'caseOffText' : 'caseOnText')}
        actions={
          live && (normalClose ? d.perms.edit : d.perms.override) ? (
            <Button
              variant="quiet"
              onClick={() =>
                normalClose ? act('closeCase', { caseId: d.id }, t('closeDone')) : setClosing(true)
              }
            >
              <X aria-hidden="true" />
              {t('closeCase')}
            </Button>
          ) : undefined
        }
      />
      <WorkCard title={t('caseSummary')}>
        <div className="flex flex-col gap-3 text-sm">
          <div className="flex flex-wrap items-center gap-2">
            <StatusPill tone={caseTone[d.status]}>{t(caseStatusKey[d.status])}</StatusPill>
            {d.pastProbation ? <StatusPill tone="danger">{t('casePastProbation')}</StatusPill> : null}
            {d.overdueItems > 0 && live ? (
              <StatusPill tone="danger">{t('caseOverdueItems', { count: d.overdueItems })}</StatusPill>
            ) : null}
          </div>
          <dl className="grid grid-cols-2 gap-3 md:grid-cols-4">
            <Fact label={t('employeeNumber')}>
              <span className="num">{d.number ?? t('noNumber')}</span>
            </Fact>
            <Fact label={t(off ? 'caseAnchorLast' : 'caseAnchorStart')}>{date(d.anchorDate)}</Fact>
            {d.leavingKind ? (
              <Fact label={t('endKind')}>{t(`end${pascal(d.leavingKind)}` as 'endOther')}</Fact>
            ) : null}
            <Fact label={t('caseOpened')}>{date(d.openedAt.slice(0, 10))}</Fact>
          </dl>
          <ProgressBar value={progressOf(d)} label={t('caseProgressLabel')} />
          <p className="text-ink-2">{t('caseProgress', { done: d.requiredDone, total: d.requiredTotal })}</p>
          {d.closedAt ? (
            <p className="text-ink-muted">
              {t('closedOn', { date: date(d.closedAt.slice(0, 10)) })}
              {d.closedReason ? ` · ${d.closedReason}` : ''}
            </p>
          ) : null}
          {d.perms.view ? (
            <Link href={`/employees/${d.employeeId}`} className="font-semibold text-link hover:underline">
              {t('openEmployee')}
            </Link>
          ) : null}
        </div>
      </WorkCard>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-3">
        <div className="flex flex-col gap-4 xl:col-span-2">
          {[...groups.entries()].map(([a, list]) => (
            <WorkCard key={a ?? '-'} title={off ? area(a) : t('caseItems')}>
              <ul className="flex flex-col divide-y divide-line-soft text-sm">
                {list.map((it) => {
                  const canDo = live && it.status === 'open' && (it.mine || d.perms.edit);
                  return (
                    <li key={it.id} className="flex flex-col gap-2 py-3 first:pt-0 last:pb-0">
                      <div className="flex flex-wrap items-start justify-between gap-2">
                        <span>
                          <span className="font-semibold text-ink">{name(it.titleEn, it.titleAr)}</span>
                          <span className="block text-ink-muted">
                            {owner(it, name)} · {t('itemDue')} {date(it.dueOn)} ·{' '}
                            {t(it.required ? 'itemRequired' : 'itemOptional')} · {t(actionKey[it.action])}
                          </span>
                        </span>
                        <StatusPill
                          tone={it.status === 'open' && it.dueOn < d.today ? 'danger' : itemTone[it.status]}
                        >
                          {t(itemStatusKey[it.status])}
                        </StatusPill>
                      </div>
                      {it.status !== 'open' ? (
                        <p className="text-ink-muted">
                          {it.doneByName ? name(it.doneByName.en, it.doneByName.ar) : ''}
                          {it.doneAt ? ` · ${date(it.doneAt.slice(0, 10))}` : ''}
                          {it.skipReason ? ` · ${it.skipReason}` : ''}
                          {it.note ? ` · ${it.note}` : ''}
                        </p>
                      ) : null}
                      {canDo ? (
                        <div className="flex flex-wrap gap-2">
                          {it.action === 'issue_item' && !off ? (
                            <Button variant="quiet" size="sm" onClick={() => setIssuing(it.id)}>
                              <PackagePlus aria-hidden="true" />
                              {t('issue')}
                            </Button>
                          ) : null}
                          {it.action === 'exit_interview' ? (
                            d.perms.exitInterview ? (
                              <Button variant="quiet" size="sm" onClick={() => setInterview(true)}>
                                <PenLine aria-hidden="true" />
                                {t('exitRecord')}
                              </Button>
                            ) : null
                          ) : (
                            <Button
                              variant="next"
                              size="sm"
                              disabled={pending}
                              onClick={() => act('completeItem', { itemId: it.id }, t('itemDoneDone'))}
                            >
                              <Check aria-hidden="true" />
                              {t('itemDone')}
                            </Button>
                          )}
                          {!it.required || d.perms.edit ? (
                            <Button variant="quiet" size="sm" onClick={() => setSkipping(it.id)}>
                              <SkipForward aria-hidden="true" />
                              {t('itemSkip')}
                            </Button>
                          ) : null}
                          {d.perms.edit ? (
                            <Button variant="quiet" size="sm" onClick={() => setAssigning(it)}>
                              <UserRoundCog aria-hidden="true" />
                              {t('itemAssign')}
                            </Button>
                          ) : null}
                        </div>
                      ) : null}
                    </li>
                  );
                })}
              </ul>
            </WorkCard>
          ))}
        </div>

        <div className="flex flex-col gap-4">
          {off ? (
            <WorkCard title={t('clearanceTitle')}>
              <div className="flex flex-col gap-3 text-sm">
                <p className="text-ink-muted">{t('clearanceText')}</p>
                {d.unreturned > 0 ? (
                  <p className="font-semibold text-danger">{t('unreturnedNote', { count: d.unreturned })}</p>
                ) : null}
                <ul className="flex flex-col gap-2">
                  {d.areas.map((a) => {
                    const sig = signed(a);
                    const mineArea = d.items.some((i) => i.area === a && i.mine);
                    // The command refuses an area with required items open (and Issued items while anything is out).
                    const ready =
                      !d.items.some((i) => i.area === a && i.required && i.status === 'open') &&
                      (a !== 'assets' || d.unreturned === 0);
                    return (
                      <li key={a} className="flex flex-wrap items-center justify-between gap-2">
                        <span>
                          <span className="font-semibold">{area(a)}</span>
                          {sig ? (
                            <span className="block text-ink-muted">
                              {t('signedBy', {
                                name: sig.signedByName ? name(sig.signedByName.en, sig.signedByName.ar) : '—',
                              })}{' '}
                              · {date(sig.signedAt.slice(0, 10))}
                            </span>
                          ) : null}
                        </span>
                        {sig ? (
                          live && (d.perms.sign || mineArea) ? (
                            <Button variant="quiet" size="sm" onClick={() => setWithdrawing(a)}>
                              {t('withdraw')}
                            </Button>
                          ) : (
                            <StatusPill tone="success">{t('signed')}</StatusPill>
                          )
                        ) : ready && live && !d.isSelf && (d.perms.sign || mineArea) ? (
                          <Button
                            variant="next"
                            size="sm"
                            disabled={pending}
                            onClick={() => act('signClearance', { caseId: d.id, area: a }, t('signDone'))}
                          >
                            {t('sign')}
                          </Button>
                        ) : (
                          <StatusPill tone="warning">{t('pending')}</StatusPill>
                        )}
                      </li>
                    );
                  })}
                </ul>
                {d.signatures.some((s) => s.withdrawnAt) ? (
                  <ul className="flex flex-col gap-1 text-ink-muted">
                    {d.signatures
                      .filter((s) => s.withdrawnAt)
                      .map((s) => (
                        <li key={`${s.area}-${s.signedAt}`}>
                          {area(s.area)} ·{' '}
                          {t('withdrawnBy', {
                            name: s.withdrawnByName ? name(s.withdrawnByName.en, s.withdrawnByName.ar) : '—',
                            reason: s.reason ?? '',
                          })}
                        </li>
                      ))}
                  </ul>
                ) : null}
              </div>
            </WorkCard>
          ) : null}

          {off && d.perms.view ? (
            <WorkCard title={t('gateTitle')}>
              <div className="flex flex-col gap-3 text-sm">
                {d.status === 'cleared' ? (
                  <StatusPill tone="success">{t('gateCleared')}</StatusPill>
                ) : d.overridden ? (
                  <p className="font-semibold text-warning">
                    {t('gateOverridden', { reason: d.overrideReason ?? '' })}
                  </p>
                ) : (
                  <p className="text-ink-2">{t('gateBlocked')}</p>
                )}
                {live && d.status !== 'cleared' && !d.overridden && d.perms.override && !d.isSelf ? (
                  <Button variant="quiet" size="sm" onClick={() => setOverriding(true)}>
                    <ShieldAlert aria-hidden="true" />
                    {t('override')}
                  </Button>
                ) : null}
              </div>
            </WorkCard>
          ) : null}

          {d.issued ? (
            <WorkCard title={t('issuedTitle')}>
              <div className="flex flex-col gap-3 text-sm">
                <p className="text-ink-muted">{t('issuedText')}</p>
                {d.issued.length === 0 ? <p className="text-ink-muted">{t('issuedNone')}</p> : null}
                <ul className="flex flex-col gap-2">
                  {d.issued.map((x) => (
                    <li key={x.id} className="flex flex-wrap items-center justify-between gap-2">
                      <span>
                        <span className="font-semibold">{x.description}</span>
                        <span className="block text-ink-muted">
                          {x.reference ? (
                            <>
                              <span className="num">{x.reference}</span> ·{' '}
                            </>
                          ) : null}
                          {date(x.issuedOn)}
                          {x.returnedOn ? (
                            <>
                              {' → '}
                              {date(x.returnedOn)}
                              {x.note ? ` · ${x.note}` : ''}
                            </>
                          ) : null}
                        </span>
                      </span>
                      {x.condition ? (
                        <StatusPill
                          tone={
                            x.condition === 'good' ? 'success' : x.condition === 'lost' ? 'danger' : 'warning'
                          }
                        >
                          {t(`cond_${x.condition}`)}
                        </StatusPill>
                      ) : live && d.perms.edit ? (
                        <Button variant="quiet" size="sm" onClick={() => setReturning(x.id)}>
                          <CornerDownLeft aria-hidden="true" />
                          {t('returnItem')}
                        </Button>
                      ) : (
                        <StatusPill tone="warning">{t('notReturned')}</StatusPill>
                      )}
                    </li>
                  ))}
                </ul>
                {live && d.perms.edit ? (
                  <Button variant="quiet" size="sm" onClick={() => setIssuing(null)}>
                    <PackagePlus aria-hidden="true" />
                    {t('issue')}
                  </Button>
                ) : null}
              </div>
            </WorkCard>
          ) : null}

          {off && d.perms.exitInterview ? (
            <WorkCard title={t('exitTitle')}>
              <div className="flex flex-col gap-3 text-sm">
                <p className="text-ink-muted">{t('exitText')}</p>
                {d.exitInterview ? (
                  <dl className="flex flex-col gap-2">
                    <Fact label={t('heldOn')}>{date(d.exitInterview.heldOn)}</Fact>
                    <Fact label={t('exitReasons')}>
                      {d.exitInterview.reasons.map((r) => t(`er_${r}` as 'er_other')).join(' · ') || '—'}
                    </Fact>
                    {d.exitInterview.notes ? <dd className="text-ink-2">{d.exitInterview.notes}</dd> : null}
                  </dl>
                ) : (
                  <p className="text-ink-muted">{t('exitNone')}</p>
                )}
                {live && !d.isSelf ? (
                  <Button variant="quiet" size="sm" onClick={() => setInterview(true)}>
                    <PenLine aria-hidden="true" />
                    {t('exitRecord')}
                  </Button>
                ) : null}
              </div>
            </WorkCard>
          ) : null}
        </div>
      </div>

      <ReasonDialog
        open={skipping !== null}
        title={t('itemSkip')}
        text={t('itemSkipText')}
        label={t('reason')}
        confirm={t('itemSkip')}
        pending={pending}
        onClose={() => setSkipping(null)}
        onConfirm={(reason) =>
          act('skipItem', { itemId: skipping, reason }, t('itemSkipDone'), (r) => r.ok && setSkipping(null))
        }
      />
      <ReasonDialog
        open={withdrawing !== null}
        title={t('withdraw')}
        label={t('reason')}
        confirm={t('withdraw')}
        pending={pending}
        onClose={() => setWithdrawing(null)}
        onConfirm={(reason) =>
          act(
            'withdrawClearance',
            { caseId: d.id, area: withdrawing, reason },
            t('withdrawDone'),
            (r) => r.ok && setWithdrawing(null),
          )
        }
      />
      <ReasonDialog
        open={overriding}
        title={t('override')}
        text={t('overrideText')}
        label={t('reason')}
        confirm={t('override')}
        pending={pending}
        onClose={() => setOverriding(false)}
        onConfirm={(reason) =>
          act(
            'overrideClearance',
            { caseId: d.id, reason },
            t('overrideDone'),
            (r) => r.ok && setOverriding(false),
          )
        }
      />
      <ReasonDialog
        open={closing}
        title={t('closeCase')}
        text={t('closeText')}
        label={t('reason')}
        confirm={t('closeCase')}
        pending={pending}
        onClose={() => setClosing(false)}
        onConfirm={(reason) =>
          act('closeCase', { caseId: d.id, reason }, t('closeDone'), (r) => r.ok && setClosing(false))
        }
      />
      <AssignDialog item={assigning} members={d.members} onClose={() => setAssigning(null)} />
      <IssueDialog
        open={issuing !== false}
        employeeId={d.employeeId}
        caseItemId={issuing || null}
        onClose={() => setIssuing(false)}
      />
      <ReturnDialog issuedItemId={returning} onClose={() => setReturning(null)} />
      <InterviewDialog
        open={interview}
        caseId={d.id}
        current={d.exitInterview}
        onClose={() => setInterview(false)}
      />
    </div>
  );
}

const pascal = (s: string) => s.replace(/(^|_)([a-z])/g, (_, __, c: string) => c.toUpperCase());

function AssignDialog({
  item,
  members,
  onClose,
}: {
  item: CaseItemRow | null;
  members: CaseDetail['members'];
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const name = useLocalName();
  const { act, pending } = useHrAct();
  const [kind, setKind] = React.useState('user');
  const [userId, setUserId] = React.useState('');
  const [role, setRole] = React.useState('');
  React.useEffect(() => {
    setKind('user');
    setUserId('');
    setRole('');
  }, [item]);
  return (
    <FormDialog
      open={item !== null}
      title={t('itemAssign')}
      confirm={t('itemAssign')}
      pending={pending}
      disabled={kind === 'user' ? !userId : !/^[a-z_]+$/.test(role)}
      onClose={onClose}
      onConfirm={() =>
        act(
          'assignItem',
          kind === 'user' ? { itemId: item?.id, userId } : { itemId: item?.id, role },
          t('itemAssignDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <SelectField
        id="as-kind"
        label={t('ownerKind')}
        value={kind}
        onChange={setKind}
        blank={false}
        choices={[
          { value: 'user', label: t('assignPerson') },
          { value: 'role', label: t('assignRole') },
        ]}
      />
      {kind === 'user' ? (
        <SelectField
          id="as-user"
          label={t('assignPerson')}
          value={userId}
          onChange={setUserId}
          required
          choices={members.map((m) => ({ value: m.id, label: m.name ? name(m.name.en, m.name.ar) : m.id }))}
        />
      ) : (
        <SelectField
          id="as-role"
          label={t('assignRole')}
          value={role}
          onChange={setRole}
          required
          choices={['hr', 'hr_officer', 'hr_manager', 'finance_manager', 'department_manager'].map((r) => ({
            value: r,
            label: r === 'hr' ? t('ownerHr') : t('ownerRoleQueue', { role: r }),
          }))}
        />
      )}
    </FormDialog>
  );
}

function IssueDialog({
  open,
  employeeId,
  caseItemId,
  onClose,
}: {
  open: boolean;
  employeeId: string;
  caseItemId: string | null;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [description, setDescription] = React.useState('');
  const [reference, setReference] = React.useState('');
  const [issuedOn, setIssuedOn] = React.useState(todayRiyadh());
  React.useEffect(() => {
    if (open) {
      setDescription('');
      setReference('');
      setIssuedOn(todayRiyadh());
    }
  }, [open]);
  return (
    <FormDialog
      open={open}
      title={t('issue')}
      confirm={t('issue')}
      pending={pending}
      disabled={description.trim().length < 2 || !issuedOn}
      onClose={onClose}
      onConfirm={() =>
        act(
          'issueItem',
          {
            employeeId,
            description,
            reference: reference || undefined,
            issuedOn,
            caseItemId: caseItemId ?? undefined,
          },
          t('issueDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('issuedText')}</p>
      <Field id="is-desc" label={t('description')} required>
        <Input value={description} onChange={(e) => setDescription(e.target.value)} />
      </Field>
      <Field id="is-ref" label={t('referenceSerial')}>
        <Input value={reference} onChange={(e) => setReference(e.target.value)} />
      </Field>
      <Field id="is-on" label={t('issuedOn')} required>
        <Input type="date" value={issuedOn} onChange={(e) => setIssuedOn(e.target.value)} />
      </Field>
    </FormDialog>
  );
}

function ReturnDialog({ issuedItemId, onClose }: { issuedItemId: string | null; onClose: () => void }) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [returnedOn, setReturnedOn] = React.useState(todayRiyadh());
  const [condition, setCondition] = React.useState('good');
  const [note, setNote] = React.useState('');
  React.useEffect(() => {
    if (issuedItemId) {
      setReturnedOn(todayRiyadh());
      setCondition('good');
      setNote('');
    }
  }, [issuedItemId]);
  return (
    <FormDialog
      open={issuedItemId !== null}
      title={t('returnItem')}
      confirm={t('returnItem')}
      pending={pending}
      disabled={!returnedOn || (condition === 'lost' && note.trim().length < 3)}
      onClose={onClose}
      onConfirm={() =>
        act(
          'returnItem',
          { issuedItemId, returnedOn, condition, note: note || undefined },
          t('returnDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <Field id="rt-on" label={t('returnedOn')} required>
        <Input type="date" value={returnedOn} onChange={(e) => setReturnedOn(e.target.value)} />
      </Field>
      <SelectField
        id="rt-cond"
        label={t('condition')}
        value={condition}
        onChange={setCondition}
        blank={false}
        choices={(['good', 'damaged', 'lost'] as const).map((c) => ({ value: c, label: t(`cond_${c}`) }))}
      />
      <Field
        id="rt-note"
        label={t('notes')}
        required={condition === 'lost'}
        hint={condition === 'lost' ? t('lostNote') : undefined}
      >
        <Textarea value={note} onChange={(e) => setNote(e.target.value)} />
      </Field>
    </FormDialog>
  );
}

function InterviewDialog({
  open,
  caseId,
  current,
  onClose,
}: {
  open: boolean;
  caseId: string;
  current: CaseDetail['exitInterview'];
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [heldOn, setHeldOn] = React.useState(todayRiyadh());
  const [reasons, setReasons] = React.useState<string[]>([]);
  const [notes, setNotes] = React.useState('');
  React.useEffect(() => {
    if (open) {
      setHeldOn(current?.heldOn ?? todayRiyadh());
      setReasons(current?.reasons ?? []);
      setNotes(current?.notes ?? '');
    }
  }, [open, current]);
  const toggle = (r: string) => setReasons((xs) => (xs.includes(r) ? xs.filter((x) => x !== r) : [...xs, r]));
  return (
    <FormDialog
      open={open}
      title={t('exitRecord')}
      confirm={t('exitRecord')}
      pending={pending}
      disabled={!heldOn}
      onClose={onClose}
      onConfirm={() =>
        act(
          'recordExitInterview',
          { caseId, heldOn, reasons, notes: notes || undefined },
          t('exitDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('exitText')}</p>
      <Field id="ex-on" label={t('heldOn')} required>
        <Input type="date" value={heldOn} onChange={(e) => setHeldOn(e.target.value)} />
      </Field>
      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-semibold">{t('exitReasons')}</legend>
        <div className="grid grid-cols-2 gap-2">
          {EXIT_REASONS.map((r) => (
            <label key={r} className="flex items-center gap-2 text-sm">
              <Checkbox checked={reasons.includes(r)} onCheckedChange={() => toggle(r)} />
              {t(`er_${r}`)}
            </label>
          ))}
        </div>
      </fieldset>
      <Field id="ex-notes" label={t('notes')}>
        <Textarea value={notes} onChange={(e) => setNotes(e.target.value)} />
      </Field>
    </FormDialog>
  );
}
