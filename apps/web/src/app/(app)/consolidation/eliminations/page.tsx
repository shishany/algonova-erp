import { loadEliminations } from '../../../../lib/consolidation';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { EliminationsView } from './eliminations-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadEliminations(session.actor, current.id).catch(() => null);
  return <EliminationsView page={page} />;
}
