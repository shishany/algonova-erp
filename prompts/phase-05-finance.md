# Phase 05 — Finance

Read `CLAUDE.md`, `docs/ROADMAP.md`, `docs/decisions/` (ADR-0001, 0005–0010) and `docs/design/README.md`. Then read only:
- Finance: `docs/design/modules/general-ledger.md`, `consolidation.md`, `invoicing-and-receivables.md`, `payables.md`, `tax-management.md`, `cash-and-banks.md`, `budgets.md`, `fixed-assets.md`, `financial-statements.md`, `finance-workspace.md`
- Specifications finance reads from (already built): `modules/parties.md`, `products-and-services.md`, `organisation.md`, `currencies-and-rates.md`, `tax-codes.md`, `agreements-and-renewals.md`, `requests-and-jobs.md`, `commission.md`, `company-legal-documents.md`, `company-expenses.md`
- Core rules they rely on: `data-model-conventions.md`, `security-and-roles.md`, `audit-and-history.md`, `screen-engine.md`, `workflow-engine.md`, `numbering.md`, `document-flow.md`, `reporting-and-kpis.md`

Branch: `phase-05-finance` (from `main`; phase 04 is merged, PRs #17, #18, #19). PR title: `Phase 05 — Finance`.

## Scope (from `docs/ROADMAP.md` and D6, ADR-0010)

Ledger and posting, invoicing (ZATCA Phase 2 deferred, ADR-0002), VAT, cash and banks, budgets, fixed assets — ten specifications, all "Decisions taken."

1. **General ledger** — chart of accounts (tree, categories, cash-flow class, locks), journal entries (balanced, immutable, period-checked), posting profiles, dimensions (company, branch, department, project, business line, employee, asset — already seeded by phase 04's `org` schema), fiscal periods, open/close, foreign-currency revaluation, deferrals.
2. **Consolidation and intercompany** — the mandatory Group context (company switcher gains a consolidated view beside each single company, per `consolidation.md` §11 decision 1), intercompany elimination, intercompany balances.
3. **Invoicing and receivables** — invoices from agreements (phase 04's `work.job_billing`) and from requests/jobs interim billing (now final), credit notes, collections, ageing, credit control (reuses `parties.md` credit limits).
4. **Payables** — vendor bills, payment runs, custody, claims, expense reimbursement (replaces phase 04's interim `company-expenses.md` handling).
5. **Tax management** — the register built from posted lines, filing periods, the VAT return working paper with box definitions and drill-down, adjustments, settlement via payables, withholding deductions, reverse charge (uses phase 04's `tax` schema and Saudi Arabia seed — the two real-estate rows and the pegs need the owner's tax-adviser sign-off noted as still open in `docs/progress/phase-04.md`).
6. **Cash and banks** — bank accounts, reconciliation, cheques, guarantees, transfers.
7. **Budgets** — budget lines by dimension, variance against actuals.
8. **Fixed assets** — register, depreciation, disposal.
9. **Financial statements and close** — trial balance, income statement, balance sheet, cash flow, the period-close checklist.
10. **Finance workspace and design language** — the design-system changes ADR-0010 adds before the first finance screen: Algonova's own button styling, the card shell, workspace grid, density token, `KpiCard` action/peek/target bar (signed delta, colour follows good or bad, never up or down), a status chip that is also a one-click table filter, and a tested click budget. These land in `packages/ui` and shape every module's overview from here on, not only finance's.

Every table: standard columns, RLS on `company_id`, permissions in the catalogue, audit trigger, cross-company test. Every write a command (Zod, permission-checked, idempotent, audited). Posted documents are reversed, never edited. Money and quantities exact decimals with currency, per `CLAUDE.md` rule 5.

## Acceptance

- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass; `pnpm test:db` passes after `pnpm db:reset`.
- Each specification's acceptance list (its §10) is covered by a test or listed in the report as not built, with the reason.
- A journal entry is never unbalanced and never edits a posted period; reversal, never edit, on every posted document.
- The Group context's consolidated view and intercompany elimination both have at least one test.
- `packages/ui`'s new components (button variants, card shell, `KpiCard` additions, status-chip filter) have the same WCAG AA contrast test coverage as the rest of the design system.

## Gate

**Algonova's books for one month run on the platform in parallel with Zoho Books.** That parallel run is the owner's own month-end exercise and cannot be done inside a build session. This phase delivers the ledger, postings, invoicing, payables, tax register and statements needed to run it; the gate itself is recorded as open in the report until the owner has done that comparison.

## Out of scope

ZATCA Phase 2 e-invoicing (ADR-0002, deferred), real bank-feed or payment-gateway connectors (stubs only, per `integration-and-data-exchange.md`), supply chain (phase 06), payroll posting (phase 07), and anything in `docs/design/modules` for phase 06 onward.
