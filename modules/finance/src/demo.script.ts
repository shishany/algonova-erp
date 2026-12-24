import { executeCommand, getPool } from '@algonova/kernel';
import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { actorFor, adminPool, closeAdminPool, COMPANY } from '@algonova/testing';
import { afterAll, expect, it } from 'vitest';
import { enterBill, issueInvoice, provisionFinance } from './index';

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
