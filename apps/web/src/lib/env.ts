/**
 * Local-dev-only escape hatch: when `ALGONOVA_DEV_SKIP_MFA=true` in `apps/web/.env.local`, staff skip two-factor
 * entirely (no redirect to `/two-factor`, no code to enter). Off by default. Never set this outside a laptop's own
 * `.env.local` — it must never reach a committed file or a deployed environment (there is none yet, ADR-0001).
 * Remove the line from `.env.local` to turn two-factor back on.
 */
export function devSkipsMfa(): boolean {
  return process.env.ALGONOVA_DEV_SKIP_MFA === 'true';
}

/** Public Supabase settings (the local stack in phase 02). Literal `process.env.NEXT_PUBLIC_*` reads are inlined by Next. */
export function supabaseEnv(): { url: string; key: string } {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
  if (!url || !key)
    throw new Error(
      'NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY are not set (run pnpm db:env)',
    );
  return { url, key };
}
