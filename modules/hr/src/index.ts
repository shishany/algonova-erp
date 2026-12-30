import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import { one, rows, today } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';
import { DEFAULT_CLEARANCE_GATE, SEED_TEMPLATES, openCaseTx } from './cases';

export * from './cases';

// People, employees and contracts (employees-and-contracts.md, ADR-0013). Every write is a command: validated with Zod,
// permission-checked, idempotent and audited. Rules that must hold whatever the caller does (no overlapping dated rows,
// no edit of an approved dated row, pay and identity behind their own rights) are in the database.
// Not built in this slice: benefits, dependents, contacts, qualifications, social insurance enrolment, reversal of a
// contract change, bulk change, upload, prints, the reminder jobs and the renewal task and cost, and the workflow
// scenarios (the approving rights stand in for them, as in Finance). See docs/progress/phase-06-part-1.md.

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const money = z.string().regex(/^\d+(\.\d{1,4})?$/);
const currency = z.string().length(3);

export const SERIES = {
  employee: 'hr.employee',
  contract: 'hr.contract',
  change: 'hr.contract_change',
} as const;

/**
 * Back-dating rule (§5 rule 9). Payroll (#89) does not exist yet, so the "open payroll period" is read as the current
 * Riyadh calendar month: a change may take effect in the past only from the first day of this month. Recorded as a
 * decision for the owner; it becomes a payroll lookup when #89 is built.
 */
export const BACKDATE_RULE = 'start_of_current_month' as const;
/** Segregation of duties (§5 rule 17) is delivered as a block, the conservative reading of "warn or block". */
export const SEGREGATION_MODE = 'block' as const;
/** Without a dated `headcount_control` setting the company is in the recommended default (decision 3). */
export const DEFAULT_HEADCOUNT_CONTROL = 'warn' as const;

async function setting(ctx: CommandContext, key: string, on: string): Promise<string | null> {
  const r = await rows<{ value: string }>(
    ctx,
    `select value from hr.setting where company_id=$1 and key=$2 and active and valid_from <= $3
      order by valid_from desc limit 1`,
    [ctx.companyId, key, on],
  );
  return r[0]?.value ?? null;
}

async function checkBackdate(ctx: CommandContext, effectiveOn: string) {
  const r = await one<{ ok: boolean; floor: string }>(
    ctx,
    `select $1::date >= date_trunc('month', core.business_date())::date as ok,
            date_trunc('month', core.business_date())::date::text as floor`,
    [effectiveOn],
  );
  if (!r.ok)
    throw new CommandError(
      'validation',
      `A change may not take effect before ${r.floor} (the start of the open period); beyond it the HR manager and finance decide together`,
    );
}

type EmployeeRow = {
  id: string;
  party_id: string;
  number: string | null;
  status: string;
  user_id: string | null;
  prepared_by: string;
  first_hired_on: string | null;
};
async function employeeOf(ctx: CommandContext, id: string): Promise<EmployeeRow> {
  const r = await rows<EmployeeRow>(
    ctx,
    `select id, party_id, number, status, user_id, prepared_by, first_hired_on::text from hr.employee
      where company_id=$1 and id=$2 and active`,
    [ctx.companyId, id],
  );
  if (!r[0]) throw new CommandError('not_found', 'The employee does not exist or is not visible');
  return r[0];
}

/** Nobody approves their own preparation or a change to their own record (§5 rule 17). */
function segregate(ctx: CommandContext, preparedBy: string | null, employee: EmployeeRow, what: string) {
  if (SEGREGATION_MODE !== 'block') return;
  if (preparedBy && preparedBy === ctx.actor.userId)
    throw new CommandError('forbidden', `The person who prepared ${what} cannot approve it`);
  if (employee.user_id && employee.user_id === ctx.actor.userId)
    throw new CommandError('forbidden', `Nobody approves ${what} on their own record`);
}

// ---------------------------------------------------------------------------------------------------------------
// Settings, grades and positions
export const saveSetting = defineCommand({
  name: 'hr.setting.save',
  permission: 'hr.setting.create',
  schema: z.object({
    key: z.enum([
      'probation_max_days',
      'notice_days_default',
      'notice_days_max',
      'contract_reminder_days',
      'headcount_control',
      'change_backdate_limit',
      'clearance_gate',
      'onboarding_overdue_after_probation',
    ]),
    value: z.string().trim().min(1),
    validFrom: iso,
    sourceRef: z.string().trim().min(1),
  }),
  async handler(ctx, i) {
    if (i.key === 'headcount_control' && !['warn', 'block', 'none'].includes(i.value))
      throw new CommandError('validation', 'Headcount control is warn, block or none');
    if (i.key === 'clearance_gate' && !['block', 'warn'].includes(i.value))
      throw new CommandError('validation', 'The clearance gate is block or warn');
    if (i.key === 'onboarding_overdue_after_probation' && !['true', 'false'].includes(i.value))
      throw new CommandError('validation', 'The overdue rule is true or false');
    const r = await one<{ id: string }>(
      ctx,
      `insert into hr.setting (company_id, key, value, valid_from, source_ref) values ($1,$2,$3,$4,$5)
       on conflict (company_id, key, valid_from) where active
       do update set value = excluded.value, source_ref = excluded.source_ref returning id`,
      [ctx.companyId, i.key, i.value, i.validFrom, i.sourceRef],
    );
    return r;
  },
});

export const saveGrade = defineCommand({
  name: 'hr.grade.save',
  permission: 'hr.grade.create',
  schema: z.object({
    code: z.string().trim().min(1),
    nameEn: z.string().trim().min(1),
    nameAr: z.string().trim().min(1),
    sortOrder: z.number().int().min(1),
    validFrom: iso,
    /** Pay bands per currency; they need the pay right (a band is pay data). */
    bands: z
      .array(
        z.object({
          currency,
          minBasic: money,
          maxBasic: money,
          validFrom: iso,
          sourceRef: z.string().trim().min(1),
        }),
      )
      .default([]),
  }),
  async handler(ctx, i) {
    const g = await one<{ id: string }>(
      ctx,
      `insert into hr.grade (company_id, code, name_en, name_ar, sort_order, valid_from) values ($1,$2,$3,$4,$5,$6)
       on conflict (company_id, code) where active
       do update set name_en = excluded.name_en, name_ar = excluded.name_ar, sort_order = excluded.sort_order
       returning id`,
      [ctx.companyId, i.code, i.nameEn, i.nameAr, i.sortOrder, i.validFrom],
    );
    for (const b of i.bands) {
      const bad = await one<{ bad: boolean }>(ctx, 'select $1::numeric > $2::numeric as bad', [
        b.minBasic,
        b.maxBasic,
      ]);
      if (bad.bad)
        throw new CommandError('validation', 'The minimum of a pay band cannot exceed its maximum');
      await rows(
        ctx,
        `update hr.grade_band set valid_to = ($4::date - 1)
          where company_id=$1 and grade_id=$2 and currency=$3 and active and valid_to is null and valid_from < $4`,
        [ctx.companyId, g.id, b.currency, b.validFrom],
      );
      await rows(
        ctx,
        `insert into hr.grade_band (company_id, grade_id, currency, min_basic, max_basic, valid_from, source_ref)
         values ($1,$2,$3,$4,$5,$6,$7)`,
        [ctx.companyId, g.id, b.currency, b.minBasic, b.maxBasic, b.validFrom, b.sourceRef],
      );
    }
    return g;
  },
});

