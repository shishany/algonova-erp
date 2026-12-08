# Algonova ERP — Design Book

This is where everything we collected becomes **our** design. Each module and each core service gets one specification. The specification combines what Triosuite, SAP S/4HANA, ERP4 and Algonova's own systems do, says what we chose, and records **what we improved on all of them**. Build sessions build from these specifications only.

## Layout

| Path | Holds |
| --- | --- |
| `README.md` | This guide and the status of every specification |
| `_template-module.md` | The template every specification follows |
| `harvest-matrix.csv` | One row per capability: what each source has, our decision, and the link to the specification |
| `core/<service>.md` | Core services: workflow engine, metadata engine, data model conventions, numbering, audit, document flow, ledger and posting |
| `modules/<module>.md` | Business modules, named as in `docs/module-catalogue.csv` |
| `../decisions/` | Decision records (ADRs) that cut across modules |
| `glossary.csv` (planned) | Bilingual terms, seeded from Triosuite's 19,977 labels after review |

## Sources and where to look

| Source | What it gives | Where |
| --- | --- | --- |
| **Triosuite** | Engine design (screens, fields, rules and workflows as data), 33 modules' data models, posting procedures, 202 real workflows, Arabic and English labels | `docs/triosuite-reference-map.md`, `reference/triosuite/` |
| **SAP S/4HANA** | Process breadth and depth: 2,960 apps and the data models of 1,040 of them, flexible workflow, screen patterns | `docs/sap-full-review.md`, `docs/sap-process-models.md`, `reference/sap/` |
| **ERP4** | Modern engineering: command bus, immutable ledger, metadata changesets with dry run and approval, agent safety, segregation of duties | `ext/ERP4` (clone; patterns only) |
| **AlgonovaTracker** | Production-proven rules: never delete, fill-once fields, change requests, RLS, CRM, agreements, renewals, jobs, commissions | `shishany/AlgonovaTracker` |
| **Executive Intelligence** | Monorepo, module registry, KPI engine, dashboards, field service, contact centre | `shishany/executive-intelligence` |
| **NextComply, gym-platform, AN.RSM** | Compliance (evidence chain, consent, PDPL), memberships and devices, regulated-asset tracking | their repositories |

## How a specification is written

1. Copy `_template-module.md`.
2. Fill in **"Where each part came from"** first. Grep each source for the module and list what it has, including gaps.
3. Decide each line: **Adopt** (as is), **Adapt** (fit to our structure), **Improve** (ours is better than every source, and say how), **New** (no source has it), or **Leave** (out of scope, and why).
4. Write the process, data model, rules, approvals and screens from those decisions, in our own names and in both languages. Never copy SAP names or texts.
5. Add or update the module's rows in `harvest-matrix.csv`.
6. The owner reviews the specification before any phase builds it.

## Status

| Specification | Phase | Status |
| --- | --- | --- |
| `core/workflow-engine.md` | 03 | Reviewed; owner decisions taken (pilot) |
| Metadata engine, data model conventions, numbering, audit, document flow | 02–03 | To write |
| Parties, products, organisation (master data) | 04 | To write |
| CRM, agreements and renewals, jobs, commissions, Conformity Advisory | 04 | To write |
| Ledger and posting, invoicing, VAT, cash and banks, budgets, fixed assets | 05 | To write |
| Remaining modules | 06+ | In roadmap order |
