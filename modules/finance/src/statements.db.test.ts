import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  acceptCheck,
  acceptIntercompanyMirror,
  approveBudgetVersion,
  assignBusinessLineScope,
  closeMonth,
  createBudget,
  createBudgetVersion,
  issueIntercompanyInvoice,
  issuePack,
  markCloseTaskDone,
  postManualJournal,
  provisionFinance,
  registerPartnerParty,
  saveBudgetLines,
  saveStatementDefinition,
  signOffArea,
  softCloseMonth,
  startClose,
} from './index';

// Phase 05 · part 11: financial statements and the month-end close against the real migrated database
// (`pnpm db:reset`, then `pnpm test:db`). They follow financial-statements.md §10 checks 1 to 8. The tests use two
// companies of their own (a SAR parent and a JOD member) so that every figure is exact and independent of other files.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

const ST = randomUUID(); // the parent, SAR
const SM = randomUUID(); // a member, JOD
const TAG = randomUUID().slice(0, 6).toUpperCase(); // companies are new in every run, so the file can run twice
const OTHER = '00000000-0000-4000-8000-0000000000a2'; // Jordan of the seed: an unrelated company

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = ST) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string = ST): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const refused = async (cmd: unknown, user: TestUser, input: unknown, company: string = ST) => {
  const r = await exec(cmd, user, input, company);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? '' : r.message;
};
const account = async (code: string, company: string = ST) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');
/** Exact decimal text compared without trailing zeros. */
const dec = (s: string | null | undefined) =>
  (s ?? '').includes('.') ? (s ?? '').replace(/0+$/, '').replace(/\.$/, '') : (s ?? '');

type Doc = {
  definition: { id: string; version: number };
  currency: string;
  provisional: boolean;
  soft_closed: boolean;
  comparatives_marked: boolean;
  previous_definition_version: number | null;
  rows_hash: string;
  columns: Array<{ key: string; from?: string; to?: string }>;
  rows: Array<{ key: string; amounts: Record<string, string | null> }>;
  blockers: Array<{ key: string; [k: string]: unknown }>;
  versions?: Array<{ period: string; state: string }>;
  rates?: Array<{ rate: string; rate_date: string }>;
};
const amount = (d: Doc, row: string, col = 'period') => dec(d.rows.find((r) => r.key === row)?.amounts[col]);

let admin: TestUser;
let mgr: TestUser;
let acct: TestUser;
let dept: TestUser;
let bla: TestUser;
let viewer: TestUser;
let outsider: TestUser;
let smAdmin: TestUser;
let incomeId: string;
let balanceId: string;
let bl1: string;
let bl2: string;

const run = (
  user: TestUser,
  def: string,
  from: string,
  to: string,
  context = 'company',
  extra: unknown[] = [null, null, null],
  company = ST,
) =>
  as<{ doc: Doc }>(user, company, 'select statements.run($1,$2,$3::date,$4::date,$5,$6,$7,$8) as doc', [
    company,
    def,
    from,
    to,
    context,
    ...extra,
  ]).then((r) => r[0]!.doc);

async function journal(date: string, debit: [string, string], credit: [string, string], bl?: string) {
  await ok(postManualJournal, mgr, {
    entryDate: date,
    reason: 'statements test fixture',
    lines: [
      { accountId: await account(debit[0]), debit: debit[1], businessLineId: bl },
      { accountId: await account(credit[0]), credit: credit[1], businessLineId: bl },
    ],
  });
}

async function partyIn(company: string, user: TestUser, role: 'customer' | 'supplier', country: string) {
  const p = await ok<{ id: string }>(
    createParty,
    user,
    { kind: 'organisation', nameEn: uniqueName(), nameAr: uniqueName(), country, roles: [role] },
    company,
  );
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    company,
    p.id,
  ]);
  return p.id;
}

