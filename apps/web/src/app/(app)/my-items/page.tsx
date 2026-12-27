import { loadMyItems } from '../../../lib/people-cases';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { MyItemsView } from './my-items-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadMyItems(session.actor, current.id).catch(() => null);
  return <MyItemsView page={page} />;
}
