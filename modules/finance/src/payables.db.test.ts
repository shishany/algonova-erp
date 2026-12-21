import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  allocatePayment,
  enterBill,
  issueBillCreditNote,
  provisionFinance,
  recordPayment,
  reversePayment,
  suggestBillAllocationCommand,
} from './index';

// Phase 05 · payables, first slice checks against the real migrated database (`pnpm db:reset`, `pnpm db:finance`,
// then `pnpm test:db`). They follow payables.md §10 checks 1, 7 and 9, and mirror finance.db.test.ts's AR checks.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (
  cmd: unknown,
  user: TestUser,
  input: unknown,
  company: string = COMPANY.sa,
  key = randomUUID(),
) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: key,
    input,
    channel: 'test',
  });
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
const account = async (code: string, company: string = COMPANY.sa) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;

const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');
async function supplier(company: string = COMPANY.sa): Promise<string> {
  // A Saudi organisation needs an Arabic name too (masterdata.party's own check constraint).
  const p = await ok<{ id: string }>(
    createParty,
    admin,
    { kind: 'organisation', nameEn: uniqueName(), nameAr: uniqueName(), country: 'SA', roles: ['supplier'] },
    company,
  );
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    company,
    p.id,
  ]);
  return p.id;
}

const line = (expenseAccountId: string, price: string, taxCode = 'sa_vat_standard', qty = '1') => ({
  description: 'Test line',
  accountId: expenseAccountId,
  quantity: qty,
  unitPrice: price,
  taxCode,
});

