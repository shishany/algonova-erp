import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  activateEmployee,
  addDocument,
  approveContractChange,
  changeAssignment,
  closePosition,
  createContract,
  createEmployee,
  endEmployment,
  provisionHr,
  rehireEmployee,
  renewDocument,
  requestContractChange,
  saveGrade,
  savePosition,
  saveSetting,
} from './index';

// Phase 06 · part 1: employees and contracts against the real migrated database (`pnpm db:reset`, then `pnpm test:db`).
// They follow employees-and-contracts.md §10 checks 1 to 7, 10, 11, 15, 16, 17, 19.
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
const uniqueName = () => `${word()} ${word()} ${word()}`;

let hrA: TestUser; // HR manager who prepares
let hrB: TestUser; // HR manager who approves
let officer: TestUser; // HR officer: prepares, sees identity, no pay right
let admin: TestUser; // company administrator: no HR right by default
let mgrUser: TestUser;
let empUser: TestUser;
let otherCo: TestUser;
let dept: string;
let pos: string;
let gradeId: string;
let todayIso: string;
let layla: { employeeId: string; contractId: string; party: string };

async function person(): Promise<string> {
  const r = await exec(createParty, hrA, {
    kind: 'person',
    nameEn: uniqueName(),
    country: 'SA',
    roles: ['employee'],
    confirmNew: true,
  });
  if (!r.ok) throw new Error(`party: ${r.message}`);
  return (r.data as { id: string }).id;
}
const idNo = () =>
  `1${Math.floor(Math.random() * 1e9)
    .toString()
    .padStart(9, '0')}`;

/** A draft employee with a hire assignment, a contract and a primary identity document, ready to activate. */
async function prepare(opts: {
  start: string;
  position?: string;
  basic?: string;
  userId?: string;
  manager?: string;
}) {
  const party = await person();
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
    positionId: opts.position,
    gradeId,
    managerEmployeeId: opts.manager,
  });
  const c = await ok<{ id: string; probationEndsOn: string | null }>(createContract, hrA, {
    employeeId: emp.id,
    kind: 'open_ended',
    startedOn: opts.start,
    probationDays: 90,
    hoursPerWeek: 48,
    payLines: [
      { elementCode: 'basic', amount: opts.basic ?? '8000', currency: 'SAR' },
      { elementCode: 'housing', amount: '2000', currency: 'SAR' },
      { elementCode: 'transport', amount: '800', currency: 'SAR' },
    ],
  });
  await ok(addDocument, officer, {
    employeeId: emp.id,
    typeCode: 'national_id',
    number: idNo(),
    expiresOn: '2031-01-01',
  });
  return { employeeId: emp.id, contractId: c.id, party, probationEndsOn: c.probationEndsOn };
}

beforeAll(async () => {
  await provisionMasterdataSeries(adminPool(), COMPANY.sa);
  await provisionHr(adminPool(), COMPANY.sa);
  await provisionHr(adminPool(), COMPANY.jo);
  const sa = (roles: string[], label: string) =>
    createUser({ label, memberships: [{ company: COMPANY.sa, roles, isDefault: true }] });
  hrA = await sa(['hr_manager'], 'hr-a');
  hrB = await sa(['hr_manager'], 'hr-b');
  officer = await sa(['hr_officer'], 'hr-officer');
  admin = await sa(['company_administrator'], 'hr-admin');
  mgrUser = await sa(['department_manager'], 'hr-mgr');
  empUser = await sa(['employee'], 'hr-emp');
  otherCo = await createUser({
    label: 'hr-jo',
    memberships: [{ company: COMPANY.jo, roles: ['hr_manager'], isDefault: true }],
  });
  todayIso = (await q<{ d: string }>('select core.business_date()::text as d'))[0]!.d;
  const code = `D${Date.now().toString(36)}`;
  dept = (
    await q<{ id: string }>(
      `insert into org.department (company_id, code, name_en, name_ar) values ($1,$2,'Finance dept','قسم المالية') returning id`,
      [COMPANY.sa, code],
    )
  )[0]!.id;
  gradeId = (
    await ok<{ id: string }>(saveGrade, hrA, {
      code: `G${code}`,
      nameEn: 'Grade 5',
      nameAr: 'الدرجة 5',
      sortOrder: Math.floor(Math.random() * 1e6) + 1,
      validFrom: '2026-01-01',
      bands: [
        {
          currency: 'SAR',
          minBasic: '5000',
          maxBasic: '12000',
          validFrom: '2026-01-01',
          sourceRef: 'test band',
        },
      ],
    })
  ).id;
  pos = (
    await ok<{ id: string }>(savePosition, hrA, {
      code: `P${code}`,
      nameEn: 'Accountant',
      nameAr: 'محاسب',
      departmentId: dept,
      gradeFromId: gradeId,
      gradeToId: gradeId,
      validFrom: '2026-01-01',
      plannedHeadcount: 1,
    })
  ).id;
});

