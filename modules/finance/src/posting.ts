import { CommandError, type CommandContext } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import { lookupRate, one, rows } from '@algonova/masterdata';
import { z } from 'zod';

// Shared by the finance commands: exact decimal helpers, the posting service and account resolution. Only the posting
// service writes ledger entries (general-ledger.md §3.2).

export const uuid = z.string().uuid();
export const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
export const money = z.string().regex(/^\d+(\.\d{1,4})?$/);
export const GROUPS = ['ledger', 'ar', 'ap', 'assets', 'banks'] as const;

export const SERIES = {
  journal: 'ledger.entry',
  reversal: 'ledger.reversal',
  invoice: 'ar.invoice',
  creditNote: 'ar.credit_note',
  receipt: 'ar.receipt',
  bill: 'ap.bill',
  billCreditNote: 'ap.credit_note',
  payment: 'ap.payment',
  claim: 'ap.claim',
  asset: 'assets.asset',
} as const;

export const draw = async (ctx: CommandContext, series: string, docDate: string) =>
  (await issueNumber(ctx, { series, documentType: series, documentId: null, docDate })).number;

// Exact decimal helpers: amounts travel as strings and are computed in the database (numeric), never as floats.
export const calc = async (ctx: CommandContext, expr: string, params: unknown[]) =>
  (await one<{ v: string }>(ctx, `select (${expr})::text as v`, params)).v;
export const decimalsOf = async (ctx: CommandContext, currency: string) =>
  (await one<{ d: number }>(ctx, 'select decimals::int as d from core.currency where code = $1', [currency]))
    .d;
export const baseCurrency = async (ctx: CommandContext) =>
  (
    await one<{ c: string }>(ctx, 'select base_currency::text as c from core.company where id = $1', [
      ctx.companyId,
    ])
  ).c;

export interface PostLine {
  accountId: string;
  debit?: string;
  credit?: string;
  currency?: string;
  amountTx?: string;
  rateToBase?: string;
  rateDate?: string;
  rateSource?: string;
  costCentreId?: string;
  businessLineId?: string;
  projectId?: string;
  partyId?: string;
  productId?: string;
  branchId?: string;
  taxCode?: string;
  description?: string;
}

export interface PostRequest {
  journalType: string;
  entryDate: string;
  group: (typeof GROUPS)[number];
  sourceType: string;
  sourceId?: string;
  sourceVersion?: number;
  memo?: string;
  lines: PostLine[];
}

/** The posting service. Idempotent per (source type, id, version); a refusal rolls the whole command back. */
export async function postEntry(ctx: CommandContext, r: PostRequest): Promise<string> {
  const version = r.sourceVersion ?? 1;
  if (r.sourceId) {
    const ex = await rows<{ id: string }>(
      ctx,
      'select id from ledger.entry where company_id=$1 and source_type=$2 and source_id=$3 and source_version=$4',
      [ctx.companyId, r.sourceType, r.sourceId, version],
    );
    if (ex[0]) return ex[0].id;
  }
  const jt = await one<{ series_key: string }>(
    ctx,
    'select series_key from ledger.journal_type where company_id=$1 and key=$2 and active',
    [ctx.companyId, r.journalType],
  );
  const number = await draw(ctx, jt.series_key, r.entryDate);
  const lines = r.lines.map((l) => ({
    account_id: l.accountId,
    debit: l.debit ?? '0',
    credit: l.credit ?? '0',
    currency: l.currency,
    amount_tx: l.amountTx,
    rate_to_base: l.rateToBase,
    rate_date: l.rateDate,
    rate_source: l.rateSource,
    cost_centre_id: l.costCentreId,
    business_line_id: l.businessLineId,
    project_id: l.projectId,
    party_id: l.partyId,
    product_id: l.productId,
    branch_id: l.branchId,
    tax_code: l.taxCode,
    description: l.description,
  }));
  try {
    return (
      await one<{ id: string }>(ctx, 'select ledger.post($1,$2,$3,$4,$5,$6,$7,$8,$9,$10::jsonb) as id', [
        ctx.companyId,
        r.journalType,
        number,
        r.entryDate,
        r.group,
        r.sourceType,
        r.sourceId ?? null,
        version,
        r.memo ?? null,
        JSON.stringify(lines),
      ])
    ).id;
  } catch (e) {
    throw posting(e);
  }
}

/** Posting failures are the document's mistake, not a crash: they come back as a validation message. */
export function posting(e: unknown): unknown {
  const err = e as { code?: string; message?: string };
  if (err.code === 'P0001' || err.code === '23514' || err.code === 'P0002' || err.code === '42501')
    return new CommandError(
      err.code === '42501' ? 'forbidden' : 'validation',
      err.message ?? 'Posting refused',
    );
  return e;
}

export async function resolve(
  ctx: CommandContext,
  event: string,
  role: string,
  on: string,
  taxCode?: string,
  businessLineId?: string,
): Promise<string> {
  try {
    return (
      await one<{ id: string }>(ctx, 'select ledger.resolve_account($1,$2,$3,$4,$5,$6) as id', [
        ctx.companyId,
        event,
        role,
        on,
        taxCode ?? null,
        businessLineId ?? null,
      ])
    ).id;
  } catch (e) {
    throw posting(e);
  }
}

/** Reversal of one entry; documents with a source are reversed by their own commands (credit note, receipt reversal). */
export async function reverseEntry(ctx: CommandContext, entryId: string, reason: string): Promise<string> {
  const e = await one<{ entry_date: string }>(
    ctx,
    'select entry_date::text from ledger.entry where company_id=$1 and id=$2',
    [ctx.companyId, entryId],
  );
  const number = await draw(ctx, SERIES.reversal, e.entry_date);
  try {
    const r = await one<{ id: string }>(ctx, 'select ledger.reverse($1,$2,$3,$4) as id', [
      ctx.companyId,
      entryId,
      number,
      reason,
    ]);
    await ctx.emit('ledger.entry.reversed', { entryId, reversalId: r.id });
    return r.id;
  } catch (err) {
    throw posting(err);
  }
}

/** The exchange rate of a foreign document, from dated rates only; a base-currency document has rate 1. */
export async function documentRate(ctx: CommandContext, currency: string, on: string) {
  const base = await baseCurrency(ctx);
  if (currency === base) return { rate: '1', date: on, source: 'base', base };
  const r = await lookupRate(ctx, currency, base, on);
  if (!r) throw new CommandError('validation', `No dated rate from ${currency} to ${base} on ${on}`);
  return { rate: r.rate, date: r.rate_date, source: r.kind, base };
}

export const baseOf = (ctx: CommandContext, amount: string, rate: string, baseDec: number) =>
  calc(ctx, 'round($1::numeric * $2::numeric, $3::int)', [amount, rate, baseDec]);

/** A second right a command needs beside its own (e.g. a cheque is also a payment). */
export async function requireRight(ctx: CommandContext, key: string, why: string) {
  const may = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
    ctx.companyId,
    key,
  ]);
  if (!may.ok) throw new CommandError('forbidden', `${why} needs the right ${key}`);
}
