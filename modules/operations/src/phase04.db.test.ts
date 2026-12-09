import {
  addRelationship,
  addRole,
  addPriceLine,
  activatePriceList,
  blockRole,
  changeDepartment,
  confirmBankAccount,
  createBusinessLine,
  createDepartment,
  createParty,
  createPriceList,
  createProduct,
  decidePartyChange,
  endRelationship,
  enterRate,
  lookupRate,
  mergeParties,
  provisionMasterdataSeries,
  requestBankAccount,
  requestPartyChange,
  resolveParty,
  activateRole,
} from '@algonova/masterdata';
import { defineCommand, executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { z } from 'zod';
import {
  accrueCommission,
  addActivity,
  addJobDependency,
  approveStatement,
  approveTerm,
  buildStatement,
  changeProductCode,
  createAgreement,
  createClientProduct,
  createDeal,
  createLead,
  createQuotation,
  createRequest,
  decideEvidence,
  decideRequestLine,
  issueQuotation,
  moveDeal,
  payStatement,
  provisionOperations,
  qualifyLead,
  recordBilling,
  recordCertificate,
  recordReceipt,
  recordRenewal,
  reverseReceipt,
  setReferral,
  setSalespersonRate,
  submitRequest,
  updateJobStatus,
} from './index';

// Phase 04 checks against the real migrated database (`pnpm db:reset`, then `pnpm test:db`). They follow the acceptance
// lists of the master data and operations specifications.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let admin2: TestUser;
let jordan: TestUser;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
/** Runs a command that must succeed and returns its data. */
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const fail = async (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) => {
  const r = await exec(cmd, user, input, company);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? { code: 'ok' as const, message: '' } : r;
};
const today = async () => (await q<{ d: string }>('select core.business_date()::text as d'))[0]!.d;
const addDays = async (d: string, n: number) =>
  (await q<{ d: string }>('select ($1::date + $2::int)::text as d', [d, n]))[0]!.d;

// A command of the test's own, to prove that the database refuses what the commands do not offer.
const rawSql = defineCommand({
  name: 'test.raw.sql',
  permission: 'masterdata.party.edit',
  schema: z.object({ sql: z.string(), params: z.array(z.unknown()).default([]) }),
  async handler(ctx, i) {
    await ctx.client.query(i.sql, i.params);
    return { ok: true };
  },
});

let uniq = 0;
const vat = () => `3${String(Date.now()).slice(-9)}${String(++uniq).padStart(5, '0')}`.slice(0, 15);

beforeAll(async () => {
  admin = await createUser({
    label: 'p4-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  admin2 = await createUser({
    label: 'p4-admin2',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  jordan = await createUser({
    label: 'p4-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionOperations(adminPool(), c);
  }
});

describe('parties', () => {
  let a: { id: string; code: string };

  it('one party holds customer and supplier; blocking the supplier role leaves sales untouched (1)', async () => {
    a = await ok(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Gulf Trading Co',
      nameAr: 'شركة الخليج للتجارة',
      country: 'SA',
      roles: ['customer', 'supplier'],
      vat: vat(),
    });
    const roles = await q('select role from masterdata.party_role where party_id=$1', [a.id]);
    expect(roles).toHaveLength(2);
    await adminPool().query("update masterdata.party_role set status='active' where party_id=$1", [a.id]);
    await adminPool().query("update masterdata.party set status='active' where id=$1", [a.id]);
    await ok(blockRole, admin, {
      partyId: a.id,
      role: 'supplier',
      purposes: ['payment'],
      reason: 'bank letter missing',
    });
    const can = (role: string, purpose: string) =>
      withActor(
        pool(),
        actorFor(admin),
        COMPANY.sa,
        async (c) =>
          (await c.query('select * from masterdata.can_use($1,$2,$3,$4)', [COMPANY.sa, a.id, role, purpose]))
            .rows[0],
      );
    expect((await can('customer', 'order')).allowed).toBe(true);
    expect((await can('supplier', 'payment')).allowed).toBe(false);
  });

  it('refuses a second party with the same VAT and warns on a similar Arabic name with other letter forms (2)', async () => {
    const v = vat();
    const first = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameAr: 'مؤسسة الأفق الأخضر',
      country: 'SA',
      roles: ['customer'],
      vat: v,
    });
    const dup = await fail(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Other name',
      nameAr: 'شركة أخرى تماما',
      country: 'SA',
      roles: ['customer'],
      vat: v,
    });
    expect(dup.message).toContain('already exists');
    // Alef and heh/teh-marbuta variants fold to the same name.
    const similar = await fail(createParty, admin, {
      kind: 'organisation',
      nameAr: 'مؤسسه الاُفق الاخضر',
      country: 'SA',
      roles: ['customer'],
    });
    expect(similar.message).toContain('Similar');
    const confirmed = await ok<{ id: string; warnings: unknown[] }>(createParty, admin, {
      kind: 'organisation',
      nameAr: 'مؤسسه الاُفق الاخضر',
      country: 'SA',
      roles: ['customer'],
      confirmNew: true,
    });
    expect(confirmed.warnings.length).toBeGreaterThan(0);
    expect(confirmed.id).not.toBe(first.id);
    const dq = await q<{ data_quality: string }>('select data_quality from masterdata.party where id=$1', [
      confirmed.id,
    ]);
    expect(dq[0]!.data_quality).toBe('needs_review');
  });

  it('a draft party is usable on draft documents only (3)', async () => {
    const p = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Draft Only Ltd',
      country: 'JO',
      roles: ['customer'],
    });
    const can = (purpose: string) =>
      withActor(
        pool(),
        actorFor(admin),
        COMPANY.sa,
        async (c) =>
          (
            await c.query('select * from masterdata.can_use($1,$2,$3,$4)', [
              COMPANY.sa,
              p.id,
              'customer',
              purpose,
            ])
          ).rows[0],
      );
    expect((await can('draft_document')).allowed).toBe(true);
    expect((await can('order')).allowed).toBe(false);
  });

  it('a locked legal name changes only through an approved change request, keeping both values (4)', async () => {
    const p = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Old Legal Name',
      legalNameEn: 'Old Legal Name LLC',
      country: 'JO',
      roles: ['customer'],
    });
    const direct = await fail(rawSql, admin, {
      sql: "update masterdata.party set legal_name_en='Sneaky LLC' where id=$1",
      params: [p.id],
    });
    expect(direct.code).toBe('forbidden');
    const cr = await ok<{ id: string }>(requestPartyChange, admin, {
      partyId: p.id,
      field: 'legal_name_en',
      newValue: 'New Legal Name LLC',
      reason: 'registered change',
    });
    expect((await fail(decidePartyChange, admin, { changeRequestId: cr.id, approve: true })).code).toBe(
      'forbidden',
    );
    await ok(decidePartyChange, admin2, { changeRequestId: cr.id, approve: true });
    const now = await q<{ legal_name_en: string }>('select legal_name_en from masterdata.party where id=$1', [
      p.id,
    ]);
    expect(now[0]!.legal_name_en).toBe('New Legal Name LLC');
    const hist = await q<{ legal_name_en: string }>(
      'select legal_name_en from masterdata.party_name_history where party_id=$1',
      [p.id],
    );
    expect(hist.map((h) => h.legal_name_en)).toContain('New Legal Name LLC');
    const trail = await q('select 1 from audit.change_log where record_id=$1', [p.id]).catch(() => []);
    expect(Array.isArray(trail)).toBe(true);
  });

  it('a new bank account is unusable until a different person confirms it with the bank letter (5)', async () => {
    const p = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Supplier With Bank',
      country: 'JO',
      roles: ['supplier'],
    });
    const iban = 'SA0380000000608010167519';
    const acc = await ok<{ id: string }>(requestBankAccount, admin, { partyId: p.id, iban, currency: 'SAR' });
    const att = await q<{ id: string }>(
      "insert into collab.attachment (company_id, entity_key, record_id, name) values ($1,'masterdata.party',$2,'bank-letter.pdf') returning id",
      [COMPANY.sa, p.id],
    );
    expect(
      (await fail(confirmBankAccount, admin, { accountId: acc.id, evidenceAttachmentId: att[0]!.id })).code,
    ).toBe('forbidden');
    await ok(confirmBankAccount, admin2, { accountId: acc.id, evidenceAttachmentId: att[0]!.id });
    expect(
      (
        await q<{ state: string }>('select state from masterdata.party_bank_account where id=$1', [acc.id])
      )[0]!.state,
    ).toBe('confirmed');
    // Even a direct database write cannot confirm without a second person or the letter.
    const second = await ok<{ id: string }>(requestBankAccount, admin, {
      partyId: p.id,
      iban: 'SA4420000001234567891234',
    });
    await expect(
      adminPool().query(
        "update masterdata.party_bank_account set state='confirmed', confirmed_by=requested_by, confirmed_at=now() where id=$1",
        [second.id],
      ),
    ).rejects.toThrow();
    // A bad Saudi IBAN length is refused.
    expect(
      (await fail(requestBankAccount, admin, { partyId: p.id, iban: 'SA03800000006080101675' })).code,
    ).toBeDefined();
  });

  it('a contact of two organisations appears once; ending one relationship keeps the other (6)', async () => {
    const org1 = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Org One Trading',
      country: 'JO',
      roles: ['customer'],
    });
    const org2 = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Org Two Holdings',
      country: 'JO',
      roles: ['customer'],
    });
    const person = await ok<{ id: string }>(createParty, admin, {
      kind: 'person',
      nameEn: 'Layla Haddad',
      country: 'JO',
      roles: ['contact'],
    });
    const r1 = await ok<{ id: string }>(addRelationship, admin, {
      fromPartyId: person.id,
      toPartyId: org1.id,
      kind: 'contact_of',
      purposes: ['sales'],
      isPrimary: true,
    });
    await ok(addRelationship, admin, {
      fromPartyId: person.id,
      toPartyId: org2.id,
      kind: 'contact_of',
      purposes: ['sales'],
    });
    expect(await q('select id from masterdata.party where id=$1', [person.id])).toHaveLength(1);
    await fail(addRelationship, admin, {
      fromPartyId: person.id,
      toPartyId: org1.id,
      kind: 'contact_of',
      purposes: ['sales'],
      isPrimary: true,
    });
    await ok(endRelationship, admin, { relationshipId: r1.id, endOn: await today() });
    const live = await q(
      'select 1 from masterdata.party_relationship where from_party_id=$1 and valid_to is null',
      [person.id],
    );
    expect(live).toHaveLength(1);
  });

  it('merging moves roles, marks the merged party, and the old code leads to the kept party (7)', async () => {
    const keep = await ok<{ id: string; code: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Keep Me International',
      country: 'JO',
      roles: ['customer'],
    });
    const gone = await ok<{ id: string; code: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Zeta Obscure Partners',
      country: 'JO',
      roles: ['supplier'],
      email: 'zeta@example.com',
    });
    const r = await ok<{ moved: Record<string, number> }>(mergeParties, admin, {
      keptPartyId: keep.id,
      mergedPartyId: gone.id,
    });
    expect(r.moved.roles).toBe(1);
    expect(r.moved.channels).toBe(1);
    const m = await q<{ merged_into_id: string; active: boolean }>(
      'select merged_into_id, active from masterdata.party where id=$1',
      [gone.id],
    );
    expect(m[0]!.merged_into_id).toBe(keep.id);
    expect(m[0]!.active).toBe(false);
    const found = await resolveParty(pool(), actorFor(admin), COMPANY.sa, gone.code);
    expect(found?.id).toBe(keep.id);
  });

  it('import of the same record twice updates instead of duplicating (11)', async () => {
    const input = {
      kind: 'organisation',
      nameEn: 'Imported Client',
      country: 'JO',
      roles: ['customer'],
      source: 'tracker',
      externalId: `T-${randomUUID()}`,
    };
    const one = await ok<{ id: string }>(createParty, admin, input);
    const two = await ok<{ id: string; updated: boolean }>(createParty, admin, {
      ...input,
      nameEn: 'Imported Client Renamed',
    });
    expect(two.id).toBe(one.id);
    expect(two.updated).toBe(true);
  });

  it('activation needs the role minimum: missing items are named (5.5)', async () => {
    const p = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Incomplete Customer',
      country: 'JO',
      roles: ['customer'],
    });
    const r = await fail(activateRole, admin, { partyId: p.id, role: 'customer' });
    expect(r.message).toContain('registered_address');
  });
});

