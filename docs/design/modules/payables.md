# Payables, custody and claims — الذمم الدائنة والعهد والمطالبات

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #28 Accounts payable, #33 Custody and petty cash, #34 Expenses and claims) |
| **Schema** | `ap` |
| **Phase** | 05 (purchase order matching in 06) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

Algonova pays suppliers, authorities and employees. This module records vendor bills, credit notes, payments and payment runs, employees' expense claims, custody and petty cash, and card statements. It replaces the interim company expenses of phase 04 (`company-expenses.md` §3.5) and keeps the re-charge of client fees at cost plus the markup.

**In scope**
- Vendor bills, vendor credit and debit notes, recurring bill templates.
- Payments, advances, payment runs with a bank file, withholding tax on payment.
- Supplier bank detail control.
- Expense claims by employees; custody accounts and petty cash; corporate card statements.
- Re-charge of paid fees to clients (`requests-and-jobs.md` §3.6).
- Handover of interim expenses.

**Out of scope**
- Purchase orders, receipts and three-way match: phase 06 (the bill has the hook).
- Payroll payments: phase 07.
- Commission payouts: `commission.md` creates bills to the salesperson party.

**Depends on:** `general-ledger.md`, `tax-codes.md`, `parties.md`, `organisation.md`, `cash-and-banks.md`, `currencies-and-rates.md`.
**Used by:** `company-expenses.md` (handover), `commission.md`, `cash-and-banks.md` (forecast), dashboards.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Bill | فاتورة مورد | A supplier's invoice to pay |
| Payment run | دفعة جماعية | Paying many due bills in one approved batch |
| Claim | مطالبة مصروفات | An employee's request to be repaid |
| Custody | عهدة | Money held by an employee for company spending |
| Petty cash | نثرية | Small cash spending from custody |
| Re-charge | إعادة تحميل | A fee paid for a client and billed back |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/payables.md`).

## 3. Business processes

```mermaid
flowchart LR
  A[Attachment or order] --> B[Bill draft]
  B --> AP{Approval}
  AP --> POST[Posted]
  POST --> RUN[Payment run<br/>or single payment]
  RUN --> BANK[Bank file, then<br/>reconciliation]
  C[Claim or custody settlement] --> B
