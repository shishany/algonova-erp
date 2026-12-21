import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows, today } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';
import {
  baseCurrency,
  baseOf,
  calc,
  decimalsOf,
  documentRate,
  iso,
  money,
  postEntry,
  resolve,
  reverseEntry,
  uuid,
  type PostLine,
} from './posting';
import { allocate, receiveMoney, undoReceipt } from './receipts';
import { csvStatementLines, type FormatMapping } from './statement-file';

// Cash and banks (cash-and-banks.md): accounts, statement import, matching with a stated reason, reconciliation,
// transfers, received cheques and the cash forecast. Money reaches the ledger only through the posting service.

const signed = z.string().regex(/^-?\d+(\.\d{1,4})?$/);
const currency = z.string().length(3);

export interface BankAccount extends Record<string, unknown> {
  id: string;
  currency: string;
  ledger_account_id: string;
}

export const bankAccount = async (ctx: CommandContext, id: string) => {
  const a = await one<BankAccount & { state: string }>(
    ctx,
    'select id, currency::text, ledger_account_id, state from bank.account where company_id=$1 and id=$2',
    [ctx.companyId, id],
  );
  if (a.state !== 'active') throw new CommandError('validation', 'The account is closed');
  return a;
};

const setting = async (ctx: CommandContext, key: string, on: string) =>
  (
    await one<{ v: string | null }>(ctx, 'select bank.setting_on($1,$2,$3::date)::text as v', [
      ctx.companyId,
      key,
      on,
    ])
  ).v;

/** A ledger line as the bank sees it, in the account's currency: money in is positive. */
const SIGNED = 'case when l.debit > 0 then l.amount_tx else -l.amount_tx end';

// ===============================================================================================================
// Accounts and statement formats
export const createBankAccount = defineCommand({
  name: 'bank.account.create',
  permission: 'bank.account.create',
  schema: z.object({
    code: z.string().min(1),
    nameEn: z.string().min(1),
    nameAr: z.string().min(1),
    kind: z.enum(['bank', 'cash']),
    currency,
    ledgerAccountId: uuid,
    custodianPartyId: uuid.optional(),
    cashLimit: money.optional(),
    details: z
      .object({
        bankName: z.string().min(1),
        branch: z.string().optional(),
        iban: z.string().optional(),
        accountNumber: z.string().optional(),
      })
      .optional(),
  }),
  async handler(ctx, i) {
    const l = await one<{ currency_rule: string; named_currency: string | null; type: string }>(
      ctx,
      'select currency_rule, named_currency::text, type from ledger.account where company_id=$1 and id=$2',
      [ctx.companyId, i.ledgerAccountId],
    );
    const fits =
      (l.currency_rule === 'named' && l.named_currency === i.currency) ||
      (l.currency_rule === 'base_only' && i.currency === (await baseCurrency(ctx)));
    if (l.type !== 'asset' || !fits)
      throw new CommandError(
        'validation',
        `A bank account needs its own asset ledger account that takes ${i.currency} only`,
      );
    const a = await one<{ id: string }>(
      ctx,
      `insert into bank.account (company_id, code, name_en, name_ar, kind, currency, ledger_account_id, custodian_party_id, cash_limit)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning id`,
      [
        ctx.companyId,
        i.code,
        i.nameEn,
        i.nameAr,
        i.kind,
        i.currency,
        i.ledgerAccountId,
        i.custodianPartyId ?? null,
        i.cashLimit ?? null,
      ],
    );
    if (i.details)
      await rows(
        ctx,
        'insert into bank.account_detail (company_id, account_id, bank_name, branch, iban, account_number) values ($1,$2,$3,$4,$5,$6)',
        [
          ctx.companyId,
          a.id,
          i.details.bankName,
          i.details.branch ?? null,
          i.details.iban ?? null,
          i.details.accountNumber ?? null,
        ],
      );
    return { id: a.id };
  },
});

export const createFormatMapping = defineCommand({
  name: 'bank.format_mapping.create',
  permission: 'bank.format_mapping.create',
  schema: z.object({
    name: z.string().min(1),
    delimiter: z.string().length(1).default(','),
    dateColumn: z.string().min(1),
    dateFormat: z.enum(['ymd', 'dmy', 'mdy']),
    amountColumn: z.string().optional(),
    debitColumn: z.string().optional(),
    creditColumn: z.string().optional(),
    textColumn: z.string().min(1),
    referenceColumn: z.string().optional(),
    validFrom: iso,
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      `insert into bank.format_mapping (company_id, name, delimiter, date_column, date_format, amount_column, debit_column, credit_column, text_column, reference_column, valid_from)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) returning id`,
      [
        ctx.companyId,
        i.name,
        i.delimiter,
        i.dateColumn,
        i.dateFormat,
        i.amountColumn ?? null,
        i.debitColumn ?? null,
        i.creditColumn ?? null,
        i.textColumn,
        i.referenceColumn ?? null,
        i.validFrom,
      ],
    );
    return { id: r.id };
  },
});

// ===============================================================================================================
// Statement import
const statementLine = z.object({
  date: iso,
  amount: signed,
  description: z.string().default(''),
  reference: z.string().optional(),
});

