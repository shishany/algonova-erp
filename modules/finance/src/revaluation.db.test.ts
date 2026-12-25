import { enterRate } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  createAccount,
  createBankAccount,
  postManualJournal,
  provisionFinance,
  reverseRevaluation,
  runRevaluation,
  setPeriodState,
} from './index';

// Phase 05 part 18: multi-currency revaluation against the real migrated database (general-ledger.md §10 check 7).
// Each test works on its own bank account and currency filter, so the shared company's other balances do not matter.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let accountant: TestUser;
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
const account = async (code: string) =>
  (
    await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [
      COMPANY.sa,
      code,
    ])
  )[0]!.id;

/** A bank ledger account fixed to one foreign currency, linked to a bank account so the run picks it up. */
async function bankIn(currency: string) {
  const [g] = await q<{ id: string }>(
    "select id from ledger.group_account where company_id=$1 and code='1110'",
    [COMPANY.sa],
  );
  const code = `11R-${randomUUID().slice(0, 6)}`;
  const ledger = await ok<{ id: string }>(createAccount, admin, {
    code,
    nameEn: `Revaluation bank ${code}`,
    nameAr: `بنك إعادة التقييم ${code}`,
    type: 'asset',
    groupAccountId: g!.id,
    currencyRule: 'named',
    namedCurrency: currency,
    cashFlowCategory: 'cash',
  });
  await ok(createBankAccount, admin, {
    code,
    nameEn: code,
    nameAr: code,
    kind: 'bank',
    currency,
    ledgerAccountId: ledger.id,
    details: { bankName: 'Test bank', iban: 'SA00TEST' },
  });
  return ledger.id;
}

/** Funds the account: a foreign deposit booked at the given rate against capital. */
async function deposit(ledger: string, currency: string, on: string, tx: string, rate: string) {
  const base = (Number(tx) * Number(rate)).toFixed(2);
  const capital = await account('3100');
  await ok(postManualJournal, admin, {
    entryDate: on,
    reason: 'opening foreign deposit',
    lines: [
      { accountId: ledger, debit: base, currency, amountTx: tx, rateToBase: rate },
      { accountId: capital, credit: base, currency, amountTx: tx, rateToBase: rate },
    ],
  });
}
const clearRun = (asOf: string) =>
  q('update ledger.revaluation_run set active=false where company_id=$1 and as_of=$2', [COMPANY.sa, asOf]);
const baseBalance = async (ledger: string) =>
  (
    await q<{ b: string }>(
      'select coalesce(sum(debit-credit),0)::text as b from ledger.line where company_id=$1 and account_id=$2',
      [COMPANY.sa, ledger],
    )
  )[0]!.b;

