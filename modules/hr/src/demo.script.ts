import { executeCommand, getPool } from '@algonova/kernel';
import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { actorFor, adminPool, closeAdminPool, COMPANY, createUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, it } from 'vitest';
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
  provisionHr,
  requestContractChange,
  saveGrade,
  savePosition,
} from './index';

// `pnpm db:demo-hr`: a small, invented set of employees for Algonova — Saudi Arabia, so the People screens show
// something after `pnpm db:fresh`. LOCAL ONLY: it refuses to run unless the database is the local stack, and every
// name below is made up. It goes through the real commands. The local dev account is made an HR manager (an addition to
// its roles, local only); a second local account prepares the records, because nobody approves what they prepared
// (employees-and-contracts.md §5 rule 17), so the dev account has things left to approve. Safe to run again: it stops
// if the demo people are already there. Needs `pnpm db:create-staff`.
afterAll(closeAdminPool);

const DEMO = 'demo-hr';
const addDays = (iso: string, n: number) => {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};

interface Person {
  id: string;
  en: string;
  ar: string;
  dept: 'fin' | 'ops';
  position: string;
  basic: number;
  startAgo: number;
  kind?: 'fixed_term';
  endIn?: number;
  docs: [string, string, number | null][]; // [type, number, expires in days]
}
const PEOPLE: Person[] = [
  {
    id: 'p1',
    en: 'Layla Al-Harbi',
    ar: 'ليلى الحربي',
    dept: 'fin',
    position: 'ACC',
    basic: 8000,
    startAgo: 340,
    docs: [['national_id', '1090000011', 1500]],
  },
  {
    id: 'p2',
    en: 'Omar Al-Qahtani',
    ar: 'عمر القحطاني',
    dept: 'fin',
    position: 'SACC',
    basic: 12000,
    startAgo: 330,
    docs: [['national_id', '1090000022', 900]],
  },
  {
    id: 'p3',
    en: 'Sara Al-Dosari',
    ar: 'سارة الدوسري',
    dept: 'ops',
    position: 'OPSM',
    basic: 15000,
    startAgo: 345,
    docs: [['national_id', '1090000033', 2000]],
  },
  {
    id: 'p4',
    en: 'Khalid Hussain',
    ar: 'خالد حسين',
    dept: 'ops',
    position: 'ENG',
    basic: 9000,
    startAgo: 300,
    kind: 'fixed_term',
    endIn: 60,
    docs: [
      ['residence_permit', '2290000044', 20],
      ['passport', 'P9000044', -10],
    ],
  },
  {
    id: 'p5',
    en: 'Noura Al-Otaibi',
    ar: 'نورة العتيبي',
    dept: 'fin',
    position: 'ACC',
    basic: 7500,
    startAgo: 200,
    docs: [['national_id', '1090000055', 1200]],
  },
  {
    id: 'p6',
    en: 'Yousef Al-Mutairi',
    ar: 'يوسف المطيري',
    dept: 'ops',
    position: 'ENG',
    basic: 8500,
    startAgo: -14,
    docs: [['national_id', '1090000066', 1700]],
  },
  {
    id: 'p7',
    en: 'Rana Haddad',
    ar: 'رنا حداد',
    dept: 'fin',
    position: 'ACC',
    basic: 0,
    startAgo: -30,
    docs: [],
  },
];

