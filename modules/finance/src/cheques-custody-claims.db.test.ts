import { createParty, provisionMasterdataSeries } from '@algonova/masterdata';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  activateGuarantee,
  approveClaimAsFinance,
  approveClaimAsManager,
  cancelClaim,
  cancelGuarantee,
  cancelIssuedCheque,
  clearIssuedCheque,
  createAccount,
  createBankAccount,
  createChequeBook,
  createClaim,
  createCustodyAccount,
  encashGuarantee,
  enterBill,
  fundCustody,
  issueCheque,
  presentIssuedCheque,
  provisionFinance,
  registerGuarantee,
  rejectClaim,
  releaseGuarantee,
  renewGuarantee,
  returnIssuedCheque,
  settleCustody,
  spendCustody,
  stopCheque,
  submitClaim,
} from './index';

// Phase 05 · cheques and guarantees, custody and petty cash, expense claims. Checks against the real migrated database
// (`pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db`): cash-and-banks.md §3.5, §3.6, §5 rules 6–7 and payables.md
// §3.4, §3.5, §10 checks 5, 6 and 9. Raw SQL amounts are numeric(19,4) (4 places); command results are currency-formatted.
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
async function ok<T>(cmd: unknown, input: unknown, user: TestUser = admin): Promise<T> {
  const r = await exec(cmd, user, input);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const fail = async (cmd: unknown, input: unknown, user: TestUser = admin) => {
  const r = await exec(cmd, user, input);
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
const ledgerBalance = async (accountId: string) =>
  (
    await q<{ b: string }>(
      'select coalesce(sum(debit - credit), 0)::text as b from ledger.line where company_id=$1 and account_id=$2',
      [COMPANY.sa, accountId],
    )
  )[0]!.b;
const outstanding = async (billId: string) =>
  (
    await q<{ o: string }>(
      'select outstanding::text as o from ap.bill_open where company_id=$1 and bill_id=$2',
      [COMPANY.sa, billId],
    )
  )[0]!.o;

const uniqueName = () =>
  Array.from({ length: 3 }, () =>
    Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join(''),
  ).join(' ');
async function party(roles: Array<'supplier' | 'employee'>): Promise<string> {
  const p = await ok<{ id: string }>(createParty, {
    kind: 'organisation',
    nameEn: uniqueName(),
    nameAr: uniqueName(),
    country: 'SA',
    roles,
  });
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    COMPANY.sa,
    p.id,
  ]);
  return p.id;
}

/** A ledger account under a group account plus the bank/cash account over it. */
async function cashOrBank(kind: 'bank' | 'cash', currency = 'SAR') {
  const [g] = await q<{ id: string }>('select id from ledger.group_account where company_id=$1 and code=$2', [
    COMPANY.sa,
    kind === 'bank' ? '1110' : '1100',
  ]);
  const code = `${kind === 'bank' ? '11T' : '10T'}-${randomUUID().slice(0, 6)}`;
  const ledger = await ok<{ id: string }>(createAccount, {
    code,
    nameEn: `Test ${code}`,
    nameAr: `اختبار ${code}`,
    type: 'asset',
    groupAccountId: g!.id,
    currencyRule: 'named',
    namedCurrency: currency,
    cashFlowCategory: 'cash',
  });
  const a = await ok<{ id: string }>(createBankAccount, {
    code,
    nameEn: code,
    nameAr: code,
    kind,
    currency,
    ledgerAccountId: ledger.id,
    ...(kind === 'bank' ? { details: { bankName: 'Test bank', iban: 'SA00TEST' } } : {}),
  });
  return { id: a.id, ledger: ledger.id };
}

const billFor = async (supplierId: string, price: string, on = '2027-09-01') => {
  const rent = await account('6200');
  return ok<{ id: string; total: string }>(enterBill, {
    supplierId,
    invoiceDate: on,
    currency: 'SAR',
    lines: [{ description: 'Rent', accountId: rent, unitPrice: price, taxCode: 'sa_vat_standard' }],
  });
};

