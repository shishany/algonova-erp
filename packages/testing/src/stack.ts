import type { Actor } from '@algonova/kernel';
import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { randomUUID } from 'node:crypto';
import pg from 'pg';
import { stackEnv } from './env';
import { totp } from './totp';

// The kernel reads DATABASE_URL; database tests point it at the local stack.
process.env.DATABASE_URL ??= stackEnv().databaseUrl;

let admin: pg.Pool | undefined;

/** A superuser connection for arrangement and inspection. Tests act as users only through `actorFor` or tokens. */
export function adminPool(): pg.Pool {
  admin ??= new pg.Pool({ connectionString: stackEnv().databaseUrl, max: 4 });
  return admin;
}

export async function closeAdminPool(): Promise<void> {
  await admin?.end();
  admin = undefined;
}

export function authAdmin(): SupabaseClient {
  const env = stackEnv();
  return createClient(env.apiUrl, env.secretKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export const TEST_PASSWORD = 'Test-Password-2026-Aa1';

export interface TestUser {
  id: string;
  email: string;
  password: string;
  /** TOTP secret once two-factor is enrolled. */
  totpSecret?: string;
}

let counter = 0;
export function uniqueEmail(label: string): string {
  counter += 1;
  return `${label}.${Date.now().toString(36)}${counter}@test.algonova.local`;
}

export interface UserSpec {
  label: string;
  memberships: { company: string; roles: string[]; isDefault?: boolean }[];
  kind?: 'staff' | 'portal';
}

/** Creates a user through the auth admin API (sign-up is off) and gives them memberships through the admin helper. */
export async function createUser(spec: UserSpec): Promise<TestUser> {
  const email = uniqueEmail(spec.label);
  // TEST_DB_ONLY_AUTH=1: the tests run against a private copy of the database (not the stack's own), so the auth admin API
  // (which writes to the stack's database) is bypassed and the user is inserted directly. Never set in CI.
  if (process.env.TEST_DB_ONLY_AUTH === '1') {
    const id = randomUUID();
    await adminPool().query(
      `insert into auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
       values ($1, 'authenticated', 'authenticated', $2, $3, $4, now(), now())`,
      [
        id,
        email,
        JSON.stringify({ kind: spec.kind ?? 'staff', source: 'test' }),
        JSON.stringify({ display_name_en: spec.label, display_name_ar: spec.label }),
      ],
    );
    for (const m of spec.memberships)
      await adminPool().query('select core.admin_grant_membership($1, $2, $3, $4)', [
        id,
        m.company,
        m.roles,
        m.isDefault ?? false,
      ]);
    return { id, email, password: TEST_PASSWORD };
  }
  const { data, error } = await authAdmin().auth.admin.createUser({
    email,
    password: TEST_PASSWORD,
    email_confirm: true,
    app_metadata: { kind: spec.kind ?? 'staff', source: 'test' },
    user_metadata: { display_name_en: spec.label, display_name_ar: spec.label },
  });
  if (error || !data.user) throw error ?? new Error('createUser failed');
  for (const m of spec.memberships) {
    await adminPool().query('select core.admin_grant_membership($1, $2, $3, $4)', [
      data.user.id,
      m.company,
      m.roles,
      m.isDefault ?? false,
    ]);
  }
  return { id: data.user.id, email, password: TEST_PASSWORD };
}

/** A direct-database actor with a verified-looking claim set. `aal2` is the two-factor session staff need. */
export function actorFor(user: { id: string }, aal: 'aal1' | 'aal2' = 'aal2'): Actor {
  return { userId: user.id, claims: { aal, aud: 'authenticated' } };
}

export interface Session {
  client: SupabaseClient;
  accessToken: string;
  aal: string;
}

function newClient(): SupabaseClient {
  const env = stackEnv();
  return createClient(env.apiUrl, env.publishableKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/** Password sign-in only: an `aal1` session, which data policies must refuse for staff. */
export async function signInPassword(user: TestUser): Promise<Session> {
  const client = newClient();
  const { data, error } = await client.auth.signInWithPassword({
    email: user.email,
    password: user.password,
  });
  if (error || !data.session) throw error ?? new Error('sign-in failed');
  return { client, accessToken: data.session.access_token, aal: 'aal1' };
}

/** Password plus TOTP: a real `aal2` session. Enrols the factor on first use. */
export async function signInWithTotp(user: TestUser): Promise<Session> {
  const session = await signInPassword(user);
  const { client } = session;
  if (!user.totpSecret) {
    const enrolled = await client.auth.mfa.enroll({ factorType: 'totp', friendlyName: `test-${Date.now()}` });
    if (enrolled.error) throw enrolled.error;
    user.totpSecret = enrolled.data.totp.secret;
    const verified = await client.auth.mfa.challengeAndVerify({
      factorId: enrolled.data.id,
      code: totp(user.totpSecret),
    });
    if (verified.error) throw verified.error;
  } else {
    const factors = await client.auth.mfa.listFactors();
    const factor = factors.data?.totp[0];
    if (!factor) throw new Error('No verified factor');
    const verified = await client.auth.mfa.challengeAndVerify({
      factorId: factor.id,
      code: totp(user.totpSecret),
    });
    if (verified.error) throw verified.error;
  }
  const { data } = await client.auth.getSession();
  return { client, accessToken: data.session!.access_token, aal: 'aal2' };
}

/** A PostgREST client for the `core` schema that sends the token and (optionally) the current company. */
// The generated database types arrive with the first module; until then rows are untyped.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export function apiClient(session: Session, companyId?: string): SupabaseClient<any, 'core', 'core'> {
  const env = stackEnv();
  return createClient(env.apiUrl, env.publishableKey, {
    auth: { persistSession: false, autoRefreshToken: false },
    db: { schema: 'core' },
    global: {
      headers: {
        Authorization: `Bearer ${session.accessToken}`,
        ...(companyId ? { 'x-company-id': companyId } : {}),
      },
    },
  });
}
