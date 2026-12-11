# Phase 05 — Finance

(Written by the phase 05 build session from `docs/ROADMAP.md` and ADR-0010, because the file did not exist.)

Read `CLAUDE.md`, `docs/ROADMAP.md`, `docs/decisions/` (ADR-0001, 0005–0010) and `docs/design/README.md`. Then read only the ten finance specifications in `docs/design/modules/` (`general-ledger.md`, `consolidation.md`, `invoicing-and-receivables.md`, `payables.md`, `tax-management.md`, `cash-and-banks.md`, `budgets.md`, `fixed-assets.md`, `financial-statements.md`, `finance-workspace.md`) and the core rules they rely on.

Branch: `phase-05-finance` (from `main`; phase 04 is merged, PRs #17–#19). PR title: `Phase 05 — Finance`.

## Scope (from `docs/ROADMAP.md`)
Ledger and posting, invoicing (ZATCA Phase 2 deferred, ADR-0002), VAT, cash and banks, budgets, fixed assets; plus the ADR-0010 requirements: the Group context and Algonova's design language (first within the phase).

## Acceptance
- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass; `pnpm test:db` passes after `pnpm db:reset`.
- Each specification's §10 list is covered by a test or listed in the report as not built, with the reason.

## Gate
Algonova's books for one month run on the platform in parallel with Zoho Books. This needs the owner's chart, opening balances and a month of real documents; a build session cannot do it, so the gate stays open in the report.
