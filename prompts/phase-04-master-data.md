# Phase 04 — Master data and Algonova operations

Read `CLAUDE.md`, `docs/ROADMAP.md`, `docs/decisions/` (ADR-0001, 0005–0010) and `docs/design/README.md`. Then read only:
- Master data: `docs/design/modules/parties.md`, `products-and-services.md`, `organisation.md`, `currencies-and-rates.md`, `tax-codes.md`
- Operations: `crm.md`, `agreements-and-renewals.md`, `requests-and-jobs.md`, `commission.md`, `conformity-advisory.md`
- Core rules they rely on: `data-model-conventions.md`, `security-and-roles.md`, `audit-and-history.md`, `screen-engine.md`, `workflow-engine.md`, `numbering.md`

Branch: `phase-04-master-data` (from `main`; phase 03 is merged, PR #16). PR title: `Phase 04 — Master data and Algonova operations`.

## Scope (from `docs/ROADMAP.md`)

Parties, products and services, organisation, then the Tracker's CRM, agreements, renewals, jobs, commission and Conformity Advisory. The ADR-0010 design-system refresh is **not** part of this phase (it lands with phase 05).

1. **Master data** — schemas `masterdata`, `org`, `tax` and the currency and rate tables in `core`: parties with roles, identifiers, channels, addresses, bank accounts (second-person confirmation), relationships, groups, payment terms, credit limits, duplicate check, change requests; products, categories, units, price lists (dated); departments, cost centres, business lines, projects, calendars, dimensions; dated exchange rates, pegs and the lookup rule; tax codes, dated rates, determination and the Saudi Arabia seed.
2. **Operations** — schemas `crm`, `agreements`, `work`, `commission`, `conformity`: leads, deals (one move command), activities, quotations; agreements with terms, lines, renewal register; requests, request lines, jobs, dependencies, time entries, interim billing and receipts; commission lines from receipts (idempotent), statements, clawbacks; Conformity Advisory as an edition on the core.
3. Every table: standard columns, RLS on `company_id`, permissions in the catalogue, audit trigger, and a cross-company test. Every write a command (Zod, permission-checked, idempotent, audited).
4. Numbering series and workflow scenarios declared for the documents that need them; dated configuration seeded with a source.
5. Screens as definitions, in both languages, for the entities the phase can show; the rest listed in the report.

## Acceptance

- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass; `pnpm test:db` passes after `pnpm db:reset`.
- Each specification's acceptance list (its §10) is covered by a test or listed in the report as not built, with the reason.
- Money and quantities exact decimals with currency; commission examples of `commission.md` §5 hold; rate lookup follows `currencies-and-rates.md` §5.

## Gate

**The Tracker is retired with all data moved.** The migration needs the Tracker's production data and the owner's reconciliation run, which a build session cannot do. This phase delivers the target model, the import keys (`source`, `external_id`) and reconciliation queries; the gate itself is the owner's run and is recorded as open in the report until it is done.

## Out of scope

ADR-0010 design-system changes, finance posting, real notification providers, the visual designers, company legal documents, company expenses, personal tasks and the daily overview (separate specifications, later), and anything in `docs/design/modules` for phases 05 onward.
