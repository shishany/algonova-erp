# Phase 04 — Master data and Algonova operations

## Plan

1. Prompt `prompts/phase-04-master-data.md`.
2. Migration A: currencies and rates, tax (`tax`), with the Saudi Arabia seed and lookup functions.
3. Migration B: `org` (departments, cost centres, business lines, projects, calendars) and `masterdata` (parties, products, units, price lists).
4. Migration C: `crm`, `agreements`, `work`, `commission`, `conformity`.
5. Permissions, role templates, numbering series for the new documents.
6. Commands (`@algonova/masterdata`, `@algonova/operations`): party create with duplicate check, bank confirmation, rate lookup, deal move, agreement approval, request to job, receipt to commission.
7. Database tests: RLS per table, rules of each specification's acceptance list.
8. Entity definitions and the Parties / Deals screens; report; gates; PR.

## Report

**Status:** built and tested at the database and command level; `typecheck`, `lint`, `test` (123) and `build` pass; `test:db` passes (74 tests, 23 of them new). The two new screens compile and build but were **not walked through in a browser**. The phase gate (Tracker retired, all data moved) is **open**: it needs the Tracker's production data and your reconciliation run.

### What was built

- **Database** (four forward-only migrations, `20261210100000…100300`): 93 new tables in `masterdata`, `org`, `tax`, `crm`, `agreements`, `work`, `commission`, `conformity`, plus dated exchange rates and company currencies in `core`. Every company table has the standard columns, row-level security on `company_id` and the audit trigger; the guard tests now scan all new schemas. Rules that must hold whatever the caller does are in the database: locked legal name and identifier numbers, one live party per VAT, CR, national ID or iqama, second-person bank confirmation with the bank letter, exchange rates never rewritten, no overlapping price lines, cost-centre periods or credit limits, department shares totalling 100% at commit, deals moved only through the move function, issued quotations and approved agreement terms frozen, job fee fill-once, billed ≤ fee and receipts ≤ billed, append-only receipts, one referral per client on a date, idempotent commission lines, certificate numbers unique after normalisation, product codes locked, evidence decisions final, platform-English check.
- **Dated configuration seeded with its source:** pegs (SAR, AED, JOD, OMR to USD), Saudi Arabia tax codes and rates (5% then 15%), Jordan and Oman (inactive), the two real-estate rows **inactive and unapproved, to confirm with the tax adviser**; renewal notice 45 and price notice 30 days, request scope, alert days, and the commission plan (20% deduction, rates 5 and 10, monthly, from 6 Nov 2026).
- **Commands** (`@algonova/masterdata`, `@algonova/operations`): party create (duplicate check, numbering, import by `source`/`external_id`), add role, activate, block, change request and decision, relationships, bank accounts, credit limit, merge, rate entry and lookup (direct, inverse, peg, cross, age limit), product, price list and lines, client prices from agreements, departments with automatic cost centres, business lines; leads, qualify (calls the party command), deals and the move command, activities, quotations; agreements, approval, renewal; requests, scope check, line decision into jobs with an exact fee split, job status and dependencies, timers, billing and receipts with commission accrual and clawback, statements; conformity products, code change, certificates, evidence. Provisioning: `pnpm db:operations`.
- **Web:** *Parties* (list, quick create with the duplicate warning) and *Deals* (board by stage, move, totals per currency), in Arabic and English.

### Acceptance (specification §10 lists)

Covered by tests: parties 1–7, 11, 12 (cross-company check runs over every new table), sensitive identifiers hidden without the right; rate lookup rules; tax dating; price determination; department and cost-centre rules; deal move, lost reason, weighted value; quotation freeze; agreement approval, notice dates, per-use overlap, renewal; request scope and pricing from the agreement; fee split, dependencies; commission example 10,000 → 800, idempotence, clawback, carry-forward, second-person statement approval; conformity locks. Parties 8 (sharing with group companies), 9 (access log on sensitive views) and 10 (portal user) are **not built**.

### Decisions I took (tell me if you disagree)

