'use client';
import {
  Button,
  Field,
  Input,
  PageHeader,
  StatusPill,
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
  Textarea,
  WorkCard,
} from '@algonova/ui';
import { CalendarPlus, FilePlus2, LogOut, Repeat, Shuffle, UserCheck, UserPlus } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { EmployeeDetail } from '../../../../lib/people';
import type { CaseCard } from '../../../../lib/people-cases';
import { caseStatusKey, caseTone } from '../../cases/case-ui';
import { LEFT_STATUS } from '../../../../lib/people-status';
import { useMoney } from '../../consolidation/shared';
import { SelectField } from '../../fin/form-ui';
import { Fact, useLocalName } from '../../fin/ui';
import { revealDocumentNumber } from '../../hr/actions';
import { AddDocumentDialog, RenewDialog } from '../../hr/dialogs';
import {
  changeKindKey,
  changeStatusKey,
  changeTone,
  documentStateKey,
  documentTone,
  employeeStatusKey,
  employeeTone,
  FormDialog,
  useDate,
  useDaysLeft,
  useHrAct,
  type ChangeKind,
} from '../../hr/ui';

type Dialog = 'assign' | 'change' | 'document' | 'activate' | 'end' | 'rehire' | 'contract' | null;
const END_KINDS = ['resignation', 'termination', 'contract_end', 'retirement', 'death', 'other'] as const;
const endKindKey = {
  resignation: 'endResignation',
  termination: 'endTermination',
  contract_end: 'endContractEnd',
  retirement: 'endRetirement',
  death: 'endDeath',
  other: 'endOther',
} as const;
const missingKey = {
  assignment: 'missAssignment',
  contract: 'missContract',
  basicPay: 'missBasicPay',
  primaryId: 'missPrimaryId',
} as const;

