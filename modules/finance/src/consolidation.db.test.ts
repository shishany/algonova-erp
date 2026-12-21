import { provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { postManualJournal, provisionFinance } from './index';

// Consolidation, first slice (design/modules/consolidation.md §3.4-§3.7, §10). Run after `pnpm db:reset`.
// Real intercompany mirroring, matching and elimination (§10 #2, #3, #7) are out of this slice: they need
// payables, which is not built yet (see the migration's own note).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

let manager: TestUser; // finance_manager of the parent (SA): can run, cannot sign off
let signer: TestUser; // holds the owner-granted consol_signoff template
let jordanAdmin: TestUser; // company_administrator of Jordan only, no access to SA
let jordanManager: TestUser; // finance_manager of Jordan: can call consol.run(Jordan, ...), which has no group_setting

const account = async (code: string, company: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;

const post = async (user: TestUser, company: string, entryDate: string) => {
  const [cash, rent] = [await account('1100', company), await account('6200', company)];
  const r = await executeCommand(pool(), postManualJournal, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    channel: 'test',
    input: {
      entryDate,
      reason: 'consolidation test fixture',
      lines: [
        { accountId: rent, debit: '1000.00' },
        { accountId: cash, credit: '1000.00' },
      ],
    },
  });
  if (!r.ok) throw new Error(`postManualJournal: ${r.code}: ${r.message}`);
};

// A third member with a base currency that has no company rate AND no peg path (SAR, JOD and OMR are all
// pegged to USD, so a JOD/SAR pair never truly runs out of a rate — `core.exchange_rate_lookup`'s own
// cross-via-USD-peg fallback always resolves it). KWD has no peg seeded, so this is the only honest way to
// make a rate genuinely missing.
const kwCompany = randomUUID();

beforeAll(async () => {
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
  // No parent_company_id: consol.group_overview walks that column (a simplified, different view, see its own
  // migration), not consol.perimeter_company, so a child of SA here would also show up as a fourth company in
  // group.db.test.ts's unrelated assertion. The formal Group perimeter below is the only link this test needs.
  await q(
    `insert into core.company
       (id, code, name_en, name_ar, legal_name_en, legal_name_ar, country, base_currency, default_language, source)
     values ($1,'ALG-KW','Algonova — Kuwait (test)','Algonova — الكويت (اختبار)','Algonova Kuwait (test)',
             'Algonova الكويت (اختبار)','KW','KWD','ar','consolidation test')`,
    [kwCompany],
  );
  await q('select core.copy_role_template($1, t.code) from core.role_template t', [kwCompany]);
  await provisionMasterdataSeries(adminPool(), kwCompany);
  await provisionFinance(adminPool(), kwCompany);
  const kwManager = await createUser({
    label: 'c5-kw-mgr',
    memberships: [{ company: kwCompany, roles: ['finance_manager'] }],
  });
  await q(
    `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from)
     values ($1,$2,'full', date '2026-01-01')`,
    [COMPANY.sa, kwCompany],
  );
  // Dated after every other test's period end (July, not March/May/June), so only the missing-rate test
  // below sees a nonzero KWD balance; earlier runs see nothing to translate for this member.
  await post(kwManager, kwCompany, '2027-07-05');

  manager = await createUser({
    label: 'c5-mgr',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  signer = await createUser({
    label: 'c5-signer',
    memberships: [{ company: COMPANY.sa, roles: ['consol_signoff'] }],
  });
  jordanAdmin = await createUser({
    label: 'c5-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  jordanManager = await createUser({
    label: 'c5-jordan-mgr',
    memberships: [{ company: COMPANY.jo, roles: ['finance_manager'] }],
  });

  await q(
    `insert into consol.group_setting
       (company_id, reporting_currency, closing_rate_type, average_rate_type, translation_reserve_group_account, valid_from)
     select $1,'SAR','month_end','average','9900', date '2026-01-01'
      where not exists (select 1 from consol.group_setting where company_id=$1)`,
    [COMPANY.sa],
  );
  await q(
    `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from)
     select $1,$2,'full', date '2026-01-01'
      where not exists (select 1 from consol.perimeter_company where company_id=$1 and member_company_id=$2)`,
    [COMPANY.sa, COMPANY.jo],
  );

  // Distinct closing and average rates so a translated line can be told apart by which one it used.
  for (const [type, date, rate] of [
    ['month_end', '2027-03-31', '5.3000000'],
    ['average', '2027-03-01', '5.2500000'],
    ['month_end', '2027-05-31', '5.3200000'],
    ['average', '2027-05-01', '5.2700000'],
    ['month_end', '2027-06-30', '5.3500000'],
    ['average', '2027-06-01', '5.3100000'],
    // deliberately no rate at all for 2027-07, to exercise the missing-rate case below
  ] as const) {
    await q(
      `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
       values ($1,$2,'JOD','SAR',$3,$4,'manual','consolidation test')`,
      [COMPANY.sa, type, date, rate],
    );
  }

  await post(manager, COMPANY.sa, '2027-03-15');
  await post(jordanManager, COMPANY.jo, '2027-03-15');
  await post(jordanManager, COMPANY.jo, '2027-06-15');
});

describe('consolidation', () => {
  it('refuses a run from someone without consol.run.execute at the parent (8)', async () => {
    await expect(
      as(jordanAdmin, COMPANY.jo, 'select consol.run($1, $2) as id', [COMPANY.sa, '2027-03-01']),
    ).rejects.toThrow();
  });

  it('stops when the group is not configured for the period', async () => {
    await expect(
      as(jordanManager, COMPANY.jo, 'select consol.run($1, $2) as id', [COMPANY.jo, '2027-03-01']),
    ).rejects.toThrow(/not configured/);
  });

  it('translates each member company at the right rate and balances through a single reserve line (5)', async () => {
    const [row] = await as<{ id: string }>(manager, COMPANY.sa, 'select consol.run($1, $2) as id', [
      COMPANY.sa,
      '2027-03-01',
    ]);
    const versionId = row!.id;

    const version = (
      await q<{ state: string; forced: boolean; period: string }>(
        'select state, forced, period::text as period from consol.version where id=$1',
        [versionId],
      )
    )[0]!;
    expect(version.state).toBe('draft');
    expect(version.forced).toBe(false);

    const lines = await q<{
      member: string | null;
      kind: string;
      code: string;
      debit: string;
      credit: string;
      rate: string | null;
    }>(
      `select e.member_company_id as member, e.kind, l.group_account_code as code, l.debit::text, l.credit::text, l.source_rate::text as rate
         from consol.line l join consol.entry e on e.id = l.entry_id
        where e.version_id = $1 order by e.kind, e.member_company_id, l.group_account_code`,
      [versionId],
    );

    // SA is the reporting company: its own figures translate at rate 1.
    const saCash = lines.find((l) => l.member === COMPANY.sa && l.code === '1100')!;
    expect(saCash.rate).toBe('1.000000000');

    // Jordan's asset line used the closing (month_end) rate; its expense line used the average rate.
    const joCash = lines.find((l) => l.member === COMPANY.jo && l.code === '1100')!;
    const joRent = lines.find((l) => l.member === COMPANY.jo && l.code === '6200')!;
    expect(Number(joCash.rate)).toBeCloseTo(5.3, 6);
    expect(Number(joRent.rate)).toBeCloseTo(5.25, 6);

    // The reserve is the only line that is not a straight per-account translation, and the whole version balances.
    const reserve = lines.filter((l) => l.kind === 'reserve');
    expect(reserve).toHaveLength(1);
    expect(reserve[0]!.code).toBe('9900');
    const totalDebit = lines.reduce((s, l) => s + Number(l.debit), 0);
    const totalCredit = lines.reduce((s, l) => s + Number(l.credit), 0);
    expect(totalDebit).toBeCloseTo(totalCredit, 2);
  });

  it('a missing rate stops the run', async () => {
    await expect(
      as(manager, COMPANY.sa, 'select consol.run($1, $2) as id', [COMPANY.sa, '2027-07-01']),
    ).rejects.toThrow(/rate/);
  });

  it('records who forced a run and why, and refuses a force with no reason (7)', async () => {
    await expect(
      as(manager, COMPANY.sa, 'select consol.run($1, $2, true, null) as id', [COMPANY.sa, '2027-06-01']),
    ).rejects.toThrow();

    const [row] = await as<{ id: string }>(manager, COMPANY.sa, 'select consol.run($1, $2, true, $3) as id', [
      COMPANY.sa,
      '2027-06-01',
      'rate not final yet',
    ]);
    const version = (
      await q<{ forced: boolean; force_reason: string }>(
        'select forced, force_reason from consol.version where id=$1',
        [row!.id],
      )
    )[0]!;
    expect(version.forced).toBe(true);
    expect(version.force_reason).toBe('rate not final yet');
  });

  it('sign-off makes a version final and immutable; only a draft can be signed off (6, 10)', async () => {
    const [row] = await as<{ id: string }>(manager, COMPANY.sa, 'select consol.run($1, $2) as id', [
      COMPANY.sa,
      '2027-05-01',
    ]);
    const versionId = row!.id;

    await expect(
      as(manager, COMPANY.sa, 'select consol.sign_off($1, $2)', [COMPANY.sa, versionId]),
    ).rejects.toThrow(); // the finance manager runs; only the owner-granted signer signs off

    await as(signer, COMPANY.sa, 'select consol.sign_off($1, $2)', [COMPANY.sa, versionId]);
    const final = (
      await q<{ state: string }>('select state from consol.version where id=$1', [versionId])
    )[0]!;
    expect(final.state).toBe('final');

    await expect(
      as(signer, COMPANY.sa, 'select consol.sign_off($1, $2)', [COMPANY.sa, versionId]),
    ).rejects.toThrow(/draft/);
    await expect(
      q('update consol.version set force_reason = $1 where id = $2', ['tampered', versionId]),
    ).rejects.toThrow(); // immutable even for a raw admin write, not only through the app

    // A re-run creates the next version and keeps the earlier one; signing the new one off supersedes the old.
    const [row2] = await as<{ id: string }>(manager, COMPANY.sa, 'select consol.run($1, $2) as id', [
      COMPANY.sa,
      '2027-05-01',
    ]);
    const version2 = (
      await q<{ number: number }>('select number from consol.version where id=$1', [row2!.id])
    )[0]!;
    expect(version2.number).toBe(2);
    await as(signer, COMPANY.sa, 'select consol.sign_off($1, $2)', [COMPANY.sa, row2!.id]);
    const superseded = (
      await q<{ state: string }>('select state from consol.version where id=$1', [versionId])
    )[0]!;
    expect(superseded.state).toBe('superseded');
  });

  it('keeps the group tables isolated per company (8)', async () => {
    const own = await as<{ n: string }>(
      jordanAdmin,
      COMPANY.jo,
      'select count(*)::text as n from consol.version',
    );
    expect(own[0]!.n).toBe('0');
  });
});
