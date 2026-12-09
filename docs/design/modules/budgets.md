# Budgets and budget control — الموازنات ومراقبة الموازنة

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #35 Budgets and budget control) |
| **Schema** | `budget` |
| **Phase** | 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

A budget says what each cost centre, business line or project may earn and spend. This module holds budgets with versions, compares them to actuals and commitments, and warns or blocks when spending would exceed them.

**In scope**
- Budgets by account and dimension (cost centre, business line, project, branch) and period.
- Versions: original, revised, forecast; revision through approval.
- Budget rates (`currencies-and-rates.md`, budget rate versions).
- Control on commitments: modes none, warn, block.
- Actual versus budget with drill to the ledger; copy and roll-forward.

**Out of scope**
- Sales targets: `crm.md` (phase 08 for targets).
- Detailed project budgets and cost-to-complete: phase 08 (projects).

**Depends on:** `general-ledger.md`, `organisation.md`, `currencies-and-rates.md`, `payables.md`, `company-expenses.md`.
**Used by:** `payables.md` and requests (control), dashboards, `financial-statements.md` (budget columns).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Budget | موازنة | The planned amounts for a year |
| Version | إصدار | One state of the budget: original, revised, forecast |
| Commitment | التزام | Approved spending not yet in the ledger |
| Control mode | وضع الرقابة | None, warn or block |
| Variance | الانحراف | Actual minus budget |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/budgets.md`).

## 3. Business processes

```mermaid
flowchart LR
  B[Budget draft] --> AP{Approval}
  AP --> O[Original version]
  O --> R[Revision draft] --> AP2{Approval} --> RV[Revised version]
  RV --> CT[Control at approval<br/>of bills and expenses]
  CT --> V[Actual vs budget]
```

### 3.1 Building a budget
1. The finance manager opens a budget year per company with a budget rate version. Lines: account (or account group), dimensions, amounts per month.
2. Lines are entered on the grid, uploaded, copied from last year's actuals or budget with an uplift percentage, or spread by even, seasonal or custom phasing.
3. Cost centre owners (department heads) enter their own lines for their cost centres; the finance manager consolidates and submits.
4. Approval by the owner makes it the **original** version.

### 3.2 Revisions and forecasts
A **revision** is a copy with changes, approved through the workflow, that becomes the active version from a date; earlier versions stay for comparison. A **forecast** is a version not used for control.

### 3.3 Control
1. Each account class has a control mode per company: **none**, **warn**, **block**.
2. The check runs when a bill, expense or claim is approved (and, in phase 06, a purchase order): available = budget to date of the period range (monthly, quarterly or annual per setting) − actual − commitments.
3. **Warn** shows the overspend on the approval page; **block** stops approval unless a budget exception is approved (workflow).
4. **Commitments** are approved unpaid bills, approved expenses and claims, and later approved purchase orders not yet billed.

### 3.4 Actual versus budget
The variance report compares any two versions or a version and actuals, by account, dimension and period, in the company's base currency (group view in the reporting currency, `consolidation.md`). Every cell drills to ledger entries.

## 4. Data model (`budget` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **budget** | company, fiscal_year, name, rate_version, status | |
| **version** | budget, kind (original, revised, forecast), number, valid_from, status (draft, approved, superseded) | |
| **line** | version, account, cost_centre, business_line, project, branch, period, amount, currency | Amount in the company's base currency; foreign planned amounts converted at the version's budget rate |
| **control_setting** | company, account_class, mode, period_basis, valid_from | Dated configuration |
| **exception** | document, amount over, reason, state | Approved by workflow |
| **commitment** (read model) | company, source, account, dimensions, amount, date | Rebuilt from events |

## 5. Rules and calculations

1. Exact decimals; amounts in base currency; foreign amounts converted at the budget rate with the rate stored.
2. Dimensions on a line must be valid in the period (`organisation.md`).
3. Available = budget − actual − commitments, for the control period basis.
4. A version approved is immutable; changes are a revision.
5. Control modes and thresholds are dated configuration; Algonova starts at **warn** for expense classes and **none** for income classes.
6. Unconfirmed cost centres accept budget lines but are flagged.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Budget approval | company, year, total | Finance manager, then owner |
| Budget revision | company, change total | Finance manager, then owner |
| Budget exception | amount over, account class | Finance manager |

**Events published:** `budget.version.approved`, `budget.exception.requested`, `.approved`, `budget.threshold.reached`.
**Listens to:** `ledger.entry.posted`, `ap.bill.approved`, `expenses.expense.approved`, `ap.claim.approved`, `org.cost_centre.confirmed`.

## 7. Screens, reports and KPIs

**Screens:** budget grid (account by month for a dimension, spreadsheet-like), versions list, revision compare, control settings, exceptions worklist, actual versus budget (with drill), commitments list, upload pages.
**Print outputs:** budget pack, variance report.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Budget used | Actual + commitments ÷ budget, year to date |
| Over-budget lines | Count of lines over budget |
| Variance of cost per business line | Actual − budget per business line |
| Exceptions pending | Count and total |
| Forecast vs budget | Forecast total − budget total |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Cost centre owner | Enter lines for own cost centres; read their variance |
| Finance manager | Build, submit, revise, control settings |
| Owner | Approve |
| Business line admin | Read variance for their business lines |
| Auditor | Read with history |

Row scope: *Departments* for cost centre owners; *Business lines* for business line admins.

## 9. Data migration and import

Upload template: budget lines. The first budget year is loaded from the current budget workbook; there is no earlier budget history in the platform. Reconciliation: totals per account and month equal the source.

## 10. Acceptance checks

1. A cost centre owner sees and edits only their cost centres' lines.
2. A bill approval over the available budget warns on a *warn* account and is blocked on a *block* account until an exception is approved.
3. Approved unpaid bills reduce the available amount before they are paid.
4. A revision keeps the original; comparing the two shows the change by line.
5. A foreign planned amount uses the version's budget rate and stores it.
6. A variance cell drills to the ledger entries behind it.
7. RLS: company B cannot read company A's budgets.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Control mode: warn for expenses, none for income.** *Recommended:* start with warnings on expense accounts and no control on income, and move individual account classes to block as the budgets prove reliable. The alternative is block from the start, which stops payments whenever a budget is wrong.
2. **Budgets by cost centre and business line.** *Recommended:* lines carry both dimensions, with cost centres coming from departments (`organisation.md` §3.4), so a department head budgets their own cost centre and the owner sees each business line. The alternative is account-only budgets, which cannot show who is responsible.
3. **Commitments count from approval.** *Recommended:* approved unpaid bills, expenses and claims count against the budget immediately (and purchase orders in phase 06). The alternative counts only posted actuals, which lets overspending go unseen until it is paid.
