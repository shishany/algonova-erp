# Invoicing and receivables — الفوترة والذمم المدينة

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #27 Accounts receivable, #29 Invoicing and e-invoicing, #162 Credit management, #163 Collections and disputes) |
| **Schema** | `ar` |
| **Phase** | 05 (e-invoice clearance and reporting deferred, ADR-0002) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

Algonova bills clients for jobs, agreements and renewals and collects the money. Today jobs carry an amount billed and receipts against it, recorded as interim records (`requests-and-jobs.md` §3.5). This module issues tax invoices and credit notes, records receipts and allocates them, shows who owes what and for how long, and runs credit limits and collections. Invoices carry every field that e-invoicing needs, so that adding clearance later needs no change to stored data (ADR-0002).

**In scope**
- Sales invoices, credit notes and debit notes, from a source or free-standing.
- Receipts, advances, allocation, write-off.
- Aging, statements, balance confirmations, reminders (dunning).
- Credit limits, credit blocks and exceptions.
- Collections worklist, promises to pay, dispute cases.
- Allowance for doubtful debts.
- Handover of the interim billing and receipts of phase 04.

**Out of scope**
- Clearance, reporting to the authority, QR and the hash chain: deferred (ADR-0002); only their fields are stored.
- Payment gateway links and cards: catalogue #43, phase 08.
- Subscriptions and point of sale billing: phase 09.

**Depends on:** `general-ledger.md`, `tax-codes.md`, `parties.md`, `currencies-and-rates.md`, `numbering.md`, `document-flow.md`, `organisation.md`.
**Used by:** `requests-and-jobs.md`, `agreements-and-renewals.md`, `commission.md` (release on receipt), `consolidation.md` (intercompany invoices), dashboards.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Invoice | فاتورة | A tax invoice to a customer |
| Credit note | إشعار دائن | Reduces an invoice |
| Receipt | سند قبض | Money received |
| Allocation | التسوية | Matching a receipt to invoices |
| Advance | دفعة مقدمة | A receipt not yet allocated |
| Credit limit | الحد الائتماني | The most a customer may owe |
| Promise to pay | وعد بالسداد | A customer's committed date, recorded |
| Dispute | نزاع | A customer's objection to an invoice |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/invoicing-and-receivables.md`).

## 3. Business processes

```mermaid
flowchart LR
  S[Job, agreement,<br/>renewal, order] --> D[Draft invoice]
  D --> A{Approval}
  A --> I[Issued and posted]
  I --> R[Receipt allocated]
  I --> C[Credit note]
  I --> O[Overdue]
  O --> K[Reminder, promise,<br/>dispute]
  R --> PD[Paid]
```

### 3.1 Issuing an invoice
1. An invoice is created from a source through document flow (a job milestone, a scheduled agreement invoice, a renewal) or by hand. Lines come from the source with tax code, dimensions and the link back.
2. Tax is determined per line (`tax-codes.md`); the invoice shows tax by rate; the supply date is stored.
3. Credit check: if the customer's exposure plus this invoice exceeds the limit, the invoice goes to the credit exception workflow (§3.6).
4. Approval by amount; **issue** assigns the number from a never-reset series (`numbering.md`), posts through the ledger, and publishes `ar.invoice.issued`.
5. An issued invoice is never edited; a mistake is corrected by a credit note and a new invoice.

### 3.2 Credit and debit notes
A credit note references one invoice and cannot exceed its remaining credit. It reverses tax and income, and either reduces the open balance or is refunded through payables. A debit note adds a charge to an invoice.

### 3.3 Receipts and allocation
1. A receipt records customer, date, amount, currency, method (bank transfer, cheque, cash, card), bank account and reference, with proof.
2. The **allocation sheet** proposes the open invoices oldest first and fills them in; the person can change amounts or select others. Partial allocation is allowed. An unallocated amount stays as an **advance**.
3. One receipt may cover several invoices; one bank line may cover several customers (split at reconciliation, `cash-and-banks.md`).
4. Allocation posts the settlement, with a realised currency difference when the rates differ (`general-ledger.md` §3.6), and publishes `ar.receipt.allocated` (commission release listens to it).
5. Reversing a receipt needs a reason and approval and reopens the invoices.