/** One employee (employees-and-contracts.md §3.9): a card with tabs that follow the reader's rights; a hidden tab is absent. */
export function EmployeeView({ detail, cases = [] }: { detail: EmployeeDetail; cases?: CaseCard[] }) {
  const t = useTranslations('people');
  const name = useLocalName();
  const date = useDate();
  const money = useMoney();
  const daysLeft = useDaysLeft();
  const [dialog, setDialog] = React.useState<Dialog>(null);
  const [renewing, setRenewing] = React.useState<string | null>(null);
  const [revealed, setRevealed] = React.useState<Record<string, string>>({});
  const { employee: e, perms, contract, options } = detail;
  const open = (d: Dialog) => () => setDialog(d);
  const close = () => setDialog(null);
  const live = e.status === 'active' || e.status === 'on_notice';
  const current = detail.assignments.find((a) => a.validTo === null) ?? detail.assignments[0];

  const reveal = async (id: string) => {
    const r = await revealDocumentNumber(id);
    setRevealed((x) => ({ ...x, [id]: r.ok && r.number ? r.number : t('revealRefused') }));
  };

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={name(e.nameEn, e.nameAr)}
        description={[
          e.number ?? t('noNumber'),
          e.positionEn || e.positionAr ? name(e.positionEn, e.positionAr) : null,
        ]
          .filter(Boolean)
          .join(' · ')}
        actions={
          <>
            <StatusPill tone={employeeTone[e.status]}>{t(employeeStatusKey[e.status])}</StatusPill>
            {e.status === 'draft' && perms.approve ? (
              <Button variant="next" onClick={open('activate')}>
                <UserCheck aria-hidden="true" />
                {t('activate')}
              </Button>
            ) : null}
            {e.status === 'draft' && !contract && perms.contractCreate && perms.salary ? (
              <Button variant="soft" onClick={open('contract')}>
                <FilePlus2 aria-hidden="true" />
                {t('contractAdd')}
              </Button>
            ) : null}
            {live && perms.assignmentCreate ? (
              <Button variant="soft" onClick={open('assign')}>
                <Shuffle aria-hidden="true" />
                {t('assignChange')}
              </Button>
            ) : null}
            {live && contract?.status === 'active' && perms.contractEdit ? (
              <Button variant="soft" onClick={open('change')}>
                <Repeat aria-hidden="true" />
                {t('changeRequest')}
              </Button>
            ) : null}
            {e.status !== LEFT_STATUS && e.status !== 'cancelled' && perms.documentCreate ? (
              <Button variant="soft" onClick={open('document')}>
                <CalendarPlus aria-hidden="true" />
                {t('docAdd')}
              </Button>
            ) : null}
            {live && perms.deactivate ? (
              <Button variant="quiet" onClick={open('end')}>
                <LogOut aria-hidden="true" />
                {t('endEmployment')}
              </Button>
            ) : null}
            {e.status === LEFT_STATUS && perms.create ? (
              <Button variant="soft" onClick={open('rehire')}>
                <UserPlus aria-hidden="true" />
                {t('rehire')}
              </Button>
            ) : null}
          </>
        }
      />

      {e.status === 'draft' ? (
        <WorkCard title={t('draftChecks')}>
          {detail.missing.length === 0 ? (
            <p className="text-sm text-success">{t('draftReady')}</p>
          ) : (
            <ul className="list-disc ps-5 text-sm text-ink-2">
              {detail.missing.map((m) => (
                <li key={m}>{t(missingKey[m])}</li>
              ))}
            </ul>
          )}
        </WorkCard>
      ) : null}

      <Tabs defaultValue="summary">
        <TabsList>
          <TabsTrigger value="summary">{t('tabSummary')}</TabsTrigger>
          <TabsTrigger value="assignments">{t('tabAssignments')}</TabsTrigger>
          {contract ? (
            <TabsTrigger value="contract">
              {t(detail.payLines ? 'tabContractPay' : 'tabContract')}
            </TabsTrigger>
          ) : null}
          <TabsTrigger value="documents">{t('tabDocuments')}</TabsTrigger>
          {cases.length > 0 ? <TabsTrigger value="cases">{t('tabCases')}</TabsTrigger> : null}
          <TabsTrigger value="history">{t('tabHistory')}</TabsTrigger>
        </TabsList>

        {cases.length > 0 ? (
          <TabsContent value="cases">
            <WorkCard title={t('tabCases')}>
              <ul className="flex flex-col gap-3 text-sm">
                {cases.map((c) => (
                  <li key={c.id} className="flex flex-wrap items-center justify-between gap-2">
                    <span>
                      <span className="font-semibold text-ink">
                        {t(c.direction === 'onboarding' ? 'dirOnboarding' : 'dirOffboarding')}
                      </span>
                      <span className="block text-ink-muted">
                        {t('caseProgress', { done: c.requiredDone, total: c.requiredTotal })} ·{' '}
                        {date(c.anchorDate)}
                      </span>
                    </span>
                    <span className="flex items-center gap-2">
                      <StatusPill tone={caseTone[c.status]}>{t(caseStatusKey[c.status])}</StatusPill>
                      <Link href={`/cases/${c.id}`} className="font-semibold text-link hover:underline">
                        {t('caseOpen')}
                      </Link>
                    </span>
                  </li>
                ))}
              </ul>
            </WorkCard>
          </TabsContent>
        ) : null}

        <TabsContent value="summary">
          <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
            <WorkCard title={t('cardEmployment')}>
              <dl className="grid grid-cols-2 gap-3 text-sm">
                <Fact label={t('department')}>
                  {name(current?.departmentEn ?? null, current?.departmentAr ?? null)}
                </Fact>
                <Fact label={t('position')}>
                  {name(current?.positionEn ?? null, current?.positionAr ?? null)}
                </Fact>
                <Fact label={t('grade')}>{name(current?.gradeEn ?? null, current?.gradeAr ?? null)}</Fact>
                <Fact label={t('manager')}>
                  {name(current?.managerEn ?? null, current?.managerAr ?? null)}
                </Fact>
                <Fact label={t('branch')}>{name(current?.branchEn ?? null, current?.branchAr ?? null)}</Fact>
                <Fact label={t('firstHired')}>{date(e.firstHiredOn ?? detail.periods[0]?.startedOn)}</Fact>
              </dl>
            </WorkCard>
            {contract ? (
              <WorkCard title={t('cardContract')}>
                <dl className="grid grid-cols-2 gap-3 text-sm">
                  <Fact label={t('contractNo')}>{contract.number ?? '—'}</Fact>
                  <Fact label={t('contractKind')}>
                    {t(contract.kind === 'fixed_term' ? 'kindFixed' : 'kindOpen')}
                  </Fact>
                  <Fact label={t('contractEnd')}>
                    {contract.endsOn ? date(contract.endsOn) : t('openEnded')}
                  </Fact>
                  <Fact label={t('probationEnds')}>{date(contract.probationEndsOn)}</Fact>
                </dl>
              </WorkCard>
            ) : null}
          </div>
        </TabsContent>

        <TabsContent value="assignments">
          <WorkCard title={t('tabAssignments')}>
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead>
                  <tr className="text-ink-muted">
                    {(['from', 'to', 'department', 'position', 'grade', 'manager', 'kind'] as const).map(
                      (h) => (
                        <th key={h} className="py-2 pe-4 text-start font-semibold">
                          {t(`col_${h}`)}
                        </th>
                      ),
                    )}
                  </tr>
                </thead>
                <tbody className="divide-y divide-line-soft">
                  {detail.assignments.map((a) => (
                    <tr key={a.id}>
                      <td className="num py-2 pe-4">{date(a.validFrom)}</td>
                      <td className="num py-2 pe-4">{a.validTo ? date(a.validTo) : t('current')}</td>
                      <td className="py-2 pe-4">{name(a.departmentEn, a.departmentAr)}</td>
                      <td className="py-2 pe-4">{name(a.positionEn, a.positionAr)}</td>
                      <td className="py-2 pe-4">{name(a.gradeEn, a.gradeAr)}</td>
                      <td className="py-2 pe-4">{name(a.managerEn, a.managerAr)}</td>
                      <td className="py-2 pe-4">{t(`ak_${a.kind}` as 'ak_hire')}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            {detail.assignments.length === 0 ? (
              <p className="text-sm text-ink-muted">{t('noAssignments')}</p>
            ) : null}
          </WorkCard>
        </TabsContent>

        {contract ? (
          <TabsContent value="contract">
            <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
              <WorkCard title={t('cardContract')}>
                <dl className="grid grid-cols-2 gap-3 text-sm">
                  <Fact label={t('contractNo')}>{contract.number ?? '—'}</Fact>
                  <Fact label={t('contractKind')}>
                    {t(contract.kind === 'fixed_term' ? 'kindFixed' : 'kindOpen')}
                  </Fact>
                  <Fact label={t('startOn')}>{date(contract.startedOn)}</Fact>
                  <Fact label={t('contractEnd')}>
                    {contract.endsOn ? date(contract.endsOn) : t('openEnded')}
                  </Fact>
                  <Fact label={t('probationDays')}>{contract.probationDays}</Fact>
                  <Fact label={t('probationEnds')}>{date(contract.probationEndsOn)}</Fact>
                  <Fact label={t('noticeDays')}>{contract.noticeDays}</Fact>
                  <Fact label={t('hoursPerWeek')}>{contract.hoursPerWeek}</Fact>
                </dl>
              </WorkCard>
              {detail.payLines ? (
                <WorkCard title={t('cardPay')}>
                  <ul className="flex flex-col gap-2 text-sm">
                    {detail.payLines.map((l) => (
                      <li key={l.id} className="flex items-center justify-between gap-2">
                        <span>
                          {name(l.nameEn, l.nameAr)}
                          {l.validFrom > detail.today ? (
                            <span className="ms-2 text-ink-muted">
                              {t('from', { date: date(l.validFrom) })}
                            </span>
                          ) : null}
                        </span>
                        <span className="num font-semibold">{money(l.amount, l.currency)}</span>
                      </li>
                    ))}
                  </ul>
                  <p className="mt-3 text-xs text-ink-muted">{t('payLogged')}</p>
                </WorkCard>
              ) : null}
            </div>
          </TabsContent>
        ) : null}

        <TabsContent value="documents">
          <WorkCard title={t('tabDocuments')}>
            {detail.documents.length === 0 ? (
              <p className="text-sm text-ink-muted">{t('noDocuments')}</p>
            ) : (
              <ul className="flex flex-col gap-3 text-sm">
                {detail.documents.map((d) => (
                  <li key={d.documentId} className="flex flex-wrap items-center justify-between gap-3">
                    <span>
                      <span className="font-semibold text-ink">{name(d.typeEn, d.typeAr)}</span>
                      <span className="block text-ink-muted">
                        {t('expiresOn')}: {date(d.expiresOn)} · {daysLeft(d.daysLeft)}
                      </span>
                      {perms.identity ? (
                        <span className="num block text-ink-2">
                          {revealed[d.documentId] ?? (
                            <button
                              type="button"
                              className="font-semibold text-link hover:underline"
                              onClick={() => reveal(d.documentId)}
                            >
                              {t('revealNumber')}
                            </button>
                          )}
                        </span>
                      ) : null}
                    </span>
                    <span className="flex items-center gap-2">
                      <StatusPill tone={documentTone[d.state]}>{t(documentStateKey[d.state])}</StatusPill>
                      {perms.documentCreate && live ? (
                        <Button variant="quiet" size="sm" onClick={() => setRenewing(d.documentId)}>
                          {t('renew')}
                        </Button>
                      ) : null}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </WorkCard>
        </TabsContent>

        <TabsContent value="history">
          <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
            <WorkCard title={t('cardPeriods')}>
              <ul className="flex flex-col gap-2 text-sm">
                {detail.periods.map((p) => (
                  <li key={p.startedOn} className="flex items-center justify-between gap-2">
                    <span className="num">
                      {date(p.startedOn)} → {p.endedOn ? date(p.endedOn) : t('current')}
                    </span>
                    {p.endKind ? (
                      <span className="text-ink-muted">
                        {t(endKindKey[p.endKind as (typeof END_KINDS)[number]])}
                      </span>
                    ) : null}
                  </li>
                ))}
              </ul>
            </WorkCard>
            <WorkCard title={t('cardChangesOfEmployee')}>
              {detail.changes.length === 0 ? (
                <p className="text-sm text-ink-muted">{t('noChanges')}</p>
              ) : (
                <ul className="flex flex-col gap-3 text-sm">
                  {detail.changes.map((c) => (
                    <li key={c.id} className="flex items-center justify-between gap-2">
                      <span>
                        <span className="font-semibold">{t(changeKindKey[c.kind as ChangeKind])}</span>
                        <span className="block text-ink-muted">
                          {c.number} · {date(c.effectiveOn)}
                        </span>
                      </span>
                      <StatusPill tone={changeTone[c.status] ?? 'neutral'}>
                        {t(changeStatusKey[c.status])}
                      </StatusPill>
                    </li>
                  ))}
                </ul>
              )}
            </WorkCard>
          </div>
        </TabsContent>
      </Tabs>

      <Link href="/employees" className="text-sm font-semibold text-link hover:underline">
        {t('backToEmployees')}
      </Link>

      <AddDocumentDialog
        open={dialog === 'document'}
        employeeId={e.id}
        types={options.documentTypes}
        currency={options.currency}
        onClose={close}
      />
      <RenewDialog
        documentId={renewing}
        title={t('renewTitle')}
        currency={options.currency}
        onClose={() => setRenewing(null)}
      />
      <ActivateDialog open={dialog === 'activate'} detail={detail} onClose={close} />
      <AssignDialog open={dialog === 'assign'} detail={detail} onClose={close} />
      <ChangeDialog open={dialog === 'change'} detail={detail} onClose={close} />
      <ContractDialog open={dialog === 'contract'} detail={detail} onClose={close} />
      <EndDialog open={dialog === 'end'} detail={detail} onClose={close} />
      <RehireDialog open={dialog === 'rehire'} detail={detail} onClose={close} />
    </div>
  );
}

function RehireDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [startOn, setStartOn] = React.useState(detail.today);
  return (
    <FormDialog
      open={open}
      title={t('rehire')}
      confirm={t('rehire')}
      pending={pending}
      disabled={startOn === ''}
      onClose={onClose}
      onConfirm={() =>
        act(
          'rehireEmployee',
          { employeeId: detail.employee.id, startOn },
          t('rehireDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('rehireText')}</p>
      <Field id="rh-start" label={t('startOn')} required>
        <Input type="date" value={startOn} onChange={(e) => setStartOn(e.target.value)} />
      </Field>
    </FormDialog>
  );
}

function ActivateDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [headcountReason, setHeadcount] = React.useState('');
  const [bandReason, setBand] = React.useState('');
  const [bankNote, setBank] = React.useState('');
  return (
    <FormDialog
      open={open}
      title={t('activate')}
      confirm={t('activate')}
      pending={pending}
      disabled={detail.missing.length > 0}
      onClose={onClose}
      onConfirm={() =>
        act(
          'activateEmployee',
          {
            employeeId: detail.employee.id,
            headcountReason: headcountReason || undefined,
            bandReason: bandReason || undefined,
            bankNote: bankNote || undefined,
          },
          t('activateDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('activateText')}</p>
      <Field id="a-head" label={t('headcountReason')} hint={t('optionalReasonHint')}>
        <Textarea value={headcountReason} onChange={(e) => setHeadcount(e.target.value)} />
      </Field>
      <Field id="a-band" label={t('bandReason')} hint={t('optionalReasonHint')}>
        <Textarea value={bandReason} onChange={(e) => setBand(e.target.value)} />
      </Field>
      <Field id="a-bank" label={t('bankNote')} hint={t('bankNoteHint')}>
        <Textarea value={bankNote} onChange={(e) => setBank(e.target.value)} />
      </Field>
    </FormDialog>
  );
}

function AssignDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const name = useLocalName();
  const { act, pending } = useHrAct();
  const { options } = detail;
  const [validFrom, setFrom] = React.useState(detail.today);
  const [kind, setKind] = React.useState('transfer');
  const [dept, setDept] = React.useState('');
  const [position, setPosition] = React.useState('');
  const [manager, setManager] = React.useState('');
  const [branch, setBranch] = React.useState('');
  const [reason, setReason] = React.useState('');
  const [headcountReason, setHeadcount] = React.useState('');
  const ch = (xs: { id: string; nameEn: string; nameAr: string }[]) =>
    xs.map((x) => ({ value: x.id, label: name(x.nameEn, x.nameAr) }));
  return (
    <FormDialog
      open={open}
      title={t('assignChange')}
      confirm={t('save')}
      pending={pending}
      disabled={!dept && !position && !manager && !branch}
      onClose={onClose}
      onConfirm={() =>
        act(
          'changeAssignment',
          {
            employeeId: detail.employee.id,
            validFrom,
            kind,
            reason: reason || undefined,
            headcountReason: headcountReason || undefined,
            departmentId: dept || undefined,
            positionId: position || undefined,
            managerEmployeeId: manager || undefined,
            branchId: branch || undefined,
          },
          t('assignDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('assignText')}</p>
      <Field id="as-from" label={t('effectiveOn')} required>
        <Input type="date" value={validFrom} onChange={(e) => setFrom(e.target.value)} />
      </Field>
      <SelectField
        id="as-kind"
        label={t('col_kind')}
        value={kind}
        onChange={setKind}
        blank={false}
        choices={['transfer', 'manager_change', 'location_change', 'secondment'].map((k) => ({
          value: k,
          label: t(`ak_${k}` as 'ak_hire'),
        }))}
      />
      <SelectField
        id="as-dept"
        label={t('department')}
        value={dept}
        onChange={setDept}
        choices={ch(options.departments)}
      />
      <SelectField
        id="as-pos"
        label={t('position')}
        value={position}
        onChange={setPosition}
        choices={ch(options.positions)}
      />
      <SelectField
        id="as-mgr"
        label={t('manager')}
        value={manager}
        onChange={setManager}
        choices={ch(options.managers)}
      />
      <SelectField
        id="as-br"
        label={t('branch')}
        value={branch}
        onChange={setBranch}
        choices={ch(options.branches)}
      />
      <Field id="as-reason" label={t('reason')}>
        <Input value={reason} onChange={(e) => setReason(e.target.value)} />
      </Field>
      <Field id="as-head" label={t('headcountReason')} hint={t('optionalReasonHint')}>
        <Input value={headcountReason} onChange={(e) => setHeadcount(e.target.value)} />
      </Field>
    </FormDialog>
  );
}

function ChangeDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const name = useLocalName();
  const { act, pending } = useHrAct();
  const { options, contract } = detail;
  const kinds: ChangeKind[] = detail.perms.salary
    ? ['increment', 'promotion', 'transfer', 'renewal', 'terms_change', 'conversion', 'pay_structure_change']
    : ['transfer', 'renewal', 'terms_change', 'conversion'];
  const [kind, setKind] = React.useState<ChangeKind>(kinds[0] ?? 'increment');
  const [effectiveOn, setEffective] = React.useState(detail.today);
  const [reason, setReason] = React.useState('');
  const [pay, setPay] = React.useState<Record<string, string>>({});
  const [endsOn, setEndsOn] = React.useState('');
  const [probation, setProbation] = React.useState('');
  const [notice, setNotice] = React.useState('');
  const [dept, setDept] = React.useState('');
  const [position, setPosition] = React.useState('');
  const [grade, setGrade] = React.useState('');
  const usesPay = kind === 'increment' || kind === 'pay_structure_change' || kind === 'promotion';
  const usesAssignment = kind === 'promotion' || kind === 'transfer';
  const ch = (xs: { id: string; nameEn: string; nameAr: string }[]) =>
    xs.map((x) => ({ value: x.id, label: name(x.nameEn, x.nameAr) }));
  const payLines = options.elements
    .filter((x) => (pay[x.code] ?? '') !== '' && Number(pay[x.code]) >= 0)
    .map((x) => ({ elementCode: x.code, amount: pay[x.code] ?? '', currency: options.currency }));
  const valid =
    reason.trim().length >= 3 &&
    (kind === 'conversion' ||
      (kind === 'renewal' && endsOn !== '') ||
      (kind === 'terms_change' && (probation !== '' || notice !== '')) ||
      ((kind === 'increment' || kind === 'pay_structure_change') && payLines.length > 0) ||
      (kind === 'promotion' && (grade !== '' || position !== '')) ||
      (kind === 'transfer' && (dept !== '' || position !== '')));
  return (
    <FormDialog
      open={open}
      title={t('changeRequest')}
      confirm={t('changeSend')}
      pending={pending}
      disabled={!valid || !contract}
      onClose={onClose}
      onConfirm={() =>
        act(
          'requestContractChange',
          {
            contractId: contract?.id,
            kind,
            effectiveOn,
            reason: reason.trim(),
            payLines: usesPay && payLines.length > 0 ? payLines : undefined,
            assignment: usesAssignment
              ? {
                  departmentId: dept || undefined,
                  positionId: position || undefined,
                  gradeId: grade || undefined,
                }
              : undefined,
            endsOn: kind === 'renewal' ? endsOn : undefined,
            probationDays: kind === 'terms_change' && probation !== '' ? Number(probation) : undefined,
            noticeDays: kind === 'terms_change' && notice !== '' ? Number(notice) : undefined,
          },
          t('changeDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('changeText')}</p>
      <SelectField
        id="c-kind"
        label={t('changeKind')}
        value={kind}
        onChange={(v) => setKind(v as ChangeKind)}
        blank={false}
        choices={kinds.map((k) => ({ value: k, label: t(changeKindKey[k]) }))}
      />
      <Field id="c-eff" label={t('effectiveOn')} required>
        <Input type="date" value={effectiveOn} onChange={(e) => setEffective(e.target.value)} />
      </Field>
      {usesPay
        ? options.elements.map((x) => (
            <Field
              key={x.code}
              id={`c-pay-${x.code}`}
              label={`${name(x.nameEn, x.nameAr)} (${options.currency})`}
            >
              <Input
                inputMode="decimal"
                value={pay[x.code] ?? ''}
                onChange={(e) => setPay({ ...pay, [x.code]: e.target.value })}
              />
            </Field>
          ))
        : null}
      {usesAssignment ? (
        <>
          <SelectField
            id="c-dept"
            label={t('department')}
            value={dept}
            onChange={setDept}
            choices={ch(options.departments)}
          />
          <SelectField
            id="c-pos"
            label={t('position')}
            value={position}
            onChange={setPosition}
            choices={ch(options.positions)}
          />
          <SelectField
            id="c-grade"
            label={t('grade')}
            value={grade}
            onChange={setGrade}
            choices={ch(options.grades)}
          />
        </>
      ) : null}
      {kind === 'renewal' ? (
        <Field id="c-ends" label={t('newEndDate')} required>
          <Input type="date" value={endsOn} onChange={(e) => setEndsOn(e.target.value)} />
        </Field>
      ) : null}
      {kind === 'terms_change' ? (
        <>
          <Field id="c-prob" label={t('probationDays')}>
            <Input inputMode="numeric" value={probation} onChange={(e) => setProbation(e.target.value)} />
          </Field>
          <Field id="c-notice" label={t('noticeDays')}>
            <Input inputMode="numeric" value={notice} onChange={(e) => setNotice(e.target.value)} />
          </Field>
        </>
      ) : null}
      <Field id="c-reason" label={t('reason')} required hint={t('reasonHint')}>
        <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
      </Field>
      {detail.perms.salary && usesPay ? <p className="text-xs text-ink-muted">{t('payRiseNote')}</p> : null}
    </FormDialog>
  );
}

function ContractDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const name = useLocalName();
  const { act, pending } = useHrAct();
  const { options } = detail;
  const [startedOn, setStart] = React.useState(detail.periods[0]?.startedOn ?? detail.today);
  const [kind, setKind] = React.useState<'open_ended' | 'fixed_term'>('open_ended');
  const [endsOn, setEnds] = React.useState('');
  const [probation, setProbation] = React.useState('90');
  const [hours, setHours] = React.useState('48');
  const [pay, setPay] = React.useState<Record<string, string>>({});
  const payLines = options.elements
    .filter((x) => (pay[x.code] ?? '') !== '' && Number(pay[x.code]) > 0)
    .map((x) => ({ elementCode: x.code, amount: pay[x.code] ?? '', currency: options.currency }));
  return (
    <FormDialog
      open={open}
      title={t('contractAdd')}
      confirm={t('save')}
      pending={pending}
      disabled={!payLines.some((l) => l.elementCode === 'basic') || (kind === 'fixed_term' && endsOn === '')}
      onClose={onClose}
      onConfirm={() =>
        act(
          'createContract',
          {
            employeeId: detail.employee.id,
            kind,
            startedOn,
            endsOn: kind === 'fixed_term' ? endsOn : undefined,
            probationDays: Number(probation || '0'),
            hoursPerWeek: Number(hours || '48'),
            payLines,
          },
          t('contractDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <Field id="k-start" label={t('startOn')} required>
        <Input type="date" value={startedOn} onChange={(e) => setStart(e.target.value)} />
      </Field>
      <SelectField
        id="k-kind"
        label={t('contractKind')}
        value={kind}
        onChange={(v) => setKind(v as typeof kind)}
        blank={false}
        choices={[
          { value: 'open_ended', label: t('kindOpen') },
          { value: 'fixed_term', label: t('kindFixed') },
        ]}
      />
      {kind === 'fixed_term' ? (
        <Field id="k-ends" label={t('endsOn')} required>
          <Input type="date" value={endsOn} onChange={(e) => setEnds(e.target.value)} />
        </Field>
      ) : null}
      <Field id="k-prob" label={t('probationDays')}>
        <Input inputMode="numeric" value={probation} onChange={(e) => setProbation(e.target.value)} />
      </Field>
      <Field id="k-hours" label={t('hoursPerWeek')}>
        <Input inputMode="decimal" value={hours} onChange={(e) => setHours(e.target.value)} />
      </Field>
      {options.elements.map((x) => (
        <Field
          key={x.code}
          id={`k-pay-${x.code}`}
          label={`${name(x.nameEn, x.nameAr)} (${options.currency})`}
        >
          <Input
            inputMode="decimal"
            value={pay[x.code] ?? ''}
            onChange={(e) => setPay({ ...pay, [x.code]: e.target.value })}
          />
        </Field>
      ))}
    </FormDialog>
  );
}

function EndDialog({
  open,
  detail,
  onClose,
}: {
  open: boolean;
  detail: EmployeeDetail;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [last, setLast] = React.useState(detail.today);
  const [kind, setKind] = React.useState<(typeof END_KINDS)[number]>('resignation');
  const [reason, setReason] = React.useState('');
  return (
    <FormDialog
      open={open}
      title={t('endEmployment')}
      confirm={t('endEmployment')}
      pending={pending}
      disabled={last === ''}
      onClose={onClose}
      onConfirm={() =>
        act(
          'endEmployment',
          {
            employeeId: detail.employee.id,
            lastWorkingDay: last,
            endKind: kind,
            reason: reason || undefined,
          },
          t('endDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <p className="text-sm text-ink-muted">{t('endText')}</p>
      <Field id="e-last" label={t('lastWorkingDay')} required>
        <Input type="date" value={last} onChange={(e) => setLast(e.target.value)} />
      </Field>
      <SelectField
        id="e-kind"
        label={t('endKind')}
        value={kind}
        onChange={(v) => setKind(v as typeof kind)}
        blank={false}
        choices={END_KINDS.map((k) => ({ value: k, label: t(endKindKey[k]) }))}
      />
      <Field id="e-reason" label={t('reason')}>
        <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
      </Field>
    </FormDialog>
  );
}
