import { provisionFinance } from '@algonova/finance';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  applyImportJob,
  cancelImportJob,
  createImportJob,
  dryRunImportJob,
  importReport,
  loadOpeningBalances,
  purgeExpiredImportData,
  validateImportJob,
} from './index';

// Acceptance checks of data-import.md §10 for the first slice. Run after `pnpm db:reset` and the engine, operations and
// finance provisioning (`pnpm db:fresh`). Names are random so reruns do not meet each other's parties.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let staff: TestUser;
let jordan: TestUser;
const tag =
  randomUUID()
    .replaceAll(/[^a-f]/g, '')
    .slice(0, 8) || 'abcdefab';
let categoryCode: string;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, input: unknown, user: TestUser = admin): Promise<T> {
  const r = await exec(cmd, user, input);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const refused = async (cmd: unknown, input: unknown, user: TestUser = admin) => {
  const r = await exec(cmd, user, input);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? '' : r.message;
};
const seed = Math.floor(Math.random() * 1e9);
const word = (n: number) =>
  String.fromCharCode(
    ...Array.from(
      { length: 10 },
      (_, i) => 97 + ((n * 7 + i * 3 + seed * (i + 1) * 31 + Math.floor(seed / (i + 3))) % 26),
    ),
  );
const header = 'external_id,kind,name_en,name_ar,country,language,roles,vat';
const partyFile = (rows: string[]) => [header, ...rows].join('\n');
const partyCount = async () =>
  Number(
    (
      await q<{ n: string }>('select count(*) as n from masterdata.party where company_id=$1 and source=$2', [
        COMPANY.sa,
        `t${tag}`,
      ])
    )[0]!.n,
  );

async function run(content: string, mode = 'create_or_update', entity = 'masterdata.party') {
  const job = await ok<{ jobId: string }>(createImportJob, {
    entity,
    mode,
    fileName: 'f.csv',
    content,
    srcSystem: `t${tag}`,
  });
  const v = await ok<Record<string, unknown>>(validateImportJob, { jobId: job.jobId });
  return { jobId: job.jobId, v };
}

beforeAll(async () => {
  await provisionFinance(adminPool(), COMPANY.sa, [2026, 2027, 2028]);
  admin = await createUser({
    label: 'imp-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  staff = await createUser({
    label: 'imp-staff',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  jordan = await createUser({
    label: 'imp-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  categoryCode = `IMP${tag}`.toUpperCase();
  await q(
    "insert into masterdata.product_category (company_id, code, name_en, name_ar, base_unit, tax_category, is_sold) values ($1,$2,'Import test','اختبار','E48','standard',true)",
    [COMPANY.sa, categoryCode],
  );
});

describe('importing parties', () => {
  const e1 = `E1-${tag}`;
  const e2 = `E2-${tag}`;
  const e3 = `E3-${tag}`;
  it('validate and dry run write nothing; apply creates only the good rows; the report lists the bad one in both languages', async () => {
    const file = partyFile([
      `${e1},organisation,Imp ${word(1)} Trading,شركة 1,SA,en,customer,`,
      `${e2},organisation,Imp ${word(2)} Supply,شركة 2,SA,,supplier,`,
      `${e3},thing,,,SAU,,king,`,
      `${e1},organisation,Imp ${word(1)} Trading,شركة 1,SA,en,customer,`,
    ]);
    const { jobId, v } = await run(file);
    expect(v).toMatchObject({ read: 4, valid: 2, rejected: 2 });
    expect(v.assumptions).toEqual({ language_assumed: 1 });
    expect(await partyCount()).toBe(0);
    const dry = await ok<Record<string, number>>(dryRunImportJob, { jobId });
    expect(dry).toMatchObject({ would_create: 2, rejected: 2 });
    expect(await partyCount()).toBe(0);
    const done = await ok<Record<string, number>>(applyImportJob, { jobId });
    expect(done).toMatchObject({ read: 4, created: 2, updated: 0, rejected: 2 });
    expect(await partyCount()).toBe(2);
    const report = await importReport(pool(), actorFor(admin), COMPANY.sa, jobId);
    expect(report.csv).toContain('duplicate_in_file');
    expect(report.csv).toContain('الاسم'.slice(0, 0) + 'المعرف الخارجي');
    expect(report.csv).toContain('A name in English or Arabic is required');
    const history = await q<{ n: string }>(
      "select count(*) as n from audit.command_log where company_id=$1 and command='masterdata.party.create' and channel='import'",
      [COMPANY.sa],
    );
    expect(Number(history[0]!.n)).toBeGreaterThanOrEqual(2);
  });

  it('running the same file again creates nothing and skips every unchanged row; one changed cell updates that record only', async () => {
    const lines = [
      `${e1},organisation,Imp ${word(1)} Trading,شركة 1,SA,en,customer,`,
      `${e2},organisation,Imp ${word(2)} Supply,شركة 2,SA,,supplier,`,
    ];
    const again = await run(partyFile(lines));
    expect(again.v).toMatchObject({ skipped_unchanged: 2, valid: 0 });
    const done = await ok<Record<string, number>>(applyImportJob, { jobId: again.jobId });
    expect(done).toMatchObject({ created: 0, updated: 0, skipped: 2 });
    const changed = await run(
      partyFile([`${e1},organisation,Imp ${word(1)} Trading Renamed,شركة 1,SA,en,customer,`, lines[1]!]),
    );
    expect(changed.v).toMatchObject({ valid: 1, skipped_unchanged: 1 });
    const r = await ok<Record<string, number>>(applyImportJob, { jobId: changed.jobId });
    expect(r).toMatchObject({ created: 0, updated: 1, skipped: 1 });
    expect(await partyCount()).toBe(2);
  });

  it('create only refuses a row that exists; update only refuses one that does not', async () => {
    const created = await run(
      partyFile([`${e1},organisation,Imp ${word(1)} Trading Renamed,شركة 1,SA,en,customer,`]),
      'create_only',
    );
    expect(created.v).toMatchObject({ rejected: 1 });
    const missing = await run(
      partyFile([`NEW-${tag},organisation,Imp ${word(9)} Other,شركة 9,SA,en,customer,`]),
      'update_only',
    );
    expect(missing.v).toMatchObject({ rejected: 1 });
    await ok(cancelImportJob, { jobId: missing.jobId });
  });

  it('refuses a spreadsheet, a missing required column and a user without the import right', async () => {
    expect(
      await refused(createImportJob, { entity: 'masterdata.party', fileName: 'f.xlsx', content: 'x' }),
    ).toContain('csv');
    expect(
      await refused(createImportJob, {
        entity: 'masterdata.party',
        fileName: 'f.csv',
        content: 'name_en\nA',
      }),
    ).toContain('external_id');
    expect(
      await refused(
        createImportJob,
        { entity: 'masterdata.party', fileName: 'f.csv', content: partyFile([]) },
        staff,
      ),
    ).toMatch(/permission/i);
  });
});

describe('importing products', () => {
  it('resolves the category by code and never creates a missing one', async () => {
    const h = 'external_id,kind,category_code,name_en,base_unit,tax_category';
    const { jobId, v } = await run(
      [
        h,
        `P1-${tag},service,${categoryCode},Imp service ${word(3)},E48,standard`,
        `P2-${tag},service,NOPE${tag},Imp other ${word(4)},E48,standard`,
      ].join('\n'),
      'create_or_update',
      'masterdata.product',
    );
    expect(v).toMatchObject({ valid: 1, rejected: 1 });
    const done = await ok<Record<string, number>>(applyImportJob, { jobId });
    expect(done).toMatchObject({ created: 1, rejected: 1 });
    const report = await importReport(pool(), actorFor(admin), COMPANY.sa, jobId);
    expect(report.csv).toContain('unknown_reference');
  });
});

describe('retention', () => {
  it('purges the raw file and staged values after the retention date and keeps counts and links', async () => {
    const { jobId } = await run(
      partyFile([`R1-${tag},organisation,Imp ${word(5)} Retain,شركة 5,SA,en,customer,`]),
    );
    await ok(applyImportJob, { jobId });
    const job = (
      await q<{ purge_after: string; counts: unknown }>(
        'select purge_after::text, counts from integration.import_job where id=$1',
        [jobId],
      )
    )[0]!;
    const days = Number(
      (
        await q<{ v: number }>(
          "select integration.config_int('import.retention_days', core.business_date()) as v",
        )
      )[0]!.v,
    );
    expect(days).toBe(90);
    const expected = (await q<{ d: string }>('select (core.business_date() + 90)::text as d'))[0]!.d;
    expect(job.purge_after).toBe(expected);
    expect(await purgeExpiredImportData(pool(), '2026-12-25')).toBeGreaterThanOrEqual(0);
    const before = await q<{ content: string | null }>(
      'select content from integration.import_file where job_id=$1',
      [jobId],
    );
    expect(before[0]!.content).not.toBeNull();
    await purgeExpiredImportData(pool(), expected);
    const file = await q<{ content: string | null; purged_at: string | null }>(
      'select content, purged_at from integration.import_file where job_id=$1',
      [jobId],
    );
    expect(file[0]).toMatchObject({ content: null });
    expect(file[0]!.purged_at).not.toBeNull();
    const rowsLeft = await q<{ raw: unknown; normalised: unknown }>(
      'select raw, normalised from integration.import_row where job_id=$1',
      [jobId],
    );
    expect(rowsLeft.every((r) => r.raw === null && r.normalised === null)).toBe(true);
    expect(
      (
        await q<{ counts: { created: number } }>('select counts from integration.import_job where id=$1', [
          jobId,
        ])
      )[0]!.counts.created,
    ).toBe(1);
    expect(
      (
        await q<{ n: string }>('select count(*) as n from integration.import_link where last_job_id=$1', [
          jobId,
        ])
      )[0]!.n,
    ).toBe('1');
  });
});

describe('opening balances', () => {
  const day = `2028-${String(1 + Math.floor(Math.random() * 12)).padStart(2, '0')}-${String(1 + Math.floor(Math.random() * 28)).padStart(2, '0')}`;
  const line = async (code: string) => code;
  it('refuses an unbalanced file whole, loads a balanced one as one entry per currency and refuses a repeat', async () => {
    void line;
    const bad = {
      entryDate: day,
      lines: [
        { accountCode: '1300', debit: '100.00' },
        { accountCode: '1110', credit: '90.00' },
      ],
    };
    expect(await refused(loadOpeningBalances, bad)).toMatch(/differ by 10/);
    expect(
      (
        await q<{ n: string }>('select count(*) as n from integration.opening_entry where entry_date=$1', [
          day,
        ])
      )[0]!.n,
    ).toBe('0');
    const good = {
      entryDate: day,
      lines: [
        { accountCode: '1300', debit: '100.00' },
        { accountCode: '1110', credit: '100.00' },
      ],
    };
    const r = await ok<{ entries: { currency: string; entryId: string }[] }>(loadOpeningBalances, good);
    expect(r.entries).toHaveLength(1);
    expect(await refused(loadOpeningBalances, good)).toMatch(/already loaded/);
    expect(await refused(loadOpeningBalances, good, staff)).toMatch(/permission/i);
  });
  it('needs the rate for a foreign currency and an unknown account is refused', async () => {
    expect(
      await refused(loadOpeningBalances, {
        entryDate: day,
        lines: [
          { accountCode: '1300', debit: '10.00', currency: 'JOD' },
          { accountCode: '1110', credit: '10.00', currency: 'JOD' },
        ],
      }),
    ).toMatch(/rate/);
    expect(
      await refused(loadOpeningBalances, {
        entryDate: day,
        lines: [
          { accountCode: 'ZZZ', debit: '1' },
          { accountCode: '1110', credit: '1' },
        ],
      }),
    ).toMatch(/Unknown accounts/);
  });
});

describe('isolation', () => {
  it("company B cannot read company A's jobs, rows, errors, links or opening entries", async () => {
    for (const t of [
      'import_job',
      'import_file',
      'import_row',
      'import_error',
      'import_link',
      'opening_entry',
    ]) {
      expect(
        (
          await q<{ n: string }>(`select count(*) as n from integration.${t} where company_id=$1`, [
            COMPANY.sa,
          ])
        )[0]!.n,
      ).not.toBe('0');
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) => (await c.query(`select id from integration.${t}`)).rows.length,
      );
      expect(seen, t).toBe(0);
    }
    const asJordanOnSa = await withActor(
      pool(),
      actorFor(jordan),
      COMPANY.sa,
      async (c) => (await c.query('select id from integration.import_job')).rows.length,
    );
    expect(asJordanOnSa).toBe(0);
  });
});