beforeAll(async () => {
  for (const [id, code, cur, country] of [
    [ST, `ALG-S${TAG}`, 'SAR', 'SA'],
    [SM, `ALG-M${TAG}`, 'JOD', 'JO'],
  ] as const) {
    await q(
      `insert into core.company (id, code, name_en, name_ar, legal_name_en, legal_name_ar, country, base_currency, default_language, source)
       values ($1,$2,$3,$4,$3,$4,$5,$6,'ar','statements test')`,
      [id, code, `Statements test ${code}`, `اختبار القوائم ${code}`, country, cur],
    );
    await q('select core.copy_role_template($1, t.code) from core.role_template t', [id]);
    await provisionMasterdataSeries(adminPool(), id);
    await provisionFinance(adminPool(), id);
  }
  admin = await createUser({
    label: 'st-admin',
    memberships: [{ company: ST, roles: ['company_administrator'] }],
  });
  mgr = await createUser({ label: 'st-mgr', memberships: [{ company: ST, roles: ['finance_manager'] }] });
  acct = await createUser({ label: 'st-acct', memberships: [{ company: ST, roles: ['accountant'] }] });
  dept = await createUser({ label: 'st-dept', memberships: [{ company: ST, roles: ['department_head'] }] });
  bla = await createUser({ label: 'st-bla', memberships: [{ company: ST, roles: ['business_line_admin'] }] });
  viewer = await createUser({ label: 'st-viewer', memberships: [{ company: ST, roles: ['group_viewer'] }] });
  outsider = await createUser({
    label: 'st-out',
    memberships: [{ company: OTHER, roles: ['finance_manager'] }],
  });
  smAdmin = await createUser({
    label: 'st-sm',
    memberships: [{ company: SM, roles: ['company_administrator'] }],
  });

  const lines = await q<{ id: string; code: string }>(
    `insert into org.business_line (company_id, code, name_en, name_ar, source) values ($1,'BL1','Line one','الخط الأول','test'), ($1,'BL2','Line two','الخط الثاني','test') returning id, code`,
    [ST],
  );
  bl1 = lines.find((l) => l.code === 'BL1')!.id;
  bl2 = lines.find((l) => l.code === 'BL2')!.id;
  incomeId = (
    await q<{ id: string }>(`select id from statements.definition where company_id=$1 and key='income'`, [ST])
  )[0]!.id;
  balanceId = (
    await q<{ id: string }>(
      `select id from statements.definition where company_id=$1 and key='balance_sheet'`,
      [ST],
    )
  )[0]!.id;

  // March 2027: capital, a fixed asset, two revenues on two business lines, rent, salaries and a prepayment.
  await journal('2027-03-01', ['1110', '50000.00'], ['3100', '50000.00']);
  await journal('2027-03-01', ['1110', '50000.00'], ['3100', '50000.00']);
  await journal('2027-03-05', ['1500', '30000.00'], ['1110', '30000.00']);
  await journal('2027-03-10', ['1110', '20000.00'], ['4100', '20000.00'], bl1);
  await journal('2027-03-12', ['1110', '8000.00'], ['4200', '8000.00'], bl2);
  await journal('2027-03-15', ['6200', '5000.25'], ['1110', '5000.25']);
  await journal('2027-03-20', ['6100', '4000.00'], ['1110', '4000.00']);
  await journal('2027-03-25', ['1400', '2000.00'], ['1110', '2000.00']);
  await journal('2027-04-05', ['1110', '6000.00'], ['4100', '6000.00'], bl1);
});