export const importStatement = defineCommand({
  name: 'bank.statement.import',
  permission: 'bank.statement.create',
  schema: z.object({
    accountId: uuid,
    openingBalance: signed,
    closingBalance: signed,
    /** Either parsed lines, or a CSV file with the name of its format mapping. */
    lines: z.array(statementLine).optional(),
    file: z.object({ mapping: z.string(), content: z.string() }).optional(),
  }),
  async handler(ctx, i) {
    const account = await bankAccount(ctx, i.accountId);
    let lines = i.lines ?? [];
    if (i.file) {
      const m = await one<FormatMapping & Record<string, unknown>>(
        ctx,
        `select delimiter, date_column, date_format, amount_column, debit_column, credit_column, text_column, reference_column
           from bank.format_mapping where company_id=$1 and name=$2 and active
            and valid_from <= core.business_date() and (valid_to is null or valid_to >= core.business_date())
          order by valid_from desc limit 1`,
        [ctx.companyId, i.file.mapping],
      );
      try {
        lines = csvStatementLines(i.file.content, m);
      } catch (e) {
        throw new CommandError('validation', (e as Error).message);
      }
    }
    if (lines.length === 0) throw new CommandError('validation', 'The statement has no lines');
    const balances = await calc(
      ctx,
      '$1::numeric + (select coalesce(sum(x::numeric), 0) from unnest($2::text[]) x) = $3::numeric',
      [i.openingBalance, lines.map((l) => l.amount), i.closingBalance],
    );
    if (balances !== 'true')
      throw new CommandError(
        'validation',
        'Opening balance plus the lines does not give the closing balance',
      );
    // The line key makes a second import of the same file add nothing. Identical lines in one file are counted.
    const seen = new Map<string, number>();
    const keyed = lines.map((l) => {
      const base = [l.date, Number(l.amount).toFixed(4), l.reference ?? '', l.description].join('|');
      const n = (seen.get(base) ?? 0) + 1;
      seen.set(base, n);
      return { ...l, key: `${base}|${n}` };
    });
    const known = await rows<{ line_key: string }>(
      ctx,
      'select line_key from bank.statement_line where company_id=$1 and account_id=$2 and line_key = any($3::text[])',
      [ctx.companyId, account.id, keyed.map((l) => l.key)],
    );
    const old = new Set(known.map((k) => k.line_key));
    const fresh = keyed.filter((l) => !old.has(l.key));
    if (fresh.length === 0) return { statementId: null, added: 0, duplicates: keyed.length };
    const dates = lines.map((l) => l.date).sort();
    const s = await one<{ id: string }>(
      ctx,
      `insert into bank.statement (company_id, account_id, starts_on, ends_on, opening_balance, closing_balance)
       values ($1,$2,$3,$4,$5,$6) returning id`,
      [ctx.companyId, account.id, dates[0], dates.at(-1), i.openingBalance, i.closingBalance],
    );
    for (const l of fresh)
      await rows(
        ctx,
        `insert into bank.statement_line (company_id, statement_id, account_id, line_date, amount, description, reference, line_key)
         values ($1,$2,$3,$4,$5,$6,$7,$8)`,
        [ctx.companyId, s.id, account.id, l.date, l.amount, l.description, l.reference ?? null, l.key],
      );
    await ctx.emit('bank.statement.imported', { statementId: s.id, lines: fresh.length });
    return { statementId: s.id, added: fresh.length, duplicates: keyed.length - fresh.length };
  },
});

// ===============================================================================================================
// Matching
export type MatchReason = 'reference' | 'amount_customer' | 'invoice_number' | 'amount_date';
export interface MatchSuggestion {
  lineId: string;
  /** Why it is proposed; screens word it in both languages. */
  reason: MatchReason;
  /** Link to money already in the ledger, or record a receipt for these invoices. */
  ledgerLineId?: string;
  customerId?: string;
  allocations?: Array<{ invoiceId: string; number: string; amount: string }>;
}

interface Line extends Record<string, unknown> {
  id: string;
  line_date: string;
  amount: string;
  description: string;
  reference: string | null;
  state: string;
  account_id: string;
}

const lineOf = (ctx: CommandContext, id: string) =>
  one<Line>(
    ctx,
    `select id, line_date::text, amount::text, description, reference, state, account_id
       from bank.statement_line where company_id=$1 and id=$2`,
    [ctx.companyId, id],
  );