beforeAll(async () => {
  admin = await createUser({
    label: 'p5r-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'p5r-accountant',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  jordan = await createUser({
    label: 'p5r-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  for (const c of [COMPANY.sa, COMPANY.jo]) await provisionFinance(adminPool(), c);
});

describe('currency revaluation', () => {
  it('revalues a foreign balance at the month-end rate and reverses it the next day (check 7)', async () => {
    const asOf = '2027-03-31';
    await clearRun(asOf);
    const bank = await bankIn('BHD');
    await deposit(bank, 'BHD', '2027-03-10', '1000', '10.0000');
    await ok(enterRate, admin, {
      from: 'BHD',
      to: 'SAR',
      rateDate: asOf,
      rate: '10.4000',
      rateType: 'daily',
      reason: 'test',
    });
    await ok(enterRate, admin, {
      from: 'BHD',
      to: 'SAR',
      rateDate: asOf,
      rate: '10.5000',
      rateType: 'month_end',
      reason: 'test',
    });
    const r = await ok<{ id: string; pendingReversals: number }>(runRevaluation, admin, {
      asOf,
      currencies: ['BHD'],
    });
    expect(r.pendingReversals).toBe(0);
    const [l] = await q<{
      balance_tx: string;
      carried_base: string;
      rate: string;
      rate_kind: string;
      revalued_base: string;
      difference: string;
    }>(
      'select balance_tx::text, carried_base::text, rate::text, rate_kind, revalued_base::text, difference::text from ledger.revaluation_line where company_id=$1 and run_id=$2 and account_id=$3',
      [COMPANY.sa, r.id, bank],
    );
    // The month-end rate is preferred to the daily one.
    expect(Number(l!.rate)).toBe(10.5);
    expect(Number(l!.balance_tx)).toBe(1000);
    expect(Number(l!.carried_base)).toBe(10000);
    expect(Number(l!.revalued_base)).toBe(10500);
    expect(Number(l!.difference)).toBe(500);
    // The bank account was debited on the as-of date and the entry mirrored on the next day.
    const unrealised = await q<{ entry_date: string; debit: string; credit: string }>(
      `select e.entry_date::text, l.debit::text, l.credit::text from ledger.line l join ledger.entry e on e.id=l.entry_id
        where l.company_id=$1 and l.account_id=$2 and e.source_id=$3 order by e.entry_date`,
      [COMPANY.sa, bank, r.id],
    );
    expect(unrealised.map((u) => u.entry_date)).toEqual([asOf, '2027-04-01']);
    expect(Number(unrealised[0]!.debit)).toBe(500);
    expect(Number(unrealised[1]!.credit)).toBe(500);
    // The other side of the entry is the unrealised difference account.
    const other = await q<{ n: string }>(
      `select count(*)::text as n from ledger.line l join ledger.entry e on e.id=l.entry_id
        where l.company_id=$1 and l.account_id=$2 and e.source_id=$3`,
      [COMPANY.sa, await account('4920'), r.id],
    );
    expect(Number(other[0]!.n)).toBeGreaterThanOrEqual(2);
    // After the reversal the account is back at its document value.
    expect(Number(await baseBalance(bank))).toBe(10000);
    const [run] = await q<{ state: string }>('select state from ledger.revaluation_run where id=$1', [r.id]);
    expect(run!.state).toBe('reversed');
    // A second run for the same date is refused.
    expect((await fail(runRevaluation, admin, { asOf, currencies: ['BHD'] })).message).toContain(
      'already revalued',
    );
  });

  it('books a loss when the rate falls and keeps the entry while the next period is closed', async () => {
    const asOf = '2027-08-31';
    await clearRun(asOf);
    const bank = await bankIn('BHD');
    await deposit(bank, 'BHD', '2027-08-05', '200', '10.0000');
    await ok(enterRate, admin, {
      from: 'BHD',
      to: 'SAR',
      rateDate: asOf,
      rate: '9.5000',
      rateType: 'month_end',
      reason: 'test',
    });
    const [sept] = await q<{ id: string }>(
      "select id from ledger.period where company_id=$1 and starts_on='2027-09-01'",
      [COMPANY.sa],
    );
    await ok(setPeriodState, admin, {
      periodId: sept!.id,
      group: 'banks',
      state: 'closed',
      reason: 'revaluation test',
    });
    try {
      const r = await ok<{ id: string; pendingReversals: number }>(runRevaluation, admin, {
        asOf,
        currencies: ['BHD'],
      });
      expect(r.pendingReversals).toBeGreaterThan(0);
      // 200 x 9.5 = 1900 against 2000 carried: a loss of 100 shown on the account until reversed.
      expect(Number(await baseBalance(bank))).toBe(1900);
      const [run] = await q<{ state: string }>('select state from ledger.revaluation_run where id=$1', [
        r.id,
      ]);
      expect(run!.state).toBe('posted');
      // Reversing while the period is still closed is refused; once reopened it posts.
      expect((await fail(reverseRevaluation, admin, { runId: r.id })).message).toContain('closed');
      await ok(setPeriodState, admin, {
        periodId: sept!.id,
        group: 'banks',
        state: 'open',
        reason: 'revaluation test',
      });
      await ok(reverseRevaluation, admin, { runId: r.id });
      expect(Number(await baseBalance(bank))).toBe(2000);
    } finally {
      await ok(setPeriodState, admin, {
        periodId: sept!.id,
        group: 'banks',
        state: 'open',
        reason: 'revaluation test',
      });
    }
  });

  it('refuses a run when a currency has no dated rate, naming the currency and date', async () => {
    const asOf = '2027-05-31';
    await clearRun(asOf);
    const bank = await bankIn('QAR');
    await deposit(bank, 'QAR', '2027-05-12', '100', '1.0000');
    const r = await fail(runRevaluation, admin, { asOf, currencies: ['QAR'] });
    expect(r.message).toContain('QAR');
    expect(r.message).toContain(asOf);
  });

  it('needs its own right, and another company never sees the run', async () => {
    expect((await fail(runRevaluation, accountant, { asOf: '2027-06-30' })).code).toBe('forbidden');
    const seen = await withActor(
      pool(),
      actorFor(jordan),
      COMPANY.jo,
      async (c) => (await c.query('select id from ledger.revaluation_run')).rows.length,
    );
    expect(seen).toBe(0);
    const own = await withActor(
      pool(),
      actorFor(admin),
      COMPANY.sa,
      async (c) => (await c.query('select id from ledger.revaluation_run')).rows.length,
    );
    expect(own).toBeGreaterThan(0);
  });
});
