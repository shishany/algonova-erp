// Creates a staff user in the LOCAL Supabase with the company administrator role in the three Algonova companies.
// Server-side admin script: uses the secret (service-role) key, which must never reach the browser or the repository.
//   pnpm db:create-staff -- --email you@algo-nova.com --password "A-long-Password-1" --name-en "Your Name" --name-ar "اسمك"
import { createClient } from '@supabase/supabase-js';
import { execSync } from 'node:child_process';
import pg from 'pg';

const args = Object.fromEntries(
  process.argv
    .slice(2)
    .filter((a) => a !== '--')
    .reduce((acc, a, i, all) => (a.startsWith('--') ? [...acc, [a.slice(2), all[i + 1]]] : acc), []),
);
const email = args.email;
const password = args.password;
if (!email || !password) {
  console.error(
    'Usage: pnpm db:create-staff -- --email <email> --password <12+ chars, upper, lower, digit> [--name-en ..] [--name-ar ..]',
  );
  process.exit(1);
}
const out = execSync('pnpm exec supabase status -o json', { encoding: 'utf8' });
const s = JSON.parse(out.slice(out.indexOf('{'), out.lastIndexOf('}') + 1));
if (!/^(127\.0\.0\.1|localhost)/.test(new URL(s.API_URL).hostname))
  throw new Error('This script only runs against the local stack');

const supabase = createClient(s.API_URL, s.SECRET_KEY ?? s.SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});
const { data, error } = await supabase.auth.admin.createUser({
  email,
  password,
  email_confirm: true,
  app_metadata: { kind: 'staff', source: 'script' },
  user_metadata: {
    display_name_en: args['name-en'] ?? email,
    display_name_ar: args['name-ar'] ?? args['name-en'] ?? email,
  },
});
if (error) throw error;

const db = new pg.Client({ connectionString: s.DB_URL });
await db.connect();
const companies = await db.query('select id, code from core.company order by code');
for (const c of companies.rows) {
  await db.query('select core.admin_grant_membership($1, $2, $3, $4)', [
    data.user.id,
    c.id,
    ['company_administrator'],
    c.code === 'ALG-SA',
  ]);
  console.log(`Membership: ${c.code} (company administrator)`);
}
await db.end();
console.log(`Created ${email}. Two-factor is set up at the first sign-in.`);
