// Writes apps/web/.env.local from the running local Supabase stack (`pnpm db:start`). The file is git-ignored.
import { execSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';

const out = execSync('pnpm exec supabase status -o json', { encoding: 'utf8' });
const s = JSON.parse(out.slice(out.indexOf('{'), out.lastIndexOf('}') + 1));
const lines = [
  `DATABASE_URL=${s.DB_URL}`,
  `NEXT_PUBLIC_SUPABASE_URL=${s.API_URL}`,
  `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=${s.PUBLISHABLE_KEY ?? s.ANON_KEY}`,
  // Server-side admin scripts only (pnpm db:create-staff). Never imported by the web app.
  `SUPABASE_SECRET_KEY=${s.SECRET_KEY ?? s.SERVICE_ROLE_KEY}`,
];
writeFileSync('apps/web/.env.local', lines.join('\n') + '\n');
console.log('Wrote apps/web/.env.local');
