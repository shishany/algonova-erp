import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';
import { supabaseEnv } from '../env';

/** Supabase client for server components and actions: reads and refreshes the session cookies. */
export async function createSupabase() {
  const jar = await cookies();
  const env = supabaseEnv();
  return createServerClient(env.url, env.key, {
    cookies: {
      getAll: () => jar.getAll(),
      setAll(list) {
        try {
          for (const { name, value, options } of list) jar.set(name, value, options);
        } catch {
          // Called from a server component, which cannot set cookies; the middleware refreshes them.
        }
      },
    },
  });
}
