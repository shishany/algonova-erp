# Cash, banks, cheques and guarantees — النقد والبنوك والشيكات والضمانات

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #31 Cash and banks, #32 Cheques and guarantees) |
| **Schema** | `bank` |
| **Phase** | 05 (bank connections and treasury later) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

This module knows where the money is and where it will be. It holds bank and cash accounts, reconciles statements to the ledger, tracks cheques and letters of guarantee, and forecasts cash from everything the company expects to receive and pay.

**In scope**
- Bank and cash accounts per company and currency.
- Transfers between accounts and between group companies.
- Statement import (files), matching and reconciliation.
- Deposits, cash in hand and cash counts.
- Cheque books, received and issued cheques, post-dated cheques.
- Letters of guarantee.
- Cash position and a 13-week forecast.

**Out of scope**
- Direct bank connections and payment initiation by connector: later (integration spec).
- Loans, facilities and investments: catalogue #42, phase 09.
- Payment gateway collections: #43.

**Depends on:** `general-ledger.md`, `invoicing-and-receivables.md`, `payables.md`, `currencies-and-rates.md`, `integration-and-data-exchange.md`.
**Used by:** `consolidation.md` (group cash), dashboards.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Bank account | حساب بنكي | An account at a bank, linked to a ledger account |
| Statement line | حركة كشف الحساب | One line of the bank's statement |
| Reconciliation | التسوية البنكية | Matching statement lines to ledger entries |
| Post-dated cheque | شيك مؤجل | A cheque dated in the future |
| Guarantee | خطاب ضمان | A bank's written commitment on the company's behalf |
| Forecast | التدفق المتوقع | Expected cash in and out by week |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/cash-and-banks.md`).

## 3. Business processes

```mermaid
flowchart LR
  F[Statement file] --> I[Import and map]
  I --> M[Matching rules<br/>suggest]
  M --> A[Accept, split,<br/>or create entry]
  A --> L[Ledger and sub-ledgers]
  L --> D[Reconciled]
  X[Invoices, bills, cheques,<br/>expenses, payroll] --> FC[13-week forecast]
