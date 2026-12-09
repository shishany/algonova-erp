import 'server-only';
import { listMyCompanies, type MyCompany } from '@algonova/identity';
import type { Actor } from '@algonova/kernel';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { createSupabase } from './supabase/server';

export const COMPANY_COOKIE = 'ALGONOVA_COMPANY';

export interface Session {
  actor: Actor;
  email: string | null;
  aal: string;
}

/** The signed-in user from the verified token, or null. Staff data needs `aal2` (two-factor). */
export async function getSession(): Promise<Session | null> {
  const supabase = await createSupabase();
  const { data } = await supabase.auth.getClaims();
  const claims = data?.claims;
  if (!claims?.sub) return null;
  return {
    actor: { userId: claims.sub, claims: claims as unknown as Record<string, unknown> },
    email: typeof claims.email === 'string' ? claims.email : null,
    aal: typeof claims.aal === 'string' ? claims.aal : 'aal1',
  };
}

/** A signed-in two-factor session, or a redirect to sign-in / two-factor. For pages and layouts behind the shell. */
export async function requireSession(): Promise<Session> {
  const session = await getSession();
  if (!session) redirect('/sign-in');
  if (session.aal !== 'aal2') redirect('/two-factor');
  return session;
}

/** The company the user is working in: the cookie if it names one of their memberships, else their default. */
export async function getCurrentCompany(
  session: Session,
): Promise<{ companies: MyCompany[]; current: MyCompany | null }> {
  const companies = await listMyCompanies(session.actor);
  const jar = await cookies();
  const wanted = jar.get(COMPANY_COOKIE)?.value;
  const current = companies.find((c) => c.id === wanted) ?? companies[0] ?? null;
  return { companies, current };
}
