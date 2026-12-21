import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import { postBankAndOther, type BankAccount } from './banking';
import { allocateBill, payMoney, undoPayment } from './payables';
import { calc, iso, money, requireRight, uuid } from './posting';

// Issued cheques (cash-and-banks.md §3.5 point 1, §5 rule 6) and the letter-of-guarantee register (§3.6, §5 rule 7).
// Received cheques stay in banking.ts. Not built here: post-dated issued cheques held off the ledger, deposit slips,
// the forecast, guarantee expiry reminders and the ledger entries for margin, fees and encashment.

const currency = z.string().length(3);

// ===============================================================================================================
// Cheque books
export const createChequeBook = defineCommand({
  name: 'bank.cheque_book.create',
  permission: 'bank.cheque_book.create',
  schema: z.object({
    accountId: uuid,
    code: z.string().trim().min(1),
    firstNo: z.number().int().positive(),
    lastNo: z.number().int().positive(),
  }),
  async handler(ctx, i) {
    if (i.lastNo < i.firstNo) throw new CommandError('validation', 'The last leaf is before the first');
    const a = await one<{ kind: string; state: string }>(
      ctx,
      'select kind, state from bank.account where company_id=$1 and id=$2',
      [ctx.companyId, i.accountId],
    );
    if (a.kind !== 'bank' || a.state !== 'active')
      throw new CommandError('validation', 'A cheque book belongs to an open bank account');
    const r = await one<{ id: string }>(
      ctx,
      `insert into bank.cheque_book (company_id, account_id, code, first_no, last_no, next_no)
       values ($1,$2,$3,$4,$5,$4) returning id`,
      [ctx.companyId, i.accountId, i.code, i.firstNo, i.lastNo],
    ).catch((e) => {
      const code = (e as { code?: string }).code;
      if (code === '23P01')
        throw new CommandError('validation', 'These leaves overlap another cheque book of the account');
      if (code === '23505')
        throw new CommandError('validation', 'This account already has a cheque book with that code');
      throw e;
    });
    return { id: r.id };
  },
});

// ===============================================================================================================
// Issued cheques
interface Issued extends Record<string, unknown> {
  id: string;
  book_id: string;
  number: string;
  payment_id: string;
  amount: string;
  issued_on: string;
  state: string;
  version: number;
  account_id: string;
}

const issuedOf = (ctx: CommandContext, id: string) =>
  one<Issued>(
    ctx,
    `select c.id, c.book_id, c.number, c.payment_id, c.amount::text, c.issued_on::text, c.state, c.version, b.account_id
       from bank.issued_cheque c join bank.cheque_book b on b.company_id=c.company_id and b.id=c.book_id
      where c.company_id=$1 and c.id=$2`,
    [ctx.companyId, id],
  );

