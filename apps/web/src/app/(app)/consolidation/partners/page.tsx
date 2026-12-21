import { loadPartners } from '../../../../lib/consolidation';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { PartnersView } from './partners-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadPartners(session.actor, current.id).catch(() => null);
  return <PartnersView page={page} />;
}
