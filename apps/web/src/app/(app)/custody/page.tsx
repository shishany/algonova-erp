import { loadCustody } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { CustodyView } from './custody-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadCustody(session.actor, current.id).catch(() => null);
  return <CustodyView data={data} />;
}
