# Financial statements and period close — القوائم المالية وإقفال الفترة

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #39 Financial statements) |
| **Schema** | `statements` |
| **Phase** | 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

The statements are how the owner and the authorities read the books: trial balance, profit and loss, balance sheet, cash flow and notes, for each company and for the group. This module defines the statements as data, runs them for any period and dimension, and drives the month-end close.

**In scope**
- Statement definitions as data: rows, columns, formulas, comparatives.
- Trial balance, general ledger report, account and party statements.
- Profit and loss, balance sheet, cash flow (indirect), notes and schedules.
- Per company and for the group (`consolidation.md`).
- The close checklist and sign-off.
- The statement pack in both languages.

**Out of scope**
- Statutory filings of annual accounts and audit working papers: later.
- Segment reporting beyond business lines: later.

**Depends on:** `general-ledger.md`, `consolidation.md`, `budgets.md`, `reporting-and-kpis.md` (templates, period sign-off).
**Used by:** `finance-workspace.md`, the owner's overview.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Statement definition | تعريف القائمة | Rows and columns that make a statement |
| Trial balance | ميزان المراجعة | Balances of all accounts for a period |
| Comparative | مقارنة | A column for a prior period, year or budget |
| Close checklist | قائمة الإقفال | The ordered tasks that close a month |
| Pack | حزمة القوائم | The statements and notes printed together |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/financial-statements.md`).

## 3. Business processes

```mermaid
flowchart LR
  L[Ledger and group ledger] --> D[Statement definitions<br/>rows, formulas]
  D --> S[Statements for a period<br/>and context]
  S --> P[Pack, both languages]
  C[Close checklist] --> SO[Sign-off]
  SO --> P
```

### 3.1 Definitions
A definition has rows (heading, account range or group account list, formula over other rows, total, spacer), columns (period, year to date, prior period, prior year, budget, variance, company or business line columns), and a statement kind. Rows refer to **group accounts**, so the same definition serves a company (by its mapped accounts) and the group. Companies add rows or columns through a change set; Algonova's delivered definitions are the system layer.

### 3.2 Running a statement
A user picks company or Group, period (month, quarter, year, custom), dimension filter (business line, cost centre, project), comparative columns and currency presentation. Every figure drills to the ledger (company context) or to company and account (Group context). A statement shows when it was computed and whether it includes soft-closed periods.

### 3.3 Trial balance and ledger reports
The trial balance lists opening, movement and closing per account, by dimension if asked, and must balance. The ledger report and account or party statements list entries with running balances.

### 3.4 Cash flow
The indirect method starts from profit and adjusts by changes in accounts grouped by each account's **cash flow category** (operating, investing, financing), reconciling to the change in bank and cash accounts. A reconciliation line shows any unexplained difference.

### 3.5 Notes and schedules
Schedules attach to the pack: assets and depreciation, receivables aging, payables aging, tax position, related party balances (intercompany), and account breakdowns chosen by the finance manager.

### 3.6 The month-end close
1. The **close checklist** is an ordered list with live checks: bank accounts reconciled; receipts and payments allocated; depreciation posted; deferral releases posted; revaluation posted; accruals posted; tax register reconciled to ledger; intercompany pairs resolved; budget variance reviewed; trial balance balanced; no draft documents in the month.
2. A blocker (a failing live check) must be cleared or accepted with a reason.
3. Department heads sign off their area (`reporting-and-kpis.md` period sign-off); the finance manager soft-closes, then closes.
4. In the parent company the finance manager then runs the consolidation (`consolidation.md` §3.6).

### 3.7 The pack
The pack prints in Arabic, English or both, with company details, period, statements, notes and sign-off names; the group pack adds the perimeter and rates used.

## 4. Data model (`statements` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **definition** | key, kind (balance_sheet, income, cash_flow, trial_balance, custom), name_en/ar, version, valid_from, valid_to | System and company layers |
| **row** | definition, order, kind, label_en/ar, group_accounts, formula, sign, level | |
| **column** | definition, order, kind, period shift, source (actual, budget), label | |
| **run_log** | company or group, definition, period, parameters, computed_at, rows hash | For audit and reproducibility |
| **checklist_template**, **checklist** | key, tasks, check function; company, period, task states, accepted_with_reason | |
| **pack_template** | key, sections, languages | |

## 5. Rules and calculations

1. Exact decimals; statements show amounts in the company's base currency, or the reporting currency in the Group context with the rate date.
2. The balance sheet balances (assets = liabilities + equity); a failure shows as a blocker and never as a plug.
3. Statement formulas refer to rows and group accounts only, never to hard-coded accounts of one company.
4. Comparatives use the same definition version; a changed definition marks affected comparatives.
5. A statement over a soft-closed period shows a banner; over an open period it shows *provisional*.
6. The checklist's live checks are code functions registered per module; no check is a free-form query.
7. Sign-off is per area and period; the close needs all areas signed.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Statement definition change | definition, company | Finance manager |
| Close sign-off | company, period | Department heads, then finance manager |
| Accept a failing check | check, reason | Finance manager |

**Events published:** `statements.close.started`, `.signed_off`, `statements.pack.issued`, `statements.blocker.accepted`.
**Listens to:** `ledger.period.softclosed`, `ledger.period.closed`, `consol.version.signed_off`, every module's close check events.

## 7. Screens, reports and KPIs

**Screens:** statements page (choose definition, period, context, comparatives), trial balance, ledger report, account and party statements, definition editor (rows and columns), **close monitor** (checklist with live checks and who is blocking), pack builder, upload (none).
**Print outputs:** statement pack (both languages), trial balance, ledger report, close sign-off sheet.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Close progress | Completed tasks ÷ total tasks for the current period |
| Days to close | Business days from period end to close |
| Blockers open | Count |
| Gross and net margin | From the income statement |
| Current ratio | Current assets ÷ current liabilities |
| Net working capital | Receivables + stock − payables (stock in phase 06) |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Accountant | Run statements and reports, work the checklist |
| Department head | Sign off their area |
| Finance manager | Definitions, close, pack |
| Owner | Read all, Group context, sign-off of the group |
| Auditor | Read everything with history |
| Business line admin | Statements restricted to their business lines (net) |

## 9. Data migration and import

No data is migrated; definitions are delivered. Opening statements start from the cut-over entry. Reconciliation: the first trial balance equals the opening trial balance of the current books.

## 10. Acceptance checks

1. The trial balance balances for any company, period and dimension filter, and every row drills to entries.
2. The balance sheet balances; a deliberate imbalance in test data shows as a blocker.
3. The cash flow statement reconciles to the change in bank and cash accounts with a zero unexplained line.
4. The same definition produces a company statement and the group statement.
5. Closing is refused while any failing check is unaccepted; accepting records who and why.
6. A pack prints in Arabic, English and both, with correct direction.
7. A business line admin sees statements for their business lines only.
8. RLS: company B cannot run or read company A's statements or checklists.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Statements are data, not code.** *Recommended:* rows and columns are definitions that finance can adjust through change sets, and Algonova delivers the standard ones. The alternative is fixed statements in code, which need a release for every new row or country.
2. **Cash flow by the indirect method with a category on each account.** *Recommended:* indirect, with a cash flow category per account set when the chart is created. The alternative is the direct method from bank movements, which needs every bank movement categorised.
3. **A close checklist with live checks.** *Recommended:* an ordered monthly checklist whose checks run against the data, with blockers that must be cleared or accepted with a reason. The alternative is a manual tick list, which cannot catch an unreconciled account.
