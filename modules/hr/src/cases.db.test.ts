import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  activateEmployee,
  addDocument,
  changeAssignment,
  closeCase,
  completeItem,
  createContract,
  createEmployee,
  endEmployment,
  issueItem,
  overrideClearance,
  provisionHr,
  recordExitInterview,
  rehireEmployee,
  returnItem,
  saveChecklist,
  saveGrade,
  signClearance,
  skipItem,
  withdrawClearance,
} from './index';

// Phase 06 · part 3: onboarding and offboarding against the real migrated database (`pnpm db:reset`, `pnpm test:db`),
// following onboarding-and-offboarding.md §10 checks 1 to 13. The cases here use department templates of their own, so
// the company's seeded templates and the other test files are not affected (the most specific template wins).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const refused = async (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) => {
  const r = await exec(cmd, user, input, company);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? '' : r.message;
};
const word = () =>
  Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join('');
const idNo = () =>
  `1${Math.floor(Math.random() * 1e9)
    .toString()
    .padStart(9, '0')}`;

let hrA: TestUser; // HR manager who prepares
let hrB: TestUser; // HR manager who approves, overrides, interviews
let officer: TestUser; // HR officer: skips, signs; no override, no exit interview
let admin: TestUser;
let mgrUser: TestUser;
let empUser: TestUser;
let finUser: TestUser;
let otherCo: TestUser;
let dept: string;
let gradeId: string;
let todayIso: string;
let managerEmp: string;
const code = `t${Date.now().toString(36)}`;

const addDays = (iso: string, n: number) => {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};

/** A draft employee in the test department with a contract and an identity document. */
async function prepare(opts: { start: string; userId?: string; manager?: string }) {
  const party = (
    await ok<{ id: string }>(createParty, hrA, {
      kind: 'person',
      nameEn: `${word()} ${word()} ${word()}`,
      country: 'SA',
      roles: ['employee'],
      confirmNew: true,
    })
  ).id;
  const emp = await ok<{ id: string }>(createEmployee, hrA, {
    partyId: party,
    startOn: opts.start,
    userId: opts.userId,
  });
  await ok(changeAssignment, hrA, {
    employeeId: emp.id,
    validFrom: opts.start,
    kind: 'hire',
    departmentId: dept,
    gradeId,
    managerEmployeeId: opts.manager,
  });
  await ok(createContract, hrA, {
    employeeId: emp.id,
    kind: 'open_ended',
    startedOn: opts.start,
    probationDays: 90,
    hoursPerWeek: 48,
    payLines: [{ elementCode: 'basic', amount: '8000', currency: 'SAR' }],
  });
  await ok(addDocument, officer, {
    employeeId: emp.id,
    typeCode: 'national_id',
    number: idNo(),
    expiresOn: '2031-01-01',
  });
  return emp.id;
}
const hire = async (opts: { start: string; userId?: string; manager?: string }) => {
  const id = await prepare(opts);
  const r = await ok<{ caseId: string | null }>(activateEmployee, hrB, {
    employeeId: id,
    bankNote: 'cash first month',
  });
  return { employeeId: id, caseId: r.caseId };
};
const items = (caseId: string) =>
  q<{
    id: string;
    title_en: string;
    status: string;
    required: boolean;
    owner_user_id: string | null;
    owner_role: string | null;
    due_on: string;
    action: string;
    clearance_area: string | null;
  }>(
    `select id, title_en, status, required, owner_user_id, owner_role, due_on::text, action, clearance_area
       from hr.case_item where case_id=$1 order by sort_order`,
    [caseId],
  );
const caseRow = async (id: string) =>
  (
    await q<{ status: string; anchor_date: string; period_id: string }>(
      'select status, anchor_date::text, period_id from hr.employee_case where id=$1',
      [id],
    )
  )[0]!;
const events = (event: string, caseId: string) =>
  q("select 1 from core.event_outbox where event=$1 and payload->>'caseId'=$2", [event, caseId]);

