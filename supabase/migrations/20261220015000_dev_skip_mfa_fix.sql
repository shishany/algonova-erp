begin;

-- The previous migration (20261220013000) used `alter database postgres set app.dev_skip_mfa`, which needs a real
-- Postgres superuser — the local Supabase stack's "postgres" role isn't one, so that call fails with "permission
-- denied to set parameter". Replaced with a one-row table instead: ordinary insert/select privilege is enough, no
-- superuser needed, and core.my_company_ids() is security definer, so it can read the row regardless of who calls
-- it (the app's own pool, or PostgREST on the person's behalf).
--
-- Local dev only, off by default, never touched by any migration itself (ADR-0001: nothing is deployed, this
-- database never leaves the owner's laptop). `pnpm db:create-staff` writes the row to match ALGONOVA_DEV_SKIP_MFA
-- every time it runs; a fresh `pnpm db:reset` always drops it, reverting to enforced (off).
create table if not exists core.dev_flag (
  key text primary key,
  value boolean not null
);
comment on table core.dev_flag is 'system: local dev only, never deployed (ADR-0001); exempt from the standard company-table columns.';
alter table core.dev_flag enable row level security;
revoke all on table core.dev_flag from public, anon, authenticated;

create or replace function core.my_company_ids()
returns uuid[] language sql stable security definer set search_path = '' as $$
  select coalesce(array_agg(m.company_id), '{}'::uuid[])
  from core.membership m
  join core.app_user u on u.id = m.user_id
  join core.company c on c.id = m.company_id
  where m.user_id = auth.uid()
    and m.active and m.status = 'active'
    and (m.valid_from is null or m.valid_from <= core.business_date())
    and (m.valid_to is null or m.valid_to >= core.business_date())
    and u.active and u.status = 'active'
    and (u.valid_from is null or u.valid_from <= core.business_date())
    and (u.valid_to is null or u.valid_to >= core.business_date())
    and c.active and c.status = 'active'
    and (
      u.kind <> 'staff'
      or coalesce(auth.jwt() ->> 'aal', '') = 'aal2'
      or coalesce((select value from core.dev_flag where key = 'skip_mfa'), false)
    )
$$;

commit;
