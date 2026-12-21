import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  acceptAssetTransfer,
  activateAsset,
  completeAssetCount,
  createAsset,
  createAssetCategory,
  disposeAsset,
  enterBill,
  handOverAsset,
  openAssetCount,
  provisionFinance,
  recordAssetCount,
  resolveCountDifference,
  reverseDepreciationRun,
  revalueAsset,
  runDepreciation,
  scanBillForAssets,
  setPeriodState,
  transferAsset,
  transferAssetToCompany,
} from './index';

// Phase 05 · part 10: fixed assets against the real migrated database (`pnpm db:reset`, then `pnpm test:db`).
// They follow fixed-assets.md §10 checks 1 to 8. SA is the seller of the intercompany transfer, JO the buyer.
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
const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');

let admin: TestUser;
let accountant: TestUser; // asset accountant: registers and runs, but cannot dispose or revalue
let joAdmin: TestUser;
let acc: Record<string, string> = {};
let jo: Record<string, string> = {};
let ccA: string;
let ccB: string;
let categoryId: string;
let rbCategoryId: string;
const periods: Record<number, string> = {};
let customer: string;
let custodian: string;
let assetA: string; // 12,000.00, residual 1,000.00, 60 months
let assetB: string; // 6,000.00 over 12 months: sold
let assetC: string; // 2,000.00 over 24 months: scrapped
let assetE: string; // 5,000.00 over 10 months: transferred to JO

async function ledgerAccount(company: string, code: string, type: string, side: string, like: string) {
  const g = await q<{ group_account_id: string }>(
    'select group_account_id from ledger.account where company_id=$1 and code=$2',
    [company, like],
  );
  await q(
    `insert into ledger.account (company_id, code, name_en, name_ar, type, normal_side, group_account_id, source)
     values ($1,$2,$2,$2,$3,$4,$5,'seed') on conflict (company_id, code) do nothing`,
    [company, code, type, side, g[0]!.group_account_id],
  );
  return (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
}
async function costCentre(code: string) {
  const f = await q<{ id: string }>('select id from org.cost_centre where company_id=$1 and code=$2', [
    COMPANY.sa,
    code,
  ]);
  if (f[0]) return f[0].id;
  return (
    await q<{ id: string }>(
      `insert into org.cost_centre (company_id, code, name_en, name_ar, origin, valid_from) values ($1,$2,$2,$2,'finance',date '2026-01-01') returning id`,
      [COMPANY.sa, code],
    )
  )[0]!.id;
}
async function party(role: 'customer' | 'employee', kind: 'organisation' | 'person' = 'organisation') {
  const p = await ok<{ id: string }>(createParty, admin, {
    kind,
    nameEn: uniqueName(),
    nameAr: uniqueName(),
    country: 'SA',
    roles: [role],
  });
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    p.id,
  ]);
  return p.id;
}
const schedule = async (id: string, company: string = COMPANY.sa) =>
  (
    await q<{ month: string; amount: string; accumulated: string; nbv: string }>(
      'select month::text, amount::text, accumulated::text, nbv::text from assets.schedule($1,$2) order by month',
      [company, id],
    )
  ).map((r) => ({
    month: r.month,
    amount: Number(r.amount),
    accumulated: Number(r.accumulated),
    nbv: Number(r.nbv),
  }));