describe('hiring', () => {
  it('refuses activation without the pieces, then activates after approval (checks 1 and 2)', async () => {
    const party = await person();
    const emp = await ok<{ id: string }>(createEmployee, hrA, { partyId: party, startOn: '2027-01-10' });
    await ok(changeAssignment, hrA, {
      employeeId: emp.id,
      validFrom: '2027-01-10',
      kind: 'hire',
      departmentId: dept,
      positionId: pos,
      gradeId,
    });
    // a contract by an officer without the pay right is refused: pay lines are behind their own permission
    const officerTry = await exec(createContract, officer, {
      employeeId: emp.id,
      kind: 'open_ended',
      startedOn: '2027-01-10',
      hoursPerWeek: 48,
      payLines: [{ elementCode: 'basic', amount: '8000', currency: 'SAR' }],
    });
    expect(officerTry.ok).toBe(false);
    const c = await ok<{ id: string; probationEndsOn: string }>(createContract, hrA, {
      employeeId: emp.id,
      kind: 'open_ended',
      startedOn: '2027-01-10',
      probationDays: 90,
      hoursPerWeek: 48,
      payLines: [
        { elementCode: 'basic', amount: '8000', currency: 'SAR' },
        { elementCode: 'housing', amount: '2000', currency: 'SAR' },
        { elementCode: 'transport', amount: '800', currency: 'SAR' },
      ],
    });
    expect(c.probationEndsOn).toBe('2027-04-09'); // start + 90 days - 1
    expect(await refused(activateEmployee, hrB, { employeeId: emp.id })).toMatch(/identity document/);
    await ok(addDocument, officer, {
      employeeId: emp.id,
      typeCode: 'national_id',
      number: idNo(),
      expiresOn: '2031-01-01',
    });
    expect(await refused(activateEmployee, hrB, { employeeId: emp.id })).toMatch(/bank account/);
    // the preparer cannot approve their own preparation
    expect(
      await refused(activateEmployee, hrA, { employeeId: emp.id, bankNote: 'First payment by cheque' }),
    ).toMatch(/prepared/);
    const r = await ok<{
      number: string;
      contractNumber: string;
      package: { currency: string; total: string }[];
    }>(activateEmployee, hrB, { employeeId: emp.id, bankNote: 'First payment by cheque' });
    expect(r.number).toMatch(/^EMP-\d{6}$/);
    expect(r.contractNumber).toMatch(/^CTR-\d{4}-\d{4}$/);
    expect(r.package).toEqual([{ currency: 'SAR', total: '10800.0000' }]);
    const e = await q<{ status: string }>('select status from hr.employee where id=$1', [emp.id]);
    expect(e[0]!.status).toBe('active');
    layla = { employeeId: emp.id, contractId: c.id, party };
    const ev = await q('select 1 from core.event_outbox where event=$1 and (payload->>$2)=$3', [
      'hr.employee.activated',
      'employeeId',
      emp.id,
    ]);
    expect(ev.length).toBe(1);
  });

  it('refuses a second employee record for the same person, and probation over the dated maximum', async () => {
    expect(await refused(createEmployee, hrA, { partyId: layla.party, startOn: '2027-02-01' })).toMatch(
      /already an employee/,
    );
    const party = await person();
    const emp = await ok<{ id: string }>(createEmployee, hrA, { partyId: party, startOn: '2027-02-01' });
    expect(
      await refused(createContract, hrA, {
        employeeId: emp.id,
        kind: 'open_ended',
        startedOn: '2027-02-01',
        probationDays: 400,
        hoursPerWeek: 48,
        payLines: [{ elementCode: 'basic', amount: '7000', currency: 'SAR' }],
      }),
    ).toMatch(/Probation is at most/);
  });

  it('a basic pay outside the grade band needs a reason (check 4)', async () => {
    const x = await prepare({ start: '2027-02-01', basic: '4000' });
    const msg = await refused(activateEmployee, hrB, {
      employeeId: x.employeeId,
      bankNote: 'cheque for now',
    });
    expect(msg).toMatch(/outside the grade band/);
    const r = await ok<{ warnings: string[] }>(activateEmployee, hrB, {
      employeeId: x.employeeId,
      bankNote: 'cheque for now',
      bandReason: 'Trainee rate agreed with the owner',
    });
    expect(r.warnings.join(' ')).toMatch(/outside the grade band/);
  });
});

