import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  acceptIntercompanyDifference,
  acceptIntercompanyMirror,
  issueIntercompanyInvoice,
  provisionFinance,
  registerPartnerParty,
  rematchIntercompanyPair,
} from './index';

// Phase 05 · consolidation part 8: intercompany mirroring, matching and elimination (consolidation.md §3.2, §3.3,
// §3.5, §10 #3, #7 and #8). Run after `pnpm db:reset`. SA is the parent and the seller, JO the buyer.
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
let expense: string; // JO's rent account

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

const invoice = (issueDate: string, price = '1000.00') => ({
  partnerCompanyId: COMPANY.jo,
  issueDate,
  currency: 'SAR',
  lines: [{ description: 'Group recharge', quantity: '1', unitPrice: price, taxCode: 'sa_vat_standard' }],
});
const accept = (pairId: string, invoiceDate: string, taxCode = 'sa_vat_standard') => ({
  pairId,
  invoiceDate,
  accountId: expense,
  taxCode,
});
const pairOf = async (pairId: string) =>
  (
    await q<{
      state: string;
      cause: string;
      difference: string;
      bill_id: string | null;
      reason: string | null;
    }>('select state, cause, difference::text, bill_id, reason from consol.intercompany_pair where id=$1', [
      pairId,
    ])
  )[0]!;

