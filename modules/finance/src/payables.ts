import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import { controlBudget, spendBudgetExceptions, type BudgetWarning } from './budgets';
import {
  SERIES,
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
  type PostLine,
} from './posting';

// Payables, first slice (payables.md §3.1–§3.4, §4, §10 checks 1, 7 and 9). Deferred to a later part: payment runs
// and bank files, withholding tax, expense claims, custody and petty cash, corporate cards, the supplier bank-detail
// second approval, the client re-charge link, and the phase 04 interim-expense handover.

export async function requireSupplier(ctx: CommandContext, partyId: string) {
  const role = await rows<{ status: string; blocks: string[] }>(
    ctx,
    "select status, blocks from masterdata.party_role where company_id=$1 and party_id=$2 and role='supplier' and active",
    [ctx.companyId, partyId],
  );
  const r = role[0];
  if (!r) throw new CommandError('validation', 'The party is not a supplier');
  if (r.status !== 'active') throw new CommandError('validation', 'The supplier is not active');
  if (r.blocks.includes('posting'))
    throw new CommandError('validation', 'The supplier is blocked for posting');
}

export const billLine = z.object({
  description: z.string().min(1),
  accountId: uuid,
  quantity: money.default('1'),
  unitPrice: money,
  discount: money.default('0'),
  taxCode: z.string().min(1),
  businessLineId: uuid.optional(),
  costCentreId: uuid.optional(),
});

export interface Computed {
  lineNet: string;
  taxRate: string;
  taxAmount: string;
}

/** The purchase side of computeLine (index.ts): rejects a sale-only tax code (§3.1 step 2). */
export async function computePurchaseLine(
  ctx: CommandContext,
  l: z.infer<typeof billLine>,
  on: string,
  dec: number,
): Promise<Computed> {
  const rate = await rows<{ r: string | null; direction: string }>(
    ctx,
    'select tax.rate_on($1, $2::date)::text as r, (select direction from tax.tax_code where key = $1) as direction',
    [l.taxCode, on],
  );
  if (!rate[0]?.direction) throw new CommandError('validation', `Unknown tax code ${l.taxCode}`);
  if (rate[0].direction === 'sale')
    throw new CommandError('validation', `Tax code ${l.taxCode} is for sales`);
  if (rate[0].r === null)
    throw new CommandError('validation', `Tax code ${l.taxCode} has no approved rate on ${on}`);
  const net = await calc(ctx, 'round(greatest($1::numeric * $2::numeric - $3::numeric, 0), $4::int)', [
    l.quantity,
    l.unitPrice,
    l.discount,
    dec,
  ]);
  const tax = await calc(ctx, 'round($1::numeric * $2::numeric / 100, $3::int)', [net, rate[0].r, dec]);
  return { lineNet: net, taxRate: rate[0].r, taxAmount: tax };
}

