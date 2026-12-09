# Algonova ERP — Roadmap

Every phase follows the build sequence in `docs/architecture.md` §12. Each phase ends at a gate that is proven on real Algonova data. Existing systems (Tracker, Zoho Books) keep running until their replacement passes its gate.

**Status key:** ✅ done · 🔨 in progress · ⏳ next · — not started

| # | Phase | What it delivers | Gate | Status |
| --- | --- | --- | --- | --- |
| 00 | Repository and references | This repository, the documents, the Triosuite reference, rules for build sessions | Repository on GitHub | ✅ |
| 01 | Design System and monorepo | pnpm + Turborepo workspace, CI, `packages/ui` (Algonova tokens, components, brand assets, Arabic/English, RTL), a style-guide page in `apps/web` | The style guide shows every component in both languages and both directions; CI is green | ✅ |
| 02 | Kernel, identity and shell | Local Supabase (CLI on Docker) wiring, the `core` schema, companies and branches, users, roles, permissions, audit, command bus, signed-in branded shell | Staff sign in to the branded shell and switch between the three Algonova companies | 🔨 in review |
| 03 | Engine | Metadata (screens as data), workflow engine, numbering, collaboration, notifications, approvals inbox | One sample screen runs entirely from definitions, with approval and numbering; the 202 Triosuite workflows pass the parity test | — |
| 04 | Master data and Algonova operations | Parties, products and services, organisation, then the Tracker's CRM, agreements, renewals, jobs, commission and Conformity Advisory | The Tracker is retired with all data moved | — |
| 05 | Finance | Ledger and posting, invoicing (ZATCA Phase 2 deferred, ADR-0002), VAT, cash and banks, budgets, fixed assets | Algonova's books for one month run on the platform in parallel with Zoho Books | — |
| 06 | Supply chain | Purchasing, inventory, warehouses | A technology resale deal runs from quote to purchase, receipt, invoice and margin | — |
| 07 | People | HR, time off, payroll, GOSI, Mudad, end of service, self service | Algonova's payroll runs and posts from the platform | — |
| 08 | Service and insight | Projects, helpdesk, field service, contact centre, dashboards | Managed-IT tickets and the owner's weekly review run on the platform | — |
| 09 | Growth | Subscriptions and POS, marketing, website, the gym solution, Studio for clients, AI assistant | Per solution | — |

The full list of 169 modules, with their phase, is in `docs/module-catalogue.csv`. Modules marked "On demand" are built when a client needs them. The catalogue's phase numbers count from *1 Foundation* and run one behind this table (catalogue *3 Algonova operations* is phase 04 here).

The catalogue's **Shows as** column says how each module appears to people (ADR-0008, corrected by ADR-0009):

| Shows as | Meaning |
| --- | --- |
| page | A page in the menu named by its Group column (for example CRM, General ledger, Quotations, Stock counts) |
| feature | No screen of its own; it works inside other screens (for example Numbering series, Dimensions) |
| header | Lives in the top bar of every page (for example the company switcher, search, notifications) |
| record | A tab, panel or badge on records (for example Attachments and comments, Audit trail, Digital employee ID) |
| channel | Another way in: the portal, the mobile app, the API, the website, messaging |
| country label | A country pack switched on per company (Saudi Arabia, Jordan, Oman) |
| solution label | An industry solution that a client solution is labelled with (for example Conformity Advisory, Gym) |

## Log

- **2026-12-09** — Phase 02 built, in review: local Supabase with TOTP two-factor, the `core` and `audit` schemas, companies and branches, users, roles and permissions, the command bus (`@algonova/kernel`), the signed-in branded shell with the company switcher, and 26 database tests (guard, cross-company, audit) with a CI job. Report: `docs/progress/phase-02.md`.
- **2026-12-09** — Documentation session D5: the owner accepted every recommendation in the D4 operations specifications (ADR-0008; the five specifications now read "Decisions taken"), and the *Business lines* row scope is added to security. Owner change to organisation: departments are created by HR and drive cost centres (one cost centre per department, automatic, by default; changes carry over on the same date; finance confirms the finance side and can add, map or split cost centres; people's costs default to the department's cost centre with optional splits). The module catalogue gains the *Shows as* column, renames #92 to *Performance, goals and ratings*, and adds #168 *Digital employee ID* and #169 *Recognition and achievements*, with rules for ratings. Four specifications drafted for owner review in `docs/design/modules/`: company legal documents, company expenses (interim until payables), personal tasks, and the daily overview. With them every area of Algonova's current operations system has a specification. Each has its provenance note and harvest-matrix rows in `algonova-erp-research` and three owner decisions with recommendations written in. Next: the owner's decisions on D5, then the phase 05 finance specifications.
- **2026-12-09** — ADR-0009: the owner accepted every recommendation in the four D5 specifications. Private tasks have no bypass (stated in security §4.5); one `tasks.task` replaces `job_task`; the *Shows as* value *menu* is removed (the Group column is the menu), so 20 modules now read *page*.

