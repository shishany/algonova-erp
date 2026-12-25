import { executeCommand, getPool } from '@algonova/kernel';
import { createParty, provisionMasterdataSeries, setCreditLimit } from '@algonova/masterdata';
import { actorFor, adminPool, closeAdminPool, COMPANY } from '@algonova/testing';
import { afterAll, expect, it } from 'vitest';
import {
  enterBill,
  issueInvoice,
  openDispute,
  proposeBlock,
  provisionFinance,
  rateCustomer,
  recordContact,
  recordPromise,
  refreshAccounts,
  requestException,
  submitLimitRequest,
} from './index';

// `pnpm db:demo`: a small, invented demo dataset for Algonova — Saudi Arabia, so the finance screens show something
// after `pnpm db:fresh`. LOCAL ONLY: it refuses to run unless the database is the local stack, and every name below is
// made up. It goes through the real commands (party, invoice issue, bill entry), so the ledger, tax and numbering behave
// exactly as in use. Safe to run again: parties are matched on their external id and every document has a fixed
// idempotency key, so a second run adds nothing. It needs `pnpm db:finance` and the dev account (`pnpm db:create-staff`).
afterAll(closeAdminPool);

const CUSTOMERS = [
  { id: 'demo-c1', en: 'Nakheel Trading Co. (demo)', ar: 'شركة النخيل للتجارة (تجريبي)' },
  { id: 'demo-c2', en: 'Al Wasl Logistics (demo)', ar: 'الوصل للخدمات اللوجستية (تجريبي)' },
  { id: 'demo-c3', en: 'Rawabi Clinics Group (demo)', ar: 'مجموعة الروابي للعيادات (تجريبي)' },
];
const SUPPLIERS = [
  { id: 'demo-s1', en: 'Najd Office Supplies (demo)', ar: 'نجد للمستلزمات المكتبية (تجريبي)' },
  { id: 'demo-s2', en: 'Tower Properties Management (demo)', ar: 'إدارة أبراج العقارية (تجريبي)' },
  { id: 'demo-s3', en: 'Bridge Cloud Services (demo)', ar: 'بريدج للخدمات السحابية (تجريبي)' },
];
// [customer, days ago, revenue lines [description, price, tax code]]
const INVOICES: Array<[number, number, Array<[string, string, string]>]> = [
  [0, 52, [['Conformity assessment, phase 1', '18000.00', 'sa_vat_standard']]],
  [
    1,
    33,
    [
      ['Process review workshop', '7500.00', 'sa_vat_standard'],
      ['Export documentation', '1200.00', 'sa_vat_zero'],
    ],
  ],
  [2, 12, [['Annual support subscription', '24000.00', 'sa_vat_standard']]],
  [0, 4, [['Conformity assessment, phase 2', '9500.00', 'sa_vat_standard']]],
];
// [supplier, days ago, expense account code, description, price]
const BILLS: Array<[number, number, string, string, string]> = [
  [1, 40, '6200', 'Office rent, one month', '12000.00'],
  [0, 18, '5100', 'Printing of client reports', '860.00'],
  [2, 6, '5100', 'Cloud hosting, one month', '3400.00'],
];

it('adds the demo parties, invoices and bills to the first company', async () => {
  const admin = adminPool();
  const url = process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres';
  if (!/@(127\.0\.0\.1|localhost)[:/]/.test(url))
    throw new Error('The demo data is for the local database only');
  const user = (
    await admin.query<{ id: string }>("select id from auth.users where email = 'dev@algonova.local'")
  ).rows[0];
  if (!user)
    throw new Error('Run `pnpm db:create-staff` first: the demo data is entered by the local dev account');
  const actor = actorFor(user);
  const company = COMPANY.sa;
  // Both are safe to run again; they make the script work on a database that only has the migrations and the seed.
  await provisionMasterdataSeries(admin, company);
  await provisionFinance(admin, company);
  const pool = getPool(url);
  const run = async (command: unknown, key: string, input: unknown) => {
    const r = await executeCommand(pool, command as never, {
      actor,
      companyId: company,
      idempotencyKey: key,
      input,
      channel: 'script',
    });
    if (!r.ok) throw new Error(`${key}: ${r.code}: ${r.message}`);
    return r.data as { id: string };
  };
  const party = async (p: { id: string; en: string; ar: string }, role: 'customer' | 'supplier') => {
    const r = await run(createParty, `${p.id}-party`, {
      kind: 'organisation',
      nameEn: p.en,
      nameAr: p.ar,
      country: 'SA',
      roles: [role],
      source: 'demo',
      externalId: p.id,
    });
    // A new role waits for review; the demo parties are active so documents can be issued to them.
    await admin.query(
      "update masterdata.party_role set status = 'active' where company_id = $1 and party_id = $2",
      [company, r.id],
    );
    return r.id;
  };
  const customers = [];
  for (const c of CUSTOMERS) customers.push(await party(c, 'customer'));
  const suppliers = [];
  for (const s of SUPPLIERS) suppliers.push(await party(s, 'supplier'));

  const day = async (ago: number) =>
    (
      await admin.query<{ d: string }>(
        "select ((now() at time zone 'Asia/Riyadh')::date - $1::int)::text as d",
        [ago],
      )
    ).rows[0]!.d;

  let n = 0;
  for (const [c, ago, lines] of INVOICES)
    await run(issueInvoice, `demo-inv-${++n}`, {
      customerId: customers[c],
      issueDate: await day(ago),
      currency: 'SAR',
      memo: 'Demo data',
      lines: lines.map(([description, unitPrice, taxCode]) => ({
        description,
        quantity: '1',
        unitPrice,
        taxCode,
      })),
    });
  n = 0;
  for (const [s, ago, code, description, price] of BILLS) {
    const acc = (
      await admin.query<{ id: string }>('select id from ledger.account where company_id = $1 and code = $2', [
        company,
        code,
      ])
    ).rows[0];
    if (!acc) throw new Error(`Account ${code} is missing: run \`pnpm db:finance\` first`);
    await run(enterBill, `demo-bill-${++n}`, {
      supplierId: suppliers[s],
      invoiceDate: await day(ago),
      supplierInvoiceNo: `DEMO-${100 + n}`,
      currency: 'SAR',
      memo: 'Demo data',
      lines: [
        {
          description,
          accountId: acc.id,
          quantity: '1',
          unitPrice: price,
          discount: '0',
          taxCode: 'sa_vat_standard',
        },
      ],
    });
  }
  const count = await admin.query<{ n: number }>(
    "select (select count(*) from ar.invoice where company_id = $1 and memo = 'Demo data')::int as n",
    [company],
  );
  expect(count.rows[0]!.n).toBeGreaterThanOrEqual(INVOICES.length);
});

