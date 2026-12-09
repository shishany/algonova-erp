import {
  addRelationship,
  createParty,
  createProduct,
  partyEntity,
  provisionMasterdataSeries,
  setImportedStatus,
} from '@algonova/masterdata';
import { executeCommand, getPool } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { queryRecords } from '@algonova/metadata';
import {
  agreementEntity,
  approveTerm,
  createDeal,
  dealEntity,
  importAgreement,
  importWork,
  jobEntity,
  provisionOperations,
  requestEntity,
} from './index';

// The import commands against the real migrated database, with made-up data only. They must be idempotent through
// source + external_id and must keep the rules of the normal commands.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
afterAll(closeAdminPool);
let admin: TestUser;
let jordan: TestUser;
type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'import',
  });
async function ok<T>(cmd: unknown, input: unknown): Promise<T> {
  const r = await exec(cmd, admin, input);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const q = async <T extends object>(sql: string, p: unknown[] = []) =>
  (await adminPool().query<T>(sql, p)).rows;
const tag = `T${Date.now().toString(36)}`;

beforeAll(async () => {
  admin = await createUser({
    label: 'trk-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  jordan = await createUser({
    label: 'trk-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionOperations(adminPool(), c);
  }
});

describe('import commands', () => {
  let party: string;
  let product: string;
  let line: string;

  it('a party and a product imported twice are found again, not duplicated', async () => {
    const mk = () =>
      ok<{ id: string; updated: boolean }>(createParty, {
        kind: 'organisation',
        confirmNew: true,
        nameEn: `Fixture Client ${tag}`,
        nameAr: `عميل تجريبي ${tag}`,
        country: 'SA',
        roles: ['customer'],
        source: 'fixture',
        externalId: `${tag}-C1`,
      });
    const first = await mk();
    const second = await mk();
    expect(second.id).toBe(first.id);
    expect(second.updated).toBe(true);
    party = first.id;
    const cat = await q<{ id: string }>(
      "select id from masterdata.product_category where company_id=$1 and code='SVC' limit 1",
      [COMPANY.sa],
    );
    const cat2 =
      cat[0] ??
      (
        await q<{ id: string }>(
          "insert into masterdata.product_category (company_id, code, name_en, name_ar, base_unit, tax_category, is_sold) values ($1,'SVC','Services','خدمات','E48','standard',true) returning id",
          [COMPANY.sa],
        )
      )[0]!;
    const mkp = () =>
      ok<{ id: string }>(createProduct, {
        kind: 'service',
        categoryId: cat2.id,
        nameEn: `Fixture service ${tag}`,
        billingPattern: 'per_use',
        code: `FX-${tag}`,
        source: 'fixture',
        externalId: `${tag}-P1`,
      });
    const p1 = await mkp();
    expect((await mkp()).id).toBe(p1.id);
    product = p1.id;
    line = (
      await q<{ id: string }>("select id from org.business_line where company_id=$1 and code='CONF'", [
        COMPANY.sa,
      ])
    )[0]!.id;
  });

  it('an imported status is for imported parties only, and a block needs a reason', async () => {
    await ok(setImportedStatus, { partyId: party, status: 'active', importInfo: { clientType: 'x' } });
    const row = await q<{ status: string; custom: { import: { clientType: string } } }>(
      'select status, custom from masterdata.party where id=$1',
      [party],
    );
    expect(row[0]!.status).toBe('active');
    expect(row[0]!.custom.import.clientType).toBe('x');
    const manual = await ok<{ id: string }>(createParty, {
      kind: 'organisation',
      confirmNew: true,
      nameEn: `Manual Client ${tag}`,
      nameAr: `عميل يدوي ${tag}`,
      country: 'SA',
      roles: ['customer'],
    });
    const r = await exec(setImportedStatus, admin, { partyId: manual.id, status: 'active' });
    expect(r.ok).toBe(false);
    const b = await exec(setImportedStatus, admin, { partyId: party, status: 'blocked' });
    expect(b.ok).toBe(false);
  });

  it('the same relationship twice is one link', async () => {
    const other = await ok<{ id: string }>(createParty, {
      kind: 'organisation',
      confirmNew: true,
      nameEn: `Fixture Parent ${tag}`,
      nameAr: `أم تجريبية ${tag}`,
      country: 'SA',
      roles: ['customer'],
      source: 'fixture',
      externalId: `${tag}-C2`,
    });
    const a = await ok<{ id: string }>(addRelationship, {
      fromPartyId: party,
      toPartyId: other.id,
      kind: 'end_client_of',
    });
    const b = await ok<{ id: string }>(addRelationship, {
      fromPartyId: party,
      toPartyId: other.id,
      kind: 'end_client_of',
    });
    expect(b.id).toBe(a.id);
  });

  it('an agreement imports once, approves through the normal command, and writes the client price', async () => {
    const input = {
      source: 'fixture',
      externalId: `${tag}-A1`,
      clientPartyId: party,
      businessLineId: line,
      currency: 'SAR',
      ownerId: admin.id,
      reference: `FX-${tag}`,
      startsOn: '2026-01-01',
      endsOn: '2026-12-31',
      signedOn: '2026-01-01',
      lines: [
        { externalId: `${tag}-A1:L1`, productId: product, unitPrice: '350.00', billingPattern: 'per_use' },
      ],
    };
    const a = await ok<{ id: string; termId: string; termStatus: string; existing: boolean }>(
      importAgreement,
      input,
    );
    const again = await ok<{ id: string; existing: boolean }>(importAgreement, input);
    expect(again.id).toBe(a.id);
    expect(again.existing).toBe(true);
    expect(a.termStatus).toBe('draft');
    const approved = await ok<{ number: string }>(approveTerm, { termId: a.termId });
    expect(approved.number).toBeTruthy();
    const lines = await q<{ n: string }>(
      'select count(*)::text n from agreements.agreement_line where company_id=$1 and source=$2 and external_id like $3',
      [COMPANY.sa, 'fixture', `${tag}%`],
    );
    expect(lines[0]!.n).toBe('1');
  });

  it('a job imports once with its request (wrapped when the old system had none) and its invoice', async () => {
    const input = {
      source: 'fixture',
      jobExternalId: `${tag}-J1`,
      clientPartyId: party,
      businessLineId: line,
      currency: 'SAR',
      productId: product,
      subject: 'Fixture subject',
      ownerId: admin.id,
      openedOn: '2026-02-01',
      dueOn: '2026-02-01',
      fee: '350.00',
      status: 'completed',
      completedOn: '2026-02-03',
      invoice: { ref: 'FX-INV-1', on: '2026-02-04', amount: '350.00' },
    };
    const j = await ok<{ jobId: string; existing: boolean }>(importWork, input);
    const again = await ok<{ jobId: string; existing: boolean }>(importWork, input);
    expect(again.jobId).toBe(j.jobId);
    expect(again.existing).toBe(true);
    const rows = await q<{ status: string; wrapper: boolean; billed: string }>(
      `select j.status, (r.custom->>'importWrapper')::boolean wrapper,
              (select coalesce(sum(amount),0)::text from work.job_billing b where b.company_id=j.company_id and b.job_id=j.id) billed
         from work.job j join work.request_line l on l.company_id=j.company_id and l.id=j.request_line_id
         join work.request r on r.company_id=l.company_id and r.id=l.request_id where j.id=$1`,
      [j.jobId],
    );
    expect(rows[0]).toMatchObject({ status: 'completed', wrapper: true });
    expect(Number(rows[0]!.billed)).toBe(350);
    // An invoice above the fee is refused by the database, whoever imports it.
    const over = await exec(importWork, admin, {
      ...input,
      jobExternalId: `${tag}-J2`,
      invoice: { ref: 'FX-INV-2', on: '2026-02-04', amount: '999.00' },
    });
    expect(over.ok).toBe(false);
  });

  it('another company cannot import for this client, and cannot see the imported rows', async () => {
    const r = await exec(
      importWork,
      jordan,
      {
        source: 'fixture',
        jobExternalId: `${tag}-J9`,
        clientPartyId: party,
        businessLineId: line,
        currency: 'JOD',
        productId: product,
        subject: 'x',
        ownerId: jordan.id,
        openedOn: '2026-02-01',
        dueOn: '2026-02-01',
        fee: '1',
        status: 'in_progress',
      },
      COMPANY.jo,
    );
    expect(r.ok).toBe(false);
    const seen = await q<{ n: string }>(
      'select count(*)::text n from work.job where company_id=$1 and source=$2',
      [COMPANY.jo, 'fixture'],
    );
    expect(seen[0]!.n).toBe('0');
  });
});

describe('screen definitions of the object pages', () => {
  it('every field of every definition is a real column of its table', async () => {
    for (const e of [partyEntity, dealEntity, agreementEntity, requestEntity, jobEntity]) {
      const cols = Object.entries(e.fields).map(([code, f]) => f.column ?? code);
      const [schema, table] = e.table.split('.');
      const found = await q<{ column_name: string }>(
        'select column_name from information_schema.columns where table_schema=$1 and table_name=$2',
        [schema, table],
      );
      const have = new Set(found.map((c) => c.column_name));
      expect(
        cols.filter((c) => !have.has(c)),
        `${e.key} names columns the table does not have`,
      ).toEqual([]);
    }
  });

  it('a deal reads through its definition, in a pipeline with no deals as well as with one', async () => {
    const party = await ok<{ id: string }>(createParty, {
      kind: 'organisation',
      confirmNew: true,
      nameEn: `Fixture Deal Client ${tag}`,
      nameAr: `عميل صفقة ${tag}`,
      country: 'SA',
      roles: ['customer'],
    });
    const line = (
      await q<{ id: string }>("select id from org.business_line where company_id=$1 and code='CONF'", [
        COMPANY.sa,
      ])
    )[0]!.id;
    const deal = await ok<{ id: string; code: string }>(createDeal, {
      title: `Fixture deal ${tag}`,
      accountPartyId: party.id,
      businessLineId: line,
      ownerId: admin.id,
      currency: 'SAR',
      expectedClose: '2027-03-01',
      value: '12000.00',
    });
    const { screen, rows } = await queryRecords(actorFor(admin), COMPANY.sa, 'crm.deal.object', 'en', {
      id: deal.id,
    });
    expect(rows).toHaveLength(1);
    expect(screen.sections.flatMap((s) => s.fields)).toContain('stage_id');
    expect(String(rows[0]!['value'])).toBe('12000.0000');
    // Another company sees none of it.
    const other = await queryRecords(actorFor(jordan), COMPANY.jo, 'crm.deal.list', 'en');
    expect(other.rows.filter((r) => r['id'] === deal.id)).toHaveLength(0);
  });
});
