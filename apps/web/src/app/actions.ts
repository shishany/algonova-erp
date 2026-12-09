'use server';
import { logAccess } from '@algonova/identity';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { COMPANY_COOKIE, getCurrentCompany, getSession } from '../lib/session';
import { createSupabase } from '../lib/supabase/server';

/** Keeps the chosen company per browser. Only a company the user belongs to is accepted. */
export async function switchCompanyAction(companyId: string): Promise<void> {
  const session = await getSession();
  if (!session) return;
  const { companies } = await getCurrentCompany(session);
  if (!companies.some((c) => c.id === companyId)) return;
  (await cookies()).set(COMPANY_COOKIE, companyId, {
    path: '/',
    maxAge: 31_536_000,
    sameSite: 'lax',
    httpOnly: true,
  });
}

export async function signOutAction(): Promise<void> {
  const session = await getSession();
  if (session) await logAccess(session.actor, null, 'sign_out').catch(() => undefined);
  await (await createSupabase()).auth.signOut();
  redirect('/sign-in');
}