export const issueCheque = defineCommand({
  name: 'bank.cheque.issue',
  permission: 'bank.issued_cheque.create',
  schema: z.object({
    bookId: uuid,
    supplierId: uuid,
    issuedOn: iso,
    /** Defaults to the day it is issued; later means post-dated. */
    chequeDate: iso.optional(),
    amount: money,
    /** The bills it pays, oldest first; none means the supplier's oldest open bills. */
    billIds: z.array(uuid).optional(),
  }),
  async handler(ctx, i) {
    if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    const chequeDate = i.chequeDate ?? i.issuedOn;
    if (chequeDate < i.issuedOn)
      throw new CommandError('validation', 'The cheque date cannot be before the day it is issued');
    // A cheque is a payment: the payment rights apply as well as the cheque's own.
    await requireRight(ctx, 'ap.payment.create', 'Issuing a cheque');
    if (i.billIds?.length) await requireRight(ctx, 'ap.allocation.create', 'Paying bills with a cheque');
    // The next leaf is taken atomically: two cheques can never share a leaf, whoever asks at the same time.
    const leaf = await rows<{ leaf_no: number; account_id: string }>(
      ctx,
      `update bank.cheque_book
          set next_no = next_no + 1, state = case when next_no = last_no then 'exhausted' else state end
        where company_id=$1 and id=$2 and active and state='active' and next_no <= last_no
        returning next_no - 1 as leaf_no, account_id`,
      [ctx.companyId, i.bookId],
    );
    if (!leaf[0]) throw new CommandError('validation', 'The cheque book has no leaves left or is not active');
    const acct = await one<BankAccount & { state: string }>(
      ctx,
      'select id, currency::text, ledger_account_id, state from bank.account where company_id=$1 and id=$2',
      [ctx.companyId, leaf[0].account_id],
    );
    if (acct.state !== 'active') throw new CommandError('validation', 'The account is closed');
    const number = String(leaf[0].leaf_no).padStart(6, '0');
    const payment = await payMoney(ctx, {
      supplierId: i.supplierId,
      paymentDate: i.issuedOn,
      amount: i.amount,
      currency: acct.currency,
      method: 'cheque',
      bankAccountId: acct.ledger_account_id,
      reference: `Cheque ${number}`,
    });
    // Allocate to the bills named (or the oldest open ones), never beyond what the cheque covers.
    const open = await rows<{ bill_id: string; outstanding: string }>(
      ctx,
      `select bill_id, outstanding::text from ap.bill_open
        where company_id=$1 and supplier_id=$2 and currency=$3 and outstanding > 0
          and ($4::uuid[] is null or bill_id = any($4::uuid[]))
        order by due_date, invoice_date, number`,
      [ctx.companyId, i.supplierId, acct.currency, i.billIds ?? null],
    );
    for (const id of i.billIds ?? [])
      if (!open.some((o) => o.bill_id === id))
        throw new CommandError(
          'validation',
          'A bill named is not open for this supplier in the cheque currency',
        );
    let left = i.amount;
    const allocations: Array<{ billId: string; amount: string }> = [];
    for (const o of open) {
      if (Number(left) <= 0) break;
      const amount = await calc(ctx, 'least($1::numeric, $2::numeric)', [left, o.outstanding]);
      allocations.push({ billId: o.bill_id, amount });
      left = await calc(ctx, '$1::numeric - $2::numeric', [left, amount]);
    }
    if (allocations.length)
      await allocateBill(ctx, { paymentId: payment.id, allocatedOn: i.issuedOn, allocations });
    const c = await one<{ id: string }>(
      ctx,
      `insert into bank.issued_cheque (company_id, book_id, leaf_no, number, payment_id, supplier_id, issued_on, cheque_date, amount, currency)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
      [
        ctx.companyId,
        i.bookId,
        leaf[0].leaf_no,
        number,
        payment.id,
        i.supplierId,
        i.issuedOn,
        chequeDate,
        i.amount,
        acct.currency,
      ],
    );
    await ctx.emit('bank.cheque.issued', { chequeId: c.id, paymentId: payment.id });
    return { id: c.id, number, paymentId: payment.id, entryId: payment.entryId };
  },
});

export const presentIssuedCheque = defineCommand({
  name: 'bank.cheque.present',
  permission: 'bank.issued_cheque.edit',
  schema: z.object({ chequeId: uuid, presentedOn: iso }),
  async handler(ctx, i) {
    const c = await issuedOf(ctx, i.chequeId);
    if (c.state !== 'issued') throw new CommandError('validation', 'Only an issued cheque can be presented');
    if (i.presentedOn < c.issued_on)
      throw new CommandError('validation', 'A cheque cannot be presented before it is issued');
    await ctx.updateWithVersion('bank.issued_cheque', c.id, c.version, {
      state: 'presented',
      presented_on: i.presentedOn,
    });
    return { presented: true };
  },
});

export const clearIssuedCheque = defineCommand({
  name: 'bank.cheque.clear_issued',
  permission: 'bank.issued_cheque.edit',
  schema: z.object({ chequeId: uuid, clearedOn: iso }),
  async handler(ctx, i) {
    const c = await issuedOf(ctx, i.chequeId);
    if (c.state !== 'issued' && c.state !== 'presented')
      throw new CommandError('validation', 'Only an issued or presented cheque can clear');
    if (i.clearedOn < c.issued_on)
      throw new CommandError('validation', 'A cheque cannot clear before it is issued');
    await ctx.updateWithVersion('bank.issued_cheque', c.id, c.version, {
      state: 'cleared',
      cleared_on: i.clearedOn,
    });
    return { cleared: true };
  },
});

/** Stops, voids or bounces a cheque: the payment it was is reversed, so the bills it paid are open again. */
async function backOut(
  ctx: CommandContext,
  c: Issued,
  state: 'stopped' | 'cancelled' | 'returned',
  on: string,
  reason: string,
) {
  await requireRight(ctx, 'ap.payment.reverse', `Taking back cheque ${c.number}`);
  await undoPayment(ctx, { paymentId: c.payment_id, reason: `Cheque ${c.number} ${state}: ${reason}` });
  const dateColumn = { stopped: 'stopped_on', cancelled: 'cancelled_on', returned: 'returned_on' }[state];
  await ctx.updateWithVersion('bank.issued_cheque', c.id, c.version, {
    state,
    [dateColumn]: on,
    state_reason: reason,
  });
}

export const stopCheque = defineCommand({
  name: 'bank.cheque.stop',
  permission: 'bank.issued_cheque.edit',
  schema: z.object({ chequeId: uuid, stoppedOn: iso, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const c = await issuedOf(ctx, i.chequeId);
    if (c.state !== 'issued') throw new CommandError('validation', 'Only an issued cheque can be stopped');
    await backOut(ctx, c, 'stopped', i.stoppedOn, i.reason);
    await ctx.emit('bank.cheque.stopped', { chequeId: c.id });
    return { stopped: true };
  },
});

export const cancelIssuedCheque = defineCommand({
  name: 'bank.cheque.cancel_issued',
  permission: 'bank.issued_cheque.edit',
  schema: z.object({ chequeId: uuid, cancelledOn: iso, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const c = await issuedOf(ctx, i.chequeId);
    if (c.state !== 'issued') throw new CommandError('validation', 'Only an issued cheque can be cancelled');
    await backOut(ctx, c, 'cancelled', i.cancelledOn, i.reason);
    return { cancelled: true };
  },
});

/** The bank sent a presented cheque back: the bill it paid reopens and the bank charge is recorded (§3.5 point 3). */
export const returnIssuedCheque = defineCommand({
  name: 'bank.cheque.return_issued',
  permission: 'bank.issued_cheque.edit',
  schema: z.object({
    chequeId: uuid,
    returnedOn: iso,
    reason: z.string().trim().min(3),
    bankCharge: money.optional(),
  }),
  async handler(ctx, i) {
    const c = await issuedOf(ctx, i.chequeId);
    if (c.state !== 'presented')
      throw new CommandError('validation', 'Only a presented cheque can be returned');
    if (i.returnedOn < c.issued_on)
      throw new CommandError('validation', 'A cheque cannot be returned before it is issued');
    await backOut(ctx, c, 'returned', i.returnedOn, i.reason);
    if (i.bankCharge && Number(i.bankCharge) > 0) {
      const account = await one<BankAccount>(
        ctx,
        'select id, currency::text, ledger_account_id from bank.account where company_id=$1 and id=$2',
        [ctx.companyId, c.account_id],
      );
      const entryId = await postBankAndOther(ctx, {
        account,
        on: i.returnedOn,
        amount: i.bankCharge,
        moneyIn: false,
        role: 'charges',
        sourceType: 'bank.issued_cheque',
        sourceId: c.id,
        memo: `Returned cheque ${c.number}`,
      });
      await rows(
        ctx,
        'update bank.issued_cheque set bank_charge=$3, charge_entry_id=$4 where company_id=$1 and id=$2',
        [ctx.companyId, c.id, i.bankCharge, entryId],
      );
    }
    await ctx.emit('bank.cheque.returned', { chequeId: c.id, direction: 'issued' });
    return { returned: true };
  },
});

// ===============================================================================================================
// Letters of guarantee (§3.6): the register entry and its lifecycle requested → active → released | encashed.
interface Guarantee extends Record<string, unknown> {
  id: string;
  state: string;
  version: number;
  amount: string;
  expires_on: string;
  starts_on: string;
}

const guaranteeOf = (ctx: CommandContext, id: string) =>
  one<Guarantee>(
    ctx,
    `select id, state, version, amount::text, expires_on::text, starts_on::text
       from bank.guarantee where company_id=$1 and id=$2 and active`,
    [ctx.companyId, id],
  );

const guaranteeEvent = (
  ctx: CommandContext,
  guaranteeId: string,
  kind: string,
  on: string,
  extra: { oldExpiresOn?: string; newExpiresOn?: string; amount?: string; note?: string } = {},
) =>
  rows(
    ctx,
    `insert into bank.guarantee_event (company_id, guarantee_id, kind, occurred_on, old_expires_on, new_expires_on, amount, note)
     values ($1,$2,$3,$4,$5,$6,$7,$8)`,
    [
      ctx.companyId,
      guaranteeId,
      kind,
      on,
      extra.oldExpiresOn ?? null,
      extra.newExpiresOn ?? null,
      extra.amount ?? null,
      extra.note ?? null,
    ],
  );

export const registerGuarantee = defineCommand({
  name: 'bank.guarantee.register',
  permission: 'bank.guarantee.create',
  schema: z.object({
    reference: z.string().trim().min(1),
    bankName: z.string().trim().min(1),
    beneficiaryPartyId: uuid.optional(),
    beneficiaryName: z.string().trim().min(1),
    purpose: z.string().trim().min(3),
    amount: money,
    currency,
    marginAmount: money.default('0'),
    startsOn: iso,
    expiresOn: iso,
    contractType: z.string().trim().min(1).optional(),
    contractId: uuid.optional(),
    contractRef: z.string().trim().optional(),
    /** True while the bank has not issued it yet. */
    requested: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    if (i.expiresOn < i.startsOn) throw new CommandError('validation', 'The expiry is before the start');
    if (Number(await calc(ctx, '$1::numeric - $2::numeric', [i.amount, i.marginAmount])) < 0)
      throw new CommandError('validation', 'The margin held cannot exceed the guarantee');
    if (!i.contractType !== !i.contractId)
      throw new CommandError('validation', 'Give the contract type and its id together');
    const r = await one<{ id: string }>(
      ctx,
      `insert into bank.guarantee (company_id, reference, bank_name, beneficiary_party_id, beneficiary_name, purpose, amount, currency,
                                   margin_amount, starts_on, expires_on, contract_type, contract_id, contract_ref, state)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15) returning id`,
      [
        ctx.companyId,
        i.reference,
        i.bankName,
        i.beneficiaryPartyId ?? null,
        i.beneficiaryName,
        i.purpose,
        i.amount,
        i.currency,
        i.marginAmount,
        i.startsOn,
        i.expiresOn,
        i.contractType ?? null,
        i.contractId ?? null,
        i.contractRef ?? null,
        i.requested ? 'requested' : 'active',
      ],
    ).catch((e) => {
      const code = (e as { code?: string }).code;
      if (code === '23505')
        throw new CommandError('validation', 'This bank already has a guarantee with that reference');
      throw e;
    });
    await guaranteeEvent(ctx, r.id, 'registered', i.startsOn, { amount: i.amount });
    if (!i.requested) await guaranteeEvent(ctx, r.id, 'activated', i.startsOn);
    return { id: r.id };
  },
});

export const activateGuarantee = defineCommand({
  name: 'bank.guarantee.activate',
  permission: 'bank.guarantee.edit',
  schema: z.object({ guaranteeId: uuid, issuedOn: iso }),
  async handler(ctx, i) {
    const g = await guaranteeOf(ctx, i.guaranteeId);
    if (g.state !== 'requested')
      throw new CommandError('validation', 'Only a requested guarantee can be activated');
    await ctx.updateWithVersion('bank.guarantee', g.id, g.version, { state: 'active' });
    await guaranteeEvent(ctx, g.id, 'activated', i.issuedOn);
    return { activated: true };
  },
});

export const renewGuarantee = defineCommand({
  name: 'bank.guarantee.renew',
  permission: 'bank.guarantee.edit',
  schema: z.object({
    guaranteeId: uuid,
    renewedOn: iso,
    newExpiresOn: iso,
    note: z.string().trim().optional(),
  }),
  async handler(ctx, i) {
    const g = await guaranteeOf(ctx, i.guaranteeId);
    if (g.state !== 'active') throw new CommandError('validation', 'Only an active guarantee can be renewed');
    if (i.newExpiresOn <= g.expires_on)
      throw new CommandError('validation', `The new expiry must be after ${g.expires_on}`);
    await ctx.updateWithVersion('bank.guarantee', g.id, g.version, { expires_on: i.newExpiresOn });
    await guaranteeEvent(ctx, g.id, 'renewed', i.renewedOn, {
      oldExpiresOn: g.expires_on,
      newExpiresOn: i.newExpiresOn,
      note: i.note,
    });
    return { expiresOn: i.newExpiresOn };
  },
});

export const releaseGuarantee = defineCommand({
  name: 'bank.guarantee.release',
  permission: 'bank.guarantee.edit',
  schema: z.object({ guaranteeId: uuid, releasedOn: iso, note: z.string().trim().optional() }),
  async handler(ctx, i) {
    const g = await guaranteeOf(ctx, i.guaranteeId);
    if (g.state !== 'active')
      throw new CommandError('validation', 'Only an active guarantee can be released');
    await ctx.updateWithVersion('bank.guarantee', g.id, g.version, {
      state: 'released',
      closed_on: i.releasedOn,
    });
    await guaranteeEvent(ctx, g.id, 'released', i.releasedOn, { note: i.note });
    return { released: true };
  },
});

export const encashGuarantee = defineCommand({
  name: 'bank.guarantee.encash',
  permission: 'bank.guarantee.edit',
  schema: z.object({ guaranteeId: uuid, encashedOn: iso, amount: money, note: z.string().trim().optional() }),
  async handler(ctx, i) {
    const g = await guaranteeOf(ctx, i.guaranteeId);
    if (g.state !== 'active')
      throw new CommandError('validation', 'Only an active guarantee can be encashed');
    if (Number(i.amount) <= 0) throw new CommandError('validation', 'The amount must be above zero');
    if ((await calc(ctx, '$1::numeric > $2::numeric', [i.amount, g.amount])) === 'true')
      throw new CommandError('validation', `The beneficiary cannot call more than ${g.amount}`);
    await ctx.updateWithVersion('bank.guarantee', g.id, g.version, {
      state: 'encashed',
      encashed_amount: i.amount,
      closed_on: i.encashedOn,
    });
    await guaranteeEvent(ctx, g.id, 'encashed', i.encashedOn, { amount: i.amount, note: i.note });
    await ctx.emit('bank.guarantee.encashed', { guaranteeId: g.id });
    return { encashed: true };
  },
});

export const cancelGuarantee = defineCommand({
  name: 'bank.guarantee.cancel',
  permission: 'bank.guarantee.edit',
  schema: z.object({ guaranteeId: uuid, cancelledOn: iso, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const g = await guaranteeOf(ctx, i.guaranteeId);
    if (g.state !== 'requested' && g.state !== 'active')
      throw new CommandError('validation', 'Only a requested or active guarantee can be cancelled');
    await ctx.updateWithVersion('bank.guarantee', g.id, g.version, {
      state: 'cancelled',
      closed_on: i.cancelledOn,
    });
    await guaranteeEvent(ctx, g.id, 'cancelled', i.cancelledOn, { note: i.reason });
    return { cancelled: true };
  },
});