export const savePosition = defineCommand({
  name: 'hr.position.save',
  permission: 'hr.position.create',
  schema: z.object({
    code: z.string().trim().min(1),
    nameEn: z.string().trim().min(1),
    nameAr: z.string().trim().min(1),
    departmentId: uuid.optional(),
    reportsToId: uuid.optional(),
    gradeFromId: uuid.optional(),
    gradeToId: uuid.optional(),
    validFrom: iso,
    /** Planned headcount from `validFrom`; a different number closes the earlier period the day before. */
    plannedHeadcount: z.number().int().min(0).optional(),
  }),
  async handler(ctx, i) {
    const p = await one<{ id: string }>(
      ctx,
      `insert into hr.position (company_id, code, name_en, name_ar, department_id, reports_to_id, grade_from_id, grade_to_id, valid_from)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9)
       on conflict (company_id, code) where active
       do update set name_en = excluded.name_en, name_ar = excluded.name_ar, department_id = excluded.department_id,
                     reports_to_id = excluded.reports_to_id, grade_from_id = excluded.grade_from_id, grade_to_id = excluded.grade_to_id
       returning id`,
      [
        ctx.companyId,
        i.code,
        i.nameEn,
        i.nameAr,
        i.departmentId ?? null,
        i.reportsToId ?? null,
        i.gradeFromId ?? null,
        i.gradeToId ?? null,
        i.validFrom,
      ],
    );
    if (i.plannedHeadcount !== undefined) {
      const cur = await rows<{ id: string; planned: number; valid_from: string }>(
        ctx,
        `select id, planned, valid_from::text from hr.position_headcount
          where company_id=$1 and position_id=$2 and active and valid_to is null`,
        [ctx.companyId, p.id],
      );
      if (cur[0]?.planned !== i.plannedHeadcount) {
        if (cur[0]) {
          if (cur[0].valid_from >= i.validFrom)
            throw new CommandError('validation', 'A planned headcount already starts on or after that date');
          await rows(
            ctx,
            `update hr.position_headcount set valid_to = ($3::date - 1) where company_id=$1 and id=$2`,
            [ctx.companyId, cur[0].id, i.validFrom],
          );
        }
        await rows(
          ctx,
          'insert into hr.position_headcount (company_id, position_id, planned, valid_from) values ($1,$2,$3,$4)',
          [ctx.companyId, p.id, i.plannedHeadcount, i.validFrom],
        );
      }
    }
    await ctx.emit('hr.position.changed', { positionId: p.id });
    return p;
  },
});

