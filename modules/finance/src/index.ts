import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import { lookupRate, one, rows, today } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';

// Phase 05 finance commands: the general ledger (posting service, manual journals, reversal, periods, deferrals) and
// invoicing and receivables (invoices, credit notes, receipts, allocation). Every write is a command; finance modules write
// entries only through `ledger.post`, in the same transaction as their own document (general-ledger.md §3.2).

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const money = z.string().regex(/^\d+(\.\d{1,4})?$/);
const GROUPS = ['ledger', 'ar', 'ap', 'assets', 'banks'] as const;

export const SERIES = {
  journal: 'ledger.entry',
  reversal: 'ledger.reversal',
  invoice: 'ar.invoice',
  creditNote: 'ar.credit_note',
  receipt: 'ar.receipt',
} as const;

const draw = async (ctx: CommandContext, series: string, docDate: string) =>
  (await issueNumber(ctx, { series, documentType: series, documentId: null, docDate })).number;

// Exact decimal helpers: amounts travel as strings and are computed in the database (numeric), never as floats.
const calc = async (ctx: CommandContext, expr: string, params: unknown[]) =>
  (await one<{ v: string }>(ctx, `select (${expr})::text as v`, params)).v;
const decimalsOf = async (ctx: CommandContext, currency: string) =>
  (await one<{ d: number }>(ctx, 'select decimals::int as d from core.currency where code = $1', [currency]))
    .d;
const baseCurrency = async (ctx: CommandContext) =>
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
function posting(e: unknown): unknown {
  const err = e as { code?: string; message?: string };
  if (err.code === 'P0001' || err.code === '23514' || err.code === 'P0002' || err.code === '42501')
    return new CommandError(
      err.code === '42501' ? 'forbidden' : 'validation',
      err.message ?? 'Posting refused',
    );
  return e;
}

async function resolve(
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

// ===============================================================================================================
// Chart of accounts and periods
export const createAccount = defineCommand({
  name: 'ledger.account.create',
  permission: 'ledger.account.create',
  schema: z.object({
    code: z.string().min(1),
    nameEn: z.string().min(1),
    nameAr: z.string().min(1),
    type: z.enum(['asset', 'liability', 'equity', 'income', 'expense']),
    parentId: uuid.optional(),
    groupAccountId: uuid,
    isControl: z.boolean().default(false),
    controlSource: z.string().optional(),
    currencyRule: z.enum(['base_only', 'any', 'named']).default('any'),
    namedCurrency: z.string().length(3).optional(),
    dimensionRules: z.record(z.string(), z.enum(['required', 'optional', 'not_allowed'])).default({}),
    cashFlowCategory: z.enum(['operating', 'investing', 'financing', 'cash', 'none']).default('operating'),
  }),
  async handler(ctx, i) {
    const side = i.type === 'asset' || i.type === 'expense' ? 'debit' : 'credit';
    const r = await one<{ id: string }>(
      ctx,
      `insert into ledger.account (company_id, code, name_en, name_ar, type, normal_side, parent_id, group_account_id, is_control, control_source, currency_rule, named_currency, dimension_rules, cash_flow_category)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13::jsonb,$14) returning id`,
      [
        ctx.companyId,
        i.code,
        i.nameEn,
        i.nameAr,
        i.type,
        side,
        i.parentId ?? null,
        i.groupAccountId,
        i.isControl,
        i.controlSource ?? null,
        i.currencyRule,
        i.namedCurrency ?? null,
        JSON.stringify(i.dimensionRules),
        i.cashFlowCategory,
      ],
    );
    return { id: r.id };
  },
});

export const generateYear = defineCommand({
  name: 'ledger.period.generate_year',
  permission: 'ledger.period.create',
  schema: z.object({ fiscalYear: z.number().int().min(2000).max(2100) }),
  async handler(ctx, i) {
    for (let m = 1; m <= 12; m++)
      await rows(
        ctx,
        `insert into ledger.period (company_id, fiscal_year, no, starts_on, ends_on)
         values ($1,$2,$3, make_date($2,$3,1), (make_date($2,$3,1) + interval '1 month - 1 day')::date)
         on conflict (company_id, fiscal_year, no) do nothing`,
        [ctx.companyId, i.fiscalYear, m],
      );
    return { fiscalYear: i.fiscalYear };
  },
});

/** Soft-close, close or reopen one module group of a period (§3.5). Reopening needs its own right and a reason. */
export const setPeriodState = defineCommand({
  name: 'ledger.period.set_state',
  permission: (i) => (i.state === 'open' ? 'ledger.period.reopen' : 'ledger.period.close'),
  schema: z.object({
    periodId: uuid,
    group: z.enum(GROUPS),
    state: z.enum(['open', 'soft_closed', 'closed']),
    reason: z.string().min(3),
  }),
  async handler(ctx, i) {
    const col = `${i.group}_state`;
    const p = await one<Record<string, string> & { version: number }>(
      ctx,
      `select ${col} as state, version from ledger.period where company_id=$1 and id=$2`,
      [ctx.companyId, i.periodId],
    );
    if (p.state === i.state) return { changed: false };
    await ctx.updateWithVersion('ledger.period', i.periodId, p.version, { [col]: i.state });
    await rows(
      ctx,
      'insert into ledger.period_change (company_id, period_id, module_group, from_state, to_state, reason) values ($1,$2,$3,$4,$5,$6)',
      [ctx.companyId, i.periodId, i.group, p.state, i.state, i.reason],
    );
    await ctx.emit(
      i.state === 'open' ? 'ledger.period.reopened' : `ledger.period.${i.state.replace('_', '')}`,
      {
        periodId: i.periodId,
        group: i.group,
      },
    );
    return { changed: true };
  },
});

// ===============================================================================================================
// Manual journals, reversal
const journalLine = z.object({
  accountId: uuid,
  debit: money.optional(),
  credit: money.optional(),
  currency: z.string().length(3).optional(),
  amountTx: money.optional(),
  rateToBase: z.string().optional(),
  costCentreId: uuid.optional(),
  businessLineId: uuid.optional(),
  projectId: uuid.optional(),
  partyId: uuid.optional(),
  description: z.string().optional(),
});

export const postManualJournal = defineCommand({
  name: 'ledger.journal.post_manual',
  permission: 'ledger.entry.post_manual',
  schema: z.object({
    entryDate: iso,
    reason: z.string().min(3),
    lines: z.array(journalLine).min(2),
    requestId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const total = (
      await one<{ v: string }>(
        ctx,
        'select coalesce(sum(x::numeric), 0)::text as v from unnest($1::text[]) x',
        [i.lines.map((l) => l.debit ?? '0')],
      )
    ).v;
    // Above the dated threshold a manual journal needs the approver right (§3.3).
    const threshold = await rows<{ v: string | null }>(
      ctx,
      'select ledger.setting_on($1, $2, $3::date)::text as v',
      [ctx.companyId, 'manual_journal_threshold', i.entryDate],
    );
    const limit = threshold[0]?.v;
    if (limit !== null && limit !== undefined) {
      const over = await calc(ctx, '$1::numeric > $2::numeric', [total, limit]);
      if (over === 'true') {
        const ok = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
          ctx.companyId,
          'ledger.entry.approve',
        ]);
        if (!ok.ok)
          throw new CommandError(
            'forbidden',
            `Journals above ${limit} need the right to approve large journals`,
          );
      }
    }
    const id = await postEntry(ctx, {
      journalType: 'general',
      entryDate: i.entryDate,
      group: 'ledger',
      sourceType: 'ledger.manual',
      sourceId: i.requestId,
      memo: i.reason,
      lines: i.lines,
    });
    await ctx.emit('ledger.entry.posted', { entryId: id });
    const e = await one<{ number: string }>(
      ctx,
      'select number from ledger.entry where company_id=$1 and id=$2',
      [ctx.companyId, id],
    );
    return { id, number: e.number };
  },
});

