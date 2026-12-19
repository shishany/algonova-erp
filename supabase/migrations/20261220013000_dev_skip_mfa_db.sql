begin;

-- Local dev only, off by default (ADR-0001: nothing is deployed, this database never leaves the owner's laptop).
-- Mirrors ALGONOVA_DEV_SKIP_MFA at the app layer (apps/web/src/lib/env.ts): the app's own two-factor screens were
-- already skippable there, but core.my_company_ids() enforces a real aal2 session for staff independently, at the
-- database layer, regardless of what the app shows. That check stays the default; this only adds a second, equally
-- explicit way to lift it for a solo local database, never set by any migration or committed file.
--
-- To turn it on, run on your own local database only (never against a hosted one):
--   alter database postgres set app.dev_skip_mfa = 'true';
-- To turn it back off:
--   alter database postgres set app.dev_skip_mfa = 'false';
-- `pnpm db:create-staff` does this automatically, matching whatever ALGONOVA_DEV_SKIP_MFA is set to when it runs.
-- A fresh `pnpm db:reset` recreates the database, so this always reverts to off until set again.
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
      or coalesce(current_setting('app.dev_skip_mfa', true), 'false') = 'true'
    )
$$;

commit;