- **2026-12-09** — Documentation session D4: the owner accepted every recommendation in the D3 master data specifications (ADR-0007; the five specifications now read "Decisions taken"). Tax codes gained real estate: the VAT exemption of real estate supplies and the real estate transaction tax (5%) as its own code, both dated configuration with a source, seeded inactive until the tax adviser confirms them. Five phase 04 operations specifications drafted for owner review in `docs/design/modules/`: CRM (leads, accounts, contacts, deals, activities, quotations), agreements and renewals (one agreement model with terms, client prices, 45-day reminders, renewal register), requests and jobs (review, jobs, dependencies, time, interim billing and receipts until phase 05, re-charged fees), commission (referrals, dated rates and deduction, lines on receipts, statements, clawbacks), and Conformity Advisory (tariff knowledge, product library, assessments, job sheets, certificates and renewals, regulation notices, published-data evidence) as an edition on the core. Each has its provenance note and harvest-matrix rows in `algonova-erp-research` and three owner decisions with recommendations written in. Next: the rest of the Tracker (company legal documents, company expenses, personal tasks and the daily overview), then the phase 05 finance specifications.

- **2026-12-08** — Documentation session D3: the owner accepted every recommendation in the D2 specifications, with one correction: file storage and background jobs run on the local Supabase stack (CLI on Docker) per ADR-0001 and move later to Algonova's own host, not to a hosted plan (ADR-0006; collaboration and integration corrected, the four D2 specifications now read "Decisions taken"). Five master data specifications for phase 04 drafted for owner review in `docs/design/modules/`: parties (customers, suppliers, contacts and employees as roles on one party), products and services (units, dated price lists), organisation (company details, branches, departments, cost centres, business lines, warehouses, projects as dimensions, calendars), currencies and rates (dated rates, pegs, conversion), and tax codes (dated rates, determination, calculation). Each has its provenance note and harvest-matrix rows in `algonova-erp-research` and three owner decisions with recommendations written in. Next: the phase 04 operations specifications (CRM, agreements and renewals, jobs, commission, Conformity Advisory).

- **2026-12-08** — Documentation session D2: the owner accepted every recommendation in the D1 specifications (ADR-0005; the six specifications now read "Decisions taken"). Four more core specifications drafted for owner review in `docs/design/core/`: collaboration (comments, mentions, attachments), notifications, reporting and KPIs, integration and data exchange. Each has its provenance note and harvest-matrix rows in `algonova-erp-research`, and lists three owner decisions with recommendations already written in. The core design is now complete; next is master data (phase 04).

- **2026-12-08** — Documentation session D1: six core specifications drafted for owner review in `docs/design/core/` (screen engine, data model conventions, security and roles, numbering, audit and change history, document flow), each with its provenance note and harvest-matrix rows in `algonova-erp-research`. Each lists the owner decisions needed, with recommendations already written in.

- **2026-12-08** — Two layers (ADR-0004): research material moved to the private repository `algonova-erp-research`. This repository holds Algonova ERP only; the clean documentation will be English and Arabic.

- **2026-12-08** — Decisions: local-first build on the owner's laptop (ADR-0001), ZATCA Phase 2 deferred (ADR-0002), repository is the source of truth (ADR-0003). Design book started: template, harvest matrix and the pilot workflow-engine specification (`docs/design/`). Next before building: specifications for phases 02–04.

- **2026-12-08** — Phase 01 done (PR #1 merged, CI green): pnpm + Turborepo workspace with CI, `@algonova/ui` (tokens, IBM Plex fonts, logo, 25 components, app shell, WCAG AA contrast test), `@algonova/i18n` (en/ar catalogues with parity test, SAR/JOD/OMR exact-decimal money, Gregorian and Hijri dates), and `/styleguide` in `apps/web`. Report: `docs/progress/phase-01.md`.
- **2026-12-08** — Phase 00 done. The repository holds the architecture, the business process document, the Triosuite reference map, the module catalogue, and the Triosuite reference: 33 module data models, procedure source and 202 workflows, with personal emails redacted.
