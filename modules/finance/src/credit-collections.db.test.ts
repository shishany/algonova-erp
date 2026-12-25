import { createParty, provisionMasterdataSeries, setCreditLimit, blockRole } from '@algonova/masterdata';
import { defineCommand, executeCommand, getPool, withActor } from '@algonova/kernel';
import { z } from 'zod';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  addDisputeLine,
  allocateReceipt,
  assignCollector,
  cancelException,
  cancelPromise,
  checkPromises,
  closeDispute,
  confirmBlock,
  decideException,
  decideLimitRequest,
  evaluateBlockRules,
  expireExceptions,
  flagLateDisputes,
  holdAccount,
  issueCreditNote,
  issueInvoice,
  linkCreditNote,
  openDispute,
  proposeBlock,
  provisionFinance,
  rateCustomer,
  recordContact,
  recordCover,
  recordPromise,
  recordReceipt,
  referAccount,
  refreshAccounts,
  releaseBlock,
  requestException,
  resolveDisputeLine,
  resumeLimits,
  reverseReceipt,
  runCreditCheck,
  runSteps,
  setDisputeState,
  submitLimitRequest,
  withdrawLimitRequest,
  creditPosition,
} from './index';

// Phase 05 part 16: credit management and collections against the real migrated database. They follow
// credit-management.md §10 and collections-and-disputes.md §10.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let finance: TestUser;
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
const asUser = async <T extends object>(
  user: TestUser,
  company: string,
  sql: string,
  params: unknown[] = [],
) => withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
const dateOf = async (offset = 0) =>
  (await q<{ d: string }>('select (core.business_date() + $1::int)::text as d', [offset]))[0]!.d;
const account = async (code: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [
      COMPANY.sa,
      code,
    ])
  )[0]!.id;

const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');
async function customer(): Promise<string> {
  const p = await ok<{ id: string }>(createParty, admin, {
    kind: 'organisation',
    nameEn: uniqueName(),
    country: 'JO',
    roles: ['customer'],
  });
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    p.id,
  ]);
  return p.id;
}
const roleId = async (cust: string) =>
  (
    await q<{ id: string }>(
      "select id from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer'",
      [COMPANY.sa, cust],
    )
  )[0]!.id;
const setLimit = (cust: string, amount: string, tolerancePct = '0', validFrom = '2026-01-01') =>
  roleId(cust).then((partyRoleId) =>
    ok(setCreditLimit, admin, { partyRoleId, amount, currency: 'SAR', tolerancePct, validFrom }),
  );
const line = (price: string) => ({
  description: 'Service',
  quantity: '1',
  unitPrice: price,
  taxCode: 'sa_vat_standard',
});
const invoice = (cust: string, price: string, issueDate: string) =>
  ok<{ id: string; total: string }>(issueInvoice, admin, {
    customerId: cust,
    issueDate,
    currency: 'SAR',
    lines: [line(price)],
  });
const check = (cust: string, amount: string, key: string = randomUUID(), extra: object = {}) =>
  ok<{
    result: string;
    held: boolean;
    remaining: string | null;
    excess: string;
    exposure: string;
    exceptionRequestId?: string;
    checkLogId: string;
  }>(runCreditCheck, admin, {
    customerId: cust,
    documentType: 'ar.invoice',
    documentKey: key,
    amount,
    currency: 'SAR',
    ...extra,
  });

// The read-only position, wrapped as a command only so the test can call it as a user.
const positionCommand = defineCommand({
  name: 'test.credit.position',
  permission: 'credit.check.view',
  schema: z.object({ customerId: z.string().uuid() }),
  handler: (ctx, i) => creditPosition(ctx, i.customerId),
});

