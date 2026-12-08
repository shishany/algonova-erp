# 0001 — Local-first build, own host later

- **Status:** decided, 8 Dec 2026, by the owner. Supersedes the "Supabase free plan" hosting decision.
- **Context:** The free cloud plan is limited: 500 MB, it pauses after a week without activity, and it has no backups. The owner plans to run Algonova's own hosting and wants to build without cloud dependencies.
- **Decision:**
  - Build and run everything on the owner's laptop. The Supabase CLI on Docker gives Postgres, auth, storage and Studio locally.
  - Code lives on GitHub.
  - Nothing is deployed to any cloud until the owner decides where.
- **Consequences:**
  - Migrations and seed data must run with `supabase start` / `supabase db reset` from a clean machine.
  - No feature may rely on a cloud-only Supabase service.
  - Configuration goes through environment variables so the same build runs on self-hosted Supabase or plain Postgres later.
  - Backups are the owner's responsibility while local (a nightly `pg_dump` script will be provided in phase 02).
- **Alternatives considered:** Supabase free plan (limits above); Supabase Pro at about $25 a month (not needed yet); plain local Postgres without Supabase (loses the auth and Studio parity with the future host).
