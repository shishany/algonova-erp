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

## Part 3 — approval screenshots, ADR-0010 spec edits, tax, cash and banks (branch `phase-05c-tax-cash`; PR #21 was merged, CI green)

### Waiting for the owner: approval of the look

**The owner's approval of the finance overview look is pending.** No further screens were built, and none should be until the owner answers. Screenshots (demo figures, light theme): [English](phase-05/finance-en.png), [Arabic](phase-05/finance-ar.png), [Group, English](phase-05/finance-group-en.png), [Group, Arabic](phase-05/finance-group-ar.png). One thing to look at: *Chase 2* appears twice on the company view (the gold button at the top and the button on the card).

### What was built

- **Spec edits (ADR-0010):** `screen-engine.md` and `notifications.md` were already done in phase 03. Now also `security-and-roles.md`, `data-model-conventions.md`, `reporting-and-kpis.md`, `daily-overview.md` and `organisation.md`.
- **Tax** (`20261213100000_tax_management.sql`, `modules/finance/src/tax.ts`): quarterly filing profile and return periods (Saudi company), dated return boxes, the register built from issued invoices and credit notes, late documents moved to the next open period, adjustments, recovery factor, checklist before *prepare*, filing, settlement entry. Role template *Tax accountant*. 8 database tests (checks 1, 2, 3, 4, 7, 8 of the specification).
- **Cash and banks** (`20261213100100_cash_banks.sql`, `banking.ts`, `statement-file.ts`): bank and cash accounts with restricted details, CSV import that adds nothing the second time, matching with a stated reason, one action to receive and split over invoices, charges and interest, unmatch, reconciliation and sign-off, transfers (also between currencies), received and post-dated cheques including return, 13-week forecast. 8 database and 2 unit tests (checks 1–5, 9; 8 in part).
- Receipt functions moved to `receipts.ts` and the posting service to `posting.ts`, so bank matching and cheques reuse them.
- Gates: `typecheck`, `lint`, `test` (134), `build`, `format:check` pass; `test:db` 120 pass after `db:reset`.

### Not built

- **Screens** for tax and cash (waiting for the look approval); the *Cash position* and *Tax return status* cards still say the part is not set up. No printouts.
- **Waits for payables:** input tax and reverse charge rows in the register (check 5), payment of the VAT payable and the *paid* status, withholding tax and certificates (check 6), issued cheques, bills in the forecast.
- **Cash, later:** guarantees (check 7), transfers between group companies (check 6), deposit slips, cash counts, cheque books, *Cashier* role, fuzzy matching, access log for reading bank details.
- **Workflow approvals** (§6 of both specifications): for now a permission is the approval (finance manager files, sets the recovery factor, signs off, approves transfers above 50,000).

### Decisions I took (tell me if you disagree)

1. The register is filled by a command (on *prepare*), not by listening to events.
2. Exports and domestic zero-rated sales share box 3: invoices do not yet record the place of supply.
3. Saudi company files quarterly; bank defaults are 5 days matching window, 30 days unmatched limit, transfer approval above 50,000. All dated configuration.
4. A chart template of 25 accounts (was 19): VAT payable, tax adjustments, unrecovered VAT, bank charges, interest, currency exchange in transit.
5. Each bank account needs its own ledger account limited to its currency.

### What you must do and test

1. Look at the four screenshots and approve or change the look.
2. `pnpm db:reset`, `pnpm db:engine`, `pnpm db:operations`, `pnpm db:finance`, `pnpm db:create-staff`, then `pnpm test:db`.
3. Confirm with the tax adviser: the return box numbers and names, and quarterly filing.
4. Hosted database: apply `20261213100000_tax_management.sql` then `20261213100100_cash_banks.sql`. Read-only check: `select to_regclass('tax.return_period') is not null and to_regclass('bank.account') is not null;`
5. The web server on port 3000 of your laptop runs from `OneDrive\Documents\GitHub\algonova-erp`, an older copy of the repository, not from `C:\dev\algonova-erp`.

## Part 10 — budgets and fixed assets (branch `phase-05j-budgets-assets`)

### Plan

1. PR #35 was merged first; this branch starts from `main`. Read `budgets.md` and `fixed-assets.md` in full. 2. One additive migration with two new schemas (`budget`, `assets`), every table with RLS and the standard columns. 3. Commands on the existing command bus in `budgets.ts` and `assets.ts`, and the budget check inside the bill command. 4. Database tests in the style of `payables.db.test.ts`, one file per module. 5. Gates, docs, PR. No screens: no acceptance check of either specification needs one.

### What was built

- **`20261226100000_budgets_fixed_assets.sql`** (no earlier table changed):
  - **Budgets.** `budget.budget`, `budget.version` (original, revised, forecast; an approved version is immutable), `budget.line` (account, cost centre, business line, project, branch, month, base amount, the planned amount, its currency and the stored budget rate), dated `budget.control_setting` (with a source) and `budget.exception`. Row policies on the lines let a cost centre owner read and write only their own cost centres (the centre's responsible party is an employee linked to the person's sign-in). Functions: `budget.check_line` (available = budget − actual − commitments over the month, quarter or year of the setting), `budget.compare`, `budget.variance` (flags an unconfirmed cost centre) and `budget.variance_drill` (the ledger lines behind a cell).
  - **Fixed assets.** Dated `assets.category` (method, life or rate, residual, the five accounts, capitalisation threshold with its source), `assets.asset`, `assets.schedule_anchor`, `assets.depreciation_run` and `_row`, `assets.revaluation`, `assets.transfer`, `assets.disposal`, `assets.handover`, `assets.count_session` and `_line`. The depreciation schedule is **computed, never stored** (`assets.schedule`) from the anchors, so a revaluation or a life change restarts it from its month and never touches earlier months. `assets.due` is what a month's run would post, `assets.dims_on` gives the cost centre in force at the end of a month, `assets.book` the gross, accumulated and net figures, and `assets.my_offers` / `assets.offer_accept` are how the buying company sees and accepts an offer from the selling one.
  - Permissions (`budget.*`, `assets.*`, also in `core/identity/src/permissions.ts`) and two role templates, **Cost centre owner** and **Asset accountant**. The owner (company administrator) holds `budget.version.approve`; the finance manager decides exceptions and approves revaluations and disposals.
