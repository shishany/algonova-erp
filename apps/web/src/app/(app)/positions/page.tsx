import { loadPositions } from '../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { PositionsView } from './positions-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadPositions(session.actor, current.id).catch(() => null);
  return <PositionsView page={page} />;
}
