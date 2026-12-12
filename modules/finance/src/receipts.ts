import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import {
  SERIES,
  baseCurrency,
  baseOf,
  calc,
  decimalsOf,
  documentRate,
  draw,
  iso,
  money,
  postEntry,
  resolve,
  reverseEntry,
  uuid,
} from './posting';

// Receipts and allocation (invoicing-and-receivables.md §3.3–§3.6).

/** Status follows the open balance: issued, partly paid or paid. */
export async function syncInvoiceStatus(ctx: CommandContext, invoiceId: string) {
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

const receiveMoneyInput = z.object({
  customerId: uuid,
  receiptDate: iso,
  amount: money,
  currency: z.string().length(3),
  method: z.enum(['cash', 'bank_transfer', 'cheque', 'card', 'other']),
  cashAccountId: uuid,
  reference: z.string().optional(),
});

/** Records money from a customer and posts it; used by the receipt command and by bank matching and cheques. */
export async function receiveMoney(ctx: CommandContext, i: z.infer<typeof receiveMoneyInput>) {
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
}

export const recordReceipt = defineCommand({
  name: 'ar.receipt.record',
  permission: 'ar.receipt.create',
  schema: receiveMoneyInput,
  handler: receiveMoney,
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

const allocateInput = z.object({
  receiptId: uuid,
  allocatedOn: iso,
  allocations: z.array(z.object({ invoiceId: uuid, amount: money })).min(1),
});

/** Allocates a receipt to invoices of the same customer and currency, posting any realised difference. */
export async function allocate(ctx: CommandContext, i: z.infer<typeof allocateInput>) {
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
}

export const allocateReceipt = defineCommand({
  name: 'ar.receipt.allocate',
  permission: 'ar.allocation.create',
  schema: allocateInput,
  handler: allocate,
});

const undoReceiptInput = z.object({ receiptId: uuid, reason: z.string().min(3) });

/** Reverses a receipt with its allocations, which reopens the invoices. */
export async function undoReceipt(ctx: CommandContext, i: z.infer<typeof undoReceiptInput>) {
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
}

export const reverseReceipt = defineCommand({
  name: 'ar.receipt.reverse',
  permission: 'ar.receipt.reverse',
  schema: undoReceiptInput,
  handler: undoReceipt,
});