beforeAll(async () => {
  await provisionMasterdataSeries(adminPool(), COMPANY.sa);
  await provisionFinance(adminPool(), COMPANY.sa);
  admin = await createUser({
    label: 'p5g-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  accountant = await createUser({
    label: 'p5g-acc',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  jordan = await createUser({
    label: 'p5g-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

describe('issued cheques', () => {
  it('takes the next leaf of the book, refuses an overlapping book, and exhausts the book at its last leaf', async () => {
    const bank = await cashOrBank('bank');
    const book = await ok<{ id: string }>(createChequeBook, {
      accountId: bank.id,
      code: 'A',
      firstNo: 100,
      lastNo: 101,
    });
    const overlap = await fail(createChequeBook, {
      accountId: bank.id,
      code: 'B',
      firstNo: 101,
      lastNo: 110,
    });
    expect(overlap.message).toContain('overlap');
    const s = await party(['supplier']);
    const one = await ok<{ number: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-02',
      amount: '100.00',
    });
    const two = await ok<{ number: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-02',
      amount: '50.00',
    });
    expect([one.number, two.number]).toEqual(['000100', '000101']);
    const last = await fail(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-02',
      amount: '5.00',
    });
    expect(last.message).toContain('no leaves left');
    const state = await q<{ state: string }>('select state from bank.cheque_book where id=$1', [book.id]);
    expect(state[0]!.state).toBe('exhausted');
    // The database refuses a second cheque on a leaf already used, whatever writes it.
    const dup = await adminPool()
      .query(
        `insert into bank.issued_cheque (company_id, book_id, leaf_no, number, payment_id, supplier_id, issued_on, cheque_date, amount, currency)
         select company_id, book_id, leaf_no, number, payment_id, supplier_id, issued_on, cheque_date, amount, currency from bank.issued_cheque where book_id=$1 limit 1`,
        [book.id],
      )
      .then(
        () => 'inserted',
        (e: { code?: string }) => e.code,
      );
    expect(dup).toBe('23505');
  });

  it('pays the named bill, and a returned cheque reopens it and records the bank charge', async () => {
    const bank = await cashOrBank('bank');
    const book = await ok<{ id: string }>(createChequeBook, {
      accountId: bank.id,
      code: 'R',
      firstNo: 1,
      lastNo: 50,
    });
    const s = await party(['supplier']);
    const bill = await billFor(s, '1000.00');
    const cheque = await ok<{ id: string; paymentId: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-03',
      amount: bill.total,
      billIds: [bill.id],
    });
    expect(await outstanding(bill.id)).toBe('0.0000');
    expect(await ledgerBalance(bank.ledger)).toBe('-1150.0000');
    await ok(presentIssuedCheque, { chequeId: cheque.id, presentedOn: '2027-09-05' });
    await ok(returnIssuedCheque, {
      chequeId: cheque.id,
      returnedOn: '2027-09-06',
      reason: 'Insufficient funds',
      bankCharge: '25.00',
    });
    expect(await outstanding(bill.id)).toBe('1150.0000');
    // The payment is reversed (+1150) and the charge leaves the account (-25).
    expect(await ledgerBalance(bank.ledger)).toBe('-25.0000');
    const row = await q<{ state: string; bank_charge: string; charge_entry_id: string | null }>(
      'select state, bank_charge::text, charge_entry_id from bank.issued_cheque where id=$1',
      [cheque.id],
    );
    expect(row[0]!.state).toBe('returned');
    expect(row[0]!.bank_charge).toBe('25.0000');
    expect(row[0]!.charge_entry_id).not.toBeNull();
    const again = await fail(returnIssuedCheque, {
      chequeId: cheque.id,
      returnedOn: '2027-09-07',
      reason: 'Again',
    });
    expect(again.message).toContain('presented');
  });

  it('stopping or cancelling a cheque reopens its bill; clearing is final; the database enforces the states', async () => {
    const bank = await cashOrBank('bank');
    const book = await ok<{ id: string }>(createChequeBook, {
      accountId: bank.id,
      code: 'S',
      firstNo: 1,
      lastNo: 50,
    });
    const s = await party(['supplier']);
    const billA = await billFor(s, '100.00', '2027-09-10');
    const billB = await billFor(s, '200.00', '2027-09-11');
    const a = await ok<{ id: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-12',
      amount: billA.total,
      billIds: [billA.id],
    });
    const b = await ok<{ id: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-12',
      amount: billB.total,
      billIds: [billB.id],
    });
    await ok(stopCheque, { chequeId: a.id, stoppedOn: '2027-09-13', reason: 'Lost in the post' });
    expect(await outstanding(billA.id)).toBe('115.0000');
    await ok(cancelIssuedCheque, { chequeId: b.id, cancelledOn: '2027-09-13', reason: 'Written in error' });
    expect(await outstanding(billB.id)).toBe('230.0000');
    // A cleared cheque cannot be stopped; and the database itself refuses a state the lifecycle does not allow.
    const c = await ok<{ id: string }>(issueCheque, {
      bookId: book.id,
      supplierId: s,
      issuedOn: '2027-09-14',
      amount: '10.00',
    });
    await ok(clearIssuedCheque, { chequeId: c.id, clearedOn: '2027-09-15' });
    expect(
      (await fail(stopCheque, { chequeId: c.id, stoppedOn: '2027-09-16', reason: 'Too late' })).message,
    ).toContain('issued');
    const raw = await adminPool()
      .query("update bank.issued_cheque set state='issued' where id=$1", [c.id])
      .then(
        () => 'updated',
        (e: { code?: string }) => e.code,
      );
    expect(raw).toBe('23514');
  });

  it('an accountant may issue a cheque but not take one back (the payment reversal right stays with finance)', async () => {
    const bank = await cashOrBank('bank');
    const book = await ok<{ id: string }>(createChequeBook, {
      accountId: bank.id,
      code: 'P',
      firstNo: 1,
      lastNo: 9,
    });
    const s = await party(['supplier']);
    const c = await ok<{ id: string }>(
      issueCheque,
      { bookId: book.id, supplierId: s, issuedOn: '2027-09-20', amount: '40.00' },
      accountant,
    );
    const r = await fail(stopCheque, { chequeId: c.id, stoppedOn: '2027-09-21', reason: 'Lost' }, accountant);
    expect(r.code).toBe('forbidden');
  });
});

