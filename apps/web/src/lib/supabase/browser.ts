import { createBrowserClient } from '@supabase/ssr';
import { supabaseEnv } from '../env';

export function createSupabaseBrowser() {
  const env = supabaseEnv();
  return createBrowserClient(env.url, env.key);
}