const newAsset = async (
  name: string,
  cost: string,
  residual: string,
  inServiceOn: string,
  extra: Record<string, unknown> = {},
) => {
  const a = await ok<{ id: string }>(createAsset, accountant, {
    categoryId,
    nameEn: name,
    nameAr: name,
    cost,
    residual,
    inServiceOn,
    ...extra,
  });
  return a.id;
};
const lifeCategory = (code: string, months: number, validFrom = '2026-01-01') => ({
  code,
  nameEn: code,
  nameAr: code,
  method: 'straight_line',
  lifeMonths: months,
  assetAccountId: acc.cost,
  accumulatedAccountId: acc.accum,
  expenseAccountId: acc.expense,
  gainLossAccountId: acc.gainLoss,
  reserveAccountId: acc.reserve,
  capitalisationThreshold: '5000.00',
  thresholdSource: 'Test: owner to confirm the amount',
  validFrom,
});
const entryLines = (entryId: string) =>
  q<{ code: string; debit: string; credit: string; cost_centre_id: string | null }>(
    `select a.code, l.debit::text, l.credit::text, l.cost_centre_id from ledger.line l join ledger.account a on a.company_id=l.company_id and a.id=l.account_id
      where l.company_id in ($2,$3) and l.entry_id=$1 order by l.line_no`,
    [entryId, COMPANY.sa, COMPANY.jo],
  );

