import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { randomUUID } from 'node:crypto';
import { z } from 'zod';
import { allocateBill, computePurchaseLine, createBillDocument, payMoney, requireSupplier } from './payables';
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
  requireRight,
  uuid,
} from './posting';

// Custody and petty cash (payables.md §3.5, §5 rule 4) and expense claims (§3.4, §10 checks 5 and 6). Funding is a
// ledger transfer into the holder's cash account; a spend is recorded with proof and posts nothing until it is settled;
// settlement turns the spends into a claim; an approved claim becomes one bill to the employee as a supplier party,
// and a custody claim is paid out of the cash account at once. Not built: counts at close, the dated receipt limit and
// over-policy flags, the line-manager lookup, own-claims scoping and the workflow-engine approval scenario.

const asValidation = (message: string) => (e: unknown) => {
  if ((e as { code?: string }).code === '23514') throw new CommandError('validation', message);
  throw e;
};

interface Custody extends Record<string, unknown> {
  id: string;
  employee_party_id: string;
  cash_account_id: string;
  currency: string;
  limit_amount: string;
  balance: string;
  state: string;
  ledger_account_id: string;
}

const custodyOf = async (ctx: CommandContext, id: string) => {
  const c = await one<Custody>(
    ctx,
    `select c.id, c.employee_party_id, c.cash_account_id, c.currency::text, c.limit_amount::text, c.balance::text, c.state,
            a.ledger_account_id
       from ap.custody_account c join bank.account a on a.company_id=c.company_id and a.id=c.cash_account_id
      where c.company_id=$1 and c.id=$2 and c.active`,
    [ctx.companyId, id],
  );
  if (c.state !== 'active') throw new CommandError('validation', 'The custody account is closed');
  return c;
};

const accountOf = async (ctx: CommandContext, id: string, currency: string) => {
  const a = await one<{ id: string; currency: string; ledger_account_id: string; state: string }>(
    ctx,
    'select id, currency::text, ledger_account_id, state from bank.account where company_id=$1 and id=$2',
    [ctx.companyId, id],
  );
  if (a.state !== 'active') throw new CommandError('validation', 'The account is closed');
  if (a.currency !== currency)
    throw new CommandError(
      'validation',
      `Use an account in ${currency}, the currency of the custody account`,
    );
  return a;
};

export const createCustodyAccount = defineCommand({
  name: 'ap.custody_account.create',
  permission: 'ap.custody_account.create',
  schema: z.object({ employeeId: uuid, cashAccountId: uuid, limit: money }),
  async handler(ctx, i) {
    if (Number(i.limit) <= 0) throw new CommandError('validation', 'The limit must be above zero');
    const role = await rows(
      ctx,
      "select 1 from masterdata.party_role where company_id=$1 and party_id=$2 and role='employee' and active",
      [ctx.companyId, i.employeeId],
    );
    if (!role.length) throw new CommandError('validation', 'The party is not an employee');
    const cash = await one<{ kind: string; state: string; currency: string }>(
      ctx,
      'select kind, state, currency::text from bank.account where company_id=$1 and id=$2',
      [ctx.companyId, i.cashAccountId],
    );
    if (cash.kind !== 'cash' || cash.state !== 'active')
      throw new CommandError('validation', 'A custody account is held in an open cash account');
    const r = await one<{ id: string }>(
      ctx,
      `insert into ap.custody_account (company_id, employee_party_id, cash_account_id, currency, limit_amount)
       values ($1,$2,$3,$4,$5) returning id`,
      [ctx.companyId, i.employeeId, i.cashAccountId, cash.currency, i.limit],
    ).catch((e) => {
      if ((e as { code?: string }).code === '23505')
        throw new CommandError(
          'validation',
          'The employee or the cash account already has a custody account',
        );
      throw e;
    });
    return { id: r.id };
  },
});

interface Txn {
  custodyId: string;
  kind: 'fund' | 'spend' | 'settle' | 'adjust';
  on: string;
  amount: string;
  delta: string;
  description: string;
  entryId?: string;
  spend?: {
    accountId: string;
    net: string;
    taxCode: string;
    taxRate: string;
    taxAmount: string;
    proofRef: string;
    businessLineId?: string;
    costCentreId?: string;
  };
  claimId?: string;
}

