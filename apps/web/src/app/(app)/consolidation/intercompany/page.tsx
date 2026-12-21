import { loadWorklist } from '../../../../lib/consolidation';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { WorklistView } from './worklist-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const worklist = await loadWorklist(session.actor, current.id).catch(() => null);
  return <WorklistView worklist={worklist} />;
}
