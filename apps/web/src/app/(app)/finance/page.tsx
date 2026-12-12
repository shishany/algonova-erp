import { getMyProfile } from '@algonova/identity';
import { cookies } from 'next/headers';
import { LOCALE_COOKIE, readLocale } from '../../../lib/preferences';
import { loadGroup, loadWorkspace } from '../../../lib/finance';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { FinanceView } from './finance-view';

export default async function Page() {
  const session = await requireSession();
  const { current, group, inGroup } = await getCurrentCompany(session);
  if (!current) return null;
  const locale = readLocale((await cookies()).get(LOCALE_COOKIE)?.value) ?? 'en';
  const profile = await getMyProfile(session.actor);
  const name = (locale === 'ar' ? profile?.displayNameAr : profile?.displayNameEn) ?? '';
  if (inGroup && group) {
    return <FinanceView mode="group" group={await loadGroup(session.actor, group.parentId)} name={name} />;
  }
  return <FinanceView mode="company" figures={await loadWorkspace(session.actor, current.id)} name={name} />;
}