/** The only way a custody transaction is written; the balance follows by trigger and is kept inside 0..limit. */
async function insertTxn(ctx: CommandContext, t: Txn & { id?: string }) {
  const id = t.id ?? randomUUID();
  await rows(
    ctx,
    `insert into ap.custody_txn (id, company_id, custody_id, kind, txn_date, amount, delta, description, entry_id, claim_id,
                                expense_account_id, net, tax_code, tax_rate, tax_amount, proof_ref, business_line_id, cost_centre_id)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)`,
    [
      id,
      ctx.companyId,
      t.custodyId,
      t.kind,
      t.on,
      t.amount,
      t.delta,
      t.description,
      t.entryId ?? null,
      t.claimId ?? null,
      t.spend?.accountId ?? null,
      t.spend?.net ?? null,
      t.spend?.taxCode ?? null,
      t.spend?.taxRate ?? null,
      t.spend?.taxAmount ?? null,
      t.spend?.proofRef ?? null,
      t.spend?.businessLineId ?? null,
      t.spend?.costCentreId ?? null,
    ],
  ).catch(asValidation('The custody balance must stay between zero and its limit'));
  return id;
}

/** Moves cash between the holder's cash account and another account of the books, one balanced entry. */
async function moveCash(
  ctx: CommandContext,
  p: { txnId: string; from: string; to: string; currency: string; on: string; amount: string; memo: string },
) {
  const fx = await documentRate(ctx, p.currency, p.on);
  const base = await baseOf(ctx, p.amount, fx.rate, await decimalsOf(ctx, fx.base));
  const common = {
    currency: p.currency,
    amountTx: p.amount,
    rateToBase: fx.rate,
    rateDate: fx.date,
    rateSource: fx.source,
  };
  return postEntry(ctx, {
    journalType: 'bank',
    entryDate: p.on,
    group: 'banks',
    sourceType: 'ap.custody_txn',
    sourceId: p.txnId,
    memo: p.memo,
    lines: [
      { accountId: p.to, debit: base, ...common },
      { accountId: p.from, credit: base, ...common },
    ],
  });
}

async function fund(
  ctx: CommandContext,
  c: Custody,
  i: { fundedOn: string; amount: string; fromAccountId: string },
) {
  if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
  const room = await calc(ctx, '$1::numeric - $2::numeric', [c.limit_amount, c.balance]);
  if ((await calc(ctx, '$1::numeric > $2::numeric', [i.amount, room])) === 'true')
    throw new CommandError('validation', `The custody limit ${c.limit_amount} allows at most ${room} more`);
  const from = await accountOf(ctx, i.fromAccountId, c.currency);
  const txnId = randomUUID();
  const entryId = await moveCash(ctx, {
    txnId,
    from: from.ledger_account_id,
    to: c.ledger_account_id,
    currency: c.currency,
    on: i.fundedOn,
    amount: i.amount,
    memo: 'Custody funding',
  });
  await insertTxn(ctx, {
    id: txnId,
    custodyId: c.id,
    kind: 'fund',
    on: i.fundedOn,
    amount: i.amount,
    delta: i.amount,
    description: 'Funding',
    entryId,
  });
  await ctx.emit('ap.custody.funded', { custodyId: c.id, txnId });
  return { txnId, entryId };
}

export const fundCustody = defineCommand({
  name: 'ap.custody.fund',
  permission: 'ap.custody_account.fund',
  schema: z.object({ custodyId: uuid, fundedOn: iso, amount: money, fromAccountId: uuid }),
  async handler(ctx, i) {
    return fund(ctx, await custodyOf(ctx, i.custodyId), i);
  },
});