beforeAll(async () => {
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
  admin = await createUser({
    label: 'fa-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'fa-acct',
    memberships: [{ company: COMPANY.sa, roles: ['asset_accountant'] }],
  });
  joAdmin = await createUser({
    label: 'fa-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  acc = {
    cost: await ledgerAccount(COMPANY.sa, '1500', 'asset', 'debit', '1500'),
    accum: await ledgerAccount(COMPANY.sa, '1510', 'asset', 'credit', '1500'),
    expense: await ledgerAccount(COMPANY.sa, '6500', 'expense', 'debit', '6200'),
    gainLoss: await ledgerAccount(COMPANY.sa, '4950', 'income', 'credit', '4100'),
    reserve: await ledgerAccount(COMPANY.sa, '3300', 'equity', 'credit', '3200'),
    receivable: await ledgerAccount(COMPANY.sa, '1600', 'asset', 'debit', '1500'),
  };
  jo = {
    cost: await ledgerAccount(COMPANY.jo, '1500', 'asset', 'debit', '1500'),
    accum: await ledgerAccount(COMPANY.jo, '1510', 'asset', 'credit', '1500'),
    expense: await ledgerAccount(COMPANY.jo, '6500', 'expense', 'debit', '6200'),
    gainLoss: await ledgerAccount(COMPANY.jo, '4950', 'income', 'credit', '4100'),
    reserve: await ledgerAccount(COMPANY.jo, '3300', 'equity', 'credit', '3200'),
    payable: await ledgerAccount(COMPANY.jo, '2400', 'liability', 'credit', '2100'),
  };
  ccA = await costCentre('FA-CC-A');
  ccB = await costCentre('FA-CC-B');
  customer = await party('customer');
  custodian = await party('employee', 'person');
  for (const p of await q<{ id: string; no: number }>(
    'select id, no from ledger.period where company_id=$1 and fiscal_year=2026',
    [COMPANY.sa],
  ))
    periods[p.no] = p.id;
});

describe('fixed assets', () => {
  it('turns a bill line above the dated threshold into a draft asset linked to the bill (1)', async () => {
    categoryId = (await ok<{ id: string }>(createAssetCategory, accountant, lifeCategory('FA-FURN', 60))).id;
    rbCategoryId = (
      await ok<{ id: string }>(createAssetCategory, accountant, {
        ...lifeCategory('FA-VEH', 60),
        method: 'reducing_balance',
        lifeMonths: undefined,
        rate: '24',
      })
    ).id;
    const supplier = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: uniqueName(),
      nameAr: uniqueName(),
      country: 'SA',
      roles: ['supplier'],
    });
    await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
      COMPANY.sa,
      supplier.id,
    ]);
    const bill = await ok<{ id: string }>(enterBill, admin, {
      supplierId: supplier.id,
      invoiceDate: '2026-01-05',
      currency: 'SAR',
      supplierInvoiceNo: `FA-${randomUUID().slice(0, 8)}`,
      lines: [
        {
          description: 'Office furniture',
          accountId: acc.cost,
          quantity: '1',
          unitPrice: '20000.00',
          taxCode: 'sa_vat_standard',
          costCentreId: ccA,
        },
        {
          description: 'Stapler',
          accountId: acc.cost,
          quantity: '1',
          unitPrice: '300.00',
          taxCode: 'sa_vat_standard',
        },
      ],
    });
    const first = await ok<{ created: string[] }>(scanBillForAssets, accountant, { billId: bill.id });
    expect(first.created).toHaveLength(1);
    const a = (
      await q<{
        bill_id: string;
        bill_line_id: string;
        status: string;
        cost: string;
        origin: string;
        cost_centre_id: string;
      }>(
        'select bill_id, bill_line_id, status, cost::text, origin, cost_centre_id from assets.asset where id=$1',
        [first.created[0]],
      )
    )[0]!;
    expect(a).toMatchObject({
      bill_id: bill.id,
      status: 'draft',
      cost: '20000.0000',
      origin: 'bill',
      cost_centre_id: ccA,
    });
    expect(a.bill_line_id).toBeTruthy();
    // Run again: nothing is created twice, and the small item stays an expense.
    expect(
      (await ok<{ created: string[] }>(scanBillForAssets, accountant, { billId: bill.id })).created,
    ).toHaveLength(0);
    // The accountant registers and scans, but cannot activate a draft or dispose of an asset.
    await refused(activateAsset, accountant, { assetId: first.created[0] });
  });

  it('depreciates 12,000.00 with 1,000.00 residual over 60 months as 183.33 then 183.53 (2)', async () => {
    const cats: Record<number, string> = {};
    for (const months of [12, 24, 10])
      cats[months] = (
        await ok<{ id: string }>(createAssetCategory, accountant, lifeCategory(`FA-${months}M`, months))
      ).id;
    assetA = await newAsset('Server room', '12000.00', '1000.00', '2026-01-10', {
      costCentreId: ccA,
      location: 'HQ-1',
    });
    assetB = await newAsset('Van', '6000.00', '0', '2026-01-03', { costCentreId: ccA, categoryId: cats[12] });
    assetC = await newAsset('Printer lot', '2000.00', '0', '2026-01-02', {
      costCentreId: ccA,
      categoryId: cats[24],
    });
    assetE = await newAsset('Plotter', '5000.00', '0', '2026-01-04', {
      costCentreId: ccA,
      categoryId: cats[10],
    });
    for (const a of [assetA, assetB, assetC, assetE]) await ok(activateAsset, admin, { assetId: a });
    const s = await schedule(assetA);
    expect(s).toHaveLength(60);
    expect(s[0]).toMatchObject({ month: '2026-01-01', amount: 183.33 });
    expect(s[58]).toMatchObject({ month: '2030-11-01', amount: 183.33 });
    expect(s[59]).toMatchObject({ month: '2030-12-01', amount: 183.53, nbv: 1000, accumulated: 11000 });
    // Reducing balance: opening value × rate ÷ 12, never below the residual.
    const rb = await ok<{ id: string }>(createAsset, accountant, {
      categoryId: rbCategoryId,
      nameEn: 'Pickup',
      nameAr: 'Pickup',
      cost: '10000.00',
      residual: '1000.00',
      inServiceOn: '2026-01-01',
    });
    await ok(activateAsset, admin, { assetId: rb.id });
    const r = await schedule(rb.id);
    expect(r[0]).toMatchObject({ month: '2026-01-01', amount: 200, nbv: 9800 });
    expect(r[1]).toMatchObject({ amount: 196, nbv: 9604 });
    expect(r.at(-1)!.nbv).toBe(1000);
  });

  it('posts the monthly run once, does nothing when rerun, and holds a closed period in the worklist (3)', async () => {
    const jan = await ok<{ runId: string; status: string; total: string; alreadyPosted: boolean }>(
      runDepreciation,
      accountant,
      { periodId: periods[1] },
    );
    expect(jan).toMatchObject({ status: 'posted', alreadyPosted: false });
    // 183.33 + 500.00 + 83.33 + 500.00 + the pickup's 200.00
    expect(Number(jan.total)).toBe(1466.66);
    const again = await ok<{ runId: string; alreadyPosted: boolean }>(runDepreciation, accountant, {
      periodId: periods[1],
    });
    expect(again).toMatchObject({ runId: jan.runId, alreadyPosted: true });
    const n = await q<{ n: string }>(
      "select count(*)::text n from assets.depreciation_run where company_id=$1 and period_id=$2 and status='posted'",
      [COMPANY.sa, periods[1]],
    );
    expect(n[0]!.n).toBe('1');
    // A posted run is never edited.
    await expect(q('update assets.depreciation_run set total=1 where id=$1', [jan.runId])).rejects.toThrow(
      /reversed, never edited/,
    );
    await expect(
      q('update assets.depreciation_row set amount=1 where run_id=$1', [jan.runId]),
    ).rejects.toThrow(/never edited/);
  });

  it('moves the next month’s depreciation to the new cost centre after a transfer (4)', async () => {
    await ok(transferAsset, accountant, {
      assetId: assetA,
      effectiveDate: '2026-02-01',
      toCostCentreId: ccB,
      toLocation: 'HQ-2',
    });
    const feb = await ok<{ runId: string }>(runDepreciation, accountant, { periodId: periods[2] });
    const rows = await q<{ month: string; cost_centre_id: string }>(
      'select month::text, cost_centre_id from assets.depreciation_row where asset_id=$1 order by month',
      [assetA],
    );
    expect(rows).toEqual([
      { month: '2026-01-01', cost_centre_id: ccA },
      { month: '2026-02-01', cost_centre_id: ccB },
    ]);
    const entry = (
      await q<{ entry_id: string }>('select entry_id from assets.depreciation_run where id=$1', [feb.runId])
    )[0]!.entry_id;
    const lines = await entryLines(entry);
    expect(lines.find((l) => l.code === '6500' && l.cost_centre_id === ccB)?.debit).toBe('183.3300');
    // January stays where it was.
    expect(rows[0]!.cost_centre_id).toBe(ccA);
  });

  it('holds a closed period in the worklist and posts it once it is open again (3)', async () => {
    await ok(setPeriodState, admin, {
      periodId: periods[3],
      group: 'assets',
      state: 'closed',
      reason: 'Test close',
    });
    const held = await ok<{ runId: string; status: string }>(runDepreciation, accountant, {
      periodId: periods[3],
    });
    expect(held.status).toBe('blocked');
    expect(
      (
        await q<{ status: string }>('select status from assets.depreciation_run where id=$1', [held.runId])
      )[0]!.status,
    ).toBe('blocked');
    await ok(setPeriodState, admin, {
      periodId: periods[3],
      group: 'assets',
      state: 'open',
      reason: 'Test reopen',
    });
    const done = await ok<{ runId: string; status: string }>(runDepreciation, accountant, {
      periodId: periods[3],
    });
    expect(done).toMatchObject({ runId: held.runId, status: 'posted' });
  });

  it('recalculates only from the revaluation month on, never retroactively (3.3)', async () => {
    await refused(revalueAsset, accountant, {
      assetId: assetA,
      effectiveMonth: '2026-04-01',
      newValue: '12000.00',
      reason: 'Revaluation by the valuer',
    });
    const msg = await refused(revalueAsset, admin, {
      assetId: assetA,
      effectiveMonth: '2026-02-01',
      newValue: '12000.00',
      reason: 'Too early',
    });
    expect(msg).toMatch(/retroactive/);
    // After three months: 12,000.00 − 3 × 183.33 = 11,450.01; revalued to 12,000.00 from April over the 57 months left.
    const r = await ok<{ difference: string; entryId: string }>(revalueAsset, admin, {
      assetId: assetA,
      effectiveMonth: '2026-04-01',
      newValue: '12000.00',
      reason: 'Revaluation by the valuer',
    });
    expect(r.difference).toBe('549.9900');
    const lines = await entryLines(r.entryId);
    expect(lines.map((l) => [l.code, l.debit, l.credit])).toEqual([
      ['1500', '549.9900', '0.0000'],
      ['3300', '0.0000', '549.9900'],
    ]);
    const s = await schedule(assetA);
    expect(s.slice(0, 3).map((x) => x.amount)).toEqual([183.33, 183.33, 183.33]);
    expect(s[3]).toMatchObject({ month: '2026-04-01', amount: 192.98 });
    expect(s).toHaveLength(60);
  });

  it('sells at a gain: an invoice, the gain against net book value, and no depreciation after the month (5)', async () => {
    // Van: 6,000.00 over 12 months = 500.00 a month; after Jan to Mar the book value is 4,500.00; sold for 5,000.00.
    const sale = await ok<{ gainLoss: string; nbv: string; invoiceId: string; entryId: string }>(
      disposeAsset,
      admin,
      {
        assetId: assetB,
        disposedOn: '2026-03-15',
        kind: 'sale',
        proceeds: '5000.00',
        customerId: customer,
        taxCode: 'sa_vat_standard',
      },
    );
    expect(sale).toMatchObject({ nbv: '4500.0000', gainLoss: '500.0000' });
    const inv = await q<{ id: string; total: string }>('select id, total::text from ar.invoice where id=$1', [
      sale.invoiceId,
    ]);
    expect(inv[0]!.total).toBe('5750.0000');
    const lines = await entryLines(sale.entryId);
    expect(lines.map((l) => [l.code, l.debit, l.credit])).toEqual([
      ['1510', '1500.0000', '0.0000'],
      ['4950', '4500.0000', '0.0000'],
      ['1500', '0.0000', '6000.0000'],
    ]);
    // The invoice credits the same account with the proceeds, so it carries the gain: 5,000.00 − 4,500.00.
    const net = await q<{ n: string }>(
      `select sum(l.credit - l.debit)::text n from ledger.line l join ledger.account a on a.company_id=l.company_id and a.id=l.account_id
        where l.company_id=$1 and a.code='4950'`,
      [COMPANY.sa],
    );
    expect(net[0]!.n).toBe('500.0000');
    expect(
      (await q<{ status: string }>('select status from assets.asset where id=$1', [assetB]))[0]!.status,
    ).toBe('disposed');
    const due = await q<{ asset_id: string }>("select asset_id from assets.due($1, date '2026-04-01')", [
      COMPANY.sa,
    ]);
    expect(due.map((d) => d.asset_id)).not.toContain(assetB);
    await refused(disposeAsset, admin, { assetId: assetB, disposedOn: '2026-03-20', kind: 'scrap' });
    // Scrap posts the loss; depreciation must be posted up to the month first.
    await refused(disposeAsset, admin, { assetId: assetC, disposedOn: '2026-05-10', kind: 'scrap' });
    const scrap = await ok<{ gainLoss: string; nbv: string; invoiceId: string | null }>(disposeAsset, admin, {
      assetId: assetC,
      disposedOn: '2026-03-20',
      kind: 'scrap',
    });
    expect(scrap.invoiceId).toBeNull();
    expect(scrap.gainLoss).toBe(`-${scrap.nbv}`);
  });

  it('transfers to another company as matching entries in both books (6)', async () => {
    await q(
      `insert into consol.group_setting (company_id, reporting_currency, closing_rate_type, average_rate_type, translation_reserve_group_account, tolerance, valid_from)
       select $1,'SAR','month_end','average','9900',1, date '2026-01-01' where not exists (select 1 from consol.group_setting where company_id=$1)`,
      [COMPANY.sa],
    );
    await q(
      `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from)
       select $1,$2,'full', date '2026-01-01' where not exists (select 1 from consol.perimeter_company where company_id=$1 and member_company_id=$2)`,
      [COMPANY.sa, COMPANY.jo],
    );
    await q(
      `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
       values ($1,'daily','SAR','JOD',date '2026-03-31',0.19,'manual','Asset transfer test') on conflict do nothing`,
      [COMPANY.jo],
    );
    const out = await ok<{ transferId: string; entryId: string; nbv: string }>(
      transferAssetToCompany,
      admin,
      {
        assetId: assetE,
        toCompanyId: COMPANY.jo,
        effectiveDate: '2026-03-31',
        receivableAccountId: acc.receivable,
      },
    );
    // 5,000.00 over 10 months: 1,500.00 depreciated, 3,500.00 net.
    expect(out.nbv).toBe('3500.0000');
    expect((await entryLines(out.entryId)).map((l) => [l.code, l.debit, l.credit])).toEqual([
      ['1510', '1500.0000', '0.0000'],
      ['1600', '3500.0000', '0.0000'],
      ['1500', '0.0000', '5000.0000'],
    ]);
    // The buyer sees an offer as figures, never the seller's rows.
    const offers = await as<{ transfer_id: string; nbv: string; state: string }>(
      joAdmin,
      COMPANY.jo,
      'select transfer_id, nbv::text, state from assets.my_offers($1)',
      [COMPANY.jo],
    );
    expect(offers).toEqual([{ transfer_id: out.transferId, nbv: '3500.0000', state: 'offered' }]);
    expect(await as(joAdmin, COMPANY.jo, 'select id from assets.asset')).toEqual([]);
    const cat = await ok<{ id: string }>(
      createAssetCategory,
      joAdmin,
      {
        code: 'JO-FURN',
        nameEn: 'JO',
        nameAr: 'JO',
        method: 'straight_line',
        lifeMonths: 10,
        assetAccountId: jo.cost,
        accumulatedAccountId: jo.accum,
        expenseAccountId: jo.expense,
        gainLossAccountId: jo.gainLoss,
        reserveAccountId: jo.reserve,
        capitalisationThreshold: '1000.00',
        thresholdSource: 'Test',
        validFrom: '2026-01-01',
      },
      COMPANY.jo,
    );
    const inn = await ok<{ assetId: string; entryId: string; payable: string }>(
      acceptAssetTransfer,
      joAdmin,
      { transferId: out.transferId, categoryId: cat.id, payableAccountId: jo.payable },
      COMPANY.jo,
    );
    // 3,500.00 SAR at 0.19 = 665.000 JOD; accumulated 1,500.00 SAR = 285.000 JOD; the cost is their sum.
    expect(Number(inn.payable)).toBe(665);
    expect((await entryLines(inn.entryId)).map((l) => [l.code, l.debit, l.credit])).toEqual([
      ['1500', '950.0000', '0.0000'],
      ['1510', '0.0000', '285.0000'],
      ['2400', '0.0000', '665.0000'],
    ]);
    const buyer = (
      await q<{ status: string; opening_accumulated: string; origin: string }>(
        'select status, opening_accumulated::text, origin from assets.asset where id=$1',
        [inn.assetId],
      )
    )[0]!;
    expect(buyer).toEqual({ status: 'in_service', opening_accumulated: '285.0000', origin: 'transfer' });
    const s = await schedule(inn.assetId, COMPANY.jo);
    expect(s).toHaveLength(7);
    expect(s[0]!.amount).toBe(95);
    expect(
      (await q<{ state: string }>('select state from assets.transfer where id=$1', [out.transferId]))[0]!
        .state,
    ).toBe('accepted');
    // An offer is accepted once.
    await refused(
      acceptAssetTransfer,
      joAdmin,
      { transferId: out.transferId, categoryId: cat.id, payableAccountId: jo.payable },
      COMPANY.jo,
    );
    expect(
      (await q<{ status: string }>('select status from assets.asset where id=$1', [assetE]))[0]!.status,
    ).toBe('disposed');
  });

  it('counts a location and puts missing, damaged and extra assets in the worklist (7)', async () => {
    const mk = (name: string) => newAsset(name, '1000.00', '0', '2026-06-01', { location: 'Store-X' });
    const [x1, x2, x3] = [await mk('Chair A'), await mk('Chair B'), await mk('Chair C')];
    for (const a of [x1, x2, x3]) await ok(activateAsset, admin, { assetId: a });
    const session = await ok<{ sessionId: string; expected: number }>(openAssetCount, accountant, {
      location: 'Store-X',
      countedOn: '2026-06-30',
    });
    expect(session.expected).toBe(3);
    // Chair A is found, Chair B is damaged, Chair C is not confirmed, and an asset from elsewhere turns up.
    await ok(recordAssetCount, accountant, {
      sessionId: session.sessionId,
      results: [
        { assetId: x1, state: 'found' },
        { assetId: x2, state: 'damaged', note: 'Broken arm' },
        { assetId: assetA, state: 'found' },
      ],
    });
    const done = await ok<{ differences: Array<{ asset_id: string; found_state: string }> }>(
      completeAssetCount,
      accountant,
      { sessionId: session.sessionId },
    );
    expect(Object.fromEntries(done.differences.map((d) => [d.asset_id, d.found_state]))).toEqual({
      [x2]: 'damaged',
      [x3]: 'missing',
      [assetA]: 'extra',
    });
    await ok(resolveCountDifference, accountant, {
      sessionId: session.sessionId,
      assetId: x3,
      note: 'Found in the warehouse',
    });
    await refused(recordAssetCount, accountant, {
      sessionId: session.sessionId,
      results: [{ assetId: x1, state: 'found' }],
    });
  });

  it('hands an asset over, and reverses a posted run rather than editing it', async () => {
    await ok(handOverAsset, accountant, { assetId: assetA, toPartyId: custodian, handedOn: '2026-04-02' });
    const a = await q<{ custodian_party_id: string }>(
      'select custodian_party_id from assets.asset where id=$1',
      [assetA],
    );
    expect(a[0]!.custodian_party_id).toBe(custodian);
    expect(
      (await q<{ n: string }>('select count(*)::text n from assets.handover where asset_id=$1', [assetA]))[0]!
        .n,
    ).toBe('1');
    const apr = await ok<{ runId: string; status: string }>(runDepreciation, accountant, {
      periodId: periods[4],
    });
    expect(apr.status).toBe('posted');
    await refused(reverseDepreciationRun, accountant, {
      runId: apr.runId,
      reason: 'Posted twice by mistake',
    });
    await ok(reverseDepreciationRun, admin, { runId: apr.runId, reason: 'Posted twice by mistake' });
    const again = await ok<{ runId: string; status: string }>(runDepreciation, accountant, {
      periodId: periods[4],
    });
    expect(again.status).toBe('posted');
    expect(again.runId).not.toBe(apr.runId);
    // Earlier months cannot be reversed while a later one stands.
    const mar = (
      await q<{ id: string }>(
        "select id from assets.depreciation_run where company_id=$1 and period_id=$2 and status='posted'",
        [COMPANY.sa, periods[3]],
      )
    )[0]!.id;
    expect(await refused(reverseDepreciationRun, admin, { runId: mar, reason: 'Wrong month' })).toMatch(
      /later months first/,
    );
  });

  it("isolates assets per company: JO cannot read SA's assets, runs or transfers (8)", async () => {
    for (const t of [
      'assets.category',
      'assets.asset',
      'assets.schedule_anchor',
      'assets.depreciation_run',
      'assets.depreciation_row',
      'assets.revaluation',
      'assets.transfer',
      'assets.disposal',
      'assets.handover',
      'assets.count_session',
      'assets.count_line',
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
      as(joAdmin, COMPANY.jo, 'select * from assets.schedule($1,$2)', [COMPANY.sa, assetA]),
    ).rejects.toThrow();
  });
});
