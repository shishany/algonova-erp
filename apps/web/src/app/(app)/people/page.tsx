import { loadOverview } from '../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { PeopleView } from '../hr/people-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadOverview(session.actor, current.id).catch(() => null);
  return <PeopleView page={page} />;
}
