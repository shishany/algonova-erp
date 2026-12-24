import { createPrintCommand, findBrowser, closeRenderer } from '@algonova/reporting';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  allocatePayment,
  enterBill,
  allocateReceipt,
  issueCreditNote,
  issueInvoice,
  recordPayment,
  recordReceipt,
} from '../index';
import { financeDocuments } from './documents';

// The print service against the real migrated database (report-designer.md §10 checks 4 and 13, and the finance
// print outputs). The renderer is replaced by a stub that records the page it was given, so the storage, copy and
// snapshot rules are tested without a browser; the real render is checked in `pnpm test:print`.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(async () => {
  await closeRenderer();
  await closeAdminPool();
});

const pages: string[] = [];
const stub = async (html: string) => {
  pages.push(html);
  return Buffer.from(`%PDF-1.7 stub ${pages.length} ${html.length}`);
};
const print = createPrintCommand(financeDocuments, stub);

let admin: TestUser;
let accountant: TestUser;
let staff: TestUser;
let jordan: TestUser;

const exec = (
  cmd: unknown,
  user: TestUser,
  input: unknown,
  company: string = COMPANY.sa,
  key = randomUUID(),
) =>
  executeCommand(pool(), cmd as Parameters<typeof executeCommand>[1], {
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
const today = async () => (await q<{ d: string }>('select core.business_date()::text as d'))[0]!.d;
const asUser = async <T extends object>(
  user: TestUser,
  company: string,
  sql: string,
  params: unknown[] = [],
) => withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);

// Three random words (the duplicate check compares folded names), in both scripts.
const word = () =>
  Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join('');
const uniqueName = () => [word(), word(), word()].join(' ');
const arabicOf = (s: string) =>
  s.replace(/[a-z]/g, (c) => String.fromCharCode(0x0627 + ((c.charCodeAt(0) - 97) % 20)));
async function customer(company: string = COMPANY.sa) {
  const en = uniqueName();
  const p = await ok<{ id: string }>(
    createParty,
    admin,
    { kind: 'organisation', nameEn: en, nameAr: arabicOf(en), country: 'JO', roles: ['customer'] },
    company,
  );
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    company,
    p.id,
  ]);
  return p.id;
}
const line = (price: string, qty = '1') => ({
  description: 'Consulting',
  quantity: qty,
  unitPrice: price,
  taxCode: 'sa_vat_standard',
});

async function newInvoice() {
  const c = await customer();
  const inv = await ok<{ id: string; number: string }>(issueInvoice, admin, {
    customerId: c,
    issueDate: await today(),
    currency: 'SAR',
    memo: 'First print test',
    lines: [line('1000.00', '2'), line('250.50')],
  });
  return { c, ...inv };
}

type Printed = {
  printLogId: string;
  fileId: string;
  copyNumber: number | null;
  mark: string | null;
  snapshotId: string | null;
  templateKey: string;
  dashed: string[];
};
const printAs = (
  user: TestUser,
  documentType: string,
  recordId: string,
  extra: Record<string, unknown> = {},
  company: string = COMPANY.sa,
) => exec(print, user, { documentType, recordId, language: 'both', ...extra }, company);
async function printOk(
  user: TestUser,
  documentType: string,
  recordId: string,
  extra: Record<string, unknown> = {},
) {
  const r = await printAs(user, documentType, recordId, extra);
  if (!r.ok) throw new Error(`print ${documentType}: ${r.code}: ${r.message}`);
  return r.data as Printed;
}