describe('dated history', () => {
  it('a pay change keeps history and tells payroll the date (check 3)', async () => {
    const ch = await ok<{ id: string }>(requestContractChange, hrA, {
      contractId: layla.contractId,
      kind: 'increment',
      effectiveOn: '2027-07-01',
      reason: 'Annual increment of 5%',
      payLines: [{ elementCode: 'basic', amount: '8400', currency: 'SAR' }],
    });
    expect(await refused(approveContractChange, hrA, { changeId: ch.id })).toMatch(
      /prepared|cannot approve|this change/,
    );
    await ok(approveContractChange, hrB, { changeId: ch.id });
    const pkg = async (on: string) =>
      (
        await q<{ total: string }>(
          `select sum(amount)::text as total from hr.pay_line where contract_id=$1 and $2::date between valid_from and coalesce(valid_to,'infinity')`,
          [layla.contractId, on],
        )
      )[0]!.total;
    expect(await pkg('2027-06-30')).toBe('10800.0000');
    expect(await pkg('2027-07-01')).toBe('11200.0000');
    const lines = await q(
      'select 1 from hr.pay_line pl join hr.pay_element_type t on t.id=pl.element_type_id where pl.contract_id=$1 and t.code=$2',
      [layla.contractId, 'basic'],
    );
    expect(lines.length).toBe(2); // the old row stays
    const ev = await q('select 1 from core.event_outbox where event=$1 and (payload->>$2)=$3', [
      'hr.pay.changed',
      'changeId',
      ch.id,
    ]);
    expect(ev.length).toBe(1);
  });

  it('refuses edits of a dated row and overlapping rows in the database (checks 5 and 16)', async () => {
    await expect(
      q('update hr.pay_line set amount=1 where contract_id=$1', [layla.contractId]),
    ).rejects.toThrow(/never edited/);
    await expect(
      q('update hr.assignment set department_id=null where employee_id=$1', [layla.employeeId]),
    ).rejects.toThrow(/never edited/);
    await expect(
      q(
        `insert into hr.assignment (company_id, employee_id, kind, valid_from) values ($1,$2,'transfer',date '2027-02-01')`,
        [COMPANY.sa, layla.employeeId],
      ),
    ).rejects.toThrow(/assignment_no_overlap/);
    await expect(
      q(
        `insert into hr.employment_period (company_id, employee_id, started_on) values ($1,$2,date '2027-03-01')`,
        [COMPANY.sa, layla.employeeId],
      ),
    ).rejects.toThrow(/employment_period_no_overlap/);
  });

  it('a transfer shows the old department as of an earlier date (check 6)', async () => {
    const dept2 = (
      await q<{ id: string }>(
        `insert into org.department (company_id, code, name_en, name_ar) values ($1,$2,'Ops dept','قسم العمليات') returning id`,
        [COMPANY.sa, `O${Date.now().toString(36)}`],
      )
    )[0]!.id;
    await ok(changeAssignment, hrA, {
      employeeId: layla.employeeId,
      validFrom: '2027-03-01',
      kind: 'transfer',
      departmentId: dept2,
    });
    const on = async (d: string) =>
      (
        await q<{ department_id: string; position_id: string }>(
          `select department_id, position_id from hr.assignment where employee_id=$1 and $2::date between valid_from and coalesce(valid_to,'infinity')`,
          [layla.employeeId, d],
        )
      )[0]!;
    expect((await on('2027-02-28')).department_id).toBe(dept);
    expect((await on('2027-03-01')).department_id).toBe(dept2);
    expect((await on('2027-03-01')).position_id).toBe(pos); // fields not named carry over
  });

  it('a fixed-term contract renews by a change that adds a term under the same number (check 9)', async () => {
    const party = await person();
    const emp = await ok<{ id: string }>(createEmployee, hrA, { partyId: party, startOn: '2026-12-01' });
    await ok(changeAssignment, hrA, {
      employeeId: emp.id,
      validFrom: '2026-12-01',
      kind: 'hire',
      departmentId: dept,
    });
    const c = await ok<{ id: string }>(createContract, hrA, {
      employeeId: emp.id,
      kind: 'fixed_term',
      startedOn: '2026-12-01',
      endsOn: '2027-12-31',
      hoursPerWeek: 48,
      payLines: [{ elementCode: 'basic', amount: '6000', currency: 'SAR' }],
    });
    await ok(addDocument, officer, {
      employeeId: emp.id,
      typeCode: 'residence_permit',
      number: idNo(),
      expiresOn: '2027-12-31',
    });
    const act = await ok<{ contractNumber: string }>(activateEmployee, hrB, {
      employeeId: emp.id,
      bankNote: 'cheque',
    });
    const ch = await ok<{ id: string }>(requestContractChange, hrA, {
      contractId: c.id,
      kind: 'renewal',
      effectiveOn: '2028-01-01',
      reason: 'Renewed for a year',
      endsOn: '2028-12-31',
    });
    await ok(approveContractChange, hrB, { changeId: ch.id });
    const terms = await q<{ ends_on: string; valid_to: string | null }>(
      'select ends_on::text, valid_to::text from hr.contract_term where contract_id=$1 order by valid_from',
      [c.id],
    );
    expect(terms.map((t) => t.ends_on)).toEqual(['2027-12-31', '2028-12-31']);
    expect(terms[0]!.valid_to).toBe('2027-12-31');
    const n = await q<{ number: string }>('select number from hr.contract where id=$1', [c.id]);
    expect(n[0]!.number).toBe(act.contractNumber);
  });
});

