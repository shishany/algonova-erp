# Algonova ERP — rules for every build session

Algonova ERP is the shared core platform for every Algonova solution. It has one core, one data model and one design system. Each business area is built once as a module, and each client solution is assembled from modules. Owner: Moneer Shishani (m.shishani@algo-nova.com). Write the company name as "Algonova".

Read this file fully at the start of every session. Then read `docs/ROADMAP.md` and the phase prompt you were given in `prompts/`. After that, read **only** the sections of the documents that the prompt lists.

## Source of truth

| What | Where |
| --- | --- |
| Platform structure, core services, workflow engine, conventions, harvest map | `docs/architecture.md` |
| Business processes per module and how modules relate | `docs/business-process.md` |
| Every module an ERP can have, with source, starting point and phase | `docs/module-catalogue.csv` |
| Research: reference material, comparisons, harvest matrix, provenance notes | the private repository `shishany/algonova-erp-research` (ADR-0004); ask the owner to attach it when a task needs it |
| Design book: specifications per module and core service, harvest matrix, template | `docs/design/` (start at `docs/design/README.md`) |
| Decisions (ADRs) | `docs/decisions/` |
| What is done and what is next | `docs/ROADMAP.md` |

The research repository is read-only material. Never import, run or ship anything from it, and never copy names, texts or code of studied systems into this repository. Use it as the requirement list and the data-model starting point. Grep it instead of reading whole files: `reference/triosuite/code/*.sql` files reach 6 MB each.

**Two layers (ADR-0004).** Specifications in `docs/design/` use Algonova's own terms only. Their source comparison goes into a provenance note in the research repository. The clean Algonova ERP documentation (English and Arabic) is produced from approved specifications when the structure is final.

Other Algonova repositories to harvest from (see the harvest map in `docs/architecture.md` §9):
- `shishany/AlgonovaTracker`: production rules, CRM, agreements, jobs, row-level security patterns.
- `shishany/executive-intelligence`: monorepo setup, `packages/ui`, `packages/i18n`, module registry, KPI engine, field service, contact centre.
- `nextcomply`, `gym-platform`, `AN.RSM`.

Copy proven code and adapt it to this structure. Do not reinvent what already exists in one of these repositories.

## Decisions already taken (do not reopen)

- **Name:** Algonova ERP; the module names are plain words in both languages.
- **Stack:** TypeScript monorepo with pnpm and Turborepo; Next.js for `web` and `portal`; Fastify for `api`; Expo for `mobile`; PostgreSQL through Supabase.
- **Hosting (ADR-0001):** local-first. Everything runs on the owner's laptop through the Supabase CLI on Docker (Postgres, auth, Studio). Nothing is deployed to any cloud. The final host will be Algonova's own (self-hosted Supabase or plain Postgres), decided later, so keep the code portable. No paid service without the owner's approval.
- **ZATCA Phase 2 (ADR-0002):** deferred. Build VAT and invoices so it can be added later, but no phase depends on it.
- **Two layers (ADR-0004):** research lives in `algonova-erp-research`; this repository holds only Algonova ERP. The clean documentation is in English and Arabic.
- **Source of truth (ADR-0003):** this repository. The design book (`docs/design/`) holds one specification per module and per core service; the Claude docs are frozen drafts.
- **Deployment:** one shared multi-company environment, separated by `company_id` with row-level security.
- **Order:** the Design System comes first, then the core, then back office (finance → supply chain → HR → service).
- **Workflow engine:** a dynamic, core service that people change within their authority (architecture §6). It must reach parity with Triosuite's 202 workflows (`reference/triosuite/workflows.json`).

## Non-negotiable rules

1. Never push to `main`. Use one branch and one pull request per phase or task, and wait for CI to be green.
2. **Database:** one schema per module. Migrations are forward-only and wrapped in `begin; … commit;`. Every table has RLS on, with policies on `company_id`, and a test proving that another company's rows are invisible.
3. Every table has `id uuid`, `company_id`, `created_at/by`, `updated_at/by`, `active`, `source`, `external_id` and `version`. Records are deactivated, never deleted. Posted documents are reversed, never edited.
4. Every write is a command: validated with Zod, permission-checked, idempotent and audited. Modules never write to another module's tables. They call its commands and listen to its events.
5. Money and quantities are exact decimals, never floats. Each amount keeps its currency (SAR, JOD, OMR). No total crosses currencies without a dated rate.
6. Business dates are in Riyadh time. Rates, thresholds and government codes (VAT, GOSI, ZATCA) are dated configuration with a source, never constants in code.
7. **Bilingual:** no hard-coded text. Every label exists in Arabic and English. Use logical CSS (start and end, never left and right). Test every screen in both directions.
8. **Algonova branding:** use only the tokens and components from `packages/ui`. No raw hex colours in screens.
9. **Secrets:** never commit them. Update `.env.example` for each new variable. The service-role key is for server-side admin scripts only.
10. You never run migrations against the hosted database. Give the owner the file to apply and a read-only check query that returns true or false.

## Brand basics (until `packages/ui` exists)

| Token | Value |
| --- | --- |
| Ocean (primary) | `#0A72AD` |
| Navy | `#0C3A5C` |
| Sky (logo mark) | `#1EA7E8` |
| Gold (accent) | `#D4A64C` |
| Charcoal (text) | `#404041` |

Logo files to harvest are in `nextcomply/public/brand/`: `algonova-logo.png`, `algonova-logo-white.png` and `algonova-mark.png`.

## Workflow per session

1. Work on the branch you are given; otherwise create `phase-NN-short-name` from `main`.
2. Write a plan of 15 lines or fewer as the first section of `docs/progress/phase-NN.md`.
3. Build in small commits (`feat(core): …`, `feat(ui): …`, `test(db): …`).
4. Before opening the PR, run `pnpm format:check && pnpm typecheck && pnpm lint && pnpm test && pnpm build` (the same order `ci.yml` runs them in). All five must pass; `pnpm format` fixes formatting automatically if `format:check` fails.
5. Open the PR titled `Phase NN — <name>` with the phase report as its body. Update `docs/ROADMAP.md`.
6. **Economy:** do not wait for or poll CI; the owner checks it. Keep your final chat message to 10 lines or fewer: the PR link, any decisions needed (each with your recommendation, already implemented), and this block:

```
NEXT STEP — open a NEW session   (or: — stay in THIS session)
Paste: <the exact message to paste>
Why: <one line>
```

7. If you run short of room, stop at a clean point. Commit, and write a "Handover" section in the report.
8. Write to the owner in plain language: what changed, what he must do, and what to test.