describe('letters of guarantee', () => {
  const base = {
    bankName: 'Test bank',
    beneficiaryName: 'Ministry of Works',
    purpose: 'Performance bond',
    amount: '50000.00',
    currency: 'SAR',
    marginAmount: '5000.00',
    startsOn: '2027-01-01',
    expiresOn: '2027-12-31',
  };

  it('is registered, renewed forward only, and released; every step leaves an event', async () => {
    const g = await ok<{ id: string }>(registerGuarantee, { ...base, reference: `LG-${randomUUID()}` });
    await fail(renewGuarantee, { guaranteeId: g.id, renewedOn: '2027-11-01', newExpiresOn: '2027-12-01' });
    await ok(renewGuarantee, { guaranteeId: g.id, renewedOn: '2027-11-01', newExpiresOn: '2028-06-30' });
    await ok(releaseGuarantee, { guaranteeId: g.id, releasedOn: '2028-06-30' });
    const done = await q<{ state: string; expires_on: string }>(
      'select state, expires_on::text from bank.guarantee where id=$1',
      [g.id],
    );
    expect(done[0]).toEqual({ state: 'released', expires_on: '2028-06-30' });
    const events = await q<{ kind: string }>(
      'select kind from bank.guarantee_event where guarantee_id=$1 order by created_at, kind',
      [g.id],
    );
    expect(events.map((e) => e.kind).sort()).toEqual(['activated', 'registered', 'released', 'renewed']);
    expect((await fail(releaseGuarantee, { guaranteeId: g.id, releasedOn: '2028-07-01' })).message).toContain(
      'active',
    );
    // The expiry can never move back, even by a raw write.
    const back = await adminPool()
      .query("update bank.guarantee set expires_on='2027-01-02' where id=$1", [g.id])
      .then(
        () => 'updated',
        (e: { code?: string }) => e.code,
      );
    expect(back).toBe('42501');
  });

  it('can be requested, activated, encashed up to its amount, or cancelled', async () => {
    const g = await ok<{ id: string }>(registerGuarantee, {
      ...base,
      reference: `LG-${randomUUID()}`,
      requested: true,
      contractType: 'agreement',
      contractId: randomUUID(),
      contractRef: 'C-1',
    });
    expect(
      (await fail(encashGuarantee, { guaranteeId: g.id, encashedOn: '2027-03-01', amount: '1.00' })).message,
    ).toContain('active');
    await ok(activateGuarantee, { guaranteeId: g.id, issuedOn: '2027-01-02' });
    expect(
      (await fail(encashGuarantee, { guaranteeId: g.id, encashedOn: '2027-03-01', amount: '60000.00' }))
        .message,
    ).toContain('more than');
    await ok(encashGuarantee, { guaranteeId: g.id, encashedOn: '2027-03-01', amount: '20000.00' });
    const row = await q<{ state: string; encashed_amount: string }>(
      'select state, encashed_amount::text from bank.guarantee where id=$1',
      [g.id],
    );
    expect(row[0]).toEqual({ state: 'encashed', encashed_amount: '20000.0000' });
    const h = await ok<{ id: string }>(registerGuarantee, { ...base, reference: `LG-${randomUUID()}` });
    await ok(cancelGuarantee, { guaranteeId: h.id, cancelledOn: '2027-01-05', reason: 'Entered twice' });
    const ref = `LG-${randomUUID()}`;
    await ok(registerGuarantee, { ...base, reference: ref });
    expect((await fail(registerGuarantee, { ...base, reference: ref })).message).toContain(
      'already has a guarantee',
    );
  });
});

