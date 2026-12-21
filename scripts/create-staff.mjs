// Creates a staff user in the LOCAL Supabase with the company administrator role in the three Algonova companies.
// Server-side admin script: uses the secret (service-role) key, which must never reach the browser or the repository.
//   pnpm db:create-staff                     -- creates the fixed local dev account below (re-run after every db:reset)
//   pnpm db:create-staff -- --email you@algo-nova.com --password "A-long-Password-1" --name-en "Your Name" --name-ar "اسمك"
import { createClient } from '@supabase/supabase-js';
import { execSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import pg from 'pg';

// This script is run from the repo root (`pnpm db:create-staff`), not by Next.js, so it never gets
// `apps/web/.env.local` loaded automatically the way the web app does. Read just the one flag line this script
// needs out of that file directly, rather than requiring it to also be exported in the shell. Missing file or
// missing line both mean "not set" (off), matching the app's own default.
function devSkipsMfaFromEnvLocal() {
  try {
    const text = readFileSync('apps/web/.env.local', 'utf8');
    const line = text.split('\n').find((l) => l.trim().startsWith('ALGONOVA_DEV_SKIP_MFA='));
    return line?.split('=')[1]?.trim() === 'true';
  } catch {
    return false;
  }
}

// `supabase db reset` wipes auth.users along with everything else, so there is no account to keep across a reset.
// Rather than retype --email/--password every time, running this script with no flags creates the same fixed local
// account every time. It only ever reaches the local stack (checked below) — never commit real credentials here.
const DEFAULT_EMAIL = 'dev@algonova.local';
const DEFAULT_PASSWORD = 'Dev-Local-2026!';
const DEFAULT_NAME_EN = 'Local Developer';
const DEFAULT_NAME_AR = 'مطوّر محلي';

const args = Object.fromEntries(
  process.argv
    .slice(2)
    .filter((a) => a !== '--')
    .reduce((acc, a, i, all) => (a.startsWith('--') ? [...acc, [a.slice(2), all[i + 1]]] : acc), []),
);
const usingDefaults = !args.email && !args.password;
const email = args.email ?? DEFAULT_EMAIL;
const password = args.password ?? DEFAULT_PASSWORD;
if ((args.email && !args.password) || (!args.email && args.password)) {
  console.error(
    'Usage: pnpm db:create-staff                                       (fixed local dev account)\n' +
      '       pnpm db:create-staff -- --email <email> --password <12+ chars, upper, lower, digit> [--name-en ..] [--name-ar ..]',
  );
  process.exit(1);
}
if (usingDefaults) {
  args['name-en'] ??= DEFAULT_NAME_EN;
  args['name-ar'] ??= DEFAULT_NAME_AR;
  console.log(
    `No --email/--password given: using the fixed local dev account ${DEFAULT_EMAIL} / ${DEFAULT_PASSWORD}`,
  );
}
const out = execSync('pnpm exec supabase status -o json', { encoding: 'utf8' });
const s = JSON.parse(out.slice(out.indexOf('{'), out.lastIndexOf('}') + 1));
if (!/^(127\.0\.0\.1|localhost)/.test(new URL(s.API_URL).hostname))
  throw new Error('This script only runs against the local stack');

const supabase = createClient(s.API_URL, s.SECRET_KEY ?? s.SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});
const userMetadata = {
  display_name_en: args['name-en'] ?? email,
  display_name_ar: args['name-ar'] ?? args['name-en'] ?? email,
};
let { data, error } = await supabase.auth.admin.createUser({
  email,
  password,
  email_confirm: true,
  app_metadata: { kind: 'staff', source: 'script' },
  user_metadata: userMetadata,
});
// Re-running this without a `db:reset` in between (the account is still there) is a usage mistake worth supporting,
// not an error: update the existing account's password instead of failing.
if (error && /already.*registered|already.*exists/i.test(error.message ?? '')) {
  const {
    data: { users },
  } = await supabase.auth.admin.listUsers();
  const existing = users.find((u) => u.email?.toLowerCase() === email.toLowerCase());
  if (!existing) throw error;
  ({ data, error } = await supabase.auth.admin.updateUserById(existing.id, {
    password,
    user_metadata: userMetadata,
  }));
  if (!error) console.log(`${email} already existed; updated its password instead.`);
}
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

// Mirrors ALGONOVA_DEV_SKIP_MFA (apps/web/.env.local) at the database layer, where core.my_company_ids() enforces a
// real aal2 session for staff independently of the app (migration 20261220015000). A fresh `pnpm db:reset` always
// drops this row, reverting to enforced (off).
const skipMfa = process.env.ALGONOVA_DEV_SKIP_MFA === 'true' || devSkipsMfaFromEnvLocal();
await db.query(
  `insert into core.dev_flag (key, value) values ('skip_mfa', $1)
   on conflict (key) do update set value = excluded.value`,
  [skipMfa],
);
console.log(`Database-level two-factor requirement: ${skipMfa ? 'skipped (dev only)' : 'enforced'}`);

await db.end();
console.log(`Created ${email}. Two-factor is set up at the first sign-in.`);
