# Phase 03 — Engine

## Plan

1. Prompt `prompts/phase-03-engine.md`; apply ADR-0010's deferred edits to `screen-engine.md` and `notifications.md`.
2. Migrations: `meta`, `numbering`, `workflow`, `collab`, `notify` schemas, field rights, the sample module, permissions and roles.
3. `@algonova/expression`: the expression language (exact decimals, Riyadh business days) and JSON conditions.
4. `@algonova/metadata`: screens as data: system layer in code, company layer as change sets, resolver, generated Zod schema.
5. `@algonova/numbering`: gapless, standard and external series; gap detection and explanation; forward-only adjustment.
6. `@algonova/workflow`: one interpreter for the real run, simulation and the parity test; every §4.2 action as a command; SLA; governance.
7. `@algonova/collaboration` and `@algonova/notify`: comments, notes, rules, preferences, quiet hours, retries, digest, one-tap.
8. `@algonova/sample-purchasing`: the sample screen (list, board, object), its numbering and three pre-delivered workflows.
9. Parity test against the 202 legacy workflows; database tests; `apps/web` approvals inbox, bell and sample screens (en/ar).
10. Gates, report, PR.

## Report

**Status:** built; `typecheck`, `lint`, `test` (123 fast tests, parity included) and `build` pass; `test:db` passes (51 tests). The new screens compile and build but were **not walked through in a browser** in this session (see "What you must test").

### What was built

- **Database** (`supabase/migrations/20261209110000…110800`): five new schemas, all tables with the standard columns, row-level security on `company_id` and the audit trigger; the guard tests now scan every schema, not only `core` and `audit`. Numbers are drawn only through `numbering.issue()` (security definer, counter row locked). `workflow.role_holders()` and `workflow.team_members_of()` let a command find approvers without the requester needing to read memberships.
- **Expression language** (`core/expression`): parser, exact decimals (no floats), empty-value-false rule, Riyadh business-day calendar (Friday and Saturday off), JSON condition builder. A condition in a currency without a dated rate takes the stricter path.
- **Screens as data** (`core/metadata`): entity and screen definitions in code (system layer); a company changes them only through a change set (author cannot approve own change; approval is bound to a hash of the change, so an edit needs a new approval); immutable layer versions; rollback by republishing (a custom field is archived, its data stays); saved views; field rights (hidden fields are absent from what the server sends); a Zod schema generated from the resolved definition, including company custom fields; server rules run in the command whatever the client did.
- **Numbering** (`core/numbering`): series, dated series versions, yearly/monthly/Hijri reset, date control on gapless series, gap detection with a mandatory reason, forward-only counter adjustment, external-number format and uniqueness.
- **Workflow engine** (`core/workflow`): a pure interpreter shared by the real run, the simulation and the parity test; instances pinned to the version hash they started with; tasks, parallel groups, ad-hoc approvers, SLA in business days; approve, reject, return, pass, request and provide information, claim, release, snooze, swap, recall, revoke, reverse; self-approval and AI-agent approval blocked; workflow changes go through the `workflow.change` approval.
- **Collaboration and notifications** (`core/collaboration`, `core/notify`): comments (one level of replies), private and shared notes, attachments by category, followers; rules, templates (hidden fields show "—"), preferences (mandatory categories cannot be switched off), quiet hours (Riyadh), dedup, retry after 1, 5, 30 and 240 minutes then failed, daily digest (with an injected Group section), single-use one-tap links with an amount limit.
- **Sample module** (`modules/sample-purchasing`): Purchase request — list, board, object and overview defined as data; numbered `PR-yyyy-nnnnn`; three pre-delivered workflows (large, high priority, fallback).
- **Web** (`apps/web`): Approvals inbox (my tasks, preview drawer, approve, reject with reason, bulk approve), the bell in the top bar, Purchase requests (table, board, create form drawn from the resolved definition). Labels in `en.json` and `ar.json`; logical CSS; tokens only.
- **Scripts:** `pnpm db:engine` provisions the three seeded companies (pre-delivered workflows, notification defaults, series).