1. **Tax seeds are global read-only tables** this phase (company additions arrive with phase 05).
2. **Activation approval** for groups that require it is a steward right (`masterdata.party_group.edit`) until the workflow scenarios are wired; others activate directly.
3. **Pegs are seeded approved** from the central banks' published rates; finance confirms them in phase 05.
4. **Free service** = standard price zero and no client or agreement price.
5. **Commission accrues inside the receipt command** (same transaction) instead of through an event listener, because no event dispatcher for modules exists yet; the event is still emitted.
6. Default business lines *Conformity Advisory* and *Technology* are placeholders in the provisioning script; rename them.

### What is not built (honest list)

- **Gate:** Tracker migration and reconciliation. I did not read the Tracker or executive-intelligence repositories this session, so nothing was harvested from them; the model follows the specifications.
- **Screens as data:** the Parties and Deals pages are hand-written, not drawn from `defineEntity` definitions; no object pages, quotations, agreements, requests or jobs screens.
- **Master data:** party sharing with group companies, workflow scenarios (activation, change, credit, merge, bank), uploads, expiring-identifier and stale-deal notifications, GTIN check digits, mass price change, tax-inclusive net prices, fiscal calendar and years, sites, dimension types, personal cost splits, cost-centre confirmation command, holidays and working-day counting, branch detail commands, exemption certificates, withholding rules, tax consistency checks on submit, group-shared and budget rates.
- **Operations:** deal lines and contacts, lead disqualification, quotation approval, agreement amendments and termination, reminder and overdue jobs, recharges, sub-stages, alerts, commission frequency job and role-end rules; Conformity assessments, registrations, regulation notices, published-data copy, tariff loading, reminder jobs, sheet verification command.

### What you must do and test

1. `pnpm db:reset`, then `pnpm db:engine`, then `pnpm db:operations`, then sign in.
2. Open **Parties**: create an organisation, then try the same VAT again (refused) and a similar Arabic name (warning). Switch to Arabic and check direction.
3. Open **Deals**: it is empty until deals exist (they come from the commands or the Tracker migration).
4. Give the tax adviser the two real-estate rows and the peg list to confirm.
5. For the gate: provide the Tracker export or database access; the import keys and reconciliation steps are in `parties.md` §9.

## Tracker import and object pages (second session)

**Branch** `phase-04-import-and-pages`. The Conformity Advisory registers were imported and reconciled; the five object pages are built from screen definitions.

- **Import:** `pnpm db:import-tracker`, idempotent through `source` + `external_id`, only through commands, local database only. Counts and problem categories are in [phase-04-tracker-reconciliation.md](phase-04-tracker-reconciliation.md): 100 of 100 clients, 98 of 100 contacts (1 names an unknown client), 3 of 3 agreements, 9 of 9 requests, 20 of 20 jobs, no duplicate VAT or CR. New commands: `masterdata.party.set_imported_status`, `agreements.agreement.import`, `work.job.import`; party relationships and products are now idempotent.
- **Object pages:** party, deal, agreement, request and job are defined with `defineEntity` and `defineScreen` (`modules/masterdata/src/entities.ts`, `modules/operations/src/entities.ts`); one generic renderer draws every list and object page (`apps/web/src/app/(app)/objects/`), with related tables, status chips, links by name and buttons that call the entity's commands (approve agreement, submit request, start and complete job). Walked through in a browser in English and Arabic, signed in as a local test user. The deal page was checked on an empty pipeline and on a fixture deal.
- **Tests:** 8 new database tests (idempotent import, imported status, relationship, agreement approval, job with invoice, company isolation, every definition field is a real column, deal through its definition) and 7 fast tests of the export mapping with made-up fixtures. The existing database tests need a clean database (`pnpm db:reset` first), because real client names now trigger duplicate warnings in company SA.
- **Gate:** import and reconciliation are done for Conformity Advisory. The gate (Tracker retired) stays open until the owner reviews the reconciliation (90 parties *needs review*, country assumed Saudi Arabia, 3 directory records without a client) and the other workstreams, which are empty in the export, are confirmed empty in production.

## Handover

Next in this phase if continued: (1) the owner's review of the reconciliation, then the same import against the production export of the other workstreams if they have data, (2) the workflow scenarios, (3) the notification jobs for renewals, overdue work and certificates, (4) create and edit forms on the object pages (today they read and run buttons; creation stays in the Parties dialog and the commands), (5) party sharing with group companies, access log on sensitive views and the portal user (parties 8–10).
