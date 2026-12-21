import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  approveBudgetVersion,
  createBudget,
  createBudgetVersion,
  decideBudgetException,
  enterBill,
  provisionFinance,
  requestBudgetException,
  reviseBudget,
  saveBudgetLines,
  setBudgetControl,
} from './index';

// Phase 05 · part 10: budgets and budget control against the real migrated database (`pnpm db:reset`, then
// `pnpm test:db`). They follow budgets.md §10 checks 1 to 7.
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
const account = async (code: string, company: string = COMPANY.sa) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');

let admin: TestUser;
let manager: TestUser;
let owner1: TestUser; // answers for cost centre 1 only
let officer: TestUser; // may not decide exceptions
let rent: string;
let salaries: string;
let cc1: string;
let cc2: string;
let supplier: string;
let budgetId: string;
let original: string;
let revised: string;

async function costCentre(code: string, responsible: string | null) {
  const found = await q<{ id: string }>('select id from org.cost_centre where company_id=$1 and code=$2', [
    COMPANY.sa,
    code,
  ]);
  if (found[0]) {
    await q('update org.cost_centre set responsible_party_id=$2 where id=$1', [found[0].id, responsible]);
    return found[0].id;
  }
  const r = await q<{ id: string }>(
    `insert into org.cost_centre (company_id, code, name_en, name_ar, origin, valid_from, responsible_party_id)
     values ($1,$2,$2,$2,'finance',date '2026-01-01',$3) returning id`,
    [COMPANY.sa, code, responsible],
  );
  return r[0]!.id;
}

const bill = (date: string, price: string, cc: string, extra: Record<string, unknown> = {}) => ({
  supplierId: supplier,
  invoiceDate: date,
  currency: 'SAR',
  supplierInvoiceNo: `B-${randomUUID().slice(0, 8)}`,
  lines: [
    {
      description: 'Rent',
      accountId: rent,
      quantity: '1',
      unitPrice: price,
      taxCode: 'sa_vat_standard',
      costCentreId: cc,
    },
  ],
  ...extra,
});

beforeAll(async () => {
  await provisionMasterdataSeries(adminPool(), COMPANY.sa);
  await provisionFinance(adminPool(), COMPANY.sa);
  await provisionFinance(adminPool(), COMPANY.jo);
  admin = await createUser({
    label: 'bg-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  manager = await createUser({
    label: 'bg-mgr',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  owner1 = await createUser({
    label: 'bg-owner',
    memberships: [{ company: COMPANY.sa, roles: ['cost_centre_owner'] }],
  });
  officer = await createUser({
    label: 'bg-officer',
    memberships: [{ company: COMPANY.sa, roles: ['payables_officer'] }],
  });
  rent = await account('6200');
  salaries = await account('6100');

  // The employee party of owner1, linked to their sign-in, answers for cost centre 1.
  const emp = await ok<{ id: string }>(createParty, admin, {
    kind: 'person',
    nameEn: uniqueName(),
    nameAr: uniqueName(),
    country: 'SA',
    roles: ['employee'],
  });
  await q(
    "update masterdata.party_role set status='active', user_id=$3 where company_id=$1 and party_id=$2 and role='employee'",
    [COMPANY.sa, emp.id, owner1.id],
  );
  cc1 = await costCentre('BG-CC1', emp.id);
  cc2 = await costCentre('BG-CC2', null);
  const s = await ok<{ id: string }>(createParty, admin, {
    kind: 'organisation',
    nameEn: uniqueName(),
    nameAr: uniqueName(),
    country: 'SA',
    roles: ['supplier'],
  });
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    s.id,
  ]);
  supplier = s.id;

  // A budget rate for the foreign line, dated like the version, and a clean slate for a re-run of this file.
  await q(
    `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
     values ($1,'budget','JOD','SAR',date '2026-01-01',5.3,'manual','Budget rate set 2026')
     on conflict do nothing`,
    [COMPANY.sa],
  );
  await q('update budget.budget set active=false where company_id=$1 and fiscal_year=2026', [COMPANY.sa]);
  await q("update budget.control_setting set active=false where company_id=$1 and source_ref like 'Test %'", [
    COMPANY.sa,
  ]);
});