beforeAll(async () => {
  admin = await createUser({
    label: 'p5e-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  await provisionMasterdataSeries(adminPool(), COMPANY.sa);
  await provisionFinance(adminPool(), COMPANY.sa);
});

describe('payables', () => {
  it('enters a bill, posts a balanced entry, and opens it at the full total (§10 check 7)', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const r = await ok<{ id: string; total: string; entryId: string }>(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-01',
      supplierInvoiceNo: `INV-${randomUUID()}`,
      currency: 'SAR',
      lines: [line(rent, '1000.00')],
    });
    expect(r.total).toBe('1150.00'); // 1000 + 15% VAT
    const payable = await account('2100');
    const inputVat = await account('1300');
    const lines = await q<{ account_id: string; debit: string; credit: string }>(
      `select account_id, debit::text, credit::text from ledger.line where company_id=$1 and entry_id=$2 order by line_no`,
      [COMPANY.sa, r.entryId],
    );
    expect(lines).toEqual([
      { account_id: payable, debit: '0.0000', credit: '1150.0000' },
      { account_id: rent, debit: '1000.0000', credit: '0.0000' },
      { account_id: inputVat, debit: '150.0000', credit: '0.0000' },
    ]);
    const open = await q<{ outstanding: string }>(
      `select outstanding::text from ap.bill_open where company_id=$1 and bill_id=$2`,
      [COMPANY.sa, r.id],
    );
    expect(open[0]!.outstanding).toBe('1150.0000');
  });

  it('blocks a second bill with the same supplier and invoice number (§10 check 1)', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const no = `DUP-${randomUUID()}`;
    await ok(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-02',
      supplierInvoiceNo: no,
      currency: 'SAR',
      lines: [line(rent, '200.00')],
    });
    const r = await fail(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-03',
      supplierInvoiceNo: no,
      currency: 'SAR',
      lines: [line(rent, '50.00')],
    });
    expect(r.message).toContain('already exists');
  });

  it('a credit note reduces the bill open balance, and cannot exceed the remaining credit', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const bill = await ok<{ id: string; total: string }>(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-05',
      currency: 'SAR',
      lines: [line(rent, '1000.00')],
    });
    const over = await fail(issueBillCreditNote, admin, {
      originalBillId: bill.id,
      invoiceDate: '2027-08-06',
      memo: 'Too much',
      lines: [line(rent, '2000.00')],
    });
    expect(over.message).toContain('exceeds the remaining credit');
    await ok(issueBillCreditNote, admin, {
      originalBillId: bill.id,
      invoiceDate: '2027-08-06',
      memo: 'Returned goods',
      lines: [line(rent, '400.00')],
    });
    const open = await q<{ outstanding: string }>(
      `select outstanding::text from ap.bill_open where company_id=$1 and bill_id=$2`,
      [COMPANY.sa, bill.id],
    );
    expect(open[0]!.outstanding).toBe('690.0000'); // 1150 - 460 (400 + 15% VAT)
  });

  it('records a payment, allocates it to a bill, and a payment never exceeds its own unallocated amount', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const bank = await account('1110');
    const bill = await ok<{ id: string }>(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-10',
      currency: 'SAR',
      lines: [line(rent, '1000.00')],
    });
    const payment = await ok<{ id: string; entryId: string }>(recordPayment, admin, {
      supplierId: s,
      paymentDate: '2027-08-11',
      amount: '1150.00',
      currency: 'SAR',
      method: 'bank_transfer',
      bankAccountId: bank,
    });
    const payable = await account('2100');
    const paymentLines = await q<{ account_id: string; debit: string; credit: string }>(
      `select account_id, debit::text, credit::text from ledger.line where company_id=$1 and entry_id=$2 order by line_no`,
      [COMPANY.sa, payment.entryId],
    );
    expect(paymentLines).toEqual([
      { account_id: payable, debit: '1150.0000', credit: '0.0000' },
      { account_id: bank, debit: '0.0000', credit: '1150.0000' },
    ]);
    const suggestion = await ok<{ suggestions: Array<{ billId: string; amount: string }> }>(
      suggestBillAllocationCommand,
      admin,
      { paymentId: payment.id },
    );
    expect(suggestion.suggestions).toEqual([{ billId: bill.id, amount: '1150.0000' }]);
    await ok(allocatePayment, admin, {
      paymentId: payment.id,
      allocatedOn: '2027-08-11',
      allocations: [{ billId: bill.id, amount: '1150.00' }],
    });
    const billStatus = await q<{ status: string }>(
      'select status from ap.bill where company_id=$1 and id=$2',
      [COMPANY.sa, bill.id],
    );
    expect(billStatus[0]!.status).toBe('paid');
    // The database backstop refuses an allocation beyond the payment's own unallocated amount, whatever writes it.
    const bill2 = await ok<{ id: string }>(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-12',
      currency: 'SAR',
      lines: [line(rent, '10.00')],
    });
    const over = await fail(allocatePayment, admin, {
      paymentId: payment.id,
      allocatedOn: '2027-08-12',
      allocations: [{ billId: bill2.id, amount: '11.50' }],
    });
    expect(over.message).toContain('exceed');
  });

  it('reversing a payment reopens the bill it was allocated to', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const bank = await account('1110');
    const bill = await ok<{ id: string }>(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-15',
      currency: 'SAR',
      lines: [line(rent, '500.00')],
    });
    const payment = await ok<{ id: string }>(recordPayment, admin, {
      supplierId: s,
      paymentDate: '2027-08-16',
      amount: '575.00',
      currency: 'SAR',
      method: 'bank_transfer',
      bankAccountId: bank,
    });
    await ok(allocatePayment, admin, {
      paymentId: payment.id,
      allocatedOn: '2027-08-16',
      allocations: [{ billId: bill.id, amount: '575.00' }],
    });
    await ok(reversePayment, admin, { paymentId: payment.id, reason: 'Paid the wrong supplier' });
    const open = await q<{ outstanding: string }>(
      `select outstanding::text from ap.bill_open where company_id=$1 and bill_id=$2`,
      [COMPANY.sa, bill.id],
    );
    expect(open[0]!.outstanding).toBe('575.0000');
    const second = await fail(reversePayment, admin, { paymentId: payment.id, reason: 'Again' });
    expect(second.message).toContain('already reversed');
  });

  it('refuses a bill for a party that is not an active supplier', async () => {
    const c = await ok<{ id: string }>(
      createParty,
      admin,
      {
        kind: 'organisation',
        nameEn: uniqueName(),
        nameAr: uniqueName(),
        country: 'SA',
        roles: ['customer'],
      },
      COMPANY.sa,
    );
    const rent = await account('6200');
    const r = await fail(enterBill, admin, {
      supplierId: c.id,
      invoiceDate: '2027-08-20',
      currency: 'SAR',
      lines: [line(rent, '100.00')],
    });
    expect(r.message).toContain('not a supplier');
  });

  it('a bill line rejects a sale-only tax code', async () => {
    const s = await supplier();
    const rent = await account('6200');
    const r = await fail(enterBill, admin, {
      supplierId: s,
      invoiceDate: '2027-08-21',
      currency: 'SAR',
      lines: [line(rent, '100.00', 'sa_vat_exempt_realestate')],
    });
    expect(r.message).toContain('for sales');
  });
});
