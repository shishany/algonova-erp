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