describe('financial statements', () => {
  it('the trial balance balances for the period and for a dimension filter, and every row drills to entries (1)', async () => {
    const tb = await as<{
      account_id: string;
      opening: string;
      debit: string;
      credit: string;
      closing: string;
    }>(mgr, ST, 'select * from statements.trial_balance($1,$2::date,$3::date)', [
      ST,
      '2027-03-01',
      '2027-03-31',
    ]);
    const sum = (k: 'opening' | 'debit' | 'credit' | 'closing') =>
      tb.reduce((s, r) => s + Math.round(Number(r[k]) * 10000), 0);
    expect(sum('debit')).toBe(sum('credit'));
    expect(sum('opening')).toBe(0);
    expect(sum('closing')).toBe(0);
    expect(sum('debit')).toBe(Math.round(169000.25 * 10000)); // the eight entries of March
    // April's opening is March's closing.
    const bankId = await account('1110');
    const apr = await as<{ account_id: string; opening: string }>(
      mgr,
      ST,
      'select * from statements.trial_balance($1,$2::date,$3::date)',
      [ST, '2027-04-01', '2027-04-30'],
    );
    expect(dec(apr.find((a) => a.account_id === bankId)!.opening)).toBe('86999.75');
    // A filter: business line 1 holds both lines of two entries, so it balances on its own.
    const filtered = await as<{ debit: string; credit: string }>(
      mgr,
      ST,
      'select * from statements.trial_balance($1,$2::date,$3::date,null,$4)',
      [ST, '2027-03-01', '2027-03-31', bl1],
    );
    expect(filtered.reduce((s, r) => s + Math.round(Number(r.debit) * 10000), 0)).toBe(20000 * 10000);
    expect(filtered.reduce((s, r) => s + Math.round(Number(r.debit) * 10000), 0)).toBe(
      filtered.reduce((s, r) => s + Math.round(Number(r.credit) * 10000), 0),
    );
    // Every row drills: the report's lines add up to the row and its running balance ends at the closing.
    for (const r of tb) {
      const rep = await as<{ kind: string; debit: string; credit: string; running: string }>(
        mgr,
        ST,
        'select * from statements.ledger_report($1,$2::date,$3::date,$4)',
        [ST, '2027-03-01', '2027-03-31', r.account_id],
      );
      const lines = rep.filter((l) => l.kind === 'line');
      expect(lines.length).toBeGreaterThan(0);
      expect(lines.reduce((s, l) => s + Math.round(Number(l.debit) * 10000), 0)).toBe(
        Math.round(Number(r.debit) * 10000),
      );
      expect(dec(rep[rep.length - 1]!.running)).toBe(dec(r.closing));
    }
  });

  it('the income statement is exact, with year to date and prior year columns, and runs are logged for reproducibility', async () => {
    const d = await run(mgr, incomeId, '2027-03-01', '2027-03-31');
    expect(d.currency).toBe('SAR');
    expect(amount(d, 'revenue')).toBe('28000');
    expect(amount(d, 'gross_profit')).toBe('28000');
    expect(amount(d, 'staff_costs')).toBe('4000');
    expect(amount(d, 'premises')).toBe('5000.25');
    expect(amount(d, 'net_profit')).toBe('18999.75');
    expect(amount(d, 'net_profit', 'ytd')).toBe('18999.75');
    expect(amount(d, 'net_profit', 'prior_year')).toBe('0');
    expect(d.blockers).toEqual([]);
    expect(d.provisional).toBe(true); // March is still open (5)
    const again = await run(mgr, incomeId, '2027-03-01', '2027-03-31');
    expect(again.rows_hash).toBe(d.rows_hash);
    const logged = await q<{ n: string }>(
      `select count(*)::text as n from statements.run_log where company_id=$1 and definition_key='income' and rows_hash=$2`,
      [ST, d.rows_hash],
    );
    expect(Number(logged[0]!.n)).toBeGreaterThanOrEqual(2);
    // April: the year to date carries March and the period holds April only.
    const apr = await run(mgr, incomeId, '2027-04-01', '2027-04-30');
    expect(amount(apr, 'revenue')).toBe('6000');
    expect(amount(apr, 'revenue', 'ytd')).toBe('34000');
  });

  it('the budget column and its variance come from the approved version', async () => {
    const b = await ok<{ id: string }>(createBudget, admin, { fiscalYear: 2027, name: 'Statements test' });
    const v = await ok<{ id: string }>(createBudgetVersion, admin, {
      budgetId: b.id,
      kind: 'original',
      validFrom: '2027-01-01',
      rateDate: '2027-01-01',
    });
    await ok(saveBudgetLines, admin, {
      versionId: v.id,
      lines: [{ accountId: await account('6200'), periodNo: 3, amount: '4000.00' }],
    });
    await ok(approveBudgetVersion, admin, { versionId: v.id });
    const d = await run(mgr, incomeId, '2027-03-01', '2027-03-31');
    expect(amount(d, 'premises', 'budget')).toBe('4000');
    expect(amount(d, 'premises', 'variance')).toBe('1000.25');
  });

  it('the balance sheet balances without a plug, and a deliberate imbalance is a blocker (2)', async () => {
    const d = await run(mgr, balanceId, '2027-03-01', '2027-03-31');
    expect(amount(d, 'total_assets')).toBe('118999.75'); // bank 86,999.75, prepaid 2,000 and fixed assets 30,000
    expect(amount(d, 'total_assets')).toBe(amount(d, 'total_liabilities_equity'));
    expect(amount(d, 'result_to_date')).toBe('18999.75');
    expect(d.blockers).toEqual([]);
    // An account whose group account no row of the definition covers: the books balance, the statement does not.
    const ga = await q<{ id: string }>(
      `insert into ledger.group_account (company_id, code, name_en, name_ar, type, source) values ($1,'0900','Uncovered','غير مغطى','asset','test') returning id`,
      [ST],
    );
    await q(
      `insert into ledger.account (company_id, code, name_en, name_ar, type, normal_side, group_account_id, cash_flow_category, source)
       values ($1,'0900','Uncovered asset','أصل غير مغطى','asset','debit',$2,'none','test')`,
      [ST, ga[0]!.id],
    );
    await journal('2027-05-03', ['0900', '700.00'], ['1110', '700.00']);
    const bad = await run(mgr, balanceId, '2027-05-01', '2027-05-31');
    expect(bad.blockers.map((b) => b.key).sort()).toEqual(['balance_sheet_imbalance', 'uncovered_accounts']);
    expect(dec(String(bad.blockers.find((b) => b.key === 'balance_sheet_imbalance')!['difference']))).toBe(
      '-700',
    );
    // Nothing was plugged: the totals still differ.
    expect(amount(bad, 'total_assets')).not.toBe(amount(bad, 'total_liabilities_equity'));
  });

  it('the cash flow reconciles to the change in bank and cash with a zero unexplained line (3)', async () => {
    const cf = (
      await as<{ doc: Record<string, unknown> }>(
        mgr,
        ST,
        'select statements.cash_flow($1,$2::date,$3::date) as doc',
        [ST, '2027-03-01', '2027-03-31'],
      )
    )[0]!.doc as {
      profit: string;
      net_change: string;
      actual_change: string;
      unexplained: string;
      opening_cash: string;
      closing_cash: string;
      totals: Record<string, string>;
    };
    expect(dec(cf.profit)).toBe('18999.75');
    expect(dec(cf.totals['operating'])).toBe('-2000');
    expect(dec(cf.totals['investing'])).toBe('-30000');
    expect(dec(cf.totals['financing'])).toBe('100000');
    expect(dec(cf.net_change)).toBe('86999.75');
    expect(dec(cf.actual_change)).toBe('86999.75');
    expect(dec(cf.unexplained)).toBe('0');
    expect(dec(cf.opening_cash)).toBe('0');
    expect(dec(cf.closing_cash)).toBe('86999.75');
    // May: the uncovered account is categorised 'none', so its movement is the unexplained line, never hidden.
    const may = (
      await as<{ doc: { unexplained: string; actual_change: string } }>(
        mgr,
        ST,
        'select statements.cash_flow($1,$2::date,$3::date) as doc',
        [ST, '2027-05-01', '2027-05-31'],
      )
    )[0]!.doc;
    expect(dec(may.actual_change)).toBe('-700');
    expect(dec(may.unexplained)).toBe('-700');
  });

  it('the changed definition marks the comparatives of an earlier run (§5 rule 4) and refuses a formula over a later row', async () => {
    expect(
      await refused(saveStatementDefinition, acct, {
        key: 'income',
        kind: 'income',
        nameEn: 'x',
        nameAr: 'x',
        validFrom: '2027-01-01',
        rows: [{ key: 'a', kind: 'accounts', groupAccounts: ['4%'] }],
        columns: [{ key: 'period', kind: 'period', labelEn: 'P', labelAr: 'ف' }],
      }),
    ).toMatch(/permission/i);
    expect(
      await refused(saveStatementDefinition, mgr, {
        key: 'income',
        kind: 'income',
        nameEn: 'x',
        nameAr: 'x',
        validFrom: '2027-01-01',
        rows: [
          { key: 'a', kind: 'total', formula: '+b' },
          { key: 'b', kind: 'accounts', groupAccounts: ['4%'] },
        ],
        columns: [{ key: 'period', kind: 'period', labelEn: 'P', labelAr: 'ف' }],
      }),
    ).toMatch(/not above it/);
    const v2 = await ok<{ id: string; version: number }>(saveStatementDefinition, mgr, {
      key: 'income',
      kind: 'income',
      nameEn: 'Income statement',
      nameAr: 'قائمة الدخل',
      validFrom: '2027-06-01',
      rows: [
        {
          key: 'revenue',
          kind: 'accounts',
          labelEn: 'Revenue',
          labelAr: 'الإيرادات',
          groupAccounts: ['4%'],
          sign: -1,
        },
        {
          key: 'expenses',
          kind: 'accounts',
          labelEn: 'Expenses',
          labelAr: 'المصروفات',
          groupAccounts: ['5%', '6%'],
        },
        {
          key: 'net_profit',
          kind: 'total',
          labelEn: 'Net profit',
          labelAr: 'صافي الربح',
          formula: '+revenue -expenses',
        },
      ],
      columns: [{ key: 'period', kind: 'period', labelEn: 'Period', labelAr: 'الفترة' }],
    });
    expect(v2.version).toBe(2);
    const d = await run(mgr, v2.id, '2027-03-01', '2027-03-31');
    expect(d.comparatives_marked).toBe(true);
    expect(d.previous_definition_version).toBe(1);
    expect(amount(d, 'net_profit')).toBe('18999.75');
  });

  it('a business line administrator sees statements for their business lines only (7)', async () => {
    expect(await refused(assignBusinessLineScope, acct, { userId: bla.id, businessLineId: bl1 })).toMatch(
      /permission/i,
    );
    await ok(assignBusinessLineScope, mgr, { userId: bla.id, businessLineId: bl1 });
    const d = await run(bla, incomeId, '2027-03-01', '2027-03-31');
    expect(amount(d, 'revenue')).toBe('20000'); // line one only; line two's 8,000 and the untagged costs stay out
    expect(amount(d, 'net_profit')).toBe('20000');
    await expect(
      run(bla, incomeId, '2027-03-01', '2027-03-31', 'company', [null, bl2, null]),
    ).rejects.toThrow(/not assigned/);
    const tb = await as<{ debit: string }>(
      bla,
      ST,
      'select * from statements.trial_balance($1,$2::date,$3::date)',
      [ST, '2027-03-01', '2027-03-31'],
    );
    expect(tb.reduce((s, r) => s + Math.round(Number(r.debit) * 10000), 0)).toBe(20000 * 10000);
    // The accountant has the full right and sees everything.
    expect(amount(await run(acct, incomeId, '2027-03-01', '2027-03-31'), 'revenue')).toBe('28000');
  });
});