describe('headcount and positions', () => {
  it('warns or blocks over the planned headcount as the setting says, and a used position cannot close (check 17)', async () => {
    const code = `Q${Date.now().toString(36)}`;
    const p = (
      await ok<{ id: string }>(savePosition, hrA, {
        code,
        nameEn: 'Auditor',
        nameAr: 'مدقق',
        departmentId: dept,
        validFrom: '2026-01-01',
        plannedHeadcount: 1,
      })
    ).id;
    const a = await prepare({ start: '2026-11-01', position: p });
    await ok(activateEmployee, hrB, { employeeId: a.employeeId, bankNote: 'cheque' });
    // the second person goes over the plan: default control is warn, which needs a reason
    const b = await prepare({ start: '2026-11-01' });
    expect(
      await refused(changeAssignment, hrA, {
        employeeId: b.employeeId,
        validFrom: '2026-11-01',
        kind: 'hire',
        positionId: p,
      }),
    ).toMatch(/reason is needed/);
    await ok(changeAssignment, hrA, {
      employeeId: b.employeeId,
      validFrom: '2026-11-01',
      kind: 'hire',
      positionId: p,
      headcountReason: 'Handover period of one month',
    });
    // block: the same assignment is refused
    await ok(saveSetting, hrA, {
      key: 'headcount_control',
      value: 'block',
      validFrom: todayIso,
      sourceRef: 'test',
    });
    const c = await prepare({ start: todayIso });
    expect(
      await refused(changeAssignment, hrA, {
        employeeId: c.employeeId,
        validFrom: todayIso,
        kind: 'hire',
        positionId: p,
      }),
    ).toMatch(/blocks assignments/);
    await ok(saveSetting, hrA, {
      key: 'headcount_control',
      value: 'warn',
      validFrom: todayIso,
      sourceRef: 'test reset',
    });
    expect(await refused(closePosition, hrA, { positionId: p, closedOn: todayIso })).toMatch(/still has/);
  });
});

