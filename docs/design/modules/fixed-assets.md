# Fixed assets — الأصول الثابتة

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #36 Fixed assets) |
| **Schema** | `assets` |
| **Phase** | 05 (leases #41 in phase 09) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

The company owns equipment, vehicles, furniture and software that last more than a year. This module keeps the register, depreciates assets monthly, and records revaluation, transfer, count and disposal, posting each through the ledger.

**In scope**
- Asset register with categories, locations, custody and dimensions.
- Acquisition from a bill or opening balance.
- Depreciation: straight line and reducing balance; monthly run.
- Revaluation, transfer (location, cost centre, company), sale and scrap.
- Physical count and custody handover.

**Out of scope**
- Leases and right-of-use assets: phase 09.
- Maintenance and fleet: phases 08 and later.
- Tax depreciation books: not in this phase.

**Depends on:** `general-ledger.md`, `payables.md` (acquisition), `invoicing-and-receivables.md` (sale), `organisation.md`, `consolidation.md` (transfers between companies), `parties.md` (employees).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Asset | أصل | An item capitalised and depreciated |
| Category | فئة الأصل | Sets method, life and accounts |
| Depreciation | الإهلاك | Spreading cost over the life |
| Net book value | القيمة الدفترية | Cost less accumulated depreciation |
| Custody | العهدة | The person responsible for the asset |
| Disposal | الاستبعاد | Sale or scrap |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/fixed-assets.md`).

## 3. Business processes

```mermaid
flowchart LR
  B[Bill line above threshold] --> A[Asset created<br/>in service]
  O[Opening upload] --> A
  A --> D[Monthly depreciation]
  A --> T[Transfer]
  A --> R[Revaluation]
  A --> C[Count]
  A --> X[Sale or scrap]
```

### 3.1 Acquiring
1. A bill line marked *capitalise*, or above the dated capitalisation threshold for its category, creates an asset in draft with the cost, supplier, bill link, category, in-service date and dimensions.
2. The asset becomes **in service** on activation; depreciation starts from the in-service month.
3. Opening assets are uploaded with cost, accumulated depreciation, in-service date and remaining life.

### 3.2 Depreciation
1. The category gives method (**straight line**, **reducing balance** with a rate), useful life, residual value, and the accounts.
2. The **schedule** is shown on the asset before it is activated and recalculates after a revaluation or a life change (from that month, never retroactively).
3. A monthly job per company and period creates the depreciation entries by asset with the asset's dimensions; it is idempotent and skips closed periods into a worklist.

### 3.3 Revaluation
A revaluation sets a new carrying value through approval; the difference goes to the revaluation reserve; the schedule recalculates.

### 3.4 Transfer
A transfer changes location, cost centre, branch or custodian from a date (depreciation follows the cost centre from that date). A transfer to another company posts an intercompany pair (disposal at net book value in one, acquisition in the other) through the mirror (`consolidation.md` §3.2).

### 3.5 Count
A count session by location lists the expected assets; staff confirm by scan or tick on mobile; differences (missing, extra, damaged) go to a worklist and are resolved by transfer, disposal or note.

### 3.6 Disposal
**Sale** creates a sales invoice in receivables and posts gain or loss against net book value; **scrap** posts the loss. Depreciation runs up to the disposal month.

### 3.7 Custody
An asset has one custodian at a time (an employee party). A handover records both people and the date and produces a handover form; leaving staff trigger an asset return task (`personal-tasks.md`).

## 4. Data model (`assets` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **category** | code, name_en/ar, method, life_months, rate, residual_pct, asset account, accumulated account, expense account, gain_loss account, valid_from | Dated configuration |
| **asset** | number, company, category, name_en/ar, serial, bill_line, cost, currency, in_service_on, residual, status (draft, in_service, disposed), location, custodian, cost_centre, business_line, project, branch, source (bill, opening) | |
| **depreciation_run**, **depreciation_row** | company, period, status; asset, amount, accumulated | |
| **revaluation** | asset, date, old_value, new_value, reserve, approved_by | |
| **transfer** | asset, from, to, date, kind, intercompany pair | |
| **count_session**, **count_line** | location, date; asset, found state | |
| **disposal** | asset, date, kind (sale, scrap), proceeds, invoice, gain_loss | |
| **handover** | asset, from_person, to_person, date, form | |

## 5. Rules and calculations

1. Exact decimals; amounts in the company's base currency; foreign-currency cost converted at the acquisition rate.
2. **Straight line:** monthly = (cost − residual) ÷ life months; the last month takes the remainder. **Reducing balance:** monthly = opening net book value × rate ÷ 12, never below residual.
3. **Capitalisation threshold** is dated configuration per category with a source.
4. Depreciation starts the month of the in-service date and stops the month of disposal.
5. A posted depreciation run is reversed, never edited.
6. An asset with postings is never deleted; a disposed asset stays visible.
7. Cost centre and business line must be valid on each depreciation month.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Asset activation | category, cost | Finance manager above the dated threshold |
| Revaluation | asset, change | Finance manager, then owner |
| Disposal | asset, proceeds, loss | Finance manager |
| Intercompany transfer | asset, companies | Finance manager of both companies |

**Events published:** `assets.asset.activated`, `assets.depreciation.posted`, `assets.asset.transferred`, `.revalued`, `.disposed`, `assets.count.completed`.
**Listens to:** `ap.bill.posted`, `ledger.period.closed`, `hr.employee.left`.

## 7. Screens, reports and KPIs

**Screens:** assets list (by category, location, custodian), asset page (cost, schedule, history, documents, custody), acquisitions worklist (bill lines to capitalise), depreciation run job and log, transfers, revaluations, disposals, count sessions with mobile scan, upload pages.
**Print outputs:** asset register, depreciation schedule, handover form, disposal voucher.
**KPIs:**

| KPI | Formula |
| --- | --- |
| Net book value | Cost − accumulated depreciation, per currency |
| Depreciation this month | Total posted |
| Assets without custodian or location | Count |
| Fully depreciated assets in use | Count |
| Count differences open | Count |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Asset accountant | Register, run depreciation, transfers, disposals |
| Finance manager | Approve activation, revaluation, disposal |
| Employee | See assets in their custody; confirm handover |
| Auditor | Read with history |

## 9. Data migration and import

Upload templates: categories, assets with opening balances, locations. Reconciliation: cost and accumulated depreciation per category equal the source trial balance accounts.

## 10. Acceptance checks

1. A bill line above the threshold creates a draft asset linked to the bill.
2. A straight-line asset of 12,000.00 with 1,000.00 residual over 60 months depreciates 183.33 for 59 months and 183.53 in the last month, ending at the residual of 1,000.00.
3. The monthly run posts once per period; rerunning does nothing; a closed period goes to the worklist.
4. A transfer to another cost centre moves the next month's depreciation to the new cost centre.
5. A sale posts gain or loss and creates an invoice; depreciation stops in the disposal month.
6. An intercompany transfer posts matching entries in both companies.
7. A count marks a missing asset into the worklist.
8. RLS: company B cannot read company A's assets or runs.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Two methods now: straight line and reducing balance.** *Recommended:* build these two with dated rates and lives per category; add others when a client needs them. The alternative adds units-of-production and other methods now, which Algonova does not use.
2. **A capitalisation threshold per category, dated.** *Recommended:* a threshold below which a purchase is expensed, set by the finance manager and recorded with its source; Algonova's amount is the owner's to confirm. The alternative capitalises everything, which fills the register with small items.
3. **Transfers between companies through the intercompany mirror.** *Recommended:* an asset moving to another company posts as a disposal and an acquisition at net book value through the mirror, so the group figures stay correct. The alternative records a manual journal in each company, which breaks intercompany matching.
