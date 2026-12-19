import 'server-only';
import { listMyCompanies, type MyCompany } from '@algonova/identity';
import { getPool, withActor, type Actor } from '@algonova/kernel';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { devSkipsMfa } from './env';
import { createSupabase } from './supabase/server';

export const COMPANY_COOKIE = 'ALGONOVA_COMPANY';
/** The company cookie holds this instead of a company id when the person works in the Group context. */
export const GROUP_CHOICE = 'group';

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
  if (session.aal !== 'aal2' && !devSkipsMfa()) redirect('/two-factor');
  return session;
}

/** The group the person may see (the parent company holding the group permission), or null: the Group choice is absent. */
async function groupParent(session: Session, companyIds: string[]): Promise<string | null> {
  const first = companyIds[0];
  if (!first) return null;
  const ids = await withActor(getPool(), session.actor, first, async (c) => {
    const r = await c.query<{ ids: string[] }>('select core.my_group_ids() as ids');
    return r.rows[0]?.ids ?? [];
  });
  return ids[0] ?? null;
}

/**
 * The company the user is working in: the cookie if it names one of their memberships, else their default. `group`
 * is set when the person holds the group permission; `inGroup` when they chose the Group (consolidation.md §3.1). In
 * the Group context `current` is the parent company, whose currency is the reporting currency.
 */
export async function getCurrentCompany(session: Session): Promise<{
  companies: MyCompany[];
  current: MyCompany | null;
  group: { parentId: string } | null;
  inGroup: boolean;
}> {
  const companies = await listMyCompanies(session.actor);
  const jar = await cookies();
  const wanted = jar.get(COMPANY_COOKIE)?.value;
  const parentId = await groupParent(
    session,
    companies.map((c) => c.id),
  );
  const group = parentId ? { parentId } : null;
  const inGroup = wanted === GROUP_CHOICE && group !== null;
  const current =
    (inGroup ? companies.find((c) => c.id === parentId) : companies.find((c) => c.id === wanted)) ??
    companies[0] ??
    null;
  return { companies, current, group, inGroup };
}
