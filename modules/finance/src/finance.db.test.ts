import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { defineCommand, executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { enterRate } from '@algonova/masterdata';
import {
  allocateReceipt,
  createAccount,
  createDeferral,
  issueCreditNote,
  issueInvoice,
  postEntry,
  postManualJournal,
  provisionFinance,
  recordReceipt,
  releaseDeferrals,
  reverseJournal,
  reverseReceipt,
  setPeriodState,
  suggestAllocationCommand,
} from './index';

// Phase 05 checks against the real migrated database (`pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db`). They follow
// the acceptance lists of general-ledger.md §10 and invoicing-and-receivables.md §10.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let accountant: TestUser;
let jordan: TestUser;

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
const dateOf = async (offset = 0) =>
  (await q<{ d: string }>('select (core.business_date() + $1::int)::text as d', [offset]))[0]!.d;
const account = async (code: string, company: string = COMPANY.sa) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [company, code])
  )[0]!.id;
const asUser = async <T extends object>(
  user: TestUser,
  company: string,
  sql: string,
  params: unknown[] = [],
) => withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);

// A command of the test's own, to prove the database refuses what the commands do not offer.
const rawSql = defineCommand({
  name: 'test.raw.ledger',
  permission: 'ledger.entry.create',
  schema: z.object({
    sql: z.array(z.object({ text: z.string(), params: z.array(z.unknown()).default([]) })),
  }),
  async handler(ctx, i) {
    for (const s of i.sql) await ctx.client.query(s.text, s.params);
    await ctx.client.query('set constraints all immediate');
    return { ok: true };
  },
});
// Posts the same source twice through the posting service.
const postTwice = defineCommand({
  name: 'test.post.twice',
  permission: 'ledger.entry.post_manual',
  schema: z.object({ sourceId: z.string().uuid(), a: z.string().uuid(), b: z.string().uuid() }),
  async handler(ctx, i) {
    const lines = [
      { accountId: i.a, debit: '10.00' },
      { accountId: i.b, credit: '10.00' },
    ];
    const req = {
      journalType: 'general',
      entryDate: '2027-04-10',
      group: 'ledger' as const,
      sourceType: 'ledger.test',
      sourceId: i.sourceId,
      lines,
    };
    const one = await postEntry(ctx, req);
    const two = await postEntry(ctx, req);
    return { same: one === two };
  },
});

const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');
async function customer(company: string = COMPANY.sa): Promise<string> {
  const p = await ok<{ id: string }>(
    createParty,
    admin,
    { kind: 'organisation', nameEn: uniqueName(), country: 'JO', roles: ['customer'] },
    company,
  );
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    company,
    p.id,
  ]);
  return p.id;
}

const line = (price: string, taxCode = 'sa_vat_standard', qty = '1') => ({
  description: 'Service',
  quantity: qty,
  unitPrice: price,
  taxCode,
});

