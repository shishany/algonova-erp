# Phase 05 — Finance

## Plan

1. Prompt `prompts/phase-05-finance.md` (added by the session that started this one, merged into the branch).
2. Migration A: `ledger` (accounts, group accounts, journal types, dated settings, posting rules, periods, entries, lines, deferrals) and `ar` (invoices, lines, receipts, allocations) with guards.
3. Migration B: permissions and the *Accountant* and *Finance manager* role templates.
4. `@algonova/finance`: posting service, manual journals, reversal, periods, deferrals, invoices, credit notes, receipts, allocation, provisioning of the chart template.
5. Database tests from the acceptance lists (`general-ledger.md` §10, `invoicing-and-receivables.md` §10).
6. Invoice and journal entry list and object pages from screen definitions.
7. Report, roadmap, gates, PR.

## Report

**Status: a first slice of phase 05, not the whole phase.** The ledger and posting service and invoicing and receivables are built and tested. Eight of the ten specifications, the Group context and the `packages/ui` design refresh are **not built** (full list below). `typecheck`, `lint`, `test` (132) and `build` pass; `pnpm test:db` passes (100 tests, 18 of them new) after `pnpm db:reset`.

### What was built

- **Database** (`20261211100000_ledger_receivables.sql`, `20261211100100_phase05_permissions.sql`): 17 new company tables in `ledger` and `ar`, all with the standard columns, RLS on `company_id`, the audit trigger and the cross-company guard tests (the guard now scans both schemas). Rules held by the database whatever the caller does: entries balance in the base currency (deferred constraint trigger) and in each foreign currency; posted entries and lines are never updated or deleted, only reversed once; issued invoices and receipts are fill-once; allocations never exceed the receipt or the invoice balance; control accounts take postings only from their sub-ledger; required and forbidden dimensions per account; closed and soft-closed periods per module group.
- **Posting service** (`ledger.post`, `postEntry`): posting profiles resolve accounts by event, role, tax code and business line (dated, first match wins, a missing rule stops the document with a message); idempotent per source type, id and version; a difference within the dated tolerance goes to the rounding account; the entry is written in the same transaction as its document.
- **Commands** (all Zod-checked, permission-checked, idempotent, audited): account create, year periods, period soft-close/close/reopen (own right, reason, change log), manual journal (approver right above the dated threshold), journal reversal (original date if open, else first open day), deferral create and release (1,000.00 over 3 months gives 333.33, 333.33, 333.34), invoice issue (tax per line from dated rates, due date from payment terms, foreign currency from dated rates), credit note (cannot exceed remaining credit), receipt record, oldest-first allocation suggestion, allocation with realised exchange difference, receipt reversal.
- **Provisioning** (`pnpm db:finance`): a 19-account Algonova chart template mapped to group accounts, journal types, numbering series (never reset), posting rules, dated settings (tolerance 0.05, manual journal threshold 50,000, each with its source) and fiscal years 2026 and 2027, for the three companies.
- **Web**: *Invoices* and *Journal entries* list and object pages (with lines) drawn from screen definitions, under a new *Finance* menu group, in both languages. **Not walked through in a browser this session.**

### Acceptance (specification §10 lists)

- General ledger: 1, 2, 3, 5, 6, 8, 9 covered by tests; 4 (a failed source is not saved) is covered through the invoice with a missing rule; **7 (revaluation) not built**.
- Invoicing and receivables: 1, 2, 3, 4, 10 covered; the realised exchange difference is tested as well. **5 (credit limit and exception workflow), 6, 7 (promises, disputes), 8 (cut-over of interim items), 9 (salesperson sees own customers) not built.**

### Not built (honest list)

- **Design language and Group context (ADR-0010):** none of it. No `packages/ui` changes (pill, soft and gold buttons, split create button, `KpiCard` delta, trend and target bar, card shell, density token), no finance manager workspace, no Group choice in the company switcher, no group permission, no edits to the seven existing specifications that ADR-0010 lists. The brief puts these first within the phase; this session built the posting core first because every finance screen depends on it. They are the next session's start.
- **Specifications not started:** intercompany and consolidation, payables, tax management (the return itself; `ar.tax_by_code` gives output tax by code for it), cash and banks, budgets, fixed assets, financial statements and close, finance workspace.
- **Ledger:** revaluation, recurring and allocation journals, manual-journal workflow approval and segregation-of-duties rules (the approver right is the interim control), attachment threshold check, year-end close, opening-balance and chart uploads, group-chart sharing, foreign-currency deferrals, the general ledger report and journal voucher print.
- **Receivables:** drafts and the submitted state, invoice approval workflow, credit limit warning and exception, dunning, promises, disputes, aging read model, write-off, intercompany invoices, conversion of open interim billing and receipts at cut-over, deferral schedule on invoice lines, e-invoice fields (ZATCA Phase 2 is deferred, ADR-0002).
- **Screens:** no create forms and no buttons on the new pages; issuing and posting run through the commands.