beforeAll(async () => {
  await provisionMasterdataSeries(adminPool(), COMPANY.sa);
  await provisionHr(adminPool(), COMPANY.sa);
  await provisionHr(adminPool(), COMPANY.jo);
  const sa = (roles: string[], label: string) =>
    createUser({ label, memberships: [{ company: COMPANY.sa, roles, isDefault: true }] });
  hrA = await sa(['hr_manager'], 'case-hr-a');
  hrB = await sa(['hr_manager'], 'case-hr-b');
  officer = await sa(['hr_officer'], 'case-officer');
  admin = await sa(['company_administrator'], 'case-admin');
  mgrUser = await sa(['department_manager'], 'case-mgr');
  empUser = await sa(['employee'], 'case-emp');
  finUser = await sa(['finance_manager'], 'case-fin');
  otherCo = await createUser({
    label: 'case-jo',
    memberships: [{ company: COMPANY.jo, roles: ['hr_manager'], isDefault: true }],
  });
  todayIso = (await q<{ d: string }>('select core.business_date()::text as d'))[0]!.d;
  dept = (
    await q<{ id: string }>(
      `insert into org.department (company_id, code, name_en, name_ar) values ($1,$2,'Cases dept','قسم الحالات') returning id`,
      [COMPANY.sa, code.toUpperCase()],
    )
  )[0]!.id;
  gradeId = (
    await ok<{ id: string }>(saveGrade, hrA, {
      code: `G${code}`,
      nameEn: 'Grade C',
      nameAr: 'الدرجة ج',
      sortOrder: Math.floor(Math.random() * 1e6) + 1,
      validFrom: '2026-01-01',
    })
  ).id;
  // Department templates for this file: the most specific match, so the seeded templates stay untouched.
  await ok(saveChecklist, hrA, {
    code: `${code}_on`,
    direction: 'onboarding',
    nameEn: 'Cases onboarding',
    nameAr: 'تعيين الحالات',
    departmentId: dept,
    validFrom: '2026-01-01',
    sourceRef: 'test',
    items: [
      {
        titleEn: 'Documents',
        titleAr: 'الوثائق',
        ownerKind: 'hr',
        offsetDays: -7,
        action: 'collect_document',
      },
      { titleEn: 'Laptop', titleAr: 'الحاسب', ownerKind: 'hr', offsetDays: 0, action: 'issue_item' },
      { titleEn: 'Welcome', titleAr: 'الترحيب', ownerKind: 'manager', offsetDays: 2 },
      { titleEn: 'Tour', titleAr: 'جولة', ownerKind: 'manager', offsetDays: 3, required: false },
    ],
  });
  await ok(saveChecklist, hrA, {
    code: `${code}_off`,
    direction: 'offboarding',
    nameEn: 'Cases offboarding',
    nameAr: 'إنهاء خدمة الحالات',
    departmentId: dept,
    validFrom: '2026-01-01',
    sourceRef: 'test',
    items: [
      {
        titleEn: 'Handover',
        titleAr: 'التسليم',
        ownerKind: 'manager',
        offsetDays: -5,
        clearanceArea: 'manager',
      },
      {
        titleEn: 'Equipment back',
        titleAr: 'إعادة العهدة',
        ownerKind: 'hr',
        clearanceArea: 'assets',
        action: 'issue_item',
      },
      {
        titleEn: 'Advances',
        titleAr: 'السلف',
        ownerKind: 'role',
        ownerRole: 'finance_manager',
        offsetDays: -2,
        clearanceArea: 'finance',
      },
      {
        titleEn: 'Exit interview',
        titleAr: 'مقابلة',
        ownerKind: 'hr',
        required: false,
        action: 'exit_interview',
      },
    ],
  });
  // A termination variant for the same department: leaving kind is more specific than department (decision 3).
  await ok(saveChecklist, hrA, {
    code: `${code}_term`,
    direction: 'offboarding',
    nameEn: 'Termination',
    nameAr: 'فصل',
    departmentId: dept,
    leavingKind: 'termination',
    validFrom: '2026-01-01',
    sourceRef: 'test',
    items: [{ titleEn: 'Legal review', titleAr: 'مراجعة قانونية', ownerKind: 'hr', clearanceArea: 'hr' }],
  });
  managerEmp = (await hire({ start: '2026-06-01', userId: mgrUser.id })).employeeId;
});

