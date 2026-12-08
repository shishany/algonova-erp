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

## Handover (session stopped at usage limit, 2026-12-09)

**Done:** prompt `prompts/phase-02-kernel.md`; plan above; Supabase CLI 3.5.0 pinned (root dev dependency; `supabase/config.jsonc`: `core` exposed, sign-up off, 12-char passwords, TOTP on, password and MFA verification hooks pointing at `core.hook_*`, edge runtime and analytics off); migrations `20261209100000_core_foundation.sql` (schemas, grants, currency, company, standard-columns trigger, `core.add_standard_columns`) and `20261209100100_audit_trail.sql` (command log, change, access log with monthly partitions, idempotency, append-only trigger, change capture). **Neither migration has been run yet.**

**Next (migration `20261209100200_core_identity.sql`, then the rest of the plan):**
- Tables: `app_user` (global, created by a trigger on `auth.users`), `sign_in_state` (system), `permission`, `role_template`, `role_template_permission` (global), `role`, `role_permission`, `membership`, `membership_role`, `membership_scope`, `branch`, `config_default` (global), `config_entry` (company, gist no-overlap), `event_outbox` (system).
- Functions the first two migrations already call: `core.current_company_id()` (from the `x-company-id` request header, else the default membership), `core.my_company_ids()` (live memberships; staff need `aal2`), `core.has_permission()`, `core.scope_for()` returning a `core.row_scope` type, `core.scope_allows()`, `core.in_row_scope()`, `core.in_command()` (running command_log row for `audit.command_id`), `audit.begin_command/finish_command`, `audit.claim_idempotency/complete_idempotency` (allow the one-time `response` update in `tg_append_only`), `core.log_access`, `core.config_value`, `core.emit_event`, `core.copy_role_template`, `core.admin_grant_membership`, the two hooks (grant execute to `supabase_auth_admin`).
- Read policies for the audit tables (permission `audit.log.view`); company policy (`id = any(my_company_ids())`); own-membership read policy.
- Then: `supabase/seed.sql` (three companies SAR/JOD/OMR, main branches, roles from templates), `@algonova/kernel` command bus on `pg`, `@algonova/identity`, `@algonova/testing` (guard + cross-company tests, TOTP helper, `pnpm test:db`), web sign-in/2FA/shell/branches, create-staff script, `.env.example`, CI db job.
- Decision to record: migrations live in the CLI's single `supabase/migrations/` folder with the module key in the file name (the CLI needs one folder), instead of one folder per module under `db/`.