describe('the Group context', () => {
  let versionId: string;
  it('one definition gives the company statement and the group statement, net of matched intercompany at dated rates (4)', async () => {
    await q(
      `insert into consol.group_setting (company_id, reporting_currency, closing_rate_type, average_rate_type, translation_reserve_group_account, tolerance, valid_from)
       values ($1,'SAR','month_end','average','3900',1, date '2026-01-01')`,
      [ST],
    );
    await q(
      `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from) values ($1,$2,'full', date '2026-01-01')`,
      [ST, SM],
    );
    const peg = (
      await q<{ rate: string }>(
        `select rate::text from core.exchange_rate_lookup($1,'JOD','SAR', date '2027-04-15','daily')`,
        [ST],
      )
    )[0]!.rate;
    for (const [type, date] of [
      ['month_end', '2027-04-30'],
      ['average', '2027-04-01'],
    ] as const)
      await q(
        `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
         values ($1,$2,'JOD','SAR',$3,$4,'manual','statements test')`,
        [ST, type, date, peg],
      );
    const stCustomer = await partyIn(ST, admin, 'customer', 'JO');
    const smSupplier = await partyIn(SM, smAdmin, 'supplier', 'SA');
    await ok(registerPartnerParty, admin, { memberCompanyId: ST, partnerCompanyId: SM, partyId: stCustomer });
    await ok(registerPartnerParty, admin, { memberCompanyId: SM, partnerCompanyId: ST, partyId: smSupplier });
    const inv = await ok<{ pairId: string }>(issueIntercompanyInvoice, admin, {
      partnerCompanyId: SM,
      issueDate: '2027-04-10',
      currency: 'SAR',
      lines: [
        { description: 'Group recharge', quantity: '1', unitPrice: '1000.00', taxCode: 'sa_vat_standard' },
      ],
    });
    await ok(
      acceptIntercompanyMirror,
      smAdmin,
      {
        pairId: inv.pairId,
        invoiceDate: '2027-04-12',
        accountId: await account('6200', SM),
        taxCode: 'sa_vat_standard',
      },
      SM,
    );
    const v = await as<{ id: string }>(mgr, ST, 'select consol.run($1,$2) as id', [ST, '2027-04-01']);
    versionId = v[0]!.id;

    const company = await run(mgr, incomeId, '2027-04-01', '2027-04-30');
    expect(amount(company, 'revenue')).toBe('7000'); // 6,000 own sales and the 1,000 recharge to the member
    const group = await run(viewer, incomeId, '2027-04-01', '2027-04-30', 'group');
    expect(group.currency).toBe('SAR');
    expect(amount(group, 'revenue')).toBe('6000'); // the recharge is eliminated with its cost
    expect(amount(group, 'premises')).toBe('0');
    expect(group.provisional).toBe(true); // a draft version, until it is signed off
    expect(group.versions?.[0]).toMatchObject({ state: 'draft' });
    expect(group.rates?.length).toBeGreaterThan(0);
    expect(group.rates!.every((r) => r.rate_date)).toBe(true);
    // The group balance sheet balances too, with the reserve in equity.
    const gb = await run(viewer, balanceId, '2027-04-01', '2027-04-30', 'group');
    expect(amount(gb, 'total_assets')).toBe(amount(gb, 'total_liabilities_equity'));
    expect(gb.blockers.filter((b) => b.key === 'balance_sheet_imbalance')).toEqual([]);
  });

  it('a month with no consolidation version is a blocker, and the drill goes group to company and account', async () => {
    const d = await run(viewer, incomeId, '2027-06-01', '2027-06-30', 'group');
    expect(d.blockers.map((b) => b.key)).toContain('missing_consolidation_version');
    const br = await as<{ member_company_id: string; group_account_code: string; amount: string }>(
      viewer,
      ST,
      'select * from statements.group_breakdown($1,$2,$3,$4::date,$5::date)',
      [ST, incomeId, 'revenue', '2027-04-01', '2027-04-30'],
    );
    expect(new Set(br.map((r) => r.member_company_id))).toEqual(new Set([ST, null])); // the company's sales and the elimination entry, which belongs to no company
    expect(br.reduce((s, r) => s + Math.round(Number(r.amount) * 100), 0)).toBe(600000);
    expect(versionId).toBeTruthy();
  });

  it('the group needs its own permission and has no dimension filters', async () => {
    await expect(run(acct, incomeId, '2027-04-01', '2027-04-30', 'group')).rejects.toThrow(/Group context/);
    await expect(
      run(viewer, incomeId, '2027-04-01', '2027-04-30', 'group', [null, bl1, null]),
    ).rejects.toThrow(/Dimension filters/);
  });
});