describe('onboarding', () => {
  let caseId: string;
  let start = '';
  it('activation opens one case, items due from the start date, the manager resolved (check 1)', async () => {
    start = addDays(todayIso, 10);
    const h = await hire({ start, manager: managerEmp });
    expect(h.caseId).toBeTruthy();
    caseId = h.caseId!;
    const it = await items(caseId);
    expect(it.map((x) => x.title_en)).toEqual(['Documents', 'Laptop', 'Welcome', 'Tour']);
    expect(it[0]!.due_on).toBe(addDays(start, -7));
    expect(it[2]!.due_on).toBe(addDays(start, 2));
    expect(it[2]!.owner_user_id).toBe(mgrUser.id);
    expect(it[0]!.owner_role).toBe('hr');
    expect((await caseRow(caseId)).anchor_date).toBe(start);
    expect(await events('hr.case.opened', caseId)).toHaveLength(1);
    // The personal task link waits for the tasks module: no task is created yet.
    expect(
      (await q('select 1 from hr.case_item where case_id=$1 and task_id is not null', [caseId])).length,
    ).toBe(0);
  });

  it('a template change after the case opened does not change the case (check 2)', async () => {
    await refused(saveChecklist, hrA, {
      code: `${code}_on`,
      direction: 'onboarding',
      nameEn: 'Cases onboarding',
      nameAr: 'تعيين الحالات',
      departmentId: dept,
      validFrom: '2026-01-01',
      sourceRef: 'test',
      items: [{ titleEn: 'Only this', titleAr: 'فقط', ownerKind: 'hr' }],
    });
    await ok(saveChecklist, hrA, {
      code: `${code}_on`,
      direction: 'onboarding',
      nameEn: 'Cases onboarding v2',
      nameAr: 'تعيين الحالات ٢',
      departmentId: dept,
      validFrom: addDays(start, 30),
      sourceRef: 'test',
      items: [{ titleEn: 'Only this', titleAr: 'فقط', ownerKind: 'hr' }],
    });
    expect((await items(caseId)).length).toBe(4);
  });

  it('a required item is not skipped by its owner; HR skips it with a reason (check 3)', async () => {
    const welcome = (await items(caseId))[2]!;
    expect(await refused(skipItem, mgrUser, { itemId: welcome.id, reason: 'not needed' })).toMatch(
      /HR officer/,
    );
    await refused(skipItem, officer, { itemId: welcome.id, reason: 'no' });
    const tour = (await items(caseId))[3]!;
    await ok(skipItem, mgrUser, { itemId: tour.id, reason: 'done on the first day' });
    await ok(skipItem, officer, { itemId: welcome.id, reason: 'manager away, met HR' });
  });

  it('completing every required item completes the case and publishes the event (check 4)', async () => {
    const [docs, laptop] = await items(caseId);
    await ok(completeItem, officer, { itemId: docs!.id });
    expect(await refused(completeItem, officer, { itemId: laptop!.id })).toMatch(/issued/);
    const emp = (
      await q<{ employee_id: string }>('select employee_id from hr.employee_case where id=$1', [caseId])
    )[0]!.employee_id;
    await ok(issueItem, officer, {
      employeeId: emp,
      description: 'Laptop',
      reference: 'SN-1',
      issuedOn: start,
      caseItemId: laptop!.id,
    });
    expect((await caseRow(caseId)).status).toBe('open');
    const r = await ok<{ caseStatus: string }>(completeItem, officer, { itemId: laptop!.id });
    expect(r.caseStatus).toBe('completed');
    expect(await events('hr.onboarding.completed', caseId)).toHaveLength(1);
  });
});

