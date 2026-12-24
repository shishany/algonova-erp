import { loadPayments } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { PaymentsView } from './payments-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadPayments(session.actor, current.id).catch(() => null);
  return <PaymentsView data={data} />;
}