/** Reversal of one entry; documents with a source are reversed by their own commands (credit note, receipt reversal). */
async function reverseEntry(ctx: CommandContext, entryId: string, reason: string): Promise<string> {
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

export const reverseJournal = defineCommand({
  name: 'ledger.entry.reverse',
  permission: 'ledger.entry.reverse',
  schema: z.object({ entryId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    const e = await one<{ source_type: string }>(
      ctx,
      'select source_type from ledger.entry where company_id=$1 and id=$2',
      [ctx.companyId, i.entryId],
    );
    if (!e.source_type.startsWith('ledger.'))
      throw new CommandError('validation', 'This entry belongs to a document; reverse the document instead');
    return { reversalId: await reverseEntry(ctx, i.entryId, i.reason) };
  },
});

// ===============================================================================================================
// Deferrals
export const createDeferral = defineCommand({
  name: 'ledger.deferral.create',
  permission: 'ledger.deferral.create',
  schema: z.object({
    kind: z.enum(['revenue', 'expense']),
    startOn: iso,
    endOn: iso,
    amount: money,
    currency: z.string().length(3),
    balanceAccountId: uuid,
    plAccountId: uuid,
    businessLineId: uuid.optional(),
    costCentreId: uuid.optional(),
    memo: z.string().optional(),
  }),
  async handler(ctx, i) {
    const dec = await decimalsOf(ctx, i.currency);
    // Monthly: one row per calendar month from the start, equal shares rounded down, the last row takes the remainder.
    const months = Number(
      await calc(
        ctx,
        '(extract(year from $1::date) * 12 + extract(month from $1::date)) - (extract(year from $2::date) * 12 + extract(month from $2::date)) + 1',
        [i.endOn, i.startOn],
      ),
    );
    const n = months > 0 ? months : 1;
    const s = await one<{ id: string }>(
      ctx,
      `insert into ledger.deferral_schedule (company_id, kind, method, start_on, end_on, amount, currency, balance_account_id, pl_account_id, business_line_id, cost_centre_id, memo)
       values ($1,$2,'monthly',$3,$4,$5,$6,$7,$8,$9,$10,$11) returning id`,
      [
        ctx.companyId,
        i.kind,
        i.startOn,
        i.endOn,
        i.amount,
        i.currency,
        i.balanceAccountId,
        i.plAccountId,
        i.businessLineId ?? null,
        i.costCentreId ?? null,
        i.memo ?? null,
      ],
    );
    const share = await calc(ctx, 'trunc($1::numeric / $2::int, $3::int)', [i.amount, n, dec]);
    let given = '0';
    for (let k = 1; k <= n; k++) {
      const amt = k === n ? await calc(ctx, '$1::numeric - $2::numeric', [i.amount, given]) : share;
      given = await calc(ctx, '$1::numeric + $2::numeric', [given, amt]);
      await rows(
        ctx,
        `insert into ledger.deferral_row (company_id, schedule_id, row_no, release_on, amount)
         values ($1,$2,$3, (date_trunc('month', $4::date) + ($3 - 1) * interval '1 month' + interval '1 month - 1 day')::date, $5)`,
        [ctx.companyId, s.id, k, i.startOn, amt],
      );
    }
    return { id: s.id, rows: n };
  },
});

/** Releases every pending row due on or before the date: revenue (debit the balance sheet, credit income) or expense. */
export const releaseDeferrals = defineCommand({
  name: 'ledger.deferral.release',
  permission: 'ledger.deferral.edit',
  schema: z.object({ asOf: iso }),
  async handler(ctx, i) {
    const due = await rows<{
      id: string;
      amount: string;
      release_on: string;
      kind: string;
      currency: string;
      balance_account_id: string;
      pl_account_id: string;
      business_line_id: string | null;
      cost_centre_id: string | null;
      schedule_id: string;
      row_no: number;
      memo: string | null;
    }>(
      ctx,
      `select r.id, r.amount::text, r.release_on::text, s.kind, s.currency::text, s.balance_account_id, s.pl_account_id, s.business_line_id, s.cost_centre_id, s.id as schedule_id, r.row_no, s.memo
         from ledger.deferral_row r join ledger.deferral_schedule s on s.company_id=r.company_id and s.id=r.schedule_id
        where r.company_id=$1 and r.state='pending' and r.active and r.release_on <= $2 order by r.release_on, r.row_no`,
      [ctx.companyId, i.asOf],
    );
    const base = await baseCurrency(ctx);
    let released = 0;
    for (const r of due) {
      if (r.currency !== base)
        throw new CommandError('validation', 'Deferrals in a foreign currency are not built yet');
      const rev = r.kind === 'revenue';
      const dim = {
        businessLineId: r.business_line_id ?? undefined,
        costCentreId: r.cost_centre_id ?? undefined,
      };
      const entryId = await postEntry(ctx, {
        journalType: 'general',
        entryDate: r.release_on,
        group: 'ledger',
        sourceType: 'ledger.deferral',
        sourceId: r.id,
        memo: r.memo ?? 'Deferral release',
        lines: [
          { accountId: rev ? r.balance_account_id : r.pl_account_id, debit: r.amount, ...dim },
          { accountId: rev ? r.pl_account_id : r.balance_account_id, credit: r.amount, ...dim },
        ],
      });
      const row = await one<{ version: number }>(
        ctx,
        'select version from ledger.deferral_row where company_id=$1 and id=$2',
        [ctx.companyId, r.id],
      );
      await ctx.updateWithVersion('ledger.deferral_row', r.id, row.version, {
        state: 'released',
        entry_id: entryId,
      });
      released++;
    }
    if (released) await ctx.emit('ledger.deferral.released', { released });
    return { released };
  },
});

// ===============================================================================================================
// Invoicing and receivables
const invoiceLine = z.object({
  description: z.string().min(1),
  productId: uuid.optional(),
  quantity: money,
  unitPrice: money,
  discount: money.default('0'),
  taxCode: z.string().min(1),
  businessLineId: uuid.optional(),
  costCentreId: uuid.optional(),
});

async function requireCustomer(ctx: CommandContext, partyId: string) {
  const role = await rows<{ status: string; blocks: string[] }>(
    ctx,
    "select status, blocks from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer' and active",
    [ctx.companyId, partyId],
  );
  const r = role[0];
  if (!r) throw new CommandError('validation', 'The party is not a customer');
  if (r.status !== 'active') throw new CommandError('validation', 'The customer is not active');
  if (r.blocks.includes('invoicing') || r.blocks.includes('posting'))
    throw new CommandError('validation', 'The customer is blocked for invoicing');
}

/** The exchange rate of a foreign document, from dated rates only; a base-currency document has rate 1. */
async function documentRate(ctx: CommandContext, currency: string, on: string) {
  const base = await baseCurrency(ctx);
  if (currency === base) return { rate: '1', date: on, source: 'base', base };
  const r = await lookupRate(ctx, currency, base, on);
  if (!r) throw new CommandError('validation', `No dated rate from ${currency} to ${base} on ${on}`);
  return { rate: r.rate, date: r.rate_date, source: r.kind, base };
}

interface Computed {
  lineNet: string;
  taxRate: string;
  taxAmount: string;
}

async function computeLine(
  ctx: CommandContext,
  l: z.infer<typeof invoiceLine>,
  supplyDate: string,
  dec: number,
): Promise<Computed> {
  const rate = await rows<{ r: string | null; direction: string }>(
    ctx,
    'select tax.rate_on($1, $2::date)::text as r, (select direction from tax.tax_code where key = $1) as direction',
    [l.taxCode, supplyDate],
  );
  if (!rate[0]?.direction) throw new CommandError('validation', `Unknown tax code ${l.taxCode}`);
  if (rate[0].direction === 'purchase')
    throw new CommandError('validation', `Tax code ${l.taxCode} is for purchases`);
  if (rate[0].r === null)
    throw new CommandError('validation', `Tax code ${l.taxCode} has no approved rate on ${supplyDate}`);
  const net = await calc(ctx, 'round(greatest($1::numeric * $2::numeric - $3::numeric, 0), $4::int)', [
    l.quantity,
    l.unitPrice,
    l.discount,
    dec,
  ]);
  const tax = await calc(ctx, 'round($1::numeric * $2::numeric / 100, $3::int)', [net, rate[0].r, dec]);
  return { lineNet: net, taxRate: rate[0].r, taxAmount: tax };
}

const baseOf = (ctx: CommandContext, amount: string, rate: string, baseDec: number) =>
  calc(ctx, 'round($1::numeric * $2::numeric, $3::int)', [amount, rate, baseDec]);

async function postInvoice(
  ctx: CommandContext,
  inv: {
    id: string;
    kind: 'invoice' | 'credit_note';
    customerId: string;
    issueDate: string;
    businessLineId?: string;
    currency: string;
    rate: string;
    rateDate: string;
    rateSource: string;
    number: string;
  },
  lines: Array<z.infer<typeof invoiceLine> & Computed>,
  baseDec: number,
) {
  const event = 'ar.invoice.issued';
  const credit = inv.kind === 'credit_note';
  const base = await baseCurrency(ctx);
  const ledgerLines: PostLine[] = [];
  const taxByCode = new Map<string, { tx: string; base: string }>();
  let receivableBase = '0';
  let receivableTx = '0';
  for (const l of lines) {
    const bl = l.businessLineId ?? inv.businessLineId;
    const incomeBase = await baseOf(ctx, l.lineNet, inv.rate, baseDec);
    const income = await resolve(ctx, event, 'income', inv.issueDate, l.taxCode, bl);
    ledgerLines.push({
      accountId: income,
      ...(credit ? { debit: incomeBase } : { credit: incomeBase }),
      currency: inv.currency,
      amountTx: l.lineNet,
      rateToBase: inv.rate,
      rateDate: inv.rateDate,
      rateSource: inv.rateSource,
      businessLineId: bl,
      costCentreId: l.costCentreId,
      partyId: inv.customerId,
      productId: l.productId,
      taxCode: l.taxCode,
      description: l.description,
    });
    receivableBase = await calc(ctx, '$1::numeric + $2::numeric', [receivableBase, incomeBase]);
    receivableTx = await calc(ctx, '$1::numeric + $2::numeric', [receivableTx, l.lineNet]);
    if (l.taxAmount !== '0' && Number(l.taxAmount) > 0) {
      const t = taxByCode.get(l.taxCode) ?? { tx: '0', base: '0' };
      t.tx = await calc(ctx, '$1::numeric + $2::numeric', [t.tx, l.taxAmount]);
      t.base = await calc(ctx, '$1::numeric + $2::numeric', [
        t.base,
        await baseOf(ctx, l.taxAmount, inv.rate, baseDec),
      ]);
      taxByCode.set(l.taxCode, t);
    }
  }
  for (const [code, t] of taxByCode) {
    ledgerLines.push({
      accountId: await resolve(ctx, event, 'tax_output', inv.issueDate, code),
      ...(credit ? { debit: t.base } : { credit: t.base }),
      currency: inv.currency,
      amountTx: t.tx,
      rateToBase: inv.rate,
      rateDate: inv.rateDate,
      rateSource: inv.rateSource,
      taxCode: code,
      partyId: inv.customerId,
      description: 'Output VAT',
    });
    receivableBase = await calc(ctx, '$1::numeric + $2::numeric', [receivableBase, t.base]);
    receivableTx = await calc(ctx, '$1::numeric + $2::numeric', [receivableTx, t.tx]);
  }
  ledgerLines.unshift({
    accountId: await resolve(ctx, event, 'receivable', inv.issueDate, undefined, inv.businessLineId),
    ...(credit ? { credit: receivableBase } : { debit: receivableBase }),
    currency: inv.currency,
    amountTx: receivableTx,
    rateToBase: inv.rate,
    rateDate: inv.rateDate,
    rateSource: inv.rateSource,
    partyId: inv.customerId,
    description: inv.number,
  });
  void base;
  const entryId = await postEntry(ctx, {
    journalType: 'sales',
    entryDate: inv.issueDate,
    group: 'ar',
    sourceType: 'ar.invoice',
    sourceId: inv.id,
    memo: `${credit ? 'Credit note' : 'Invoice'} ${inv.number}`,
    lines: ledgerLines,
  });
  return { entryId, baseTotal: receivableBase };
}

async function createInvoiceDocument(
  ctx: CommandContext,
  i: {
    kind: 'invoice' | 'credit_note';
    customerId: string;
    issueDate: string;
    supplyDate?: string;
    dueDate?: string;
    currency: string;
    businessLineId?: string;
    lines: Array<z.infer<typeof invoiceLine>>;
    originalInvoiceId?: string;
    memo?: string;
  },
) {
  await requireCustomer(ctx, i.customerId);
  const supply = i.supplyDate ?? i.issueDate;
  const dec = await decimalsOf(ctx, i.currency);
  const fx = await documentRate(ctx, i.currency, i.issueDate);
  const baseDec = await decimalsOf(ctx, fx.base);
  const computed: Array<z.infer<typeof invoiceLine> & Computed> = [];
  let net = '0';
  let tax = '0';
  for (const l of i.lines) {
    const c = await computeLine(ctx, l, supply, dec);
    computed.push({ ...l, ...c });
    net = await calc(ctx, '$1::numeric + $2::numeric', [net, c.lineNet]);
    tax = await calc(ctx, '$1::numeric + $2::numeric', [tax, c.taxAmount]);
  }
  const total = await calc(ctx, '$1::numeric + $2::numeric', [net, tax]);
  if (Number(total) <= 0) throw new CommandError('validation', 'The document total must be above zero');
  // Due date from the customer's payment terms; 30 days when none is set.
  const terms = await rows<{ days: number | null }>(
    ctx,
    `select pt.days::int as days from masterdata.party_role r join masterdata.payment_terms pt on pt.company_id=r.company_id and pt.id=r.payment_terms_id
      where r.company_id=$1 and r.party_id=$2 and r.role='customer'`,
    [ctx.companyId, i.customerId],
  );
  const due = i.dueDate ?? (await calc(ctx, '($1::date + $2::int)', [i.issueDate, terms[0]?.days ?? 30]));
  const series = i.kind === 'credit_note' ? SERIES.creditNote : SERIES.invoice;
  const number = await draw(ctx, series, i.issueDate);
  const inv = await one<{ id: string }>(
    ctx,
    `insert into ar.invoice (company_id, number, customer_id, kind, original_invoice_id, issue_date, supply_date, due_date, currency, rate_to_base, rate_date, rate_source, net, tax, total, base_total, status, business_line_id, memo)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,1,'issued',$16,$17) returning id`,
    [
      ctx.companyId,
      number,
      i.customerId,
      i.kind,
      i.originalInvoiceId ?? null,
      i.issueDate,
      supply,
      due,
      i.currency,
      fx.rate,
      fx.date,
      fx.source,
      net,
      tax,
      total,
      i.businessLineId ?? null,
      i.memo ?? null,
    ],
  );
  let n = 0;
  for (const l of computed)
    await rows(
      ctx,
      `insert into ar.invoice_line (company_id, invoice_id, line_no, description, product_id, quantity, unit_price, discount, net, tax_code, tax_rate, tax_amount, business_line_id, cost_centre_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
      [
        ctx.companyId,
        inv.id,
        ++n,
        l.description,
        l.productId ?? null,
        l.quantity,
        l.unitPrice,
        l.discount,
        l.lineNet,
        l.taxCode,
        l.taxRate,
        l.taxAmount,
        l.businessLineId ?? i.businessLineId ?? null,
        l.costCentreId ?? null,
      ],
    );
  const posted = await postInvoice(
    ctx,
    {
      id: inv.id,
      kind: i.kind,
      customerId: i.customerId,
      issueDate: i.issueDate,
      businessLineId: i.businessLineId,
      currency: i.currency,
      rate: fx.rate,
      rateDate: fx.date,
      rateSource: fx.source,
      number,
    },
    computed,
    baseDec,
  );
  // The document keeps what the ledger booked; the fill-once guard allows this single link while base_total is still the placeholder.
  await rows(ctx, 'update ar.invoice set entry_id=$3, base_total=$4 where company_id=$1 and id=$2', [
    ctx.companyId,
    inv.id,
    posted.entryId,
    posted.baseTotal,
  ]);
  return { id: inv.id, number, net, tax, total, entryId: posted.entryId };
}

export const issueInvoice = defineCommand({
  name: 'ar.invoice.issue',
  permission: 'ar.invoice.create',
  schema: z.object({
    customerId: uuid,
    issueDate: iso,
    supplyDate: iso.optional(),
    dueDate: iso.optional(),
    currency: z.string().length(3),
    businessLineId: uuid.optional(),
    memo: z.string().optional(),
    lines: z.array(invoiceLine).min(1),
  }),
  async handler(ctx, i) {
    const r = await createInvoiceDocument(ctx, { ...i, kind: 'invoice' });
    await ctx.emit('ar.invoice.issued', { invoiceId: r.id });
    return r;
  },
});

export const issueCreditNote = defineCommand({
  name: 'ar.credit_note.issue',
  permission: 'ar.invoice.create',
  schema: z.object({
    originalInvoiceId: uuid,
    issueDate: iso,
    memo: z.string().min(3),
    lines: z.array(invoiceLine).min(1),
  }),
  async handler(ctx, i) {
    const o = await one<{
      customer_id: string;
      currency: string;
      business_line_id: string | null;
      outstanding: string;
      total: string;
      credited: string;
    }>(
      ctx,
      `select i.customer_id, i.currency::text, i.business_line_id, o.outstanding::text, i.total::text, o.credited::text
         from ar.invoice i join ar.invoice_open o on o.company_id=i.company_id and o.invoice_id=i.id
        where i.company_id=$1 and i.id=$2 and i.kind='invoice'`,
      [ctx.companyId, i.originalInvoiceId],
    );
    const r = await createInvoiceDocument(ctx, {
      kind: 'credit_note',
      customerId: o.customer_id,
      issueDate: i.issueDate,
      currency: o.currency,
      businessLineId: o.business_line_id ?? undefined,
      lines: i.lines,
      originalInvoiceId: i.originalInvoiceId,
      memo: i.memo,
    });
    // A credit note cannot exceed the invoice's remaining credit (§10 check 3): total less earlier credits.
    const remaining = await calc(ctx, '$1::numeric - $2::numeric', [o.total, o.credited]);
    const over = await calc(ctx, '$1::numeric > $2::numeric', [r.total, remaining]);
    if (over === 'true')
      throw new CommandError(
        'validation',
        `The credit note ${r.total} exceeds the remaining credit ${remaining}`,
      );
    await syncInvoiceStatus(ctx, i.originalInvoiceId);
    await ctx.emit('ar.invoice.credited', { invoiceId: i.originalInvoiceId, creditNoteId: r.id });
    return r;
  },
});

/** Status follows the open balance: issued, partly paid or paid. */
async function syncInvoiceStatus(ctx: CommandContext, invoiceId: string) {
  const o = await one<{ outstanding: string; total: string; version: number; status: string }>(
    ctx,
    `select o.outstanding::text, o.total::text, i.version, i.status from ar.invoice_open o join ar.invoice i on i.company_id=o.company_id and i.id=o.invoice_id
      where o.company_id=$1 and o.invoice_id=$2`,
    [ctx.companyId, invoiceId],
  );
  const status = Number(o.outstanding) === 0 ? 'paid' : o.outstanding === o.total ? 'issued' : 'partly_paid';
  if (status !== o.status && o.status !== 'written_off')
    await ctx.updateWithVersion('ar.invoice', invoiceId, o.version, { status });
}

export const recordReceipt = defineCommand({
  name: 'ar.receipt.record',
  permission: 'ar.receipt.create',
  schema: z.object({
    customerId: uuid,
    receiptDate: iso,
    amount: money,
    currency: z.string().length(3),
    method: z.enum(['cash', 'bank_transfer', 'cheque', 'card', 'other']),
    cashAccountId: uuid,
    reference: z.string().optional(),
  }),
  async handler(ctx, i) {
    if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    const fx = await documentRate(ctx, i.currency, i.receiptDate);
    const baseDec = await decimalsOf(ctx, fx.base);
    const baseAmount = await baseOf(ctx, i.amount, fx.rate, baseDec);
    const number = await draw(ctx, SERIES.receipt, i.receiptDate);
    const r = await one<{ id: string }>(
      ctx,
      `insert into ar.receipt (company_id, number, customer_id, receipt_date, amount, currency, rate_to_base, rate_date, rate_source, base_amount, method, cash_account_id, reference)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning id`,
      [
        ctx.companyId,
        number,
        i.customerId,
        i.receiptDate,
        i.amount,
        i.currency,
        fx.rate,
        fx.date,
        fx.source,
        baseAmount,
        i.method,
        i.cashAccountId,
        i.reference ?? null,
      ],
    );
    const common = {
      currency: i.currency,
      amountTx: i.amount,
      rateToBase: fx.rate,
      rateDate: fx.date,
      rateSource: fx.source,
    };
    const entryId = await postEntry(ctx, {
      journalType: 'receipts',
      entryDate: i.receiptDate,
      group: 'ar',
      sourceType: 'ar.receipt',
      sourceId: r.id,
      memo: `Receipt ${number}`,
      lines: [
        { accountId: i.cashAccountId, debit: baseAmount, ...common, description: i.reference },
        {
          accountId: await resolve(ctx, 'ar.receipt.recorded', 'receivable', i.receiptDate),
          credit: baseAmount,
          partyId: i.customerId,
          ...common,
          description: number,
        },
      ],
    });
    await rows(ctx, 'update ar.receipt set entry_id=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      r.id,
      entryId,
    ]);
    await ctx.emit('ar.receipt.recorded', { receiptId: r.id });
    return { id: r.id, number, entryId };
  },
});

/** Oldest-first suggestion for a receipt; the person decides what to allocate (ADR-0010). */
export async function suggestAllocation(ctx: CommandContext, receiptId: string) {
  const rc = await one<{ customer_id: string; currency: string; unallocated: string }>(
    ctx,
    `select r.customer_id, r.currency::text, o.unallocated::text from ar.receipt r join ar.receipt_open o on o.company_id=r.company_id and o.receipt_id=r.id where r.company_id=$1 and r.id=$2`,
    [ctx.companyId, receiptId],
  );
  const open = await rows<{ invoice_id: string; outstanding: string }>(
    ctx,
    `select invoice_id, outstanding::text from ar.invoice_open where company_id=$1 and customer_id=$2 and currency=$3 and outstanding > 0 order by due_date, issue_date, number`,
    [ctx.companyId, rc.customer_id, rc.currency],
  );
  let left = rc.unallocated;
  const out: Array<{ invoiceId: string; amount: string }> = [];
  for (const o of open) {
    if (Number(left) <= 0) break;
    const take = await calc(ctx, 'least($1::numeric, $2::numeric)', [left, o.outstanding]);
    out.push({ invoiceId: o.invoice_id, amount: take });
    left = await calc(ctx, '$1::numeric - $2::numeric', [left, take]);
  }
  return { suggestions: out, unallocatedAfter: left };
}

export const suggestAllocationCommand = defineCommand({
  name: 'ar.receipt.suggest_allocation',
  permission: 'ar.allocation.view',
  schema: z.object({ receiptId: uuid }),
  handler: (ctx, i) => suggestAllocation(ctx, i.receiptId),
});

export const allocateReceipt = defineCommand({
  name: 'ar.receipt.allocate',
  permission: 'ar.allocation.create',
  schema: z.object({
    receiptId: uuid,
    allocatedOn: iso,
    allocations: z.array(z.object({ invoiceId: uuid, amount: money })).min(1),
  }),
  async handler(ctx, i) {
    const rc = await one<{ customer_id: string; rate_to_base: string; currency: string; number: string }>(
      ctx,
      `select customer_id, rate_to_base::text, currency::text, number from ar.receipt where company_id=$1 and id=$2 and status='recorded'`,
      [ctx.companyId, i.receiptId],
    );
    const base = await baseCurrency(ctx);
    const baseDec = await decimalsOf(ctx, base);
    const made: string[] = [];
    for (const a of i.allocations) {
      const inv = await one<{ customer_id: string; rate_to_base: string; currency: string; version: number }>(
        ctx,
        `select customer_id, rate_to_base::text, currency::text, version from ar.invoice where company_id=$1 and id=$2 and kind <> 'credit_note'`,
        [ctx.companyId, a.invoiceId],
      );
      if (inv.customer_id !== rc.customer_id)
        throw new CommandError('validation', 'The receipt and the invoice belong to different customers');
      // Realised difference: the same amount at the receipt's rate and at the invoice's rate (§3.6).
      let diff = '0';
      if (rc.currency !== base)
        diff = await calc(ctx, 'round($1::numeric * ($2::numeric - $3::numeric), $4::int)', [
          a.amount,
          rc.rate_to_base,
          inv.rate_to_base,
          baseDec,
        ]);
      let entryId: string | null = null;
      if (Number(diff) !== 0) {
        const gain = Number(diff) > 0;
        const abs = await calc(ctx, 'abs($1::numeric)', [diff]);
        const rec = await resolve(ctx, 'ar.allocation.settled', 'receivable', i.allocatedOn);
        const fxa = await resolve(ctx, 'ar.allocation.settled', 'fx_realised', i.allocatedOn);
        entryId = await postEntry(ctx, {
          journalType: 'receipts',
          entryDate: i.allocatedOn,
          group: 'ar',
          sourceType: 'ar.allocation',
          sourceId: undefined,
          memo: `Realised exchange difference, receipt ${rc.number}`,
          lines: [
            {
              accountId: gain ? rec : fxa,
              debit: abs,
              partyId: rc.customer_id,
              description: 'Realised difference',
            },
            {
              accountId: gain ? fxa : rec,
              credit: abs,
              partyId: rc.customer_id,
              description: 'Realised difference',
            },
          ],
        });
      }
      const row = await one<{ id: string }>(
        ctx,
        `insert into ar.allocation (company_id, receipt_id, invoice_id, amount, allocated_on, realised_difference, entry_id) values ($1,$2,$3,$4,$5,$6,$7) returning id`,
        [ctx.companyId, i.receiptId, a.invoiceId, a.amount, i.allocatedOn, diff, entryId],
      ).catch((e) => {
        const err = e as { code?: string; message?: string };
        if (err.code === '23514') throw new CommandError('validation', err.message ?? 'Allocation refused');
        throw e;
      });
      made.push(row.id);
      await syncInvoiceStatus(ctx, a.invoiceId);
      await ctx.emit('ar.receipt.allocated', { receiptId: i.receiptId, invoiceId: a.invoiceId });
    }
    return { allocationIds: made };
  },
});

export const reverseReceipt = defineCommand({
  name: 'ar.receipt.reverse',
  permission: 'ar.receipt.reverse',
  schema: z.object({ receiptId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    const r = await one<{ entry_id: string; status: string; version: number }>(
      ctx,
      'select entry_id, status, version from ar.receipt where company_id=$1 and id=$2',
      [ctx.companyId, i.receiptId],
    );
    if (r.status === 'reversed') throw new CommandError('validation', 'The receipt is already reversed');
    // Allocations are switched off and their realised-difference entries reversed with it.
    const allocs = await rows<{ id: string; invoice_id: string; entry_id: string | null; version: number }>(
      ctx,
      'select id, invoice_id, entry_id, version from ar.allocation where company_id=$1 and receipt_id=$2 and active',
      [ctx.companyId, i.receiptId],
    );
    for (const a of allocs) {
      if (a.entry_id) await reverseEntry(ctx, a.entry_id, i.reason);
      await ctx.updateWithVersion('ar.allocation', a.id, a.version, { active: false });
    }
    const reversal = await reverseEntry(ctx, r.entry_id, i.reason);
    await ctx.updateWithVersion('ar.receipt', i.receiptId, r.version, {
      status: 'reversed',
      reversal_entry_id: reversal,
    });
    for (const a of allocs) await syncInvoiceStatus(ctx, a.invoice_id);
    await ctx.emit('ar.receipt.reversed', { receiptId: i.receiptId });
    return { reversalEntryId: reversal };
  },
});

// ===============================================================================================================
// Provisioning: the Algonova chart template, journal types, numbering, posting rules and dated settings (§3.1).
const CHART: Array<
  [string, string, string, 'asset' | 'liability' | 'equity' | 'income' | 'expense', string?, boolean?]
> = [
  ['1100', 'Cash on hand', 'النقدية بالصندوق', 'asset'],
  ['1110', 'Bank accounts', 'الحسابات البنكية', 'asset'],
  ['1200', 'Accounts receivable', 'ذمم العملاء المدينة', 'asset', 'ar', true],
  ['1300', 'Input VAT', 'ضريبة القيمة المضافة المدخلات', 'asset'],
  ['1400', 'Prepaid expenses', 'مصروفات مدفوعة مقدما', 'asset'],
  ['1500', 'Fixed assets', 'الأصول الثابتة', 'asset'],
  ['2100', 'Accounts payable', 'ذمم الموردين الدائنة', 'liability', 'ap', true],
  ['2200', 'Output VAT', 'ضريبة القيمة المضافة المخرجات', 'liability'],
  ['2300', 'Deferred revenue', 'إيرادات مؤجلة', 'liability'],
  ['3100', 'Capital', 'رأس المال', 'equity'],
  ['3200', 'Retained earnings', 'الأرباح المبقاة', 'equity'],
  ['4100', 'Conformity Advisory revenue', 'إيرادات الاستشارات المطابقة', 'income'],
  ['4200', 'Technology revenue', 'إيرادات التقنية', 'income'],
  ['4900', 'Realised exchange gain', 'أرباح فروق عملة محققة', 'income'],
  ['5100', 'Cost of services', 'تكلفة الخدمات', 'expense'],
  ['6100', 'Salaries', 'الرواتب', 'expense'],
  ['6200', 'Rent', 'الإيجار', 'expense'],
  ['6900', 'Rounding differences', 'فروق التقريب', 'expense'],
  ['6910', 'Realised exchange loss', 'خسائر فروق عملة محققة', 'expense'],
];

/** Gives a company the chart, journal types, series, posting rules, settings and two fiscal years. Safe to run again. */
export async function provisionFinance(
  admin: pg.Pool,
  companyId: string,
  fiscalYears = [2026, 2027],
): Promise<void> {
  const q = <T extends pg.QueryResultRow = pg.QueryResultRow>(sql: string, p: unknown[] = []) =>
    admin.query<T>(sql, p);
  for (const [code, en, ar, type, ctl, control] of CHART) {
    const g = await q<{ id: string }>(
      `insert into ledger.group_account (company_id, code, name_en, name_ar, type, source) values ($1,$2,$3,$4,$5,'seed')
       on conflict (company_id, code) do update set name_en = excluded.name_en returning id`,
      [companyId, code, en, ar, type],
    );
    await q(
      `insert into ledger.account (company_id, code, name_en, name_ar, type, normal_side, group_account_id, is_control, control_source, cash_flow_category, source)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,'seed') on conflict (company_id, code) do nothing`,
      [
        companyId,
        code,
        en,
        ar,
        type,
        type === 'asset' || type === 'expense' ? 'debit' : 'credit',
        g.rows[0]!.id,
        control ?? false,
        ctl ?? null,
        code.startsWith('11') ? 'cash' : 'operating',
      ],
    );
  }
  const series = [
    [SERIES.journal, 'JV', 'Journal entry', 'قيد يومية'],
    [SERIES.reversal, 'RV', 'Reversal entry', 'قيد عكسي'],
    [SERIES.invoice, 'INV', 'Invoice', 'فاتورة'],
    [SERIES.creditNote, 'CN', 'Credit note', 'إشعار دائن'],
    [SERIES.receipt, 'RCT', 'Receipt', 'سند قبض'],
  ] as const;
  for (const [key, prefix, en, ar] of series) {
    const ex = await q('select 1 from numbering.series where company_id=$1 and key=$2', [companyId, key]);
    if (ex.rows[0]) continue;
    const s = await q<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source)
       values ($1,$2,$2,$3,$4,'standard','create','company',true,'seed') returning id`,
      [companyId, key, en, ar],
    );
    await q(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01','{prefix}-{seq:6}',$3,'never','seed')`,
      [companyId, s.rows[0]!.id, prefix],
    );
  }
  for (const [key, en, ar, ser] of [
    ['general', 'General journal', 'يومية عامة', SERIES.journal],
    ['sales', 'Sales journal', 'يومية المبيعات', SERIES.journal],
    ['receipts', 'Receipts journal', 'يومية المقبوضات', SERIES.journal],
  ] as const)
    await q(
      `insert into ledger.journal_type (company_id, key, name_en, name_ar, series_key, source) values ($1,$2,$3,$4,$5,'seed') on conflict (company_id, key) do nothing`,
      [companyId, key, en, ar, ser],
    );
  const acc = async (code: string) =>
    (
      await q<{ id: string }>('select id from ledger.account where company_id=$1 and code=$2', [
        companyId,
        code,
      ])
    ).rows[0]!.id;
  const rules: Array<[string, string, string]> = [
    ['ar.invoice.issued', 'receivable', '1200'],
    ['ar.invoice.issued', 'income', '4100'],
    ['ar.invoice.issued', 'tax_output', '2200'],
    ['ar.receipt.recorded', 'receivable', '1200'],
    ['ar.allocation.settled', 'receivable', '1200'],
    ['ar.allocation.settled', 'fx_realised', '4900'],
    ['ledger.entry', 'rounding', '6900'],
  ];
  for (const [event, role, code] of rules) {
    const a = await acc(code);
    await q(
      `insert into ledger.posting_rule (company_id, event, role, account_id, source_ref, source)
       select $1,$2,$3,$4,'Algonova chart template','seed' where not exists (select 1 from ledger.posting_rule where company_id=$1 and event=$2 and role=$3 and tax_code is null and business_line_id is null)`,
      [companyId, event, role, a],
    );
  }
  for (const [key, value, src] of [
    ['rounding_tolerance', '0.05', 'Algonova chart template default'],
    ['manual_journal_threshold', '50000', 'Algonova default; the finance manager approves above it'],
    ['attachment_threshold', '10000', 'Algonova default'],
  ] as const)
    await q(
      `insert into ledger.setting (company_id, key, value, valid_from, source_ref, source)
       select $1,$2::text,$3::numeric,date '2026-01-01',$4,'seed' where not exists (select 1 from ledger.setting where company_id=$1 and key=$2)`,
      [companyId, key, value, src],
    );
  for (const y of fiscalYears)
    for (let m = 1; m <= 12; m++)
      await q(
        `insert into ledger.period (company_id, fiscal_year, no, starts_on, ends_on, source)
         values ($1,$2,$3, make_date($2,$3,1), (make_date($2,$3,1) + interval '1 month - 1 day')::date, 'seed') on conflict (company_id, fiscal_year, no) do nothing`,
        [companyId, y, m],
      );
}

export { today };
export * from './entities';
export * from './workspace';
