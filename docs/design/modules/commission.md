# Commission — العمولات

| | |
| --- | --- |
| **Group** | Sales (`docs/module-catalogue.csv` #52, the commission part; targets in phase 08) |
| **Schema** | `commission` |
| **Phase** | 04 (referrals, rates, commission lines on receipts, statements, salesperson portal); posting and payment 05; targets and tiered plans 08 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0008) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0008) |

## 1. Purpose and scope

A salesperson who brings a client to Algonova earns commission on the money that client pays for Algonova's services, for as long as the client stays, on every business line and every renewal. This module records who referred each client, each salesperson's rate, a commission line for every amount received, and the payout statements that settle them. The rule in force at Algonova:

> commission = amount received for services, before VAT × (1 − deduction) × the salesperson's rate

With today's values (deduction 20%, rates 5% or 10%) a salesperson earns 4% or 8% of what the client paid. All three values are dated configuration, never constants in code.

**In scope**
- Salespeople: freelance (partner role) and staff (employee role) parties marked as salespeople.
- Dated rates per salesperson, from the plan's allowed rates.
- The commission plan: method, deduction, allowed rates, statement frequency, all dated.
- Referrals: one referring salesperson per client per company, dated.
- Commission lines created from each receipt of a referred client, with snapshots of base, deduction and rate.
- Reversals: a reversed receipt reverses its line, or claws it back in the next statement when it was already settled.
- Payout statements per salesperson and currency: draft, approval, paid.
- The salesperson's portal: their clients, the work and payments of those clients, their commission and statements.

