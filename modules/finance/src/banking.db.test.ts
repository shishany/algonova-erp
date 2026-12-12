import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  addForecastItem,
  cashForecast,
  completeReconciliation,
  createAccount,
  createBankAccount,
  createFormatMapping,
  depositCheque,
  importStatement,
  issueInvoice,
  matchLine,
  postFromLine,
  provisionFinance,
  receiveCheque,
  receiveFromLine,
  returnCheque,
  signOffReconciliation,
  suggestMatchesCommand,
  transferMoney,
  unmatchLine,
  type MatchSuggestion,
} from './index';

// Acceptance checks of cash-and-banks.md §10 (1–5, 8 in part, 9). Run after `pnpm db:reset`. Its own bank accounts and
// ledger accounts, so other test files' receipts do not appear in them.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

let admin: TestUser;
let accountant: TestUser;
let jordan: TestUser;
let customerId: string;
let customerName: string;
let bank: string;
let usd: string;
let bankLedger: string;
let today: string;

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
const day = async (offset: number) =>
  (await q<{ d: string }>('select (core.business_date() + $1::int)::text as d', [offset]))[0]!.d;
const invoice = (price: string) =>
  ok<{ id: string; number: string }>(issueInvoice, {
    customerId,
    issueDate: today,
    currency: 'SAR',
    lines: [{ description: 'Service', quantity: '1', unitPrice: price, taxCode: 'sa_vat_zero' }],
  });
const outstanding = async (id: string) =>
  Number(
    (
      await q<{ o: string }>('select outstanding::text as o from ar.invoice_open where invoice_id=$1', [id])
    )[0]!.o,
  );
const lines = () =>
  q<{ id: string; description: string; state: string }>(
    'select id, description, state from bank.statement_line where account_id=$1',
    [bank],
  );
const line = async (description: string) => (await lines()).find((l) => l.description === description)!;
const entriesOnBank = async () =>
  Number(
    (
      await q<{ n: string }>('select count(*)::text as n from ledger.line where account_id=$1', [bankLedger])
    )[0]!.n,
  );

async function bankAccount(currency: string) {
  const [g] = await q<{ id: string }>(
    "select id from ledger.group_account where company_id=$1 and code='1110'",
    [COMPANY.sa],
  );
  const code = `11T-${randomUUID().slice(0, 6)}`;
  const ledger = await ok<{ id: string }>(createAccount, {
    code,
    nameEn: `Test bank ${code}`,
    nameAr: `بنك اختبار ${code}`,
    type: 'asset',
    groupAccountId: g!.id,
    currencyRule: 'named',
    namedCurrency: currency,
    cashFlowCategory: 'cash',
  });
  const account = await ok<{ id: string }>(createBankAccount, {
    code,
    nameEn: code,
    nameAr: code,
    kind: 'bank',
    currency,
    ledgerAccountId: ledger.id,
    details: { bankName: 'Test bank', iban: 'SA00TEST' },
  });
  return { id: account.id, ledger: ledger.id };
}

beforeAll(async () => {
  await provisionFinance(adminPool(), COMPANY.sa);
  admin = await createUser({
    label: 'bank-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'bank-acc',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  jordan = await createUser({
    label: 'bank-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  today = await day(0);
  customerName = `Bank ${randomUUID().replaceAll(/[^a-f]/g, '')} buyer`;
  customerId = (
    await ok<{ id: string }>(createParty, {
      kind: 'organisation',
      nameEn: customerName,
      country: 'JO',
      roles: ['customer'],
    })
  ).id;
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    customerId,
  ]);
  ({ id: bank, ledger: bankLedger } = await bankAccount('SAR'));
  ({ id: usd } = await bankAccount('USD'));
  await ok(createFormatMapping, {
    name: `test-${bank}`,
    dateColumn: 'Date',
    dateFormat: 'ymd',
    amountColumn: 'Amount',
    textColumn: 'Details',
    referenceColumn: 'Ref',
    validFrom: '2026-01-01',
  });
});

