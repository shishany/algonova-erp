# Phase 02 — Kernel, identity and shell

## Plan

1. Local Supabase (CLI pinned as a dev dependency) with TOTP two-factor and the sign-in hooks; scripts `db:*`.
2. Migration 1 (`core`): currencies, companies, branches, standard-columns helper, dated configuration, business date.
3. Migration 2 (`core` identity): users, memberships, roles, templates, permission catalogue, scopes, security functions, lockout.
4. Migration 3 (`audit`): command log, change, access log (monthly partitions, append-only), audit trigger, sign-in hooks.
5. Seed: three Algonova companies (SAR, JOD, OMR), main branches, company roles from templates.
6. `@algonova/kernel`: command bus (Zod, permission, idempotency, audit, version check) on `pg` as the signed-in user.
7. `@algonova/identity`: permission catalogue in code, branch and membership commands.
8. `@algonova/testing`: database helpers, TOTP, guard tests, cross-company tests (database and API).
9. `apps/web`: sign-in, two-factor, signed-in shell, company switcher, home and branches pages (en/ar).
10. Admin script to create staff users; `.env.example`; CI job for the database tests.
11. Run typecheck, lint, test, test:db, build; screenshots; report; PR.

## Report

**Status:** built and checked on the local stack. The gate was walked through in a browser: sign-in, two-factor enrolment, the branded shell in English and Arabic (right-to-left), the company switcher across Algonova Jordan, Oman and Saudi Arabia (each company shows only its own branches), and a branch added through a command.

### What was built

- **Local Supabase (ADR-0001):** CLI pinned as a dev dependency; `pnpm db:start | db:stop | db:reset | db:status | db:env`. Sign-up is off, passwords need 12 characters, TOTP two-factor is on, and two sign-in hooks write the access log and count failures.
- **Migrations** (`supabase/migrations/`): `core_foundation` (schemas, currencies, company, standard columns, `core.add_standard_columns`), `audit_trail` (command log, change, access log, idempotency; monthly partitions; append-only), `core_identity` (users, memberships, roles, role templates, permission catalogue, scopes, branches, dated configuration, security functions, command plumbing, hooks). `supabase/seed.sql` seeds the three companies (SAR, JOD, OMR), a main branch each and their roles.
- **`@algonova/kernel`** (`core/kernel`): `defineCommand` and `executeCommand`. One transaction as the signed-in user (role `authenticated`, token claims set, so row-level security applies); Zod validation; permission check; idempotency key stored with the result; command log; version check for concurrent edits; a rejected command is logged with its reason after the rollback.
- **`@algonova/identity`** (`core/identity`): the permission catalogue in code, company and profile queries, and the branch commands (create, edit, deactivate or reactivate).
- **`@algonova/testing`** (`packages/testing`): database helpers, a TOTP generator for real two-factor sign-in, and `pnpm test:db` (26 tests).
- **`apps/web`:** sign-in, two-factor (enrol and challenge), the signed-in shell from `packages/ui` with the company switcher, home page, branches page (list, add, deactivate), all in Arabic and English. The Fastify API does not exist yet; the kernel runs inside the web server.
- **Staff accounts:** `pnpm db:create-staff -- --email … --password … --name-en … --name-ar …` creates a user with the company administrator role in the three companies (local stack only; uses the secret key, server-side).
- **CI:** a second job starts the local stack and runs `pnpm test:db`.

### Acceptance

| Check | Result |
| --- | --- |
| Security §10 check 1 (company A cannot read or write company B, through the database and through the API with real tokens) | `rls.db.test.ts` |
| Check 2 (two memberships: each company only while current; writes go to the current company) | `rls.db.test.ts`, database and API |
| Check 3 (Company, Branches, Own scopes) | `rls.db.test.ts` |
| Check 4 (staff session without two-factor refused) | `rls.db.test.ts`, database and a real password-only token |
| Check 10 (five failed sign-ins lock and are logged) | `commands.db.test.ts` |
| Audit §10 checks 1–5 | `commands.db.test.ts` |
| Guard tests 1–6 (rule 7 waits for posting tables) | `guard.db.test.ts` |
| `pnpm typecheck`, `lint`, `test` (88), `build`, `format:check` | pass |
| `pnpm test:db` after `pnpm db:reset` (run twice) | 26 of 26 pass |

### Decisions and notes

1. **Migrations folder (accepted):** the Supabase CLI reads one folder, so migrations live in `supabase/migrations/` with the module key in the file name (`YYYYMMDDHHMMSS_<module>_<change>.sql`), not in one folder per module under `db/`. `data-model-conventions.md` §12 still says the second; it should be corrected when the design book is next edited (not done here to keep this branch clear of the documentation sessions).
2. **Permission catalogue:** phase 02 holds the list in the migration and in code (`@algonova/identity`); a test fails if they differ. A sync command arrives with the screen engine in phase 03.
3. **Unlock by an administrator** (security §4.1 step 5) is not built: the account unlocks itself after the lockout period (15 minutes, dated configuration `sign_in.lockout_minutes`). The screen and command come with the security screens in phase 03.
4. **`apps/web/.env.local`** is written by `pnpm db:env` and is git-ignored. The `/styleguide` page stays open without sign-in as a design preview.
5. Row-level scopes Own and Branches use the table's `created_by` and a per-table branch column; the branch table uses its own id.

### What the owner must do

1. `pnpm db:start`, then `pnpm db:reset`, then `pnpm db:env`.
2. Create the account: `pnpm db:create-staff -- --email you@algo-nova.com --password "<12+ characters with upper, lower and a digit>" --name-en "Your Name" --name-ar "اسمك"`.
3. `pnpm dev`, open http://localhost:3000, sign in, scan the code with an authenticator app, enter the 6-digit code.

### What to test

Sign in in both languages, switch companies from the top bar, add and deactivate a branch, and sign out. After five wrong passwords the account refuses sign-in for 15 minutes.
