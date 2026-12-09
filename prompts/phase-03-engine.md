# Phase 03 — Engine (screens as data, workflow, numbering, collaboration, notifications, approvals inbox)

Read `CLAUDE.md`, then `docs/ROADMAP.md`, `docs/decisions/` (ADR-0001, 0005, 0006, 0009, 0010) and `docs/design/README.md`. Then read only:
- `docs/design/core/screen-engine.md`, `workflow-engine.md`, `numbering.md`, `collaboration.md`, `notifications.md` (all)
- `docs/design/core/data-model-conventions.md`, `security-and-roles.md`, `audit-and-history.md` (the rules they set)

Branch: `phase-03-engine` (from `main`; phase 02 is merged). PR title: `Phase 03 — Engine`.

## Goal

Modules stop hand-coding screens, approvals, numbers and messages. A module **declares** an entity, a scenario, a series and a notification rule; the engine renders the screen, routes the approval, issues the number and tells the people involved. One sample module, *Purchase request*, proves it end to end.

## Start with (ADR-0010 deferred edits)

Apply the Group-context and design-language edits to `screen-engine.md` (§3.1, §5.5, §10) and `notifications.md` (digest Group section). Done in the first commit of the branch.

## Build

1. **Expression language** (`core/expression`): parser, type check against an entity, exact-decimal evaluator (same code in browser and server), no SQL; the JSON **condition builder** (any-of all-of groups) shared by workflow, notifications and numbering selection.
2. **Screen engine** (`core/metadata`, `meta` schema): `defineEntity` / `defineScreen` / `definePage`; field types; Zod schema generated from the resolved definition (custom fields included); system sync into `meta`; resolver (system → company change set → user view → permissions, cached by company, version, profile, language, scope); change-set validation (§6: add and narrow, never remove or loosen; both languages); commands to draft, validate, submit, publish and roll back a change set; saved views; field rights remove fields from the definition and the data.
3. **Numbering** (`numbering` schema + `core/numbering`): series, versions, counters locked on issue, number log (append-only), gapless / standard / external kinds, reset by document date in Riyadh time, date control, gap detection with reasons, forward-only adjustment, the never-reset invoice counter.
4. **Workflow engine** (`workflow` schema + `core/workflow`): scenarios declared in code, definitions and immutable versions pinned by hash, instances, step runs, tasks, action log, substitutions, SLA policies, guard rails; interpreter for approval, condition, action, notification, wait, parallel group and sub-workflow steps; every action of §4.2 as a command; self-approval and AI-agent approval blocked; stricter path for missing rates; simulation. **Legacy import and parity test** over the 202 Triosuite workflows.
5. **Collaboration** (`collab` schema): comments with one level of replies, mentions, notes with reminders, attachment records (files in local Supabase storage later; the record, category, version and checklist now), followers and unread markers, reading requires the right to open the record.
6. **Notifications** (`notify` schema + `core/notify`): categories, rules (event, schedule, date offset), templates in both languages, recipient resolvers with the right-to-open check, preferences, quiet hours, deduplication, message queue and in-app bell, retries with back-off, delivery monitor data, digest including the Group section, signed single-use one-tap links. Email goes to the local mail catcher adapter; no real provider (decision 1).
7. **Approvals inbox and sample screens** (`apps/web`): inbox (my tasks, bulk approve, preview), approval panel on the object page, the bell, and *Purchase request* as list, object page and board — all rendered from definitions, in Arabic and English.
8. **Tests:** SQL checks against the migrated database (RLS for every new table, numbering concurrency and gaps, workflow actions, notification rules); unit tests for the expression language, resolver, change-set validation and the interpreter; the parity test.

## Acceptance

- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass; `pnpm test:db` passes after `pnpm db:reset`.
- Each specification's phase 03 acceptance list (screen engine §10, workflow §10, numbering §10, collaboration §10, notifications §10) is covered by a test or listed in the report as not built, with the reason.
- **Gate:** the *Purchase request* sample runs entirely from definitions (list, object, board, a rule, a field action, a button, a number from a series, an approval through the workflow engine and an inbox task), and the **202 Triosuite workflows pass the parity test**: each imports to a valid definition (or is listed with the reason it needs a manual recipient or condition mapping), and each runs along the same step path as the legacy graph for generated condition outcomes.

## Out of scope

Real email, SMS and WhatsApp providers; map and pivot views; the visual workflow designer canvas and screen designer UI (form views come later; definitions and commands now); `packages/ui` card and button changes of ADR-0010 (phase 05); Party, Departments and Team scopes beyond what the sample needs; email into a record; reporting and KPI service.
