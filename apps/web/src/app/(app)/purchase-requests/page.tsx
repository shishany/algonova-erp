import { loadRequests } from '../../../lib/engine';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { cookies } from 'next/headers';
import { LOCALE_COOKIE, readLocale } from '../../../lib/preferences';
import { RequestsView } from './requests-view';

export default async function PurchaseRequestsPage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const locale = readLocale((await cookies()).get(LOCALE_COOKIE)?.value) ?? 'en';
  if (!current) return null;
  const page = await loadRequests(session.actor, current.id, locale);
  return <RequestsView page={page} />;
}