async function postBill(
  ctx: CommandContext,
  b: {
    id: string;
    kind: 'bill' | 'credit_note';
    supplierId: string;
    businessLineId?: string;
    invoiceDate: string;
    currency: string;
    rate: string;
    rateDate: string;
    rateSource: string;
    number: string;
  },
  lines: Array<z.infer<typeof billLine> & Computed>,
  baseDec: number,
) {
  const event = 'ap.bill.posted';
  const credit = b.kind === 'credit_note'; // a bill credits payable; its credit note debits payable (the mirror of ar).
  const ledgerLines: PostLine[] = [];
  const taxByCode = new Map<string, { tx: string; base: string }>();
  let payableBase = '0';
  let payableTx = '0';
  for (const l of lines) {
    const bl = l.businessLineId ?? b.businessLineId;
    const lineBase = await baseOf(ctx, l.lineNet, b.rate, baseDec);
    ledgerLines.push({
      accountId: l.accountId,
      ...(credit ? { credit: lineBase } : { debit: lineBase }),
      currency: b.currency,
      amountTx: l.lineNet,
      rateToBase: b.rate,
      rateDate: b.rateDate,
      rateSource: b.rateSource,
      businessLineId: bl,
      costCentreId: l.costCentreId,
      partyId: b.supplierId,
      taxCode: l.taxCode,
      description: l.description,
    });
    payableBase = await calc(ctx, '$1::numeric + $2::numeric', [payableBase, lineBase]);
    payableTx = await calc(ctx, '$1::numeric + $2::numeric', [payableTx, l.lineNet]);
    if (l.taxAmount !== '0' && Number(l.taxAmount) > 0) {
      const t = taxByCode.get(l.taxCode) ?? { tx: '0', base: '0' };
      t.tx = await calc(ctx, '$1::numeric + $2::numeric', [t.tx, l.taxAmount]);
      t.base = await calc(ctx, '$1::numeric + $2::numeric', [
        t.base,
        await baseOf(ctx, l.taxAmount, b.rate, baseDec),
      ]);
      taxByCode.set(l.taxCode, t);
    }
  }
  for (const [code, t] of taxByCode) {
    ledgerLines.push({
      accountId: await resolve(ctx, event, 'tax_input', b.invoiceDate, code),
      ...(credit ? { credit: t.base } : { debit: t.base }),
      currency: b.currency,
      amountTx: t.tx,
      rateToBase: b.rate,
      rateDate: b.rateDate,
      rateSource: b.rateSource,
      taxCode: code,
      partyId: b.supplierId,
      description: 'Input VAT',
    });
    payableBase = await calc(ctx, '$1::numeric + $2::numeric', [payableBase, t.base]);
    payableTx = await calc(ctx, '$1::numeric + $2::numeric', [payableTx, t.tx]);
  }
  ledgerLines.unshift({
    accountId: await resolve(ctx, event, 'payable', b.invoiceDate, undefined, b.businessLineId),
    ...(credit ? { debit: payableBase } : { credit: payableBase }),
    currency: b.currency,
    amountTx: payableTx,
    rateToBase: b.rate,
    rateDate: b.rateDate,
    rateSource: b.rateSource,
    partyId: b.supplierId,
    description: b.number,
  });
  const entryId = await postEntry(ctx, {
    journalType: 'purchases',
    entryDate: b.invoiceDate,
    group: 'ap',
    sourceType: 'ap.bill',
    sourceId: b.id,
    memo: `${credit ? 'Credit note' : 'Bill'} ${b.number}`,
    lines: ledgerLines,
  });
  return { entryId, baseTotal: payableBase };
}