describe('custody and petty cash', () => {
  async function holder(limit = '1000.00') {
    const employee = await party(['employee', 'supplier']);
    const cash = await cashOrBank('cash');
    const custody = await ok<{ id: string }>(createCustodyAccount, {
      employeeId: employee,
      cashAccountId: cash.id,
      limit,
    });
    return { employee, cash, custody: custody.id };
  }
  it('refuses a spend beyond the balance until topped up (§10 check 6), and keeps the balance within 0..limit', async () => {
    const h = await holder('1000.00');
    const bank = await cashOrBank('bank');
    const travel = await account('6200');
    const run = (net: string, proofRef = 'RCPT-1') =>
      exec(spendCustody, admin, {
        custodyId: h.custody,
        spentOn: '2027-10-05',
        description: 'Taxi',
        expenseAccountId: travel,
        net,
        taxCode: 'sa_vat_standard',
        proofRef,
      });
    const empty = await run('100.00');
    expect(empty.ok).toBe(false);
    expect(empty.ok ? '' : empty.message).toContain('top up');
    await ok(fundCustody, {
      custodyId: h.custody,
      fundedOn: '2027-10-04',
      amount: '300.00',
      fromAccountId: bank.id,
    });
    expect(await ledgerBalance(h.cash.ledger)).toBe('300.0000');
    const spent = await run('200.00'); // 200 + 15% = 230
    expect(spent.ok).toBe(true);
    const bal = await q<{ balance: string }>('select balance::text from ap.custody_account where id=$1', [
      h.custody,
    ]);
    expect(bal[0]!.balance).toBe('70.0000');
    const over = await run('100.00'); // 115 > 70
    expect(over.ok).toBe(false);
    // Funding beyond the limit is refused; so is a spend with no proof.
    expect(
      (
        await fail(fundCustody, {
          custodyId: h.custody,
          fundedOn: '2027-10-06',
          amount: '950.00',
          fromAccountId: bank.id,
        })
      ).message,
    ).toContain('limit');
    const noProof = await run('10.00', '  ');
    expect(noProof.ok).toBe(false);
    // The database keeps the balance at zero or above whatever writes the transaction.
    const raw = await adminPool()
      .query(
        `insert into ap.custody_txn (company_id, custody_id, kind, txn_date, amount, delta, description, expense_account_id, net, tax_code, tax_rate, tax_amount, proof_ref)
         values ($1,$2,'spend','2027-10-07',500,-500,'Raw',$3,500,'sa_vat_standard',15,0,'X'); `,
        [COMPANY.sa, h.custody, travel],
      )
      .then(
        () => 'inserted',
        (e: { code?: string }) => e.code,
      );
    expect(raw).toBe('23514');
  });

  it('settles spends into one claim; manager then finance approval makes one bill, paid from the custody cash, once (§10 check 5)', async () => {
    const h = await holder('1000.00');
    const bank = await cashOrBank('bank');
    const travel = await account('6200');
    await ok(fundCustody, {
      custodyId: h.custody,
      fundedOn: '2027-10-10',
      amount: '500.00',
      fromAccountId: bank.id,
    });
    for (const [net, ref] of [
      ['100.00', 'R-1'],
      ['200.00', 'R-2'],
    ] as const)
      await ok(spendCustody, {
        custodyId: h.custody,
        spentOn: '2027-10-11',
        description: 'Supplies',
        expenseAccountId: travel,
        net,
        taxCode: 'sa_vat_standard',
        proofRef: ref,
      });
    // Nothing is posted by a spend: the ledger cash still shows the funding.
    expect(await ledgerBalance(h.cash.ledger)).toBe('500.0000');
    const settled = await ok<{ claimId: string; total: string }>(settleCustody, {
      custodyId: h.custody,
      settledOn: '2027-10-12',
      returnAmount: '50.00',
      returnToAccountId: bank.id,
    });
    expect(settled.total).toBe('345.0000'); // 300 + 15% VAT
    // The unsettled spends are claimed now; a second settlement has nothing left.
    expect((await fail(settleCustody, { custodyId: h.custody, settledOn: '2027-10-12' })).message).toContain(
      'nothing to settle',
    );
    // Finance cannot approve before the manager; the claim is not paid yet.
    expect(
      (await fail(approveClaimAsFinance, { claimId: settled.claimId, approvedOn: '2027-10-13' })).message,
    ).toContain('manager');
    await ok(approveClaimAsManager, { claimId: settled.claimId });
    const r = await ok<{ billId: string; paymentId: string }>(approveClaimAsFinance, {
      claimId: settled.claimId,
      approvedOn: '2027-10-13',
    });
    expect(await outstanding(r.billId)).toBe('0.0000');
    // Cash after: 500 funded - 50 returned - 345 settled = 105; the holder may still spend what is left (500-345-50).
    expect(await ledgerBalance(h.cash.ledger)).toBe('105.0000');
    const bal = await q<{ balance: string }>('select balance::text from ap.custody_account where id=$1', [
      h.custody,
    ]);
    expect(bal[0]!.balance).toBe('105.0000');
    // Posted once: one bill for the claim, and a second approval is refused.
    const bills = await q<{ n: string }>(
      `select count(*)::text as n from ap.bill b join ap.claim c on c.company_id=b.company_id and c.number=b.supplier_invoice_no where c.id=$1`,
      [settled.claimId],
    );
    expect(bills[0]!.n).toBe('1');
    expect(
      (await fail(approveClaimAsFinance, { claimId: settled.claimId, approvedOn: '2027-10-14' })).message,
    ).toContain('already decided');
    const settleTxn = await q<{ n: string }>(
      "select count(*)::text as n from ap.custody_txn where claim_id=$1 and kind='settle'",
      [settled.claimId],
    );
    expect(settleTxn[0]!.n).toBe('1');
  });

  it('a rejected custody claim hands its spends back for settlement again', async () => {
    const h = await holder();
    const bank = await cashOrBank('bank');
    const travel = await account('6200');
    await ok(fundCustody, {
      custodyId: h.custody,
      fundedOn: '2027-10-20',
      amount: '200.00',
      fromAccountId: bank.id,
    });
    await ok(spendCustody, {
      custodyId: h.custody,
      spentOn: '2027-10-21',
      description: 'Parking',
      expenseAccountId: travel,
      net: '20.00',
      taxCode: 'sa_vat_standard',
      proofRef: 'P-1',
    });
    const first = await ok<{ claimId: string }>(settleCustody, {
      custodyId: h.custody,
      settledOn: '2027-10-22',
    });
    await ok(rejectClaim, { claimId: first.claimId, reason: 'Receipt unreadable' });
    const second = await ok<{ claimId: string }>(settleCustody, {
      custodyId: h.custody,
      settledOn: '2027-10-23',
    });
    expect(second.claimId).not.toBe(first.claimId);
  });
});