/** One suggestion at most per unmatched line, from the rules in the order of §3.3; nothing is posted. */
export async function suggestMatches(ctx: CommandContext, accountId: string): Promise<MatchSuggestion[]> {
  const account = await bankAccount(ctx, accountId);
  const lines = await rows<Line>(
    ctx,
    `select id, line_date::text, amount::text, description, reference, state, account_id from bank.statement_line
      where company_id=$1 and account_id=$2 and state='unmatched' and active order by line_date, created_at, id`,
    [ctx.companyId, accountId],
  );
  const open = await rows<{
    id: string;
    number: string;
    amount: string;
    reference: string;
    entry_date: string;
  }>(
    ctx,
    `select l.id, e.number, (${SIGNED})::text as amount, concat_ws(' ', e.memo, l.description) as reference, e.entry_date::text
       from ledger.line l join ledger.entry e on e.company_id=l.company_id and e.id=l.entry_id
      where l.company_id=$1 and l.account_id=$2 and l.currency=$3 and e.status='posted' and e.source_type <> 'ledger.reversal'
        and not exists (select 1 from bank.line_match m where m.company_id=l.company_id and m.ledger_line_id=l.id and m.active)
      order by e.entry_date, e.number`,
    [ctx.companyId, account.ledger_account_id, account.currency],
  );
  const invoices = await rows<{
    id: string;
    number: string;
    customer_id: string;
    outstanding: string;
    name_en: string | null;
    name_ar: string | null;
  }>(
    ctx,
    `select o.invoice_id as id, o.number, o.customer_id, o.outstanding::text, p.name_en, p.name_ar
       from ar.invoice_open o join masterdata.party p on p.company_id=o.company_id and p.id=o.customer_id
      where o.company_id=$1 and o.currency=$2 and o.outstanding > 0 order by o.due_date, o.number`,
    [ctx.companyId, account.currency],
  );
  const window = Number((await setting(ctx, 'match_window_days', await today(ctx))) ?? 0);
  const days = (a: string, b: string) => Math.abs(Date.parse(a) - Date.parse(b)) / 86_400_000;
  const same = (a: string, b: string) => Number(a) === Number(b);
  const usedEntries = new Set<string>();
  const usedInvoices = new Set<string>();
  const out: MatchSuggestion[] = [];
  for (const line of lines) {
    const text = `${line.description} ${line.reference ?? ''}`.toLowerCase();
    const free = open.filter((c) => !usedEntries.has(c.id) && same(c.amount, line.amount));
    const due = invoices.filter((v) => !usedInvoices.has(v.id));
    const byReference = line.reference
      ? free.find((c) => c.reference.toLowerCase().includes(line.reference!.toLowerCase()))
      : undefined;
    if (byReference) {
      usedEntries.add(byReference.id);
      out.push({ lineId: line.id, reason: 'reference', ledgerLineId: byReference.id });
      continue;
    }
    if (Number(line.amount) > 0) {
      const byCustomer = due.find(
        (v) =>
          same(v.outstanding, line.amount) &&
          [v.name_en, v.name_ar].some((n) => n && text.includes(n.toLowerCase())),
      );
      const named = byCustomer ? [byCustomer] : due.filter((v) => text.includes(v.number.toLowerCase()));
      const customerId = named[0]?.customer_id;
      if (customerId) {
        let left = line.amount;
        const allocations: NonNullable<MatchSuggestion['allocations']> = [];
        for (const v of named.filter((n) => n.customer_id === customerId)) {
          if (Number(left) <= 0) break;
          const amount = await calc(ctx, 'least($1::numeric, $2::numeric)', [left, v.outstanding]);
          allocations.push({ invoiceId: v.id, number: v.number, amount });
          usedInvoices.add(v.id);
          left = await calc(ctx, '$1::numeric - $2::numeric', [left, amount]);
        }
        out.push({
          lineId: line.id,
          reason: byCustomer ? 'amount_customer' : 'invoice_number',
          customerId,
          allocations,
        });
        continue;
      }
    }
    const byDate = free
      .filter((c) => days(c.entry_date, line.line_date) <= window)
      .sort((a, b) => days(a.entry_date, line.line_date) - days(b.entry_date, line.line_date))[0];
    if (byDate) {
      usedEntries.add(byDate.id);
      out.push({ lineId: line.id, reason: 'amount_date', ledgerLineId: byDate.id });
    }
  }
  return out;
}

export const suggestMatchesCommand = defineCommand({
  name: 'bank.statement.suggest_matches',
  permission: 'bank.statement_line.view',
  schema: z.object({ accountId: uuid }),
  handler: async (ctx, i) => ({ suggestions: await suggestMatches(ctx, i.accountId) }),
});

const unmatched = async (ctx: CommandContext, lineId: string) => {
  const line = await lineOf(ctx, lineId);
  if (line.state !== 'unmatched') throw new CommandError('validation', 'The line is already matched');
  return line;
};

/** Ties a statement line to ledger lines of its account that add up to it exactly (§5 rule 2). */
async function matchTo(ctx: CommandContext, line: Line, ledgerLineIds: string[], reason: string) {
  const account = await bankAccount(ctx, line.account_id);
  const found = await one<{ n: number; total: string }>(
    ctx,
    `select count(*)::int as n, coalesce(sum(${SIGNED}), 0)::text as total from ledger.line l
      where l.company_id=$1 and l.account_id=$2 and l.currency=$3 and l.id = any($4::uuid[])`,
    [ctx.companyId, account.ledger_account_id, account.currency, ledgerLineIds],
  );
  if (found.n !== new Set(ledgerLineIds).size)
    throw new CommandError('validation', 'A chosen entry line is not on this bank account');
  if ((await calc(ctx, '$1::numeric = $2::numeric', [found.total, line.amount])) !== 'true')
    throw new CommandError(
      'validation',
      `The entries add up to ${found.total}, the statement line is ${line.amount}`,
    );
  for (const id of ledgerLineIds)
    await rows(
      ctx,
      'insert into bank.line_match (company_id, statement_line_id, ledger_line_id, reason) values ($1,$2,$3,$4)',
      [ctx.companyId, line.id, id, reason],
    ).catch((e) => {
      if ((e as { code?: string }).code === '23505')
        throw new CommandError('validation', 'An entry line is already matched to another statement line');
      throw e;
    });
  const v = await one<{ version: number }>(
    ctx,
    'select version from bank.statement_line where company_id=$1 and id=$2',
    [ctx.companyId, line.id],
  );
  await ctx.updateWithVersion('bank.statement_line', line.id, v.version, { state: 'matched' });
  await ctx.emit('bank.line.matched', { statementLineId: line.id, reason });
}