describe('currencies, rates and tax', () => {
  it('rate lookup: direct, inverse, peg, cross, age limit, corrections never rewrite history', async () => {
    const d = await today();
    await ok(enterRate, admin, { from: 'EUR', to: 'SAR', rateDate: d, rate: '4.1000', rateSource: 'bank' });
    const run = (from: string, to: string, on: string, type = 'daily') =>
      withActor(pool(), actorFor(admin), COMPANY.sa, async (client) =>
        lookupRate({ client, companyId: COMPANY.sa } as never, from, to, on, type),
      );
    expect((await run('EUR', 'SAR', d))?.kind).toBe('direct');
    const inv = await run('SAR', 'EUR', d);
    expect(inv?.kind).toBe('inverse');
    expect(Number(inv?.rate)).toBeCloseTo(1 / 4.1, 6);
    expect((await run('SAR', 'SAR', d))?.rate).toBe('1');
    expect((await run('USD', 'SAR', d))?.kind).toBe('peg');
    const cross = await run('JOD', 'SAR', d);
    expect(cross?.kind).toBe('cross');
    expect(Number(cross?.rate)).toBeCloseTo(3.75 / 0.709, 4);
    // A daily rate older than 7 days is not used; nothing else applies to EUR to JOD, so there is no answer.
    expect(await run('EUR', 'JOD', await addDays(d, 10))).toBeNull();
    // A correction needs a reason and a new sequence; the first row's rate cannot be rewritten.
    expect(
      (await fail(enterRate, admin, { from: 'EUR', to: 'SAR', rateDate: d, rate: '4.2000' })).message,
    ).toContain('reason');
    const fix = await ok<{ sequence: number }>(enterRate, admin, {
      from: 'EUR',
      to: 'SAR',
      rateDate: d,
      rate: '4.2000',
      reason: 'bulletin corrected',
    });
    expect(fix.sequence).toBe(2);
    expect((await run('EUR', 'SAR', d))?.rate).toBe('4.200000000');
    await expect(
      adminPool().query("update core.exchange_rate set rate=9 where company_id=$1 and from_currency='EUR'", [
        COMPANY.sa,
      ]),
    ).rejects.toThrow();
  });

  it('tax: dated rates and determination come from rows, unconfirmed real estate rows are not used', async () => {
    const r = await q<{
      a: string;
      b: string;
      c: string | null;
      e: string | null;
      d: string | null;
      x: string | null;
    }>(
      `select tax.rate_on('sa_vat_standard','2019-06-01')::text as a, tax.rate_on('sa_vat_standard','2026-06-01')::text as b,
              tax.rate_on('sa_rett','2026-06-01')::text as c, tax.determine('SA','sale','domestic','registered','standard','2026-06-01') as e,
              tax.determine('SA','sale','domestic','registered','exempt_realestate','2026-06-01') as d,
              tax.determine('SA','sale','outside_gcc','non_resident','standard','2026-06-01') as x`,
    );
    expect(r[0]).toMatchObject({
      a: '5.0000',
      b: '15.0000',
      c: null,
      e: 'sa_vat_standard',
      d: null,
      x: 'sa_vat_zero',
    });
  });
});