beforeAll(async () => {
  admin = await createUser({
    label: 'pr-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'pr-accountant',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  staff = await createUser({
    label: 'pr-staff',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  jordan = await createUser({
    label: 'pr-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

describe('report and print service: legal documents (§4.5)', () => {
  it('the first print of an issued invoice is the original: snapshot and PDF stored, copy 0 (check 4)', async () => {
    const inv = await newInvoice();
    const r = await printOk(accountant, 'invoice', inv.id);
    expect(r).toMatchObject({ copyNumber: 0, mark: 'original', templateKey: 'finance.invoice' });
    expect(r.snapshotId).toBeTruthy();
    const snap = await q<{
      data: { header: { number: string }; totals: { total: { amount: string; currency: string } } };
      data_hash: string;
      pdf_file_id: string;
      font_bundle: string;
    }>('select data, data_hash, pdf_file_id, font_bundle from reporting.document_snapshot where id=$1', [
      r.snapshotId,
    ]);
    expect(snap[0]!.data.header.number).toBe(inv.number);
    expect(snap[0]!.data.totals.total).toMatchObject({ amount: '2588.0800', currency: 'SAR' });
    expect(snap[0]!.data_hash).toMatch(/^[0-9a-f]{64}$/);
    expect(snap[0]!.pdf_file_id).toBe(r.fileId);
    expect(snap[0]!.font_bundle).toMatch(/^plex-/);
    const file = await q<{ size_bytes: number; sha256: string }>(
      'select size_bytes, sha256 from reporting.stored_file where id=$1',
      [r.fileId],
    );
    expect(file[0]!.size_bytes).toBeGreaterThan(10);
    const html = pages.at(-1)!;
    expect(html).toContain(inv.number);
    expect(html).toContain('2,588.08 SAR'); // exact decimals at the currency's decimals
    expect(html.replace(/[\u2066-\u2069\u200E\u200F]/g, '')).toContain('Original / أصل');
  });

  it('a second print is copy 1 and renders from the stored snapshot: a later change of the party does not change it (check 4)', async () => {
    const inv = await newInvoice();
    const first = await printOk(accountant, 'invoice', inv.id);
    const buyerName = (
      await q<{ n: string }>('select name_en as n from masterdata.party where id=$1', [inv.c])
    )[0]!.n;
    expect(pages.at(-1)).toContain(buyerName);
    await q("update masterdata.party set name_en = 'Renamed After Issue Co.' where id=$1", [inv.c]);
    const second = await printOk(accountant, 'invoice', inv.id);
    expect(second).toMatchObject({ copyNumber: 1, mark: 'copy', snapshotId: first.snapshotId });
    expect(pages.at(-1)).toContain(buyerName);
    expect(pages.at(-1)).not.toContain('Renamed After Issue');
    expect(pages.at(-1)).toContain('Copy 1');
    const third = await printOk(admin, 'invoice', inv.id);
    expect(third.copyNumber).toBe(2);
    const log = await q<{ copy_number: number; snapshot_id: string }>(
      'select copy_number, snapshot_id from reporting.print_log where record_id=$1 order by copy_number',
      [inv.id],
    );
    expect(log.map((l) => l.copy_number)).toEqual([0, 1, 2]);
    expect(await q('select 1 from reporting.document_snapshot where record_id=$1', [inv.id])).toHaveLength(1);
  });

  it('printing is idempotent: a retried request with the same key prints and logs once', async () => {
    const inv = await newInvoice();
    const key = randomUUID();
    const a = await exec(
      print,
      accountant,
      { documentType: 'invoice', recordId: inv.id, language: 'en' },
      COMPANY.sa,
      key,
    );
    const b = await exec(
      print,
      accountant,
      { documentType: 'invoice', recordId: inv.id, language: 'en' },
      COMPANY.sa,
      key,
    );
    expect(a.ok && b.ok && b.replayed).toBe(true);
    expect(await q('select 1 from reporting.print_log where record_id=$1', [inv.id])).toHaveLength(1);
  });

  it('two people printing at the same moment: one original, one copy', async () => {
    const inv = await newInvoice();
    const [a, b] = await Promise.all([
      printOk(accountant, 'invoice', inv.id),
      printOk(admin, 'invoice', inv.id),
    ]);
    expect([a.copyNumber, b.copyNumber].sort()).toEqual([0, 1]);
  });

  it('a cancelled invoice prints with its status over the original marking; a draft gets a watermark and no snapshot (§4.5 step 3)', async () => {
    const cancelled = await newInvoice();
    await q("update ar.invoice set status='cancelled' where id=$1", [cancelled.id]);
    const r = await printOk(accountant, 'invoice', cancelled.id);
    expect(r.copyNumber).toBe(0);
    expect(pages.at(-1)).toContain('wm wm-cancelled');

    const draft = await newInvoice();
    await q("update ar.invoice set status='draft' where id=$1", [draft.id]);
    const d = await printOk(accountant, 'invoice', draft.id);
    expect(d).toMatchObject({ copyNumber: null, mark: 'draft', snapshotId: null });
    expect(pages.at(-1)).toContain('wm wm-draft');
    expect(pages.at(-1)).not.toContain(draft.number); // a draft has no number it does not yet have
    expect(await q('select 1 from reporting.document_snapshot where record_id=$1', [draft.id])).toHaveLength(
      0,
    );
    const log = await q<{ draft: boolean; copy_number: number | null }>(
      'select draft, copy_number from reporting.print_log where record_id=$1',
      [draft.id],
    );
    expect(log).toEqual([{ draft: true, copy_number: null }]);
  });

  it('a credit note prints with its template and names the invoice it corrects; the type must match the document', async () => {
    const inv = await newInvoice();
    const cn = await ok<{ id: string; number: string }>(issueCreditNote, admin, {
      originalInvoiceId: inv.id,
      issueDate: await today(),
      memo: 'Partial credit',
      lines: [line('100.00')],
    });
    const r = await printOk(accountant, 'credit_note', cn.id);
    expect(r).toMatchObject({ copyNumber: 0, templateKey: 'finance.credit_note' });
    expect(pages.at(-1)).toContain(inv.number);
    const wrong = await printAs(accountant, 'invoice', cn.id);
    expect(wrong.ok).toBe(false);
  });

  it('a receipt prints with the invoices it paid, and as a legal document it has an original', async () => {
    const inv = await newInvoice();
    const rc = await ok<{ id: string }>(recordReceipt, admin, {
      customerId: inv.c,
      receiptDate: await today(),
      amount: '500.00',
      currency: 'SAR',
      method: 'bank_transfer',
      cashAccountId: (
        await q<{ id: string }>("select id from ledger.account where company_id=$1 and code='1110'", [
          COMPANY.sa,
        ])
      )[0]!.id,
    });
    await ok(allocateReceipt, admin, {
      receiptId: rc.id,
      allocatedOn: await today(),
      allocations: [{ invoiceId: inv.id, amount: '500.00' }],
    });
    const r = await printOk(accountant, 'receipt', rc.id);
    expect(r).toMatchObject({ copyNumber: 0, templateKey: 'finance.receipt' });
    expect(pages.at(-1)).toContain(inv.number);
    expect(pages.at(-1)).toContain('500.00 SAR');
  });
});

describe('payment voucher', () => {
  it('prints a supplier payment with the bills it paid; a reprint is a copy', async () => {
    const acct = async (code: string) =>
      (
        await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [
          COMPANY.sa,
          code,
        ])
      )[0]!.id;
    const party = await ok<{ id: string }>(createParty, admin, {
      kind: 'organisation',
      nameEn: `Voucher supplier ${randomUUID().slice(0, 6)}`,
      nameAr: `مورد ${randomUUID().slice(0, 6)}`,
      country: 'SA',
      roles: ['supplier'],
    });
    await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
      COMPANY.sa,
      party.id,
    ]);
    const bill = await ok<{ id: string; number: string }>(enterBill, admin, {
      supplierId: party.id,
      invoiceDate: await today(),
      supplierInvoiceNo: `SUP-${randomUUID().slice(0, 6)}`,
      currency: 'SAR',
      lines: [
        {
          description: 'Rent',
          quantity: '1',
          unitPrice: '1000.00',
          taxCode: 'sa_vat_standard',
          accountId: await acct('6200'),
        },
      ],
    });
    const pay = await ok<{ id: string }>(recordPayment, admin, {
      supplierId: party.id,
      paymentDate: await today(),
      amount: '1150.00',
      currency: 'SAR',
      method: 'bank_transfer',
      bankAccountId: await acct('1110'),
    });
    await ok(allocatePayment, admin, {
      paymentId: pay.id,
      allocatedOn: await today(),
      allocations: [{ billId: bill.id, amount: '1150.00' }],
    });
    const first = await printOk(accountant, 'payment_voucher', pay.id);
    expect(first).toMatchObject({ copyNumber: 0, templateKey: 'finance.payment_voucher' });
    expect(pages.at(-1)).toMatch(/1,?150\.00/);
    const again = await printOk(accountant, 'payment_voucher', pay.id);
    expect(again.copyNumber).toBe(1);
  });
});

describe('statement of account (not a legal document: no snapshot, printed from live data)', () => {
  it('opens, moves and closes at exact balances for one customer and currency', async () => {
    const inv = await newInvoice(); // 2,250.50 net + 337.58 VAT = 2,588.08
    const cn = await ok<{ id: string }>(issueCreditNote, admin, {
      originalInvoiceId: inv.id,
      issueDate: await today(),
      memo: 'Partial credit',
      lines: [line('100.00')],
    });
    void cn;
    await ok(recordReceipt, admin, {
      customerId: inv.c,
      receiptDate: await today(),
      amount: '1000.00',
      currency: 'SAR',
      method: 'cash',
      cashAccountId: (
        await q<{ id: string }>("select id from ledger.account where company_id=$1 and code='1100'", [
          COMPANY.sa,
        ])
      )[0]!.id,
    });
    const r = await printOk(accountant, 'statement', inv.c, {
      params: { from: '2000-01-01', to: await today(), currency: 'SAR' },
    });
    expect(r).toMatchObject({
      copyNumber: null,
      snapshotId: null,
      mark: null,
      templateKey: 'finance.statement',
    });
    const html = pages.at(-1)!;
    // 2,588.08 - 115.00 (100 + 15% VAT) - 1,000.00 = 1,473.08
    expect(html).toContain('1,473.08 SAR');
    expect(html).toContain(inv.number);
    expect(await q('select 1 from reporting.document_snapshot where record_id=$1', [inv.c])).toHaveLength(0);
    const log = await q<{ copy_number: number | null; draft: boolean }>(
      "select copy_number, draft from reporting.print_log where record_id=$1 and document_type='statement'",
      [inv.c],
    );
    expect(log).toEqual([{ copy_number: null, draft: false }]);
  });

  it('a period that starts later opens with the balance brought forward', async () => {
    const inv = await newInvoice();
    await printOk(accountant, 'statement', inv.c, {
      params: { from: '2099-01-01', to: '2099-12-31', currency: 'SAR' },
    });
    expect(pages.at(-1)).toContain('2,588.08 SAR');
  });
});

describe('who may print, and as whom', () => {
  it('printing needs the print permission of the document type', async () => {
    const inv = await newInvoice();
    const r = await printAs(staff, 'invoice', inv.id);
    expect(r.ok).toBe(false);
    expect(!r.ok && r.code).toBe('forbidden');
    expect(await q('select 1 from reporting.print_log where record_id=$1', [inv.id])).toHaveLength(0);
  });

  it('a reader who may not see the buyer gets a dash, never a guess (check 5)', async () => {
    const inv = await newInvoice();
    const role = (
      await q<{ id: string }>("select id from core.role where company_id=$1 and code='accountant'", [
        COMPANY.sa,
      ])
    )[0]!.id;
    await q(
      "update core.role_permission set active=false where company_id=$1 and role_id=$2 and permission_key='masterdata.party.view'",
      [COMPANY.sa, role],
    );
    try {
      const r = await printOk(accountant, 'invoice', inv.id);
      expect(r.dashed, JSON.stringify(r.dashed)).toContain('buyer.name');
      expect(r.dashed).toContain('buyer.vat');
    } finally {
      await q(
        "update core.role_permission set active=true where company_id=$1 and role_id=$2 and permission_key='masterdata.party.view'",
        [COMPANY.sa, role],
      );
    }
  });

  it('an unknown document type and an unknown record are refused', async () => {
    expect((await printAs(accountant, 'payslip', randomUUID())).ok).toBe(false);
    expect((await printAs(accountant, 'invoice', randomUUID())).ok).toBe(false);
  });
});

describe('row-level security: company B cannot read company A (check 13)', () => {
  it('stored files, snapshots and the print log of one company are invisible to another', async () => {
    const inv = await newInvoice();
    const r = await printOk(accountant, 'invoice', inv.id);
    // The owner company sees them.
    for (const [table, id] of [
      ['reporting.stored_file', r.fileId],
      ['reporting.document_snapshot', r.snapshotId],
      ['reporting.print_log', r.printLogId],
    ] as const)
      expect(await asUser(admin, COMPANY.sa, `select 1 from ${table} where id=$1`, [id]), table).toHaveLength(
        1,
      );
    // The other company does not, even when it asks for the row by id.
    for (const [table, id] of [
      ['reporting.stored_file', r.fileId],
      ['reporting.document_snapshot', r.snapshotId],
      ['reporting.print_log', r.printLogId],
    ] as const) {
      expect(
        await asUser(jordan, COMPANY.jo, `select 1 from ${table} where id=$1`, [id]),
        table,
      ).toHaveLength(0);
      expect(await asUser(jordan, COMPANY.jo, `select 1 from ${table}`)).toEqual([]);
    }
    // And it cannot print the other company's invoice.
    const x = await exec(
      print,
      jordan,
      { documentType: 'invoice', recordId: inv.id, language: 'en' },
      COMPANY.jo,
    );
    expect(x.ok).toBe(false);
  });

  it('a user without the view permission sees none of them, and nothing can be written outside a command', async () => {
    const inv = await newInvoice();
    const r = await printOk(accountant, 'invoice', inv.id);
    expect(
      await asUser(staff, COMPANY.sa, 'select 1 from reporting.stored_file where id=$1', [r.fileId]),
    ).toHaveLength(0);
    await expect(
      asUser(
        admin,
        COMPANY.sa,
        "insert into reporting.print_log (company_id, document_type, record_id, language, template_key, template_version, font_bundle, render_ms, pdf_file_id) values ($1,'invoice',$2,'en','x',1,'x',1,$3)",
        [COMPANY.sa, inv.id, r.fileId],
      ),
    ).rejects.toThrow();
  });
});

describe('what is stored never changes', () => {
  it('stored files, snapshots and the print log refuse update and delete, for everyone', async () => {
    const inv = await newInvoice();
    const r = await printOk(accountant, 'invoice', inv.id);
    for (const [table, set, id] of [
      ['reporting.stored_file', "name='x.pdf'", r.fileId],
      ['reporting.document_snapshot', "data_hash='0'", r.snapshotId],
      ['reporting.print_log', 'render_ms=1', r.printLogId],
    ] as const) {
      await expect(
        adminPool().query(`update ${table} set ${set} where id=$1`, [id]),
        `update ${table}`,
      ).rejects.toThrow(/immutable/);
      await expect(
        adminPool().query(`delete from ${table} where id=$1`, [id]),
        `delete ${table}`,
      ).rejects.toThrow(/immutable/);
    }
  });
});

describe.skipIf(!findBrowser())('with the real renderer', () => {
  it('prints a stored original that is a real PDF, in the print command itself', async () => {
    const real = createPrintCommand(financeDocuments);
    const inv = await newInvoice();
    const r = await exec(real, accountant, { documentType: 'invoice', recordId: inv.id, language: 'both' });
    if (!r.ok) throw new Error(r.message);
    const file = await q<{ content: Buffer }>('select content from reporting.stored_file where id=$1', [
      (r.data as Printed).fileId,
    ]);
    expect(file[0]!.content.subarray(0, 5).toString('latin1')).toBe('%PDF-');
    expect(file[0]!.content.length).toBeGreaterThan(5_000);
    const ms = await q<{ render_ms: number }>('select render_ms from reporting.print_log where id=$1', [
      (r.data as Printed).printLogId,
    ]);
    expect(ms[0]!.render_ms).toBeLessThan(60_000); // cold browser start on CI took 24 s; a single document renders inside the request; the spec's target is 3 s on a normal machine (§4.4 step 6)
  }, 120_000);
});