describe('expense claims', () => {
  it('creates a claim, routes it through manager and finance, and posts one bill to the employee', async () => {
    const employee = await party(['employee', 'supplier']);
    const travel = await account('6200');
    const claim = await ok<{ id: string; number: string; total: string }>(createClaim, {
      employeeId: employee,
      periodStart: '2027-11-01',
      periodEnd: '2027-11-30',
      currency: 'SAR',
      lines: [
        {
          expenseDate: '2027-11-05',
          description: 'Flight',
          accountId: travel,
          net: '800.00',
          taxCode: 'sa_vat_standard',
          proofRef: 'F-1',
        },
        {
          expenseDate: '2027-11-06',
          description: 'Hotel',
          accountId: travel,
          net: '200.00',
          taxCode: 'sa_vat_standard',
          proofRef: 'H-1',
          clientPartyId: employee,
        },
      ],
    });
    expect(claim.total).toBe('1150.00');
    expect((await fail(approveClaimAsManager, { claimId: claim.id })).message).toContain('not waiting');
    await ok(submitClaim, { claimId: claim.id });
    // The accountant has no approval right at either step.
    expect((await fail(approveClaimAsManager, { claimId: claim.id }, accountant)).code).toBe('forbidden');
    await ok(approveClaimAsManager, { claimId: claim.id });
    expect(
      (await fail(approveClaimAsFinance, { claimId: claim.id, approvedOn: '2027-12-01' }, accountant)).code,
    ).toBe('forbidden');
    const r = await ok<{ billId: string; entryId: string; paymentId: string | null }>(approveClaimAsFinance, {
      claimId: claim.id,
      approvedOn: '2027-12-01',
    });
    expect(r.paymentId).toBeNull(); // a manual claim is paid later, from a bank account, as any bill
    expect(await outstanding(r.billId)).toBe('1150.0000');
    const lines = await q<{ debit: string; credit: string }>(
      'select debit::text, credit::text from ledger.line where company_id=$1 and entry_id=$2 order by line_no',
      [COMPANY.sa, r.entryId],
    );
    expect(lines.map((l) => [l.debit, l.credit])).toEqual([
      ['0.0000', '1150.0000'],
      ['800.0000', '0.0000'],
      ['200.0000', '0.0000'],
      ['150.0000', '0.0000'],
    ]);
    const status = await q<{ status: string; bill_id: string }>(
      'select status, bill_id from ap.claim where id=$1',
      [claim.id],
    );
    expect(status[0]).toEqual({ status: 'approved', bill_id: r.billId });
    // One claim, one bill: a second approval is refused, and a unique index keeps a bill to one claim.
    expect(
      (await fail(approveClaimAsFinance, { claimId: claim.id, approvedOn: '2027-12-02' })).code,
    ).not.toBe('ok');
    const ix = await q<{ n: string }>(
      "select count(*)::text as n from pg_indexes where schemaname='ap' and indexname='claim_bill'",
    );
    expect(ix[0]!.n).toBe('1');
  });

  it('refuses a claim for someone who is not an employee-supplier, a line without proof, and edits to a decided claim', async () => {
    const outsider = await party(['employee']); // no supplier role
    const travel = await account('6200');
    const line = {
      expenseDate: '2027-11-05',
      description: 'Taxi',
      accountId: travel,
      net: '10.00',
      taxCode: 'sa_vat_standard',
      proofRef: 'T-1',
    };
    const base = { periodStart: '2027-11-01', periodEnd: '2027-11-30', currency: 'SAR' };
    expect((await fail(createClaim, { ...base, employeeId: outsider, lines: [line] })).message).toContain(
      'not a supplier',
    );
    const employee = await party(['employee', 'supplier']);
    expect(
      (await fail(createClaim, { ...base, employeeId: employee, lines: [{ ...line, proofRef: ' ' }] })).code,
    ).not.toBe('ok');
    const claim = await ok<{ id: string }>(createClaim, { ...base, employeeId: employee, lines: [line] });
    await ok(cancelClaim, { claimId: claim.id, reason: 'Raised twice' });
    expect((await fail(submitClaim, { claimId: claim.id })).message).toContain('draft');
    const raw = await adminPool()
      .query('update ap.claim set total=1 where id=$1', [claim.id])
      .then(
        () => 'updated',
        (e: { code?: string }) => e.code,
      );
    expect(raw).toBe('42501');
  });
});

describe('isolation', () => {
  it('company B cannot read company A’s cheque books, issued cheques, guarantees, custody or claims (§10 check 9)', async () => {
    for (const table of [
      'bank.cheque_book',
      'bank.issued_cheque',
      'bank.guarantee',
      'bank.guarantee_event',
      'ap.custody_account',
      'ap.custody_txn',
      'ap.claim',
      'ap.claim_line',
    ]) {
      const own = await q<{ n: string }>(`select count(*)::text as n from ${table} where company_id=$1`, [
        COMPANY.sa,
      ]);
      expect(Number(own[0]!.n), table).toBeGreaterThan(0);
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) =>
          (
            await c.query<{ n: string }>(`select count(*)::text as n from ${table} where company_id=$1`, [
              COMPANY.sa,
            ])
          ).rows,
      );
      expect(seen[0]!.n, table).toBe('0');
    }
  });
});
