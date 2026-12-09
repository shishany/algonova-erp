# Company expenses — مصروفات الشركة

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #34, the company-expense part; claims and corporate cards in phase 05) |
| **Schema** | `expenses` |
| **Phase** | 04 (expenses to pay, recurring expenses, expected expenses, approval, payment record); vendor bills, payments and posting 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0009) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0009) |

## 1. Purpose and scope

A company pays suppliers, subscriptions, government fees, rent, freelancers and renewals. Until the ledger and payables are built in phase 05, Algonova needs to know what it must pay, when, for which business line and cost centre, and what it already paid, so that the daily overview, the margin per business line and the expected cash are right. This module records the company's own expenses, their recurring schedules, their approval and their payment, and gives the list of expected expenses for the next 12 months. From phase 05, vendor bills and payments replace the interim records, which become read-only (the same approach as interim billing in `requests-and-jobs.md`, ADR-0008).

**In scope**
- Expenses to pay: payee, category, amount, tax as printed on the supplier's invoice, currency, due date, dimensions (business line, cost centre, project, client).
- Recurring expenses: a schedule that creates each occurrence ahead of its due date.
- Approval before payment, by amount and category.
- Recording the payment: date, paid from (bank or cash account name until cash and banks exist), reference, proof.
- Cancelling an expense not yet paid; reversing a paid one with a reason.
- Expected expenses for the next 12 months: open expenses, future occurrences of schedules, and expected renewal costs of company legal documents.
- Splitting an expense over several cost centres or business lines by percentage.