- **Commands** (`budgets.ts`, `assets.ts`): create budget, version, revise, save lines (idempotent per key and month; foreign amounts at the version's budget rate, stored), approve version, set control (dated, with a source), request and decide an exception; create category and asset, scan a bill, activate, run depreciation (once per period, rerun does nothing, a closed period waits as a `blocked` run and posts when reopened), reverse a run, revalue, transfer, transfer to another company and accept it in the buying company, dispose (sale or scrap), hand over, open, record, complete and resolve a count.
- **Budget control in the bill.** `createBillDocument` now checks every bill's lines against the active version: a warn account returns `budgetWarnings` and goes through; a block account refuses unless `budgetExceptionIds` lists an approved exception that covers the key and the overspend, which is spent by that bill and cannot be used again. A finance-approved claim passes the same check and its own amount is not counted twice. Bills post to the ledger when they are entered, so an approved unpaid bill is in the actual before it is paid (§10 #3); a commitment is an expense claim approved by its manager and not yet by finance.
- **Starting values** follow the owner's decisions of 9 Dec 2026: warn for expense accounts, none for income, dated from 1 Jan 2026 with that source (`provisionBudgets`, called by `provisionFinance`). Capitalisation thresholds are entered per category with their source; **the amount is still the owner's to confirm.**
- **One small change in receivables:** an invoice line may name its own `incomeAccountId` (used by the sale of an asset, so the account carries the gain or loss next to the disposal entry).
- 20 new database tests (`budgets.db.test.ts` 9, `assets.db.test.ts` 11): budgets §10 #1 to #7 and fixed assets §10 #1 to #8, plus the immutability of an approved version and a posted run, revaluation never retroactive, reducing balance, count, handover and run reversal. **186 database tests pass** after `pnpm db:reset` and `pnpm db:finance`; `format:check`, `typecheck`, `lint`, `test` (137) and `build` pass.

### Not built

- **Screens** of both modules (budget grid, versions, compare, exceptions worklist, variance; assets list and page, acquisitions worklist, runs, transfers, counts) and the mobile scan. No acceptance check needs one. The owner's approval of the look of the finance screens is still pending; nothing was added to the shell.
- **Approvals through the workflow engine** (budget approval, revision, exception; asset activation, revaluation, disposal, intercompany transfer): the approving right stands in for each scenario. Upload and copy-with-uplift, phasing (even, seasonal), budget by account group, control by project or branch, purchase-order commitments (phase 06) and the group view of budgets.
- **Capitalise flag on a bill line:** a line is capitalised by its account (a category's asset account) and the category's dated threshold. Acquisition in a foreign currency other than from a bill; revaluation downward below zero or impairment (a decrease goes to the reserve).
- **Intercompany asset transfer in the consolidation:** both companies post matching entries through an offer and its acceptance, but the transfer is not registered as a pair in `consol.intercompany_pair`, so the elimination run does not yet remove it (the same open item as consolidation §3.2 step 4).
- **Employee's view of assets in their custody**, the handover form and the asset-return task when staff leave, print outputs, KPIs, and the opening-asset upload page.
- Leases (phase 09) and tax depreciation books, as in the specification.

### Decisions I took (tell me if you disagree)

1. **Budget key = account, cost centre and business line.** Budget, actual and commitments are compared at exactly that key; a key with no budget line is not controlled (a bill on an unbudgeted key is not blocked).
2. **A revision supersedes the version it revises when approved,** but the earlier version is used until the revision's own date (`valid_from`).
3. **A disposal or a company transfer needs depreciation posted up to its month first,** and depreciation includes the disposal month and stops after it.
4. **A transfer between companies of different currencies** converts at the daily rate on the effective date: accumulated depreciation and net book value are each converted and the cost is their sum, so the buyer's entry always balances.
5. **Depreciation of a month follows the cost centre in force on the last day of that month.**

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db` (186 passed here). If you ran `pnpm db:create-staff`, two tests in `rls.db.test.ts` fail until the local database is reset. The new test files expect a freshly reset database (their data accumulates if run twice).
2. Decide the capitalisation threshold per asset category and give it to finance; enter it as the category's threshold with its source.
3. Hosted database: apply `20261226100000_budgets_fixed_assets.sql`. Read-only check: `select to_regclass('budget.line') is not null and to_regclass('assets.asset') is not null and exists (select 1 from pg_proc where proname = 'check_line') and exists (select 1 from pg_proc where proname = 'schedule');`

## Part 12 — screens for payables, cheques, custody and claims, budgets, fixed assets, statements and the close (branch `phase-05l-finance-screens`)

### Plan

1. PRs #33, #36 and #37 are all merged, so this branch starts from `main`; nothing had to be stacked. Folder used: the owner's usual checkout (`C:\Users\m_she\Documents\GitHub\algonova-erp`). 2. Screens only, no new tables, specs or commands: one read file (`apps/web/src/lib/finance-screens.ts`, every read runs with the caller's rights), one action file that can call only the listed existing commands (`app/(app)/fin/actions.ts`), and one page plus view per screen, in the same pattern as the consolidation screens (KPI tiles, chips that filter, one card per item, reason dialogs). 3. Every label in `financeScreens` in both catalogues, logical CSS, tokens only. 4. Walk through in the browser in English and Arabic against the local database, screenshots, gates, docs.

### What was built

New under *Finance* in the shell (permissions as in the specs), all company pages:

- **Supplier bills** (`/bills`): KPI tiles (overdue, due in 7 days, open, per currency, never summed across currencies), chips (all, overdue, approved, partly paid, paid), a card per bill; **bill page** (`/bills/[id]`) with amounts, dates, payments, lines and **Pay** (records the payment and allocates it to the bill, two commands).
- **Supplier payments** (`/payments`): cards, chips, **Reverse** with a reason.
- **Issued cheques** (`/cheques`): by state, KPI tiles, **present, clear, stop, cancel** on each card.
- **Letters of guarantee** (`/guarantees`): expiry first (days left, a chip for those expiring in 60 days), **activate, release, cancel**.
- **Custody and petty cash** (`/custody`): a card per holder with the balance against the limit, **top up**.
- **Expense claims** (`/claims`): chips by step, **submit, approve as manager, approve as finance, reject** with a reason.
- **Budgets** (`/budgets`): KPIs (budget used, over-budget accounts, exceptions waiting), actual against budget by account, versions (approve a draft, compare with actual), the exceptions worklist (**approve, reject**), control settings.
- **Fixed assets** (`/assets`): KPIs (net book value, depreciation this month with **Run now**, assets without custodian or place, count differences), the register with **put in service**, and the depreciation runs with **run a month** and **reverse**.
- **Financial statements** (`/statements`): choose the statement and the period; provisional, soft-closed and changed-definition banners and the named blockers. It is **group-capable**: in the Group context it reads the consolidation ledger, and shows a visible **"Open issue" note** because the two consolidation problems of part 11 are still open (`consol.run` counts only posted entries; it carries only the month's income and expense into the group balance sheet). **Trial balance** (`/statements/trial-balance`, company only; in the Group it asks for one company).
- **Month-end close** (`/close`): progress and blocker tiles, the six areas with **sign off**, every task (live check or manual) with **accept with a reason** and **mark done**, **refresh checks**, **soft close** and **close the month**, **start the close** when the month has none.
- Walked through against the local database in English and Arabic (right-to-left): `docs/progress/phase-05/p12-*-en.jpg` and `p12-*-ar.jpg` (12 pages, both languages) plus `p12-statements-group-note-en.jpg`. Actions tried in the browser: top up custody, pay a bill (payment recorded and allocated, bill became paid). 202 database tests still pass after `pnpm db:reset` and `pnpm db:finance`; `format:check`, `typecheck`, `lint`, `test` (139) and `build` pass.

### Not built

- **Pages that need a command or a read view that does not exist or is large**: new bill and bill approval worklist, the **payment run** page, supplier account page (aging, history), card statements, recurring templates, aging monitor, upload pages (payables §7); statement import and **reconciliation workspace**, transfers, deposits, cash position and **13-week forecast**, cash count (cash and banks §7); the **budget grid** for entering lines, revision compare and the commitments list, forms for creating a budget, version, exception request or control setting (budgets §7); asset acquisitions worklist, asset page with its schedule and history, transfers, revaluations, disposals, count sessions (fixed assets §7); the **definition editor**, ledger report and account/party statements, the **pack builder** and the notes and schedules, and the KPIs on current ratio, margins and days to close (statements §7). The commands exist for most of these (create a custody account, claim, cheque book, guarantee, asset; revalue, dispose, transfer, count); they need forms, which are the next slice.
- **Opening a claim's lines**, the custody spend and settle forms, and cheque issue from a payment: the commands exist, no form yet.
- **Group view of cash flow** and group filters: none, as in part 11.
- The two consolidation issues are **not fixed** here (a separate job); the group statements page says so.

### Decisions I took (tell me if you disagree)

1. **One action file** (`fin/actions.ts`) with a fixed list of commands, instead of one per page, because the screens only differ in which commands they call.
2. **Paying a bill is two commands** (record the payment, then allocate it to that bill) because the payables module keeps them apart.
3. **Statements are group-capable, the trial balance is not**: the trial balance of the parent alone would be misleading in the Group context, so it asks for one company.
4. **Actions accept a dev session that skips two-factor** exactly as `requireSession` does. The existing consolidation actions check `aal2` only, so under the local two-factor skip their buttons answer "no permission"; I did not change them (outside this scope) but the same one-line fix applies.

### The look is pending the owner's approval

These screens copy the look of the finance overview and the consolidation screens (cards, chips that filter, distinctive buttons, KPI tiles). The owner has **not yet approved the look** of the finance screens; please judge the screenshots and say what to change.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db` (202 passed here). The local database was reset at the end of this part, so run `pnpm db:create-staff` again to sign in; it makes two `rls.db.test.ts` tests fail until the next reset.
2. To look at the screens you need data: the screens show an honest empty state on an empty database. In Algonova — Saudi Arabia, give your account the finance manager rights, enter some bills, and open Finance, Supplier bills.
3. No migration in this part, nothing to apply to the hosted database.

## Part 13 — consolidation fixes (branch `phase-05m-consolidation-fixes`, based on `phase-05l-finance-screens`)

### Plan

1. PR #37 is merged; PR #38 (part 12) was still open, so this branch is stacked on its branch (the consolidation screens and the group note live there). Merge #38 first. 2. One additive migration (`20261228100000_consolidation_run_fixes.sql`) that replaces `consol.run` and the two Group readers of the statements. 3. A new database test file of its own companies (`consolidation-run.db.test.ts`). 4. Align the consolidation action buttons with `requireSession`. 5. Remove the "not final" note once both are tested. 6. Gates, docs, PR.

### What was built

- **Defect 1 fixed: `consol.run` counts every ledger entry.** Both queries counted `status = 'posted'`; they now count `posted` and `reversed`, so an original and its reversal net to zero, exactly as the company statements do.
- **Defect 2 fixed: the result of earlier months is carried.** Each company's income and expense of every month before the run month is translated at **that month's average rate** and booked as income and expense lines of a new entry kind, `carried` (memo "Result of earlier months carried"), one per company and only when there is something to carry. The group balance sheet's "profit and loss to date" now shows the whole result, and the translation reserve holds only the real rate difference (assets and liabilities at the closing rate, each earlier month's result at its own average rate). A missing average rate for an earlier month stops the run and names the company and month, as before.
- **The statements read carried lines for balances only.** `statements.group_map` and `statements.group_breakdown` (replaced in the same migration) ignore `carried` lines on the movement basis, so a Group income statement over several months counts each month once.
- **Action buttons.** `consolidation/actions.ts` now accepts a two-factor session **or the local dev flag**, the same rule as `requireSession` and the finance actions, so the buttons work after `pnpm db:create-staff`.
- **The "figures are not final" note is removed** from the group statements page (component and its two translations), since both defects are fixed and tested. The version page labels the new entry kind in both languages.
- **Tests** (`consolidation-run.db.test.ts`, 2, on a SAR parent and a JOD member created by the test, so it can run twice): a sale reversed on the same day nets to nothing (a 1,000 sale and a reversed 700 sale give 1,000 x 5.20 = 5,200 of revenue, not 1,560 as before); and a February-March case at dated rates (average 5.10 and 5.20, month end 5.15 and 5.40): March carries February's sales of both companies (15,200), the reserve is exactly 740 (February alone 100) and every version balances, the group balance sheet balances with profit and loss to date 18,840, and the February-March group income statement shows 20,400 of revenue and March alone 5,200. **204 database tests pass** after `pnpm db:reset` and `pnpm db:finance`; `format:check`, `typecheck`, `lint`, `test` and `build` pass.

### Not built

- **Equity at the historical rate** is still translated at the closing rate (the reserve absorbs the difference); the spec's §3.4 rule 2 for equity is a later item.
- **Prior-year result:** with no year-end closing entry yet, "earlier months" means every month since the first entry (the same rule as the company balance sheet's "profit and loss to date"). When the closing entry is built, revisit.
- **Earlier-month intercompany income and cost** is not eliminated in the carried lines (the elimination covers the month's own); it nets inside the profit line, so the balance sheet is unaffected.
- Other server actions (`branches`, `parties`, `objects`, `favorite-actions`, `purchase-requests`) still check two-factor only; they were outside this task.

### Decisions I took (tell me if you disagree)

1. A separate entry kind `carried`, not extra lines in the `translated` entry, so the movement basis can leave them out and a reader can see them.
2. Earlier months are translated one month at a time at each month's average rate (the spec's average-rate rule), not the year-to-date total at one rate.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, `pnpm test:db` (204 passed here).
2. Re-run any consolidation version you already made (the draft ones are replaced by a new version): the new run carries the earlier months.
3. Hosted database: apply `20261228100000_consolidation_run_fixes.sql` (never run by me). Read-only check: `select pg_get_functiondef('consol.run(uuid,date,boolean,text)'::regprocedure) like '%''carried''%' and pg_get_constraintdef((select oid from pg_constraint where conname = 'entry_kind_check' and conrelid = 'consol.entry'::regclass)) like '%carried%';`

## Part 14 — finance forms (branch `phase-05l-finance-screens`, continued from parts 12 and 13)

### Plan

1. PRs #38 (part 12) and #42 (part 13) are both merged; `main` has them, so this branch was moved forward to `main` (it already sat inside `main`; nothing was lost). 2. Read-only loaders for what each form offers (`apps/web/src/lib/finance-forms.ts`). 3. One form or screen per missing item, each writing only through an existing command. 4. English and Arabic text for every label. 5. Walk each form through in the browser in both directions and keep the screenshots. 6. Gates, report, PR.

### What was built

- **New bill** (`/bills/new`, from the bills page): supplier, dates, currency, any number of lines with account, cost centre, tax code, quantity, price and discount; the totals are exact decimals as you type. Saves with `ap.bill.enter` and opens the bill. Checked: a 1,250.50 line with 15% VAT posted as 1,438.08.
- **Payment run** (`/payments/run`, from the bills and payments pages): bills due by a date, grouped per supplier, tick what to pay, choose the bank per currency, method, date and reference. Each supplier and currency becomes one `ap.payment.record` followed by `ap.payment.allocate`; a failure for one supplier is shown and does not stop the others, and the failed bills stay ticked.
- **Budget grid** (`/budgets/grid`): one row per income or expense account, twelve months, totals; a draft is edited and saved with `budget.line.save`, an approved version is read-only with the actual so far. **New budget** (year and name, makes the budget and its first draft with `budget.budget.create` and `budget.version.create`) and **New forecast** are on the budgets page.
- **Fixed-asset forms** on the assets page: **Add asset** (`assets.asset.create`), **Transfer** (`assets.asset.transfer`) and **Dispose**, sale or scrap (`assets.asset.dispose`). Checked: a scrap is refused until the month's depreciation is posted, and works after it.
- **Statement definition editor** (`/statements/definitions`): rows and columns, group account codes or prefixes, formulas, variance columns, checks before saving; saves the next version with `statements.definition.save`. **Pack builder** (`/statements/pack`): template, period, company or Group, language; issues with `statements.pack.issue`, shows the printable pack and lists earlier packs.
- Screenshots in `docs/progress/phase-05/p14-*.png` (English and Arabic). No database change, so no migration and no database test was added.

### Not built

- **Payables approval worklist**: bills are posted when entered and there is no bill approval command, so there is nothing to list. It needs the bill approval scenario of the workflow engine (payables.md) first.
- **A payment run record** with its own approval and status: the run is only a way to make payments in bulk; each payment is audited on its own. Cross-currency allocation is still refused by `ap.payment.allocate`, so a run pays in each bill's own currency.
- **Budget grid**: lines with a cost centre, line, project or branch are counted but not edited; no copy-with-uplift, upload or spreading; no revision form (`budget.version.revise` has no screen yet).
- **Asset forms**: no revaluation, hand-over, company transfer or count forms; opening-balance assets are not offered in the add form.
- **Definition editor**: no change set or approval, no preview of the numbers before saving; **pack builder** has no template editor.
- The bill form has no credit-note or attachment entry.

### Decisions I took (tell me if you disagree)

1. Forms use the existing card, chip and dialog look of the part-12 pages (ADR-0010) and native selects, as the custody funding dialog does. **The owner's approval of the look of the finance screens is still pending**; these forms follow it and change nothing in it.
2. The payment run reuses `record` and `allocate` instead of a new command, so no migration was needed.
3. The bill form shows estimated totals; the ledger's own rounding decides the posted amounts.
4. Saved budget amounts are shown without trailing zeros (display only).

### Found, not fixed

- On this machine the checkout turns line endings to CRLF, so `pnpm format:check` reports about 300 files that were not touched; the files of this part pass Prettier.

### What you must do and test

1. Look at the screenshots (`p14-*`) and tell me whether the look is approved.
2. Local data: `pnpm db:finance` only gives you the chart; to try the forms you need a supplier, a bank account and an asset category in the Saudi company.
3. Try: a bill with two lines and 15% VAT, then pay it from the payment run; fill a budget grid and approve it; add, put in service, transfer and scrap an asset; save a new version of the income statement and issue a pack in both languages.
4. Nothing to apply to the hosted database.

## Part 15 — new invoice form and a small demo dataset (branch `phase-05n-invoice-form-and-demo-data`, from `main` after PRs #41 and #46)

### Plan

1. Read the receivables and payables specifications and the part 14 new-bill form (the direct template). 2. Build the **New invoice** form on the existing command `ar.invoice.issue` (it never had a screen) and add the missing **New invoice** button to the Invoices list. 3. Add a demo dataset that goes through the real commands (`pnpm db:demo`), and make `pnpm db:fresh` run it. 4. Walk the form through in the browser in English and Arabic against the local database. 5. Gates, report, PR. No migration; nothing touches the hosted database.

### What was built

- **New invoice** (`/invoices/new`): customer, business line (optional), currency, issue date, supply date and due date (both optional), note, and any number of lines (description, cost centre, quantity, unit price, discount, tax code). It is the mirror of the new-bill form: no account is chosen, because the ledger's posting rules pick the revenue account. Totals are shown as you type from exact decimal text, and the ledger works out the posted amounts. Saving calls `ar.invoice.issue`, shows "Invoice issued and posted" and opens the new invoice. Same cards, labels and tokens as the bill form (only `packages/ui` components, logical CSS, no colour literals); all text is in both languages (`financeScreens` keys `inv*`, `fCustomer`, `fIssueDate`, `fSupplyDate`, `fBusinessLine`, `fSaveInvoice`).
- The write goes through the same finance action as the other forms (`fin/actions.ts`, now also revalidating `/invoices`): it needs a signed-in two-factor session (or the local dev flag), runs in the company you are working in with your own rights, and the command checks `ar.invoice.create`. A person without that right gets the command's refusal.
- The **Invoices** list now has the primary **New invoice** button (the shared list view takes an optional `newHref`).
- **Checked in the browser** (local database, both languages): English — customer Rawabi Clinics Group (demo), one line of 2,500.00 at 15% gave net 2,500.00, tax 375.00, total 2,875.00, INV-000005, status Issued, and it appeared at the top of the list. Arabic (right-to-left) — Al Wasl Logistics (demo), 1,800.00 gave total 2,070.00, INV-000006, in the list. Screenshots: `docs/progress/phase-05/p15-invoice-form-en.jpg`, `p15-invoice-issued-en.jpg`, `p15-invoices-list-en.jpg` and the same three with `-ar`.
- **Demo dataset** (`modules/finance/src/demo.script.ts`, run by `pnpm db:demo`): all invented, every name ends in "(demo)", entered by the local dev account through the real commands for Algonova — Saudi Arabia only. **Idempotent**: parties are matched on their external id and every document has a fixed idempotency key, so running it again adds nothing (checked: two runs, same counts). It refuses to run unless the database address is local, and it needs `pnpm db:create-staff` first. It runs `provisionMasterdataSeries` and `provisionFinance` itself (both safe to repeat).
- `pnpm db:fresh` is now `db:reset`, `db:engine`, `db:operations`, `db:finance`, `db:create-staff`, `db:demo` (before, it stopped after the staff account, so the chart and the screens' definitions were missing until you ran the other steps by hand).

### What `pnpm db:fresh` now produces

| In Algonova — Saudi Arabia | Count | Detail |
| --- | --- | --- |
| Customers | 3 | Nakheel Trading Co., Al Wasl Logistics, Rawabi Clinics Group (all "(demo)", Arabic names too) |
| Suppliers | 3 | Najd Office Supplies, Tower Properties Management, Bridge Cloud Services |
| Issued invoices | 4 | INV-000001 to 000004, dated 52, 33, 12 and 4 days before the day you run it; 20,700.00, 9,825.00, 27,600.00 and 10,925.00 SAR (one has a zero-rated line) |
| Supplier bills | 3 | 40, 18 and 6 days old; 13,800.00, 989.00 and 3,910.00 SAR with VAT, numbers DEMO-101 to 103 |

That is 13 records (6 parties, 4 invoices, 3 bills); the invoices, bills and their ledger entries are posted, so the Invoices and Supplier bills screens, the Finance overview and the journal show them. Dates are relative to the day you run it, so some invoices and bills are overdue and some are not. The other two companies stay empty, and the dev account `dev@algonova.local` exists as before. Nothing else is seeded: no payments, no budgets, no assets.

### Not built / found, not fixed

- Credit notes and invoice reversal still have no screen; the invoice cannot be edited after issue (by design: posted documents are reversed, never edited).
- The new-invoice form offers customers and tax codes only; products, agreement-linked billing and the e-invoice QR are outside this slice.
- **Database tests assume a clean database.** `pnpm db:fresh` now loads the demo data and creates the dev account, so run `pnpm db:reset` (not `db:fresh`) before `pnpm test:db`, as before (the dev account already made two `rls.db.test.ts` tests fail; the demo data is separate from the tests' own companies' rows but sits in Saudi Arabia's company).
- I did not run `db:reset` here (it would wipe a database other sessions share); `db:demo` was run twice on the existing local database, and the new form was checked there. The full `db:fresh` chain is therefore untested end to end; each step is an existing command.

### What you must do and test

1. `pnpm db:fresh`, sign in as the dev account, open Invoices (4 invoices) and Supplier bills (3).
2. Click **New invoice**, choose a customer, add a line, **Issue and post invoice**; do the same in Arabic.
3. Please judge the look of the form; the approval of the finance screens' look is still pending.
4. Hosted database: nothing to apply.

## Handover

Next in this phase, in this order: (1) the owner's answer on the look; (2) consolidation (perimeter, intercompany, elimination, drill); (3) payables, which then completes input tax, withholding, VAT payment, issued cheques and the forecast's outflows; (4) tax and cash screens; (5) financial statements and close, budgets, fixed assets; (6) the ledger, receivables, tax and cash gaps above, starting with revaluation and credit limits. All phase 05 migrations are applied locally only; never run them against a hosted database.

## Part 4 — navigation shell, ADR-0011 (branch `phase-05d-navigation-shell`)

### Plan

1. Specification `core/navigation-shell.md`. 2. `core.favorite` table, command and tests. 3. Switcher, palette, favorites and collapse in `packages/ui`. 4. Module registry and scoped sidebar in the app shell. 5. Screenshots, gates, PR.

### What was built

- A **module switcher** beside the logo (Home and Finance today), and a sidebar of Home, My work, Organisation, Favorites, then the current module. Finance overview, Invoices and Journal entries keep their addresses.
- **Ctrl/Cmd+K** search over every permitted screen, by English or Arabic name, also on an Arabic keyboard.
- **Favorites** per person and per company: star on a sidebar item, saved by `core.favorite.set`; other people and other companies cannot see them.
- **Collapse to icons**, remembered on the device.
- The switcher, sidebar and palette now show only screens the person's permissions allow (before, everyone saw every item).
- Gates: `format:check`, `typecheck`, `lint`, `test` (137), `build`, `test:db` (126) pass.
- Screenshots: [English](phase-05/nav-finance-en.png), [Arabic](phase-05/nav-finance-ar.png), palette [en](phase-05/nav-palette-en.png) / [ar](phase-05/nav-palette-ar.png), switcher [en](phase-05/nav-switcher-en.png) / [ar](phase-05/nav-switcher-ar.png), collapsed [en](phase-05/nav-collapsed-en.png) / [ar](phase-05/nav-collapsed-ar.png).

### Choices to confirm (`core/navigation-shell.md` §11)

1. A cross-module screen (e.g. Approvals) keeps the last module in the sidebar.
2. Favorites sit below My work and Organisation, above the module.
3. The palette searches screens only, not records.
4. Deals, agreements, requests, jobs and purchase requests stay in *My work* until their modules exist.

### Not done

- The provenance note in the research repository (not attached to this session).
- No automated browser test of the palette and switcher; they were checked with the screenshot run.

### What you must do and test

1. Merge `algonova-erp#23` first if you want ADR-0011 merged on its own; this branch already contains its commit and resolves its `ROADMAP.md` conflict, so merging this pull request alone also works.
2. Locally: `pnpm db:reset` (or `pnpm exec supabase migration up --local`), then sign in and try the star, Ctrl+K, the switcher and collapse, in both languages.
3. Hosted database: apply `20261214100000_navigation_favorites.sql`. Read-only check: `select to_regclass('core.favorite') is not null;`

## Part 5 — consolidation, first slice (branch `phase-05e-consolidation-foundations`)

### Plan

1. Read `docs/design/modules/consolidation.md` in full and the existing Group context migration. 2. Formal perimeter and group settings tables. 3. A versioned consolidation ledger with real translation (closing rate for the balance sheet, a new average rate for the income statement) and a single reserve line. 4. Sign-off and immutability. 5. Permissions, database tests, gates.

### What was built

- **`20261221100000_consolidation_foundations.sql`:** `consol.group_setting` (reporting currency, which rate types stand for closing and average, the translation reserve's group account, dated), `consol.perimeter_company` (which companies are in the group and since when; the parent itself is always included), `consol.partner_account` and `consol.elimination_rule` as configuration only (see "Not built"), and the consolidation ledger: `consol.version` (one run per period, draft → final → superseded), `consol.entry`/`consol.line`.
- **`consol.run(parent, period, force, reason)`:** translates every perimeter company's trial balance for the month — asset, liability and equity accounts as a cumulative balance at the closing (`month_end`) rate, income and expense accounts as that month's movement at a new `average` rate — merged across companies by `ledger.group_account.code`, and books the one difference as a translation reserve line, so the whole version balances by construction. A missing rate stops the run and names the company, rate type and date. A forced run needs a reason and records it.
- **`consol.sign_off(parent, version)`:** marks a draft version final, superseding any earlier final version of the same period. A final version is immutable even against a raw database write (`version_immutable`, `entry_frozen`, `line_frozen` triggers), checked the same way the project's own ledger tests check an unbalanced entry — against the database itself, not only through a command.
- **Permissions:** `consol.perimeter.*`, `consol.partner_account.*`, `consol.elimination_rule.*`, `consol.version.*` (finance manager and company administrator of the parent), `consol.run.execute` (same two), `consol.run.signoff` (owner-granted only, like `consol.group.view`; a new `consol_signoff` role template exists for granting it, and the existing grant-refusal trigger was extended to cover it too).
- 7 new database tests in `modules/finance/src/consolidation.db.test.ts`, following consolidation.md §10: #5 (translation and the single reserve line), #6 (immutable final version, re-run as the next version, superseding), #7 (a forced run's reason), #8 (isolation per company), plus the missing-rate and permission checks.
- Gates: `format:check`, `typecheck`, `lint`, `test` (137) and `build` pass here. `test:db` needs the local Supabase stack, which this session does not have; GitHub CI runs it.

### Not built

- **Real intercompany mirroring, matching and elimination** (consolidation.md §10 #2, #3, #7's "unresolved difference"). These need a document on each side of an intercompany transaction, and the receiving side is a purchase document — payables (phase 05 item 4) is not built yet, so `consol.partner_account` and `consol.elimination_rule` are configuration only; no function reads `elimination_rule`, and `consol.intercompany_pair` was not created.
- **Equity at the historical rate of the movement** (§3.4): there is no equity-movement tracking table yet, so this slice translates equity at the closing rate along with assets and liabilities, same as the rest of the balance sheet. Noted here rather than silently assumed.
- **Screens:** perimeter and settings setup, the versions list, drill-down. This slice is the database layer only, consistent with building in slices; the acceptance checks that need a screen (§10 #1, #9) are not yet checked.
- The `tolerance` column on `consol.group_setting` is stored but not yet read anywhere (there is no real intercompany difference to compare it against until eliminations exist).

### Decisions I took (tell me if you disagree)

1. `month_end` (already seeded) stands in for the spec's "closing rate"; a new `average` rate type stands in for "monthly average rate". No new rate type for "historical rate" yet, since nothing uses it in this slice.
2. The group account code, not a group-wide account id, is the consolidation key: each company already maps its own chart to its own `ledger.group_account` rows by the same codes (the existing chart template), so merging by code across companies is the natural fit and needed no change to the ledger.
3. The parent itself is always in the perimeter; `consol.perimeter_company` only lists the other members.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, `pnpm db:create-staff`, then `pnpm test:db` (the database tests above were not run here).
2. Hosted database: apply `20261221100000_consolidation_foundations.sql`. Read-only check: `select to_regclass('consol.version') is not null and to_regclass('consol.group_setting') is not null;`
3. Grant `consol.run.signoff` to whoever should sign off consolidations the same way you grant `consol.group.view` — it is not included in any ordinary role.

## Part 6 — payables, first slice (branch `phase-05f-payables-foundations`)

### Plan

1. Read `docs/design/modules/payables.md` in full, and the existing `ar` schema and `modules/finance/src/posting.ts`/`index.ts` (invoicing) as the direct template, since a bill and an invoice, and a payment and a receipt, are mirror images. 2. The `ap` schema: bills, credit/debit notes, payments, allocation. 3. Posting through the same shared `postEntry`/`resolve` service, new `payable`/`tax_input` posting roles. 4. Permissions, a new `payables_officer` role template, database tests.

### What was built

- **`20261222100000_payables_foundations.sql`:** `ap.bill`/`ap.bill_line` (kind: bill/credit_note/debit_note; a duplicate supplier-invoice-number check that blocks, same as `ar.invoice`'s pattern but with no draft stage exercised — a bill posts the moment it is entered, exactly as an invoice posts the moment it is issued), `ap.payment` and `ap.allocation`, the `ap.bill_open`/`ap.payment_open` balance views and `ap.tax_by_code` (input tax, the purchase-side mirror of `ar.tax_by_code`), and an `ap.tg_allocation_limits` trigger mirroring `ar.tg_allocation_limits` exactly (an allocation never exceeds the payment or the bill's open balance, and never crosses currencies, enforced at the database level whatever writes it). New permissions (`ap.bill.*`, `ap.payment.*`, `ap.allocation.*`, `ap.payment.reverse`) and a new `payables_officer` role template (enter bills, record payments; approval and reversal stay with finance, per payables.md §8), granted additively in the same migration — the phase 05 permissions migration is not edited (forward-only).
- **`modules/finance/src/payables.ts`:** `enterBill`/`issueBillCreditNote` (mirrors `issueInvoice`/`issueCreditNote`: a bill debits the chosen expense/asset account on each line — unlike `ar.invoice_line`, which resolves one fixed income account, a bill's lines carry their own `account_id`, since a bill can hit any account — and credits payable plus input VAT; a credit note cannot exceed the bill's remaining credit), `recordPayment`/`suggestBillAllocationCommand`/`allocatePayment` (mirrors `recordReceipt`/`suggestAllocationCommand`/`allocateReceipt`: debits payable, credits the bank account), `reversePayment` (mirrors `reverseReceipt`). `requireSupplier` checks the party is an active, unblocked supplier before a bill or payment. `provisionFinance` gained the `purchases`/`payments` journal types, the `ap.bill`/`ap.credit_note`/`ap.payment` numbering series, and posting rules for the `payable` and `tax_input` roles onto the existing control accounts (1300 Input VAT, 2100 Accounts payable — both already in the chart template from phase 05's first slice).
- 8 new database tests in `modules/finance/src/payables.db.test.ts`, following payables.md §10 checks 1 (duplicate invoice number blocked), 7 (a bill opens at its full total and posts a balanced entry) and 9 (cross-company isolation is already covered by the shared RLS tests); plus the credit-note remaining-credit check, allocation and reversal, and the supplier/tax-code validation checks that mirror the AR suite's own coverage.
- Gates: `format:check`, `typecheck`, `lint`, `test` (137) and `build` pass here. `test:db` needs the local Supabase stack, which this session does not have; GitHub CI's database job ran all 8 new tests against the real migrated database and is green (PR #32). Two rounds of CI-only fixes were needed first: a Saudi organisation party needs `name_ar` too (`masterdata.party`'s own `party_check2` constraint, not exercised by the AR tests' `customer()` helper, which uses country `'JO'`); and `ledger.line`/the `*_open` views are `numeric(19,4)`, so raw-SQL assertions must expect 4 decimal places (`'1150.0000'`), exactly as the existing AR tests already do — only the JS-computed bill total, formatted to the currency's own decimals, stays at 2.

### Not built

- **Payment runs and bank files** (payables.md §3.3's "payment run... exported as a bank file in the bank's format"). A single payment is recorded and allocated directly; batching a run across several bills, a bank-file export and locking the bills it selects are not built.
- **Withholding tax on payments.** `payables.md` calls for withholding computed from a dated rule and posted to the authority payable; this slice's `ap.payment` has no withholding field. Tax management's withholding infrastructure (`tax.tax_code` already has a `withholding` kind seeded) is not wired into a payment yet.
- **Expense claims, custody and petty cash, corporate card matching, the supplier bank-detail dual-control change, and the client fee re-charge link** (`for_client`/job on a bill line). None of `ap.claim`, `ap.custody_account`, `ap.card_statement` or `ap.supplier_bank_account` from the spec's data model were created.
- **The phase 04 interim-company-expense handover.** Phase 04's interim expenses are not yet linked to or marked read-only against this module.
- **Cross-currency allocation and its realised exchange difference** (ar's `allocate` computes a realised gain or loss when the receipt's rate differs from the invoice's; this slice's `allocateBill` refuses an allocation whose payment and bill currencies differ, rather than risk an unverified FX entry with no local database to check it against). Same-currency allocation, the common case, is fully built.
- **Screens.** This slice is the database and command layer only, consistent with building in slices.

### Decisions I took (tell me if you disagree)

1. A bill's duplicate-invoice-number check always blocks (payables.md's own dated warn-vs-block setting is deferred); the unique index covers active, non-cancelled bills only, so a cancelled or deactivated bill never blocks a correction.
2. A bill line carries its own `account_id` rather than resolving a single fixed role (as `ar.invoice_line`'s income role does), because a bill can legitimately hit any expense or asset account chosen by the person entering it; posting rules resolve only the `payable` and `tax_input` roles, which are the same for every bill.
3. `ap.allocation` has no `realised_difference` column in this slice (see "Not built"); adding it is a small, additive migration once cross-currency allocation is built.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, `pnpm db:create-staff`, then `pnpm test:db` if you want to re-run the database tests locally (CI already ran them against the real migrated database and is green).
2. Hosted database: apply `20261222100000_payables_foundations.sql`. Read-only check: `select to_regclass('ap.bill') is not null and to_regclass('ap.payment') is not null and to_regclass('ap.bill_open') is not null;`
3. Grant the new `payables_officer` role template, or the relevant `ap.*` permissions on an existing role template, to whoever enters bills and records payments day to day.

## Part 7 — cheques and guarantees, custody and petty cash, expense claims (branch `phase-05g-cheques-custody-claims`)

### Plan

1. Read `cash-and-banks.md` §3.5–§3.6, §5 and `payables.md` §3.4–§3.5, §4, §10, and the payables code (`payables.ts`, `posting.ts`) as the template. 2. One additive migration: issued cheques (cheque books, a twin table to the received `bank.cheque`), the guarantee register, custody accounts and transactions, claims. 3. Commands in `cheques.ts` and `custody.ts`, reusing `payMoney`, `allocateBill`, `undoPayment` and `createBillDocument`. 4. Permissions, role grants, database tests, gates.

### What was built

- **`20261223100000_cheques_custody_claims.sql`:** `bank.cheque_book` (a range per bank account, next-leaf counter, an exclusion constraint so two books of one account never share a leaf, §5 rule 6) and `bank.issued_cheque` (a twin of the received `bank.cheque`, linked to `ap.payment`; states issued, presented, cleared, stopped, returned, cancelled, with the allowed moves enforced by a database trigger). `bank.guarantee` and `bank.guarantee_event` (bank, beneficiary, purpose, amount, currency, margin, start, expiry, contract link, state requested, active, released, encashed, cancelled; the expiry can only move forward). `ap.custody_account` (employee, a cash account of the books, limit, balance, with `0 <= balance <= limit` as a check constraint) and `ap.custody_txn` (fund, spend, settle, adjust; a trigger keeps the balance equal to the sum of the transactions). `ap.claim` and `ap.claim_line` (draft, submitted, manager approved, approved, rejected, cancelled; a unique index allows one bill per claim). Every table has RLS, the standard columns and fill-once guard triggers. New permissions and grants (`bank.cheque_book.*`, `bank.issued_cheque.*`, `bank.guarantee.*`, `ap.custody_account.*` plus `fund`, `spend`, `settle`, `ap.claim.*` plus `approve_manager`, `approve_finance`), added to `core/identity/src/permissions.ts` as well.
- **`modules/finance/src/cheques.ts`:** `createChequeBook`; `issueCheque` (takes the next leaf atomically, records an `ap.payment` by the cheque method through the same posting service, and allocates it to the bills named or the supplier's oldest open bills), `presentIssuedCheque`, `clearIssuedCheque`, `stopCheque`, `cancelIssuedCheque` and `returnIssuedCheque`. Stop, cancel and return reverse the payment, so the bill it paid is open again; a return also posts the bank charge through the existing `charges` posting role. Taking a cheque back needs `ap.payment.reverse`, which stays with finance. Guarantees: `registerGuarantee`, `activateGuarantee`, `renewGuarantee`, `releaseGuarantee`, `encashGuarantee`, `cancelGuarantee`, each leaving a `bank.guarantee_event`.
- **`modules/finance/src/custody.ts`:** `createCustodyAccount`, `fundCustody` (a ledger transfer from a bank account into the holder's cash account), `spendCustody` (needs proof, a category account and a tax code; refused beyond the balance until topped up), `settleCustody` (turns the unsettled spends into one custody claim and can return cash to a bank account or top the holder up in the same step). Claims: `createClaim`, `submitClaim`, `approveClaimAsManager`, `approveClaimAsFinance` (builds the one bill to the employee as a supplier party through `createBillDocument`; a custody claim is also paid out of the holder's cash account and allocated), `rejectClaim`, `cancelClaim` (both hand a custody claim's spends back for settlement again). A claim numbering series `ap.claim` (CLM) joins `provisionFinance`.
- 12 new database tests in `modules/finance/src/cheques-custody-claims.db.test.ts`: leaf allocation, overlap and exhaustion, the duplicate-leaf database backstop, a returned cheque reopening its bill and recording the charge, stop and cancel, the lifecycle trigger, the accountant's missing reversal right, guarantee lifecycles and their events, payables.md §10 check 6 (spend beyond the balance refused until topped up, proof required, the database keeps the balance in range), §10 check 5 (manager then finance approval, one bill posted once, a second approval refused), rejected custody claims releasing their spends, and cross-company isolation for all eight new tables (§10 check 9).
- Gates run here against the local Supabase stack (`pnpm db:reset`, then `pnpm test:db`): `format:check`, `typecheck`, `lint`, `test` (137), `build` and `test:db` (152, all passing). There is no `business-foundation.yml`; `ci.yml` is the workflow, and its steps are what ran.

### Not built

- **Deposit slips, cash counts, the 13-week forecast additions** (post-dated issued cheques, bills and claims in the forecast), **corporate card statements and matching**, the bill-line `for_client` re-charge link, **payment runs and bank files**, **withholding tax on payments**: all still open (payables part 6 and cash part 3 lists stand).
- **Ledger entries for guarantees** (margin held, fees, encashment, release) and **expiry reminders** (60 and 30 days). The register and lifecycle are built; `bank.guarantee.expiring` is not emitted yet because there is no scheduled job reading it.
- **Post-dated issued cheques stay off the ledger** is not built: an issued cheque posts its payment on the day it is issued, even when its cheque date is later (the usual cheque-written treatment); the spec's off-ledger rule covers received cheques.
- **Approval through the workflow engine.** Claim approval is two permission-checked commands (`approve_manager`, `approve_finance`), not a workflow scenario; the line-manager lookup, the dated receipt limit and over-policy flags, and the "employee sees only their own claims and custody" scope (and employee role templates) are not built. Today every claim line needs a proof reference, which is stricter than the spec.
- **Counts at period close for custody**, a standalone `adjust` command (the only adjust today is cash returned at settlement), closing a custody account, and a bank-statement match for cheques (issued cheques are not yet offered to the reconciliation).
- **Screens.** Database and command layer only.

### Decisions I took (tell me if you disagree)

1. **Issued cheques are a twin table** (`bank.issued_cheque`), not new states on `bank.cheque`, so the received-cheque constraints and its commands are untouched.
2. **A cheque is a payment.** Issuing records an `ap.payment`, so the issuing user needs the payment and allocation rights as well as the cheque's own; taking one back needs `ap.payment.reverse`.
3. **A spend posts nothing; settlement does.** Funding is a ledger transfer, a spend only lowers the holder's balance, and finance approval of the settlement claim books the expense and VAT (one bill) and pays it out of the holder's cash account. Until then the ledger cash still shows the funding.
4. **Claim lines are entered net of tax** with a tax code, so the totals are exact and the bill matches the claim. If a tax rate changes between the claim and its approval, the approval is refused with a message and the claim is raised again.
5. **Guarantee entries and reminders wait** for the ledger roles (margin held, guarantee fees) and the scheduler to be specified; the register is complete without them.
6. **Spend and fund need `create` rights on custody accounts** under the generic row policy, so only roles that hold it (accountant, finance manager, company administrator) can record them for now; an employee role comes with the own-scope work.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, `pnpm db:create-staff`, then `pnpm test:db` (all 152 passed here after a reset; note that `db:create-staff` sets the local two-factor skip flag, which makes two tests in `rls.db.test.ts` fail until the flag is cleared or the database is reset, as it already did).
2. Hosted database: apply `20261223100000_cheques_custody_claims.sql`, then run `pnpm db:finance` once so the `ap.claim` numbering series exists. Read-only check: `select to_regclass('bank.issued_cheque') is not null and to_regclass('bank.guarantee') is not null and to_regclass('ap.custody_txn') is not null and to_regclass('ap.claim_line') is not null;`
3. Grant `ap.claim.approve_manager` to line managers (they also need `ap.claim.edit` to record the decision) and `ap.claim.approve_finance` to finance; both are in the finance manager template already.

## Part 8 — consolidation, intercompany mirroring, matching and elimination (branch `phase-05h-consolidation`)

### Plan

1. Read `consolidation.md` §3.2, §3.3, §3.5, §5, §10 and the part 5 migration; PR #33 was merged first. 2. One additive migration: partner parties, the pair table, mirror/match/accept functions, eliminations in `consol.run`, a residual check at sign-off, a data-driven provisional flag. 3. Commands in `intercompany.ts` on the existing command bus. 4. Database tests in the style of `payables.db.test.ts`. 5. Gates, docs, PR.

### What was built

- **`20261224100000_intercompany.sql`:** `consol.partner_party` (which party in a member's books stands for another group company, so a document to it is intercompany automatically) and `consol.intercompany_pair` (one row per mirrored transaction: both documents, both totals and currencies, the difference, its cause — none, timing, rate, missing side, amount — and its state: open, resolved, accepted with a reason). Both have RLS and the standard columns; the parent owns them and a member reaches its own side only through `consol.my_pairs`, which shows the other side as an amount, never as a document.
- **Mirroring without crossing companies:** `ar.invoice` is issued by the seller's own command; `consol.mirror_offer` records the offer (with the lines the buyer will see). The buyer's own command `consol.intercompany.mirror.accept` enters the buyer's bill through `createBillDocument`, choosing its own account and tax code, and `consol.mirror_accept` links it and matches. No command writes the other company's tables; the two sides meet only in the pair, and the events `consol.mirror.offered`, `consol.pair.matched` and `consol.pair.difference.found` announce each step.
- **Matching:** `consol.pair_match` compares the totals in the seller's currency (converted at the dated rate when the currencies differ), applies the dated tolerance of `consol.group_setting`, and sets cause and state. `consol.pair_accept_difference` (needs `consol.intercompany.reconcile`, a reason of three characters or more, refused when the other side is missing) and `consol.pair_rematch` (after a reversal-based correction in either company).
- **Elimination:** `consol.run` now refuses while open pairs exist for the period or earlier unless forced (the count is stored on the version, `open_pairs`), and for every resolved or accepted pair books one `elimination` entry that links to the pair: the receivable and payable still open at the period end at the closing rate, and that month's income and cost at the average rate, each translated in its own company's currency. What the two sides leave over is stored as `consol.version.intercompany_residual`, and `consol.sign_off` refuses a version above the tolerance unless the run was forced (§5 rule 4). The leftover is therefore visible, not hidden in the translation reserve.
- **Group overview:** `consol.group_overview` now returns `intercompany_unresolved`, and a row is provisional only while a dated rate is missing or an intercompany pair is open. The page shows "N intercompany differences still open", "a dated rate is missing", or, when neither applies, "Intercompany matched; the official figures come from the consolidation run" (English and Arabic).
- **Permissions:** `consol.intercompany.view|create|edit|deactivate|reconcile` (company administrator, finance manager, accountant, and view for the auditor), also listed in `core/identity/src/permissions.ts`.
- 9 new database tests in `modules/finance/src/intercompany.db.test.ts`: the offer and its visibility (§10 #3), accept and match, the elimination entry and its balance, a missing side stopping the run and a forced run recording its reason (#7), accepting a difference (right, reason, once), the residual refusing sign-off, the overview marking, refusals for strangers, and isolation of both new tables (#8). The consolidation test's setup now inserts the group settings and the Jordan perimeter only when they are missing, so the two files can run in either order.
- Gates run here against the local Supabase stack: `format:check`, `typecheck`, `lint`, `test` (137), `build`, and `test:db` (15 files, 161 tests) pass after `pnpm db:reset`.

### Not built

- **Screens.** The intercompany worklist, partner setup, versions list, run page, elimination list and drill-down are not built; this part is the database and command layer. Acceptance checks that need a screen (§10 #1 in full, #9) stay open, and #2 (a group user without membership in B cannot open B's documents) is covered by the existing group read-model design, not re-tested here.
- **Auto-accept pairs** (§3.2 step 2 "or as posted if the pair is set to auto-accept") and **intercompany cash transfers and fixed-asset transfers** (§3.2 step 4). Only an invoice to a group company mirrored as a bill is built. Credit notes against an intercompany invoice are not mirrored.
- **Partner accounts in posting** (§3.2 step 3). The receivable and payable still post to the ordinary control accounts; the elimination finds the group accounts from the documents' own ledger entries, so `consol.partner_account` is still configuration only.
- **Eliminations other than balances and income/cost:** intercompany dividends and capital against investment and equity (`investment_equity`), and unrealised profit or an asset-transfer gain (`intercompany_margin`, flagged for phase 06). A bill line on an asset account is not eliminated against income. `consol.elimination_rule` is still not read.
- **The live overview's totals are not net of intercompany.** Only its marking changed; the revenue, cost and owed totals still add every company's own figures, and the official, eliminated figures come from the run (§3.6).
- **Equity at the historical rate**, the group read-model drill and the `consol.group.drill` function, the approval scenarios of §6 and the export audit remain as listed in part 5.
- **Tolerance conversion** uses the group's reporting-currency tolerance converted to the seller's currency at the period's daily rate; a missing rate there falls back to no tolerance.

### Decisions I took (tell me if you disagree)

1. **Offer and accept, not a draft in the buyer's tables.** The buyer's bill is created by the buyer's own command, so company B's tables are never written by company A, and the offer waits in the group-owned pair table (consolidation.md §3.2 step 2's "draft awaiting acceptance").
2. **The pair, not the ledger, carries the link.** No column was added to `ar.invoice` or `ap.bill`; `mirror_key`, `invoice_id` and `bill_id` live in `consol.intercompany_pair`, keeping the document modules free of consolidation.
3. **Equal amounts in different months match, with cause `timing`** (informational); the run still eliminates each document in its own month.
4. **A forced run is allowed to the finance manager who can run** (as in part 5); this part does not add the owner-only force or the "run with forced differences" approval scenario of §6.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db` (161 passed here after a reset). If you ran `pnpm db:create-staff`, two tests in `rls.db.test.ts` fail until the local database is reset, as before. A migration applied with `supabase migration up` alone leaves existing companies' roles without the new permissions; reset instead.
2. Hosted database: apply `20261224100000_intercompany.sql`. Read-only check: `select to_regclass('consol.intercompany_pair') is not null and to_regclass('consol.partner_party') is not null and exists (select 1 from pg_proc where proname = 'mirror_offer');`
3. Setup for real use: register the partner party of each company through `consol.partner_party.register` (run in the parent), after creating in each company an active customer and an active supplier party that stands for the other.

## Part 9 — consolidation screens, and the Group overview net of intercompany (branch `phase-05i-consolidation-screens`)

### Plan

1. PR #34 was merged first; this branch starts from `main`. Read `consolidation.md` §3.3, §3.6, §7, §10 and the part 8 migration. 2. One small additive migration: group-level read functions (the worklist, company names) and the Group overview net of matched pairs. 3. Two missing commands (run, sign-off). 4. Four screens plus the run page in the navigation shell, in both languages, with the card design of ADR-0010. 5. Database tests, screenshots, gates.

### What was built

- **`20261225100000_consolidation_screens.sql`** (no new tables, so no new RLS surface): `consol.group_pairs` (the parent's worklist: both sides as amounts, never documents), `consol.group_companies` (names of the group's companies for a person who may see intercompany), `consol.matched_intercompany` (what matched pairs take out of one company's live figures), and a replaced `consol.group_overview` that is now **net of matched intercompany**: owed, overdue, revenue and cost no longer include the invoices and bills of matched or accepted pairs, and three new columns report what was removed. Open pairs are not removed; they stay visible and keep the figure provisional (consolidation.md §3.6, "management view: matched pairs only").
- **Commands:** `consol.run.execute` and `consol.run.signoff` (`runConsolidation`, `signOffConsolidation`), which the screens call; a forced run needs a reason.
- **Screens** under *Finance* in the shell (`/consolidation/...`, all group-capable): **Intercompany** (the worklist: cards per pair, chips that filter by state and by cause, accept a difference with a reason, compare again, and the buyer's "enter the bill" from an offer; in the Group it shows every pair, in a company only its own side); **Consolidation runs** (blockers first, the run form with force-and-reason, every version as a card with sign-off, and a run page per version with steps, rates used, left-over against the tolerance and the entries); **Eliminations** (every elimination entry with its lines and the pair behind it, filtered by version state); **Intercompany partners** (the registered stand-in parties and a register form). The Group overview's cards now say "net of intercompany" and show the amount removed.
- **Acceptance:** §10 #1 (the Group overview with the rate date, and the breakdown by company) and #9 (the Group context across group-capable pages in both languages and both directions) are now covered by screens; walked through in a browser in English and Arabic (right-to-left), screenshots in `docs/progress/phase-05/consol-*.png`. #2 (a group user without membership cannot open a company's documents) holds because the new functions return amounts only.
- 5 new database tests in `modules/finance/src/views-consolidation.db.test.ts`; 166 database tests pass after a reset.

### Not built

- **Investment against equity and unrealised-profit eliminations.** `consolidation.md` §10 has no acceptance check that needs them (they need the opening perimeter entry and phase 06 stock), so they stay listed. `consol.elimination_rule` is still configuration only.
- **Auto-accept pairs and partner accounts in posting.** No acceptance check needs them: §10 #3 holds with the offer-and-accept flow and the ordinary control accounts. Still open.
- **The perimeter and settings page and the mapping monitor** of §7 are not built; the run page shows blockers for open pairs only (a missing rate still stops the run with its named pair and date).
- **Resolving a pair from the Group view.** Accepting a difference or entering a bill is a command of the seller or buyer company, so from the Group a pair offers it only where the parent is itself a party and otherwise says which company to open (consolidation.md §3.1 step 2).
- The overview nets only the current month's income and cost, matching what it shows; the formal run remains the official figure.

### Decisions I took (tell me if you disagree)

1. **The Group overview is net of matched intercompany now**, because §3.6 says the management view eliminates matched pairs; open pairs are shown, not removed.
2. **All `/consolidation` pages are group-capable**, since they exist to show the group; actions still run as a command in the company the person is in.
3. **Native selects and date inputs in the forms** (styled with the design system's control class) until the design system has a select that works inside a `Field`.

### The look is pending the owner's approval

The screens follow ADR-0010 (cards, chips that filter, few clicks), but the owner has **not yet approved the look** of the finance screens, these included. Please judge the screenshots and say what to change.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db` (166 passed here). If you ran `pnpm db:create-staff`, two tests in `rls.db.test.ts` fail until the local database is reset.
2. To look at the screens: `pnpm db:create-staff`, give that account the group viewer, finance manager and consolidation sign-off roles in Algonova — Saudi Arabia, then open Finance, Intercompany.
3. Hosted database: apply `20261225100000_consolidation_screens.sql`. Read-only check: `select exists (select 1 from pg_proc where proname = 'group_pairs') and exists (select 1 from pg_proc where proname = 'matched_intercompany');`

## Part 11 — financial statements and the month-end close (branch `phase-05k-statements-close`)

### Plan

1. PR #36 was merged first; this branch starts from `main`. Read `financial-statements.md` in full, and the parts of `general-ledger.md`, `consolidation.md` and `budgets.md` it points at. 2. One additive migration with a new schema `statements`: definitions as data, the run, the trial balance, the ledger report, the indirect cash flow, the close. 3. Commands on the existing command bus in `statements.ts`, plus the delivered definitions, checklist and pack as seed data. 4. Database tests (`statements.db.test.ts`, 16) on two companies created for the test, so every figure is exact. 5. Gates, docs, PR. No screens: the pack is printable HTML and no acceptance check needs a page.

### What was built

- **`20261227100000_statements_close.sql`** (no earlier table changed; all new tables have RLS on `company_id` and the standard columns):
  - **Definitions are data.** `statements.definition` (key, kind, its own `number`, dated), `def_row` (heading, accounts, formula, total, spacer; rows name **group account codes or prefixes such as `41%`, never one company's account**, enforced by a check) and `def_column` (period, year to date, prior period, prior year, budget, variance of two earlier columns). Saving a definition makes the next version and leaves the earlier one.
  - **`statements.run`** computes any definition for one company or for the Group, for a period, with cost centre, business line and project filters. Exact decimals as text, in the company's base currency (or the reporting currency in the Group). It returns the columns' real dates, the rows, **blockers**, `provisional` (the period is open), `soft_closed` (it touches a soft-closed period), the time it was computed, a hash of the rows, and whether an earlier definition version was used for the same period (`comparatives_marked`). Each run is kept in `statements.run_log`. A balance sheet that does not balance is a blocker and never a plug; an account the definition does not cover, or an account with no group account, is named.
  - **One definition, company and Group.** In the Group context the same definition reads the consolidation ledger (the latest version of each month that is not superseded): income from the months of the window, the balance sheet from the last month's version, with the versions and the dated rates used, and a blocker for a month with no version. Matched intercompany is already eliminated in those versions. `statements.group_breakdown` drills a group row by company and group account.
  - **Trial balance** (opening, debit, credit, closing per account), **ledger report** (account, party, group account or filter, with an opening line and a running balance; the drill of every figure), and **indirect cash flow** by the cash flow category on each account, with an **unexplained** line that is zero when every account has a category.
  - **The close.** `statements.checklist_template` (12 tasks over six areas), a checklist per company and month with live checks written as code functions (bank accounts reconciled and signed off, receipts and payments allocated, depreciation posted, deferral releases posted, tax register rows linked to entries, intercompany pairs resolved, trial balance balanced with every account mapped, no draft invoices or bills in the month), three manual tasks (revaluation, accruals, budget variance review) for which no module exists yet, sign-off per area, soft close and close. A failing check must be **accepted with a reason by the finance manager** (who, when and why are kept); soft close and close are refused while a check fails unaccepted or a manual task is open; close also needs all six areas signed; a closed checklist and its sign-offs cannot change, even by the service role. Closing sets the five module groups of the month's period to soft-closed or closed and records each change.
  - **Business line administrators** see statements for the lines assigned to them in `statements.business_line_scope` only; naming another line is refused. Pack templates and issued packs are kept.
  - Permissions (`statements.*`, also in `core/identity/src/permissions.ts`), six sign-off rights (one per area) and two role templates: **Department head** (signs receivables, payables, banks and assets) and **Business line administrator**. The finance manager and the owner hold every right.
- **Commands** (`statements.ts`): save a definition, assign a business line, start the close, refresh, accept a failing check, tick a manual task, sign off an area, soft-close, close, issue a pack. **`provisionStatements`** (called by `provisionFinance`) seeds the balance sheet, the income statement (with year to date, prior year, budget and variance columns), the cash flow and trial balance definitions, the checklist, a standard pack template, and sets the cash flow category of the seeded fixed-asset accounts to *investing* and the capital accounts to *financing*.
- **The pack** (`buildPack`, `renderPack`): the statements, the cash flow, the trial balance, the perimeter and rates for the Group, and the names of those who signed off, printed in English, Arabic or both. Each language block has its own `lang` and `dir`, the stylesheet uses logical properties only and no colour literals, and amounts are formatted from the exact decimal text (never through a float). An open period prints a *Provisional* banner.
- 16 new database tests and 4 unit tests: statements §10 #1 to #8, plus the budget column and variance, the exact figures of the income statement, reproducible run hashes, the changed-definition marker, the group breakdown, and the frozen checklist. **202 database tests pass** after `pnpm db:reset` and `pnpm db:finance`; `format:check`, `typecheck`, `lint`, `test` (141) and `build` pass.

### Not built

- **Screens**: statements page, trial balance, ledger report, account and party statements, definition editor, close monitor (the data for it is `statements.close_status`) and pack builder. No acceptance check needs one. The owner's approval of the look of the finance screens is still pending; nothing was added to the shell.
- **Notes and schedules** in the pack (assets and depreciation, receivables and payables aging, tax position, related-party balances), the **close KPIs** other than progress and open blockers (days to close, margins, current ratio, net working capital), **definition changes through a change set** and the **close approval scenarios** of the workflow engine (the rights stand in for them), the **company layer** of definitions (delivered definitions are copied to each company at provisioning), and the **reopening** of a closed checklist (the ledger's own reopening still exists).
- **Checks with no module behind them**: foreign-currency revaluation and accruals are manual ticks; the budget variance review is a manual tick.
- **Business line scope for the budget column of someone without the full right** is applied, but no screen assigns lines yet (the command exists).
- **Group context**: no dimension filters, no budget column, and no group cash flow (the consolidation ledger holds no cash flow category).

### Decisions I took (tell me if you disagree)

1. **Statement rows name group account codes or prefixes** (`41%`), so one definition serves a company and the group without an account of one company in it.
2. **The balance sheet's "profit and loss to date" row sums every income and expense account up to the date**, because the year-end closing entry is not built yet; once it is, the row stays correct (the closing entry nets inside it).
3. **A trial balance filtered by a dimension shows the lines that carry it**; it balances when an entry carries the dimension on all its lines (the tests do that). A filtered balance sheet is likewise a view of tagged lines.
4. **Soft-closing refuses on the same conditions as closing** (a failing unaccepted check or an open manual task), and closing needs a soft close first and every area signed. Direct use of `ledger.period.set_state` still works for reopening, as before.
5. **Cash flow categories:** the chart template gave every account `operating`; seeded fixed assets are now `investing` and capital `financing`. Accounts the finance manager marks `none` show in the unexplained line, never hidden.
6. The definition's own version is the column `number`, because `version` is the standard row counter that every update bumps.

### Found, not fixed (outside this slice)

- **`consol.run` counts only entries with status `posted`**, so a reversed original is left out while its reversal is counted: after a reversal the company's income or expense is flipped in the consolidation ledger. The company statements here count both and net to zero. Recommended: count every entry in `consol.run` (a one-line change in the two queries), with a test that reverses a posted entry before a run.
- **`consol.run` carries only the month's income and expense**, so the profit of earlier months of the year lands in the translation reserve line. The group balance sheet balances, but it shows that profit as reserve (its "profit and loss to date" is the month's only). Recommended: translate year-to-date income and expense at each month's average rate, or add a retained-earnings line, before the group pack is used officially.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db` (202 passed here). If you ran `pnpm db:create-staff`, two tests in `rls.db.test.ts` fail until the local database is reset. The new test file creates its own companies, so it can also run twice.
2. Decide the cash flow category of every account of your real chart (the delivered template uses operating, investing for fixed assets, financing for capital) and who signs which area.
3. Hosted database: apply `20261227100000_statements_close.sql`. Read-only check: `select to_regclass('statements.definition') is not null and to_regclass('statements.checklist_task') is not null and exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'statements' and p.proname = 'run') and exists (select 1 from core.permission where key = 'statements.close.execute');`
4. To see a pack: call `issuePack` (command `statements.pack.issue`) with `languages` `en`, `ar` or `both`; the returned `html` prints directly.

## Part 16 — credit management and collections and disputes, first slice (branch `phase-05o-credit-collections`)

### Plan

1. Based on `main` after PRs #39 and #43 (the two specifications and ADR-0012), so nothing is stacked. Read both specifications in full and ADR-0012. 2. Two additive migrations, one schema each: `credit` and `collections`; no earlier table changed (the dated limit stays in `masterdata.credit_limit` and changes only through the party command). 3. Commands in `credit.ts` and `collections.ts`; the credit check runs inside the invoice command. 4. Database tests (`credit-collections.db.test.ts`, 14) on the real database. 5. Gates, docs, PR. **No screens in this part** (see "Not built").

The two specifications do not contain a "First build slice" section, so this slice is my own cut: everything that decides money, blocks or a customer's right to be invoiced, plus the records the checks read; the scorecard, the score computation, reviews, the workflow scenarios, the write-off proposal and all screens are left for later.

### What was built

- **`20261229100000_credit_management.sql`** (`credit` schema; every table has RLS on `company_id`, the standard columns and the audit trigger):
  - **Dated configuration, each row with a source:** `exposure_formula` (which components count; delivered as ADR-0012 decision 3: open invoices, approved unbilled work, advances and disputed amounts on; post-dated cheques and cover off), `setting` (exception validity 14 days, standing maximum 90 days, owner amounts at zero, cover notice 30 days), `requirement` (a limit is required when payment terms exceed 30 days), `block_rule` (two kinds: overdue balance over an amount for more than a number of days with no promise or dispute covering it; exposure over the limit by a percentage). Overlapping dated rows are refused by the database.
  - **Exposure** is `credit.exposure()`, a database function over `ar.invoice_open`, `ar.receipt_open`, the open dispute lines and the dated cover: each component per currency converted to the limit's currency at the dated rate of the check date, with the rates returned, exact decimals. Unallocated receipts reduce it, disputed amounts stay in it and are shown on their own line.
  - **The credit check** (`evaluateCheck`): *ok*, *within tolerance* (with the remaining credit), *over limit* (with the excess above limit plus tolerance), *blocked*, *no limit* (when the terms need one). `credit.check.run` logs it (append-only `check_log` with components, rates, limit and tolerance; a re-check of the same document key supersedes the open result and keeps the earlier one) and can open an exception request.
  - **The check is part of the invoice command.** `createInvoiceDocument` calls `creditGate`: an invoice over the limit, or for a customer on a credit block, is **held** (the command is refused with "Held for a credit exception") unless an approved, unexpired exception covers it; the exception is then used and the check is logged with the invoice. Credit notes are not checked. A company without the delivered credit configuration is not checked (`provisionCredit`, called by `provisionFinance`, gives it).
  - **Limit requests** (new, increase, decrease, temporary, review) keep a **snapshot** of limit, exposure, class and overdue; approval calls `masterdata.party.set_credit_limit`, which closes the previous dated limit and opens the new one. The requester cannot approve (command and database trigger). A temporary limit remembers the one it interrupts; the daily job `credit.limit.resume` restores it. A decrease below the exposure is accepted; the next document then needs an exception.
  - **Exceptions** (document, standing with a reviewer, block release for one document): request, decide (rights `credit.exception.approve`; `…approve_standing` for a standing one), cancel, daily expiry. They expire (default 14 days); a standing exception lasts at most 90 days (database trigger reading the dated setting); room is drawn down document by document until exhausted. A block release is valid only while the customer's block is the credit block, and is used up by one invoice.
  - **Block proposals:** `credit.block.propose` (a person), `credit.block.evaluate` (the rules; creates proposals with their evidence, never a block, and expires an open rule proposal when the rule stops firing), `credit.block.confirm` (calls `masterdata.party.block`; or dismisses with a reason), `credit.block.release` (calls the same command with `unblock`; refuses when the role's block is no longer the credit block, so an administrative block is not lifted; warns when the person who confirmed also releases). `requireCustomer` now allows a credit-blocked customer only with an approved release.
  - **Cover** (dated; counted only if the formula switches it on) and **risk class** (`credit.score.rate`: a person sets the class A to D or *unrated*, with the analyst rating and note; an override carries its reason; a change publishes `credit.score.changed` and touches no limit or block).
  - Rights `credit.*`, five specific ones (approve a limit request, approve an exception, approve a standing exception, confirm a block, release a block), a **Credit controller** role template; the finance manager and the administrator hold every credit right, and the finance manager now also holds the party-limit and party-edit rights its approvals call (also in `core/identity/src/permissions.ts`).
- **`20261229100100_collections_disputes.sql`** (`collections` schema, same standards):
  - **Dated configuration:** strategies and steps, assignment rules (business line and amount band), priority weights by age bucket, settings (clear-after days, promise reduction, "paid already" pause), the promise rule (30 days ahead, two open promises, one business day of grace), outcome codes, dispute reasons with owner role and deadline in business days, root causes. Delivered by `provisionCollections`: the **standard, firm and close watch** strategies (the days are the spec's examples, flagged as such in each row's source; the owner sets the real ones), eight outcome codes, seven reasons, seven root causes, promise and dispute numbering.
  - **Working calendar:** `is_business_day`, `add_business_days`, `next_business_day`, `business_days_between`: Sunday to Thursday plus the company's rows in `org.holiday`.
  - **Accounts and the worklist:** the nightly `collections.account.refresh` opens or updates one account per customer with a collectable overdue amount, takes the strategy from the risk class (unrated uses standard), keeps the collector sticky, then applies the assignment rules, works out the **priority** (collectable converted at the dated rate × age weight, less the open-promise reduction) **with its reason**, shows the next step, and clears accounts with nothing overdue for the dated days. Reassignment needs the manager right and a reason and keeps the history; hold ("do not chase before") and referral (a status and a hand-off note, with return).
  - **Steps** (`collections.step.run`): per invoice, once per invoice and step, on business days only, one message per customer; a reminder or letter is logged per invoice and emits `collections.step.sent`; a call task, escalation, write-off proposal task and referral review become actions on the worklist; a block-proposal step calls `credit.block.propose` (never a block). A step is skipped, and the skip logged, for a do-not-chase date, an open promise within its date plus grace, or a fully disputed invoice. Only the disputed amount is paused: the rest is still collectable.
  - **Contacts** (fill-once; a correction is a new note linked to the old; outcome codes; "paid already" sets a short pause and a bank-check task) and **promises** (instalment lines; at most two open; the latest date at most 30 days ahead unless the caller holds the manager right). The **promise job** decides each line past its date plus grace from receipts allocated since the promise was recorded, instalments drawing on the same receipts in date order: kept, partly kept or broken. A broken promise returns the customer to the worklist the next business day and emits `collections.promise.broken`; a second in 90 days adds an escalation task. A kept line whose allocation was later reversed re-opens at the next run.
  - **Dispute cases:** reasons with owner role and deadline, lines per invoice up to the open balance (database trigger; the same invoice and amount cannot be in two open lines), states open, in review, awaiting customer (the due date moves by the business days waited), resolved, closed; outcome per line; messages; a daily late flag. **An accepted line closes only with an issued credit note** (database trigger): receivables issues it with `ar.credit_note.issue`, then `collections.dispute.line.link_credit_note` checks it belongs to the invoice and covers the accepted amount. Closing needs a root cause; a closed case is read-only. A case never changes a balance.
  - `collections.overdue_on(date)` (and the view `collections.overdue_invoice`) is the read model: overdue, disputed and collectable per invoice, as of a date.
  - Rights `collections.*` with three specific ones (reassign, approve a far promise, run the steps), role templates **Collector** and **Collections manager**.
- **14 new database tests** (`credit-collections.db.test.ts`): credit §10 checks 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 14 and collections §10 checks 1, 2, 3 (non-working day), 4, 5, 6, 7, 8, 9, 10, 11, 14, 16 (company B sees nothing of company A in any of the 29 new tables). The test file runs twice in a row.

### Not built (and why)

- **No screens.** The credit position page, limit request and exception worklists, block proposals, the exposure monitor, the collector worklist, collection account page, contact form, promises and dispute case pages, strategy and rule setup, and the credit result chip on an invoice. The database, commands and read models are in place for them; a thin screen on top of an unreviewed look would not help you (the look of the finance screens is still pending your approval).
- **Credit:** the scorecard and the computed score and suggested limit; the monthly behaviour table and reviews (the 12/6-month cycle and the overdue-review KPI); parent-company exposure; daily exposure snapshots; the approved-unbilled-work and post-dated-cheque components (their sources, jobs and cheques-in-custody, are not read yet; the formula switches exist and the figures show 0); the workflow-engine scenarios (the finance manager and the owner above a dated amount; `exception_owner_amount` and `limit_owner_amount` are stored at zero and not yet enforced); the segregation rule "the person who issues an invoice does not approve its exception"; cover-expiry notifications; opening-limit upload; KPIs; print outputs.
- **Collections:** write-off proposals (receivables has no write-off command to hand them to yet); letters, statements of account and the dispute acknowledgement and outcome letters; the contact consent by channel (`parties.md` has no per-channel consent field yet, so the "customer refused this channel" skip is not built); recipient addresses on reminders (the log holds who and what, and `collections.step.sent` carries the invoices; the notification rule that sends it is not delivered yet); the credit-note request is made in two steps (issue with `ar.credit_note.issue`, then link); balance of the monthly root-cause report; the manager view and KPIs; the approval scenarios (far promise, referral, reopen a closed case) beyond the rights; party-merge moves; SMS and WhatsApp (decision 5); late-payment fees (decision 9, none).
- **Events are emitted, listeners are not.** Exposure and the overdue read model are computed at the moment of use from the receivables read models, so nothing is stale; the "listens to" lists of both specifications need no handlers yet.

### Decisions I took (tell me if you disagree)

1. **A first slice of my own** (the specifications do not name one): what decides money, blocks and the right to invoice, plus its records; configuration, reasons and codes are data.
2. **The credit check holds by refusing the invoice command, and `credit.check.run` is the step that logs it and opens the exception request.** A refusal rolls its own writes back, so the log and the request cannot live in the refused command. A screen calls `credit.check.run` first (as the specification's "held for exception" chip implies) and the invoice command repeats the check.
3. **Tolerance is a percentage** (`tolerance_pct` 10 means 10%) and **remaining credit is limit plus tolerance minus the exposure after the document**, as the concept table states. An exception covers what the document takes above limit plus tolerance.
4. **No limit does not hold an invoice**; it is a result and a warning (the specification only holds over-limit and blocked documents).
5. **A temporary limit resumes through a daily job**, because the party command opens limits with no end date. Between its end date and the job's run the temporary limit still applies.
6. **The working week is Sunday to Thursday by default.** `org.working_calendar.week` is read only when it holds a `workdays` list, which nothing writes yet; the company's holidays are read from `org.holiday`.
7. **Only the latest step an invoice has reached runs**, so an invoice found 50 days late does not trigger four steps at once.
8. **Rights:** the finance manager now holds `masterdata.credit_limit` create/edit/view and `masterdata.party.edit`, because approving a limit and releasing a block run the party commands under the approver's rights.

### What you must do and test

1. `pnpm db:reset`, `pnpm db:finance`, then `pnpm test:db`. Without a reset, existing roles in a database made before these migrations do not have the new rights: I ran `select core.copy_role_template(c.id, t.code) from core.company c cross join core.role_template t` on the local database instead of resetting it (another session was using it).
2. Set the real numbers (dated, with their source): strategy steps, priority weights, promise and exception limits, the block rules (none are delivered; a rule is needed before any proposals appear), the risk class of your customers.
3. Hosted database: apply `20261229100000_credit_management.sql`, then `20261229100100_collections_disputes.sql`. Read-only checks (each returns true or false):
   - `select to_regclass('credit.check_log') is not null and to_regclass('credit.exception') is not null and exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'credit' and p.proname = 'exposure') and exists (select 1 from core.permission where key = 'credit.exception.approve');`
   - `select to_regclass('collections.account') is not null and to_regclass('collections.dispute_line') is not null and exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'collections' and p.proname = 'overdue_on') and exists (select 1 from core.permission where key = 'collections.step.run');`
4. Decide: who may approve an exception above which amount (the stored thresholds are zero), and whether a customer with no limit and long terms should be held (decision 4).

 track-a-finance

 phase-05o-credit-collections
## Handover

Next in this phase, in this order: (1) the consolidation leftovers (done in part 13: counting reversed entries and carrying earlier months; still open: perimeter and settings page, mapping monitor, investment against equity and margin eliminations, auto-accept, partner accounts in posting) only if the owner still wants them; (2) the forms are done in part 14 except the payables approval worklist (it needs a bill approval command) and the items under "Not built" in part 14; the look is still pending his approval; (3) credit management and collections are built as a first slice in part 16 (screens, scorecard, reviews and write-off proposals still open); (4) multi-currency revaluation, then the open gaps above, starting with credit limits, payment runs and withholding tax, then deposit slips, cash counts, forecast additions, corporate cards and the guarantee entries and reminders. All phase 05 migrations are applied locally only; never run them against a hosted database.

 main
## Part 17 — credit and collections screens (branch `track-a-finance`)

### Plan

1. Based on `main` plus PR #48 (the `credit` and `collections` data layer). 2. Read-side loaders in one file (`apps/web/src/lib/credit-screens.ts`), run with the caller's rights; every write goes through the existing commands. 3. Eight screens in the finance look (ADR-0010: cards, KPI tiles, chips that filter, pill buttons, one gold next action). 4. Navigation entries, English and Arabic text, demo records, screenshots. No migration.

### What was built

- **Credit** (`/credit`): the exposure monitor. A tile row (customers with a limit, over limit, on credit block, waiting for approval), chips for *within limit / within tolerance / over limit / blocked / no limit* that also filter, and one card per customer with exposure, a utilisation bar, the limit, the remaining credit and the class. The status is worked out with exact decimals (limit plus tolerance), the same rule as the credit check.
- **Credit position** (`/credit/[customer]`): limit and tolerance, exposure with its parts (open invoices, unallocated receipts, disputed, cover, unbilled work, post-dated cheques; the ones the dated formula switches off are marked "not counted") and the rates used, risk class, covers, the customer's own requests, exceptions and block proposals, and the last ten credit checks. Actions: request a limit (all five types), set the risk class (a change needs a reason), request an exception, propose a block.
- **Credit approvals** (`/credit/approvals`): the three worklists. Limit requests (approve, reject with a reason, withdraw your own), exceptions (approve with an amount and an expiry, reject, cancel an approved one), block proposals (confirm, dismiss with a reason, release a confirmed block with a reason). Someone who raised a request sees "you raised this, so another person decides" instead of an approve button, matching the command and the database trigger.
- **Collections** (`/collections`): tiles (overdue per currency with the collectable part, actions due, promises due, late disputes), chips (all, mine, step due, active, referred, on hold) and the worklist by priority with the reason and the next step.
- **Collection account** (`/collections/[customer]`): overdue and collectable per currency, the oldest invoice, next step, overdue invoices (with the disputed part marked), open actions (done or skip), contacts, promises, disputes. Actions: record a contact (the gold next action), record a promise, open a dispute, hold, assign (needs the manager right; the command checks it), refer and take back.
- **Promises** (`/collections/promises`) and **dispute cases** (`/collections/disputes`, `/collections/disputes/[id]`): lines, received, state chips; a case page with the outcome per line (the three amounts must add up, checked before sending), the credit note link (offered only from credit notes of that invoice), messages, start review, waiting for customer, and closing with a root cause.
- **Navigation:** *Credit* and *Collections* in Finance, shown with the rights `credit.check.view` and `collections.account.view`.
- **Demo data:** `pnpm db:demo` now also gives the three demo customers limits and classes, and adds one limit request, one exception request, one block proposal, one contact, one promise and one dispute (fixed keys; safe to run again).
- **Screens verified** in a real browser with the local database, in both directions, screenshots `docs/progress/phase-05/p17-*-en.jpg` and `-ar.jpg`; a contact was recorded through the screen end to end.

### Not built

- Credit: the scorecard and reviews worklist, the opening-limit and cover upload pages, rules and scorecard set-up pages (configuration is still data seeded or edited by command), the credit result chip on the invoice form, print outputs, KPIs on the finance workspace.
- Collections: the manager view (load by collector), strategy and rules set-up pages, the reminder log page, write-off proposals, statements and letters, uploads. A promise has one instalment in the form (the command accepts several). A dispute is opened for one invoice from the overdue list (the command accepts several lines; an invoice that is not yet overdue cannot be picked from this page).
- Reasons shown on a worklist card ("SAR 20700.00, 22 days, no promise") are written by the refresh command in English only; they are data, not screen text, and appear in English in the Arabic view (see decision 7).
- No browser test of the click budget for these pages yet. The approve and reject buttons were checked by reading the code and the part 16 database tests, not by a second signed-in person in the browser.

### Decisions I took (tell me if you disagree)

1. **Class "unrated" is shown as the word, not a letter** (Class Unrated / فئة غير مصنّف), so a customer nobody rated never looks like grade A to D.
2. **Customers appear in the exposure monitor only when they have a limit, a balance or a block**; a customer with none of these is not listed.
3. **The credit "status" chip on the monitor is computed on screen from the same rule as the check** (within limit; over the limit but inside the tolerance is "within tolerance"; beyond limit plus tolerance is "over limit"; a block wins). *No limit* is a neutral chip, never a block (part 16 decision 4).
4. **Segregation on screen:** a request or exception raised by the signed-in person shows no approve or reject buttons. This is a courtesy; the command and the database remain the control.
5. **Approving an exception proposes the requested amount and fourteen days from today** (the delivered setting), both editable in the dialog. ⚠️ Money: the approver sees and may change both before approving.
6. **A promise recorded from the screen covers all overdue invoices of the chosen currency**; the 30-day limit is enforced by the command, not the form.
7. **Reasons on the worklist stay English** until the refresh command stores a reason code with values instead of a sentence. *Recommendation:* store the code and the numbers and format them in each language (a small change to `collections.account.refresh`). Not applied tonight because it touches the data layer of part 16.

### What you must do and test

1. Local database: `pnpm db:reset`, `pnpm db:finance`, `pnpm db:create-staff`, `pnpm db:demo`; then sign in and open Finance → Credit and Collections. (The shared local database was **not** reset tonight: the two part 16 migrations were applied to it directly, and role templates were copied to the existing companies.)
2. Try it: Credit → Al Wasl Logistics (over its limit) → *Request an exception*; sign in as a second person with `credit.exception.approve` and approve it from *Credit approvals*. Collections → Nakheel → *Record a contact*.
3. Hosted database: no new migration in this part.
4. Decide: the stored owner-approval amounts are still zero (part 16 decision 4).

 track-a-finance
## Handover

Next in this phase, in this order: (1) the consolidation leftovers (done in part 13: counting reversed entries and carrying earlier months; still open: perimeter and settings page, mapping monitor, investment against equity and margin eliminations, auto-accept, partner accounts in posting) only if the owner still wants them; (2) the forms are done in part 14 except the payables approval worklist (it needs a bill approval command) and the items under "Not built" in part 14; the look is still pending his approval; (3) credit management and collections are built as a first slice in part 16 and their screens in part 17 (scorecard, reviews, set-up pages, write-off proposals and letters still open); (4) multi-currency revaluation, then the open gaps above, starting with credit limits, payment runs and withholding tax, then deposit slips, cash counts, forecast additions, corporate cards and the guarantee entries and reminders. All phase 05 migrations are applied locally only; never run them against a hosted database.

## Part 18 — multi-currency revaluation (branch `track-a-finance`, second PR)

**Built.** `general-ledger.md` §3.6 rule 3 and §10 check 7.
- Migration `20261231110000_fx_revaluation.sql`: `ledger.revaluation_run` (one per company and as-of date), `ledger.revaluation_entry` (one posted entry per module group, with its reversal) and `ledger.revaluation_line` (what each account carried, the rate used, the revalued value and the difference). Run, entry and line figures cannot be edited (guard triggers). New rights `ledger.revaluation.view`, `.create`, `.edit` (the last only so the reversal can mark a run reversed), given to the administrator and the finance manager; the auditor sees.
- Chart account **4920 Unrealised exchange difference** (income) and the posting rule `ledger.revaluation` / `fx_unrealised`.
- Commands `ledger.revaluation.run {asOf, currencies?}` and `ledger.revaluation.reverse {runId}` in `modules/finance/src/revaluation.ts`. The run takes every foreign-currency balance as of the date of the receivable and payable control accounts (per customer or supplier) and of the accounts linked to a bank account, values it at the dated rate, and posts the difference as one entry per module group (a control account accepts postings only from its own module). A missing rate stops the whole run and names the currency and date. The mirror entry is dated the next day and is posted at once when that period is open; otherwise the run stays "awaiting reversal" and the reverse command posts it later (refused while the period is closed).
- Screen **Finance → Revaluation** (`/revaluation`): last run, last difference, runs waiting for reversal; each run with its lines (account, party, foreign balance × rate, carried → revalued, difference) and the state; *Run revaluation* (date, default the last day of the previous month) and *Reverse now*. English and Arabic, screenshots `docs/progress/phase-05/p18-*`.
- Tests `modules/finance/src/revaluation.db.test.ts` (4): gain at the month-end rate preferred to the daily rate and reversed next day with the account back at its document value; loss kept while the next period is closed, refused reversal, then reversed; missing rate refused naming the currency and date; the right is required and another company sees no run.

### Decisions needing Moneer (recommendation already applied)

1. **Period-end rate = the dated `month_end` rate, else the `daily` rate of that day** (constants `REVALUATION_RATE_TYPE` and `REVALUATION_FALLBACK_RATE_TYPE`). The spec only says "period-end rate". Pegged currencies are handled by the existing rate lookup.
2. **Balance-based, not per document**: one revaluation per account, currency and party from the ledger, not per open invoice. It matches the spec's "balances" and keeps the sub-ledger untouched; the realised difference at settlement is still measured against the document rate, so the next-day reversal is required.
3. **One run per as-of date.** Entries dated before the date but posted after the run are picked up by the next period's run, not by repeating the run. *Recommendation:* add a "rerun" that reverses and replaces a run only if finance asks.
4. **The reversal is dated the day after the as-of date** (the first day of the next period for a period end). The original entry keeps its "posted" status and is mirrored by a second entry (the ledger's own reversal would take the original date).
5. **One net unrealised account (4920, income)**: gains credit it and losses debit it, so a net loss shows as a negative balance there. *Recommendation:* split into a gain and a loss account only if the statements need them.
6. The three revaluation tables get an `edit` right because the platform's row policies require it for any update; it is not a screen right.

### Not built
Per-document revaluation and its schedule; other foreign-currency monetary accounts (prepayments, deferrals, loans); a scheduled or automatic run at close (the close checklist does not yet look for a revaluation); a print; the revaluation step in the month-end close monitor; translation to a Group currency (that is consolidation, already built).

### What you must do and test
1. Local database: `pnpm db:reset`, `pnpm db:finance`, `pnpm db:create-staff`, `pnpm db:demo` once every track has finished. (The shared database was **not** reset tonight: the migration was applied to it directly and role templates were copied again.)
2. Enter a month-end rate for a foreign currency (Finance → rates), post a foreign balance to a bank account, then Finance → Revaluation → *Run revaluation* on the last day of the month; open the journal to see the entry and the mirror on the next day.
3. **Hosted database:** apply `supabase/migrations/20261231110000_fx_revaluation.sql` yourself. Read-only check, true when it is in place:
   `select exists (select 1 from information_schema.tables where table_schema = 'ledger' and table_name = 'revaluation_run') and exists (select 1 from core.permission where key = 'ledger.revaluation.edit') and exists (select 1 from pg_trigger where tgname = 'revaluation_run_guard') as applied;`
   New companies get account 4920 and the posting rule when finance is provisioned (`pnpm db:finance`); an existing hosted company needs that command once.

## Handover

Next in this phase, in this order: (1) the consolidation leftovers (done in part 13: counting reversed entries and carrying earlier months; still open: perimeter and settings page, mapping monitor, investment against equity and margin eliminations, auto-accept, partner accounts in posting) only if the owner still wants them; (2) the forms are done in part 14 except the payables approval worklist (it needs a bill approval command) and the items under "Not built" in part 14; the look is still pending his approval; (3) credit management and collections are built as a first slice in part 16 and their screens in part 17 (scorecard, reviews, set-up pages, write-off proposals and letters still open); (4) multi-currency revaluation is built in part 18; then the open gaps above, starting with credit limits, payment runs and withholding tax, then deposit slips, cash counts, forecast additions, corporate cards and the guarantee entries and reminders. All phase 05 migrations are applied locally only; never run them against a hosted database.
 main
 main