### Acceptance

| Check | Result |
| --- | --- |
| Gate: the 202 Triosuite workflows pass the parity test | `core/workflow/src/parity.test.ts`: 202 of 202 imported, structurally valid, path-equal to the legacy graph under 371 sampled runs. The report (counts and legacy ids only, no legacy names) is `docs/progress/phase-03-parity-report.md`. The test needs the research repository and **skips itself in CI**. |
| Gate: one sample screen from definitions, with approval and numbering | `modules/sample-purchasing/src/engine.db.test.ts` |
| 1,000 parallel number draws: distinct, gapless, ordered | passes |
| A failing command leaves no gap | passes |
| Yearly reset, date control, gap detection and explanation, counter cannot move back, company isolation | pass |
| Approvals: fallback and two-step paths, reject with reason, return, request information, pass, recall, self-approval blocked, no permission blocked, pinned version, locked document | pass |
| Workflow change: author cannot approve own change; unapproved change cannot publish | passes |
| Custom field only through an approved change set; server enforces it; rollback keeps the data; hidden sensitive field absent | passes |
| Collaboration: right to open, one-level replies, private notes | pass |
| Notifications: message and bell, no duplicate on a second run, retry schedule then failed then manual retry, mandatory category, one-tap single use and amount limit; templates and quiet hours (fast tests) | pass |

### Bugs found by the tests and fixed

- Approval hashes were computed over JSON whose key order the database changes (jsonb), so an approved change could never be published. Hashes now use sorted-key JSON (`canonicalJson` in the kernel).
- A requester without membership rights got no approvers for a role. Fixed with the two security-definer lookups.
- A parameter used twice with different types in the custom-field insert; the sample table lacked its sensitive column.

### Decisions I took (tell me if you disagree)

1. **Rates:** dated exchange rates do not exist yet, so a threshold in another currency takes the stricter path. The sample's "large" workflow therefore names SAR only.
2. **No approver found** (`managerOf`, unmapped recipients): the task goes to the group `workflow_admins` and an alert is emitted.
3. **Email:** only a local SMTP adapter (Mailpit, which `db:start` excludes). Push, SMS and WhatsApp are interfaces only; no provider is approved.
4. **One-tap limit** comes from the config key `notify.one_tap_max_amount`, which has no default: without it the person must open the app.
5. **Lint:** the engine packages switch off the non-null assertion rule; they index rows they have just checked.

### What is not built (honest list)

- Workflow *wait* and *sub-workflow* step types exist in the types but are not executed (no resume); upgrading a running instance to a new version is not built.
- Hijri numbering relies on a caller-supplied Hijri year.
- 201 of the 202 legacy workflows need manual mapping of queries, procedures or user references (see the parity report); the importer flags them, it does not guess.
- The digest's Group section is injected (`hasGroupAccess`) because the group permission arrives in phase 05.
- No admin screens for workflows, change sets, numbering gaps or notification rules; they are commands and tests only. The approvals inbox shows tasks addressed to a person, not group tasks.
- The overview screen definition exists but has no page.
- `prettier --check` reports many files (it did before this phase); not part of the gates.

### What you must do and test

1. `pnpm db:reset`, then `pnpm db:engine`, then `pnpm db:create-staff …` if you have no staff user.
2. Hosted database: nothing is applied there; I never run migrations against it.
3. Sign in, open **Purchase requests**: create a request (the form comes from the definition), submit it, and check it is numbered. Switch to the board. Switch to Arabic and check direction.
4. For approvals you need a second person with the role *purchasing manager* (`pnpm db:create-staff` makes administrators; add the role in the database or ask me for a script). Their **Approvals** page and bell should show the task; approve and reject.
5. Attach the research repository when running `pnpm test` to regenerate the parity report; CI skips it.

## Handover

Nothing is half-done. Next: phase 04 (see `docs/ROADMAP.md`); the admin screens for the engine are the natural first follow-up.