describe('statements and matching', () => {
  let one: { id: string; number: string };
  let two: { id: string; number: string };
  let file: string;
  let closing: string;

  it('imports a file once however often it is loaded, and refuses one that does not add up', async () => {
    one = await invoice('300.00');
    two = await invoice('200.00');
    file = [
      'Date,Details,Ref,Amount',
      `${today},Transfer for ${one.number} and ${two.number},,500.00`,
      `${today},Monthly fee,,-12.00`,
      `${today},Interest,,3.00`,
    ].join('\n');
    closing = '491.00';
    const input = {
      accountId: bank,
      openingBalance: '0',
      closingBalance: closing,
      file: { mapping: `test-${bank}`, content: file },
    };
    await refused(importStatement, { ...input, closingBalance: '490.00' }, accountant);
    expect((await ok<{ added: number }>(importStatement, input, accountant)).added).toBe(3);
    expect(await ok(importStatement, input, accountant)).toMatchObject({ added: 0, duplicates: 3 });
    expect(await lines()).toHaveLength(3);
  });

  it('suggests with the reason, and records and splits a receipt over two invoices in one action', async () => {
    const { suggestions } = await ok<{ suggestions: MatchSuggestion[] }>(
      suggestMatchesCommand,
      { accountId: bank },
      accountant,
    );
    expect(suggestions).toHaveLength(1);
    const s = suggestions[0]!;
    expect(s.reason).toBe('invoice_number');
    expect(s.allocations!.map((a) => Number(a.amount)).sort()).toEqual([200, 300]);
    await ok(
      receiveFromLine,
      {
        lineId: s.lineId,
        customerId: s.customerId,
        allocations: s.allocations!.map((a) => ({ invoiceId: a.invoiceId, amount: a.amount })),
        reason: s.reason,
      },
      accountant,
    );
    expect([await outstanding(one.id), await outstanding(two.id)]).toEqual([0, 0]);
  });

  it('posts charges and interest from their lines, and reconciles to the statement', async () => {
    await refused(completeReconciliation, { accountId: bank, asOf: today, statementBalance: '490.00' });
    const fee = await line('Monthly fee');
    await refused(postFromLine, { lineId: fee.id, kind: 'interest' });
    await ok(postFromLine, { lineId: fee.id, kind: 'charge' }, accountant);
    // Unmatching an entry the match created reverses it; doing it again posts a new one.
    await ok(unmatchLine, { lineId: fee.id, reason: 'Try again' });
    await ok(postFromLine, { lineId: fee.id, kind: 'charge' });
    await ok(postFromLine, { lineId: (await line('Interest')).id, kind: 'interest' });
    const r = await ok<{ id: string; unmatchedStatement: string }>(
      completeReconciliation,
      { accountId: bank, asOf: today, statementBalance: closing },
      accountant,
    );
    await refused(signOffReconciliation, { reconciliationId: r.id }, accountant);
    await ok(signOffReconciliation, { reconciliationId: r.id });
  });

  it('matches money already in the books by its reference', async () => {
    const t = await ok<{ entryId: string }>(transferMoney, {
      fromAccountId: bank,
      toAccountId: usd,
      transferDate: today,
      amountFrom: '375.00',
      amountTo: '100.00',
      memo: 'FX-REF-77',
    });
    const perCurrency = await q<{ currency: string; net: string }>(
      `select currency::text, sum(case when debit > 0 then amount_tx else -amount_tx end)::text as net
         from ledger.line where entry_id=$1 group by currency order by currency`,
      [t.entryId],
    );
    expect(perCurrency.map((c) => Number(c.net))).toEqual([0, 0]);
    await ok(importStatement, {
      accountId: bank,
      openingBalance: closing,
      closingBalance: '116.00',
      lines: [{ date: today, amount: '-375.00', description: 'Exchange', reference: 'FX-REF-77' }],
    });
    const { suggestions } = await ok<{ suggestions: MatchSuggestion[] }>(suggestMatchesCommand, {
      accountId: bank,
    });
    expect(suggestions.map((s) => s.reason)).toEqual(['reference']);
    await ok(matchLine, {
      lineId: suggestions[0]!.lineId,
      ledgerLineIds: [suggestions[0]!.ledgerLineId],
      reason: 'reference',
    });
    // The signed reconciliation stays as it is; the next one is at a later date.
    await refused(completeReconciliation, { accountId: bank, asOf: today, statementBalance: '116.00' });
    await ok(completeReconciliation, { accountId: bank, asOf: await day(1), statementBalance: '116.00' });
  });

  it('needs the approval right for a transfer above the dated threshold', async () => {
    const input = {
      fromAccountId: bank,
      toAccountId: usd,
      transferDate: today,
      amountFrom: '60000.00',
      amountTo: '16000.00',
    };
    expect(await refused(transferMoney, input, accountant)).toContain('approve');
  });
});