**Out of scope**
- Fees paid for a client and re-charged with a markup: recorded once, as a re-charge on the job (`requests-and-jobs.md` §3.6). They show in this module's lists as *paid for a client*, read-only.
- Employee expense claims, petty cash and corporate cards: phase 05 (#33, #34).
- Vendor bills, three-way match, payment runs, bank reconciliation and posting: phase 05 (#28, #31).
- Payroll: phase 07.
- Commission payouts: `commission.md`.

**Depends on:** the core (commands, numbering, workflow, notifications, collaboration attachments, dated configuration, the job service), `parties.md` (payees as supplier parties), `organisation.md` (business lines, cost centres, projects, `org.cost_centres_of`), `tax-codes.md` (tax code of the expense), `currencies-and-rates.md`, `company-legal-documents.md` (renewal costs).

**Used by:** the daily overview (expenses to pay), dashboards (costs and margin per business line, phase 08), finance (phase 05: migration of open items into payables), company legal documents (actual renewal costs).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Expense | مصروف | An amount the company must pay or has paid, for its own costs |
| Payee | المستفيد | The supplier, authority or person paid. A party with the supplier role |
| Category | فئة المصروف | The kind of expense: supplier, subscription, government and legal renewals, rent, utilities, freelance, other. Dated configuration |
| Schedule | جدول التكرار | The rule that creates a recurring expense's occurrences |
| Occurrence | الاستحقاق | One expense created by a schedule |
| Expected expense | مصروف متوقع | An amount the company will have to pay in the next 12 months |
| Paid for a client | مدفوع عن العميل | A fee paid on a client's behalf, kept as a re-charge on the job |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/company-expenses.md`).

## 3. Business processes

```mermaid
flowchart LR
  S[Schedule<br/>monthly, quarterly, annual] -- N days ahead --> O[Occurrence]
  M[Manual expense] --> D[Draft]
  O --> D
  D --> A{Approval<br/>by amount}
  A -- approved --> DUE[Due]
  DUE --> P[Paid<br/>date, account, reference]
  DUE --> C[Cancelled<br/>with reason]
  P -. correction .-> R[Reversed]
  L[Legal document<br/>renewal] --> P
```

### 3.1 Recording an expense

1. A user with `expenses.expense.create` (finance user) records an expense: company (the paying company; its base currency is proposed), payee (a supplier party; the light party form of `parties.md` is offered when it does not exist), category, title, amount before tax, tax code and tax amount as printed on the supplier's invoice (optional in phase 04), total, currency, invoice number and date, due date, and the supplier's invoice as an attachment.
2. **Dimensions:** business line, cost centre, project and client (optional). The cost centre is proposed from the requester's cost centres (`org.cost_centres_of`, `organisation.md` §3.4) and from the category's default; the person may change it. An expense can be **split** over several cost centres or business lines by percentage.
3. The expense is created as **draft**. Submitting it starts the approval (§6); without an applicable workflow it becomes **due** at once.

### 3.2 Recurring expenses

1. A schedule holds everything an expense needs plus the frequency (monthly, quarterly, half-yearly, annual, or every N months), the day of the month (clamped to the month's end), the start, an optional end date or count, and the amount (fixed, or *variable*: the occurrence is created with the last amount and marked *amount to confirm*).
2. A job creates each occurrence a number of days before its due date (default 30, dated configuration) as **due** if the schedule was approved and the amount is fixed, otherwise as **draft**.
3. Occurrences do not wait for the previous one to be paid: a late payment never stops the next occurrence.
4. Changing a schedule applies to occurrences not yet created; ending it stops future ones. Existing occurrences stay as they are.

### 3.3 Paying

1. A user with `expenses.expense.pay` records the payment: paid date (today or earlier), paid from (an account name from a company list until cash and banks exist in phase 05), reference, and the proof (attachment). Partial payments are allowed; the expense stays due until fully paid.
2. A paid expense is not edited. A mistake is corrected by **reversing** the payment (with a reason, through approval) and recording it again.
3. Cancelling is possible only for an unpaid expense, with a reason. Nothing is deleted.

### 3.4 Expected expenses

The expected list covers the next 12 months, per company and currency, never converted:
- open expenses (draft and due) on their due date, *overdue* when the due date has passed;
- future occurrences of active schedules not yet created, computed from the schedule;
- expected renewal costs of company legal documents on their expiry date (`company-legal-documents.md` §3.4);
- re-charges awaiting payment are not expenses and are not listed.

The daily overview groups them as overdue, this week (to Saturday), later this month and later.

### 3.5 From phase 05

When payables are built, open interim expenses are moved into vendor bills (with their attachments and dimensions), schedules become recurring vendor bill templates, and the interim records become read-only. Paid interim expenses stay as history for the margin reports; the opening balances of the ledger are set by finance.

## 4. Data model (`expenses` schema)

All tables are company data with the standard columns; extendable ones carry `custom`.

| Object | Key fields | Notes |
| --- | --- | --- |
| **category** | code, name_en/ar, default_cost_centre, default_business_line, default_tax_code, valid_from, valid_to | Dated configuration per company, seeded from an Algonova list |
| **expense** | number (series), company, payee (→ party), category, title, invoice_no, invoice_date, net_amount, tax_code, tax_amount, total, currency, due_on, status (draft, submitted, due, partly_paid, paid, cancelled), cancel_reason, schedule (→ schedule), occurrence_no, legal_document (→ `legaldocs.document`, optional), amount_to_confirm (bool) | Number at submit; amounts exact decimals |
| **expense_split** | expense, cost_centre, business_line, project, client (→ party), share_pct | One row of 100% when not split; shares total 100% |
| **payment** | expense, paid_on, amount, paid_from (→ paid_from_account), reference, state (recorded, reversed), reversal_reason | Sum of recorded payments ≤ total |
| **paid_from_account** | code, name_en/ar, kind (bank, cash, card) | Interim list until cash and banks (phase 05) |
| **schedule** | company, payee, category, title, net_amount, tax_code, currency, amount_kind (fixed, variable), frequency, every_n_months, day_of_month, start_on, end_on, max_count, lead_days, splits (template), status (draft, active, ended) | Approved once; creates occurrences |
| **expected** (reporting view) | company, source (expense, schedule, legal_document), item, on_date, amount, currency, state (overdue, due) | Read model; no table |

## 5. Rules and calculations

1. **Money.** Exact decimals; `total = net_amount + tax_amount`; every amount keeps its currency. Totals across currencies are shown per currency, never summed without a dated rate (CLAUDE.md rule 5).
2. **Tax.** Phase 04 records the tax as printed on the supplier's invoice; the tax code is proposed by determination (`tax-codes.md`) from the payee's tax status and the category. Input-tax recovery is finance's (phase 05).
3. **Splits** total exactly 100%; split amounts are rounded per line to the currency's decimals and the difference goes to the largest share.
4. **Payment** amounts are positive; the sum of recorded payments never exceeds the total; *paid* when equal.
5. **Paid date** is a Riyadh business date, today or earlier.
6. **Occurrence dates.** The due date of occurrence *n* = start shifted by *n* × the frequency, on the schedule's day clamped to the month's end. Each occurrence is created once (unique schedule + occurrence number).
7. **Dimensions on the due date.** Cost centre, business line and project must be valid on the due date (`organisation.md` §5 rule 3). An unconfirmed cost centre is accepted and flagged.
8. **Never deleted.** Drafts and due expenses are cancelled with a reason; payments are reversed; schedules are ended.
9. **Re-charges** are never recorded here; a re-charge on a job appears in the expense lists through a read view as *paid for a client*.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Expense approval | company, category, total (in base currency at the dated rate), business line, payee is new | Approver above the company threshold (dated configuration) |
| Schedule approval | category, amount per occurrence, frequency | Same as expense approval, on the yearly amount |
| Payment reversal | amount, age of payment | Finance manager |

**Segregation of duties (starter rules, *warn*):** the person who records an expense should not approve it; the person who approves should not record the payment.

**Events published:** `expenses.expense.submitted`, `.approved`, `.due`, `.overdue`, `.paid`, `.cancelled`, `expenses.payment.reversed`, `expenses.schedule.activated`, `.ended`, `expenses.occurrence.created`.

**Listens to:** `legaldocs.document.renewed` (record the renewal cost when the renewal command asks for it), `work.job_recharge.recorded` (to show it read-only as paid for a client), `org.cost_centre.confirmed` (clear flags on open expenses), `masterdata.party.merged`.

## 7. Screens, reports and KPIs

**Screens**
- **Expenses** list: number, payee, category, title, due, total, currency, status, business line, cost centre; filters by status, due period, category, business line, company; saved views (*To pay this week*, *Overdue*, *Amount to confirm*).
- **Expense** object page: header (status, due, total, payee), lines of split, payments, attachments, approval history, link to the legal document or schedule.
- **Record payment** dialog; **Cancel** and **Reverse payment** actions.
- **Schedules** list and page, with the next five occurrences shown.
- **Expected expenses** worklist: overdue, this week, later this month, next 12 months, per currency.
- **Upload** pages for expenses and schedules.

**Print outputs:** expense voucher (PDF, both languages), expected expenses report.

**KPIs**

| KPI | Formula |
| --- | --- |
| Expenses overdue | Count and total per currency of due expenses with due date before today |
| Expenses due this month | Total per currency of expenses and occurrences due this calendar month |
| Expenses this month vs last month | Paid this month ÷ paid last month, per currency |
| Cost per business line | Paid expenses per business line and month, from splits, per currency |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Finance user | Record, submit, split, pay, cancel; schedules; read all |
| Finance manager | Approve per workflow; reverse payments; categories and paid-from accounts |
| Business line admin | Read expenses tagged to their business line (net per month), never others |
| Company administrator | Read all; categories |
| Auditor | Read everything with history |

**Row scope:** *Company* for finance; *Business lines* for business line admins (`security-and-roles.md` §3.2). **Field rights:** payment references and proofs visible to finance only.

## 9. Data migration and import

**Upload templates:** expenses (open and paid, with payments), schedules, categories, paid-from accounts.

**Phase 04 migration (Algonova's current operations system):**
1. Expense categories → seeded categories (supplier, subscription, government and legal renewals, freelance, other).
2. Each expense → `expense` with its split (business line from the workstream, project, client), its payment when paid, and its link to the legal document when it was a renewal.
3. Recurring expenses: the latest unpaid occurrence of each chain becomes a schedule starting on its due date; paid occurrences stay as history linked to the schedule.
4. Fees paid for a client and re-charged are **not** migrated here; they go to job re-charges (`requests-and-jobs.md` §9).
5. Reconciliation: same count and total per company, currency and status; same total of paid amounts per month.

## 10. Acceptance checks

1. A monthly schedule starting 31 Jan creates occurrences due 28 Feb (29 in a leap year) and 31 Mar; each is created 30 days ahead, once, even if the previous one is unpaid.
2. An expense of 11,500 SAR with a threshold of 10,000 SAR goes to approval; below the threshold it becomes due on submit.
3. A paid expense cannot be edited; reversing its payment needs a reason and approval and returns it to due.
4. A 60/40 split of 1,000.01 SAR gives 600.01 and 400.00; shares not totalling 100% are refused.
5. Expected expenses list the open expenses, the next occurrences of schedules and the legal document renewal costs, per currency, never summed across currencies.
6. A re-charge recorded on a job shows in the expense list as paid for a client and cannot be edited there.
7. A business line admin sees only expenses tagged to their business line.
8. RLS: company B cannot read company A's expenses, splits, payments, schedules, categories or paid-from accounts.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Interim expenses until payables:** phase 04 records company expenses and their payments here; in phase 05 vendor bills and payments replace them and the interim records become read-only (recommended). This matches interim billing (ADR-0008) and lets the current operations system be retired in phase 04; the alternative waits for phase 05 and keeps expenses in the old system until then.
2. **Recurring expenses as schedules that create occurrences ahead:** a schedule creates each occurrence a set number of days before it is due, whether or not the previous one was paid (recommended). Today the next occurrence is created only when the previous one is marked paid, so a late payment hides the next one.
3. **Approval above a company threshold, Algonova starting at zero:** expenses above a dated company threshold need approval before they are due; Algonova starts at zero, so the owner approves every expense as today, and can raise the threshold later without a release (recommended).
