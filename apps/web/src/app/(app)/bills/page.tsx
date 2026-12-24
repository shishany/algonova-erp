import { loadBills } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { BillsView } from './bills-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadBills(session.actor, current.id).catch(() => null);
  return <BillsView page={page} />;
}