describe('budgets and budget control', () => {
  it('builds the original with lines per cost centre, and keeps a cost centre owner to their own (1)', async () => {
    budgetId = (await ok<{ id: string }>(createBudget, manager, { fiscalYear: 2026, name: 'Budget 2026' }))
      .id;
    original = (
      await ok<{ id: string }>(createBudgetVersion, manager, {
        budgetId,
        kind: 'original',
        validFrom: '2026-01-01',
        rateDate: '2026-01-01',
      })
    ).id;
    // The owner enters cost centre 1; cost centre 2 is not theirs.
    await ok(saveBudgetLines, owner1, {
      versionId: original,
      lines: [
        { accountId: rent, costCentreId: cc1, periodNo: 5, amount: '1000.00' },
        { accountId: rent, costCentreId: cc1, periodNo: 9, amount: '1000.00' },
      ],
    });
    await refused(saveBudgetLines, owner1, {
      versionId: original,
      lines: [{ accountId: rent, costCentreId: cc2, periodNo: 5, amount: '1000.00' }],
    });
    // Saving the same key again changes its amount; it never adds a second line.
    await ok(saveBudgetLines, owner1, {
      versionId: original,
      lines: [{ accountId: rent, costCentreId: cc1, periodNo: 5, amount: '1000.00' }],
    });
    await ok(saveBudgetLines, manager, {
      versionId: original,
      lines: [
        { accountId: rent, costCentreId: cc2, periodNo: 5, amount: '1000.00' },
        { accountId: rent, costCentreId: cc2, periodNo: 9, amount: '1000.00' },
      ],
    });
    const mine = await as<{ cost_centre_id: string }>(
      owner1,
      COMPANY.sa,
      'select cost_centre_id from budget.line where version_id=$1',
      [original],
    );
    expect(mine.length).toBe(2);
    expect(mine.every((l) => l.cost_centre_id === cc1)).toBe(true);
    const all = await as<{ n: string }>(
      manager,
      COMPANY.sa,
      'select count(*)::text n from budget.line where version_id=$1',
      [original],
    );
    expect(all[0]!.n).toBe('4');
    // The owner cannot change another cost centre's line, nor approve.
    const other = await q<{ id: string }>(
      'select id from budget.line where version_id=$1 and cost_centre_id=$2 limit 1',
      [original, cc2],
    );
    expect(await as(owner1, COMPANY.sa, 'select id from budget.line where id=$1', [other[0]!.id])).toEqual(
      [],
    );
    await refused(approveBudgetVersion, owner1, { versionId: original });
    await refused(approveBudgetVersion, manager, { versionId: original });
  });

  it('plans a foreign amount at the version’s budget rate and stores the rate (5)', async () => {
    await ok(saveBudgetLines, manager, {
      versionId: original,
      lines: [{ accountId: salaries, costCentreId: cc2, periodNo: 1, amount: '100.00', currency: 'JOD' }],
    });
    const l = (
      await q<{
        amount: string;
        amount_tx: string;
        currency: string;
        rate_to_base: string;
        rate_date: string;
      }>(
        'select amount::text, amount_tx::text, currency::text, rate_to_base::text, rate_date::text from budget.line where version_id=$1 and account_id=$2',
        [original, salaries],
      )
    )[0]!;
    expect(l.currency).toBe('JOD');
    expect(l.amount_tx).toBe('100.0000');
    expect(Number(l.rate_to_base)).toBe(5.3);
    expect(l.amount).toBe('530.0000');
    expect(l.rate_date).toBe('2026-01-01');
    await refused(saveBudgetLines, manager, {
      versionId: original,
      lines: [{ accountId: salaries, costCentreId: cc2, periodNo: 2, amount: '10.00', currency: 'KWD' }],
    });
  });

  it('approves the original, which is then immutable', async () => {
    await ok(approveBudgetVersion, admin, { versionId: original });
    const msg = await refused(saveBudgetLines, manager, {
      versionId: original,
      lines: [{ accountId: rent, costCentreId: cc1, periodNo: 6, amount: '5.00' }],
    });
    expect(msg).toMatch(/revision/);
    await expect(q('update budget.line set amount=1 where version_id=$1', [original])).rejects.toThrow(
      /revision/,
    );
    await expect(
      q("update budget.version set valid_from='2026-02-01' where id=$1", [original]),
    ).rejects.toThrow(/immutable/);
  });

  it('warns on a warn account and still lets the bill through (2)', async () => {
    // Expense accounts start at warn (the owner’s decision); cost centre 1 has 1,000.00 for May.
    const r = await ok<{ budgetWarnings: Array<{ over: string; mode: string }>; id: string }>(
      enterBill,
      admin,
      bill('2026-05-10', '1200.00', cc1),
    );
    expect(r.budgetWarnings).toHaveLength(1);
    expect(r.budgetWarnings[0]).toMatchObject({ mode: 'warn', over: '200.0000' });
    // A bill within budget carries no warning (cost centre 2 has the same 1,000.00 for May).
    const fine = await ok<{ budgetWarnings: unknown[] }>(enterBill, admin, bill('2026-05-11', '300.00', cc2));
    expect(fine.budgetWarnings).toHaveLength(0);
  });

  it('blocks on a block account until an exception is approved, and spends it once (2)', async () => {
    await ok(setBudgetControl, manager, {
      accountType: 'expense',
      mode: 'block',
      periodBasis: 'monthly',
      validFrom: '2026-09-01',
      sourceRef: 'Test setting: block from September',
    });
    const msg = await refused(enterBill, admin, bill('2026-09-10', '1500.00', cc1));
    expect(msg).toMatch(/Over budget: 500/);
    // Within budget passes even on a block account.
    await ok(enterBill, admin, bill('2026-09-11', '900.00', cc1));
    // The exception must be approved first, by someone with the right; the officer cannot approve their own.
    const ex = await ok<{ id: string }>(requestBudgetException, manager, {
      accountId: rent,
      costCentreId: cc2,
      docDate: '2026-09-12',
      amountOver: '500.00',
      reason: 'Contract renewal above plan',
    });
    await refused(enterBill, admin, bill('2026-09-12', '1500.00', cc2, { budgetExceptionIds: [ex.id] }));
    await refused(decideBudgetException, officer, { exceptionId: ex.id, approve: true });
    await ok(decideBudgetException, admin, { exceptionId: ex.id, approve: true });
    // An exception for another cost centre does not cover this one.
    await refused(enterBill, admin, bill('2026-09-12', '1500.00', cc1, { budgetExceptionIds: [ex.id] }));
    const passed = await ok<{ id: string }>(
      enterBill,
      admin,
      bill('2026-09-12', '1500.00', cc2, { budgetExceptionIds: [ex.id] }),
    );
    const used = await q<{ state: string; used_bill_id: string }>(
      'select state, used_bill_id from budget.exception where id=$1',
      [ex.id],
    );
    expect(used[0]).toEqual({ state: 'used', used_bill_id: passed.id });
    // Spent: a second over-budget bill cannot reuse it.
    await refused(enterBill, admin, bill('2026-09-13', '800.00', cc2, { budgetExceptionIds: [ex.id] }));
  });

  it('counts an approved unpaid bill against the available amount before it is paid (3)', async () => {
    // May, cost centre 2: 1,000 planned, one unpaid bill of 300 entered above.
    const c = await q<{
      ctl_mode: string;
      bud_amount: string;
      act_amount: string;
      avail_amount: string;
      over_amount: string;
    }>(
      "select ctl_mode, bud_amount::text, act_amount::text, avail_amount::text, over_amount::text from budget.check_line($1,$2,$3,null,date '2026-05-20',100)",
      [COMPANY.sa, rent, cc2],
    );
    expect(c[0]).toMatchObject({
      ctl_mode: 'warn',
      bud_amount: '1000.0000',
      act_amount: '300.0000',
      avail_amount: '700.0000',
      over_amount: '0',
    });
  });

  it('keeps the original when it is revised and compares the two by line (4)', async () => {
    revised = (
      await ok<{ id: string; copiedLines: number }>(reviseBudget, manager, {
        versionId: original,
        validFrom: '2026-10-01',
        note: 'Mid-year',
      })
    ).id;
    await ok(saveBudgetLines, manager, {
      versionId: revised,
      lines: [{ accountId: rent, costCentreId: cc1, periodNo: 9, amount: '2000.00' }],
    });
    await ok(approveBudgetVersion, admin, { versionId: revised });
    const st = await q<{ id: string; status: string; kind: string }>(
      'select id, status, kind from budget.version where budget_id=$1 order by number',
      [budgetId],
    );
    expect(st.map((v) => [v.kind, v.status])).toEqual([
      ['original', 'superseded'],
      ['revised', 'approved'],
    ]);
    // The original still has its 1,000.00 line; the revision has 2,000.00.
    const amount = async (v: string) =>
      (
        await q<{ a: string }>(
          'select amount::text a from budget.line where version_id=$1 and cost_centre_id=$2 and period_no=9',
          [v, cc1],
        )
      )[0]!.a;
    expect(await amount(original)).toBe('1000.0000');
    expect(await amount(revised)).toBe('2000.0000');
    const diff = await as<{ cost_centre_id: string; period_no: number; change: string }>(
      manager,
      COMPANY.sa,
      'select cost_centre_id, period_no, change::text from budget.compare($1,$2,$3) where change <> 0',
      [COMPANY.sa, original, revised],
    );
    expect(diff).toEqual([{ cost_centre_id: cc1, period_no: 9, change: '1000.0000' }]);
    // The revision governs from its date; before it, the original does.
    const active = async (d: string) =>
      (await q<{ v: string }>('select budget.active_version($1,$2::date) v', [COMPANY.sa, d]))[0]!.v;
    expect(await active('2026-09-15')).toBe(original);
    expect(await active('2026-10-15')).toBe(revised);
  });

  it('shows actual against budget and drills each cell to its ledger lines (6)', async () => {
    const v = await as<{
      budget_amount: string;
      actual_amount: string;
      variance: string;
      unconfirmed: boolean;
    }>(
      manager,
      COMPANY.sa,
      'select budget_amount::text, actual_amount::text, variance::text, unconfirmed from budget.variance($1,$2) where account_id=$3 and cost_centre_id=$4 and period_no=5',
      [COMPANY.sa, original, rent, cc1],
    );
    expect(v).toEqual([
      { budget_amount: '1000.0000', actual_amount: '1200.0000', variance: '200.0000', unconfirmed: true },
    ]);
    const drill = await as<{ debit: string; credit: string; entry_number: string }>(
      manager,
      COMPANY.sa,
      'select debit::text, credit::text, entry_number from budget.variance_drill($1,$2,$3,null,2026,5)',
      [COMPANY.sa, rent, cc1],
    );
    expect(drill).toHaveLength(1);
    expect(drill[0]!.debit).toBe('1200.0000');
    // A cost centre owner reads the variance of their own centre only, and cannot drill into another's.
    const own = await as<{ cost_centre_id: string }>(
      owner1,
      COMPANY.sa,
      'select cost_centre_id from budget.variance($1,$2)',
      [COMPANY.sa, original],
    );
    expect(own.length).toBeGreaterThan(0);
    expect(own.every((r) => r.cost_centre_id === cc1)).toBe(true);
    await expect(
      as(owner1, COMPANY.sa, 'select * from budget.variance_drill($1,$2,$3,null,2026,5)', [
        COMPANY.sa,
        rent,
        cc2,
      ]),
    ).rejects.toThrow(/permission/);
  });

  it("isolates budgets per company: JO cannot read SA's budgets, versions, settings or exceptions (7)", async () => {
    const joAdmin = await createUser({
      label: 'bg-jo',
      memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
    });
    for (const t of [
      'budget.budget',
      'budget.version',
      'budget.line',
      'budget.control_setting',
      'budget.exception',
    ]) {
      const own = await as<{ n: string }>(admin, COMPANY.sa, `select count(*)::text n from ${t}`);
      expect(Number(own[0]!.n), t).toBeGreaterThan(0);
      const other = await as<{ n: string }>(
        joAdmin,
        COMPANY.jo,
        `select count(*) filter (where company_id = $1)::text n from ${t}`,
        [COMPANY.sa],
      );
      expect(other[0]!.n, t).toBe('0');
    }
    await expect(
      as(joAdmin, COMPANY.jo, 'select * from budget.compare($1,$2,$3)', [COMPANY.sa, original, revised]),
    ).rejects.toThrow();
  });
});