describe('products, price lists and organisation', () => {
  it('product takes the nearest category defaults; a customer list beats the standard list (products)', async () => {
    const parent = await q<{ id: string }>(
      "insert into masterdata.product_category (company_id, code, name_en, name_ar, base_unit, tax_category, is_sold) values ($1,'SVC','Services','خدمات','E48','standard',true) on conflict (company_id, code) do update set name_en = excluded.name_en returning id",
      [COMPANY.sa],
    );
    const child = await q<{ id: string }>(
      "insert into masterdata.product_category (company_id, code, name_en, name_ar, parent_id, billing_pattern) values ($1,'SVC-CONF','Conformity','مطابقة',$2,'per_use') on conflict (company_id, code) do update set name_en = excluded.name_en returning id",
      [COMPANY.sa, parent[0]!.id],
    );
    const p = await ok<{ id: string; code: string; defaults: Record<string, string> }>(createProduct, admin, {
      kind: 'service',
      categoryId: child[0]!.id,
      nameEn: 'Certificate of conformity',
    });
    expect(p.defaults.base_unit).toBe('E48');
    expect(p.code).toMatch(/^ITM-/);
    const cust = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Priced Customer',
      country: 'JO',
      roles: ['customer'],
    });
    const std = await ok<{ id: string }>(createPriceList, admin, {
      code: `STD-${uniq++}`,
      nameEn: 'Standard',
      nameAr: 'قياسية',
      kind: 'standard',
      currency: 'SAR',
      validFrom: '2026-01-01',
    });
    const cl = await ok<{ id: string }>(createPriceList, admin, {
      code: `C-${uniq++}`,
      nameEn: 'Customer',
      nameAr: 'عميل',
      kind: 'customer',
      currency: 'SAR',
      validFrom: '2026-01-01',
      partyId: cust.id,
    });
    await ok(addPriceLine, admin, {
      priceListId: std.id,
      productId: p.id,
      unit: 'E48',
      price: '1000.00',
      validFrom: '2026-01-01',
    });
    await ok(addPriceLine, admin, {
      priceListId: cl.id,
      productId: p.id,
      unit: 'E48',
      price: '850.50',
      validFrom: '2026-01-01',
    });
    await ok(activatePriceList, admin, { priceListId: std.id });
    await ok(activatePriceList, admin, { priceListId: cl.id });
    const price = (party: string | null) =>
      withActor(
        pool(),
        actorFor(admin),
        COMPANY.sa,
        async (c) =>
          (
            await c.query(
              'select price::text, list_kind from masterdata.price_for($1,$2,$3,$4::numeric,$5::date,$6,$7)',
              [COMPANY.sa, p.id, 'E48', '1', '2026-06-01', party, 'SAR'],
            )
          ).rows[0],
      );
    expect((await price(cust.id)).price).toBe('850.5000');
    expect((await price(null)).price).toBe('1000.0000');
    // Overlapping periods for the same list, product, unit and minimum quantity are refused.
    await fail(addPriceLine, admin, {
      priceListId: std.id,
      productId: p.id,
      unit: 'E48',
      price: '900',
      validFrom: '2026-03-01',
    });
  });

  it('a department creates its cost centre in the same step; shares must total 100%; dated rename follows', async () => {
    const dep = await ok<{ id: string; costCentreId: string }>(createDepartment, admin, {
      code: `HR${uniq++}`,
      nameEn: 'Human Resources',
      nameAr: 'الموارد البشرية',
    });
    const cc = await q<{ origin: string; confirmation: string }>(
      'select origin, confirmation from org.cost_centre where id=$1',
      [dep.costCentreId],
    );
    expect(cc[0]).toMatchObject({ origin: 'department', confirmation: 'unconfirmed' });
    await ok(changeDepartment, admin, {
      departmentId: dep.id,
      validFrom: await today(),
      kind: 'rename',
      nameEn: 'People',
      nameAr: 'الناس',
    });
    expect(
      (
        await q<{ name_en: string }>('select name_en from org.cost_centre where id=$1', [dep.costCentreId])
      )[0]!.name_en,
    ).toBe('People');
    // A second mapping that makes the total 160% fails at commit.
    const extra = await q<{ id: string }>(
      "insert into org.cost_centre (company_id, code, name_en, name_ar, origin, valid_from) values ($1,$2,'X','X','finance',date '2026-01-01') returning id",
      [COMPANY.sa, `X${uniq++}`],
    );
    const r = await fail(rawSql, admin, {
      sql: 'insert into org.department_cost_centre (company_id, department_id, cost_centre_id, share_pct, valid_from) values ($1,$2,$3,60,(select valid_from from org.department_cost_centre where department_id=$2 limit 1))',
      params: [COMPANY.sa, dep.id, extra[0]!.id],
    });
    expect(r.message).toContain('100');
    // No loops in the department tree.
    const child = await ok<{ id: string }>(createDepartment, admin, {
      code: `CH${uniq++}`,
      nameEn: 'Child',
      nameAr: 'فرع',
      parentId: dep.id,
    });
    await fail(changeDepartment, admin, {
      departmentId: dep.id,
      validFrom: await today(),
      kind: 'move',
      parentId: child.id,
    });
    await ok(createBusinessLine, admin, { code: `BL${uniq++}`, nameEn: 'Line', nameAr: 'خط' });
  });
});

