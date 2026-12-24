import { loadChanges } from '../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { ChangesView } from './changes-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadChanges(session.actor, current.id).catch(() => null);
  return <ChangesView page={page} />;
}