/** A position with an assignment that is still running cannot close (§3.8 rule 3, acceptance 17). */
export const closePosition = defineCommand({
  name: 'hr.position.close',
  permission: 'hr.position.edit',
  schema: z.object({ positionId: uuid, closedOn: iso }),
  async handler(ctx, i) {
    const busy = await rows<{ n: number }>(
      ctx,
      `select count(*)::int as n from hr.assignment a join hr.employee e on e.company_id=a.company_id and e.id=a.employee_id
        where a.company_id=$1 and a.position_id=$2 and a.active and e.status in ('draft','active','on_notice')
          and coalesce(a.valid_to, 'infinity'::date) >= $3::date`,
      [ctx.companyId, i.positionId, i.closedOn],
    );
    if (busy[0]!.n > 0)
      throw new CommandError(
        'validation',
        `The position still has ${busy[0]!.n} assignment(s) from that date`,
      );
    const r = await rows(
      ctx,
      `update hr.position set status='closed', valid_to=$3 where company_id=$1 and id=$2 and active returning id`,
      [ctx.companyId, i.positionId, i.closedOn],
    );
    if (!r[0]) throw new CommandError('not_found', 'The position does not exist or is not visible');
    await ctx.emit('hr.position.changed', { positionId: i.positionId });
    return { id: i.positionId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Employees
export const createEmployee = defineCommand({
  name: 'hr.employee.create',
  permission: 'hr.employee.create',
  schema: z.object({
    partyId: uuid,
    /** The planned first day of employment; the first period starts on it. */
    startOn: iso,
    userId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const p = await rows<{ kind: string }>(
      ctx,
      `select p.kind from masterdata.party p join masterdata.party_role r on r.company_id=p.company_id and r.party_id=p.id
        where p.company_id=$1 and p.id=$2 and p.active and r.role='employee' and r.active and r.status <> 'blocked'`,
      [ctx.companyId, i.partyId],
    );
    if (!p[0]) throw new CommandError('validation', 'The party does not exist or has no employee role');
    if (p[0].kind !== 'person') throw new CommandError('validation', 'An employee is a person party');
    const dup = await rows(ctx, 'select 1 from hr.employee where company_id=$1 and party_id=$2 and active', [
      ctx.companyId,
      i.partyId,
    ]);
    if (dup[0])
      throw new CommandError(
        'validation',
        'This person is already an employee of the company; use rehire if they left',
      );
    const e = await one<{ id: string }>(
      ctx,
      `insert into hr.employee (company_id, party_id, status, user_id, prepared_by) values ($1,$2,'draft',$3,$4) returning id`,
      [ctx.companyId, i.partyId, i.userId ?? null, ctx.actor.userId],
    );
    await rows(
      ctx,
      'insert into hr.employment_period (company_id, employee_id, started_on) values ($1,$2,$3)',
      [ctx.companyId, e.id, i.startOn],
    );
    await ctx.emit('hr.employee.created', { employeeId: e.id });
    return e;
  },
});

interface PositionCheck {
  warnings: string[];
}

/** Headcount against the planned number on the date (§5 rule 6), and the grade against the position's range. */
async function checkPosition(
  ctx: CommandContext,
  p: { employeeId: string; positionId: string; gradeId?: string | null; on: string; reason?: string },
): Promise<PositionCheck> {
  const warnings: string[] = [];
  const pos = await rows<{ planned: number | null; fo: number | null; to: number | null; status: string }>(
    ctx,
    `select (select h.planned from hr.position_headcount h where h.company_id=po.company_id and h.position_id=po.id and h.active
              and $3::date between h.valid_from and coalesce(h.valid_to,'infinity'::date)) as planned,
            gf.sort_order as fo, gt.sort_order as "to", po.status
       from hr.position po
       left join hr.grade gf on gf.company_id=po.company_id and gf.id=po.grade_from_id
       left join hr.grade gt on gt.company_id=po.company_id and gt.id=po.grade_to_id
      where po.company_id=$1 and po.id=$2 and po.active`,
    [ctx.companyId, p.positionId, p.on],
  );
  if (!pos[0]) throw new CommandError('validation', 'The position does not exist');
  if (pos[0].status === 'closed') throw new CommandError('validation', 'The position is closed');
  if (p.gradeId && (pos[0].fo !== null || pos[0].to !== null)) {
    const g = await one<{ o: number }>(
      ctx,
      'select sort_order as o from hr.grade where company_id=$1 and id=$2',
      [ctx.companyId, p.gradeId],
    );
    if ((pos[0].fo !== null && g.o < pos[0].fo) || (pos[0].to !== null && g.o > pos[0].to))
      throw new CommandError('validation', 'The grade is outside the position’s allowed grade range');
  }
  if (pos[0].planned !== null) {
    const occ = await one<{ n: number }>(
      ctx,
      `select count(distinct a.employee_id)::int as n from hr.assignment a join hr.employee e on e.company_id=a.company_id and e.id=a.employee_id
        where a.company_id=$1 and a.position_id=$2 and a.active and a.employee_id <> $4 and e.status in ('active','on_notice')
          and $3::date between a.valid_from and coalesce(a.valid_to,'infinity'::date)`,
      [ctx.companyId, p.positionId, p.on, p.employeeId],
    );
    if (occ.n + 1 > pos[0].planned) {
      const mode = (await setting(ctx, 'headcount_control', p.on)) ?? DEFAULT_HEADCOUNT_CONTROL;
      const msg = `The position has ${occ.n} of ${pos[0].planned} planned places filled`;
      if (mode === 'block')
        throw new CommandError('validation', `${msg}; the company blocks assignments over the plan`);
      if (mode === 'warn') {
        if (!p.reason || p.reason.trim().length < 3)
          throw new CommandError('validation', `${msg}; a reason is needed to go over the plan`);
        warnings.push(`${msg}; over plan with a recorded reason`);
      }
    }
  }
  return { warnings };
}

const assignmentFields = {
  departmentId: uuid.optional(),
  positionId: uuid.optional(),
  managerEmployeeId: uuid.optional(),
  branchId: uuid.optional(),
  gradeId: uuid.optional(),
  workCalendarId: uuid.optional(),
};

/**
 * Writes a new dated assignment and closes the one running the day before (§3.2). Fields not named carry over from
 * the running assignment, so a manager change does not lose the department.
 */
async function writeAssignment(
  ctx: CommandContext,
  p: {
    employeeId: string;
    validFrom: string;
    kind: string;
    reason?: string;
    changeId?: string;
    fields: Partial<Record<keyof typeof assignmentFields, string | undefined>>;
    headcountReason?: string;
    draft: boolean;
  },
) {
  const cur = await rows<{
    id: string;
    valid_from: string;
    department_id: string | null;
    position_id: string | null;
    manager_employee_id: string | null;
    branch_id: string | null;
    grade_id: string | null;
    work_calendar_id: string | null;
  }>(
    ctx,
    `select id, valid_from::text, department_id, position_id, manager_employee_id, branch_id, grade_id, work_calendar_id
       from hr.assignment where company_id=$1 and employee_id=$2 and active
        and coalesce(valid_to,'infinity'::date) >= $3::date order by valid_from desc`,
    [ctx.companyId, p.employeeId, p.validFrom],
  );
  let base = cur.find((c) => c.valid_from <= p.validFrom) ?? null;
  if (p.draft) {
    // A draft is still being prepared: a wrong first assignment is replaced, never edited (the row is deactivated).
    for (const c of cur.filter((c) => c.valid_from >= p.validFrom))
      await rows(ctx, 'update hr.assignment set active=false where company_id=$1 and id=$2', [
        ctx.companyId,
        c.id,
      ]);
    if (base && base.valid_from === p.validFrom) {
      await rows(ctx, 'update hr.assignment set active=false where company_id=$1 and id=$2', [
        ctx.companyId,
        base.id,
      ]);
      base = null;
    }
  } else if (cur.some((c) => c.valid_from >= p.validFrom))
    throw new CommandError('validation', 'A later or same-day assignment exists; enter the change after it');
  const f = p.fields;
  const next = {
    department: f.departmentId ?? base?.department_id ?? null,
    position: f.positionId ?? base?.position_id ?? null,
    manager: f.managerEmployeeId ?? base?.manager_employee_id ?? null,
    branch: f.branchId ?? base?.branch_id ?? null,
    grade: f.gradeId ?? base?.grade_id ?? null,
    calendar: f.workCalendarId ?? base?.work_calendar_id ?? null,
  };
  let warnings: string[] = [];
  if (next.position) {
    const r = await checkPosition(ctx, {
      employeeId: p.employeeId,
      positionId: next.position,
      gradeId: next.grade,
      on: p.validFrom,
      reason: p.headcountReason,
    });
    warnings = r.warnings;
  }
  if (base && !p.draft)
    await rows(ctx, `update hr.assignment set valid_to = ($3::date - 1) where company_id=$1 and id=$2`, [
      ctx.companyId,
      base.id,
      p.validFrom,
    ]);
  const a = await one<{ id: string }>(
    ctx,
    `insert into hr.assignment (company_id, employee_id, department_id, position_id, manager_employee_id, branch_id,
                                grade_id, work_calendar_id, kind, valid_from, change_id, reason)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) returning id`,
    [
      ctx.companyId,
      p.employeeId,
      next.department,
      next.position,
      next.manager,
      next.branch,
      next.grade,
      next.calendar,
      p.kind,
      p.validFrom,
      p.changeId ?? null,
      p.reason ?? null,
    ],
  );
  return { id: a.id, warnings };
}

export const changeAssignment = defineCommand({
  name: 'hr.assignment.change',
  permission: 'hr.assignment.create',
  schema: z.object({
    employeeId: uuid,
    validFrom: iso,
    kind: z.enum(['hire', 'transfer', 'manager_change', 'location_change', 'secondment']),
    reason: z.string().optional(),
    /** Needed when the position is already at its planned headcount and the company only warns. */
    headcountReason: z.string().optional(),
    ...assignmentFields,
  }),
  async handler(ctx, i) {
    const e = await employeeOf(ctx, i.employeeId);
    if (e.status === 'left' || e.status === 'cancelled')
      throw new CommandError('validation', 'The employment has ended; rehire the employee first');
    // A promotion or a transfer that changes pay goes through a contract change, so pay and assignment change together.
    if (e.status !== 'draft') await checkBackdate(ctx, i.validFrom);
    const { employeeId: _e, validFrom, kind, reason, headcountReason, ...fields } = i;
    void _e;
    const a = await writeAssignment(ctx, {
      employeeId: i.employeeId,
      validFrom,
      kind,
      reason,
      fields,
      headcountReason,
      draft: e.status === 'draft',
    });
    await ctx.emit('hr.assignment.changed', { employeeId: i.employeeId, effectiveOn: i.validFrom });
    return a;
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Contracts
const payLineInput = z.object({ elementCode: z.string().trim().min(1), amount: money, currency });

async function elementId(ctx: CommandContext, code: string) {
  const r = await rows<{ id: string; is_basic: boolean }>(
    ctx,
    'select id, is_basic from hr.pay_element_type where company_id=$1 and code=$2 and active',
    [ctx.companyId, code],
  );
  if (!r[0]) throw new CommandError('validation', `Unknown pay element ${code}`);
  return r[0];
}

export const createContract = defineCommand({
  name: 'hr.contract.create',
  permission: 'hr.contract.create',
  schema: z.object({
    employeeId: uuid,
    kind: z.enum(['fixed_term', 'open_ended']),
    startedOn: iso,
    endsOn: iso.optional(),
    probationDays: z.number().int().min(0).default(0),
    noticeDays: z.number().int().min(0).optional(),
    hoursPerWeek: z.number().min(1).max(168),
    labourPlatformRef: z.string().optional(),
    payLines: z.array(payLineInput).min(1),
  }),
  async handler(ctx, i) {
    const e = await employeeOf(ctx, i.employeeId);
    if (e.status !== 'draft')
      throw new CommandError(
        'validation',
        'A contract is prepared for a draft employee; use a contract change after',
      );
    if ((i.kind === 'fixed_term') !== (i.endsOn !== undefined))
      throw new CommandError(
        'validation',
        'A fixed-term contract has an end date and an open-ended one has none',
      );
    const maxProb = Number((await setting(ctx, 'probation_max_days', i.startedOn)) ?? '0');
    if (maxProb && i.probationDays > maxProb)
      throw new CommandError('validation', `Probation is at most ${maxProb} days (dated setting)`);
    const notice = i.noticeDays ?? Number((await setting(ctx, 'notice_days_default', i.startedOn)) ?? '0');
    const noticeMax = Number((await setting(ctx, 'notice_days_max', i.startedOn)) ?? '0');
    if (noticeMax && notice > noticeMax)
      throw new CommandError('validation', `Notice is at most ${noticeMax} days (dated setting)`);
    const period = await rows<{ id: string }>(
      ctx,
      `select id from hr.employment_period where company_id=$1 and employee_id=$2 and active and ended_on is null`,
      [ctx.companyId, i.employeeId],
    );
    if (!period[0]) throw new CommandError('validation', 'The employee has no open employment period');
    const live = await rows(
      ctx,
      `select 1 from hr.contract where company_id=$1 and period_id=$2 and active and status in ('draft','pending_approval','active')`,
      [ctx.companyId, period[0].id],
    );
    if (live[0]) throw new CommandError('validation', 'The employment period already has a contract');
    const c = await one<{ id: string }>(
      ctx,
      `insert into hr.contract (company_id, employee_id, period_id, status, started_on, ended_on, prepared_by)
       values ($1,$2,$3,'pending_approval',$4,$5,$6) returning id`,
      [ctx.companyId, i.employeeId, period[0].id, i.startedOn, i.endsOn ?? null, ctx.actor.userId],
    );
    const prob = i.probationDays
      ? (
          await one<{ d: string }>(ctx, `select ($1::date + $2::int - 1)::text as d`, [
            i.startedOn,
            i.probationDays,
          ])
        ).d
      : null;
    await rows(
      ctx,
      `insert into hr.contract_term (company_id, contract_id, employee_id, kind, valid_from, ends_on, probation_days,
                                     probation_ends_on, notice_days, hours_per_week, labour_platform_ref)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)`,
      [
        ctx.companyId,
        c.id,
        i.employeeId,
        i.kind,
        i.startedOn,
        i.endsOn ?? null,
        i.probationDays,
        prob,
        notice,
        i.hoursPerWeek,
        i.labourPlatformRef ?? null,
      ],
    );
    for (const l of i.payLines) {
      const el = await elementId(ctx, l.elementCode);
      await rows(
        ctx,
        `insert into hr.pay_line (company_id, contract_id, employee_id, element_type_id, amount, currency, valid_from)
         values ($1,$2,$3,$4,$5,$6,$7)`,
        [ctx.companyId, c.id, i.employeeId, el.id, l.amount, l.currency, i.startedOn],
      );
    }
    return { id: c.id, probationEndsOn: prob };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Documents
export const addDocument = defineCommand({
  name: 'hr.document.add',
  permission: 'hr.document.create',
  schema: z.object({
    employeeId: uuid,
    typeCode: z.string().trim().min(1),
    /** Sensitive and fill-once; stored apart behind the identity right. */
    number: z.string().trim().min(1),
    issuingCountry: z.string().length(2).optional(),
    issuedOn: iso.optional(),
    expiresOn: iso.optional(),
    cost: money.optional(),
    costCurrency: currency.optional(),
    paidBy: z.enum(['company', 'employee']).optional(),
    professionOnPermit: z.string().optional(),
    /** A changed number (a new passport) is a new document that replaces the old one (§3.5 rule 5). */
    replacesDocumentId: uuid.optional(),
  }),
  async handler(ctx, i) {
    await employeeOf(ctx, i.employeeId);
    const t = await rows<{ id: string; expires: boolean }>(
      ctx,
      `select id, expires from hr.document_type where company_id=$1 and code=$2 and active
          and coalesce(valid_to,'infinity'::date) >= core.business_date()`,
      [ctx.companyId, i.typeCode],
    );
    if (!t[0]) throw new CommandError('validation', `Unknown or ended document type ${i.typeCode}`);
    if (t[0].expires && !i.expiresOn)
      throw new CommandError('validation', 'This document type expires; enter the expiry date');
    const d = await one<{ id: string }>(
      ctx,
      `insert into hr.employee_document (company_id, employee_id, type_id, issuing_country, profession_on_permit, replaces_id)
       values ($1,$2,$3,$4,$5,$6) returning id`,
      [
        ctx.companyId,
        i.employeeId,
        t[0].id,
        i.issuingCountry ?? null,
        i.professionOnPermit ?? null,
        i.replacesDocumentId ?? null,
      ],
    );
    if (i.replacesDocumentId) {
      await rows(ctx, `update hr.employee_document set status='closed' where company_id=$1 and id=$2`, [
        ctx.companyId,
        i.replacesDocumentId,
      ]);
      await rows(
        ctx,
        `update hr.document_term set state='ended' where company_id=$1 and document_id=$2 and state='current'`,
        [ctx.companyId, i.replacesDocumentId],
      );
      // The replaced document's number is released so the new one may repeat a digit sequence of the old.
      await rows(ctx, `update hr.document_number set active=false where company_id=$1 and document_id=$2`, [
        ctx.companyId,
        i.replacesDocumentId,
      ]);
    }
    try {
      await rows(
        ctx,
        'insert into hr.document_number (company_id, document_id, employee_id, number) values ($1,$2,$3,$4)',
        [ctx.companyId, d.id, i.employeeId, i.number],
      );
    } catch (err) {
      if ((err as { code?: string }).code === '23505')
        throw new CommandError(
          'validation',
          'This identity number is already held by an active document of the company',
        );
      throw err;
    }
    await rows(
      ctx,
      `insert into hr.document_term (company_id, document_id, employee_id, issued_on, expires_on, cost, currency, paid_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8)`,
      [
        ctx.companyId,
        d.id,
        i.employeeId,
        i.issuedOn ?? null,
        i.expiresOn ?? null,
        i.cost ?? null,
        i.costCurrency ?? null,
        i.paidBy ?? null,
      ],
    );
    return d;
  },
});

/** A renewal adds a new term and supersedes the old one; it never edits it (§3.5 rule 5). */
export const renewDocument = defineCommand({
  name: 'hr.document.renew',
  permission: 'hr.document.edit',
  schema: z.object({
    documentId: uuid,
    issuedOn: iso.optional(),
    expiresOn: iso,
    cost: money.optional(),
    costCurrency: currency.optional(),
    paidBy: z.enum(['company', 'employee']).optional(),
  }),
  async handler(ctx, i) {
    const d = await rows<{ employee_id: string; status: string }>(
      ctx,
      'select employee_id, status from hr.employee_document where company_id=$1 and id=$2 and active',
      [ctx.companyId, i.documentId],
    );
    if (!d[0]) throw new CommandError('not_found', 'The document does not exist or is not visible');
    if (d[0].status === 'closed') throw new CommandError('validation', 'The document is closed');
    const old = await rows<{ expires_on: string | null }>(
      ctx,
      `select expires_on::text from hr.document_term where company_id=$1 and document_id=$2 and state='current' and active`,
      [ctx.companyId, i.documentId],
    );
    if (old[0]?.expires_on && i.expiresOn <= old[0].expires_on)
      throw new CommandError('validation', 'The new expiry date must be after the current one');
    await rows(
      ctx,
      `update hr.document_term set state='superseded' where company_id=$1 and document_id=$2 and state='current'`,
      [ctx.companyId, i.documentId],
    );
    const t = await one<{ id: string }>(
      ctx,
      `insert into hr.document_term (company_id, document_id, employee_id, issued_on, expires_on, cost, currency, paid_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.documentId,
        d[0].employee_id,
        i.issuedOn ?? null,
        i.expiresOn,
        i.cost ?? null,
        i.costCurrency ?? null,
        i.paidBy ?? null,
      ],
    );
    await rows(ctx, `update hr.employee_document set status='active' where company_id=$1 and id=$2`, [
      ctx.companyId,
      i.documentId,
    ]);
    await ctx.emit('hr.document.renewed', { documentId: i.documentId, employeeId: d[0].employee_id });
    return t;
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Activation
export const activateEmployee = defineCommand({
  name: 'hr.employee.activate',
  permission: 'hr.employee.approve',
  schema: z.object({
    employeeId: uuid,
    /** Why the position goes over its planned headcount (needed only when the company warns). */
    headcountReason: z.string().optional(),
    /** Why the basic pay is outside the grade's band. */
    bandReason: z.string().optional(),
    /** Used when the party has no confirmed bank account: the first payment is by another method. */
    bankNote: z.string().optional(),
  }),
  async handler(ctx, i) {
    const e = await employeeOf(ctx, i.employeeId);
    if (e.status !== 'draft') throw new CommandError('validation', 'Only a draft employee can be activated');
    const c = await rows<{ id: string; started_on: string; prepared_by: string; number: string | null }>(
      ctx,
      `select id, started_on::text, prepared_by, number from hr.contract
        where company_id=$1 and employee_id=$2 and active and status='pending_approval'`,
      [ctx.companyId, i.employeeId],
    );
    const problems: string[] = [];
    const warnings: string[] = [];
    if (!c[0]) throw new CommandError('validation', 'The employee has no contract waiting for approval');
    segregate(ctx, e.prepared_by, e, 'this hire');
    segregate(ctx, c[0].prepared_by, e, 'this contract');
    const start = c[0].started_on;

    const a = await rows<{ id: string; position_id: string | null; grade_id: string | null }>(
      ctx,
      `select id, position_id, grade_id from hr.assignment where company_id=$1 and employee_id=$2 and active
          and $3::date between valid_from and coalesce(valid_to,'infinity'::date)`,
      [ctx.companyId, i.employeeId, start],
    );
    if (!a[0]) problems.push('There is no assignment on the contract start date');

    const id = await rows(
      ctx,
      `select 1 from hr.employee_document d join hr.document_type t on t.company_id=d.company_id and t.id=d.type_id
         left join hr.document_term m on m.company_id=d.company_id and m.document_id=d.id and m.state='current' and m.active
        where d.company_id=$1 and d.employee_id=$2 and d.active and d.status <> 'closed' and t.identity_kind='primary_id'
          and (m.expires_on is null or m.expires_on >= $3::date)`,
      [ctx.companyId, i.employeeId, start],
    );
    if (!id[0]) problems.push('There is no valid identity document of the primary kind');

    const basic = await rows<{ amount: string; currency: string }>(
      ctx,
      `select p.amount::text, p.currency::text from hr.pay_line p join hr.pay_element_type t on t.company_id=p.company_id and t.id=p.element_type_id
        where p.company_id=$1 and p.contract_id=$2 and p.active and t.is_basic and $3::date between p.valid_from and coalesce(p.valid_to,'infinity'::date)`,
      [ctx.companyId, c[0].id, start],
    );
    if (!basic[0]) problems.push('The contract has no basic pay line');

    const bank = await rows(
      ctx,
      `select 1 from masterdata.party_bank_account where company_id=$1 and party_id=$2 and state='confirmed' and active`,
      [ctx.companyId, e.party_id],
    );
    if (!bank[0] && !(i.bankNote && i.bankNote.trim().length >= 3))
      problems.push(
        'The person has no confirmed bank account; confirm one or record that the first payment is by another method',
      );

    if (a[0]?.position_id) {
      try {
        const r = await checkPosition(ctx, {
          employeeId: i.employeeId,
          positionId: a[0].position_id,
          gradeId: a[0].grade_id,
          on: start,
          reason: i.headcountReason,
        });
        warnings.push(...r.warnings);
      } catch (err) {
        if (err instanceof CommandError) problems.push(err.message);
        else throw err;
      }
    }
    if (a[0]?.grade_id && basic[0]) {
      const band = await rows<{ min_basic: string; max_basic: string; out: boolean }>(
        ctx,
        `select min_basic::text, max_basic::text, ($4::numeric < min_basic or $4::numeric > max_basic) as out from hr.grade_band
          where company_id=$1 and grade_id=$2 and currency=$5 and active and $3::date between valid_from and coalesce(valid_to,'infinity'::date)`,
        [ctx.companyId, a[0].grade_id, start, basic[0].amount, basic[0].currency],
      );
      if (!band[0]) warnings.push('No pay band is set for the grade; the band check was skipped');
      else if (band[0].out) {
        if (!i.bandReason || i.bandReason.trim().length < 3)
          problems.push(
            `The basic pay is outside the grade band (${band[0].min_basic} to ${band[0].max_basic}); a reason is needed`,
          );
        else warnings.push('Basic pay outside the grade band, approved with a reason');
      }
    }
    if (problems.length) throw new CommandError('validation', problems.join('; '), { problems });

    const date = await today(ctx);
    const number =
      e.number ??
      (
        await issueNumber(ctx, {
          series: SERIES.employee,
          documentType: SERIES.employee,
          documentId: e.id,
          docDate: date,
        })
      ).number;
    const contractNo = (
      await issueNumber(ctx, {
        series: SERIES.contract,
        documentType: SERIES.contract,
        documentId: c[0].id,
        docDate: start,
      })
    ).number;
    await rows(
      ctx,
      `update hr.employee set status='active', number=$3, first_hired_on=coalesce(first_hired_on,$4), activated_by=$5, activated_at=now()
        where company_id=$1 and id=$2`,
      [ctx.companyId, e.id, number, start, ctx.actor.userId],
    );
    await rows(
      ctx,
      `update hr.contract set status='active', number=$3, approved_by=$4, approved_at=now() where company_id=$1 and id=$2`,
      [ctx.companyId, c[0].id, contractNo, ctx.actor.userId],
    );
    const pkg = await rows<{ currency: string; total: string }>(
      ctx,
      `select currency::text, sum(amount)::text as total from hr.pay_line where company_id=$1 and contract_id=$2 and active
          and $3::date between valid_from and coalesce(valid_to,'infinity'::date) group by currency order by currency`,
      [ctx.companyId, c[0].id, start],
    );
    await ctx.emit('hr.employee.activated', { employeeId: e.id, number });
    await ctx.emit('hr.contract.activated', { contractId: c[0].id, employeeId: e.id, number: contractNo });
    // The onboarding case opens at activation, before the start date (decision 6), from the template valid then.
    const onboarding = await openCaseTx(ctx, {
      employeeId: e.id,
      direction: 'onboarding',
      anchorDate: start,
    });
    return {
      employeeId: e.id,
      number,
      contractNumber: contractNo,
      package: pkg,
      warnings,
      caseId: onboarding.caseId,
    };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Contract changes
export const requestContractChange = defineCommand({
  name: 'hr.contract_change.create',
  permission: 'hr.contract.edit',
  schema: z.object({
    contractId: uuid,
    kind: z.enum([
      'increment',
      'promotion',
      'transfer',
      'renewal',
      'terms_change',
      'conversion',
      'pay_structure_change',
    ]),
    effectiveOn: iso,
    reason: z.string().trim().min(3),
    /** Pay lines that change from the date (lines not named stay as they are). */
    payLines: z.array(payLineInput).optional(),
    assignment: z.object({ ...assignmentFields, headcountReason: z.string().optional() }).optional(),
    /** New end date of a renewal. */
    endsOn: iso.optional(),
    probationDays: z.number().int().min(0).optional(),
    noticeDays: z.number().int().min(0).optional(),
    hoursPerWeek: z.number().min(1).max(168).optional(),
    /** Why a new basic pay is outside the grade band (an extra reason the approver sees). */
    bandReason: z.string().optional(),
  }),
  async handler(ctx, i) {
    const c = await rows<{ id: string; employee_id: string; started_on: string; status: string }>(
      ctx,
      'select id, employee_id, started_on::text, status from hr.contract where company_id=$1 and id=$2 and active',
      [ctx.companyId, i.contractId],
    );
    if (!c[0]) throw new CommandError('not_found', 'The contract does not exist or is not visible');
    if (c[0].status !== 'active') throw new CommandError('validation', 'Only an active contract can change');
    if (i.effectiveOn < c[0].started_on)
      throw new CommandError('validation', 'A change cannot take effect before the contract starts');
    await checkBackdate(ctx, i.effectiveOn);
    const needs: Record<string, boolean> = {
      increment: !!i.payLines?.length,
      pay_structure_change: !!i.payLines?.length,
      promotion: !!i.assignment?.gradeId || !!i.assignment?.positionId,
      transfer: !!i.assignment,
      renewal: !!i.endsOn,
      terms_change:
        i.probationDays !== undefined || i.noticeDays !== undefined || i.hoursPerWeek !== undefined,
      conversion: true,
    };
    if (!needs[i.kind])
      throw new CommandError('validation', `A ${i.kind.replace('_', ' ')} needs its new values`);
    if (i.payLines) for (const l of i.payLines) await elementId(ctx, l.elementCode);
    const number = (
      await issueNumber(ctx, {
        series: SERIES.change,
        documentType: SERIES.change,
        documentId: null,
        docDate: await today(ctx),
      })
    ).number;
    const { contractId, kind, effectiveOn, reason, ...payload } = i;
    const r = await one<{ id: string }>(
      ctx,
      `insert into hr.contract_change (company_id, contract_id, employee_id, number, kind, effective_on, reason, payload, requested_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning id`,
      [
        ctx.companyId,
        contractId,
        c[0].employee_id,
        number,
        kind,
        effectiveOn,
        reason,
        JSON.stringify(payload),
        ctx.actor.userId,
      ],
    );
    return { id: r.id, number };
  },
});

type ChangePayload = {
  payLines?: z.infer<typeof payLineInput>[];
  assignment?: z.infer<z.ZodObject<typeof assignmentFields>> & { headcountReason?: string };
  endsOn?: string;
  probationDays?: number;
  noticeDays?: number;
  hoursPerWeek?: number;
  bandReason?: string;
};

export const approveContractChange = defineCommand({
  name: 'hr.contract_change.approve',
  permission: 'hr.contract.approve',
  schema: z.object({ changeId: uuid, note: z.string().optional() }),
  async handler(ctx, i) {
    const ch = await rows<{
      id: string;
      contract_id: string;
      employee_id: string;
      kind: string;
      effective_on: string;
      status: string;
      payload: ChangePayload;
      requested_by: string;
    }>(
      ctx,
      `select id, contract_id, employee_id, kind, effective_on::text, status, payload, requested_by
         from hr.contract_change where company_id=$1 and id=$2 and active`,
      [ctx.companyId, i.changeId],
    );
    if (!ch[0]) throw new CommandError('not_found', 'The change does not exist or is not visible');
    const c = ch[0];
    if (c.status !== 'pending_approval')
      throw new CommandError('validation', 'The change is already decided');
    const e = await employeeOf(ctx, c.employee_id);
    segregate(ctx, c.requested_by, e, 'this change');
    const p = c.payload;
    const on = c.effective_on;
    const events: string[] = [];

    if (p.payLines?.length) {
      for (const l of p.payLines) {
        const el = await elementId(ctx, l.elementCode);
        const later = await rows(
          ctx,
          `select 1 from hr.pay_line where company_id=$1 and contract_id=$2 and element_type_id=$3 and currency=$4 and active and valid_from >= $5::date`,
          [ctx.companyId, c.contract_id, el.id, l.currency, on],
        );
        if (later[0])
          throw new CommandError(
            'validation',
            `A pay line for ${l.elementCode} already starts on or after ${on}`,
          );
        await rows(
          ctx,
          `update hr.pay_line set valid_to = ($5::date - 1) where company_id=$1 and contract_id=$2 and element_type_id=$3 and currency=$4
              and active and valid_to is null`,
          [ctx.companyId, c.contract_id, el.id, l.currency, on],
        );
        await rows(
          ctx,
          `insert into hr.pay_line (company_id, contract_id, employee_id, element_type_id, amount, currency, valid_from, change_id)
           values ($1,$2,$3,$4,$5,$6,$7,$8)`,
          [ctx.companyId, c.contract_id, c.employee_id, el.id, l.amount, l.currency, on, c.id],
        );
        if (el.is_basic) {
          const ass = await rows<{ grade_id: string | null }>(
            ctx,
            `select grade_id from hr.assignment where company_id=$1 and employee_id=$2 and active
                and $3::date between valid_from and coalesce(valid_to,'infinity'::date)`,
            [ctx.companyId, c.employee_id, on],
          );
          const gradeId = p.assignment?.gradeId ?? ass[0]?.grade_id;
          if (gradeId) {
            const band = await rows<{ out: boolean }>(
              ctx,
              `select ($4::numeric < min_basic or $4::numeric > max_basic) as out from hr.grade_band
                where company_id=$1 and grade_id=$2 and currency=$5 and active and $3::date between valid_from and coalesce(valid_to,'infinity'::date)`,
              [ctx.companyId, gradeId, on, l.amount, l.currency],
            );
            if (band[0]?.out && !(p.bandReason && p.bandReason.trim().length >= 3))
              throw new CommandError(
                'validation',
                'The new basic pay is outside the grade band; the request needs a band reason',
              );
          }
        }
      }
      events.push('hr.pay.changed');
    }
    if (p.assignment) {
      const { headcountReason, ...fields } = p.assignment;
      await writeAssignment(ctx, {
        employeeId: c.employee_id,
        validFrom: on,
        kind: c.kind === 'promotion' ? 'promotion' : 'transfer',
        changeId: c.id,
        fields,
        headcountReason,
        draft: false,
      });
      events.push('hr.assignment.changed');
    }
    if (c.kind === 'renewal' || c.kind === 'conversion' || c.kind === 'terms_change') {
      const t = await one<{
        id: string;
        valid_from: string;
        kind: string;
        ends_on: string | null;
        probation_days: number;
        notice_days: number;
        hours_per_week: string;
        labour_platform_ref: string | null;
        started_on: string;
      }>(
        ctx,
        `select t.id, t.valid_from::text, t.kind, t.ends_on::text, t.probation_days, t.notice_days, t.hours_per_week::text, t.labour_platform_ref,
                k.started_on::text
           from hr.contract_term t join hr.contract k on k.company_id=t.company_id and k.id=t.contract_id
          where t.company_id=$1 and t.contract_id=$2 and t.active and t.valid_to is null`,
        [ctx.companyId, c.contract_id],
      );
      if (t.valid_from >= on)
        throw new CommandError('validation', 'A later term already exists; enter the change after it');
      let kind = t.kind;
      let endsOn = t.ends_on;
      if (c.kind === 'renewal') {
        if (t.kind !== 'fixed_term')
          throw new CommandError('validation', 'Only a fixed-term contract is renewed');
        if (!p.endsOn || p.endsOn <= (t.ends_on ?? ''))
          throw new CommandError('validation', 'The renewal needs a later end date');
        endsOn = p.endsOn;
      }
      if (c.kind === 'conversion') {
        kind = 'open_ended';
        endsOn = null;
      }
      const prob = p.probationDays ?? t.probation_days;
      const probEnds = prob
        ? (await one<{ d: string }>(ctx, `select ($1::date + $2::int - 1)::text as d`, [t.started_on, prob]))
            .d
        : null;
      const maxProb = Number((await setting(ctx, 'probation_max_days', on)) ?? '0');
      if (maxProb && prob > maxProb)
        throw new CommandError('validation', `Probation is at most ${maxProb} days (dated setting)`);
      await rows(ctx, `update hr.contract_term set valid_to = ($3::date - 1) where company_id=$1 and id=$2`, [
        ctx.companyId,
        t.id,
        on,
      ]);
      await rows(
        ctx,
        `insert into hr.contract_term (company_id, contract_id, employee_id, kind, valid_from, ends_on, probation_days, probation_ends_on,
                                       notice_days, hours_per_week, labour_platform_ref, change_id)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
        [
          ctx.companyId,
          c.contract_id,
          c.employee_id,
          kind,
          on,
          endsOn,
          prob,
          probEnds,
          p.noticeDays ?? t.notice_days,
          p.hoursPerWeek ?? t.hours_per_week,
          t.labour_platform_ref,
          c.id,
        ],
      );
      await rows(ctx, `update hr.contract set ended_on=$3 where company_id=$1 and id=$2`, [
        ctx.companyId,
        c.contract_id,
        endsOn,
      ]);
      events.push('hr.contract.changed');
    }
    await rows(
      ctx,
      `update hr.contract_change set status='approved', decided_by=$3, decided_at=now(), decision_note=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, c.id, ctx.actor.userId, i.note ?? null],
    );
    for (const ev of new Set(events))
      await ctx.emit(ev, {
        employeeId: c.employee_id,
        contractId: c.contract_id,
        effectiveOn: on,
        changeId: c.id,
      });
    return { id: c.id, effectiveOn: on };
  },
});

export const rejectContractChange = defineCommand({
  name: 'hr.contract_change.reject',
  permission: 'hr.contract.approve',
  schema: z.object({ changeId: uuid, note: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const r = await rows(
      ctx,
      `update hr.contract_change set status='rejected', decided_by=$3, decided_at=now(), decision_note=$4
        where company_id=$1 and id=$2 and active and status='pending_approval' returning id`,
      [ctx.companyId, i.changeId, ctx.actor.userId, i.note],
    );
    if (!r[0]) throw new CommandError('validation', 'The change does not exist or is already decided');
    return { id: i.changeId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Ending employment and rehire
export const endEmployment = defineCommand({
  name: 'hr.employee.end_employment',
  permission: 'hr.employee.deactivate',
  schema: z.object({
    employeeId: uuid,
    lastWorkingDay: iso,
    endKind: z.enum(['resignation', 'termination', 'contract_end', 'retirement', 'death', 'other']),
    reason: z.string().optional(),
  }),
  async handler(ctx, i) {
    const e = await employeeOf(ctx, i.employeeId);
    if (e.status === 'left') return { id: e.id, status: 'left', unchanged: true };
    if (e.status !== 'active' && e.status !== 'on_notice')
      throw new CommandError('validation', 'Only an active employee can be ended');
    const last = i.lastWorkingDay;
    const now = await today(ctx);
    if (last > now) {
      await rows(ctx, `update hr.employee set status='on_notice' where company_id=$1 and id=$2`, [
        ctx.companyId,
        e.id,
      ]);
      await rows(
        ctx,
        `update hr.employment_period set last_working_day=$3, end_reason=$4 where company_id=$1 and employee_id=$2 and active and ended_on is null`,
        [ctx.companyId, e.id, last, i.reason ?? null],
      );
      if (e.status !== 'on_notice')
        await ctx.emit('hr.employee.on_notice', { employeeId: e.id, lastWorkingDay: last });
      // The offboarding case opens with the notice, anchored on the last working day (§3.2 step 1).
      const off = await openCaseTx(ctx, {
        employeeId: e.id,
        direction: 'offboarding',
        anchorDate: last,
        leavingKind: i.endKind,
      });
      return { id: e.id, status: 'on_notice', unchanged: false, caseId: off.caseId };
    }
    // The last working day has come: close the assignment, the contract, the open pay lines and the period (§3.6).
    for (const t of ['assignment', 'contract_term', 'pay_line'])
      await rows(
        ctx,
        `update hr.${t} set valid_to=$3 where company_id=$1 and employee_id=$2 and active and coalesce(valid_to,'infinity'::date) > $3::date`,
        [ctx.companyId, e.id, last],
      );
    await rows(
      ctx,
      `update hr.contract set status='ended', ended_on=$3 where company_id=$1 and employee_id=$2 and active and status='active'`,
      [ctx.companyId, e.id, last],
    );
    await rows(
      ctx,
      `update hr.employment_period set ended_on=$3, last_working_day=$3, end_kind=$4, end_reason=coalesce($5,end_reason)
        where company_id=$1 and employee_id=$2 and active and ended_on is null`,
      [ctx.companyId, e.id, last, i.endKind, i.reason ?? null],
    );
    await rows(ctx, `update hr.employee set status='left' where company_id=$1 and id=$2`, [
      ctx.companyId,
      e.id,
    ]);
    await ctx.emit('hr.employee.left', { employeeId: e.id, lastWorkingDay: last });
    // Opened here only when there was no notice; a second call finds the case of the period and opens nothing new.
    const off = await openCaseTx(ctx, {
      employeeId: e.id,
      direction: 'offboarding',
      anchorDate: last,
      leavingKind: i.endKind,
    });
    return { id: e.id, status: 'left', unchanged: false, caseId: off.caseId };
  },
});

/** A returning person is a new employment period on the same employee, with the same number (§3.7). */
export const rehireEmployee = defineCommand({
  name: 'hr.employee.rehire',
  permission: 'hr.employee.create',
  schema: z.object({ employeeId: uuid, startOn: iso }),
  async handler(ctx, i) {
    const e = await employeeOf(ctx, i.employeeId);
    if (e.status !== 'left') throw new CommandError('validation', 'Only an employee who left can be rehired');
    const last = await one<{ ended_on: string }>(
      ctx,
      `select max(ended_on)::text as ended_on from hr.employment_period where company_id=$1 and employee_id=$2 and active`,
      [ctx.companyId, e.id],
    );
    if (i.startOn <= last.ended_on)
      throw new CommandError('validation', 'The new period must start after the last one ended');
    await rows(
      ctx,
      'insert into hr.employment_period (company_id, employee_id, started_on) values ($1,$2,$3)',
      [ctx.companyId, e.id, i.startOn],
    );
    await rows(ctx, `update hr.employee set status='draft', prepared_by=$3 where company_id=$1 and id=$2`, [
      ctx.companyId,
      e.id,
      ctx.actor.userId,
    ]);
    await ctx.emit('hr.employee.rehired', { employeeId: e.id });
    return { id: e.id, number: e.number };
  },
});

// ---------------------------------------------------------------------------------------------------------------
/** Seeds a company: dated settings, pay element types, document types and numbering series. Safe to run again. */
export async function provisionHr(admin: pg.Pool, companyId: string): Promise<void> {
  const q = (sql: string, p: unknown[] = []) => admin.query(sql, p);
  const TBC = 'Algonova seed — to confirm by the legal adviser (ADR-0013 decision 5)';
  for (const [key, value] of [
    ['probation_max_days', '180'],
    ['notice_days_default', '60'],
    ['notice_days_max', '90'],
    ['contract_reminder_days', '90,60,30'],
    ['headcount_control', DEFAULT_HEADCOUNT_CONTROL],
    ['change_backdate_limit', BACKDATE_RULE],
  ] as const)
    await q(
      `insert into hr.setting (company_id, key, value, valid_from, source_ref, source)
       select $1,$2,$3,date '2026-01-01',$4,'seed'
        where not exists (select 1 from hr.setting where company_id=$1 and key=$2 and active)`,
      [companyId, key, value, TBC],
    );
  for (const [code, en, ar, basic] of [
    ['basic', 'Basic salary', 'الراتب الأساسي', true],
    ['housing', 'Housing allowance', 'بدل السكن', false],
    ['transport', 'Transport allowance', 'بدل النقل', false],
    ['other', 'Other allowance', 'بدلات أخرى', false],
  ] as const)
    await q(
      `insert into hr.pay_element_type (company_id, code, name_en, name_ar, is_basic, valid_from, source_ref, source)
       select $1,$2,$3,$4,$5,date '2026-01-01','Algonova seed (employees-and-contracts.md §4)','seed'
        where not exists (select 1 from hr.pay_element_type where company_id=$1 and code=$2 and active)`,
      [companyId, code, en, ar, basic],
    );
  for (const [code, en, ar, kind, days] of [
    ['national_id', 'National ID', 'الهوية الوطنية', 'primary_id', '{90,60,30,7}'],
    ['residence_permit', 'Residence permit (iqama)', 'الإقامة', 'primary_id', '{90,60,30,7}'],
    ['passport', 'Passport', 'جواز السفر', 'secondary_id', '{90,60,30,7}'],
    ['work_permit', 'Work permit', 'رخصة العمل', 'none', '{90,60,30,7}'],
    ['driving_licence', 'Driving licence', 'رخصة القيادة', 'none', '{60,30}'],
    ['professional_licence', 'Professional licence', 'الرخصة المهنية', 'none', '{90,60,30}'],
    ['degree', 'University degree', 'الشهادة الجامعية', 'none', '{}'],
  ] as const)
    await q(
      `insert into hr.document_type (company_id, code, name_en, name_ar, country, identity_kind, expires, reminder_days, valid_from, source_ref, source)
       select $1,$2,$3,$4,'SA',$5,$6,$7::int[],date '2026-01-01',$8,'seed'
        where not exists (select 1 from hr.document_type where company_id=$1 and code=$2 and active)`,
      [companyId, code, en, ar, kind, code !== 'degree', days, TBC],
    );
  // Onboarding and offboarding (onboarding-and-offboarding.md §4, §9).
  for (const [key, value, ref] of [
    ['clearance_gate', DEFAULT_CLEARANCE_GATE, 'Owner confirmed, ADR-0015 decision 1'],
    [
      'onboarding_overdue_after_probation',
      'true',
      'Algonova seed — to confirm by the owner (onboarding-and-offboarding.md §4)',
    ],
  ] as const)
    await q(
      `insert into hr.setting (company_id, key, value, valid_from, source_ref, source)
       select $1,$2,$3,date '2026-01-01',$4,'seed'
        where not exists (select 1 from hr.setting where company_id=$1 and key=$2 and active)`,
      [companyId, key, value, ref],
    );
  for (const t of SEED_TEMPLATES) {
    const ex = await q('select 1 from hr.checklist_template where company_id=$1 and code=$2 and active', [
      companyId,
      t.code,
    ]);
    if (ex.rows[0]) continue;
    const tpl = await q(
      `insert into hr.checklist_template (company_id, code, direction, name_en, name_ar, valid_from, source_ref, source)
       values ($1,$2,$3,$4,$5,date '2026-01-01','Algonova seed — to confirm by the owner (onboarding-and-offboarding.md §9)','seed') returning id`,
      [companyId, t.code, t.direction, t.nameEn, t.nameAr],
    );
    let n = 0;
    for (const it of t.items) {
      n += 1;
      await q(
        `insert into hr.checklist_template_item (company_id, template_id, sort_order, title_en, title_ar, owner_kind, owner_role,
           anchor, offset_days, required, clearance_area, action, source)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,'seed')`,
        [
          companyId,
          tpl.rows[0].id,
          n,
          it.titleEn,
          it.titleAr,
          it.ownerKind,
          it.ownerRole ?? null,
          t.direction === 'onboarding' ? 'start' : 'last_working_day',
          it.offsetDays ?? 0,
          it.required ?? true,
          it.clearanceArea ?? null,
          it.action ?? 'task',
        ],
      );
    }
  }
  for (const [key, prefix, en, ar, pattern, reset] of [
    [SERIES.employee, 'EMP', 'Employee', 'موظف', '{prefix}-{seq:6}', 'never'],
    [SERIES.contract, 'CTR', 'Employment contract', 'عقد عمل', '{prefix}-{yyyy}-{seq:4}', 'yearly'],
    [SERIES.change, 'HCH', 'Contract change', 'تعديل عقد', '{prefix}-{yyyy}-{seq:4}', 'yearly'],
  ] as const) {
    const ex = await q('select 1 from numbering.series where company_id=$1 and key=$2', [companyId, key]);
    if (ex.rows[0]) continue;
    const s = await q(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source)
       values ($1,$2,$2,$3,$4,'standard','create','company',true,'seed') returning id`,
      [companyId, key, en, ar],
    );
    // From 2000: a contract of a person hired years ago is numbered by its own start date, so the series must reach back.
    await q(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2000-01-01',$3,$4,$5,'seed')`,
      [companyId, s.rows[0].id, pattern, prefix, reset],
    );
  }
}
