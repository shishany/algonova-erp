import { loadDeals } from '../../../lib/master';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { DealsView } from './deals-view';

export default async function DealsPage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  return <DealsView page={await loadDeals(session.actor, current.id)} />;
}
