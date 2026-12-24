import { provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { postManualJournal, provisionFinance, reverseJournal } from './index';

// Phase 05 · part 13: the two fixes to consol.run (found in part 11), against the real migrated database
// (`pnpm db:reset`, `pnpm db:finance`). A SAR parent and a JOD member of the test's own make every figure exact, and
// new companies in every run let the file run twice. Rates are dated and chosen apart so each line can be told by the
// rate it used: JOD to SAR average 5.10 (February), 5.20 (March); month end 5.15 (February), 5.40 (March).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

const P = randomUUID(); // the parent, SAR
const M = randomUUID(); // a member, JOD
const TAG = randomUUID().slice(0, 6).toUpperCase();

type Cmd = Parameters<typeof executeCommand>[1];
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string): Promise<T> {
  const r = await executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const account = async (code: string, company: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
const dec = (s: string | null | undefined) =>
  (s ?? '').includes('.') ? (s ?? '').replace(/0+$/, '').replace(/\.$/, '') : (s ?? '');

let mgrP: TestUser;
let mgrM: TestUser;
let viewer: TestUser;
let balanceId: string;
let incomeId: string;

async function journal(
  user: TestUser,
  company: string,
  date: string,
  debit: [string, string],
  credit: [string, string],
) {
  return ok<{ id: string }>(
    postManualJournal,
    user,
    {
      entryDate: date,
      reason: 'consolidation run test fixture',
      lines: [
        { accountId: await account(debit[0], company), debit: debit[1] },
        { accountId: await account(credit[0], company), credit: credit[1] },
      ],
    },
    company,
  );
}

type Doc = {
  rows: Array<{ key: string; amounts: Record<string, string | null> }>;
  blockers: Array<{ key: string }>;
};
const stmt = (def: string, from: string, to: string) =>
  as<{ doc: Doc }>(viewer, P, `select statements.run($1,$2,$3::date,$4::date,'group') as doc`, [
    P,
    def,
    from,
    to,
  ]).then((r) => r[0]!.doc);
const amount = (d: Doc, row: string) => dec(d.rows.find((r) => r.key === row)?.amounts['period']);

/** Net (debit less credit) of a version by group account code, in the reporting currency. */
const net = async (versionId: string, code: string, kind?: string) =>
  dec(
    (
      await q<{ n: string }>(
        `select coalesce(sum(l.debit - l.credit), 0)::text as n
           from consol.line l join consol.entry e on e.id = l.entry_id
          where e.version_id = $1 and l.group_account_code = $2 and ($3::text is null or e.kind = $3)`,
        [versionId, code, kind ?? null],
      )
    )[0]!.n,
  );
const runConsol = async (period: string) =>
  (await as<{ id: string }>(mgrP, P, 'select consol.run($1,$2) as id', [P, period]))[0]!.id;

beforeAll(async () => {
  for (const [id, code, cur, country] of [
    [P, `ALG-P${TAG}`, 'SAR', 'SA'],
    [M, `ALG-J${TAG}`, 'JOD', 'JO'],
  ] as const) {
    await q(
      `insert into core.company (id, code, name_en, name_ar, legal_name_en, legal_name_ar, country, base_currency, default_language, source)
       values ($1,$2,$3,$4,$3,$4,$5,$6,'ar','consolidation run test')`,
      [id, code, `Consolidation run test ${code}`, `اختبار التوحيد ${code}`, country, cur],
    );
    await q('select core.copy_role_template($1, t.code) from core.role_template t', [id]);
    await provisionMasterdataSeries(adminPool(), id);
    await provisionFinance(adminPool(), id);
  }
  mgrP = await createUser({ label: 'cr-mgr', memberships: [{ company: P, roles: ['finance_manager'] }] });
  mgrM = await createUser({ label: 'cr-mgr-m', memberships: [{ company: M, roles: ['finance_manager'] }] });
  viewer = await createUser({ label: 'cr-view', memberships: [{ company: P, roles: ['group_viewer'] }] });
  await q(
    `insert into consol.group_setting (company_id, reporting_currency, closing_rate_type, average_rate_type, translation_reserve_group_account, tolerance, valid_from)
     values ($1,'SAR','month_end','average','3900',1, date '2026-01-01')`,
    [P],
  );
  await q(
    `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from) values ($1,$2,'full', date '2026-01-01')`,
    [P, M],
  );
  for (const [type, date, rate] of [
    ['average', '2027-02-01', '5.1000000'],
    ['month_end', '2027-02-28', '5.1500000'],
    ['average', '2027-03-01', '5.2000000'],
    ['month_end', '2027-03-31', '5.4000000'],
  ] as const)
    await q(
      `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
       values ($1,$2,'JOD','SAR',$3,$4,'manual','consolidation run test')`,
      [P, type, date, rate],
    );
  balanceId = (
    await q<{ id: string }>(
      `select id from statements.definition where company_id=$1 and key='balance_sheet'`,
      [P],
    )
  )[0]!.id;
  incomeId = (
    await q<{ id: string }>(`select id from statements.definition where company_id=$1 and key='income'`, [P])
  )[0]!.id;

  // The parent (SAR): capital 20,000 and sales 5,000 in February.
  await journal(mgrP, P, '2027-02-01', ['1110', '20000.00'], ['3100', '20000.00']);
  await journal(mgrP, P, '2027-02-10', ['1110', '5000.00'], ['4100', '5000.00']);
  // The member (JOD): capital 10,000 and sales 2,000 in February; sales 1,000 and rent 300 in March; and a
  // sale of 700 in March that is reversed on the same day, so it and its reversal must net to nothing.
  await journal(mgrM, M, '2027-02-01', ['1110', '10000.00'], ['3100', '10000.00']);
  await journal(mgrM, M, '2027-02-15', ['1110', '2000.00'], ['4100', '2000.00']);
  await journal(mgrM, M, '2027-03-10', ['1110', '1000.00'], ['4100', '1000.00']);
  const wrong = await journal(mgrM, M, '2027-03-12', ['1110', '700.00'], ['4100', '700.00']);
  await ok(reverseJournal, mgrM, { entryId: wrong.id, reason: 'posted in error' }, M);
  await journal(mgrM, M, '2027-03-20', ['6200', '300.00'], ['1110', '300.00']);
});

describe('consol.run counts reversed entries (part 11, defect 1)', () => {
  it('a reversed original and its reversal net to zero in the consolidation ledger', async () => {
    const v = await runConsol('2027-03-01');
    // March revenue of the member is the 1,000 sale only (700 and its reversal cancel): 1,000 x 5.20 average.
    expect(await net(v, '4100', 'translated')).toBe('-5200');
    // It is not the old figure, which counted the reversal alone: (1,000 - 700) x 5.20 = 1,560 credit.
    expect(await net(v, '4100', 'translated')).not.toBe('-1560');
    // The rent of the month at the same average rate.
    expect(await net(v, '6200', 'translated')).toBe('1560');
    // The company's own statement of the member agrees: March revenue is 1,000 in its currency.
    const company = await as<{ doc: Doc }>(
      mgrM,
      M,
      `select statements.run($1,$2,'2027-03-01'::date,'2027-03-31'::date,'company') as doc`,
      [
        M,
        (
          await q<{ id: string }>(
            `select id from statements.definition where company_id=$1 and key='income'`,
            [M],
          )
        )[0]!.id,
      ],
    );
    expect(amount(company[0]!.doc, 'revenue')).toBe('1000');
  });
});

describe('consol.run carries the result of earlier months (part 11, defect 2)', () => {
  it('the translation reserve holds only the genuine rate difference, and the balance sheet shows the profit', async () => {
    const feb = await runConsol('2027-02-01');
    const mar = await runConsol('2027-03-01');
    // February's own version carries nothing (it is the first month).
    expect((await q(`select 1 from consol.entry where version_id=$1 and kind='carried'`, [feb])).length).toBe(
      0,
    );
    // March carries February's sales of the member at February's average rate (2,000 x 5.10) and of the parent (5,000 x 1).
    expect(await net(mar, '4100', 'carried')).toBe('-15200');
    // The reserve: member assets 12,700 x 5.40 = 68,580 and rent 1,560 on the debit side; capital 54,000, March sales
    // 5,200 and carried sales 10,200 on the credit side; the difference of 740 is the rate difference between
    // the months' average rates and the closing rate, and nothing else.
    expect(await net(mar, '3900', 'reserve')).toBe('-740');
    // February alone: capital at 5.15, sales at 5.10: 2,000 x (5.15 - 5.10) = 100 of rate difference.
    expect(await net(feb, '3900', 'reserve')).toBe('-100');
    // Every version still balances.
    for (const id of [feb, mar]) {
      const [t] = await q<{ d: string; c: string }>(
        `select sum(l.debit)::text d, sum(l.credit)::text c from consol.line l join consol.entry e on e.id = l.entry_id where e.version_id=$1`,
        [id],
      );
      expect(dec(t!.d)).toBe(dec(t!.c));
    }
    // The group balance sheet for March: profit and loss to date is the whole result (5,000 + 2,000 x 5.10 + the
    // month's 5,200 less 1,560 = 18,840), not the month's alone; the reserve line holds the 740.
    const gb = await stmt(balanceId, '2027-03-01', '2027-03-31');
    expect(amount(gb, 'result_to_date')).toBe('18840');
    expect(amount(gb, 'total_assets')).toBe(amount(gb, 'total_liabilities_equity'));
    expect(gb.blockers.filter((b) => b.key === 'balance_sheet_imbalance')).toEqual([]);
    // The group income statement of February to March counts each month once: the carried lines are never movement.
    const gi = await stmt(incomeId, '2027-02-01', '2027-03-31');
    expect(amount(gi, 'revenue')).toBe('20400'); // 5,000 + 10,200 (February) + 5,200 (March)
    const mi = await stmt(incomeId, '2027-03-01', '2027-03-31');
    expect(amount(mi, 'revenue')).toBe('5200');
  });
});
