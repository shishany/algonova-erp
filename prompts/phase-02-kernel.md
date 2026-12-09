# Phase 02 — Kernel, identity and shell

Read `CLAUDE.md`, then `docs/ROADMAP.md` and `docs/decisions/` (ADR-0001 local-first, ADR-0005 D1 decisions). Then read only:
- `docs/design/core/data-model-conventions.md` (all)
- `docs/design/core/security-and-roles.md` (all)
- `docs/design/core/audit-and-history.md` (all; build the phase 02 parts)
- `docs/design/modules/organisation.md` §3.1–3.2 and §4.1 (company and branch basics only)

Branch: `phase-02-kernel`. PR title: `Phase 02 — Kernel, identity and shell`.

## Goal

The platform has a real database and a door. Staff sign in with two-factor authentication to the branded shell and switch between the three Algonova companies (Saudi Arabia, Jordan, Oman). Every later module builds on the conventions, the command bus and the security functions delivered here.

## Build

1. **Local Supabase (ADR-0001).** Supabase CLI as a pinned dev dependency, `supabase/config.toml`, scripts `db:start`, `db:stop`, `db:reset`, `db:status`. Nothing hosted. TOTP two-factor on. Migrations run from a clean machine with `supabase db reset`.
2. **Conventions in SQL** (`data-model-conventions.md` §4–§12): `core.add_standard_columns()` adds the standard columns, the `(company_id, id)` key, the import key, the standard-columns and audit triggers, RLS and the company policies. `core.business_date()`, dated configuration (`core.config_value()`), no `DELETE` for application roles.
3. **Companies and branches** (`core.company`, `core.branch`, `core.currency`): the phase 02 company basics; three Algonova companies with SAR, JOD and OMR and one main branch each as local seed data.
4. **Identity** (`security-and-roles.md` §5): `app_user`, `membership`, `membership_role`, `membership_scope`, the global permission catalogue (declared in code, checked against the database), role templates and company roles. Security functions `core.my_company_ids()`, `core.current_company_id()`, `core.has_permission()`, `core.in_row_scope()` (Company, Branches and Own scopes). Data policies refuse staff sessions without two-factor. Five failed sign-ins lock the account for a dated-configuration period.
5. **Audit** (`audit` schema): `command_log`, `change`, `access_log`, monthly partitions, append-only. Change rows hold only the changed fields. Sign-in, failed sign-in, two-factor, lock, sign-out and export are written to the access log.
6. **Command bus** (`core/kernel`): `defineCommand` with a Zod schema and a permission; the bus validates, checks the permission, runs in one transaction as the signed-in user (RLS applies), stores the idempotency key with the result, logs the command and its result, and checks the `version` for concurrent edits. Direct writes that bypass the bus are refused by the policies.
7. **Shell** (`apps/web`): sign-in, two-factor enrolment and challenge, the signed-in branded shell from `packages/ui` with the company switcher listing the user's memberships, the current company kept per browser, a home page and a branches page (list, add, deactivate through commands). Every label in Arabic and English.
8. **Staff accounts:** an admin script (service-role key, server-side only) creates a staff user with memberships and the company administrator role in the three companies.
9. **Tests:** guard tests against the migrated database (§12 of the conventions), the cross-company RLS test through the database and through the API with real tokens, audit and command-bus tests. A CI job starts the local stack and runs them.

## Acceptance

- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass; `pnpm test:db` passes against `supabase db reset`.
- Security §10 checks 1, 2, 3 (Company, Branches, Own), 4 and 10; audit §10 phase 02 checks 1–5.
- Guard tests 1–7 of the conventions §12 pass (rule 7 is checked once posting tables exist).
- **Gate:** a staff user signs in with two-factor to the branded shell, in Arabic and English, and switches between the three Algonova companies; each company shows only its own branches.

## Out of scope

Screen engine, field rights, segregation-of-duties checks, support grants and API keys (phase 03 with the security screens); Party, Departments, Team and Assigned scopes (their entities arrive in phases 03–04); change requests and the daily seal (phase 03); the Fastify API (the kernel runs inside the web server until `apps/api` is built).
