import { loadParties } from '../../../lib/master';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { PartiesView } from './parties-view';

export default async function PartiesPage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  return <PartiesView rows={await loadParties(session.actor, current.id)} />;
}
