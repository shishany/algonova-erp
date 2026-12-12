import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  addTaxAdjustment,
  fileReturn,
  issueCreditNote,
  issueInvoice,
  postManualJournal,
  prepareReturn,
  provisionFinance,
  returnWorkingPaper,
  setRecoveryFactor,
  settleReturn,
  syncTaxRegister,
  reverseJournal,
  type WorkingPaper,
} from './index';

// Acceptance checks of tax-management.md §10, on 2028 so that other test files do not share the periods. Run after
// `pnpm db:reset`. Purchase bills wait for payables: check 1 arranges the input side directly.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let taxAccountant: TestUser;
let jordan: TestUser;
let customerId: string;
let q1: string;
let q2: string;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: COMPANY.sa,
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
const account = async (code: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [
      COMPANY.sa,
      code,
    ])
  )[0]!.id;
const periodId = async (startsOn: string) =>
  (
    await q<{ id: string }>('select id from tax.return_period where company_id=$1 and starts_on=$2', [
      COMPANY.sa,
      startsOn,
    ])
  )[0]!.id;
const invoice = (issueDate: string, price: string) =>
  ok<{ id: string }>(issueInvoice, {
    customerId,
    issueDate,
    currency: 'SAR',
    lines: [{ description: 'Service', quantity: '1', unitPrice: price, taxCode: 'sa_vat_standard' }],
  });
// The working paper is a read of the preparer: run it in their session.
const paper = (id: string) =>
  withActor(pool(), actorFor(admin), COMPANY.sa, async (client) =>
    returnWorkingPaper({ client, companyId: COMPANY.sa } as Parameters<typeof returnWorkingPaper>[0], id),
  ) as Promise<WorkingPaper>;
const box = (p: WorkingPaper, n: number) => p.boxes.find((b) => b.number === n)!;

beforeAll(async () => {
  await provisionFinance(adminPool(), COMPANY.sa, [2026, 2027, 2028]);
  admin = await createUser({
    label: 'tax-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  taxAccountant = await createUser({
    label: 'tax-acc',
    memberships: [{ company: COMPANY.sa, roles: ['tax_accountant'] }],
  });
  jordan = await createUser({
    label: 'tax-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  const name = `tax ${randomUUID().replaceAll(/[^a-f]/g, '')} buyer`;
  customerId = (
    await ok<{ id: string }>(createParty, {
      kind: 'organisation',
      nameEn: name,
      country: 'JO',
      roles: ['customer'],
    })
  ).id;
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    customerId,
  ]);
  q1 = await periodId('2028-01-01');
  q2 = await periodId('2028-04-01');
});

