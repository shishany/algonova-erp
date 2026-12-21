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

## Handover

Next in this phase, in this order: (1) cheques and guarantees, custody and petty cash, expenses and claims together (all build on the payables groundwork above); (2) consolidation screens and the remaining intercompany/elimination logic (payables now exists, so real intercompany mirroring and elimination can be built); (3) budgets and fixed assets; (4) financial statements and close; (5) a documentation session for credit management and collections (payables.md §162/§163 have no specification yet), then build it; (6) the ledger, receivables, tax, cash and payables gaps above, starting with revaluation, credit limits, payment runs and withholding tax. All phase 05 migrations are applied locally only; never run them against a hosted database.
