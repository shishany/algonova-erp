# Algonova ERP — Roadmap

Every phase follows the build sequence in `docs/architecture.md` §12. Each phase ends at a gate that is proven on real Algonova data. Existing systems (Tracker, Zoho Books) keep running until their replacement passes its gate.

**Status key:** ✅ done · 🔨 in progress · ⏳ next · — not started

| # | Phase | What it delivers | Gate | Status |
| --- | --- | --- | --- | --- |
| 00 | Repository and references | This repository, the documents, the Triosuite reference, rules for build sessions | Repository on GitHub | ✅ |
| 01 | Design System and monorepo | pnpm + Turborepo workspace, CI, `packages/ui` (Algonova tokens, components, brand assets, Arabic/English, RTL), a style-guide page in `apps/web` | The style guide shows every component in both languages and both directions; CI is green | ✅ |
| 02 | Kernel, identity and shell | Local Supabase (CLI on Docker) wiring, the `core` schema, companies and branches, users, roles, permissions, audit, command bus, signed-in branded shell | Staff sign in to the branded shell and switch between the three Algonova companies | ⏳ next |
| 03 | Engine | Metadata (screens as data), workflow engine, numbering, collaboration, notifications, approvals inbox | One sample screen runs entirely from definitions, with approval and numbering; the 202 Triosuite workflows pass the parity test | — |
| 04 | Master data and Algonova operations | Parties, products and services, organisation, then the Tracker's CRM, agreements, renewals, jobs, commission and Conformity Advisory | The Tracker is retired with all data moved | — |
| 05 | Finance | Ledger and posting, invoicing (ZATCA Phase 2 deferred, ADR-0002), VAT, cash and banks, budgets, fixed assets | Algonova's books for one month run on the platform in parallel with Zoho Books | — |
| 06 | Supply chain | Purchasing, inventory, warehouses | A technology resale deal runs from quote to purchase, receipt, invoice and margin | — |
| 07 | People | HR, time off, payroll, GOSI, Mudad, end of service, self service | Algonova's payroll runs and posts from the platform | — |
| 08 | Service and insight | Projects, helpdesk, field service, contact centre, dashboards | Managed-IT tickets and the owner's weekly review run on the platform | — |
| 09 | Growth | Subscriptions and POS, marketing, website, the gym solution, Studio for clients, AI assistant | Per solution | — |

The full list of 167 modules, with their phase, is in `docs/module-catalogue.csv`. Modules marked "On demand" are built when a client needs them.

## Log

- **2026-12-08** — Decisions: local-first build on the owner's laptop (ADR-0001), ZATCA Phase 2 deferred (ADR-0002), repository is the source of truth (ADR-0003). Design book started: template, harvest matrix and the pilot workflow-engine specification (`docs/design/`). Next before building: specifications for phases 02–04.

- **2026-12-08** — Phase 01 done (PR #1 merged, CI green): pnpm + Turborepo workspace with CI, `@algonova/ui` (tokens, IBM Plex fonts, logo, 25 components, app shell, WCAG AA contrast test), `@algonova/i18n` (en/ar catalogues with parity test, SAR/JOD/OMR exact-decimal money, Gregorian and Hijri dates), and `/styleguide` in `apps/web`. Report: `docs/progress/phase-01.md`.
- **2026-12-08** — Phase 00 done. The repository holds the architecture, the business process document, the Triosuite reference map, the module catalogue, and the Triosuite reference: 33 module data models, procedure source and 202 workflows, with personal emails redacted.
- **2026-12-08** — SAP S/4HANA Fiori review (read-only, structure only): `docs/sap-fiori-findings.md` and `docs/sap-comparison.csv`. Six modules added to the catalogue; workflow engine additions listed for phase 03.
- **2026-12-08** — Full SAP pass: all 3,352 assigned app entries (1,040 Fiori apps with 838 readable service definitions, 1,406 GUI transactions). `docs/sap-full-review.md`, `docs/sap-process-models.md`, `reference/sap/` (28 area files).

## Not yet in the repository

- The raw Triosuite configuration export (`trio_config.txt`, 43 MB): labels in 11 languages and the 417 numbering series. It stays on the owner's computer until phase 03, where only the labels and numbering series are extracted and loaded.
