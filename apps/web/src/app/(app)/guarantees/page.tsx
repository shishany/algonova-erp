import { loadGuarantees } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { GuaranteesView } from './guarantees-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadGuarantees(session.actor, current.id).catch(() => null);
  return <GuaranteesView data={data} />;
}