describe('cheques and forecast', () => {
  let inv: { id: string };
  let chequeId: string;

  it('keeps a post-dated cheque off the ledger and shows it in the forecast on its date', async () => {
    inv = await invoice('900.00');
    const before = await entriesOnBank();
    const later = await day(20);
    chequeId = (
      await ok<{ id: string }>(receiveCheque, {
        customerId,
        number: '000123',
        draweeBank: 'Other bank',
        chequeDate: later,
        receivedOn: today,
        amount: '900.00',
        currency: 'SAR',
        invoiceIds: [inv.id],
      })
    ).id;
    await refused(depositCheque, { chequeId, accountId: bank, depositedOn: today });
    expect(await entriesOnBank()).toBe(before);
    await ok(addForecastItem, { dueOn: await day(2), amount: '-50.00', currency: 'SAR', reason: 'Rent' });
    const forecast = await withActor(pool(), actorFor(admin), COMPANY.sa, async (client) =>
      cashForecast({ client, companyId: COMPANY.sa } as Parameters<typeof cashForecast>[0]),
    );
    const mine = forecast.items.filter((i) => i.documentId === chequeId || i.documentId === inv.id);
    expect(mine.map((i) => [i.source, i.week, Number(i.amount)])).toEqual([['cheque', 3, 900]]);
    const sar = forecast.weeks.filter((w) => w.currency === 'SAR');
    expect(sar).toHaveLength(13);
    expect(Number(sar[0]!.moneyOut)).toBeGreaterThanOrEqual(50);
  });

  it('pays the invoice at deposit, and a returned cheque reopens it and posts the charge', async () => {
    const on = await day(20);
    await ok(depositCheque, { chequeId, accountId: bank, depositedOn: on });
    expect(await outstanding(inv.id)).toBe(0);
    const before = await entriesOnBank();
    await ok(returnCheque, { chequeId, returnedOn: on, reason: 'No funds', bankCharge: '25.00' });
    expect(await outstanding(inv.id)).toBe(900);
    expect(await entriesOnBank()).toBe(before + 2); // the reversal and the charge
  });

  it('keeps one company’s cash records invisible to another', async () => {
    for (const table of [
      'account',
      'account_detail',
      'format_mapping',
      'statement',
      'statement_line',
      'line_match',
      'reconciliation',
      'transfer',
      'cheque',
      'forecast_item',
      'setting',
    ]) {
      const own = await q<{ n: string }>(
        `select count(*)::text as n from bank.${table} where company_id=$1`,
        [COMPANY.sa],
      );
      expect(Number(own[0]!.n), table).toBeGreaterThan(0);
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) =>
          (
            await c.query<{ n: string }>(
              `select count(*)::text as n from bank.${table} where company_id=$1`,
              [COMPANY.sa],
            )
          ).rows,
      );
      expect(seen[0]!.n, table).toBe('0');
    }
    const hidden = await withActor(
      pool(),
      actorFor(accountant),
      COMPANY.sa,
      async (c) => (await c.query<{ n: string }>('select count(*)::text as n from bank.account_detail')).rows,
    );
    expect(hidden[0]!.n).toBe('0');
  });
});
