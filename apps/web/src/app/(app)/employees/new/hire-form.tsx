'use client';
import { Button, EmptyState, Field, Input, PageHeader, WorkCard, useToast } from '@algonova/ui';
import { UserPlus } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { HireForm as Data } from '../../../../lib/people';
import { hrAction } from '../../hr/actions';
import { useLocalName } from '../../fin/ui';
import { SelectField } from '../../fin/form-ui';

/** Hire (employees-and-contracts.md §3.1 steps 1 and 2): the person, the first assignment and the contract, then the card. */
export function HireForm({ data }: { data: Data | null }) {
  const t = useTranslations('people');
  const te = useTranslations('errors');
  const { toast } = useToast();
  const router = useRouter();
  const name = useLocalName();
  const [pending, start] = React.useTransition();
  const [mode, setMode] = React.useState<'existing' | 'new'>('existing');
  const [partyId, setPartyId] = React.useState('');
  const [nameEn, setNameEn] = React.useState('');
  const [nameAr, setNameAr] = React.useState('');
  const [confirmNew, setConfirmNew] = React.useState(false);
  const [askConfirm, setAskConfirm] = React.useState(false);
  const [startOn, setStartOn] = React.useState(data?.today ?? '');
  const [dept, setDept] = React.useState('');
  const [position, setPosition] = React.useState('');
  const [grade, setGrade] = React.useState('');
  const [branch, setBranch] = React.useState('');
  const [manager, setManager] = React.useState('');
  const [kind, setKind] = React.useState<'open_ended' | 'fixed_term'>('open_ended');
  const [endsOn, setEndsOn] = React.useState('');
  const [probation, setProbation] = React.useState('90');
  const [hours, setHours] = React.useState('48');
  const [pay, setPay] = React.useState<Record<string, string>>({});
  if (!data || !data.perms.create) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const { options } = data;
  const withPay = data.perms.salary && data.perms.contractCreate;
  const choices = (xs: { id: string; nameEn: string; nameAr: string }[]) =>
    xs.map((x) => ({ value: x.id, label: name(x.nameEn, x.nameAr) }));
  const basic = pay['basic'] ?? '';
  const ready =
    startOn !== '' &&
    (mode === 'existing' ? partyId !== '' : nameEn.trim() !== '' || nameAr.trim() !== '') &&
    (kind === 'open_ended' || endsOn !== '');

  const fail = (r: { code?: string; message?: string }, title?: string) =>
    toast({ title: title ?? te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' });

  const submit = () =>
    start(async () => {
      let party = partyId;
      if (mode === 'new') {
        const p = await hrAction(
          'createParty',
          {
            kind: 'person',
            nameEn: nameEn.trim() || undefined,
            nameAr: nameAr.trim() || undefined,
            country: 'SA',
            roles: ['employee'],
            confirmNew,
          },
          crypto.randomUUID(),
        );
        if (!p.ok) {
          // A similar name already exists: show it and ask once whether this is really a new person.
          setAskConfirm(true);
          return fail(p);
        }
        party = (p.data as { id: string }).id;
      }
      const e = await hrAction('createEmployee', { partyId: party, startOn }, crypto.randomUUID());
      if (!e.ok) return fail(e);
      const id = (e.data as { id: string }).id;
      // Each further step is its own command; if one is refused the person lands on the draft card to finish there.
      let stopped = false;
      if (dept || position || grade || branch || manager) {
        const a = await hrAction(
          'changeAssignment',
          {
            employeeId: id,
            validFrom: startOn,
            kind: 'hire',
            departmentId: dept || undefined,
            positionId: position || undefined,
            gradeId: grade || undefined,
            branchId: branch || undefined,
            managerEmployeeId: manager || undefined,
          },
          crypto.randomUUID(),
        );
        if (!a.ok) {
          fail(a);
          stopped = true;
        }
      }
      if (!stopped && withPay && basic !== '') {
        const c = await hrAction(
          'createContract',
          {
            employeeId: id,
            kind,
            startedOn: startOn,
            endsOn: kind === 'fixed_term' ? endsOn : undefined,
            probationDays: Number(probation || '0'),
            hoursPerWeek: Number(hours || '48'),
            payLines: options.elements
              .filter((x) => (pay[x.code] ?? '') !== '' && Number(pay[x.code]) > 0)
              .map((x) => ({ elementCode: x.code, amount: pay[x.code] ?? '', currency: options.currency })),
          },
          crypto.randomUUID(),
        );
        if (!c.ok) fail(c);
      }
      toast({ title: t('hireDone'), tone: 'success' });
      router.push(`/employees/${id}`);
    });

  return (
    <div className="flex max-w-3xl flex-col gap-6">
      <PageHeader title={t('hireTitle')} description={t('hireText')} />
      <WorkCard title={t('hirePerson')}>
        <div className="flex flex-col gap-3">
          <div role="radiogroup" aria-label={t('hirePerson')} className="flex flex-wrap gap-4 text-sm">
            {(['existing', 'new'] as const).map((m) => (
              <label key={m} className="flex items-center gap-2">
                <input type="radio" name="mode" checked={mode === m} onChange={() => setMode(m)} />
                {t(m === 'existing' ? 'hireExisting' : 'hireNew')}
              </label>
            ))}
          </div>
          {mode === 'existing' ? (
            <SelectField
              id="party"
              label={t('hirePerson')}
              value={partyId}
              onChange={setPartyId}
              choices={choices(data.parties)}
              required
              hint={data.parties.length === 0 ? t('hireNoParties') : undefined}
            />
          ) : (
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <Field id="name-en" label={t('nameEn')}>
                <Input value={nameEn} onChange={(e) => setNameEn(e.target.value)} />
              </Field>
              <Field id="name-ar" label={t('nameAr')}>
                <Input dir="rtl" value={nameAr} onChange={(e) => setNameAr(e.target.value)} />
              </Field>
              {askConfirm ? (
                <label className="flex items-center gap-2 text-sm sm:col-span-2">
                  <input
                    type="checkbox"
                    checked={confirmNew}
                    onChange={(e) => setConfirmNew(e.target.checked)}
                  />
                  {t('hireConfirmNew')}
                </label>
              ) : null}
            </div>
          )}
          <Field id="start-on" label={t('startOn')} required>
            <Input type="date" value={startOn} onChange={(e) => setStartOn(e.target.value)} />
          </Field>
        </div>
      </WorkCard>

      <WorkCard title={t('hireAssignment')}>
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          <SelectField
            id="dept"
            label={t('department')}
            value={dept}
            onChange={setDept}
            choices={choices(options.departments)}
          />
          <SelectField
            id="pos"
            label={t('position')}
            value={position}
            onChange={setPosition}
            choices={choices(options.positions)}
          />
          <SelectField
            id="grade"
            label={t('grade')}
            value={grade}
            onChange={setGrade}
            choices={choices(options.grades)}
          />
          <SelectField
            id="branch"
            label={t('branch')}
            value={branch}
            onChange={setBranch}
            choices={choices(options.branches)}
          />
          <SelectField
            id="mgr"
            label={t('manager')}
            value={manager}
            onChange={setManager}
            choices={choices(options.managers)}
          />
        </div>
      </WorkCard>

      <WorkCard title={t('hireContract')}>
        {!withPay ? (
          <p className="text-sm text-ink-muted">{t('hireNoPayRight')}</p>
        ) : (
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <SelectField
              id="kind"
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
              <Field id="ends-on" label={t('endsOn')} required>
                <Input type="date" value={endsOn} onChange={(e) => setEndsOn(e.target.value)} />
              </Field>
            ) : null}
            <Field id="probation" label={t('probationDays')}>
              <Input inputMode="numeric" value={probation} onChange={(e) => setProbation(e.target.value)} />
            </Field>
            <Field id="hours" label={t('hoursPerWeek')}>
              <Input inputMode="decimal" value={hours} onChange={(e) => setHours(e.target.value)} />
            </Field>
            {options.elements.map((x) => (
              <Field
                key={x.code}
                id={`pay-${x.code}`}
                label={`${name(x.nameEn, x.nameAr)} (${options.currency})`}
              >
                <Input
                  inputMode="decimal"
                  value={pay[x.code] ?? ''}
                  onChange={(e) => setPay({ ...pay, [x.code]: e.target.value })}
                />
              </Field>
            ))}
          </div>
        )}
      </WorkCard>

      <div className="flex items-center gap-3">
        <Button variant="primary" disabled={pending || !ready} onClick={submit}>
          <UserPlus aria-hidden="true" />
          {t('hireSave')}
        </Button>
        <Button variant="ghost" asChild>
          <Link href="/employees">{t('cancel')}</Link>
        </Button>
      </div>
    </div>
  );
}