### 3.4 Aging, statements and reminders
- **Aging** buckets (current, 1–30, 31–60, 61–90, over 90) are dated configuration.
- A **statement** and a **balance confirmation** print per customer, in both languages.
- **Reminders:** steps by days overdue and customer segment (dated configuration) send through notifications; each is logged on the invoice. Reminders, contacts, promises and disputes are owned by the `collections` schema (ADR-0012); a dispute pauses only its disputed amount (`collections-and-disputes.md`).

### 3.5 Collections and disputes
*Detailed in `collections-and-disputes.md` (#163), which owns reminders, contacts, promises and disputes from the first build; the summary below stays for context.*
1. The **collections worklist** lists customers by overdue value and age, with last contact, next promise and owner.
2. The collector records a contact, a **promise to pay** (date and amount; a missed promise returns the customer to the worklist), or opens a **dispute case** (reason, invoice, owner, due date, outcome: accepted, credit note, rejected).
3. Dispute outcomes act on the invoice: a credit note for accepted disputes.

### 3.6 Credit limits
*Detailed in `credit-management.md` (#162): exposure formula, checks, requests, exceptions, blocks, score and review.*
A limit is set per customer and company (dated). Exposure = open invoices + approved orders not yet invoiced + advances (negative). Over the limit the document goes to *Credit exception* (approval by amount and customer segment); a **credit block** on a customer stops new orders and invoices unless approved. Limit requests go through the workflow engine.

### 3.7 Allowance and write-off
A monthly job proposes the allowance from aging rates (dated); posting is by approval. A write-off needs approval, reverses tax where the law allows (a flag on the tax code), and keeps the invoice visible as written off.

### 3.8 From phase 04
Interim invoices and receipts become read-only history marked *interim*. Open interim items are converted into issued invoices (with their original external reference) and receipts, so aging starts correct at cut-over.

## 4. Data model (`ar` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **invoice** | number, company, customer (→ party), kind (invoice, credit_note, debit_note), original_invoice, issue_date, supply_date, due_date, currency, rate fields, net, tax, total, status (draft, submitted, issued, partly_paid, paid, written_off, cancelled), uuid, counter, source link, intercompany flag, einvoice fields (type, previous_hash null until built) | Fill-once after issue |
| **invoice_line** | invoice, line_no, description, qty, unit, price, discount, tax_code, tax_rate, tax_base, tax_amount, einvoice_category, exemption reason, dimensions, deferral schedule | |
| **receipt** | number, company, customer, date, amount, currency, rate fields, method, bank_account, reference, unallocated, status (recorded, reversed) | |
| **allocation** | receipt, invoice, amount, realised_difference, date | Sum ≤ receipt and ≤ invoice balance |
| **credit_limit** | Not in this schema: the dated limit lives in `masterdata.credit_limit` (`parties.md` §4.9) and is changed only through the parties command; `credit-management.md` reads it | |
| **dunning_step**, **contact_log**, **promise**, **dispute_case** | Not in this schema: they belong to the `collections` schema (`collections-and-disputes.md` §4; ADR-0012) | |
| **aging** (read model) | company, customer, bucket, amount, currency | |

## 5. Rules and calculations

1. **Exact decimals;** every amount keeps its currency; totals across currencies are shown per currency unless a dated rate converts them.
2. `total = net + tax`; tax per line at the code's rate on the supply date; invoice rounding per line at the currency's decimals, with the difference to the largest line.
3. **Never-reset invoice counter** per company and series; no gaps by design (cancellation of a draft does not consume a number).
4. A credit note cannot exceed the invoice's remaining credit; allocation cannot exceed receipt or invoice balance.
5. **Business dates** are Riyadh dates; due date from payment terms (`parties.md`).
6. **Intercompany** invoices create their mirror and use partner accounts (`consolidation.md` §3.2).
7. Posted documents are reversed, never edited (CLAUDE.md rule 3).

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Invoice approval | company, total (base), customer segment, source kind | Finance manager above the dated threshold |
| Credit exception | customer, over-limit amount, segment | Finance manager, then owner |
| Receipt reversal | amount, age | Finance manager |
| Write-off | amount, age | Finance manager, then owner |
| Credit limit request | customer, requested limit | Finance manager |

**Segregation of duties (starter rules, *warn*):** the person who issues an invoice does not approve its credit exception; the person who records a receipt does not reverse it.
**Events published:** `ar.invoice.issued`, `.credited`, `.overdue`, `.paid`, `ar.receipt.recorded`, `.allocated`, `.reversed`, `ar.dispute.opened`, `.closed` (kept as aliases of the `collections` events, ADR-0012) and `ar.credit.blocked` (kept as an alias of the `credit` event).
**Listens to:** `work.job.billable`, `agreements.invoice.due`, `commission.statement.approved`, `masterdata.party.merged`, `bank.line.matched`.

## 7. Screens, reports and KPIs

**Screens:** invoices list and object page (lines, tax, flow, receipts, history, send and print), new invoice (split create from jobs, agreements), receipts list and the **allocation sheet**, customer account page (balance, aging, open items, limit, disputes), collections worklist, disputes, credit exceptions, aging monitor, dunning job, upload pages (opening invoices, receipts).
**Print outputs:** tax invoice and credit note (both languages, QR slot reserved), statement, balance confirmation, reminder letter, receipt voucher.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Overdue receivables | Open invoices past due, total per currency (and in reporting currency with the rate date) |
| Days sales outstanding | Receivables ÷ credit sales × days, trailing 90 days |
| Collection rate | Receipts in the month ÷ invoices due in the month |
| Promises kept | Promises kept ÷ promises due |
| Disputed value | Open dispute invoices' balance |
| Credit used | Exposure ÷ limit, top customers |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Billing user | Create and submit invoices and credit notes |
| Finance manager | Approve, reverse, write off, credit limits |
| Collector | Worklist, reminders, promises, disputes; read receipts |
| Salesperson | Read their customers' balances and invoices (scope *Own* and *Business lines*) |
| Auditor | Read with history |
| Customer (portal) | Own invoices, statements, balance (*Party* scope) |

Bank references on receipts are visible to finance only.

## 9. Data migration and import

Upload templates: opening invoices, opening receipts and advances, credit limits. From the current books: open invoices with original number, date, tax, balance and currency per company; from phase 04: interim items (§3.8). Reconciliation: open balance per customer and currency equals the source; aging per bucket equals the source.

## 10. Acceptance checks

1. An invoice with two tax rates shows tax by rate and posts income and tax accounts per the profile.
2. Issuing twice does nothing the second time; the number is the next in the series with no gap after a cancelled draft.
3. A credit note above the remaining credit is refused.
4. A receipt of 1,000.00 against invoices of 600.00 and 700.00 allocates 600.00 and 400.00 oldest first and the rest stays on the second invoice.
5. An invoice over the credit limit goes to the exception workflow; a blocked customer cannot get a new invoice without approval.
6. A missed promise returns the customer to the worklist the next day.
7. A dispute pauses reminders for its invoice.
8. Interim items converted at cut-over give the same aging as before conversion.
9. A salesperson sees balances of their own customers only.
10. RLS: company B cannot read company A's invoices, receipts, limits or cases.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Interim billing becomes invoices at cut-over.** *Recommended:* convert open interim items into issued invoices with their original reference, and keep paid ones as read-only history. This matches ADR-0008. The alternative starts invoicing only for new work, which leaves two aging lists.
2. **Allocation suggests oldest first, and the person decides.** *Recommended:* the sheet proposes oldest first, allows any change and partial amounts, and keeps leftovers as advances. The alternative allocates automatically, which is faster but wrong whenever a customer pays a specific invoice.
3. **Credit limits warn and route, they do not hard-stop.** *Recommended:* exceeding the limit sends the document to an exception workflow, and only a customer on a credit block is stopped. The alternative is a hard stop on every excess, which blocks sales over small excesses.