/** The ledger line an entry put on the bank account. */
const bankSide = async (ctx: CommandContext, entryId: string, ledgerAccountId: string) =>
  (
    await one<{ id: string }>(
      ctx,
      'select id from ledger.line where company_id=$1 and entry_id=$2 and account_id=$3 limit 1',
      [ctx.companyId, entryId, ledgerAccountId],
    )
  ).id;

export const matchLine = defineCommand({
  name: 'bank.line.match',
  permission: 'bank.line_match.create',
  schema: z.object({
    lineId: uuid,
    ledgerLineIds: z.array(uuid).min(1),
    reason: z.enum(['reference', 'amount_date', 'manual']).default('manual'),
  }),
  async handler(ctx, i) {
    await matchTo(ctx, await unmatched(ctx, i.lineId), i.ledgerLineIds, i.reason);
    return { matched: true };
  },
});

/** Money from a customer seen on the statement: records the receipt, allocates it (to one or several invoices) and
 * matches the line, in one action. The receivables rights apply as well. */
export const receiveFromLine = defineCommand({
  name: 'bank.line.receive',
  permission: 'bank.line_match.create',
  schema: z.object({
    lineId: uuid,
    customerId: uuid,
    allocations: z.array(z.object({ invoiceId: uuid, amount: money })).default([]),
    reason: z.enum(['invoice_number', 'amount_customer', 'manual']).default('manual'),
  }),
  async handler(ctx, i) {
    const line = await unmatched(ctx, i.lineId);
    if (Number(line.amount) <= 0) throw new CommandError('validation', 'Only money in can be a receipt');
    const account = await bankAccount(ctx, line.account_id);
    const receipt = await receiveMoney(ctx, {
      customerId: i.customerId,
      receiptDate: line.line_date,
      amount: line.amount,
      currency: account.currency,
      method: 'bank_transfer',
      cashAccountId: account.ledger_account_id,
      reference: line.reference ?? undefined,
    });
    if (i.allocations.length)
      await allocate(ctx, {
        receiptId: receipt.id,
        allocatedOn: line.line_date,
        allocations: i.allocations,
      });
    await matchTo(ctx, line, [await bankSide(ctx, receipt.entryId, account.ledger_account_id)], i.reason);
    return { receiptId: receipt.id, number: receipt.number };
  },
});

/** A bank charge or interest that exists only on the statement: posts it and matches the line. */
export const postFromLine = defineCommand({
  name: 'bank.line.post',
  permission: 'bank.line_match.create',
  schema: z.object({ lineId: uuid, kind: z.enum(['charge', 'interest']) }),
  async handler(ctx, i) {
    const line = await unmatched(ctx, i.lineId);
    const out = Number(line.amount) < 0;
    if (out !== (i.kind === 'charge'))
      throw new CommandError('validation', 'A charge is money out, interest is money in');
    const account = await bankAccount(ctx, line.account_id);
    const earlier = await one<{ n: number }>(
      ctx,
      "select count(*)::int as n from ledger.entry where company_id=$1 and source_type='bank.line' and source_id=$2",
      [ctx.companyId, line.id],
    );
    const entryId = await postBankAndOther(ctx, {
      account,
      on: line.line_date,
      amount: await calc(ctx, 'abs($1::numeric)', [line.amount]),
      moneyIn: !out,
      role: i.kind === 'charge' ? 'charges' : 'interest',
      sourceType: 'bank.line',
      sourceId: line.id,
      sourceVersion: earlier.n + 1,
      memo: line.description || i.kind,
    });
    await matchTo(ctx, line, [await bankSide(ctx, entryId, account.ledger_account_id)], 'created');
    return { entryId };
  },
});

/** An entry between the bank account and the account a posting rule names, in the bank account's currency. */
export async function postBankAndOther(
  ctx: CommandContext,
  p: {
    account: BankAccount;
    on: string;
    amount: string;
    moneyIn: boolean;
    role: 'charges' | 'interest';
    sourceType: string;
    sourceId: string;
    sourceVersion?: number;
    memo: string;
  },
): Promise<string> {
  const fx = await documentRate(ctx, p.account.currency, p.on);
  const baseAmount = await baseOf(ctx, p.amount, fx.rate, await decimalsOf(ctx, fx.base));
  const common = {
    currency: p.account.currency,
    amountTx: p.amount,
    rateToBase: fx.rate,
    rateDate: fx.date,
    rateSource: fx.source,
  };
  const other = await resolve(ctx, 'bank.line', p.role, p.on);
  return postEntry(ctx, {
    journalType: 'bank',
    entryDate: p.on,
    group: 'banks',
    sourceType: p.sourceType,
    sourceId: p.sourceId,
    sourceVersion: p.sourceVersion,
    memo: p.memo,
    lines: [
      { accountId: p.moneyIn ? p.account.ledger_account_id : other, debit: baseAmount, ...common },
      { accountId: p.moneyIn ? other : p.account.ledger_account_id, credit: baseAmount, ...common },
    ],
  });
}

