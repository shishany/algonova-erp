import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

export interface StackEnv {
  databaseUrl: string;
  apiUrl: string;
  publishableKey: string;
  secretKey: string;
}

let cached: StackEnv | undefined;

/** Connection details of the local Supabase stack: from the environment, else from `supabase status`. */
export function stackEnv(): StackEnv {
  if (cached) return cached;
  const e = process.env;
  if (e.DATABASE_URL && e.SUPABASE_URL && e.SUPABASE_PUBLISHABLE_KEY && e.SUPABASE_SECRET_KEY) {
    return (cached = {
      databaseUrl: e.DATABASE_URL,
      apiUrl: e.SUPABASE_URL,
      publishableKey: e.SUPABASE_PUBLISHABLE_KEY,
      secretKey: e.SUPABASE_SECRET_KEY,
    });
  }
  const root = fileURLToPath(new URL('../../../', import.meta.url));
  const out = execSync('pnpm exec supabase status -o json', { cwd: root, encoding: 'utf8' });
  const json = JSON.parse(out.slice(out.indexOf('{'), out.lastIndexOf('}') + 1)) as Record<string, string>;
  return (cached = {
    databaseUrl: json.DB_URL!,
    apiUrl: json.API_URL!,
    publishableKey: json.PUBLISHABLE_KEY ?? json.ANON_KEY!,
    secretKey: json.SECRET_KEY ?? json.SERVICE_ROLE_KEY!,
  });
}

/** The three seeded Algonova companies (supabase/seed.sql). */
export const COMPANY = {
  sa: '00000000-0000-4000-8000-0000000000a1',
  jo: '00000000-0000-4000-8000-0000000000a2',
  om: '00000000-0000-4000-8000-0000000000a3',
} as const;
