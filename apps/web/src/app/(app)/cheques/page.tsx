import { loadCheques } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { ChequesView } from './cheques-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadCheques(session.actor, current.id).catch(() => null);
  return <ChequesView data={data} />;
}