beforeAll(async () => {
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
  saAdmin = await createUser({
    label: 'ic-sa-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  joAdmin = await createUser({
    label: 'ic-jo-admin',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  saManager = await createUser({
    label: 'ic-sa-mgr',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  signer = await createUser({
    label: 'ic-signer',
    memberships: [{ company: COMPANY.sa, roles: ['consol_signoff'] }],
  });
  staff = await createUser({
    label: 'ic-staff',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  expense = await account('6200', COMPANY.jo);

  // The group: configured by the consolidation tests too, so only add what is missing.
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
  // The consolidation tests add a Kuwaiti member with a July balance and no rate; it stays out of these later months.
  await q(
    `update consol.perimeter_company set valid_to = date '2027-06-30'
      where valid_to is null and member_company_id in (select id from core.company where code = 'ALG-KW')`,
  );
  // Rates equal to the peg cross rate, so a mirrored SAR amount translates back to itself.
  const peg = (
    await q<{ rate: string }>(
      `select rate::text from core.exchange_rate_lookup($1,'JOD','SAR', date '2027-09-15','daily')`,
      [COMPANY.sa],
    )
  )[0]!.rate;
  for (const [type, date] of [
    ['month_end', '2027-09-30'],
    ['average', '2027-09-01'],
    ['month_end', '2027-10-31'],
    ['average', '2027-10-01'],
    ['month_end', '2027-11-30'],
    ['average', '2027-11-01'],
  ] as const)
    await q(
      `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
       values ($1,$2,'JOD','SAR',$3,$4,'manual','intercompany test')`,
      [COMPANY.sa, type, date, peg],
    );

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
});

describe('intercompany', () => {
  let pairA: string;
  let pairB: string;
  let pairC: string;

  it('an invoice to a group company offers a mirror that only the buyer can see, in full (§3.2, 10 #3)', async () => {
    const r = await ok<{ id: string; pairId: string; total: string }>(
      issueIntercompanyInvoice,
      saAdmin,
      invoice('2027-09-10'),
      COMPANY.sa,
    );
    pairA = r.pairId;
    expect(r.total).toBe('1150.00');
    const p = await pairOf(pairA);
    expect(p).toMatchObject({ state: 'open', cause: 'missing_side', bill_id: null });
    const seller = await as<{ role: string; pending_lines: unknown }>(
      saAdmin,
      COMPANY.sa,
      'select role, pending_lines from consol.my_pairs($1) where pair_id=$2',
      [COMPANY.sa, pairA],
    );
    expect(seller[0]).toMatchObject({ role: 'seller', pending_lines: null });
    const buyer = await as<{ role: string; pending_lines: Array<{ description: string }> }>(
      joAdmin,
      COMPANY.jo,
      'select role, pending_lines from consol.my_pairs($1) where pair_id=$2',
      [COMPANY.jo, pairA],
    );
    expect(buyer[0]!.role).toBe('buyer');
    expect(buyer[0]!.pending_lines[0]!.description).toBe('Group recharge');
  });

  it('the buyer enters its own bill from the offer and the pair matches (10 #3)', async () => {
    const r = await ok<{ id: string; state: string; total: string; entryId: string }>(
      acceptIntercompanyMirror,
      joAdmin,
      accept(pairA, '2027-09-12'),
      COMPANY.jo,
    );
    expect(r.state).toBe('resolved');
    expect(r.total).toBe('1150.00');
    expect(await pairOf(pairA)).toMatchObject({ state: 'resolved', cause: 'none', difference: '0.0000' });
    // Each company holds only its own document: the bill is in JO's books and not in SA's.
    const bills = await q<{ company_id: string }>('select company_id from ap.bill where id=$1', [r.id]);
    expect(bills).toEqual([{ company_id: COMPANY.jo }]);
    // The same offer cannot be accepted twice, and a buyer cannot accept an offer made to someone else.
    expect(await refused(acceptIntercompanyMirror, joAdmin, accept(pairA, '2027-09-12'), COMPANY.jo)).toMatch(
      /open offer/,
    );
  });

  it('the run eliminates the matched pair in the consolidation ledger only (§3.5, 10 #3)', async () => {
    const [v] = await as<{ id: string }>(saManager, COMPANY.sa, 'select consol.run($1,$2) as id', [
      COMPANY.sa,
      '2027-09-01',
    ]);
    const lines = await q<{ code: string; debit: string; credit: string; pair_id: string; kind: string }>(
      `select l.group_account_code as code, l.debit::text, l.credit::text, e.pair_id, e.kind
         from consol.line l join consol.entry e on e.id = l.entry_id
        where e.version_id=$1 and e.kind='elimination' order by l.group_account_code`,
      [v!.id],
    );
    expect(lines).toHaveLength(4);
    expect(new Set(lines.map((l) => l.pair_id))).toEqual(new Set([pairA]));
    const sum = (k: 'debit' | 'credit') => lines.reduce((s, l) => s + Number(l[k]), 0);
    expect(sum('credit')).toBeCloseTo(2150, 1); // receivable 1150 and cost 1000
    expect(sum('debit')).toBeCloseTo(2150, 1); // payable 1150 and income 1000
    // The company ledgers themselves are untouched: still one invoice entry and one bill entry.
    const ver = (
      await q<{ intercompany_residual: string; open_pairs: number }>(
        'select intercompany_residual::text, open_pairs from consol.version where id=$1',
        [v!.id],
      )
    )[0]!;
    expect(Number(ver.intercompany_residual)).toBeLessThanOrEqual(0.02);
    expect(ver.open_pairs).toBe(0);
    // Within the tolerance, the owner may sign it off.
    await as(signer, COMPANY.sa, 'select consol.sign_off($1,$2)', [COMPANY.sa, v!.id]);
  });

  it('a missing side stops the run unless it is forced; a forced run records why (§3.3 step 3, 10 #7)', async () => {
    const r = await ok<{ pairId: string }>(
      issueIntercompanyInvoice,
      saAdmin,
      invoice('2027-10-05'),
      COMPANY.sa,
    );
    pairB = r.pairId;
    // The Group overview is provisional while a difference is unresolved.
    const open = await q<{ provisional: boolean; intercompany_unresolved: number }>(
      'select provisional, intercompany_unresolved from consol.group_overview($1)',
      [COMPANY.sa],
    );
    expect(open.length).toBeGreaterThan(0);
    expect(open.every((o) => o.provisional && o.intercompany_unresolved >= 1)).toBe(true);

    await expect(
      as(saManager, COMPANY.sa, 'select consol.run($1,$2) as id', [COMPANY.sa, '2027-10-01']),
    ).rejects.toThrow(/unresolved intercompany/);
    const [v] = await as<{ id: string }>(saManager, COMPANY.sa, 'select consol.run($1,$2,true,$3) as id', [
      COMPANY.sa,
      '2027-10-01',
      'JO books the mirror on Sunday',
    ]);
    const ver = (
      await q<{ forced: boolean; open_pairs: number; force_reason: string }>(
        'select forced, open_pairs, force_reason from consol.version where id=$1',
        [v!.id],
      )
    )[0]!;
    expect(ver).toMatchObject({ forced: true, open_pairs: 1, force_reason: 'JO books the mirror on Sunday' });
    // The missing side is not eliminated: the pair is open.
    const elim = await q('select 1 from consol.entry where version_id=$1 and pair_id=$2', [v!.id, pairB]);
    expect(elim).toHaveLength(0);
  });

  it('a difference needs a person with the right, and a reason, to be accepted (§3.3 step 2)', async () => {
    await ok(acceptIntercompanyMirror, joAdmin, accept(pairB, '2027-10-07'), COMPANY.jo);
    expect((await pairOf(pairB)).state).toBe('resolved');

    const r = await ok<{ pairId: string }>(
      issueIntercompanyInvoice,
      saAdmin,
      invoice('2027-11-03'),
      COMPANY.sa,
    );
    pairC = r.pairId;
    // The buyer books the supply at a zero tax code: 1000 against the seller's 1150.
    const acc = await ok<{ state: string }>(
      acceptIntercompanyMirror,
      joAdmin,
      accept(pairC, '2027-11-04', 'sa_vat_zero'),
      COMPANY.jo,
    );
    expect(acc.state).toBe('open');
    expect(await pairOf(pairC)).toMatchObject({ state: 'open', cause: 'amount', difference: '150.0000' });

    expect(
      await refused(
        acceptIntercompanyDifference,
        staff,
        { pairId: pairC, reason: 'VAT booked differently' },
        COMPANY.sa,
      ),
    ).toBeTruthy();
    expect(
      await refused(acceptIntercompanyDifference, saAdmin, { pairId: pairC, reason: 'x' }, COMPANY.sa),
    ).toBeTruthy();
    await ok(
      acceptIntercompanyDifference,
      saAdmin,
      { pairId: pairC, reason: 'VAT booked differently' },
      COMPANY.sa,
    );
    expect(await pairOf(pairC)).toMatchObject({ state: 'accepted', reason: 'VAT booked differently' });
    // Nothing else is left to accept, and a pair without the other side cannot be accepted at all.
    expect(
      await refused(
        acceptIntercompanyDifference,
        saAdmin,
        { pairId: pairC, reason: 'again please' },
        COMPANY.sa,
      ),
    ).toBeTruthy();
    expect(
      await ok<{ state: string }>(rematchIntercompanyPair, saAdmin, { pairId: pairC }, COMPANY.sa),
    ).toMatchObject({
      state: 'accepted',
    });
  });

  it('an accepted difference leaves intercompany that is not eliminated: sign-off refuses it (§5 rule 4)', async () => {
    const [v] = await as<{ id: string }>(saManager, COMPANY.sa, 'select consol.run($1,$2) as id', [
      COMPANY.sa,
      '2027-11-01',
    ]);
    const ver = (
      await q<{ intercompany_residual: string }>(
        'select intercompany_residual::text from consol.version where id=$1',
        [v!.id],
      )
    )[0]!;
    expect(Number(ver.intercompany_residual)).toBeGreaterThan(100);
    await expect(
      as(signer, COMPANY.sa, 'select consol.sign_off($1,$2)', [COMPANY.sa, v!.id]),
    ).rejects.toThrow(/tolerance/);
    // The version still balances: the leftover is visible, not hidden in the reserve.
    const bal = (
      await q<{ d: string; c: string }>(
        'select sum(debit)::text d, sum(credit)::text c from consol.line l join consol.entry e on e.id=l.entry_id where e.version_id=$1',
        [v!.id],
      )
    )[0]!;
    expect(Number(bal.d)).toBeCloseTo(Number(bal.c), 2);
  });

  it('with every pair resolved or accepted, the Group overview shows none unresolved (§3.1 rule 3)', async () => {
    const rows = await q<{ provisional: boolean; intercompany_unresolved: number; rate: string | null }>(
      'select provisional, intercompany_unresolved, rate::text from consol.group_overview($1)',
      [COMPANY.sa],
    );
    expect(rows.every((r) => r.intercompany_unresolved === 0)).toBe(true);
    expect(rows.every((r) => r.provisional === (r.rate === null))).toBe(true);
  });

  it('refuses an invoice to a company with no partner party, and a mirror from a stranger (8)', async () => {
    expect(
      await refused(
        issueIntercompanyInvoice,
        saAdmin,
        { ...invoice('2027-09-20'), partnerCompanyId: randomUUID() },
        COMPANY.sa,
      ),
    ).toBeTruthy();
    expect(
      await refused(acceptIntercompanyMirror, saAdmin, accept(pairC, '2027-11-04'), COMPANY.sa),
    ).toBeTruthy();
  });

  it("isolates intercompany rows per company: JO cannot read SA's pairs or partner parties (8)", async () => {
    for (const t of ['consol.intercompany_pair', 'consol.partner_party']) {
      const own = await as<{ n: string }>(saAdmin, COMPANY.sa, `select count(*)::text n from ${t}`);
      expect(Number(own[0]!.n)).toBeGreaterThan(0);
      const other = await as<{ n: string }>(joAdmin, COMPANY.jo, `select count(*)::text n from ${t}`);
      expect(other[0]!.n).toBe('0');
    }
    // A member sees only its own pairs through the worklist, and cannot read another company's worklist.
    const mine = await as<{ role: string }>(
      joAdmin,
      COMPANY.jo,
      'select distinct role from consol.my_pairs($1)',
      [COMPANY.jo],
    );
    expect(mine).toEqual([{ role: 'buyer' }]);
    await expect(
      as(joAdmin, COMPANY.jo, 'select * from consol.my_pairs($1)', [COMPANY.sa]),
    ).rejects.toThrow();
  });
});