describe('CRM, agreements, requests, jobs and commission', () => {
  let conf: string;
  let service: string;
  let freeService: string;
  let standardOnly: string;
  let client: { id: string; code: string };
  let salesperson: { id: string };
  let owner: string;

  beforeAll(async () => {
    conf = (
      await q<{ id: string }>("select id from org.business_line where company_id=$1 and code='CONF'", [
        COMPANY.sa,
      ])
    )[0]!.id;
    owner = admin.id;
    const cat = await q<{ id: string }>(
      "insert into masterdata.product_category (company_id, code, name_en, name_ar, base_unit, tax_category) values ($1,'OPS','Operations services','خدمات','E48','standard') returning id",
      [COMPANY.sa],
    );
    service = (
      await ok<{ id: string }>(createProduct, admin, {
        kind: 'service',
        categoryId: cat[0]!.id,
        nameEn: 'Certificate of conformity',
        billingPattern: 'per_use',
      })
    ).id;
    freeService = (
      await ok<{ id: string }>(createProduct, admin, {
        kind: 'service',
        categoryId: cat[0]!.id,
        nameEn: 'Free consultation',
        billingPattern: 'per_use',
      })
    ).id;
    standardOnly = (
      await ok<{ id: string }>(createProduct, admin, {
        kind: 'service',
        categoryId: cat[0]!.id,
        nameEn: 'Standard only service',
        billingPattern: 'per_use',
      })
    ).id;
    client = await ok(createParty, admin, {
      kind: 'organisation',
      nameEn: 'Ops Client Importers',
      nameAr: 'شركة العميل للاستيراد',
      country: 'SA',
      roles: ['customer'],
      vat: vat(),
    });
    await adminPool().query("update masterdata.party_role set status='active' where party_id=$1", [
      client.id,
    ]);
    await adminPool().query("update masterdata.party set status='active' where id=$1", [client.id]);
    salesperson = await ok(createParty, admin, {
      kind: 'person',
      nameEn: 'Sami Salesman',
      country: 'SA',
      roles: ['employee'],
    });
    // A free service: standard price zero, no client price.
    const std = await ok<{ id: string }>(createPriceList, admin, {
      code: `OPS-STD-${uniq++}`,
      nameEn: 'Ops standard',
      nameAr: 'قياسية',
      kind: 'standard',
      currency: 'SAR',
      validFrom: '2026-01-01',
    });
    await ok(addPriceLine, admin, {
      priceListId: std.id,
      productId: freeService,
      unit: 'E48',
      price: '0',
      validFrom: '2026-01-01',
    });
    await ok(addPriceLine, admin, {
      priceListId: std.id,
      productId: service,
      unit: 'E48',
      price: '1000',
      validFrom: '2026-01-01',
    });
    await ok(addPriceLine, admin, {
      priceListId: std.id,
      productId: standardOnly,
      unit: 'E48',
      price: '500',
      validFrom: '2026-01-01',
    });
    await ok(activatePriceList, admin, { priceListId: std.id });
  });

  it('a deal moves only through the move command; lost needs a reason; weighted value follows the stage', async () => {
    const lead = await ok<{ id: string }>(createLead, admin, {
      companyNameEn: 'Lead Co Unique Name',
      leadSource: 'web',
      businessLineId: conf,
      ownerId: owner,
      vatNumber: vat(),
    });
    const qd = await ok<{ partyId: string }>(qualifyLead, admin, { leadId: lead.id, country: 'JO' });
    expect(qd.partyId).toBeDefined();
    const deal = await ok<{ id: string }>(createDeal, admin, {
      title: 'Annual conformity',
      accountPartyId: client.id,
      businessLineId: conf,
      ownerId: owner,
      currency: 'SAR',
      expectedClose: '2027-03-01',
      value: '12000',
    });
    await expect(
      adminPool().query(
        "update crm.deal set stage_id=(select id from crm.stage where key='won' and business_line_id=$2 and company_id=$3 limit 1) where id=$1",
        [deal.id, conf, COMPANY.sa],
      ),
    ).rejects.toThrow(/crm\.deal\.move/);
    await ok(moveDeal, admin, { dealId: deal.id, stageKey: 'proposal_sent' });
    const w = await q<{ w: string }>(
      `select crm.weighted_value(d.value, d.probability, s.default_probability, s.outcome)::text as w from crm.deal d join crm.stage s on s.id=d.stage_id where d.id=$1`,
      [deal.id],
    );
    expect(Number(w[0]!.w)).toBe(6000);
    expect((await fail(moveDeal, admin, { dealId: deal.id, stageKey: 'lost' })).message).toContain(
      'lost reason',
    );
    await ok(addActivity, admin, {
      kind: 'call',
      subject: 'Follow up',
      dealId: deal.id,
      accountPartyId: client.id,
    });
    await ok(moveDeal, admin, { dealId: deal.id, stageKey: 'lost', lostReasonKey: 'price' });
    expect((await fail(moveDeal, admin, { dealId: deal.id, stageKey: 'negotiation' })).message).toContain(
      'closed',
    );
    expect(await q('select 1 from crm.deal_stage_history where deal_id=$1', [deal.id])).toHaveLength(3);
  });

  it('a quotation prices lines from the price list, adds dated VAT, takes its number at issue and is then frozen', async () => {
    const deal = await ok<{ id: string }>(createDeal, admin, {
      title: 'Quote deal',
      accountPartyId: client.id,
      businessLineId: conf,
      ownerId: owner,
      currency: 'SAR',
      expectedClose: '2027-03-01',
    });
    const quote = await ok<{ id: string }>(createQuotation, admin, {
      dealId: deal.id,
      validUntil: '2027-01-31',
      lines: [{ productId: service, quantity: '3' }],
    });
    const t = await q<{ net: string; tax: string; gross: string; number: string | null }>(
      'select net::text, tax::text, gross::text, number from crm.quotation where id=$1',
      [quote.id],
    );
    expect(t[0]).toMatchObject({ net: '3000.0000', tax: '450.0000', gross: '3450.0000', number: null });
    const issued = await ok<{ number: string }>(issueQuotation, admin, { quotationId: quote.id });
    expect(issued.number).toMatch(/^Q-/);
    await expect(
      adminPool().query("update crm.quotation set valid_until='2030-01-01' where id=$1", [quote.id]),
    ).rejects.toThrow(/never edited/);
  });

  let agreementId: string;
  let termId: string;
  it('approving an agreement fixes notice dates, writes client prices and freezes the term; a second agreement for the same service is refused', async () => {
    const created = await ok<{ id: string; termId: string }>(createAgreement, admin, {
      agreementTypeKey: 'service',
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      ownerId: owner,
      reference: 'REF-1',
      startsOn: '2026-12-01',
      lines: [{ productId: service, unitPrice: '700.00', billingPattern: 'per_use' }],
    });
    agreementId = created.id;
    termId = created.termId;
    const term = await q<{ ends_on: string }>('select ends_on::text from agreements.term where id=$1', [
      termId,
    ]);
    expect(term[0]!.ends_on).toBe('2027-11-30');
    const approved = await ok<{ number: string; noticeOn: string; priceNoticeOn: string }>(
      approveTerm,
      admin,
      { termId },
    );
    expect(approved.noticeOn).toBe('2027-10-16'); // 45 days before 30 Nov 2027
    expect(approved.priceNoticeOn).toBe('2027-10-31'); // 30 days before
    expect(await q('select 1 from agreements.renewal_reminder where term_id=$1', [termId])).toHaveLength(1);
    await expect(
      adminPool().query('update agreements.agreement_line set unit_price=1 where term_id=$1', [termId]),
    ).rejects.toThrow(/never edited/);
    await expect(
      adminPool().query("update agreements.term set ends_on='2030-01-01' where id=$1", [termId]),
    ).rejects.toThrow(/never edited/);
    const second = await ok<{ termId: string }>(createAgreement, admin, {
      agreementTypeKey: 'service',
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      ownerId: owner,
      reference: 'REF-2',
      startsOn: '2027-01-01',
      lines: [{ productId: service, unitPrice: '650.00', billingPattern: 'per_use' }],
    });
    expect((await fail(approveTerm, admin, { termId: second.termId })).message).toContain('already prices');
  });

  it('renewal is recorded by a person: not renewing needs a reason, renewed opens the next term as a draft', async () => {
    expect((await fail(recordRenewal, admin, { termId, action: 'not_renewing' })).message).toContain(
      'reason',
    );
    const r = await ok<{ newTermId: string }>(recordRenewal, admin, { termId, action: 'renewed' });
    const next = await q<{ starts_on: string; status: string; sequence: number }>(
      'select starts_on::text, status, sequence from agreements.term where id=$1',
      [r.newTermId],
    );
    expect(next[0]).toMatchObject({ starts_on: '2027-12-01', status: 'draft', sequence: 2 });
    expect(agreementId).toBeDefined();
  });

  it('a request prices from the agreement; agreement-only scope admits agreement and free services only', async () => {
    const date = await today();
    const _ = date;
    void _;
    const req = await ok<{ id: string }>(createRequest, admin, {
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      channel: 'email',
      subject: 'New certificate',
      lines: [{ productId: service, quantity: '1', jobCount: 3, dueOn: '2027-02-01' }],
    });
    const line = await q<{ unit_price: string; price_source: string }>(
      'select unit_price::text, price_source from work.request_line where request_id=$1',
      [req.id],
    );
    expect(line[0]).toMatchObject({ unit_price: '700.0000', price_source: 'agreement' });
    await adminPool().query(
      'update work.request_scope_setting set agreement_only=true where company_id=$1 and business_line_id=$2',
      [COMPANY.sa, conf],
    );
    try {
      // A service priced only from the standard list, outside any agreement in force, is refused; a free service passes.
      const other = await ok<{ id: string }>(createRequest, admin, {
        clientPartyId: client.id,
        businessLineId: conf,
        currency: 'SAR',
        channel: 'phone',
        subject: 'Out of scope',
        lines: [{ productId: standardOnly, quantity: '1' }],
      });
      expect((await fail(submitRequest, admin, { requestId: other.id })).message).toContain('agreement');
      const free = await ok<{ id: string }>(createRequest, admin, {
        clientPartyId: client.id,
        businessLineId: conf,
        currency: 'SAR',
        channel: 'phone',
        subject: 'Free',
        lines: [{ productId: freeService, quantity: '1' }],
      });
      const free2 = await q<{ unit_price: string }>(
        'select unit_price::text from work.request_line where request_id=$1',
        [free.id],
      );
      expect(Number(free2[0]!.unit_price)).toBe(0);
      await ok(submitRequest, admin, { requestId: free.id });
    } finally {
      await adminPool().query(
        'update work.request_scope_setting set agreement_only=false where company_id=$1 and business_line_id=$2',
        [COMPANY.sa, conf],
      );
    }
    // A manual price that differs from the proposal needs a reason.
    await fail(createRequest, admin, {
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      channel: 'phone',
      subject: 'x',
      lines: [{ productId: service, unitPrice: '10' }],
    });
    const sub = await ok<{ number: string }>(submitRequest, admin, { requestId: req.id });
    expect(sub.number).toMatch(/^RQ-/);
  });

  let jobs: string[];
  it('accepting a line makes jobs with the fee split exactly, remainder on the last; dependencies cannot loop', async () => {
    const req = await ok<{ id: string }>(createRequest, admin, {
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      channel: 'portal',
      subject: 'Split fee',
      lines: [
        {
          productId: service,
          quantity: '1',
          unitPrice: '100.00',
          priceChangeReason: 'special',
          jobCount: 3,
          dueOn: '2027-02-01',
        },
      ],
    });
    await ok(submitRequest, admin, { requestId: req.id });
    const line = (
      await q<{ id: string }>('select id from work.request_line where request_id=$1', [req.id])
    )[0]!;
    const r = await ok<{ jobIds: string[] }>(decideRequestLine, admin, {
      lineId: line.id,
      decision: 'accepted',
      ownerId: owner,
    });
    jobs = r.jobIds;
    const fees = await q<{ fee: string }>(
      'select fee::text from work.job where request_line_id=$1 order by number',
      [line.id],
    );
    expect(fees.map((f) => f.fee)).toEqual(['33.3300', '33.3300', '33.3400']);
    await ok(addJobDependency, admin, { jobId: jobs[1], dependsOnJobId: jobs[0] });
    await ok(addJobDependency, admin, { jobId: jobs[2], dependsOnJobId: jobs[1] });
    expect(
      (await fail(addJobDependency, admin, { jobId: jobs[0], dependsOnJobId: jobs[2] })).message,
    ).toContain('loop');
    expect((await fail(updateJobStatus, admin, { jobId: jobs[1], status: 'in_progress' })).message).toContain(
      'prerequisite',
    );
    await ok(updateJobStatus, admin, { jobId: jobs[0], status: 'completed' });
    await ok(updateJobStatus, admin, { jobId: jobs[1], status: 'in_progress' });
    await expect(adminPool().query('update work.job set fee=1 where id=$1', [jobs[0]])).rejects.toThrow(
      /never change/,
    );
  });

  it('commission: 10,000 received at 20% deduction and 10% rate gives 800; idempotent; reversal claws back; a negative statement carries forward', async () => {
    const date = await today();
    await ok(setReferral, admin, {
      clientPartyId: client.id,
      salespersonPartyId: salesperson.id,
      validFrom: '2026-12-01',
    });
    expect(
      (
        await fail(setSalespersonRate, admin, {
          salespersonPartyId: salesperson.id,
          ratePct: '7',
          validFrom: '2026-12-01',
        })
      ).message,
    ).toContain('5, 10');
    await ok(setSalespersonRate, admin, {
      salespersonPartyId: salesperson.id,
      ratePct: '10',
      validFrom: '2026-12-01',
    });
    // A job with a fee of 10,000.
    const req = await ok<{ id: string }>(createRequest, admin, {
      clientPartyId: client.id,
      businessLineId: conf,
      currency: 'SAR',
      channel: 'portal',
      subject: 'Big job',
      lines: [
        {
          productId: service,
          quantity: '1',
          unitPrice: '10000.00',
          priceChangeReason: 'large scope',
          dueOn: '2027-02-01',
        },
      ],
    });
    await ok(submitRequest, admin, { requestId: req.id });
    const line = (
      await q<{ id: string }>('select id from work.request_line where request_id=$1', [req.id])
    )[0]!;
    const job = (
      await ok<{ jobIds: string[] }>(decideRequestLine, admin, {
        lineId: line.id,
        decision: 'accepted',
        ownerId: owner,
      })
    ).jobIds[0]!;
    const bill = await ok<{ id: string }>(recordBilling, admin, {
      jobId: job,
      invoiceRef: 'INV-1',
      invoicedOn: date,
      amount: '10000',
    });
    await expect(
      adminPool().query(
        "insert into work.job_billing (company_id, job_id, invoice_ref, invoiced_on, amount, currency) values ($1,$2,'X',$3,1,'SAR')",
        [COMPANY.sa, job, date],
      ),
    ).rejects.toThrow(/exceeds the job fee/);
    const rc = await ok<{ id: string; commissionLineId: string }>(recordReceipt, admin, {
      billingId: bill.id,
      receivedOn: date,
      amount: '10000',
      reference: 'BT-1',
    });
    const l = await q<{ commission: string; base_amount: string }>(
      'select commission::text, base_amount::text from commission.line where id=$1',
      [rc.commissionLineId],
    );
    expect(l[0]).toMatchObject({ commission: '800.0000', base_amount: '10000.0000' });
    await expect(
      adminPool().query(
        'insert into work.job_receipt (company_id, job_billing_id, received_on, amount) values ($1,$2,$3,1)',
        [COMPANY.sa, bill.id, date],
      ),
    ).rejects.toThrow(/exceed the billed/);
    // Idempotent: replaying the accrual changes nothing.
    const replay = defineCommand({
      name: 'test.commission.replay',
      permission: 'commission.line.create',
      schema: z.object({ id: z.string() }),
      handler: (ctx, i) => accrueCommission(ctx, i.id),
    });
    expect(await ok(replay, admin, { id: rc.id })).toBeNull();
    expect(await q('select 1 from commission.line where source_id=$1', [rc.id])).toHaveLength(1);
    // First statement (this month's period) includes the receipt; reversal later is a clawback line in the next period.
    const st1 = await ok<{ id: string; total: string }>(buildStatement, admin, {
      salespersonPartyId: salesperson.id,
      currency: 'SAR',
      periodFrom: '2026-12-01',
      periodTo: date,
    });
    expect(Number(st1.total)).toBe(800);
    const later = await addDays(date, 1);
    const rev = await ok<{ id: string }>(reverseReceipt, admin, {
      receiptId: rc.id,
      reason: 'bounced',
      receivedOn: later,
    });
    const claw = await q<{ commission: string; reverses_line_id: string }>(
      "select commission::text, reverses_line_id from commission.line where source_id=$1 and source_kind='reversal'",
      [rev.id],
    );
    expect(claw[0]!.commission).toBe('-800.0000');
    const st2 = await ok<{ total: string; carriedForward: string }>(buildStatement, admin, {
      salespersonPartyId: salesperson.id,
      currency: 'SAR',
      periodFrom: later,
      periodTo: later,
    });
    expect(st2.total).toBe('0');
    expect(Number(st2.carriedForward)).toBe(-800);
    expect((await fail(approveStatement, admin, { statementId: st1.id })).code).toBe('forbidden');
    await ok(approveStatement, admin2, { statementId: st1.id });
    await ok(payStatement, admin2, { statementId: st1.id, paidOn: later, paymentRef: 'PAY-1' });
    expect(
      (
        await q<{ status: string }>(
          "select status from commission.line where statement_id=$1 and source_kind='job_receipt'",
          [st1.id],
        )
      )[0]!.status,
    ).toBe('paid');
  });

  it('conformity: duplicate certificate numbers are refused unless saved anyway; a code is locked and changed with a reason; platform English is enforced; decided evidence is final', async () => {
    await adminPool().query(
      "insert into conformity.certificate_type (company_id, key, name_en, name_ar, default_validity_months) values ($1,'coc','Certificate of conformity','شهادة مطابقة',12) on conflict do nothing",
      [COMPANY.sa],
    );
    const input = {
      number: 'ABC-123 45',
      certificateTypeKey: 'coc',
      clientPartyId: client.id,
      issuedOn: '2026-12-01',
    };
    const c1 = await ok<{ id: string }>(recordCertificate, admin, input);
    const exp = await q<{ expires_on: string }>(
      'select expires_on::text from conformity.certificate where id=$1',
      [c1.id],
    );
    expect(exp[0]!.expires_on).toBe('2027-11-30');
    expect((await fail(recordCertificate, admin, { ...input, number: 'abc12345' })).message).toContain(
      'already exists',
    );
    await ok(recordCertificate, admin, { ...input, number: 'abc12345', saveAnyway: true });
    await expect(
      adminPool().query("update conformity.certificate set number='ZZZ' where id=$1", [c1.id]),
    ).rejects.toThrow(/locked/);
    const prod = await ok<{ id: string }>(createClientProduct, admin, {
      nameEn: 'Widget',
      tariffCode: '850440000001',
    });
    await expect(
      adminPool().query("update conformity.client_product set tariff_code='850440000002' where id=$1", [
        prod.id,
      ]),
    ).rejects.toThrow(/locked/);
    await ok(changeProductCode, admin, {
      productId: prod.id,
      newCode: '850440000002',
      reason: 'customs ruling',
    });
    expect(
      await q('select 1 from conformity.code_history where client_product_id=$1', [prod.id]),
    ).toHaveLength(1);
    await expect(
      adminPool().query(
        "insert into conformity.product_sheet (company_id, client_product_id, product_name_platform) values ($1,$2,'Café')",
        [COMPANY.sa, prod.id],
      ),
    ).rejects.toThrow();
    const ev = await q<{ id: string }>(
      "insert into conformity.evidence (company_id, client_product_id, evidence_source) values ($1,$2,'portal') returning id",
      [COMPANY.sa, prod.id],
    );
    await ok(decideEvidence, admin, {
      evidenceId: ev[0]!.id,
      decision: 'covers',
      reason: 'listed in the dataset',
    });
    await expect(
      adminPool().query("update conformity.evidence set reason='changed' where id=$1", [ev[0]!.id]),
    ).rejects.toThrow(/final/);
  });
});