describe('the month-end close', () => {
  let checklist: string;
  const status = async (user: TestUser = mgr) =>
    (
      await as<{
        s: {
          state: string;
          blockers_open: number;
          progress: { done: number; total: number };
          tasks: Array<{
            key: string;
            state: string;
            accepted_reason?: string;
            accepted_by?: string;
            detail: Record<string, unknown>;
          }>;
          signoffs: unknown[];
        };
      }>(user, ST, 'select statements.close_status($1,$2) as s', [ST, checklist])
    )[0]!.s;

  it('starts a checklist with live checks, and the same month starts one list only', async () => {
    // A bank account nobody has reconciled makes the bank check fail for real.
    await q(
      `insert into bank.account (company_id, code, name_en, name_ar, kind, currency, ledger_account_id, source)
       values ($1,'ST-BANK','Main bank','البنك الرئيسي','bank','SAR',$2,'test')`,
      [ST, await account('1110')],
    );
    const r = await ok<{ checklistId: string }>(startClose, acct, { month: '2027-03' });
    checklist = r.checklistId;
    expect((await ok<{ checklistId: string }>(startClose, acct, { month: '2027-03' })).checklistId).toBe(
      checklist,
    );
    const s = await status();
    expect(s.tasks).toHaveLength(12);
    const t = (k: string) => s.tasks.find((x) => x.key === k)!;
    expect(t('bank_reconciled')).toMatchObject({
      state: 'failed',
      detail: { unreconciled_accounts: ['ST-BANK'] },
    });
    expect(t('trial_balance_balanced').state).toBe('passed');
    expect(t('no_drafts').state).toBe('passed');
    expect(t('accruals_posted').state).toBe('pending');
    expect(s.progress.total).toBe(12);
    expect(s.blockers_open).toBeGreaterThanOrEqual(4);
  });

  it('closing is refused while a check fails unaccepted, and accepting records who and why (5)', async () => {
    expect(await refused(softCloseMonth, mgr, { checklistId: checklist })).toMatch(/Closing is refused/);
    expect(
      await refused(acceptCheck, acct, {
        checklistId: checklist,
        taskKey: 'bank_reconciled',
        reason: 'later',
      }),
    ).toMatch(/permission/i);
    expect(
      await refused(acceptCheck, mgr, { checklistId: checklist, taskKey: 'bank_reconciled', reason: 'x' }),
    ).toBeTruthy();
    await ok(acceptCheck, mgr, {
      checklistId: checklist,
      taskKey: 'bank_reconciled',
      reason: 'Statement arrives on the 3rd',
    });
    const t = (await status()).tasks.find((x) => x.key === 'bank_reconciled')!;
    expect(t).toMatchObject({
      state: 'accepted',
      accepted_reason: 'Statement arrives on the 3rd',
      accepted_by: mgr.id,
    });
    // A passing check cannot be "accepted", and a live check cannot be ticked.
    expect(
      await refused(acceptCheck, mgr, { checklistId: checklist, taskKey: 'no_drafts', reason: 'no need' }),
    ).toMatch(/failing/);
    expect(await refused(markCloseTaskDone, acct, { checklistId: checklist, taskKey: 'no_drafts' })).toMatch(
      /live check/,
    );
    // The three manual tasks are still open, so the month still cannot close.
    expect(await refused(softCloseMonth, mgr, { checklistId: checklist })).toMatch(/Closing is refused/);
    for (const k of ['revaluation_posted', 'accruals_posted', 'budget_variance_reviewed'])
      await ok(markCloseTaskDone, acct, { checklistId: checklist, taskKey: k });
    expect((await status()).blockers_open).toBe(0);
  });

  it('sign-off is per area by the right person, and the close needs every area signed (§5 rule 7)', async () => {
    expect(await refused(signOffArea, dept, { checklistId: checklist, area: 'ledger' })).toMatch(
      /permission/i,
    );
    await ok(softCloseMonth, mgr, { checklistId: checklist });
    expect((await status()).state).toBe('soft_closed');
    expect(
      (
        await q<{ ledger_state: string }>(
          'select ledger_state from ledger.period where company_id=$1 and starts_on=$2::date',
          [ST, '2027-03-01'],
        )
      )[0]!.ledger_state,
    ).toBe('soft_closed');
    expect(await refused(closeMonth, mgr, { checklistId: checklist })).toMatch(/not signed off/);
    for (const area of ['ar', 'ap', 'banks', 'assets'])
      await ok(signOffArea, dept, { checklistId: checklist, area });
    expect(await refused(closeMonth, mgr, { checklistId: checklist })).toMatch(/not signed off/);
    await ok(signOffArea, mgr, { checklistId: checklist, area: 'ledger' });
    await ok(signOffArea, mgr, { checklistId: checklist, area: 'tax' });
    expect(await refused(signOffArea, mgr, { checklistId: checklist, area: 'tax' })).toBeTruthy();
    await ok(closeMonth, mgr, { checklistId: checklist });
    const s = await status();
    expect(s.state).toBe('closed');
    expect(s.signoffs).toHaveLength(6);
    expect(s.progress.done).toBe(12);
    const period = (
      await q<Record<string, string>>(
        'select ledger_state, ar_state, ap_state, assets_state, banks_state from ledger.period where company_id=$1 and starts_on=$2::date',
        [ST, '2027-03-01'],
      )
    )[0]!;
    expect(Object.values(period).every((v) => v === 'closed')).toBe(true);
    // The books are closed for March, and the closed checklist cannot be edited, even by the service role.
    await expect(journal('2027-03-28', ['6200', '10.00'], ['1110', '10.00'])).rejects.toThrow();
    await expect(
      q(`update statements.checklist_task set state='failed' where checklist_id=$1`, [checklist]),
    ).rejects.toThrow(/closed month/);
    await expect(q(`update statements.checklist set state='open' where id=$1`, [checklist])).rejects.toThrow(
      /closed checklist/,
    );
  });

  it('a statement over a closed period is final, not provisional or soft-closed', async () => {
    const d = await run(mgr, incomeId, '2027-03-01', '2027-03-31');
    expect(d.provisional).toBe(false);
    expect(d.soft_closed).toBe(false);
    expect(amount(d, 'net_profit')).toBe('18999.75');
  });

  it('the pack prints in Arabic, English and both, with the right direction and sign-off names (6)', async () => {
    const packOf = (languages: string) =>
      ok<{ id: string; hash: string; provisional: boolean; html: string }>(issuePack, mgr, {
        from: '2027-03-01',
        to: '2027-03-31',
        languages,
      });
    const en = await packOf('en');
    const ar = await packOf('ar');
    const both = await packOf('both');
    expect(en.html).toContain('dir="ltr"');
    expect(en.html).not.toContain('dir="rtl"');
    expect(en.html).toContain('Income statement');
    expect(en.html).toContain('86,999.75'); // the cash flow's closing cash, exact and grouped
    expect(ar.html).toContain('dir="rtl"');
    expect(ar.html).not.toContain('Income statement');
    expect(ar.html).toContain('قائمة الدخل');
    expect(both.html).toContain('lang="en" dir="ltr"');
    expect(both.html).toContain('lang="ar" dir="rtl"');
    // Logical CSS only, and no colour literals.
    for (const p of [en, ar, both]) {
      expect(p.html).not.toMatch(/(?:margin|padding|border)-(?:left|right)|text-align:\s*(?:left|right)/);
      expect(p.html).not.toMatch(/[^&]#[0-9a-fA-F]{3,8}\b/);
      expect(p.provisional).toBe(false);
      expect(p.html).toContain('st-mgr'); // the finance manager's display name signs the ledger area
    }
    expect(new Set([en.hash, ar.hash, both.hash]).size).toBe(3);
    expect(
      (
        await q<{ n: string }>('select count(*)::text as n from statements.pack where company_id=$1', [ST])
      )[0]!.n,
    ).toBe('3');
    // An open month is marked provisional on the pack.
    const open = await ok<{ provisional: boolean; html: string }>(issuePack, mgr, {
      from: '2027-04-01',
      to: '2027-04-30',
      languages: 'en',
    });
    expect(open.provisional).toBe(true);
    expect(open.html).toContain('Provisional');
  });
});

describe('isolation between companies (8)', () => {
  it('another company cannot run, read or change statements, checklists or packs', async () => {
    await expect(
      run(outsider, incomeId, '2027-03-01', '2027-03-31', 'company', [null, null, null], ST),
    ).rejects.toThrow();
    await expect(
      as(outsider, OTHER, 'select statements.trial_balance($1,$2::date,$3::date)', [
        ST,
        '2027-03-01',
        '2027-03-31',
      ]),
    ).rejects.toThrow();
    await expect(
      as(outsider, OTHER, 'select statements.cash_flow($1,$2::date,$3::date)', [
        ST,
        '2027-03-01',
        '2027-03-31',
      ]),
    ).rejects.toThrow();
    for (const t of [
      'definition',
      'def_row',
      'def_column',
      'run_log',
      'checklist_template',
      'checklist',
      'checklist_task',
      'signoff',
      'pack_template',
      'pack',
      'business_line_scope',
    ]) {
      const mine = await q<{ n: string }>(
        `select count(*)::text as n from statements.${t} where company_id=$1`,
        [ST],
      );
      expect(Number(mine[0]!.n), `${t} has rows for the test company`).toBeGreaterThan(0);
      const seen = await as<{ n: string }>(
        outsider,
        OTHER,
        `select count(*)::text as n from statements.${t} where company_id=$1`,
        [ST],
      );
      expect(seen[0]!.n, `${t} must be invisible to another company`).toBe('0');
    }
    expect(await refused(startClose, outsider, { month: '2027-05' }, ST)).toBeTruthy();
    expect(await refused(issuePack, outsider, { from: '2027-03-01', to: '2027-03-31' }, ST)).toBeTruthy();
  });
});