export async function createBillDocument(
  ctx: CommandContext,
  i: {
    kind: 'bill' | 'credit_note';
    supplierId: string;
    invoiceDate: string;
    dueDate?: string;
    supplierInvoiceNo?: string;
    currency: string;
    businessLineId?: string;
    lines: Array<z.infer<typeof billLine>>;
    originalBillId?: string;
    memo?: string;
    /** Approved budget exceptions that let this bill through a blocking budget (budgets.md §3.3). */
    budgetExceptionIds?: string[];
    /** The expense claim this bill settles, so its own amount is not counted twice as a commitment. */
    claimId?: string;
  },
) {
  await requireSupplier(ctx, i.supplierId);
  // The duplicate check always blocks for now (§3.1 step 2, §10 check 1); a dated warn-vs-block setting is deferred.
  if (i.kind === 'bill' && i.supplierInvoiceNo) {
    const dupe = await rows(
      ctx,
      `select 1 from ap.bill where company_id=$1 and supplier_id=$2 and supplier_invoice_no=$3 and status<>'cancelled' and active`,
      [ctx.companyId, i.supplierId, i.supplierInvoiceNo],
    );
    if (dupe.length)
      throw new CommandError(
        'validation',
        'A bill with this invoice number already exists for this supplier',
      );
  }
  const dec = await decimalsOf(ctx, i.currency);
  const fx = await documentRate(ctx, i.currency, i.invoiceDate);
  const baseDec = await decimalsOf(ctx, fx.base);
  const computed: Array<z.infer<typeof billLine> & Computed> = [];
  let net = '0';
  let tax = '0';
  for (const l of i.lines) {
    const c = await computePurchaseLine(ctx, l, i.invoiceDate, dec);
    computed.push({ ...l, ...c });
    net = await calc(ctx, '$1::numeric + $2::numeric', [net, c.lineNet]);
    tax = await calc(ctx, '$1::numeric + $2::numeric', [tax, c.taxAmount]);
  }
  const total = await calc(ctx, '$1::numeric + $2::numeric', [net, tax]);
  if (Number(total) <= 0) throw new CommandError('validation', 'The document total must be above zero');
  // Due date from the supplier's payment terms; 30 days when none is set.
  const terms = await rows<{ days: number | null }>(
    ctx,
    `select pt.days::int as days from masterdata.party_role r join masterdata.payment_terms pt on pt.company_id=r.company_id and pt.id=r.payment_terms_id
      where r.company_id=$1 and r.party_id=$2 and r.role='supplier'`,
    [ctx.companyId, i.supplierId],
  );
  const due = i.dueDate ?? (await calc(ctx, '($1::date + $2::int)', [i.invoiceDate, terms[0]?.days ?? 30]));
  // Budget control at approval: warn shows the overspend, block refuses without an approved exception (budgets.md §3.3).
  let budget: { warnings: BudgetWarning[]; spend: string[] } = { warnings: [], spend: [] };
  if (i.kind === 'bill') {
    const controlled = [];
    for (const l of computed)
      controlled.push({
        accountId: l.accountId,
        costCentreId: l.costCentreId,
        businessLineId: l.businessLineId ?? i.businessLineId,
        amount: await baseOf(ctx, l.lineNet, fx.rate, baseDec),
      });
    budget = await controlBudget(ctx, {
      date: i.invoiceDate,
      lines: controlled,
      exceptionIds: i.budgetExceptionIds,
      excludeClaimId: i.claimId,
    });
  }
  const series = i.kind === 'credit_note' ? SERIES.billCreditNote : SERIES.bill;
  const number = await draw(ctx, series, i.invoiceDate);
  const bill = await one<{ id: string }>(
    ctx,
    `insert into ap.bill (company_id, number, supplier_id, kind, original_bill_id, supplier_invoice_no, invoice_date, due_date, currency, rate_to_base, rate_date, rate_source, net, tax, total, base_total, status, memo)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,1,'approved',$16) returning id`,
    [
      ctx.companyId,
      number,
      i.supplierId,
      i.kind,
      i.originalBillId ?? null,
      i.supplierInvoiceNo ?? null,
      i.invoiceDate,
      due,
      i.currency,
      fx.rate,
      fx.date,
      fx.source,
      net,
      tax,
      total,
      i.memo ?? null,
    ],
  );
  let n = 0;
  for (const l of computed)
    await rows(
      ctx,
      `insert into ap.bill_line (company_id, bill_id, line_no, description, account_id, quantity, unit_price, discount, net, tax_code, tax_rate, tax_amount, business_line_id, cost_centre_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
      [
        ctx.companyId,
        bill.id,
        ++n,
        l.description,
        l.accountId,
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
  const posted = await postBill(
    ctx,
    {
      id: bill.id,
      kind: i.kind,
      supplierId: i.supplierId,
      businessLineId: i.businessLineId,
      invoiceDate: i.invoiceDate,
      currency: i.currency,
      rate: fx.rate,
      rateDate: fx.date,
      rateSource: fx.source,
      number,
    },
    computed,
    baseDec,
  );
  // The document keeps what the ledger booked; the fill-once guard allows this single link while base_total is still a placeholder.
  await rows(ctx, 'update ap.bill set entry_id=$3, base_total=$4 where company_id=$1 and id=$2', [
    ctx.companyId,
    bill.id,
    posted.entryId,
    posted.baseTotal,
  ]);
  await spendBudgetExceptions(ctx, budget.spend, bill.id);
  return { id: bill.id, number, net, tax, total, entryId: posted.entryId, budgetWarnings: budget.warnings };
}

export const enterBill = defineCommand({
  name: 'ap.bill.enter',
  permission: 'ap.bill.create',
  schema: z.object({
    supplierId: uuid,
    invoiceDate: iso,
    dueDate: iso.optional(),
    supplierInvoiceNo: z.string().optional(),
    currency: z.string().length(3),
    businessLineId: uuid.optional(),
    memo: z.string().optional(),
    budgetExceptionIds: z.array(uuid).optional(),
    lines: z.array(billLine).min(1),
  }),
  async handler(ctx, i) {
    const r = await createBillDocument(ctx, { ...i, kind: 'bill' });
    await ctx.emit('ap.bill.entered', { billId: r.id });
    return r;
  },
});

export const issueBillCreditNote = defineCommand({
  name: 'ap.credit_note.issue',
  permission: 'ap.bill.create',
  schema: z.object({
    originalBillId: uuid,
    invoiceDate: iso,
    memo: z.string().min(3),
    lines: z.array(billLine).min(1),
  }),
  async handler(ctx, i) {
    const o = await one<{
      supplier_id: string;
      currency: string;
      business_line_id: string | null;
      outstanding: string;
      total: string;
      credited: string;
    }>(
      ctx,
      `select b.supplier_id, b.currency::text, null::uuid as business_line_id, o.outstanding::text, o.total::text, o.credited::text
         from ap.bill b join ap.bill_open o on o.company_id=b.company_id and o.bill_id=b.id
        where b.company_id=$1 and b.id=$2 and b.kind='bill'`,
      [ctx.companyId, i.originalBillId],
    );
    const r = await createBillDocument(ctx, {
      kind: 'credit_note',
      supplierId: o.supplier_id,
      invoiceDate: i.invoiceDate,
      dueDate: i.invoiceDate,
      currency: o.currency,
      businessLineId: o.business_line_id ?? undefined,
      originalBillId: i.originalBillId,
      memo: i.memo,
      lines: i.lines,
    });
    // A credit note cannot exceed the bill's remaining credit: total less earlier credits (mirrors ar).
    const remaining = await calc(ctx, '$1::numeric - $2::numeric', [o.total, o.credited]);
    const over = await calc(ctx, '$1::numeric > $2::numeric', [r.total, remaining]);
    if (over === 'true')
      throw new CommandError(
        'validation',
        `The credit note ${r.total} exceeds the remaining credit ${remaining}`,
      );
    await syncBillStatus(ctx, i.originalBillId);
    await ctx.emit('ap.credit_note.issued', { billId: r.id, originalBillId: i.originalBillId });
    return r;
  },
});

/** Status follows the open balance: approved, partly paid or paid (mirrors syncInvoiceStatus). */
export async function syncBillStatus(ctx: CommandContext, billId: string) {
  const o = await one<{ outstanding: string; total: string; version: number; status: string }>(
    ctx,
    `select o.outstanding::text, o.total::text, b.version, b.status from ap.bill_open o join ap.bill b on b.company_id=o.company_id and b.id=o.bill_id
      where o.company_id=$1 and o.bill_id=$2`,
    [ctx.companyId, billId],
  );
  const status =
    Number(o.outstanding) === 0 ? 'paid' : o.outstanding === o.total ? 'approved' : 'partly_paid';
  if (status !== o.status && o.status !== 'written_off')
    await ctx.updateWithVersion('ap.bill', billId, o.version, { status });
}

const payMoneyInput = z.object({
  supplierId: uuid,
  paymentDate: iso,
  amount: money,
  currency: z.string().length(3),
  method: z.enum(['cash', 'bank_transfer', 'cheque', 'card', 'other']),
  bankAccountId: uuid,
  reference: z.string().optional(),
});

/** Records money paid to a supplier and posts it (payables.md §3.3, mirrors ar's receiveMoney). */
export async function payMoney(ctx: CommandContext, i: z.infer<typeof payMoneyInput>) {
  if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
  await requireSupplier(ctx, i.supplierId);
  const fx = await documentRate(ctx, i.currency, i.paymentDate);
  const baseDec = await decimalsOf(ctx, fx.base);
  const baseAmount = await baseOf(ctx, i.amount, fx.rate, baseDec);
  const number = await draw(ctx, SERIES.payment, i.paymentDate);
  const p = await one<{ id: string }>(
    ctx,
    `insert into ap.payment (company_id, number, supplier_id, payment_date, amount, currency, rate_to_base, rate_date, rate_source, base_amount, method, bank_account_id, reference)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning id`,
    [
      ctx.companyId,
      number,
      i.supplierId,
      i.paymentDate,
      i.amount,
      i.currency,
      fx.rate,
      fx.date,
      fx.source,
      baseAmount,
      i.method,
      i.bankAccountId,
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
    journalType: 'payments',
    entryDate: i.paymentDate,
    group: 'ap',
    sourceType: 'ap.payment',
    sourceId: p.id,
    memo: `Payment ${number}`,
    lines: [
      {
        accountId: await resolve(ctx, 'ap.payment.recorded', 'payable', i.paymentDate),
        debit: baseAmount,
        partyId: i.supplierId,
        ...common,
        description: number,
      },
      { accountId: i.bankAccountId, credit: baseAmount, ...common, description: i.reference },
    ],
  });
  await rows(ctx, 'update ap.payment set entry_id=$3 where company_id=$1 and id=$2', [
    ctx.companyId,
    p.id,
    entryId,
  ]);
  await ctx.emit('ap.payment.recorded', { paymentId: p.id });
  return { id: p.id, number, entryId };
}

export const recordPayment = defineCommand({
  name: 'ap.payment.record',
  permission: 'ap.payment.create',
  schema: payMoneyInput,
  handler: payMoney,
});

/** Oldest-first suggestion for a payment; the person decides what to allocate (mirrors ar's suggestAllocation). */
export async function suggestBillAllocation(ctx: CommandContext, paymentId: string) {
  const p = await one<{ supplier_id: string; currency: string; unallocated: string }>(
    ctx,
    `select p.supplier_id, p.currency::text, o.unallocated::text from ap.payment p join ap.payment_open o on o.company_id=p.company_id and o.payment_id=p.id where p.company_id=$1 and p.id=$2`,
    [ctx.companyId, paymentId],
  );
  const open = await rows<{ bill_id: string; outstanding: string }>(
    ctx,
    `select bill_id, outstanding::text from ap.bill_open where company_id=$1 and supplier_id=$2 and currency=$3 and outstanding > 0 order by due_date, invoice_date, number`,
    [ctx.companyId, p.supplier_id, p.currency],
  );
  let left = p.unallocated;
  const out: Array<{ billId: string; amount: string }> = [];
  for (const o of open) {
    if (Number(left) <= 0) break;
    const take = await calc(ctx, 'least($1::numeric, $2::numeric)', [left, o.outstanding]);
    out.push({ billId: o.bill_id, amount: take });
    left = await calc(ctx, '$1::numeric - $2::numeric', [left, take]);
  }
  return { suggestions: out, unallocatedAfter: left };
}

export const suggestBillAllocationCommand = defineCommand({
  name: 'ap.payment.suggest_allocation',
  permission: 'ap.allocation.view',
  schema: z.object({ paymentId: uuid }),
  handler: (ctx, i) => suggestBillAllocation(ctx, i.paymentId),
});

const allocateBillInput = z.object({
  paymentId: uuid,
  allocatedOn: iso,
  allocations: z.array(z.object({ billId: uuid, amount: money })).min(1),
});

/**
 * Allocates a payment to bills of the same supplier and currency (mirrors ar's allocate). Cross-currency allocation
 * and its realised exchange difference are deferred to a later part; same-currency allocation covers the common case.
 */
export async function allocateBill(ctx: CommandContext, i: z.infer<typeof allocateBillInput>) {
  const p = await one<{ supplier_id: string; currency: string; number: string }>(
    ctx,
    `select supplier_id, currency::text, number from ap.payment where company_id=$1 and id=$2 and status='recorded'`,
    [ctx.companyId, i.paymentId],
  );
  const made: string[] = [];
  for (const a of i.allocations) {
    const bill = await one<{ supplier_id: string; currency: string }>(
      ctx,
      `select supplier_id, currency::text from ap.bill where company_id=$1 and id=$2 and kind <> 'credit_note'`,
      [ctx.companyId, a.billId],
    );
    if (bill.supplier_id !== p.supplier_id)
      throw new CommandError('validation', 'The payment and the bill belong to different suppliers');
    if (bill.currency !== p.currency)
      throw new CommandError(
        'validation',
        'Cross-currency allocation is not built yet; pay in the bill currency',
      );
    const row = await one<{ id: string }>(
      ctx,
      `insert into ap.allocation (company_id, payment_id, bill_id, amount, allocated_on) values ($1,$2,$3,$4,$5) returning id`,
      [ctx.companyId, i.paymentId, a.billId, a.amount, i.allocatedOn],
    ).catch((e) => {
      const err = e as { code?: string; message?: string };
      if (err.code === '23514') throw new CommandError('validation', err.message ?? 'Allocation refused');
      throw e;
    });
    made.push(row.id);
    await syncBillStatus(ctx, a.billId);
    await ctx.emit('ap.payment.allocated', { paymentId: i.paymentId, billId: a.billId });
  }
  return { allocationIds: made };
}

export const allocatePayment = defineCommand({
  name: 'ap.payment.allocate',
  permission: 'ap.allocation.create',
  schema: allocateBillInput,
  handler: allocateBill,
});

const undoPaymentInput = z.object({ paymentId: uuid, reason: z.string().min(3) });

/** Reverses a payment with its allocations, which reopens the bills (mirrors ar's undoReceipt). */
export async function undoPayment(ctx: CommandContext, i: z.infer<typeof undoPaymentInput>) {
  const p = await one<{ entry_id: string; status: string; version: number }>(
    ctx,
    'select entry_id, status, version from ap.payment where company_id=$1 and id=$2',
    [ctx.companyId, i.paymentId],
  );
  if (p.status === 'reversed') throw new CommandError('validation', 'The payment is already reversed');
  const allocs = await rows<{ id: string; bill_id: string; version: number }>(
    ctx,
    'select id, bill_id, version from ap.allocation where company_id=$1 and payment_id=$2 and active',
    [ctx.companyId, i.paymentId],
  );
  for (const a of allocs) await ctx.updateWithVersion('ap.allocation', a.id, a.version, { active: false });
  const reversal = await reverseEntry(ctx, p.entry_id, i.reason);
  await ctx.updateWithVersion('ap.payment', i.paymentId, p.version, {
    status: 'reversed',
    reversal_entry_id: reversal,
  });
  for (const a of allocs) await syncBillStatus(ctx, a.bill_id);
  await ctx.emit('ap.payment.reversed', { paymentId: i.paymentId });
  return { reversalEntryId: reversal };
}

export const reversePayment = defineCommand({
  name: 'ap.payment.reverse',
  permission: 'ap.payment.reverse',
  schema: undoPaymentInput,
  handler: undoPayment,
});
