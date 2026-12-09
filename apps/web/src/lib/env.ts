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