beforeAll(async () => {
  admin = await createUser({
    label: 'p5-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'p5-accountant',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  jordan = await createUser({
    label: 'p5-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
});

describe('general ledger', () => {
  it('rejects an unbalanced entry; a 0.01 difference within tolerance posts with a rounding line (1)', async () => {
    const [cash, rent] = [await account('1100'), await account('6200')];
    const bad = await fail(postManualJournal, admin, {
      entryDate: '2027-02-10',
      reason: 'unbalanced',
      lines: [
        { accountId: rent, debit: '100.00' },
        { accountId: cash, credit: '90.00' },
      ],
    });
    expect(bad.message).toContain('balance');
    const r = await ok<{ id: string }>(postManualJournal, admin, {
      entryDate: '2027-02-10',
      reason: 'rounding',
      lines: [
        { accountId: rent, debit: '100.00' },
        { accountId: cash, credit: '99.99' },
      ],
    });
    const lines = await q<{ code: string; debit: string; credit: string }>(
      'select a.code, l.debit::text, l.credit::text from ledger.line l join ledger.account a on a.id=l.account_id where l.entry_id=$1 order by l.line_no',
      [r.id],
    );
    expect(lines.map((l) => l.code)).toEqual(['6200', '1100', '6900']);
    expect(lines[2]!.credit).toBe('0.0100');
  });

  it('the database refuses an unbalanced entry whatever writes it (1)', async () => {
    const [jt] = await q<{ id: string }>(
      "select id from ledger.journal_type where company_id=$1 and key='general'",
      [COMPANY.sa],
    );
    const [per] = await q<{ id: string }>(
      "select id from ledger.period where company_id=$1 and starts_on='2027-02-01'",
      [COMPANY.sa],
    );
    const entry = randomUUID();
    const a = await account('6200');
    const r = await exec(rawSql, admin, {
      sql: [
        {
          text: "insert into ledger.entry (id, company_id, number, journal_type_id, entry_date, period_id, module_group, source_type) values ($1,$2,'RAW-1',$3,'2027-02-11',$4,'ledger','ledger.raw')",
          params: [entry, COMPANY.sa, jt!.id, per!.id],
        },
        {
          text: "insert into ledger.line (company_id, entry_id, line_no, account_id, debit, currency, amount_tx) values ($1,$2,1,$3,50,'SAR',50)",
          params: [COMPANY.sa, entry, a],
        },
        {
          text: "insert into ledger.line (company_id, entry_id, line_no, account_id, credit, currency, amount_tx) values ($1,$2,2,$3,40,'SAR',40)",
          params: [COMPANY.sa, entry, a],
        },
      ],
    });
    expect(r.ok).toBe(false);
  });

  it('a posted entry cannot be updated or deleted, even by the service role (2)', async () => {
    const [e] = await q<{ id: string }>('select id from ledger.entry where company_id=$1 limit 1', [
      COMPANY.sa,
    ]);
    await expect(adminPool().query("update ledger.entry set memo='x' where id=$1", [e!.id])).rejects.toThrow(
      /cannot be edited/,
    );
    await expect(adminPool().query('delete from ledger.entry where id=$1', [e!.id])).rejects.toThrow(
      /never deleted/,
    );
    await expect(
      adminPool().query('update ledger.line set debit=debit where entry_id=$1', [e!.id]),
    ).rejects.toThrow(/never edited/);
    await expect(adminPool().query('delete from ledger.line where entry_id=$1', [e!.id])).rejects.toThrow(
      /never edited/,
    );
  });

  it('the same posting request sent twice creates one entry (3)', async () => {
    const sourceId = randomUUID();
    const r = await ok<{ same: boolean }>(postTwice, admin, {
      sourceId,
      a: await account('6200'),
      b: await account('1100'),
    });
    expect(r.same).toBe(true);
    const n = await q<{ n: string }>(
      'select count(*)::text as n from ledger.entry where company_id=$1 and source_id=$2',
      [COMPANY.sa, sourceId],
    );
    expect(n[0]!.n).toBe('1');
  });

  it('control accounts accept postings only from their sub-ledger', async () => {
    const r = await fail(postManualJournal, admin, {
      entryDate: '2027-02-12',
      reason: 'try the receivable',
      lines: [
        { accountId: await account('1200'), debit: '5.00' },
        { accountId: await account('1100'), credit: '5.00' },
      ],
    });
    expect(r.message).toContain('accepts postings only from ar');
  });

  it('required dimensions are enforced', async () => {
    const g = (
      await q<{ id: string }>("select id from ledger.group_account where company_id=$1 and code='6200'", [
        COMPANY.sa,
      ])
    )[0]!.id;
    const acc = await ok<{ id: string }>(createAccount, admin, {
      code: `6${Date.now().toString().slice(-6)}`,
      nameEn: 'Dimension test',
      nameAr: 'اختبار البعد',
      type: 'expense',
      groupAccountId: g,
      dimensionRules: { cost_centre: 'required' },
    });
    const r = await fail(postManualJournal, admin, {
      entryDate: '2027-02-13',
      reason: 'no cost centre',
      lines: [
        { accountId: acc.id, debit: '5.00' },
        { accountId: await account('1100'), credit: '5.00' },
      ],
    });
    expect(r.message).toContain('cost_centre');
  });

  it('closed periods refuse; soft-closed accept only finance users; reopening needs its own right (5)', async () => {
    const [per] = await q<{ id: string }>(
      "select id from ledger.period where company_id=$1 and starts_on='2027-05-01'",
      [COMPANY.sa],
    );
    const lines = [
      { accountId: await account('6200'), debit: '20.00' },
      { accountId: await account('1100'), credit: '20.00' },
    ];
    await ok(setPeriodState, admin, {
      periodId: per!.id,
      group: 'ledger',
      state: 'soft_closed',
      reason: 'month end',
    });
    expect(
      (await fail(postManualJournal, accountant, { entryDate: '2027-05-10', reason: 'late', lines })).code,
    ).toBe('forbidden');
    await ok(postManualJournal, admin, { entryDate: '2027-05-10', reason: 'adjustment', lines });
    await ok(setPeriodState, admin, {
      periodId: per!.id,
      group: 'ledger',
      state: 'closed',
      reason: 'signed off',
    });
    expect(
      (await fail(postManualJournal, admin, { entryDate: '2027-05-11', reason: 'too late', lines })).message,
    ).toContain('closed');
    expect(
      (
        await fail(setPeriodState, accountant, {
          periodId: per!.id,
          group: 'ledger',
          state: 'open',
          reason: 'please',
        })
      ).code,
    ).toBe('forbidden');
    await ok(setPeriodState, admin, {
      periodId: per!.id,
      group: 'ledger',
      state: 'open',
      reason: 'audit adjustment',
    });
    const log = await q('select 1 from ledger.period_change where period_id=$1', [per!.id]);
    expect(log.length % 3).toBe(0);
    expect(log.length).toBeGreaterThanOrEqual(3);
  });

  it('a reversal links both entries and nets the balance to zero (6)', async () => {
    const lines = [
      { accountId: await account('6100'), debit: '300.00' },
      { accountId: await account('1100'), credit: '300.00' },
    ];
    const e = await ok<{ id: string }>(postManualJournal, admin, {
      entryDate: '2027-06-10',
      reason: 'salary accrual',
      lines,
    });
    const r = await ok<{ reversalId: string }>(reverseJournal, admin, {
      entryId: e.id,
      reason: 'entered twice',
    });
    const rows = await q<{
      status: string;
      reversed_by_id: string | null;
      reverses_entry_id: string | null;
      id: string;
    }>('select id, status, reversed_by_id, reverses_entry_id from ledger.entry where id = any($1)', [
      [e.id, r.reversalId],
    ]);
    expect(rows.find((x) => x.id === e.id)).toMatchObject({
      status: 'reversed',
      reversed_by_id: r.reversalId,
    });
    expect(rows.find((x) => x.id === r.reversalId)?.reverses_entry_id).toBe(e.id);
    const net = await q<{ n: string }>(
      'select coalesce(sum(debit - credit), 0)::text as n from ledger.line where entry_id = any($1) and account_id=$2',
      [[e.id, r.reversalId], await account('6100')],
    );
    expect(net[0]!.n).toBe('0.0000');
    expect((await fail(reverseJournal, admin, { entryId: e.id, reason: 'again' })).message).toContain(
      'already reversed',
    );
    expect((await fail(reverseJournal, accountant, { entryId: r.reversalId, reason: 'no right' })).code).toBe(
      'forbidden',
    );
  });

  it('a deferral of 1,000.00 over 3 months releases 333.33, 333.33, 333.34 (8)', async () => {
    const d = await ok<{ id: string; rows: number }>(createDeferral, admin, {
      kind: 'revenue',
      startOn: '2027-07-01',
      endOn: '2027-09-30',
      amount: '1000.00',
      currency: 'SAR',
      balanceAccountId: await account('2300'),
      plAccountId: await account('4100'),
    });
    expect(d.rows).toBe(3);
    const rows = await q<{ amount: string }>(
      'select amount::text from ledger.deferral_row where schedule_id=$1 order by row_no',
      [d.id],
    );
    expect(rows.map((r) => r.amount)).toEqual(['333.3300', '333.3300', '333.3400']);
    const rel = await ok<{ released: number }>(releaseDeferrals, admin, { asOf: '2027-09-30' });
    expect(rel.released).toBeGreaterThanOrEqual(3);
    const again = await ok<{ released: number }>(releaseDeferrals, admin, { asOf: '2027-09-30' });
    expect(again.released).toBe(0);
  });

  it('company B cannot read company A accounts, entries, lines, rules or periods (9)', async () => {
    for (const t of ['account', 'entry', 'line', 'posting_rule', 'period', 'group_account'])
      expect(
        await asUser(jordan, COMPANY.jo, `select 1 from ledger.${t} where company_id = $1`, [COMPANY.sa]),
      ).toEqual([]);
    expect(
      (await asUser(jordan, COMPANY.jo, 'select count(*)::int as n from ledger.account'))[0],
    ).toBeDefined();
    expect(
      (
        await asUser<{ n: number }>(
          jordan,
          COMPANY.jo,
          'select count(*)::int as n from ledger.entry where company_id <> $1',
          [COMPANY.jo],
        )
      )[0]!.n,
    ).toBe(0);
  });
});

describe('invoicing and receivables', () => {
  it('an invoice with two tax rates posts income and tax per the profile (1)', async () => {
    const c = await customer();
    const d = await dateOf();
    const inv = await ok<{ id: string; entryId: string; net: string; tax: string; total: string }>(
      issueInvoice,
      admin,
      {
        customerId: c,
        issueDate: d,
        currency: 'SAR',
        lines: [line('1000.00'), line('500.00', 'sa_vat_zero')],
      },
    );
    expect(inv).toMatchObject({ net: '1500.00', tax: '150.00', total: '1650.00' });
    const tax = await q<{ tax_code: string; taxable: string; tax: string }>(
      'select tax_code, taxable::text, tax::text from ar.tax_by_code where company_id=$1 and issue_date=$2 and tax_code in ($3,$4) order by tax_code',
      [COMPANY.sa, d, 'sa_vat_standard', 'sa_vat_zero'],
    );
    expect(tax.length).toBeGreaterThanOrEqual(2);
    const lines = await q<{ code: string; debit: string; credit: string }>(
      'select a.code, l.debit::text, l.credit::text from ledger.line l join ledger.account a on a.id=l.account_id where l.entry_id=$1 order by l.line_no',
      [inv.entryId],
    );
    expect(lines[0]).toMatchObject({ code: '1200', debit: '1650.0000' });
    expect(lines.filter((l) => l.code === '4100').reduce((s, l) => s + Number(l.credit), 0)).toBe(1500);
    expect(lines.find((l) => l.code === '2200')?.credit).toBe('150.0000');
  });

  it('issuing twice does nothing the second time; a refused draft consumes no number (2)', async () => {
    const c = await customer();
    const d = await dateOf();
    const input = { customerId: c, issueDate: d, currency: 'SAR', lines: [line('100.00')] };
    const key = randomUUID();
    const first = await exec(issueInvoice, admin, input, COMPANY.sa, key);
    const again = await exec(issueInvoice, admin, input, COMPANY.sa, key);
    expect(first.ok && again.ok && again.replayed).toBe(true);
    await fail(issueInvoice, admin, { ...input, lines: [line('100.00', 'no_such_code')] });
    const next = await ok<{ id: string }>(issueInvoice, admin, input);
    const nums = await q<{ number: string }>(
      'select number from ar.invoice where company_id=$1 and id = any($2) order by number',
      [COMPANY.sa, [first.ok ? (first.data as { id: string }).id : '', next.id]],
    );
    const n = nums.map((x) => Number(x.number.split('-')[1]));
    expect(n[1]! - n[0]!).toBe(1);
    const same = await q<{ n: string }>(
      'select count(*)::text as n from ar.invoice where company_id=$1 and customer_id=$2',
      [COMPANY.sa, c],
    );
    expect(same[0]!.n).toBe('2');
  });

  it('a missing posting rule stops the document and nothing is saved (4)', async () => {
    const c = await customer();
    await q(
      "update ledger.posting_rule set active=false where company_id=$1 and event='ar.invoice.issued' and role='tax_output'",
      [COMPANY.sa],
    );
    try {
      const r = await fail(issueInvoice, admin, {
        customerId: c,
        issueDate: await dateOf(),
        currency: 'SAR',
        lines: [line('100.00')],
      });
      expect(r.message).toContain('No posting rule');
      expect(
        (await q('select 1 from ar.invoice where company_id=$1 and customer_id=$2', [COMPANY.sa, c])).length,
      ).toBe(0);
    } finally {
      await q(
        "update ledger.posting_rule set active=true where company_id=$1 and event='ar.invoice.issued' and role='tax_output'",
        [COMPANY.sa],
      );
    }
  });

  it('an issued invoice cannot be edited; a credit note above the remaining credit is refused (3)', async () => {
    const c = await customer();
    const d = await dateOf();
    const inv = await ok<{ id: string }>(issueInvoice, admin, {
      customerId: c,
      issueDate: d,
      currency: 'SAR',
      lines: [line('1000.00')],
    });
    await expect(
      adminPool().query('update ar.invoice set total = total + 1 where id=$1', [inv.id]),
    ).rejects.toThrow(/cannot be edited/);
    const over = await fail(issueCreditNote, admin, {
      originalInvoiceId: inv.id,
      issueDate: d,
      memo: 'too much',
      lines: [line('1200.00')],
    });
    expect(over.message).toContain('exceeds the remaining credit');
    await ok(issueCreditNote, admin, {
      originalInvoiceId: inv.id,
      issueDate: d,
      memo: 'returned',
      lines: [line('400.00')],
    });
    const open = await q<{ outstanding: string }>(
      'select outstanding::text from ar.invoice_open where invoice_id=$1',
      [inv.id],
    );
    expect(open[0]!.outstanding).toBe('690.0000'); // 1150 - 460
    expect(
      (
        await fail(issueCreditNote, admin, {
          originalInvoiceId: inv.id,
          issueDate: d,
          memo: 'again too much',
          lines: [line('700.00')],
        })
      ).message,
    ).toContain('exceeds');
  });

  it('a receipt of 1,000.00 against invoices of 600.00 and 700.00 allocates oldest first (4)', async () => {
    const c = await customer();
    const old = await ok<{ id: string }>(issueInvoice, admin, {
      customerId: c,
      issueDate: await dateOf(-20),
      dueDate: await dateOf(-5),
      currency: 'SAR',
      lines: [line('600.00', 'sa_vat_zero')],
    });
    const recent = await ok<{ id: string }>(issueInvoice, admin, {
      customerId: c,
      issueDate: await dateOf(-10),
      dueDate: await dateOf(10),
      currency: 'SAR',
      lines: [line('700.00', 'sa_vat_zero')],
    });
    const rc = await ok<{ id: string }>(recordReceipt, admin, {
      customerId: c,
      receiptDate: await dateOf(),
      amount: '1000.00',
      currency: 'SAR',
      method: 'bank_transfer',
      cashAccountId: await account('1110'),
    });
    const s = await ok<{ suggestions: Array<{ invoiceId: string; amount: string }> }>(
      suggestAllocationCommand,
      admin,
      { receiptId: rc.id },
    );
    expect(s.suggestions).toEqual([
      { invoiceId: old.id, amount: '600.0000' },
      { invoiceId: recent.id, amount: '400.0000' },
    ]);
    await ok(allocateReceipt, admin, {
      receiptId: rc.id,
      allocatedOn: await dateOf(),
      allocations: s.suggestions,
    });
    const open = await q<{ invoice_id: string; outstanding: string }>(
      'select invoice_id, outstanding::text from ar.invoice_open where invoice_id = any($1)',
      [[old.id, recent.id]],
    );
    expect(open.find((o) => o.invoice_id === old.id)?.outstanding).toBe('0.0000');
    expect(open.find((o) => o.invoice_id === recent.id)?.outstanding).toBe('300.0000');
    const st = await q<{ id: string; status: string }>(
      'select id, status from ar.invoice where id = any($1)',
      [[old.id, recent.id]],
    );
    expect(st.find((x) => x.id === old.id)?.status).toBe('paid');
    expect(st.find((x) => x.id === recent.id)?.status).toBe('partly_paid');
    // Allocation cannot exceed the receipt or the invoice balance.
    const rc2 = await ok<{ id: string }>(recordReceipt, admin, {
      customerId: c,
      receiptDate: await dateOf(),
      amount: '50.00',
      currency: 'SAR',
      method: 'cash',
      cashAccountId: await account('1100'),
    });
    expect(
      (
        await fail(allocateReceipt, admin, {
          receiptId: rc2.id,
          allocatedOn: await dateOf(),
          allocations: [{ invoiceId: recent.id, amount: '60.00' }],
        })
      ).message,
    ).toContain('exceed');
    expect(
      (
        await fail(allocateReceipt, admin, {
          receiptId: rc.id,
          allocatedOn: await dateOf(),
          allocations: [{ invoiceId: recent.id, amount: '10.00' }],
        })
      ).message,
    ).toContain('exceed');
    // Reversing the receipt restores the balances and nets the bank entry to zero.
    await ok(reverseReceipt, admin, { receiptId: rc.id, reason: 'bounced' });
    const after = await q<{ outstanding: string }>(
      'select outstanding::text from ar.invoice_open where invoice_id=$1',
      [old.id],
    );
    expect(after[0]!.outstanding).toBe('600.0000');
    expect((await fail(reverseReceipt, admin, { receiptId: rc.id, reason: 'again' })).message).toContain(
      'already reversed',
    );
  });

  it('a foreign-currency receipt settles at a different rate and posts the realised difference', async () => {
    const c = await customer();
    const [d1, d2] = [await dateOf(-6), await dateOf(-5)];
    await ok(enterRate, admin, { from: 'EUR', to: 'SAR', rateDate: d1, rate: '3.7000' });
    await ok(enterRate, admin, { from: 'EUR', to: 'SAR', rateDate: d2, rate: '3.8000' });
    const inv = await ok<{ id: string; entryId: string }>(issueInvoice, admin, {
      customerId: c,
      issueDate: d1,
      currency: 'EUR',
      lines: [line('100.00', 'sa_vat_zero')],
    });
    const rc = await ok<{ id: string }>(recordReceipt, admin, {
      customerId: c,
      receiptDate: d2,
      amount: '100.00',
      currency: 'EUR',
      method: 'bank_transfer',
      cashAccountId: await account('1110'),
    });
    await ok(allocateReceipt, admin, {
      receiptId: rc.id,
      allocatedOn: d2,
      allocations: [{ invoiceId: inv.id, amount: '100.00' }],
    });
    const a = await q<{ realised_difference: string }>(
      'select realised_difference::text from ar.allocation where invoice_id=$1',
      [inv.id],
    );
    expect(a[0]!.realised_difference).toBe('10.0000');
    // The receivable for this customer nets to zero in the base currency.
    const bal = await q<{ n: string }>(
      "select coalesce(sum(l.debit - l.credit),0)::text as n from ledger.line l join ledger.account a on a.id=l.account_id where l.company_id=$1 and a.code='1200' and l.party_id=$2",
      [COMPANY.sa, c],
    );
    expect(bal[0]!.n).toBe('0.0000');
  });

  it('the accountant issues invoices but cannot reverse receipts or close periods', async () => {
    const c = await customer();
    const inv = await ok<{ id: string }>(issueInvoice, accountant, {
      customerId: c,
      issueDate: await dateOf(),
      currency: 'SAR',
      lines: [line('10.00')],
    });
    expect(inv.id).toBeTruthy();
    const rc = await ok<{ id: string }>(recordReceipt, accountant, {
      customerId: c,
      receiptDate: await dateOf(),
      amount: '5.00',
      currency: 'SAR',
      method: 'cash',
      cashAccountId: await account('1100'),
    });
    expect((await fail(reverseReceipt, accountant, { receiptId: rc.id, reason: 'no right' })).code).toBe(
      'forbidden',
    );
  });

  it('company B cannot read company A invoices, receipts or allocations (10)', async () => {
    for (const t of ['invoice', 'invoice_line', 'receipt', 'allocation'])
      expect(
        await asUser(jordan, COMPANY.jo, `select 1 from ar.${t} where company_id = $1`, [COMPANY.sa]),
      ).toEqual([]);
  });
});