export const spendCustody = defineCommand({
  name: 'ap.custody.spend',
  permission: 'ap.custody_account.spend',
  schema: z.object({
    custodyId: uuid,
    spentOn: iso,
    description: z.string().trim().min(1),
    expenseAccountId: uuid,
    /** The amount before tax; the tax code gives the tax. */
    net: money,
    taxCode: z.string().min(1),
    /** The receipt, as an attachment id or a receipt number. A spend without proof is refused. */
    proofRef: z.string().trim().min(1),
    businessLineId: uuid.optional(),
    costCentreId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const c = await custodyOf(ctx, i.custodyId);
    const dec = await decimalsOf(ctx, c.currency);
    const l = await computePurchaseLine(
      ctx,
      {
        description: i.description,
        accountId: i.expenseAccountId,
        quantity: '1',
        unitPrice: i.net,
        discount: '0',
        taxCode: i.taxCode,
      },
      i.spentOn,
      dec,
    );
    if (Number(l.lineNet) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    const gross = await calc(ctx, '$1::numeric + $2::numeric', [l.lineNet, l.taxAmount]);
    // §10 check 6: a spend beyond the balance is refused until the account is topped up.
    if ((await calc(ctx, '$1::numeric > $2::numeric', [gross, c.balance])) === 'true')
      throw new CommandError(
        'validation',
        `The spend ${gross} is beyond the custody balance ${c.balance}; top up first`,
      );
    const txnId = await insertTxn(ctx, {
      custodyId: c.id,
      kind: 'spend',
      on: i.spentOn,
      amount: gross,
      delta: `-${gross}`,
      description: i.description,
      spend: {
        accountId: i.expenseAccountId,
        net: l.lineNet,
        taxCode: i.taxCode,
        taxRate: l.taxRate,
        taxAmount: l.taxAmount,
        proofRef: i.proofRef,
        businessLineId: i.businessLineId,
        costCentreId: i.costCentreId,
      },
    });
    return { txnId, amount: gross };
  },
});

// ===============================================================================================================
// Claims
interface ClaimLineInput {
  expenseDate: string;
  description: string;
  accountId: string;
  net: string;
  taxCode: string;
  taxRate: string;
  taxAmount: string;
  proofRef: string;
  businessLineId?: string;
  costCentreId?: string;
  projectId?: string;
  clientPartyId?: string;
  custodyTxnId?: string;
}

async function insertClaim(
  ctx: CommandContext,
  c: {
    employeeId: string;
    periodStart: string;
    periodEnd: string;
    currency: string;
    memo?: string;
    origin: 'manual' | 'custody';
    custodyId?: string;
    status: 'draft' | 'submitted';
    lines: ClaimLineInput[];
  },
) {
  if (c.periodEnd < c.periodStart) throw new CommandError('validation', 'The period ends before it starts');
  let net = '0';
  let tax = '0';
  for (const l of c.lines) {
    net = await calc(ctx, '$1::numeric + $2::numeric', [net, l.net]);
    tax = await calc(ctx, '$1::numeric + $2::numeric', [tax, l.taxAmount]);
  }
  const total = await calc(ctx, '$1::numeric + $2::numeric', [net, tax]);
  if (Number(total) <= 0) throw new CommandError('validation', 'The claim total must be above zero');
  const number = await draw(ctx, SERIES.claim, c.periodEnd);
  const claim = await one<{ id: string }>(
    ctx,
    `insert into ap.claim (company_id, number, employee_party_id, period_start, period_end, currency, net, tax, total, origin, custody_id, status, memo, submitted_at)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13, case when $12 = 'submitted' then now() end) returning id`,
    [
      ctx.companyId,
      number,
      c.employeeId,
      c.periodStart,
      c.periodEnd,
      c.currency,
      net,
      tax,
      total,
      c.origin,
      c.custodyId ?? null,
      c.status,
      c.memo ?? null,
    ],
  );
  let n = 0;
  for (const l of c.lines)
    await rows(
      ctx,
      `insert into ap.claim_line (company_id, claim_id, line_no, expense_date, description, account_id, net, tax_code, tax_rate, tax_amount, proof_ref,
                                  business_line_id, cost_centre_id, project_id, client_party_id, custody_txn_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)`,
      [
        ctx.companyId,
        claim.id,
        ++n,
        l.expenseDate,
        l.description,
        l.accountId,
        l.net,
        l.taxCode,
        l.taxRate,
        l.taxAmount,
        l.proofRef,
        l.businessLineId ?? null,
        l.costCentreId ?? null,
        l.projectId ?? null,
        l.clientPartyId ?? null,
        l.custodyTxnId ?? null,
      ],
    );
  return { id: claim.id, number, net, tax, total };
}

export const createClaim = defineCommand({
  name: 'ap.claim.create',
  permission: 'ap.claim.create',
  schema: z.object({
    employeeId: uuid,
    periodStart: iso,
    periodEnd: iso,
    currency: z.string().length(3),
    memo: z.string().optional(),
    lines: z
      .array(
        z.object({
          expenseDate: iso,
          description: z.string().trim().min(1),
          accountId: uuid,
          /** The amount before tax; the tax code gives the tax. */
          net: money,
          taxCode: z.string().min(1),
          /** The receipt, as an attachment id or a receipt number. */
          proofRef: z.string().trim().min(1),
          businessLineId: uuid.optional(),
          costCentreId: uuid.optional(),
          projectId: uuid.optional(),
          /** Set when the cost is for a client and may be re-charged. */
          clientPartyId: uuid.optional(),
        }),
      )
      .min(1),
  }),
  async handler(ctx, i) {
    await requireSupplier(ctx, i.employeeId); // an employee is paid as a supplier party (payables.md §3.4)
    const dec = await decimalsOf(ctx, i.currency);
    const lines: ClaimLineInput[] = [];
    for (const l of i.lines) {
      const c = await computePurchaseLine(
        ctx,
        {
          description: l.description,
          accountId: l.accountId,
          quantity: '1',
          unitPrice: l.net,
          discount: '0',
          taxCode: l.taxCode,
        },
        l.expenseDate,
        dec,
      );
      if (Number(c.lineNet) <= 0)
        throw new CommandError('validation', 'Every line needs an amount above zero');
      lines.push({ ...l, net: c.lineNet, taxRate: c.taxRate, taxAmount: c.taxAmount });
    }
    return insertClaim(ctx, { ...i, origin: 'manual', status: 'draft', lines });
  },
});

interface Claim extends Record<string, unknown> {
  id: string;
  number: string;
  employee_party_id: string;
  currency: string;
  total: string;
  status: string;
  origin: string;
  custody_id: string | null;
  version: number;
}

const claimOf = (ctx: CommandContext, id: string) =>
  one<Claim>(
    ctx,
    `select id, number, employee_party_id, currency::text, total::text, status, origin, custody_id, version
       from ap.claim where company_id=$1 and id=$2 and active`,
    [ctx.companyId, id],
  );

export const submitClaim = defineCommand({
  name: 'ap.claim.submit',
  permission: 'ap.claim.edit',
  schema: z.object({ claimId: uuid }),
  async handler(ctx, i) {
    const c = await claimOf(ctx, i.claimId);
    if (c.status !== 'draft') throw new CommandError('validation', 'Only a draft claim can be submitted');
    await ctx.updateWithVersion('ap.claim', c.id, c.version, {
      status: 'submitted',
      submitted_at: new Date().toISOString(),
    });
    return { submitted: true };
  },
});

export const approveClaimAsManager = defineCommand({
  name: 'ap.claim.approve_manager',
  permission: 'ap.claim.approve_manager',
  schema: z.object({ claimId: uuid }),
  async handler(ctx, i) {
    const c = await claimOf(ctx, i.claimId);
    if (c.status !== 'submitted')
      throw new CommandError('validation', 'The claim is not waiting for its manager');
    await ctx.updateWithVersion('ap.claim', c.id, c.version, {
      status: 'manager_approved',
      manager_approved_by: ctx.actor.userId,
      manager_approved_at: new Date().toISOString(),
    });
    return { approved: true };
  },
});

/** Gives a custody claim's spends back to the holder to settle again. */
const releaseSpends = (ctx: CommandContext, claimId: string) =>
  rows(ctx, 'update ap.custody_txn set claim_id = null where company_id=$1 and claim_id=$2 and kind=$3', [
    ctx.companyId,
    claimId,
    'spend',
  ]);

export const rejectClaim = defineCommand({
  name: 'ap.claim.reject',
  permission: 'ap.claim.edit',
  schema: z.object({ claimId: uuid, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const c = await claimOf(ctx, i.claimId);
    if (c.status === 'submitted')
      await requireRight(ctx, 'ap.claim.approve_manager', 'Rejecting at the manager step');
    else if (c.status === 'manager_approved')
      await requireRight(ctx, 'ap.claim.approve_finance', 'Rejecting at the finance step');
    else throw new CommandError('validation', 'Only a claim waiting for approval can be rejected');
    await ctx.updateWithVersion('ap.claim', c.id, c.version, {
      status: 'rejected',
      decision_reason: i.reason,
    });
    await releaseSpends(ctx, c.id);
    return { rejected: true };
  },
});

export const cancelClaim = defineCommand({
  name: 'ap.claim.cancel',
  permission: 'ap.claim.edit',
  schema: z.object({ claimId: uuid, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const c = await claimOf(ctx, i.claimId);
    if (!['draft', 'submitted', 'manager_approved'].includes(c.status))
      throw new CommandError('validation', 'This claim can no longer be cancelled');
    await ctx.updateWithVersion('ap.claim', c.id, c.version, {
      status: 'cancelled',
      decision_reason: i.reason,
    });
    await releaseSpends(ctx, c.id);
    return { cancelled: true };
  },
});

/** Finance approval: the claim becomes one bill to the employee, posted once (payables.md §10 check 5). */
export const approveClaimAsFinance = defineCommand({
  name: 'ap.claim.approve_finance',
  permission: 'ap.claim.approve_finance',
  schema: z.object({ claimId: uuid, approvedOn: iso, budgetExceptionIds: z.array(uuid).optional() }),
  async handler(ctx, i) {
    const c = await claimOf(ctx, i.claimId);
    if (c.status !== 'manager_approved')
      throw new CommandError(
        'validation',
        'The claim has not been approved by its manager, or is already decided',
      );
    await requireRight(ctx, 'ap.bill.create', 'Turning a claim into a bill');
    const lines = await rows<{
      description: string;
      account_id: string;
      net: string;
      tax_code: string;
      business_line_id: string | null;
      cost_centre_id: string | null;
    }>(
      ctx,
      `select description, account_id, net::text, tax_code, business_line_id, cost_centre_id
         from ap.claim_line where company_id=$1 and claim_id=$2 order by line_no`,
      [ctx.companyId, c.id],
    );
    const bill = await createBillDocument(ctx, {
      kind: 'bill',
      supplierId: c.employee_party_id,
      invoiceDate: i.approvedOn,
      dueDate: c.origin === 'custody' ? i.approvedOn : undefined,
      supplierInvoiceNo: c.number,
      currency: c.currency,
      memo: `Expense claim ${c.number}`,
      budgetExceptionIds: i.budgetExceptionIds,
      claimId: c.id,
      lines: lines.map((l) => ({
        description: l.description,
        accountId: l.account_id,
        quantity: '1',
        unitPrice: l.net,
        discount: '0',
        taxCode: l.tax_code,
        businessLineId: l.business_line_id ?? undefined,
        costCentreId: l.cost_centre_id ?? undefined,
      })),
    });
    if ((await calc(ctx, '$1::numeric <> $2::numeric', [bill.total, c.total])) === 'true')
      throw new CommandError(
        'validation',
        `The tax rate changed since the claim was raised (claim ${c.total}, bill ${bill.total}); reject it and raise it again`,
      );
    let paymentId: string | null = null;
    if (c.origin === 'custody') {
      // A custody claim is settled out of the holder's cash account, as a payment allocated to its bill.
      await requireRight(ctx, 'ap.payment.create', 'Settling a custody claim');
      await requireRight(ctx, 'ap.allocation.create', 'Settling a custody claim');
      const cust = await custodyOf(ctx, c.custody_id!);
      const p = await payMoney(ctx, {
        supplierId: c.employee_party_id,
        paymentDate: i.approvedOn,
        amount: bill.total,
        currency: c.currency,
        method: 'cash',
        bankAccountId: cust.ledger_account_id,
        reference: c.number,
      });
      await allocateBill(ctx, {
        paymentId: p.id,
        allocatedOn: i.approvedOn,
        allocations: [{ billId: bill.id, amount: bill.total }],
      });
      await insertTxn(ctx, {
        custodyId: cust.id,
        kind: 'settle',
        on: i.approvedOn,
        amount: bill.total,
        delta: '0',
        description: `Settled claim ${c.number}`,
        claimId: c.id,
        entryId: p.entryId,
      });
      paymentId = p.id;
      await ctx.emit('ap.custody.settled', { custodyId: cust.id, claimId: c.id });
    }
    await ctx.updateWithVersion('ap.claim', c.id, c.version, {
      status: 'approved',
      bill_id: bill.id,
      payment_id: paymentId,
      finance_approved_by: ctx.actor.userId,
      finance_approved_at: new Date().toISOString(),
    });
    await ctx.emit('ap.claim.approved', { claimId: c.id, billId: bill.id });
    return { billId: bill.id, billNumber: bill.number, entryId: bill.entryId, paymentId };
  },
});

// ===============================================================================================================
// Settlement of a custody account (payables.md §3.5)
export const settleCustody = defineCommand({
  name: 'ap.custody.settle',
  permission: 'ap.custody_account.settle',
  schema: z.object({
    custodyId: uuid,
    settledOn: iso,
    /** The spends to settle; none means every spend not yet settled. */
    spendIds: z.array(uuid).optional(),
    /** Cash the holder hands back, with the account it goes to. */
    returnAmount: money.optional(),
    returnToAccountId: uuid.optional(),
    /** Cash the holder is topped up with, and the account it comes from. */
    topUpAmount: money.optional(),
    topUpFromAccountId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const c = await custodyOf(ctx, i.custodyId);
    const spends = await rows<{
      id: string;
      txn_date: string;
      description: string;
      expense_account_id: string;
      net: string;
      tax_code: string;
      tax_rate: string;
      tax_amount: string;
      proof_ref: string;
      business_line_id: string | null;
      cost_centre_id: string | null;
    }>(
      ctx,
      `select id, txn_date::text, description, expense_account_id, net::text, tax_code, tax_rate::text, tax_amount::text, proof_ref,
              business_line_id, cost_centre_id
         from ap.custody_txn
        where company_id=$1 and custody_id=$2 and kind='spend' and claim_id is null and active
          and ($3::uuid[] is null or id = any($3::uuid[]))
        order by txn_date, created_at`,
      [ctx.companyId, c.id, i.spendIds ?? null],
    );
    if (!spends.length) throw new CommandError('validation', 'There is nothing to settle');
    if (i.spendIds?.length && spends.length !== new Set(i.spendIds).size)
      throw new CommandError('validation', 'A spend named is not open for settlement');
    const claim = await insertClaim(ctx, {
      employeeId: c.employee_party_id,
      periodStart: spends[0]!.txn_date,
      periodEnd: spends[spends.length - 1]!.txn_date,
      currency: c.currency,
      memo: 'Custody settlement',
      origin: 'custody',
      custodyId: c.id,
      status: 'submitted',
      lines: spends.map((s) => ({
        expenseDate: s.txn_date,
        description: s.description,
        accountId: s.expense_account_id,
        net: s.net,
        taxCode: s.tax_code,
        taxRate: s.tax_rate,
        taxAmount: s.tax_amount,
        proofRef: s.proof_ref,
        businessLineId: s.business_line_id ?? undefined,
        costCentreId: s.cost_centre_id ?? undefined,
        custodyTxnId: s.id,
      })),
    });
    await rows(ctx, 'update ap.custody_txn set claim_id=$3 where company_id=$1 and id = any($2::uuid[])', [
      ctx.companyId,
      spends.map((s) => s.id),
      claim.id,
    ]);
    // Cash the holder returns or is topped up with, as the same settlement moves it (§3.5).
    if (i.returnAmount && Number(i.returnAmount) > 0) {
      if (!i.returnToAccountId)
        throw new CommandError('validation', 'Say which account the returned cash goes to');
      if ((await calc(ctx, '$1::numeric > $2::numeric', [i.returnAmount, c.balance])) === 'true')
        throw new CommandError('validation', `The holder only has ${c.balance} to return`);
      const to = await accountOf(ctx, i.returnToAccountId, c.currency);
      const txnId = randomUUID();
      const entryId = await moveCash(ctx, {
        txnId,
        from: c.ledger_account_id,
        to: to.ledger_account_id,
        currency: c.currency,
        on: i.settledOn,
        amount: i.returnAmount,
        memo: 'Custody cash returned',
      });
      await insertTxn(ctx, {
        id: txnId,
        custodyId: c.id,
        kind: 'adjust',
        on: i.settledOn,
        amount: i.returnAmount,
        delta: `-${i.returnAmount}`,
        description: 'Cash returned at settlement',
        entryId,
      });
    }
    let topUp: { txnId: string } | undefined;
    if (i.topUpAmount && Number(i.topUpAmount) > 0) {
      if (!i.topUpFromAccountId)
        throw new CommandError('validation', 'Say which account the top-up comes from');
      await requireRight(ctx, 'ap.custody_account.fund', 'Topping up at settlement');
      const fresh = await custodyOf(ctx, c.id);
      topUp = await fund(ctx, fresh, {
        fundedOn: i.settledOn,
        amount: i.topUpAmount,
        fromAccountId: i.topUpFromAccountId,
      });
    }
    return { claimId: claim.id, claimNumber: claim.number, total: claim.total, topUp };
  },
});