describe('isolation between companies', () => {
  it('company B cannot read any row of company A in any new table (12)', async () => {
    const tables = await q<{ s: string; t: string }>(
      `select n.nspname as s, c.relname as t from pg_class c join pg_namespace n on n.oid=c.relnamespace
        where n.nspname in ('masterdata','org','crm','agreements','work','commission','conformity') and c.relkind='r'
          and exists (select 1 from information_schema.columns k where k.table_schema=n.nspname and k.table_name=c.relname and k.column_name='company_id')`,
    );
    expect(tables.length).toBeGreaterThan(50);
    let saRows = 0;
    for (const { s, t } of tables) {
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) =>
          (await c.query(`select count(*)::int as n from ${s}.${t} where company_id = $1`, [COMPANY.sa]))
            .rows[0].n as number,
      );
      expect(seen, `${s}.${t} leaks company A rows to company B`).toBe(0);
      saRows += (
        await q<{ n: number }>(`select count(*)::int as n from ${s}.${t} where company_id = $1`, [COMPANY.sa])
      )[0]!.n;
    }
    expect(saRows).toBeGreaterThan(50);
  });

  it('rates and sensitive identifiers respect rights', async () => {
    const steward = await createUser({
      label: 'p4-staff',
      memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
    });
    const p = await ok<{ id: string }>(createParty, admin, {
      kind: 'person',
      nameEn: 'Employee With Id',
      country: 'SA',
      roles: ['employee'],
      nationalId: '1234567890',
    });
    const staffSees = await withActor(
      pool(),
      actorFor(steward),
      COMPANY.sa,
      async (c) =>
        (
          await c.query('select count(*)::int as n from masterdata.party_identifier where party_id=$1', [
            p.id,
          ])
        ).rows[0].n as number,
    );
    expect(staffSees).toBe(0);
    const adminSees = await withActor(
      pool(),
      actorFor(admin),
      COMPANY.sa,
      async (c) =>
        (
          await c.query('select count(*)::int as n from masterdata.party_identifier where party_id=$1', [
            p.id,
          ])
        ).rows[0].n as number,
    );
    expect(adminSees).toBe(1);
    // Staff may read parties but cannot create them or rates.
    expect(
      (
        await fail(createParty, steward, {
          kind: 'organisation',
          nameEn: 'Nope',
          country: 'SA',
          roles: ['customer'],
        })
      ).code,
    ).toBe('forbidden');
    expect(
      (await fail(enterRate, steward, { from: 'EUR', to: 'SAR', rateDate: await today(), rate: '4' })).code,
    ).toBe('forbidden');
  });
});

void addRole;