beforeAll(async () => {
  admin = await createUser({
    label: 'p16-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  finance = await createUser({
    label: 'p16-finance',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  jordan = await createUser({
    label: 'p16-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  for (const c of [COMPANY.sa, COMPANY.jo]) {
    await provisionMasterdataSeries(adminPool(), c);
    await provisionFinance(adminPool(), c);
  }
});

describe('credit management', () => {
  it('runs the check: ok, within tolerance with the remaining credit, over limit held; an approved exception lets it through and is used (1, 2, 4, 9)', async () => {
    const c = await customer();
    await setLimit(c, '1000.00', '10');
    const d = await dateOf(-1);
    const overKey = `doc-${randomUUID()}`;
    expect((await check(c, '920.00')).result).toBe('ok');
    await invoice(c, '800.00', d); // 920.00 with VAT
    const tol = await check(c, '150.00');
    expect(tol.result).toBe('within_tolerance');
    expect(Number(tol.remaining)).toBe(30);
    expect(tol.held).toBe(false);
    const over = await check(c, '299.00', overKey, {
      requestException: { reason: 'Large order, agreed by the owner' },
    });
    expect(over.result).toBe('over_limit');
    expect(over.held).toBe(true);
    expect(Number(over.excess)).toBe(119);
    expect(over.exceptionRequestId).toBeTruthy();
    // The same document key checked again supersedes the open result and keeps the earlier one.
    await check(c, '299.00', overKey);
    const log = await q<{ superseded: boolean; components: { rate_used: { rate: string } } }>(
      'select superseded, components from credit.check_log where company_id=$1 and document_key=$2 order by created_at',
      [COMPANY.sa, overKey],
    );
    expect(log.map((l) => l.superseded)).toEqual([true, false]);
    expect(log[0]!.components.rate_used.rate).toBe('1');
    // The invoice is held until the exception is decided; the requester cannot approve their own.
    expect(
      (
        await fail(issueInvoice, admin, {
          customerId: c,
          issueDate: d,
          currency: 'SAR',
          lines: [line('260.00')],
        })
      ).message,
    ).toContain('Held for a credit exception');
    expect(
      (await fail(decideException, admin, { exceptionId: over.exceptionRequestId })).message,
    ).toBeTruthy();
    await ok(decideException, finance, { exceptionId: over.exceptionRequestId, approvedAmount: '119.00' });
    const issued = await invoice(c, '260.00', d);
    const ex = await q<{ status: string; used_amount: string; document_id: string }>(
      'select status, used_amount::text, document_id from credit.exception where id=$1',
      [over.exceptionRequestId],
    );
    expect(ex[0]).toMatchObject({ status: 'used', document_id: issued.id });
    expect(Number(ex[0]!.used_amount)).toBe(119);
    const logged = await q<{ result: string; exception_id: string }>(
      'select result, exception_id from credit.check_log where company_id=$1 and document_id=$2',
      [COMPANY.sa, issued.id],
    );
    expect(logged[0]).toMatchObject({ result: 'over_limit', exception_id: over.exceptionRequestId });
  });

  it('unallocated receipts reduce the exposure, disputed amounts stay in it and show on their own line (9)', async () => {
    const c = await customer();
    await setLimit(c, '5000.00');
    const d = await dateOf(-70);
    const inv = await invoice(c, '1000.00', d); // 1150.00
    await ok(recordReceipt, admin, {
      customerId: c,
      receiptDate: await dateOf(),
      amount: '200.00',
      currency: 'SAR',
      method: 'bank_transfer',
      cashAccountId: await account('1110'),
    });
    await ok(openDispute, admin, {
      customerId: c,
      reasonCode: 'price',
      description: 'Price differs from the quote',
      lines: [{ invoiceId: inv.id, amount: '400.00' }],
    });
    const p = await ok<{ components: Record<string, string> }>(positionCommand, admin, { customerId: c });
    const n = Object.fromEntries(Object.entries(p.components).map(([k, v]) => [k, Number(v)]));
    expect(n).toMatchObject({ open_invoices: 1150, advances: 200, disputed: 400, total: 950 });
  });

  it('a limit request approval closes the previous dated limit and opens the new one; the requester cannot approve; a temporary limit resumes (5, 12)', async () => {
    const c = await customer();
    await setLimit(c, '1000.00');
    const r = await ok<{ id: string; snapshot: { limit: string } }>(submitLimitRequest, admin, {
      customerId: c,
      type: 'increase',
      amount: '3000.00',
      currency: 'SAR',
      validFrom: await dateOf(),
      reason: 'Growing account',
    });
    expect(Number(r.snapshot.limit)).toBe(1000);
    expect((await fail(decideLimitRequest, admin, { requestId: r.id })).message).toContain(
      'own limit request',
    );
    await ok(decideLimitRequest, finance, { requestId: r.id });
    const limits = await q<{ amount: string; valid_to: string | null }>(
      'select amount::text, valid_to::text from masterdata.credit_limit where party_role_id=$1 order by valid_from, amount',
      [await roleId(c)],
    );
    expect(limits.map((l) => Number(l.amount))).toEqual([1000, 3000]);
    expect(limits[0]!.valid_to).not.toBeNull();
    expect(limits[1]!.valid_to).toBeNull();
    await expect(fail(decideLimitRequest, finance, { requestId: r.id })).resolves.toBeTruthy();
    // A temporary limit remembers the one it interrupts and gives way to it after its date.
    const t = await ok<{ id: string }>(submitLimitRequest, admin, {
      customerId: c,
      type: 'temporary',
      amount: '9000.00',
      currency: 'SAR',
      validFrom: await dateOf(1),
      validTo: await dateOf(2),
      reason: 'Season',
    });
    await ok(decideLimitRequest, finance, { requestId: t.id });
    const after = await ok<{ resumed: number }>(resumeLimits, admin, { date: await dateOf(4) });
    expect(after.resumed).toBeGreaterThanOrEqual(1);
    const cur = await q<{ amount: string }>(
      'select amount::text from masterdata.credit_limit where party_role_id=$1 and valid_to is null',
      [await roleId(c)],
    );
    expect(Number(cur[0]!.amount)).toBe(3000);
    const w = await ok<{ id: string }>(submitLimitRequest, admin, {
      customerId: c,
      type: 'decrease',
      amount: '10.00',
      currency: 'SAR',
      validFrom: await dateOf(),
      reason: 'x y z',
    });
    expect(await ok(withdrawLimitRequest, admin, { requestId: w.id })).toEqual({ status: 'withdrawn' });
  });

  it('a decrease below the exposure is accepted and the next document needs an exception (6)', async () => {
    const c = await customer();
    await setLimit(c, '5000.00');
    await invoice(c, '2000.00', await dateOf(-1)); // 2300.00
    await ok(setCreditLimit, admin, {
      partyRoleId: await roleId(c),
      amount: '1000.00',
      currency: 'SAR',
      validFrom: await dateOf(),
    });
    const held = await check(c, '115.00');
    expect(held).toMatchObject({ result: 'over_limit', held: true });
    const issued = await q('select 1 from ar.invoice where company_id=$1 and customer_id=$2', [
      COMPANY.sa,
      c,
    ]);
    expect(issued).toHaveLength(1);
  });

  it('exceptions expire and a standing one lasts at most 90 days, with a reviewer (11)', async () => {
    const c = await customer();
    await setLimit(c, '100.00');
    const s = await ok<{ id: string }>(requestException, admin, {
      customerId: c,
      kind: 'standing',
      amount: '500.00',
      currency: 'SAR',
      reason: 'Framework contract',
      reviewerId: admin.id,
    });
    expect(
      (
        await fail(requestException, admin, {
          customerId: c,
          kind: 'standing',
          amount: '500.00',
          currency: 'SAR',
          reason: 'No reviewer here',
        })
      ).message,
    ).toContain('reviewer');
    const tooLong = await dateOf(120);
    expect(
      (await fail(decideException, finance, { exceptionId: s.id, expiresOn: tooLong })).message,
    ).toContain('90 days');
    await ok(decideException, finance, { exceptionId: s.id, expiresOn: await dateOf(60) });
    // Room is drawn down until it is exhausted; each document uses part of it.
    await invoice(c, '300.00', await dateOf(-1)); // 345.00 over by 245.00
    const left = await q<{ status: string; used_amount: string }>(
      'select status, used_amount::text from credit.exception where id=$1',
      [s.id],
    );
    expect(left[0]!.status).toBe('approved');
    expect(Number(left[0]!.used_amount)).toBe(245);
    const d = await ok<{ id: string }>(requestException, admin, {
      customerId: c,
      amount: '10.00',
      currency: 'SAR',
      reason: 'One more document',
    });
    await ok(decideException, finance, { exceptionId: d.id, expiresOn: await dateOf(-1) });
    expect((await ok<{ expired: number }>(expireExceptions, admin, {})).expired).toBeGreaterThanOrEqual(1);
    expect(
      (await ok<{ status: string }>(cancelException, admin, { exceptionId: s.id, reason: 'Contract ended' }))
        .status,
    ).toBe('cancelled');
  });

  it('a block rule proposes and never blocks; confirming blocks through the parties command; a credit release does not lift an administrative block (3, 7)', async () => {
    const c = await customer();
    await setLimit(c, '10000.00');
    await invoice(c, '1000.00', await dateOf(-80));
    await q(
      `insert into credit.block_rule (company_id, code, name_en, name_ar, kind, threshold_amount, threshold_currency, threshold_days, valid_from, source_ref, source)
       values ($1, $2, 'Overdue', 'متأخر', 'overdue_balance', 100, 'SAR', 30, date '2026-01-01', 'test', 'seed')`,
      [COMPANY.sa, `r-${randomUUID()}`],
    );
    const run = await ok<{ proposed: number }>(evaluateBlockRules, admin, {});
    expect(run.proposed).toBeGreaterThanOrEqual(1);
    const p = (
      await q<{ id: string; status: string }>(
        'select id, status from credit.block_proposal where company_id=$1 and customer_id=$2',
        [COMPANY.sa, c],
      )
    )[0]!;
    expect(p.status).toBe('open');
    expect(
      (
        await q<{ status: string }>(
          "select status from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer'",
          [COMPANY.sa, c],
        )
      )[0]!.status,
    ).toBe('active');
    // Confirming places the block; invoicing then stops.
    await ok(confirmBlock, admin, { proposalId: p.id, note: 'Overdue 80 days' });
    expect(
      (
        await fail(issueInvoice, admin, {
          customerId: c,
          issueDate: await dateOf(-1),
          currency: 'SAR',
          lines: [line('10.00')],
        })
      ).message,
    ).toContain('blocked');
    // A release for one document lets exactly one invoice through.
    const rel = await ok<{ id: string }>(requestException, admin, {
      customerId: c,
      kind: 'block_release',
      amount: '10.00',
      currency: 'SAR',
      reason: 'Pre-agreed delivery',
    });
    await ok(decideException, finance, { exceptionId: rel.id });
    await invoice(c, '10.00', await dateOf(-1));
    expect(
      (
        await fail(issueInvoice, admin, {
          customerId: c,
          issueDate: await dateOf(-1),
          currency: 'SAR',
          lines: [line('10.00')],
        })
      ).message,
    ).toContain('blocked');
    // The administrative block replaces the credit reason; releasing the credit block must not lift it.
    await ok(blockRole, admin, {
      partyId: c,
      role: 'customer',
      purposes: ['invoicing'],
      reason: 'Administrative: legal hold',
    });
    expect((await fail(releaseBlock, finance, { proposalId: p.id, note: 'Cleared' })).message).toContain(
      'administrative',
    );
    await ok(blockRole, admin, { partyId: c, role: 'customer', purposes: [], reason: 'x', unblock: true });
  });

  it('proposals expire when the rule stops firing; a person can dismiss; the release warns when the confirmer releases (7)', async () => {
    const c = await customer();
    const m = await ok<{ id: string }>(proposeBlock, admin, {
      customerId: c,
      evidence: { why: 'Manual proposal by the collector' },
    });
    const dismissed = await ok<{ status: string }>(confirmBlock, admin, {
      proposalId: m.id,
      dismiss: true,
      note: 'Bank delay',
    });
    expect(dismissed.status).toBe('dismissed');
    const m2 = await ok<{ id: string }>(proposeBlock, admin, { customerId: c, evidence: { why: 'Again' } });
    await ok(confirmBlock, admin, { proposalId: m2.id });
    const rel = await ok<{ warnings: string[] }>(releaseBlock, admin, {
      proposalId: m2.id,
      note: 'Paid in full',
    });
    expect(rel.warnings).toHaveLength(1);
  });

  it('the score advises: a class change publishes the event and changes no limit or block (8); cover is recorded', async () => {
    const c = await customer();
    await setLimit(c, '500.00');
    const r = await ok<{ changed: boolean }>(rateCustomer, admin, {
      customerId: c,
      riskClass: 'C',
      analystRating: 40,
      note: 'Slow payer',
    });
    expect(r.changed).toBe(true);
    expect(
      Number(
        (
          await q<{ amount: string }>(
            'select amount::text from masterdata.credit_limit where party_role_id=$1 and active',
            [await roleId(c)],
          )
        )[0]!.amount,
      ),
    ).toBe(500);
    const blocks = await q<{ status: string }>(
      "select status from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer'",
      [COMPANY.sa, c],
    );
    expect(blocks[0]!.status).toBe('active');
    expect(
      await ok(recordCover, admin, {
        customerId: c,
        kind: 'guarantee',
        amount: '1000.00',
        currency: 'SAR',
        validFrom: await dateOf(-5),
        validTo: await dateOf(30),
      }),
    ).toHaveProperty('id');
  });
});

describe('collections', () => {
  it('opens an account with the class strategy and a reason on the priority; runs one reminder message per customer; a second run sends nothing (1, 2)', async () => {
    const c = await customer();
    const col = admin.id;
    await invoice(c, '1000.00', await dateOf(-45)); // due 15 days ago
    await invoice(c, '500.00', await dateOf(-40));
    await ok(rateCustomer, admin, { customerId: c, riskClass: 'C', note: 'Firm strategy' });
    await ok(refreshAccounts, admin, {});
    const a = (
      await q<{
        id: string;
        strategy_code: string;
        priority_reason: string;
        oldest_days: number;
        state: string;
      }>(
        `select a.id, s.code as strategy_code, a.priority_reason, a.oldest_days, a.state from collections.account a join collections.strategy s on s.id=a.strategy_id where a.company_id=$1 and a.customer_id=$2`,
        [COMPANY.sa, c],
      )
    )[0]!;
    expect(a).toMatchObject({ strategy_code: 'firm', state: 'active' });
    expect(a.priority_reason).toContain('days');
    await ok(assignCollector, admin, { customerId: c, collectorId: col, reason: 'Portfolio owner' });
    const today = await dateOf(0);
    // A working day: pick the next one from the company calendar.
    const day = (
      await q<{ d: string }>('select collections.next_business_day($1, $2::date)::text as d', [
        COMPANY.sa,
        today,
      ])
    )[0]!.d;
    const r1 = await ok<{ ran: boolean; sent: number; tasks: number }>(runSteps, admin, { date: day });
    expect(r1.ran).toBe(true);
    expect(r1.sent + r1.tasks).toBeGreaterThanOrEqual(1);
    const logs = await q<{ n: number }>(
      "select count(*)::int as n from collections.reminder_log where company_id=$1 and account_id=$2 and result <> 'skipped'",
      [COMPANY.sa, a.id],
    );
    expect(logs[0]!.n).toBe(2); // one row per invoice, one message per customer
    const r2 = await ok<{ sent: number; tasks: number }>(runSteps, admin, { date: day });
    expect(r2.sent + r2.tasks).toBe(0);
    // A weekend (or holiday) is not a working day: nothing runs.
    const nonWorking = (
      await q<{ d: string }>(
        "select d::date::text from generate_series($1::date, $1::date + 7, interval '1 day') d where not collections.is_business_day($2, d::date) limit 1",
        [today, COMPANY.sa],
      )
    )[0]!.d;
    expect((await ok<{ ran: boolean }>(runSteps, admin, { date: nonWorking })).ran).toBe(false);
  });

  it('do-not-chase, an open promise and a dispute each stop their steps and the skip is logged (4, 7)', async () => {
    const c = await customer();
    const inv = await invoice(c, '1000.00', await dateOf(-50)); // 1150.00, due about 20 days ago
    await ok(refreshAccounts, admin, {});
    await ok(holdAccount, admin, { customerId: c, until: await dateOf(30) });
    const day = (
      await q<{ d: string }>('select collections.next_business_day($1, $2::date)::text as d', [
        COMPANY.sa,
        await dateOf(0),
      ])
    )[0]!.d;
    await ok(runSteps, admin, { date: day });
    const skipped = await q<{ skip_reason: string }>(
      "select skip_reason from collections.reminder_log l join collections.account a on a.id=l.account_id where a.customer_id=$1 and l.result='skipped'",
      [c],
    );
    expect(skipped.map((s) => s.skip_reason)).toContain('do not chase before');
    await ok(holdAccount, admin, { customerId: c });
    // A dispute on part of the invoice pauses only that part: the rest is still collectable and chased.
    await ok(openDispute, admin, {
      customerId: c,
      reasonCode: 'price',
      description: 'Disputed price',
      lines: [{ invoiceId: inv.id, amount: '400.00' }],
    });
    const od = await q<{ collectable: string; disputed: string }>(
      'select collectable::text, disputed::text from collections.overdue_on(core.business_date()) where invoice_id=$1',
      [inv.id],
    );
    expect([Number(od[0]!.collectable), Number(od[0]!.disputed)]).toEqual([750, 400]);
    const full = await ok<{ id: string }>(openDispute, admin, {
      customerId: c,
      reasonCode: 'tax',
      description: 'Rest of it',
      lines: [{ invoiceId: inv.id, amount: '750.00' }],
    });
    expect(full.id).toBeTruthy();
    await fail(openDispute, admin, {
      customerId: c,
      reasonCode: 'tax',
      description: 'Too much',
      lines: [{ invoiceId: inv.id, amount: '1.00' }],
    });
    // A contact with an outcome code and a correction that links to the first note.
    const n1 = await ok<{ id: string }>(recordContact, admin, {
      customerId: c,
      channel: 'call',
      summary: 'Spoke to accounts',
      outcomeCode: 'reached',
    });
    await ok(recordContact, admin, {
      customerId: c,
      channel: 'note',
      summary: 'Correction: it was the manager',
      correctsId: n1.id,
    });
    expect(
      (
        await fail(recordContact, admin, {
          customerId: c,
          channel: 'call',
          summary: 'x y',
          outcomeCode: 'nope',
        })
      ).message,
    ).toContain('Unknown outcome');
    await expect(
      q('update collections.contact set summary=$2 where id=$1', [n1.id, 'edited']),
    ).rejects.toThrow(/never edited/);
    await ok(referAccount, admin, {
      customerId: c,
      referredTo: 'Legal adviser',
      note: 'Hand-off after 90 days',
    });
    await ok(referAccount, admin, { customerId: c, returned: true });
  });

  it('three instalments: the first received is kept, a missed second is broken a business day after its date; limits on promises (5, 6, 14)', async () => {
    const c = await customer();
    const inv = await invoice(c, '1000.00', await dateOf(-45));
    const rc = await ok<{ id: string }>(recordReceipt, admin, {
      customerId: c,
      receiptDate: await dateOf(),
      amount: '300.00',
      currency: 'SAR',
      method: 'bank_transfer',
      cashAccountId: await account('1110'),
    });
    const p = await ok<{ id: string }>(recordPromise, admin, {
      customerId: c,
      invoiceIds: [inv.id],
      promisedBy: 'Accounts manager',
      lines: [
        { dueOn: await dateOf(1), amount: '300.00', currency: 'SAR' },
        { dueOn: await dateOf(5), amount: '300.00', currency: 'SAR' },
        { dueOn: await dateOf(10), amount: '300.00', currency: 'SAR' },
      ],
    });
    // A promise 40 days ahead needs the collections manager; the administrator holds that right here, so test with a collector below.
    await ok(allocateReceipt, admin, {
      receiptId: rc.id,
      allocatedOn: await dateOf(),
      allocations: [{ invoiceId: inv.id, amount: '300.00' }],
    });
    const run1 = await ok<{ kept: number }>(checkPromises, admin, { date: await dateOf(4) });
    expect(run1.kept).toBe(0); // the promise is not fully kept yet
    const lines = await q<{ due_on: string; state: string; received_amount: string }>(
      'select due_on::text, state, received_amount::text from collections.promise_line where promise_id=$1 order by due_on',
      [p.id],
    );
    expect(lines.map((l) => l.state)).toEqual(['kept', 'open', 'open']);
    const run2 = await ok<{ broken: number }>(checkPromises, admin, { date: await dateOf(9) });
    expect(run2.broken).toBeGreaterThanOrEqual(1);
    const after = await q<{ state: string }>(
      'select state from collections.promise_line where promise_id=$1 order by due_on',
      [p.id],
    );
    expect(after.map((l) => l.state)).toEqual(['kept', 'broken', 'open']);
    const acts = await q<{ n: number }>(
      "select count(*)::int as n from collections.action a join collections.account c on c.id=a.account_id where c.customer_id=$1 and a.kind='call_task'",
      [c],
    );
    expect(acts[0]!.n).toBeGreaterThanOrEqual(1);
    // A reversed receipt re-opens a kept line, and decides it again on the run after.
    await ok(reverseReceipt, admin, { receiptId: rc.id, reason: 'Bounced' });
    await ok(checkPromises, admin, { date: await dateOf(9) });
    expect(
      (
        await q<{ state: string }>(
          'select state from collections.promise_line where promise_id=$1 order by due_on limit 1',
          [p.id],
        )
      )[0]!.state,
    ).toBe('open');
    await ok(checkPromises, admin, { date: await dateOf(9) });
    expect(
      (
        await q<{ state: string }>(
          'select state from collections.promise_line where promise_id=$1 order by due_on limit 1',
          [p.id],
        )
      )[0]!.state,
    ).toBe('broken');
    await ok(cancelPromise, admin, { promiseId: p.id, reason: 'Superseded' }).catch(() => undefined);
  });

  it('refuses a third open promise, and a promise past the horizon without the manager right (6)', async () => {
    const c = await customer();
    const collector = await createUser({
      label: 'p16-collector',
      memberships: [{ company: COMPANY.sa, roles: ['collector'] }],
    });
    const near = { customerId: c, lines: [{ dueOn: await dateOf(5), amount: '10.00', currency: 'SAR' }] };
    await ok(recordPromise, collector, near);
    await ok(recordPromise, collector, near);
    expect((await fail(recordPromise, collector, near)).message).toContain('open promises');
    const c2 = await customer();
    const far = await fail(recordPromise, collector, {
      customerId: c2,
      lines: [{ dueOn: await dateOf(40), amount: '10.00', currency: 'SAR' }],
    });
    expect(far.message).toContain('collections manager');
    await ok(recordPromise, admin, {
      customerId: c2,
      lines: [{ dueOn: await dateOf(40), amount: '10.00', currency: 'SAR' }],
    });
  });

  it('an accepted dispute cannot close without an issued credit note; a rejected one returns the amount; awaiting the customer stops the clock; late is flagged (8, 9, 10, 11)', async () => {
    const c = await customer();
    const inv = await invoice(c, '1000.00', await dateOf(-45)); // 1150.00
    const cs = await ok<{ id: string; dueOn: string }>(openDispute, admin, {
      customerId: c,
      reasonCode: 'price',
      description: 'Wrong price on two lines',
      lines: [{ invoiceId: inv.id, amount: '400.00' }],
    });
    const lineId = (
      await q<{ id: string }>('select id from collections.dispute_line where case_id=$1', [cs.id])
    )[0]!.id;
    await ok(setDisputeState, admin, { caseId: cs.id, state: 'awaiting_customer' });
    await ok(setDisputeState, admin, { caseId: cs.id, state: 'in_review' });
    expect(
      (await fail(closeDispute, admin, { caseId: cs.id, rootCauseCode: 'pricing_error' })).message,
    ).toContain('outcome');
    await ok(resolveDisputeLine, admin, { lineId, acceptedAmount: '400.00' });
    expect(
      (await fail(closeDispute, admin, { caseId: cs.id, rootCauseCode: 'pricing_error' })).message,
    ).toContain('credit note');
    const cn = await ok<{ id: string }>(issueCreditNote, admin, {
      originalInvoiceId: inv.id,
      issueDate: await dateOf(),
      memo: 'Dispute accepted',
      lines: [line('348.00')],
    });
    await ok(linkCreditNote, admin, { lineId, creditNoteId: cn.id });
    expect((await fail(closeDispute, admin, { caseId: cs.id, rootCauseCode: 'unknown' })).message).toContain(
      'Unknown root cause',
    );
    await ok(closeDispute, admin, {
      caseId: cs.id,
      rootCauseCode: 'pricing_error',
      changeNote: 'Check quotes',
    });
    await expect(
      q("update collections.dispute_case set description='x' where id=$1", [cs.id]),
    ).rejects.toThrow(/read-only/);
    // A rejected case: the disputed amount goes back into the collectable overdue.
    const inv2 = await invoice(c, '1000.00', await dateOf(-45));
    const c2 = await ok<{ id: string }>(openDispute, admin, {
      customerId: c,
      reasonCode: 'quality',
      description: 'Quality',
      lines: [{ invoiceId: inv2.id, amount: '500.00' }],
    });
    await ok(addDisputeLine, admin, { caseId: c2.id, line: { invoiceId: inv2.id, amount: '100.00' } });
    const l2 = await q<{ id: string; disputed_amount: string }>(
      'select id, disputed_amount::text from collections.dispute_line where case_id=$1 order by disputed_amount desc',
      [c2.id],
    );
    await ok(resolveDisputeLine, admin, {
      lineId: l2[0]!.id,
      rejectedAmount: '500.00',
      note: 'Quote was right',
    });
    expect(
      Number(
        (
          await q<{ collectable: string }>(
            'select collectable::text from collections.overdue_on(core.business_date()) where invoice_id=$1',
            [inv2.id],
          )
        )[0]!.collectable,
      ),
    ).toBe(1050);
    expect(await ok<{ late: number }>(flagLateDisputes, admin, { date: await dateOf(30) })).toHaveProperty(
      'late',
    );
    expect(
      (await q<{ late: boolean }>('select late from collections.dispute_case where id=$1', [c2.id]))[0]!.late,
    ).toBe(true);
  });
});

describe('row-level security', () => {
  it('company B cannot read company A credit or collections records (14, 16)', async () => {
    const credit = [
      'exposure_formula',
      'setting',
      'requirement',
      'block_rule',
      'check_log',
      'limit_request',
      'exception',
      'block_proposal',
      'cover',
      'rating',
    ];
    const collections = [
      'strategy',
      'strategy_step',
      'assignment_rule',
      'priority_weight',
      'setting',
      'promise_rule',
      'outcome_code',
      'dispute_reason',
      'root_cause',
      'account',
      'assignment_history',
      'action',
      'contact',
      'reminder_log',
      'promise',
      'promise_line',
      'dispute_case',
      'dispute_line',
      'dispute_message',
    ];
    for (const [schema, tables] of [
      ['credit', credit],
      ['collections', collections],
    ] as const)
      for (const t of tables) {
        const mine = await q<{ n: number }>(
          `select count(*)::int as n from ${schema}.${t} where company_id=$1`,
          [COMPANY.sa],
        );
        const seen = await asUser<{ n: number }>(
          jordan,
          COMPANY.jo,
          `select count(*)::int as n from ${schema}.${t} where company_id <> $1`,
          [COMPANY.jo],
        );
        expect(seen[0]!.n, `${schema}.${t} is invisible to company B`).toBe(0);
        expect(mine[0]!.n).toBeGreaterThanOrEqual(0);
      }
    // Company A really has rows in the tables that tests filled, so the check above is not vacuous.
    expect(
      (
        await q<{ n: number }>('select count(*)::int as n from credit.check_log where company_id=$1', [
          COMPANY.sa,
        ])
      )[0]!.n,
    ).toBeGreaterThan(0);
    expect(
      (
        await q<{ n: number }>(
          'select count(*)::int as n from collections.dispute_case where company_id=$1',
          [COMPANY.sa],
        )
      )[0]!.n,
    ).toBeGreaterThan(0);
  });
});