it('adds the demo employees to the first company', async () => {
  const admin = adminPool();
  const url = process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres';
  if (!/@(127\.0\.0\.1|localhost)[:/]/.test(url))
    throw new Error('The demo data is for the local database only');
  const dev = (
    await admin.query<{ id: string }>("select id from auth.users where email = 'dev@algonova.local'")
  ).rows[0];
  if (!dev)
    throw new Error('Run `pnpm db:create-staff` first: the demo data is approved by the local dev account');
  const company = COMPANY.sa;
  const state = await admin.query<{ id: string; ext: string; status: string }>(
    `select e.id, p.external_id as ext, e.status from masterdata.party p join hr.employee e on e.company_id = p.company_id and e.party_id = p.id
      where p.company_id=$1 and p.source=$2 and e.active`,
    [company, DEMO],
  );
  if (state.rows.some((r) => r.ext === 'p1' && r.status !== 'draft')) {
    console.log('The People demo data is already there; nothing was added.');
    return;
  }
  await provisionMasterdataSeries(admin, company);
  await provisionHr(admin, company);
  // The dev account keeps its company administrator role and gains the HR manager role (local only).
  await admin.query('select core.admin_grant_membership($1, $2, $3, $4)', [
    dev.id,
    company,
    ['company_administrator', 'hr_manager'],
    true,
  ]);
  const preparer = await createUser({
    label: 'hr-demo-preparer',
    memberships: [{ company, roles: ['hr_manager'], isDefault: true }],
  });
  const pool = getPool(url);
  const as = (user: { id: string }) => async (command: unknown, input: unknown) => {
    const r = await executeCommand(pool, command as never, {
      actor: actorFor(user),
      companyId: company,
      idempotencyKey: randomUUID(),
      input,
      channel: 'script',
    });
    if (!r.ok) throw new Error(`${(command as { name: string }).name}: ${r.code}: ${r.message}`);
    return r.data as { id: string };
  };
  const prep = as(preparer);
  const approve = as({ id: dev.id });
  const today = (await admin.query<{ d: string }>('select core.business_date()::text as d')).rows[0]!.d;

  // A run that stopped half way is finished, not repeated: the people already created are found again by their external id.
  const resumed = state.rows.length > 0;
  const ids: Record<string, string> = Object.fromEntries(state.rows.map((r) => [r.ext, r.id]));
  if (!resumed) {
    const dept = {} as Record<'fin' | 'ops', string>;
    for (const [k, code, en, ar] of [
      ['fin', 'DEMO-FIN', 'Finance (demo)', 'المالية (تجريبي)'],
      ['ops', 'DEMO-OPS', 'Operations (demo)', 'العمليات (تجريبي)'],
    ] as const) {
      const r = await admin.query<{ id: string }>(
        `insert into org.department (company_id, code, name_en, name_ar, source) values ($1,$2,$3,$4,$5) on conflict (company_id, code) do update set name_en = excluded.name_en returning id`,
        [company, code, en, ar, DEMO],
      );
      dept[k] = r.rows[0]!.id;
    }
    const grade = async (
      code: string,
      en: string,
      ar: string,
      sortOrder: number,
      min: string,
      max: string,
    ) => {
      const have = await admin.query<{ id: string }>(
        `select id from hr.grade where company_id=$1 and code=$2 and active`,
        [company, code],
      );
      if (have.rows[0]) return have.rows[0].id;
      return (
        await prep(saveGrade, {
          code,
          nameEn: en,
          nameAr: ar,
          sortOrder,
          validFrom: '2026-01-01',
          bands: [
            {
              currency: 'SAR',
              minBasic: min,
              maxBasic: max,
              validFrom: '2026-01-01',
              sourceRef: 'Demo band (invented)',
            },
          ],
        })
      ).id;
    };
    const g1 = await grade('DEMO-G3', 'Grade 3 (demo)', 'الدرجة 3 (تجريبي)', 903, '5000', '10000');
    const g2 = await grade('DEMO-G5', 'Grade 5 (demo)', 'الدرجة 5 (تجريبي)', 905, '9000', '20000');
    const positions: Record<string, string> = {};
    for (const [code, en, ar, d, g, planned] of [
      ['ACC', 'Accountant', 'محاسب', 'fin', g1, 4],
      ['SACC', 'Senior accountant', 'محاسب أول', 'fin', g2, 1],
      ['OPSM', 'Operations manager', 'مدير العمليات', 'ops', g2, 1],
      ['ENG', 'Field engineer', 'مهندس ميداني', 'ops', g1, 3],
    ] as const) {
      positions[code] = (
        await prep(savePosition, {
          code: `DEMO-${code}`,
          nameEn: en,
          nameAr: ar,
          departmentId: dept[d],
          gradeFromId: g,
          gradeToId: g,
          validFrom: '2026-01-01',
          plannedHeadcount: planned,
        })
      ).id;
    }

    for (const p of PEOPLE) {
      const start = addDays(today, -p.startAgo);
      const party = await prep(createParty, {
        kind: 'person',
        nameEn: p.en,
        nameAr: p.ar,
        country: 'SA',
        roles: ['employee'],
        confirmNew: true,
        source: DEMO,
        externalId: p.id,
      });
      const emp = await prep(createEmployee, { partyId: party.id, startOn: start });
      ids[p.id] = emp.id;
      await prep(changeAssignment, {
        employeeId: emp.id,
        validFrom: start,
        kind: 'hire',
        departmentId: dept[p.dept],
        positionId: positions[p.position],
        gradeId: p.position === 'ACC' || p.position === 'ENG' ? g1 : g2,
        managerEmployeeId:
          p.id === 'p1' || p.id === 'p5' ? ids['p2'] : p.id === 'p4' || p.id === 'p6' ? ids['p3'] : undefined,
      });
      if (p.basic > 0)
        await prep(createContract, {
          employeeId: emp.id,
          kind: p.kind ?? 'open_ended',
          startedOn: start,
          endsOn: p.endIn !== undefined ? addDays(today, p.endIn) : undefined,
          probationDays: 90,
          hoursPerWeek: 48,
          payLines: [
            { elementCode: 'basic', amount: String(p.basic), currency: 'SAR' },
            { elementCode: 'housing', amount: String(Math.round(p.basic * 0.25)), currency: 'SAR' },
            { elementCode: 'transport', amount: '800', currency: 'SAR' },
          ],
        });
      for (const [type, number, expiresIn] of p.docs)
        await prep(addDocument, {
          employeeId: emp.id,
          typeCode: type,
          number,
          issuedOn: addDays(today, -400),
          expiresOn: expiresIn === null ? undefined : addDays(today, expiresIn),
        });
    }
  }
  // The dev account approves four; the last two stay drafts for the screens (one lacks its contract and documents).
  for (const id of ['p1', 'p2', 'p3', 'p4', 'p5'])
    await approve(activateEmployee, {
      employeeId: ids[id],
      bankNote: 'Demo data: first payment by another method',
    });
  // One person is on notice, and two contract changes wait for a decision.
  await approve(endEmployment, {
    employeeId: ids['p5'],
    lastWorkingDay: addDays(today, 25),
    endKind: 'resignation',
    reason: 'Demo',
  });
  // Joining and leaving (onboarding-and-offboarding.md): activation opened an onboarding case for each person, dated
  // from their real start months ago. The long-serving people's onboarding is finished and closed (each got a laptop),
  // Khalid's stays open with its first items done, and Noura's offboarding case shows the laptop still to come back.
  const openItems = async (employee: string) =>
    (
      await admin.query<{ id: string; case_id: string; action: string }>(
        `select i.id, i.case_id, i.action from hr.case_item i join hr.employee_case c on c.company_id = i.company_id and c.id = i.case_id
          where i.company_id=$1 and c.employee_id=$2 and c.direction='onboarding' and i.active and i.status='open'
          order by i.sort_order`,
        [company, employee],
      )
    ).rows;
  for (const id of ['p1', 'p2', 'p3', 'p4', 'p5']) {
    const person = PEOPLE.find((x) => x.id === id)!;
    const items = await openItems(ids[id]!);
    const finish = id === 'p4' ? items.slice(0, 3) : items;
    for (const it of finish) {
      if (it.action === 'issue_item')
        await approve(issueItem, {
          employeeId: ids[id],
          description: 'Laptop',
          reference: `LT-${id.toUpperCase()}`,
          issuedOn: addDays(today, -person.startAgo),
          caseItemId: it.id,
        });
      await approve(completeItem, { itemId: it.id, note: 'Demo data' });
    }
    if (id !== 'p4' && items[0]) await approve(closeCase, { caseId: items[0].case_id });
  }
  const contract = async (id: string) =>
    (
      await admin.query<{ id: string }>(
        `select id from hr.contract where company_id=$1 and employee_id=$2 and active`,
        [company, id],
      )
    ).rows[0]!.id;
  await prep(requestContractChange, {
    contractId: await contract(ids['p1']!),
    kind: 'increment',
    effectiveOn: today,
    reason: 'Annual review, strong year',
    payLines: [{ elementCode: 'basic', amount: '8800', currency: 'SAR' }],
  });
  await prep(requestContractChange, {
    contractId: await contract(ids['p4']!),
    kind: 'renewal',
    effectiveOn: today,
    reason: 'Project continues for another year',
    endsOn: addDays(today, 425),
  });
  console.log(
    'People demo data added: 7 people, 2 departments, 4 positions, 2 waiting changes, 1 onboarding and 1 offboarding case open.',
  );
}, 120_000);