/** Takes a match apart. An entry the match itself created is reversed; a receipt stays and is reversed on its own. */
export const unmatchLine = defineCommand({
  name: 'bank.line.unmatch',
  permission: 'bank.line_match.deactivate',
  schema: z.object({ lineId: uuid, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const matches = await rows<{ id: string; version: number; reason: string; entry_id: string }>(
      ctx,
      `select m.id, m.version, m.reason, l.entry_id from bank.line_match m
         join ledger.line l on l.company_id=m.company_id and l.id=m.ledger_line_id
        where m.company_id=$1 and m.statement_line_id=$2 and m.active`,
      [ctx.companyId, i.lineId],
    );
    if (!matches.length) throw new CommandError('validation', 'The line is not matched');
    for (const m of matches) {
      await ctx.updateWithVersion('bank.line_match', m.id, m.version, { active: false });
      if (m.reason === 'created') await reverseEntry(ctx, m.entry_id, i.reason);
    }
    const v = await one<{ version: number }>(
      ctx,
      'select version from bank.statement_line where company_id=$1 and id=$2',
      [ctx.companyId, i.lineId],
    );
    await ctx.updateWithVersion('bank.statement_line', i.lineId, v.version, { state: 'unmatched' });
    return { unmatched: true };
  },
});

// ===============================================================================================================
// Reconciliation (§3.3 step 5): statement balance = ledger balance - entries not on the statement + statement lines not
// in the ledger, all at the same date.
export const completeReconciliation = defineCommand({
  name: 'bank.reconciliation.complete',
  permission: 'bank.reconciliation.create',
  schema: z.object({
    accountId: uuid,
    asOf: iso,
    statementBalance: signed,
    explanation: z.string().optional(),
  }),
  async handler(ctx, i) {
    const account = await bankAccount(ctx, i.accountId);
    const f = await one<{ ledger: string; open_ledger: string; open_statement: string; difference: string }>(
      ctx,
      `with entries as (
         select (${SIGNED}) as amount, exists (
             select 1 from bank.line_match m join bank.statement_line s on s.company_id=m.company_id and s.id=m.statement_line_id
              where m.company_id=l.company_id and m.ledger_line_id=l.id and m.active and s.line_date <= $4::date) as cleared
           from ledger.line l join ledger.entry e on e.company_id=l.company_id and e.id=l.entry_id
          where l.company_id=$1 and l.account_id=$2 and l.currency=$3 and e.entry_date <= $4::date),
       statement as (
         select s.amount from bank.statement_line s
          where s.company_id=$1 and s.account_id=$5 and s.line_date <= $4::date and s.active and not exists (
             select 1 from bank.line_match m join ledger.line l on l.company_id=m.company_id and l.id=m.ledger_line_id
               join ledger.entry e on e.company_id=l.company_id and e.id=l.entry_id
              where m.company_id=s.company_id and m.statement_line_id=s.id and m.active and e.entry_date <= $4::date)),
       t as (
         select coalesce((select sum(amount) from entries), 0) as ledger,
                coalesce((select sum(amount) from entries where not cleared), 0) as open_ledger,
                coalesce((select sum(amount) from statement), 0) as open_statement)
       select ledger::text, open_ledger::text, open_statement::text,
              ($6::numeric - (ledger - open_ledger + open_statement))::text as difference from t`,
      [ctx.companyId, account.ledger_account_id, account.currency, i.asOf, account.id, i.statementBalance],
    );
    if (Number(f.difference) !== 0)
      throw new CommandError(
        'validation',
        `The statement and the books differ by ${f.difference} ${account.currency}`,
      );
    const old = await rows<{ id: string; version: number; signed_off_at: string | null }>(
      ctx,
      'select id, version, signed_off_at from bank.reconciliation where company_id=$1 and account_id=$2 and as_of=$3 and active',
      [ctx.companyId, account.id, i.asOf],
    );
    if (old[0]?.signed_off_at) throw new CommandError('validation', 'This reconciliation is signed off');
    if (old[0])
      await ctx.updateWithVersion('bank.reconciliation', old[0].id, old[0].version, { active: false });
    const r = await one<{ id: string }>(
      ctx,
      `insert into bank.reconciliation (company_id, account_id, as_of, statement_balance, ledger_balance, unmatched_ledger, unmatched_statement, explanation)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        account.id,
        i.asOf,
        i.statementBalance,
        f.ledger,
        f.open_ledger,
        f.open_statement,
        i.explanation ?? null,
      ],
    );
    await ctx.emit('bank.reconciliation.completed', { reconciliationId: r.id });
    return { id: r.id, unmatchedLedger: f.open_ledger, unmatchedStatement: f.open_statement };
  },
});

export const signOffReconciliation = defineCommand({
  name: 'bank.reconciliation.sign_off',
  permission: 'bank.reconciliation.sign_off',
  schema: z.object({ reconciliationId: uuid }),
  async handler(ctx, i) {
    const r = await one<{
      account_id: string;
      as_of: string;
      explanation: string | null;
      version: number;
      signed_off_at: string | null;
    }>(
      ctx,
      'select account_id, as_of::text, explanation, version, signed_off_at from bank.reconciliation where company_id=$1 and id=$2 and active',
      [ctx.companyId, i.reconciliationId],
    );
    if (r.signed_off_at) throw new CommandError('validation', 'This reconciliation is signed off');
    const age = await setting(ctx, 'unmatched_age_days', r.as_of);
    const stale = await one<{ n: number }>(
      ctx,
      `select count(*)::int as n from bank.statement_line
        where company_id=$1 and account_id=$2 and state='unmatched' and active and line_date < $3::date - $4::numeric::int`,
      [ctx.companyId, r.account_id, r.as_of, age ?? '0'],
    );
    if (stale.n > 0 && !r.explanation)
      throw new CommandError(
        'validation',
        `${stale.n} statement lines have waited too long; match them or explain them`,
      );
    await ctx.updateWithVersion('bank.reconciliation', i.reconciliationId, r.version, {
      signed_off_by: ctx.actor.userId,
      signed_off_at: new Date().toISOString(),
    });
    return { signedOff: true };
  },
});

// ===============================================================================================================
// Transfers between two accounts of one company (§3.2). Between group companies it waits for consolidation.
export const transferMoney = defineCommand({
  name: 'bank.transfer.post',
  permission: 'bank.transfer.create',
  schema: z.object({
    fromAccountId: uuid,
    toAccountId: uuid,
    transferDate: iso,
    amountFrom: money,
    /** Needed when the currencies differ: what arrived. */
    amountTo: money.optional(),
    memo: z.string().optional(),
  }),
  async handler(ctx, i) {
    if (i.fromAccountId === i.toAccountId) throw new CommandError('validation', 'Choose two accounts');
    if (Number(i.amountFrom) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    const from = await bankAccount(ctx, i.fromAccountId);
    const to = await bankAccount(ctx, i.toAccountId);
    const base = await baseCurrency(ctx);
    const dec = await decimalsOf(ctx, base);
    const cross = from.currency !== to.currency;
    if (cross && from.currency !== base && to.currency !== base)
      throw new CommandError('validation', `One side of an exchange must be ${base}`);
    if (cross && !(Number(i.amountTo) > 0))
      throw new CommandError('validation', 'Give the amount that arrived in the other currency');
    const amountTo = cross ? i.amountTo! : i.amountFrom;

    let baseAmount: string;
    let foreign: {
      currency: string;
      amountTx: string;
      rateToBase: string;
      rateDate: string;
      rateSource: string;
    };
    if (cross) {
      const out = from.currency === base;
      baseAmount = out ? i.amountFrom : amountTo;
      const amountTx = out ? amountTo : i.amountFrom;
      foreign = {
        currency: out ? to.currency : from.currency,
        amountTx,
        rateToBase: await calc(ctx, 'round($1::numeric / $2::numeric, 9)', [baseAmount, amountTx]),
        rateDate: i.transferDate,
        rateSource: 'bank',
      };
    } else {
      const fx = await documentRate(ctx, from.currency, i.transferDate);
      baseAmount = await baseOf(ctx, i.amountFrom, fx.rate, dec);
      foreign = {
        currency: from.currency,
        amountTx: i.amountFrom,
        rateToBase: fx.rate,
        rateDate: fx.date,
        rateSource: fx.source,
      };
    }
    const threshold = await setting(ctx, 'transfer_approval_threshold', i.transferDate);
    if (threshold && (await calc(ctx, '$1::numeric > $2::numeric', [baseAmount, threshold])) === 'true') {
      const may = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
        ctx.companyId,
        'bank.transfer.approve',
      ]);
      if (!may.ok)
        throw new CommandError('forbidden', `Transfers above ${threshold} need the right to approve them`);
    }
    const t = await one<{ id: string; version: number }>(
      ctx,
      `insert into bank.transfer (company_id, from_account_id, to_account_id, transfer_date, amount_from, amount_to, memo)
       values ($1,$2,$3,$4,$5,$6,$7) returning id, version`,
      [ctx.companyId, from.id, to.id, i.transferDate, i.amountFrom, amountTo, i.memo ?? null],
    );
    const side = (cur: string) => (cur === base ? {} : foreign);
    const lines: PostLine[] = [
      { accountId: to.ledger_account_id, debit: baseAmount, ...side(to.currency) },
      { accountId: from.ledger_account_id, credit: baseAmount, ...side(from.currency) },
    ];
    if (cross) {
      // Each currency balances on its own: the exchange goes through a transit account that nets to zero.
      const transit = await resolve(ctx, 'bank.transfer', 'exchange_transit', i.transferDate);
      lines.push(
        { accountId: transit, debit: baseAmount, ...side(from.currency) },
        { accountId: transit, credit: baseAmount, ...side(to.currency) },
      );
    }
    const entryId = await postEntry(ctx, {
      journalType: 'bank',
      entryDate: i.transferDate,
      group: 'banks',
      sourceType: 'bank.transfer',
      sourceId: t.id,
      memo: i.memo ?? 'Transfer',
      lines,
    });
    await ctx.updateWithVersion('bank.transfer', t.id, t.version, { entry_id: entryId });
    await ctx.emit('bank.transfer.posted', { transferId: t.id, entryId });
    return { id: t.id, entryId };
  },
});

// ===============================================================================================================
// Received cheques (§3.5): off the ledger until deposit; a returned cheque reopens the invoice.
interface Cheque extends Record<string, unknown> {
  id: string;
  customer_id: string;
  number: string;
  cheque_date: string;
  amount: string;
  currency: string;
  invoice_ids: string[];
  state: string;
  account_id: string | null;
  receipt_id: string | null;
  version: number;
}

const chequeOf = (ctx: CommandContext, id: string) =>
  one<Cheque>(
    ctx,
    `select id, customer_id, number, cheque_date::text, amount::text, currency::text, invoice_ids, state, account_id,
            receipt_id, version from bank.cheque where company_id=$1 and id=$2`,
    [ctx.companyId, id],
  );

export const receiveCheque = defineCommand({
  name: 'bank.cheque.receive',
  permission: 'bank.cheque.create',
  schema: z.object({
    customerId: uuid,
    number: z.string().trim().min(1),
    draweeBank: z.string().trim().min(1),
    chequeDate: iso,
    receivedOn: iso,
    amount: money,
    currency,
    invoiceIds: z.array(uuid).default([]),
  }),
  async handler(ctx, i) {
    if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    const r = await one<{ id: string }>(
      ctx,
      `insert into bank.cheque (company_id, customer_id, number, drawee_bank, cheque_date, received_on, amount, currency, invoice_ids)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9::uuid[]) returning id`,
      [
        ctx.companyId,
        i.customerId,
        i.number,
        i.draweeBank,
        i.chequeDate,
        i.receivedOn,
        i.amount,
        i.currency,
        i.invoiceIds,
      ],
    ).catch((e) => {
      if ((e as { code?: string }).code === '23505')
        throw new CommandError('validation', 'This customer’s cheque number is already registered');
      throw e;
    });
    return { id: r.id };
  },
});

export const depositCheque = defineCommand({
  name: 'bank.cheque.deposit',
  permission: 'bank.cheque.edit',
  schema: z.object({ chequeId: uuid, accountId: uuid, depositedOn: iso }),
  async handler(ctx, i) {
    const c = await chequeOf(ctx, i.chequeId);
    if (c.state !== 'received') throw new CommandError('validation', 'The cheque is not waiting for deposit');
    if (i.depositedOn < c.cheque_date)
      throw new CommandError('validation', `The cheque cannot be deposited before ${c.cheque_date}`);
    const account = await bankAccount(ctx, i.accountId);
    if (account.currency !== c.currency)
      throw new CommandError('validation', 'Deposit the cheque in an account of its currency');
    const receipt = await receiveMoney(ctx, {
      customerId: c.customer_id,
      receiptDate: i.depositedOn,
      amount: c.amount,
      currency: c.currency,
      method: 'cheque',
      cashAccountId: account.ledger_account_id,
      reference: c.number,
    });
    const open = await rows<{ invoice_id: string; outstanding: string }>(
      ctx,
      `select invoice_id, outstanding::text from ar.invoice_open
        where company_id=$1 and invoice_id = any($2::uuid[]) and outstanding > 0 order by due_date, number`,
      [ctx.companyId, c.invoice_ids],
    );
    let left = c.amount;
    const allocations: Array<{ invoiceId: string; amount: string }> = [];
    for (const o of open) {
      if (Number(left) <= 0) break;
      const amount = await calc(ctx, 'least($1::numeric, $2::numeric)', [left, o.outstanding]);
      allocations.push({ invoiceId: o.invoice_id, amount });
      left = await calc(ctx, '$1::numeric - $2::numeric', [left, amount]);
    }
    if (allocations.length)
      await allocate(ctx, { receiptId: receipt.id, allocatedOn: i.depositedOn, allocations });
    await ctx.updateWithVersion('bank.cheque', c.id, c.version, {
      state: 'deposited',
      account_id: account.id,
      deposited_on: i.depositedOn,
      receipt_id: receipt.id,
    });
    return { receiptId: receipt.id };
  },
});

export const clearCheque = defineCommand({
  name: 'bank.cheque.clear',
  permission: 'bank.cheque.edit',
  schema: z.object({ chequeId: uuid }),
  async handler(ctx, i) {
    const c = await chequeOf(ctx, i.chequeId);
    if (c.state !== 'deposited') throw new CommandError('validation', 'Only a deposited cheque can clear');
    await ctx.updateWithVersion('bank.cheque', c.id, c.version, { state: 'cleared' });
    return { cleared: true };
  },
});

export const returnCheque = defineCommand({
  name: 'bank.cheque.return',
  permission: 'bank.cheque.edit',
  schema: z.object({
    chequeId: uuid,
    returnedOn: iso,
    reason: z.string().trim().min(3),
    bankCharge: money.optional(),
  }),
  async handler(ctx, i) {
    const c = await chequeOf(ctx, i.chequeId);
    if (c.state !== 'deposited' && c.state !== 'cleared')
      throw new CommandError('validation', 'Only a deposited cheque can be returned');
    // Reversing the receipt reopens the invoice; the receivables right to reverse applies as well.
    await undoReceipt(ctx, { receiptId: c.receipt_id!, reason: i.reason });
    if (i.bankCharge && Number(i.bankCharge) > 0)
      await postBankAndOther(ctx, {
        account: await bankAccount(ctx, c.account_id!),
        on: i.returnedOn,
        amount: i.bankCharge,
        moneyIn: false,
        role: 'charges',
        sourceType: 'bank.cheque',
        sourceId: c.id,
        memo: `Returned cheque ${c.number}`,
      });
    await ctx.updateWithVersion('bank.cheque', c.id, c.version, {
      state: 'returned',
      returned_on: i.returnedOn,
      return_reason: i.reason,
    });
    await ctx.emit('bank.cheque.returned', { chequeId: c.id });
    return { returned: true };
  },
});

// ===============================================================================================================
// Cash forecast (§3.7)
export const addForecastItem = defineCommand({
  name: 'bank.forecast_item.add',
  permission: 'bank.forecast_item.create',
  schema: z.object({ dueOn: iso, amount: signed, currency, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    if (Number(i.amount) === 0) throw new CommandError('validation', 'The amount cannot be zero');
    const r = await one<{ id: string }>(
      ctx,
      'insert into bank.forecast_item (company_id, due_on, amount, currency, reason) values ($1,$2,$3,$4,$5) returning id',
      [ctx.companyId, i.dueOn, i.amount, i.currency, i.reason],
    );
    return { id: r.id };
  },
});

export interface ForecastItem {
  currency: string;
  week: number;
  source: 'invoice' | 'cheque' | 'manual';
  documentId: string;
  label: string;
  amount: string;
}
export interface ForecastWeek {
  currency: string;
  week: number;
  startsOn: string;
  moneyIn: string;
  moneyOut: string;
  closing: string;
}

// Open invoices by due date (overdue ones in the first week), post-dated cheques on their date, manual items. Bills,
// expense schedules, renewals, payroll and tax payments join when their modules exist. An invoice covered by a waiting
// cheque is counted once, as the cheque.
const FORECAST = `
  with p as (select $1::uuid as company, $2::date as today, $3::int as weeks),
  item as (
    select o.currency::text as currency, o.due_date as on_date, 'invoice' as source, o.invoice_id as document_id,
           o.number as label, o.outstanding as amount
      from ar.invoice_open o, p where o.company_id = p.company and o.outstanding > 0
       and not exists (select 1 from bank.cheque c where c.company_id = o.company_id and c.state = 'received' and c.active
                         and o.invoice_id = any (c.invoice_ids))
    union all
    select c.currency::text, c.cheque_date, 'cheque', c.id, c.number, c.amount
      from bank.cheque c, p where c.company_id = p.company and c.state = 'received' and c.active
    union all
    select f.currency::text, f.due_on, 'manual', f.id, f.reason, f.amount
      from bank.forecast_item f, p where f.company_id = p.company and f.active and f.due_on >= p.today),
  dated as (
    select item.*, greatest((item.on_date - p.today) / 7, 0) + 1 as week from item, p
     where item.on_date < p.today + p.weeks * 7)`;

export async function cashForecast(
  ctx: CommandContext,
): Promise<{ weeks: ForecastWeek[]; items: ForecastItem[] }> {
  const on = await today(ctx);
  const horizon = Number((await setting(ctx, 'forecast_weeks', on)) ?? 13);
  const args = [ctx.companyId, on, horizon];
  const items = await rows<Record<string, string> & { week: number }>(
    ctx,
    `${FORECAST} select currency, week, source, document_id, label, amount::text from dated order by currency, week, on_date, label`,
    args,
  );
  const weeks = await rows<Record<string, string> & { week: number }>(
    ctx,
    `${FORECAST},
     opening as (
       select a.currency::text as currency, coalesce(sum(${SIGNED}), 0) as amount
         from bank.account a
         left join (ledger.line l join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id)
           on l.company_id = a.company_id and l.account_id = a.ledger_account_id and l.currency = a.currency
          and e.entry_date <= (select today from p)
        where a.company_id = (select company from p) and a.state = 'active' and a.active
        group by a.currency),
     grid as (
       select c.currency, w as week, (p.today + (w - 1) * 7)::text as starts_on
         from (select currency from opening union select currency from dated) c, p, generate_series(1, p.weeks) w),
     flow as (
       select currency, week, sum(amount) filter (where amount > 0) as money_in,
              -sum(amount) filter (where amount < 0) as money_out, sum(amount) as net
         from dated group by currency, week)
     select g.currency, g.week, g.starts_on, coalesce(f.money_in, 0)::numeric(19,4)::text as money_in,
            coalesce(f.money_out, 0)::numeric(19,4)::text as money_out,
            (coalesce(o.amount, 0) + sum(coalesce(f.net, 0)) over (partition by g.currency order by g.week))::numeric(19,4)::text as closing
       from grid g
       left join flow f on f.currency = g.currency and f.week = g.week
       left join opening o on o.currency = g.currency
      order by g.currency, g.week`,
    args,
  );
  return {
    weeks: weeks.map((w) => ({
      currency: w.currency!,
      week: w.week,
      startsOn: w.starts_on!,
      moneyIn: w.money_in!,
      moneyOut: w.money_out!,
      closing: w.closing!,
    })),
    items: items.map((x) => ({
      currency: x.currency!,
      week: x.week,
      source: x.source as ForecastItem['source'],
      documentId: x.document_id!,
      label: x.label!,
      amount: x.amount!,
    })),
  };
}

/** Matching window, age limit for unmatched lines, forecast horizon and the transfer threshold, each dated. */
export async function provisionBanking(admin: pg.Pool, companyId: string): Promise<void> {
  for (const [key, value] of [
    ['match_window_days', '5'],
    ['unmatched_age_days', '30'],
    ['forecast_weeks', '13'],
    ['transfer_approval_threshold', '50000'],
  ] as const)
    await admin.query(
      `insert into bank.setting (company_id, key, value, valid_from, source_ref, source)
       select $1,$2::text,$3::numeric,date '2026-01-01','Algonova default; finance confirms','seed'
        where not exists (select 1 from bank.setting where company_id=$1 and key=$2)`,
      [companyId, key, value],
    );
}