describe('privacy and company separation', () => {
  it('a manager sees the team without pay or identity; an employee sees only their own; the administrator sees none (checks 10, 19)', async () => {
    const mgrE = await prepare({ start: '2026-11-01', userId: mgrUser.id });
    await ok(activateEmployee, hrB, { employeeId: mgrE.employeeId, bankNote: 'cheque' });
    const empE = await prepare({ start: '2026-11-01', userId: empUser.id });
    await ok(activateEmployee, hrB, { employeeId: empE.employeeId, bankNote: 'cheque' });
    // Layla reports to the manager from 1 Aug 2027? No: the manager is set as of her current date through a manager change.
    await ok(changeAssignment, hrA, {
      employeeId: empE.employeeId,
      validFrom: todayIso,
      kind: 'manager_change',
      managerEmployeeId: mgrE.employeeId,
    });

    // HR: sees pay and identity.
    expect(
      (await as(hrA, COMPANY.sa, 'select 1 from hr.pay_line where employee_id=$1', [layla.employeeId]))
        .length,
    ).toBeGreaterThan(0);
    expect(
      (
        await as(officer, COMPANY.sa, 'select 1 from hr.document_number where employee_id=$1', [
          layla.employeeId,
        ])
      ).length,
    ).toBe(1);
    // The officer has no pay right.
    expect(
      (await as(officer, COMPANY.sa, 'select 1 from hr.pay_line where employee_id=$1', [layla.employeeId]))
        .length,
    ).toBe(0);
    // The manager: the team member's employment card, never pay, identity or other staff.
    const team = await as<{ id: string }>(mgrUser, COMPANY.sa, 'select id from hr.employee');
    expect(team.map((t) => t.id).sort()).toEqual([empE.employeeId, mgrE.employeeId].sort());
    // A manager is also an employee: they read their own pay and number, and nothing of the team's.
    expect(
      (
        await as<{ employee_id: string }>(mgrUser, COMPANY.sa, 'select distinct employee_id from hr.pay_line')
      ).map((r) => r.employee_id),
    ).toEqual([mgrE.employeeId]);
    expect(
      (
        await as<{ employee_id: string }>(mgrUser, COMPANY.sa, 'select employee_id from hr.document_number')
      ).map((r) => r.employee_id),
    ).toEqual([mgrE.employeeId]);
    expect(
      (
        await as(mgrUser, COMPANY.sa, 'select 1 from hr.employee_document where employee_id=$1', [
          empE.employeeId,
        ])
      ).length,
    ).toBeGreaterThan(0);
    // The employee: their own pay and number, nobody else's.
    const own = await as<{ employee_id: string }>(
      empUser,
      COMPANY.sa,
      'select distinct employee_id from hr.pay_line',
    );
    expect(own.map((r) => r.employee_id)).toEqual([empE.employeeId]);
    expect((await as(empUser, COMPANY.sa, 'select 1 from hr.document_number')).length).toBe(1);
    // The company administrator holds no HR right by default.
    expect((await as(admin, COMPANY.sa, 'select 1 from hr.employee')).length).toBe(0);
    expect((await as(admin, COMPANY.sa, 'select 1 from hr.pay_line')).length).toBe(0);
    // Company B reads and writes nothing of company A.
    expect((await as(otherCo, COMPANY.jo, 'select 1 from hr.employee')).length).toBe(0);
    expect((await as(otherCo, COMPANY.sa, 'select 1 from hr.employee')).length).toBe(0);
    const bad = await exec(
      saveGrade,
      otherCo,
      { code: 'X', nameEn: 'x', nameAr: 'x', sortOrder: 1, validFrom: '2026-01-01' },
      COMPANY.sa,
    );
    expect(bad.ok).toBe(false);
  });

  it('reading an identity number is logged and refused to those without the right (check 11)', async () => {
    const doc = (
      await q<{ id: string }>('select id from hr.employee_document where employee_id=$1', [layla.employeeId])
    )[0]!.id;
    const n = await as<{ n: string }>(hrA, COMPANY.sa, 'select hr.read_document_number($1) as n', [doc]);
    expect(n[0]!.n).toMatch(/^\d{10}$/);
    const log = await q('select 1 from hr.access_log where employee_id=$1 and class=$2 and user_id=$3', [
      layla.employeeId,
      'identity',
      hrA.id,
    ]);
    expect(log.length).toBe(1);
    await expect(as(mgrUser, COMPANY.sa, 'select hr.read_document_number($1) as n', [doc])).rejects.toThrow(
      /Not allowed/,
    );
    expect((await as(hrA, COMPANY.sa, 'select 1 from hr.access_log')).length).toBeGreaterThan(0);
    expect((await as(officer, COMPANY.sa, 'select 1 from hr.access_log')).length).toBe(0);
  });
});