// Credit and collections on top of the demo invoices (part 17): limits, classes, one request of each kind and a first
// contact, promise and dispute, so the credit and collections screens show something. Fixed keys, safe to run again.
it('adds the demo credit limits and a few collection records', async () => {
  const admin = adminPool();
  const url = process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres';
  if (!/@(127\.0\.0\.1|localhost)[:/]/.test(url))
    throw new Error('The demo data is for the local database only');
  const user = (
    await admin.query<{ id: string }>("select id from auth.users where email = 'dev@algonova.local'")
  ).rows[0];
  if (!user) throw new Error('Run `pnpm db:create-staff` first');
  const actor = actorFor(user);
  const company = COMPANY.sa;
  await provisionFinance(admin, company);
  const pool = getPool(url);
  const run = async (command: unknown, key: string, input: unknown) => {
    const r = await executeCommand(pool, command as never, {
      actor,
      companyId: company,
      idempotencyKey: key,
      input,
      channel: 'script',
    });
    if (!r.ok) throw new Error(`${key}: ${r.code}: ${r.message}`);
    return r.data as { id: string };
  };
  const ids = (
    await admin.query<{ id: string; role_id: string; external_id: string }>(
      `select p.id, r.id as role_id, p.external_id from masterdata.party p
         join masterdata.party_role r on r.company_id = p.company_id and r.party_id = p.id and r.role = 'customer'
        where p.company_id = $1 and p.external_id = any($2)`,
      [company, CUSTOMERS.map((c) => c.id)],
    )
  ).rows;
  const by = (k: string) => {
    const x = ids.find((v) => v.external_id === k);
    if (!x) throw new Error('Run the first demo step first');
    return x;
  };
  const today = (
    await admin.query<{ d: string }>("select (now() at time zone 'Asia/Riyadh')::date::text as d")
  ).rows[0]!.d;
  const limits: Array<[string, string, string, 'A' | 'B' | 'C']> = [
    ['demo-c1', '40000.00', '10', 'A'],
    ['demo-c2', '8000.00', '0', 'C'],
    ['demo-c3', '60000.00', '5', 'B'],
  ];
  for (const [id, amount, tolerancePct, riskClass] of limits) {
    await run(setCreditLimit, `demo-limit-${id}`, {
      partyRoleId: by(id).role_id,
      amount,
      currency: 'SAR',
      tolerancePct,
      validFrom: '2026-01-01',
      reason: 'Demo data',
    });
    await run(rateCustomer, `demo-rate-${id}`, { customerId: by(id).id, riskClass });
  }
  await run(submitLimitRequest, 'demo-limit-request', {
    customerId: by('demo-c1').id,
    type: 'increase',
    amount: '60000.00',
    currency: 'SAR',
    tolerancePct: '10',
    validFrom: today,
    reason: 'Larger phase 3 engagement agreed with the customer',
  });
  await run(requestException, 'demo-exception', {
    customerId: by('demo-c2').id,
    kind: 'document',
    amount: '3000.00',
    currency: 'SAR',
    reason: 'Month-end invoice, payment promised on the 15th',
  });
  await run(proposeBlock, 'demo-block-proposal', {
    customerId: by('demo-c2').id,
    evidence: { note: 'Two reminders sent, no reply for 30 days' },
  });
  await run(refreshAccounts, 'demo-refresh', {});
  await run(recordContact, 'demo-contact', {
    customerId: by('demo-c2').id,
    channel: 'call',
    summary: 'Spoke to the accountant; the invoice is with the director for signature',
  });
  const open = (
    await admin.query<{ id: string }>(
      `select i.id from ar.invoice i where i.company_id = $1 and i.customer_id = $2 and i.memo = 'Demo data' order by i.issue_date limit 1`,
      [company, by('demo-c1').id],
    )
  ).rows[0];
  if (!open) throw new Error('The demo invoices are missing');
  await run(recordPromise, 'demo-promise', {
    customerId: by('demo-c1').id,
    promisedBy: 'Finance manager',
    lines: [{ dueOn: today, amount: '5000.00', currency: 'SAR' }],
  });
  await run(openDispute, 'demo-dispute', {
    customerId: by('demo-c1').id,
    reasonCode: (
      await admin.query<{ code: string }>(
        'select code from collections.dispute_reason where company_id = $1 and active order by code limit 1',
        [company],
      )
    ).rows[0]!.code,
    description: 'The customer says the first phase was invoiced twice for the same visit',
    lines: [{ invoiceId: open.id, amount: '2000.00' }],
  });
  const n = await admin.query<{ n: number }>(
    'select count(*)::int as n from collections.dispute_case where company_id = $1',
    [company],
  );
  expect(n.rows[0]!.n).toBeGreaterThanOrEqual(1);
});