describe('offboarding', () => {
  let emp: string;
  let caseId: string;
  const last = () => addDays(todayIso, 20);
  it('ending employment opens one case on the last working day; a second call opens nothing (check 5)', async () => {
    emp = (await hire({ start: '2026-03-01', userId: empUser.id, manager: managerEmp })).employeeId;
    const r = await ok<{ caseId: string; status: string }>(endEmployment, hrA, {
      employeeId: emp,
      lastWorkingDay: last(),
      endKind: 'resignation',
    });
    expect(r.status).toBe('on_notice');
    caseId = r.caseId;
    expect((await caseRow(caseId)).anchor_date).toBe(last());
    expect((await items(caseId)).map((x) => x.title_en)).toEqual([
      'Handover',
      'Equipment back',
      'Advances',
      'Exit interview',
    ]);
    const again = await ok<{ caseId: string }>(endEmployment, hrA, {
      employeeId: emp,
      lastWorkingDay: last(),
      endKind: 'resignation',
    });
    expect(again.caseId).toBe(caseId);
    expect(
      (await q("select 1 from hr.employee_case where employee_id=$1 and direction='offboarding'", [emp]))
        .length,
    ).toBe(1);
  });

  it('a termination picks its own variant (decision 3)', async () => {
    const t = (await hire({ start: '2026-04-01', manager: managerEmp })).employeeId;
    const r = await ok<{ caseId: string }>(endEmployment, hrA, {
      employeeId: t,
      lastWorkingDay: addDays(todayIso, 5),
      endKind: 'termination',
    });
    expect((await items(r.caseId)).map((x) => x.title_en)).toEqual(['Legal review']);
  });

  it('an unreturned issued item blocks clearance; marking it lost with a note allows it (check 6)', async () => {
    const badge = await ok<{ id: string }>(issueItem, officer, {
      employeeId: emp,
      description: 'Access card',
      issuedOn: '2026-03-01',
    });
    const [handover, equipment, advances] = await items(caseId);
    await ok(completeItem, mgrUser, { itemId: handover!.id });
    await ok(signClearance, mgrUser, { caseId, area: 'manager' });
    expect(await refused(completeItem, officer, { itemId: equipment!.id })).toMatch(/neither returned/);
    expect(await refused(signClearance, officer, { caseId, area: 'assets' })).toMatch(/open/);
    await refused(returnItem, officer, { issuedItemId: badge.id, returnedOn: todayIso, condition: 'lost' });
    await ok(returnItem, officer, {
      issuedItemId: badge.id,
      returnedOn: todayIso,
      condition: 'lost',
      note: 'lost in the car park',
    });
    await ok(completeItem, officer, { itemId: equipment!.id });
    await ok(signClearance, officer, { caseId, area: 'assets' });
    // Finance signs through its own role queue, without any HR right.
    await ok(completeItem, finUser, { itemId: advances!.id });
    expect((await caseRow(caseId)).status).toBe('open');
  });

  it('the gate blocks the settlement until cleared; the override needs the HR manager and a reason (check 8)', async () => {
    const gate = async () =>
      (
        await as<{ g: { allowed: boolean; mode: string; cleared: boolean } }>(
          hrB,
          COMPANY.sa,
          'select hr.settlement_gate($1) as g',
          [emp],
        )
      )[0]!.g;
    expect(await gate()).toMatchObject({ mode: 'block', allowed: false, cleared: false });
    await refused(overrideClearance, officer, { caseId, reason: 'final pay due today' });
    await refused(overrideClearance, hrB, { caseId, reason: 'no' });
    await ok(overrideClearance, hrB, { caseId, reason: 'final pay due today, equipment cost agreed' });
    expect(await gate()).toMatchObject({ allowed: true, overridden: true });
    expect(
      (
        await q("select 1 from audit.command_log where command='hr.clearance.override' and company_id=$1", [
          COMPANY.sa,
        ])
      ).length,
    ).toBeGreaterThan(0);
  });

  it('all areas signed gives cleared; withdrawing needs a reason and reopens (check 7)', async () => {
    await ok(signClearance, finUser, { caseId, area: 'finance' });
    expect((await caseRow(caseId)).status).toBe('cleared');
    expect(await events('hr.offboarding.cleared', caseId)).toHaveLength(1);
    await refused(withdrawClearance, finUser, { caseId, area: 'finance', reason: '' });
    await ok(withdrawClearance, finUser, { caseId, area: 'finance', reason: 'a claim came in' });
    expect((await caseRow(caseId)).status).toBe('open');
    await ok(signClearance, finUser, { caseId, area: 'finance' });
    expect((await caseRow(caseId)).status).toBe('cleared');
    // Withdrawn signatures stay as history.
    expect((await q('select 1 from hr.clearance_signature where case_id=$1', [caseId])).length).toBe(4);
  });

  it('nobody signs a clearance on their own record (check 9)', async () => {
    const leaverOfficer = await createUser({
      label: 'case-officer-leaving',
      memberships: [{ company: COMPANY.sa, roles: ['hr_officer'], isDefault: true }],
    });
    const e = (await hire({ start: '2026-05-01', userId: leaverOfficer.id })).employeeId;
    const r = await ok<{ caseId: string }>(endEmployment, hrA, {
      employeeId: e,
      lastWorkingDay: addDays(todayIso, 15),
      endKind: 'resignation',
    });
    const handover = (await items(r.caseId))[0]!;
    await ok(completeItem, officer, { itemId: handover.id });
    expect(await refused(signClearance, leaverOfficer, { caseId: r.caseId, area: 'manager' })).toMatch(
      /own record/,
    );
    await ok(signClearance, officer, { caseId: r.caseId, area: 'manager' });
  });

  it('exit interview notes are visible to the HR manager only (check 10)', async () => {
    await refused(recordExitInterview, officer, { caseId, heldOn: todayIso, reasons: ['pay'], notes: 'x' });
    await ok(recordExitInterview, hrB, {
      caseId,
      heldOn: todayIso,
      reasons: ['pay', 'career'],
      notes: 'wants a larger role',
    });
    expect(
      (await as(hrB, COMPANY.sa, 'select notes from hr.exit_interview where case_id=$1', [caseId])).length,
    ).toBe(1);
    for (const u of [mgrUser, empUser, admin, officer])
      expect(
        (await as(u, COMPANY.sa, 'select 1 from hr.exit_interview where case_id=$1', [caseId])).length,
      ).toBe(0);
    expect((await items(caseId))[3]!.status).toBe('done');
    // Reasons are reported in groups of five or more only.
    expect(
      (await as(hrB, COMPANY.sa, "select * from hr.leaving_reasons('2026-01-01', '2030-12-31')")).length,
    ).toBe(0);
  });

  it('a manager sees their own items and the case status only (check 11)', async () => {
    const mine = await as<{ owner_user_id: string }>(
      mgrUser,
      COMPANY.sa,
      'select owner_user_id from hr.case_item where case_id=$1',
      [caseId],
    );
    expect(mine.length).toBe(1);
    expect(mine[0]!.owner_user_id).toBe(mgrUser.id);
    expect(
      (await as(mgrUser, COMPANY.sa, 'select status from hr.employee_case where id=$1', [caseId])).length,
    ).toBe(1);
    // The leaver sees no offboarding items; the administrator sees nothing.
    expect(
      (await as(empUser, COMPANY.sa, 'select 1 from hr.case_item where case_id=$1', [caseId])).length,
    ).toBe(0);
    expect((await as(admin, COMPANY.sa, 'select 1 from hr.employee_case')).length).toBe(0);
  });

  it("another company's cases are invisible (check 12)", async () => {
    expect(
      (await as(otherCo, COMPANY.jo, 'select 1 from hr.employee_case where id=$1', [caseId])).length,
    ).toBe(0);
    expect(
      (await as(otherCo, COMPANY.jo, 'select 1 from hr.case_item where case_id=$1', [caseId])).length,
    ).toBe(0);
    await refused(completeItem, otherCo, { itemId: (await items(caseId))[0]!.id }, COMPANY.jo);
  });

  it('closing before the last working day needs the HR manager; a closed case is history', async () => {
    expect(await refused(closeCase, officer, { caseId })).toMatch(/HR manager/);
    await ok(closeCase, hrB, { caseId, reason: 'left early by agreement' });
    expect((await caseRow(caseId)).status).toBe('closed');
    await expect(q("update hr.employee_case set status='open' where id=$1", [caseId])).rejects.toThrow(
      /history/,
    );
  });

  it('rehire opens a new onboarding case for the new period and keeps the old cases (check 13)', async () => {
    const e = (await hire({ start: '2026-02-01', manager: managerEmp })).employeeId;
    const lastDay = addDays(todayIso, -3);
    const off = await ok<{ caseId: string; status: string }>(endEmployment, hrA, {
      employeeId: e,
      lastWorkingDay: lastDay,
      endKind: 'contract_end',
    });
    expect(off.status).toBe('left');
    expect(off.caseId).toBeTruthy();
    await ok(rehireEmployee, hrA, { employeeId: e, startOn: addDays(todayIso, 30) });
    await ok(createContract, hrA, {
      employeeId: e,
      kind: 'open_ended',
      startedOn: addDays(todayIso, 30),
      probationDays: 90,
      hoursPerWeek: 48,
      payLines: [{ elementCode: 'basic', amount: '8000', currency: 'SAR' }],
    });
    await ok(changeAssignment, hrA, {
      employeeId: e,
      validFrom: addDays(todayIso, 30),
      kind: 'hire',
      departmentId: dept,
      gradeId,
    });
    await ok(activateEmployee, hrB, { employeeId: e, bankNote: 'cash first month' });
    const cases = await q<{ direction: string; period_id: string }>(
      'select direction, period_id from hr.employee_case where employee_id=$1 order by opened_at',
      [e],
    );
    expect(cases.map((c) => c.direction)).toEqual(['onboarding', 'offboarding', 'onboarding']);
    expect(new Set(cases.map((c) => c.period_id)).size).toBe(2);
  });
});