```

### 3.1 Entering and approving a bill
1. A bill is created from the supplier's attachment (fields typed from it; capture by reading is a later feature), from a recurring template, or from a handed-over interim expense. Supplier, invoice number and date, due date, lines with account or item, tax code, dimensions and splits.
2. Duplicate check: same supplier, same invoice number, or same amount and date, warns or blocks (dated rule).
3. Approval by amount, category and supplier novelty; posting at approval creates the entry; the due date feeds the cash forecast.
4. A new supplier or a bank detail change needs its own approval (§3.6).

### 3.2 Credit and debit notes
Vendor credit notes reference a bill, reverse tax and reduce the open balance or are refunded; debit notes add charges.

### 3.3 Paying
1. **Single payment:** choose bills, date, bank account, amount; withholding tax is deducted where the rule applies (`tax-management.md` §3.5); proof attached.
2. **Payment run:** a person selects due bills by due date, supplier or bank; the run is approved once (by total), exported as a **bank file** in the bank's format, and its result recorded at reconciliation. Bills in a run are locked from other payments.
3. **Advances** to suppliers stay open and are allocated to bills later.
4. Reversing a payment needs a reason and approval.

### 3.4 Expense claims
1. An employee raises a claim with lines (date, category, amount, tax as on the receipt, currency, proof), dimensions and client or project if the cost is for them.
2. The manager approves, then finance; approved claims become a bill to the employee as a supplier party, paid in a run or from custody.
3. Receipts are required above the dated limit. Over-policy lines are flagged for the approver.

### 3.5 Custody and petty cash
A **custody account** per employee holds a limit and a balance. Funding is a payment to the custody account; spending is recorded with proof; **settlement** turns spent items into a claim and returns or tops up the balance. Counts are recorded at period close; differences are approved and posted.

### 3.6 Supplier master control
The supplier's bank details sit in a restricted table. A change needs a second person's approval and is logged; payments to an account changed in the last N days (dated) are flagged for the approver.

### 3.7 Re-charge of client fees
A bill line marked *for a client* links to the job and creates the re-charge record there at cost plus the dated markup (10% for Algonova today); the invoice line created from it links back. Nothing is entered twice.

### 3.8 Corporate cards
A card statement is uploaded or imported, lines match to claims and bills; unmatched lines go to a worklist for the card holder.

### 3.9 From phase 04
Open interim expenses become bills (attachments, splits and dimensions kept); schedules become recurring bill templates; paid interim expenses stay as history; the interim records become read-only. The opening payables balance is set from the open items.

## 4. Data model (`ap` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **bill** | number, company, supplier, kind (bill, credit_note, debit_note), supplier_invoice_no, invoice_date, due_date, currency, rate fields, net, tax, total, status (draft, submitted, approved, partly_paid, paid, cancelled), source (manual, template, claim, interim), recurring_template | |
| **bill_line** | bill, account or item, description, qty, price, tax_code, tax_amount, dimensions, splits, for_client (job link), capitalise (asset link) | |
| **payment** | number, company, supplier, date, bank_account, amount, currency, rate fields, method, withholding, status | |
| **payment_allocation** | payment, bill, amount, realised_difference | |
| **payment_run** | number, company, selection rules, total, status (draft, approved, exported, completed), bank file | |
| **claim**, **claim_line** | employee, period, status; category, amount, tax, proof | |
| **custody_account**, **custody_txn** | employee, limit, balance; kind (fund, spend, settle, adjust) | |
| **card_statement**, **card_line** | card, period; date, amount, match | |
| **supplier_bank_account** | supplier, bank, IBAN, state (pending, approved), approved_by | Field-restricted |
| **recurring_template** | supplier, lines, schedule, lead_days | |

## 5. Rules and calculations

1. **Exact decimals;** `total = net + tax`; per currency; no mixed totals without a dated rate.
2. Withholding is calculated from the dated rule on the payment (payment type, residence) and posted to the authority payable.
3. A payment never exceeds the open balance of its bills; a payment run locks bills.
4. **Custody** balance never exceeds its limit; spending beyond the balance needs a top-up.
5. **Markup** for re-charge is dated configuration with a source; the re-charge amount is stored, not recalculated.
6. Posted bills and payments are reversed, never edited.
7. Input tax is recorded per line and recoverable according to the period's recovery factor (`tax-management.md`).

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Bill approval | company, total (base), category, supplier is new, budget state | Approver above the company threshold; Algonova starts at zero (owner approves all) |
| Payment run approval | company, total, bank account | Finance manager, then owner above a dated total |
| Claim approval | employee, total, over-policy lines | Line manager, then finance |
| Supplier bank change | supplier | A second finance user |
| Payment reversal | amount, age | Finance manager |

**Segregation of duties (starter rules, *warn*):** the person who enters a bill does not approve it; the person who approves a payment run does not export it.
**Events published:** `ap.bill.posted`, `.paid`, `.overdue`, `ap.payment.recorded`, `.reversed`, `ap.run.approved`, `.exported`, `ap.claim.approved`, `ap.custody.settled`.
**Listens to:** `expenses.expense.*` (handover), `commission.statement.approved`, `bank.line.matched`, `masterdata.party.merged`.

## 7. Screens, reports and KPIs

**Screens:** bills list and object page, new bill (split create), approval worklist, payments and the **payment run** page (select, review, approve, export), supplier account page (balance, aging, bank, history), claims (employee and manager views, mobile-friendly), custody accounts and settlement, card statements and matching, recurring templates, aging monitor, upload pages.
**Print outputs:** payment voucher, withholding certificate, remittance advice, claim form.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Bills due this week | Count and total per currency of approved unpaid bills due by Saturday |
| Overdue payables | Past-due unpaid bills per currency |
| Days payable outstanding | Payables ÷ purchases × days, trailing 90 |
| Bills awaiting approval | Count and age |
| Claims pending | Count and total |
| Custody over limit or uncounted | Count |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Payables officer | Enter bills, build runs, record payments |
| Finance manager | Approve, reverse, supplier bank changes (second person) |
| Employee | Own claims and custody |
| Line manager | Approve their team's claims |
| Business line admin | Read bills tagged to their business line (net) |
| Auditor | Read with history |

Supplier bank accounts and payment references: finance only.

## 9. Data migration and import

Upload templates: opening bills, suppliers' banks (approved on load by a second person), recurring templates, custody balances. Handover per §3.9. Reconciliation: open payables per supplier and currency equal the source; paid history totals per month equal the interim records.

## 10. Acceptance checks

1. A duplicate supplier invoice number from the same supplier is warned (or blocked per setting).
2. A run of five bills, approved and exported, locks them; a second run cannot select them.
3. A change of supplier bank account needs a second person; a payment within the flagged window shows the flag to the approver.
4. A withholding rate applies to a non-resident service payment and the certificate shows base, rate and amount.
5. A claim approved by the manager and finance creates one bill and posts once.
6. A custody spend beyond the balance is refused until topped up.
7. A bill line for a client creates one re-charge on the job at cost plus the markup, and the client's invoice line links to it.
8. Interim expenses handed over keep their attachments and split; interim records become read-only.
9. RLS: company B cannot read company A's bills, payments, runs, claims, custody or supplier banks.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Payment runs with one approval and a bank file.** *Recommended:* build runs in phase 05 with a file for each bank Algonova uses, approval by total, and recording the result at reconciliation. The alternative is single payments only, which is slower and multiplies approvals.
2. **Custody per employee with settlement to a claim.** *Recommended:* every petty cash holder has a custody account with a limit; spending is settled into a claim. The alternative is a single shared petty cash account, which cannot show who spent what.
3. **The client re-charge markup stays 10%, as dated configuration.** *Recommended:* keep today's rule, store it as dated configuration with a source, and keep one record on the job. The alternative is a markup per client or service, which can be added later without redesign.
