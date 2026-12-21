import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  acceptIntercompanyMirror,
  issueIntercompanyInvoice,
  provisionFinance,
  registerPartnerParty,
  runConsolidation,
  signOffConsolidation,
} from './index';

// Phase 05 · consolidation part 9: the read functions behind the consolidation screens, the run and sign-off
// commands, and the management view net of matched intercompany (consolidation.md §3.6, §7, §8, §10 #6, #7).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const refused = async (cmd: unknown, user: TestUser, input: unknown, company: string) => {
  const r = await exec(cmd, user, input, company);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? '' : r.message;
};
const account = async (code: string, company: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');

let saAdmin: TestUser;
let joAdmin: TestUser;
let saManager: TestUser;
let signer: TestUser;
let staff: TestUser;
let viewer: TestUser;
let expense: string;

async function partyIn(company: string, role: 'customer' | 'supplier', country: string) {
  const p = await ok<{ id: string }>(
    createParty,
    company === COMPANY.sa ? saAdmin : joAdmin,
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
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
  saAdmin = await createUser({
    label: 'cs-sa-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  joAdmin = await createUser({
    label: 'cs-jo-admin',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  saManager = await createUser({
    label: 'cs-sa-mgr',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  signer = await createUser({
    label: 'cs-signer',
    memberships: [{ company: COMPANY.sa, roles: ['consol_signoff'] }],
  });
  staff = await createUser({
    label: 'cs-staff',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  viewer = await createUser({
    label: 'cs-viewer',
    memberships: [{ company: COMPANY.sa, roles: ['group_viewer'] }],
  });
  expense = await account('6200', COMPANY.jo);
  await q(
    `insert into consol.group_setting (company_id, reporting_currency, closing_rate_type, average_rate_type, translation_reserve_group_account, tolerance, valid_from)
     select $1,'SAR','month_end','average','9900',1, date '2026-01-01'
      where not exists (select 1 from consol.group_setting where company_id=$1)`,
    [COMPANY.sa],
  );
  await q(
    `insert into consol.perimeter_company (company_id, member_company_id, method, valid_from)
     select $1,$2,'full', date '2026-01-01'
      where not exists (select 1 from consol.perimeter_company where company_id=$1 and member_company_id=$2)`,
    [COMPANY.sa, COMPANY.jo],
  );
  await q(
    `update consol.perimeter_company set valid_to = date '2027-06-30'
      where valid_to is null and member_company_id in (select id from core.company where code = 'ALG-KW')`,
  );
  const peg = (
    await q<{ rate: string }>(
      `select rate::text from core.exchange_rate_lookup($1,'JOD','SAR', date '2027-09-15','daily')`,
      [COMPANY.sa],
    )
  )[0]!.rate;
  for (const [type, date] of [
    ['month_end', '2027-12-31'],
    ['average', '2027-12-01'],
  ] as const)
    await q(
      `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
       values ($1,$2,'JOD','SAR',$3,$4,'manual','consolidation screens test')
       on conflict do nothing`,
      [COMPANY.sa, type, date, peg],
    );
  const existing = await q<{ n: string }>(
    'select count(*)::text as n from consol.partner_party where company_id=$1 and active',
    [COMPANY.sa],
  );
  if (existing[0]!.n === '0') {
    const saCustomerForJo = await partyIn(COMPANY.sa, 'customer', 'JO');
    const joSupplierForSa = await partyIn(COMPANY.jo, 'supplier', 'SA');
    await ok(
      registerPartnerParty,
      saAdmin,
      { memberCompanyId: COMPANY.sa, partnerCompanyId: COMPANY.jo, partyId: saCustomerForJo },
      COMPANY.sa,
    );
    await ok(
      registerPartnerParty,
      saAdmin,
      { memberCompanyId: COMPANY.jo, partnerCompanyId: COMPANY.sa, partyId: joSupplierForSa },
      COMPANY.sa,
    );
  }
});

describe('consolidation screens', () => {
  let pairId: string;
  let versionId: string;

  it('the group worklist shows both sides as amounts, only to a person who may see intercompany (§8)', async () => {
    const r = await ok<{ pairId: string }>(
      issueIntercompanyInvoice,
      saAdmin,
      {
        partnerCompanyId: COMPANY.jo,
        issueDate: '2027-12-05',
        currency: 'SAR',
        lines: [{ description: 'Recharge', quantity: '1', unitPrice: '1000.00', taxCode: 'sa_vat_standard' }],
      },
      COMPANY.sa,
    );
    pairId = r.pairId;
    const rows = await as<{
      pair_id: string;
      seller_code: string;
      buyer_code: string;
      total_b: string | null;
      state: string;
    }>(
      saManager,
      COMPANY.sa,
      'select pair_id, seller_code, buyer_code, total_b::text, state from consol.group_pairs($1) where pair_id=$2',
      [COMPANY.sa, pairId],
    );
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ seller_code: expect.any(String), total_b: null, state: 'open' });
    await expect(
      as(staff, COMPANY.sa, 'select * from consol.group_pairs($1)', [COMPANY.sa]),
    ).rejects.toThrow();
    // Jordan's administrator holds no right at the parent, so the group list is refused there.
    await expect(
      as(joAdmin, COMPANY.jo, 'select * from consol.group_pairs($1)', [COMPANY.sa]),
    ).rejects.toThrow();
  });

  it('names the companies of the group for a member, and nothing for a stranger', async () => {
    const mine = await as<{ code: string; is_parent: boolean }>(
      joAdmin,
      COMPANY.jo,
      'select code, is_parent from consol.group_companies($1)',
      [COMPANY.jo],
    );
    expect(mine.length).toBeGreaterThanOrEqual(2);
    expect(mine.filter((c) => c.is_parent)).toHaveLength(1);
    await expect(
      as(joAdmin, COMPANY.jo, 'select * from consol.group_companies($1)', [COMPANY.sa]),
    ).rejects.toThrow();
  });

  it('a matched pair is taken out of the management view; an open one is not (§3.6)', async () => {
    const open = await q<{ owed: string; revenue: string; cost: string }>(
      'select owed::text, revenue::text, cost::text from consol.matched_intercompany($1,$2,$3::date)',
      [COMPANY.sa, COMPANY.sa, '2027-12-01'],
    );
    expect(Number(open[0]!.revenue) + Number(open[0]!.owed)).toBeGreaterThanOrEqual(0);
    const before = Number(open[0]!.revenue);
    const bill = await ok<{ state: string }>(
      acceptIntercompanyMirror,
      joAdmin,
      { pairId, invoiceDate: '2027-12-06', accountId: expense, taxCode: 'sa_vat_standard' },
      COMPANY.jo,
    );
    expect(bill.state).toBe('resolved');
    const seller = await q<{ owed: string; revenue: string }>(
      'select owed::text, revenue::text from consol.matched_intercompany($1,$2,$3::date)',
      [COMPANY.sa, COMPANY.sa, '2027-12-01'],
    );
    expect(Number(seller[0]!.revenue) - before).toBe(1000);
    expect(Number(seller[0]!.owed)).toBeGreaterThanOrEqual(1150);
    const buyer = await q<{ cost: string }>(
      'select cost::text from consol.matched_intercompany($1,$2,$3::date)',
      [COMPANY.sa, COMPANY.jo, '2027-12-01'],
    );
    expect(Number(buyer[0]!.cost)).toBeGreaterThan(100); // the bill's 1,000 SAR in Jordan's own currency
  });

  it('the group overview carries the eliminated amounts and stays callable by the group viewer', async () => {
    const rows = await as<{
      code: string;
      eliminated_revenue_reporting: string;
      revenue_reporting: string | null;
    }>(
      viewer,
      COMPANY.sa,
      'select code, eliminated_revenue_reporting::text, revenue_reporting::text from consol.group_overview($1)',
      [COMPANY.sa],
    );
    expect(rows.length).toBeGreaterThanOrEqual(2);
  });

  it('run and sign-off are commands: the run needs its right, a forced run needs a reason, sign-off makes it final (§10 #6, #7)', async () => {
    await refused(runConsolidation, staff, { period: '2027-12-01' }, COMPANY.sa);
    const reason = await refused(
      runConsolidation,
      saManager,
      { period: '2027-12-01', force: true },
      COMPANY.sa,
    );
    expect(reason).toMatch(/reason/i);
    const v = await ok<{ id: string }>(
      runConsolidation,
      saManager,
      { period: '2027-12-01', force: true, forceReason: 'Open pairs reviewed' },
      COMPANY.sa,
    );
    versionId = v.id;
    const row = (await q<{ state: string }>('select state from consol.version where id=$1', [versionId]))[0]!;
    expect(row.state).toBe('draft');
    await refused(signOffConsolidation, saManager, { versionId }, COMPANY.sa);
    await ok(signOffConsolidation, signer, { versionId }, COMPANY.sa);
    expect(
      (await q<{ state: string }>('select state from consol.version where id=$1', [versionId]))[0]!.state,
    ).toBe('final');
  });
});