describe('documents', () => {
  it('renews by a new term and keeps the old one; the same identity number cannot be held twice (checks 7 part, 20 part)', async () => {
    const x = await prepare({ start: '2026-11-01' });
    const doc = await ok<{ id: string }>(addDocument, officer, {
      employeeId: x.employeeId,
      typeCode: 'residence_permit',
      number: idNo(),
      expiresOn: '2027-03-15',
    });
    const st = await q<{ state: string; days_left: number }>(
      'select state, days_left from hr.document_status where document_id=$1',
      [doc.id],
    );
    expect(['valid', 'expiring']).toContain(st[0]!.state);
    expect(await refused(renewDocument, officer, { documentId: doc.id, expiresOn: '2027-03-01' })).toMatch(
      /after the current/,
    );
    await ok(renewDocument, officer, { documentId: doc.id, expiresOn: '2029-03-15', issuedOn: '2026-12-20' });
    const terms = await q<{ state: string }>(
      'select state from hr.document_term where document_id=$1 order by created_at',
      [doc.id],
    );
    expect(terms.map((t) => t.state)).toEqual(['superseded', 'current']);
    const number = (
      await q<{ number: string }>('select number from hr.document_number where document_id=$1', [doc.id])
    )[0]!.number;
    expect(
      await refused(addDocument, officer, {
        employeeId: layla.employeeId,
        typeCode: 'passport',
        number,
        expiresOn: '2030-01-01',
      }),
    ).toMatch(/already held/);
    // a document that expires needs its date
    expect(
      await refused(addDocument, officer, { employeeId: x.employeeId, typeCode: 'passport', number: idNo() }),
    ).toMatch(/expiry date/);
  });
});

describe('ending and rehire', () => {
  it('closes everything once, and a rehire reuses the number with a new period (check 15)', async () => {
    const x = await prepare({ start: '2026-11-01' });
    const act = await ok<{ number: string }>(activateEmployee, hrB, {
      employeeId: x.employeeId,
      bankNote: 'cheque',
    });
    const r1 = await ok<{ status: string; unchanged: boolean }>(endEmployment, hrA, {
      employeeId: x.employeeId,
      lastWorkingDay: todayIso,
      endKind: 'resignation',
      reason: 'Moved abroad',
    });
    expect(r1).toMatchObject({ status: 'left', unchanged: false });
    const r2 = await ok<{ unchanged: boolean }>(endEmployment, hrA, {
      employeeId: x.employeeId,
      lastWorkingDay: todayIso,
      endKind: 'resignation',
    });
    expect(r2.unchanged).toBe(true);
    const left = await q('select 1 from core.event_outbox where event=$1 and (payload->>$2)=$3', [
      'hr.employee.left',
      'employeeId',
      x.employeeId,
    ]);
    expect(left.length).toBe(1);
    const open = await q('select 1 from hr.assignment where employee_id=$1 and valid_to is null', [
      x.employeeId,
    ]);
    expect(open.length).toBe(0);
    expect(
      (await q<{ status: string }>('select status from hr.contract where id=$1', [x.contractId]))[0]!.status,
    ).toBe('ended');
    const tomorrow = (await q<{ d: string }>(`select (core.business_date() + 1)::text as d`))[0]!.d;
    const re = await ok<{ number: string }>(rehireEmployee, hrA, {
      employeeId: x.employeeId,
      startOn: tomorrow,
    });
    expect(re.number).toBe(act.number);
    const periods = await q('select 1 from hr.employment_period where employee_id=$1', [x.employeeId]);
    expect(periods.length).toBe(2);
    // a future last working day puts the employee on notice and closes nothing yet
    const y = await prepare({ start: '2026-11-01' });
    await ok(activateEmployee, hrB, { employeeId: y.employeeId, bankNote: 'cheque' });
    const future = (await q<{ d: string }>(`select (core.business_date() + 30)::text as d`))[0]!.d;
    expect(
      await ok(endEmployment, hrA, {
        employeeId: y.employeeId,
        lastWorkingDay: future,
        endKind: 'resignation',
      }),
    ).toMatchObject({ status: 'on_notice' });
  });
});