```

### 3.1 Accounts
Each bank or cash account has a ledger account of its own, a currency, bank details (restricted), an opening balance, and a state. Cash accounts have a custodian and a limit.

### 3.2 Transfers
A transfer between two accounts of one company is one entry with two linked lines. Between two group companies it is an intercompany pair using partner accounts (`consolidation.md` §3.2). A transfer in different currencies records the rate used.

### 3.3 Statement import and matching
1. A statement file is uploaded; the bank's **format mapping** (dated configuration) parses it into lines; duplicates are ignored by a line key.
2. Matching rules run in order: exact reference, amount and customer or supplier, invoice number found in the text, amount and date window, then fuzzy text. Each suggestion shows its **reason**.
3. The accountant accepts a suggestion with one click, or splits a line over several documents or customers, or creates an entry (bank charge, interest, transfer).
4. Accepting records the receipt or payment against the documents (`invoicing-and-receivables.md` §3.3, `payables.md` §3.3) and marks the line reconciled.
5. A period's reconciliation is complete when the statement balance equals the ledger balance plus listed reconciling items.

### 3.4 Deposits and cash
Cash and cheque receipts are grouped in a **deposit slip**. A cash count at close compares the count to the ledger; a difference needs approval to post.

### 3.5 Cheques
1. **Cheque books** per bank account with a range; issued cheques take the next leaf; states: *issued, presented, cleared, stopped, returned, cancelled*.
2. **Received cheques** states: *received, deposited, cleared, returned*. A **post-dated** cheque stays *received* off the ledger until its date, appears in the forecast on that date, and posts at deposit.
3. A returned cheque reopens the invoice and records the bank charge.

### 3.6 Letters of guarantee
A register entry holds bank, beneficiary, purpose, amount, currency, margin held, start, expiry, linked contract or tender, and renewal reminders (notifications 60 and 30 days before expiry). Issue, renewal, release and **encashment** post their entries.

### 3.7 Cash position and forecast
- **Position:** balances per account and currency, translated for the group at the latest rate only in the Group context.
- **Forecast:** 13 weeks (dated configuration), per company and currency: opening balance; expected receipts (open invoices by due date adjusted by promises and customer payment behaviour, post-dated cheques, scheduled agreement invoices); expected payments (approved bills by due date, expense schedules, expected legal renewals, payroll, tax payments). Each item drills to its document. A person can add a manual item with a reason.

## 4. Data model (`bank` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **account** | company, code, name_en/ar, kind (bank, cash), currency, ledger_account, custodian, limit, opening_balance, state | Bank details in `account_detail` (restricted) |
| **account_detail** | account, bank, branch, IBAN, account number | Field-restricted |
| **statement**, **statement_line** | account, period, opening/closing balance; date, amount, text, reference, line_key, match state | |
| **format_mapping** | bank, format, column map, valid_from, valid_to | Dated configuration |
| **match_rule** | company, order, kind, parameters, valid_from | |
| **reconciliation** | account, period, statement_balance, ledger_balance, items, status, signed_off_by | |
| **transfer** | from_account, to_account, amount, rate, state | |
| **deposit** | account, date, items | |
| **cheque_book**, **cheque** | account, range; direction (issued, received), number, date (post-dated allowed), amount, party, state | |
| **guarantee** | company, bank, beneficiary, purpose, amount, currency, margin, starts_on, expires_on, contract link, state | |
| **forecast_item** (read model) | company, week, source, amount, currency, certainty | Rebuilt daily |

## 5. Rules and calculations

1. Exact decimals; each account keeps its own currency; no cross-currency totals without a dated rate.
2. A statement line is reconciled to documents whose amounts sum to the line (within the dated tolerance for bank charges).
3. **Post-dated cheques** are never in the ledger before deposit; they are listed in a memo register and the forecast.
4. Reconciliation of a period cannot be signed off with unmatched lines older than the dated limit unless explained.
5. Bank account numbers and files are sensitive fields; reads are logged.
6. A cheque number is used once per cheque book.
7. Guarantee expiry and margin are tracked in the guarantee's currency.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Transfer | amount, accounts | Finance manager above the dated threshold |
| Cash count difference | amount | Finance manager |
| Guarantee issue or renewal | amount, bank | Finance manager, then owner |
| Reconciliation sign-off | account, period | Finance manager |

**Events published:** `bank.statement.imported`, `bank.line.matched`, `bank.reconciliation.completed`, `bank.cheque.returned`, `bank.guarantee.expiring`, `bank.transfer.posted`.
**Listens to:** `ar.receipt.recorded`, `ap.payment.recorded`, `ap.run.exported`, `ledger.period.closed`.

## 7. Screens, reports and KPIs

**Screens:** accounts list and page (balance, unreconciled, trend), statement import (upload, dry run, errors), **reconciliation workspace** (statement lines beside suggestions, accept all, split, create), transfers, deposits, cheques (issued and received, by state and date), guarantees with expiry timeline, cash position, **13-week forecast** (chart by week, items, add item), cash count.
**Print outputs:** reconciliation statement, cheque register, guarantee register, cash count sheet.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Cash position | Sum of balances per currency (reporting currency only in Group context) |
| Weeks of cash | Cash ÷ average weekly net outflow, trailing 13 weeks |
| Bank lines to match | Count and age of unreconciled lines |
| Forecast low point | Lowest projected weekly balance in 13 weeks, with the week |
| Cheques due this month | Post-dated cheques falling due, per currency |
| Guarantees expiring in 60 days | Count and total |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Cashier | Receipts, deposits, cash counts for assigned cash accounts |
| Accountant | Import, reconcile, cheques, transfers |
| Finance manager | Approve, sign off, guarantees, account setup |
| Owner | Read all, approve large transfers |
| Auditor | Read with history |

Bank details: finance only; reads logged.

## 9. Data migration and import

Upload templates: accounts with opening balances, cheques in hand, guarantees, bank format mappings. Reconciliation at cut-over: each account's opening balance equals the last statement balance plus listed reconciling items.

## 10. Acceptance checks

1. A statement file imported twice creates the lines once.
2. A line with the invoice number in its text is suggested with that reason; accepting records the receipt and allocates it.
3. A line covering two invoices of one customer splits in one action.
4. A post-dated cheque is not in the ledger before deposit and shows in the forecast on its date.
5. A returned cheque reopens the invoice and posts the bank charge.
6. A transfer between two group companies posts an intercompany pair that matches.
7. A guarantee expiring in 30 days raises the reminder to its owner.
8. The forecast includes approved bills, expense schedules, post-dated cheques and legal renewals, per currency, and each item drills to its document.
9. RLS: company B cannot read company A's accounts, statements, cheques or guarantees.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Reconciliation by ordered rules with a stated reason, accepted in one click.** *Recommended:* rule-based suggestions that always say why, with split and group matching, and no automatic posting without acceptance. The alternative is automatic posting of high-confidence matches, which can be turned on later per rule once the matching has proved itself.
2. **Post-dated cheques stay off the ledger until deposit.** *Recommended:* keep them in a memo register and the forecast, and post at deposit. The alternative posts them on receipt to a cheques-in-hand account, which overstates cash on hand for cheques that cannot be deposited yet.
3. **A 13-week forecast by default.** *Recommended:* 13 weeks, weekly, per company and currency, with manual items allowed and a horizon setting. The alternative is a monthly 12-month view, which hides the near-term low points that matter for payments.
