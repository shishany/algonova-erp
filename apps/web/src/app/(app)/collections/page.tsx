import { loadCollections } from '../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { CollectionsView } from './collections-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadCollections(session.actor, current.id).catch(() => null);
  return <CollectionsView data={data} />;
}