describe('VAT return', () => {
  it('totals output and input into the boxes, with each box drawn from register rows', async () => {
    await invoice('2028-01-15', '1000.00');
    // The purchase side, as payables will write it: a posted entry on the input tax account and its register row.
    const entry = await ok<{ id: string }>(postManualJournal, {
      entryDate: '2028-02-01',
      reason: 'Purchase of 400.00 with VAT, until payables exists',
      lines: [
        { accountId: await account('1300'), debit: '60.00' },
        { accountId: await account('1110'), credit: '60.00' },
      ],
    });
    await q(
      `insert into tax.register_row (company_id, period_id, source_type, source_id, document_id, document_number, entry_id,
         tax_code, rate, direction, tax_date, currency, base, tax, base_company, tax_company)
       values ($1,$2,'test.bill_line',$3,$3,'BILL-1',$4,'sa_vat_standard',15,'input','2028-02-01','SAR',400,60,400,60)`,
      [COMPANY.sa, q1, randomUUID(), entry.id],
    );
    const r = await ok<{ netPayable: string }>(prepareReturn, { periodId: q1 }, taxAccountant);
    expect(Number(r.netPayable)).toBe(90);
    const p = await paper(q1);
    expect([Number(box(p, 1).base), Number(box(p, 1).tax), box(p, 1).rows]).toEqual([1000, 150, 1]);
    expect([Number(box(p, 7).base), Number(box(p, 7).tax)]).toEqual([400, 60]);
  });

  it('takes a partial recovery factor and sends a prepared return back to open', async () => {
    await ok(setRecoveryFactor, {
      periodId: q1,
      factor: '0.8',
      basis: 'Test',
      sourceRef: 'Test adviser letter',
    });
    const [s] = await q<{ status: string }>('select status from tax.return_period where id=$1', [q1]);
    expect(s!.status).toBe('open');
    await refused(fileReturn, { periodId: q1, filedOn: '2028-04-20', filingRef: 'ZATCA-1' });
    const r = await ok<{ netPayable: string }>(prepareReturn, { periodId: q1 });
    expect(Number(r.netPayable)).toBe(102);
  });

  it('files (not by a tax accountant) and settles, booking unrecovered input tax to cost', async () => {
    const input = { periodId: q1, filedOn: '2028-04-20', filingRef: 'ZATCA-1' };
    await refused(fileReturn, input, taxAccountant);
    await ok(fileReturn, input);
    const s = await ok<{ entryId: string }>(settleReturn, { periodId: q1 });
    const lines = await q<{ code: string; debit: string; credit: string }>(
      `select a.code, l.debit::text, l.credit::text from ledger.line l
         join ledger.account a on a.id = l.account_id where l.entry_id=$1 order by a.code`,
      [s.entryId],
    );
    expect(lines.map((l) => [l.code, Number(l.debit), Number(l.credit)])).toEqual([
      ['1300', 0, 60],
      ['2200', 150, 0],
      ['2210', 0, 102],
      ['6930', 12, 0],
    ]);
    const again = await ok<{ entryId: string }>(settleReturn, { periodId: q1 });
    expect(again.entryId).toBe(s.entryId);
  });

  it('never changes a filed period, in the commands or in the database', async () => {
    await refused(addTaxAdjustment, { periodId: q1, boxNumber: 1, amount: '-5.00', reason: 'Too late' });
    await refused(setRecoveryFactor, { periodId: q1, factor: '1', basis: 'Too late', sourceRef: 'None' });
    await refused(prepareReturn, { periodId: q1 });
    await expect(q("update tax.return_period set filing_ref='other' where id=$1", [q1])).rejects.toThrow();
    await expect(q('update tax.register_row set tax=0 where company_id=$1', [COMPANY.sa])).rejects.toThrow();
  });

  it('moves a late document to the next period and lets a credit note reduce its own period', async () => {
    await invoice('2028-03-30', '200.00');
    const april = await invoice('2028-04-10', '500.00');
    await ok(issueCreditNote, {
      originalInvoiceId: april.id,
      issueDate: '2028-05-02',
      memo: 'Partial credit',
      lines: [{ description: 'Credit', quantity: '1', unitPrice: '100.00', taxCode: 'sa_vat_standard' }],
    });
    await ok(syncTaxRegister, {});
    expect((await ok<{ added: number }>(syncTaxRegister, {})).added).toBe(0);
    const late = await q<{ base: string; late: boolean; period_id: string }>(
      "select base::text, late, period_id from tax.register_row where company_id=$1 and tax_date='2028-03-30'",
      [COMPANY.sa],
    );
    expect([late[0]!.period_id, late[0]!.late, Number(late[0]!.base)]).toEqual([q2, true, 200]);
    const p = await paper(q2);
    expect([Number(box(p, 1).base), Number(box(p, 1).tax)]).toEqual([600, 90]);
  });

  it('records a correction of a filed period as an adjustment with a reason', async () => {
    await ok(prepareReturn, { periodId: q2 });
    await ok(addTaxAdjustment, {
      periodId: q2,
      boxNumber: 1,
      amount: '-15.00',
      reason: 'Bad debt relief on a first quarter invoice',
      linkedPeriodId: q1,
    });
    const r = await ok<{ netPayable: string }>(prepareReturn, { periodId: q2 });
    expect(Number(r.netPayable)).toBe(75);
  });

  it('refuses to prepare while a manual posting on a tax account has no register line', async () => {
    const entry = await ok<{ id: string }>(postManualJournal, {
      entryDate: '2028-05-10',
      reason: 'Wrongly on the output tax account',
      lines: [
        { accountId: await account('1110'), debit: '7.00' },
        { accountId: await account('2200'), credit: '7.00' },
      ],
    });
    expect(await refused(prepareReturn, { periodId: q2 })).toContain('1 tax postings');
    await ok(reverseJournal, { entryId: entry.id, reason: 'Wrong account' });
    await ok(prepareReturn, { periodId: q2 });
  });

  it('keeps one company’s tax records invisible to another', async () => {
    for (const table of [
      'register_row',
      'return_period',
      'return_box_value',
      'adjustment',
      'recovery_factor',
      'filing_profile',
    ]) {
      const own = await q<{ n: string }>(`select count(*)::text as n from tax.${table} where company_id=$1`, [
        COMPANY.sa,
      ]);
      expect(Number(own[0]!.n), table).toBeGreaterThan(0);
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) =>
          (
            await c.query<{ n: string }>(`select count(*)::text as n from tax.${table} where company_id=$1`, [
              COMPANY.sa,
            ])
          ).rows,
      );
      expect(seen[0]!.n, table).toBe('0');
    }
  });
});
