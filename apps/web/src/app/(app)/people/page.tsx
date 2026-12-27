import { loadOverview } from '../../../lib/people';
import { loadCaseCounts } from '../../../lib/people-cases';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { PeopleView } from '../hr/people-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const [page, cases] = await Promise.all([
    loadOverview(session.actor, current.id).catch(() => null),
    loadCaseCounts(session.actor, current.id).catch(() => null),
  ]);
  return <PeopleView page={page} cases={cases} />;
}