### Decisions I took (tell me if you disagree)

1. **One chart template** of 19 accounts; the owner's real chart replaces it at cut-over.
2. **Period state per module group** is five columns on the period (ledger, receivables, payables, assets, banks) rather than a child table.
3. **Credit notes** reduce the invoice's open balance directly (not through an allocation), and use the invoice's posting rules.
4. **Customer must be active** to be invoiced; a draft or blocked customer is refused.
5. **Allocation is same-currency only**; the realised difference is the amount at the receipt's rate less the amount at the invoice's rate, posted as its own entry.
6. **Tax codes for sales only**: purchase codes are refused on invoices.
7. **Soft-closed posting right** is its own permission (`ledger.period.post_soft_closed`).

### What you must do and test

1. `pnpm db:reset`, `pnpm db:engine`, `pnpm db:operations`, `pnpm db:finance`, then sign in.
2. Open **Finance → Invoices** and **Journal entries** (empty until documents are issued through the commands or tests).
3. Confirm the chart template, the 0.05 rounding tolerance and the 50,000 manual journal threshold with finance.
4. For the gate (a month of Algonova's books in parallel with Zoho Books) provide the chart, opening balances and the month's documents.

## Part 2 — design step, Group context and finance workspace (branch `phase-05b-finance-group`, PR #20 was already merged)

### What was built

- **Design language (ADR-0010, `packages/ui`):** `Button` variants `primary` (pill), `soft`, `next` (gold, Navy text; `accent` kept as an alias), `quiet`, plus `SplitCreateButton`; `KpiCard` gained one action, a peek, a target bar and a computed-at line; new `WorkCard` (card shell with loading, empty, stale and error states) and `WorkspaceGrid` (1, 2, 3 or 4 columns). The style guide shows the new buttons in both languages.
- **Group context:** migration `20261212100000_group_context.sql` adds the permissions `consol.group.view` and `consol.group.drill`, the *Group viewer* role template, `core.my_group_ids()`, a trigger that stops a signed-in company administrator from granting a group permission, and `consol.group_overview(parent)`: one row per company (parent and descendants), aggregates only, converted to the parent's currency at the dated rate of today, every use written to the command log. The company switcher shows **Group — all companies** only to holders of the permission; pages that edit records ask the person to pick a company. The seed now makes Algonova Jordan and Oman subsidiaries of Algonova Saudi Arabia (local data only).
- **Finance overview page** (`/finance`, new first item of the Finance menu): money owed (with overdue, peek of the five oldest and a *Chase n* action that opens the invoice list), revenue and cost this month, periods open; four cards (bills, cash, budget, tax) show an honest empty state until their modules exist. In the Group context it shows group totals and a by-company table with each rate and the date, marked provisional because intercompany is not removed yet.
- **Fix:** switching language now refreshes the page, so server-drawn pages change language at once (before, the page stayed in the old language until a reload).
- **Tests:** 4 new database tests (`group.db.test.ts`): group row per company with dated rates, hidden from everyone else, no company rows visible to a group user, an administrator cannot grant the group permission, use is logged. `pnpm test:db` 104 pass on a fresh `db:reset`.
- **Browser walk-through** (local stack, English and Arabic, right-to-left): finance overview, invoices list and object page, journal list, Group view and the pick-a-company state all render; Arabic labels, dates and money are correct after a reload.

### Not built in this part (carry over)

Edits to the seven existing specifications; consolidation proper (perimeter, intercompany, elimination, `consol.group.drill` screens); tax management; cash and banks; payables; budgets; fixed assets; statements; the click-budget browser tests; the card arrangement and simple/full choice per person. The test gaps for revaluation, credit limits, promises, disputes, cut-over conversion and salesperson row scope stay open because those features are not built yet (a test needs the feature).

### What you must do and test

1. `pnpm db:reset`, `pnpm db:engine`, `pnpm db:operations`, `pnpm db:finance`, `pnpm db:create-staff`, then give yourself the Group: run `select core.admin_grant_membership('<your user id>', '00000000-0000-4000-8000-0000000000a1', array['company_administrator','group_viewer'], true);` against the local database (a company administrator cannot grant it, by design).
2. Open **Finance → Finance overview**, then choose **Group — all companies** in the switcher. Approve or change the look (pill buttons, soft buttons, the card shell) before the rest of the screens are built (finance-workspace.md §11 decision 4).
3. Hosted database: migration `20261212100000_group_context.sql` is for the owner to apply; read-only check: `select exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'consol' and p.proname = 'group_overview');`

## Handover

Next in this phase, in this order: (1) owner approves the look on the finance overview (part 2); (2) the seven edits to the existing specifications, then consolidation (perimeter, intercompany, elimination, drill); (3) tax management and cash and banks; (4) payables; (5) financial statements and close, budgets, fixed assets; (6) the ledger and receivables gaps above, starting with revaluation and credit limits. Migrations `20261211100000` and `20261211100100` are applied locally only; never run them against a hosted database (give the owner the files and a read-only check).