**Out of scope**
- Posting commission expense and the payable, and paying statements through the bank: finance, phase 05. Phase 04 records the payment reference.
- Sales targets, team quotas, tiered and range-based plans, commission by margin or by collection days: phase 08, as other plan methods on the same records.
- Commission on purchases or rebates from suppliers: phase 09 (#164).
- Payroll payment of commission to staff salespeople: HR, phase 07 (reads approved statements).

**Depends on:** the core (commands, numbering, workflow, notifications, dated configuration, portal users), `parties.md` (salespeople, clients), `requests-and-jobs.md` (receipts and re-charges in phase 04), finance receipts (from phase 05), `currencies-and-rates.md`.

**Used by:** CRM (referral offered at lead qualification), finance (05: posting and payment), HR (07: staff commission in payroll), dashboards (08).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Salesperson | مندوب المبيعات | A person party with the partner role (freelance) or the employee role, marked as a salesperson |
| Referral | الإحالة | The record that a salesperson brought a client, from a date |
| Rate | نسبة العمولة | The salesperson's percentage, dated |
| Deduction | الخصم المسبق | The percentage removed from the amount received before the rate applies, dated |
| Commission base | أساس العمولة | The amount received for services, before VAT, excluding re-charged fees and markups |
| Commission line | سطر العمولة | One receipt's commission, with the base, deduction and rate it used |
| Clawback | استرداد العمولة | A negative line that recovers commission already settled when its receipt is reversed |
| Statement | كشف العمولة | The lines settled together for one salesperson, currency and period |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/commission.md`).

## 3. Business processes

```mermaid
flowchart LR
  R[Referral<br/>client → salesperson<br/>from date] --> P[Receipt for a job<br/>of that client]
  P --> L[Commission line<br/>earned]
  L --> S[Statement draft<br/>salesperson, currency, period]
  S --> A{Approval}
  A -- approved --> Y[Paid<br/>date, reference]
  A -- returned --> S
  P -. reversed .-> V{Line settled?}
  V -- no --> X[Line reversed]
  V -- yes --> C[Clawback line<br/>next statement]
```

### 3.1 Salespeople and rates

1. A commission administrator marks a person party as a salesperson (`parties.md` §3.4: `is_salesperson` on the employee role, or the partner role for freelancers) and gives the **rate**, chosen from the plan's allowed rates (today 5% or 10%), with a valid-from date and a reason.
2. A rate change is a new dated row, approved (scenario *Salesperson rate*). It applies to receipts dated on or after its valid-from date; lines already created keep their snapshot.
3. A salesperson who stops working with Algonova gets a valid-to date on the role; referrals stay, and lines stop for receipts after that date unless the plan says commission continues for former salespeople (dated setting; default: stops).

### 3.2 Referrals

1. The commission administrator records a **referral**: client (customer party), salesperson, company, valid from (the referral date) and a note. A client has at most one referring salesperson per company at any date; the referral covers every business line and every service of that company, including renewals, with no end date.
2. A referral may be offered when a lead with a referring salesperson is qualified (`crm.md` §3.1); it is recorded only by the administrator.
3. Changing the salesperson ends the current referral on a date and starts a new one the next day; receipts follow the referral valid on their receipt date.
4. A referral can be shared with group companies (record sharing) when the owner decides that the referral covers them; otherwise each company records its own.

### 3.3 Commission lines

1. Every receipt recorded for a referred client creates one **commission line** (in phase 04 from `work.job_receipt.recorded`; from phase 05 from finance receipt allocations to invoices). The line stores:
   - base = the receipt amount allocated to service amounts, before VAT; re-charged fees and their markup are never in the base; zero receipts make no line;
   - deduction % and rate % valid on the receipt date (snapshots);
   - commission = round(base × (1 − deduction ÷ 100) × rate ÷ 100, currency decimals), round half up;
   - currency (the receipt's), receipt date as `earned_on`, client, job or invoice, business line, salesperson, referral.
2. Partial receipts earn partially; each receipt is its own line.
3. Status: *earned* → *in statement* → *paid*; or *reversed*.
4. Lines are never edited. A correction is a reversal and a new line.

### 3.4 Reversals and clawbacks

1. When a receipt is reversed (`work.job_receipt.reversed`, later the finance reversal), its line is **reversed** if it is still *earned*.
2. If the line is already *in statement* (draft statement), it is removed from the statement and reversed.
3. If the statement is approved or paid, a **clawback line** with the negative commission is created, earned on the reversal date, and is picked up by the salesperson's next statement in that currency. A statement whose total would be negative is carried forward, never paid out negative.

### 3.5 Statements

1. The commission administrator prepares statements on the plan's frequency (weekly or monthly; dated setting) or on demand: one per salesperson and currency, period from / to, containing every *earned* line and clawback with `earned_on` up to the period end not in another statement.
2. The draft lists the lines by client and job, with base, deduction, rate and commission; the total is the sum of the lines.
3. **Submit** runs the *Commission statement* scenario. On approval the lines become *in statement* and locked.
4. **Paid** records the paid date and payment reference (phase 04); from phase 05 the payment is made in cash and banks, which marks the statement paid and posts it. Cancelling an unpaid statement releases its lines back to *earned*.
5. The salesperson is notified when a statement is approved and when it is paid; the approved statement is printable and visible in their portal.

### 3.6 The salesperson's portal

A salesperson with a portal sign-in (security: portal user linked to their own party, *Party* scope) sees only:
- the clients referred to them, in every business line;
- per client, the list of jobs with status and billed, paid and unpaid amounts before VAT;
- their commission lines and statements.

Never notes, owners, costs, margins, re-charged fees, other clients or other salespeople. A salesperson whose role has ended, or whose sign-in is switched off, sees nothing.

## 4. Data model (`commission` schema)

All tables are company data with the standard columns.

### 4.1 plan, plan_setting

| Object | Key fields | Notes |
| --- | --- | --- |
| **plan** | key, name_en/ar, method (referral; later: tiered, target, margin), active | Phase 04 delivers the *referral* plan |
| **plan_setting** | plan, deduction_pct (numeric(7,4)), allowed_rates (set of numeric(7,4)), statement_frequency (weekly, monthly), continue_after_role_end (bool), valid_from, valid_to, source_ref, approved_by | Dated configuration; Algonova's first row: 20%, {5, 10}, monthly, false, from 6 Nov 2026, source "owner decision" |

### 4.2 salesperson_rate, referral

| Object | Key fields | Notes |
| --- | --- | --- |
| **salesperson_rate** | salesperson (→ person party), plan, rate_pct, valid_from, valid_to, reason, approved_by | Periods never overlap; rate in the plan's allowed set on its date |
| **referral** | client (→ customer party), salesperson, plan, valid_from, valid_to, note | At most one per client and company on a date (exclusion constraint) |

### 4.3 line

| Field | Type | Rules |
| --- | --- | --- |
| salesperson, client, referral | links | |
| source_kind, source_id | enum: job_receipt, receipt_allocation, reversal; id | Unique per source and kind (idempotent) |
| job / invoice, business_line | links | For reports |
| base_amount | numeric(19,4) | ≥ 0 for normal lines; negative for clawbacks |
| deduction_pct, rate_pct | numeric(7,4) | Snapshots |
| commission | numeric(19,4) | §3.3 |
| currency | code | |
| earned_on | date | Receipt or reversal date (Riyadh) |
| status | enum: earned, in_statement, paid, reversed | |
| statement | → statement | Set exactly when in statement or paid |
| reverses_line | → line | Clawbacks and reversals |

### 4.4 statement

| Field | Type | Rules |
| --- | --- | --- |
| number | text | Numbering series |
| salesperson, currency | links | |
| period_from, period_to | date | period_to ≥ period_from |
| total | numeric(19,4) | Σ lines; ≥ 0 to be paid |
| status | enum: draft, in_approval, approved, paid, cancelled | |
| paid_on, payment_ref | date, text | Required when paid |
| carried_forward | numeric(19,4) | Negative balance moved to the next statement |

## 5. Rules and calculations

1. **Formula:** commission = round(base × (1 − deduction ÷ 100) × rate ÷ 100, currency decimals), half up, per receipt. Example: 10,000.00 SAR received, deduction 20%, rate 10% → 800.00 SAR; rate 5% → 400.00 SAR.
2. **Base:** service amounts received, before VAT. Re-charged fees, markups and free work are excluded by their kind, not by a flag typed by users.
3. **Dated values:** deduction, allowed rates and the salesperson's rate are read on the receipt date; no percentage lives in code.
4. **One referral per client and company at a date;** the referral valid on the receipt date decides the salesperson.
5. **Idempotent:** the same receipt never creates two lines; replaying events changes nothing.
6. **Currencies:** lines and statements stay in the receipt's currency; one statement per currency; no conversion.
7. **Never negative payouts:** a negative statement total is carried forward.
8. **Dates:** receipt dates and periods are Riyadh business dates.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Salesperson rate | rate change, salesperson kind (partner, employee) | Management |
| Referral change | client has lines in the last 12 months | Management |
| Commission statement | total in base currency, salesperson kind | Finance manager; management above a threshold |
| Plan setting change | setting changed | Management, then finance manager |

**Events published:** `commission.referral.recorded`, `.ended`; `commission.rate.approved`; `commission.line.earned`, `.reversed`, `.clawed_back`; `commission.statement.submitted`, `.approved`, `.paid`, `.cancelled`.

**Listens to:** `work.job_receipt.recorded`, `.reversed` (phase 04); `finance.receipt.allocated`, `.reversed` (phase 05); `masterdata.party.merged` (moves referrals and lines); `crm.lead.qualified` (offers a referral when the lead has a referring salesperson).

## 7. Screens, reports and KPIs

**Screens**
- **Salespeople** list and page: party, kind, current rate and rate history, referred clients, earned and paid per currency, portal access.
- **Referrals** list (filters: salesperson, client, business line activity) with *record*, *change* and *end*.
- **Commission lines** list (filters: salesperson, status, currency, period, client) with the formula shown per line.
- **Statements** list and page: lines by client and job, totals, approval, paid; *prepare statements* action per frequency.
- **Plan** settings (dated).
- **Salesperson portal:** my clients, client work and payments, my commission, my statements.

**Print outputs:** commission statement (bilingual) for the salesperson.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Commission earned | Σ commission of lines earned in the period, per currency |
| Commission outstanding | Σ commission of lines earned or in an approved, unpaid statement |
| Referred revenue | Σ base of lines earned in the period, per currency |
| Commission cost ratio | Σ commission ÷ Σ receipts of referred clients, per currency |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Commission administrator (management by default) | Salespeople, rates (through approval), referrals, statements |
| Finance manager | Approve statements; record payment; read all |
| Finance user | Read lines and statements |
| Business line admin | See whether a client is referred (yes or no), not the salesperson's rate or commission |
| Salesperson (portal) | Their own clients, those clients' jobs with billed, paid and unpaid amounts, their lines and statements |
| Auditor | Read everything |

**Field restrictions:** rates and commission amounts are visible only to the commission administrator, finance and the salesperson concerned.

## 9. Data migration and import

**Upload templates:** salespeople rates, referrals.

**Phase 04 migration (Algonova's current operations system):**
1. Salespeople → person parties (by `parties.md`) with their rate from their creation date.
2. The deduction setting → the first plan setting row (20%, from 6 Nov 2026, source "owner decision").
3. Referrals → `referral` with their referral dates; the one-per-client rule is checked.
4. Commission lines → `line` with their original snapshots, sources (job receipts as migrated) and status.
5. Statements → `statement` with status, period, paid date and payment reference.
6. Portal sign-ins are not moved: each salesperson is invited again.
7. Reconciliation per salesperson and currency: earned, in statement and paid totals equal the earlier system's.

## 10. Acceptance checks

1. A receipt of 10,000.00 SAR from a client referred to a 10% salesperson with a 20% deduction creates one line of 800.00 SAR; replaying the event creates no second line.
2. A rate change from 5% to 10% valid from 1 March gives 5% on a receipt of 28 February and 10% on one of 1 March; earlier lines keep 5%.
3. A re-charged fee receipt creates no line; a free job creates no line.
4. Reversing a receipt whose line is *earned* reverses the line; reversing one whose line is in a paid statement creates a clawback line in the next statement.
5. A statement whose total would be negative cannot be paid; the balance carries forward.
6. A second referral for the same client and company on overlapping dates is refused.
7. Statements are one per salesperson and currency; SAR and OMR lines never share a statement.
8. A salesperson's portal shows only their referred clients' jobs and payments and their own lines; a business line admin sees only that a client is referred.
9. No commission percentage is found in code (guard test: deduction and rates come only from `plan_setting` and `salesperson_rate`).
10. RLS: company B cannot read company A's plans, rates, referrals, lines or statements.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Earned on money received:** commission is earned per receipt, on the service amount received before VAT, never on the invoice amount (decided, ADR-0008). A salesperson is paid only for money Algonova has, and partial payments earn partially. This is the rule confirmed for Algonova on 6 Nov 2026.
2. **Rates and deduction as dated configuration:** the 20% deduction and the 5% / 10% rates are dated rows with a source and approval; a change applies to receipts after its date and never alters past lines (decided, ADR-0008).
3. **Clawback instead of blocking reversals:** reversing a receipt whose commission was already settled creates a negative line in the salesperson's next statement (decided, ADR-0008), rather than refusing the reversal or editing a paid statement.
