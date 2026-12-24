import { loadPaymentRun } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { PaymentRunView } from './payment-run-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadPaymentRun(session.actor, current.id).catch(() => null);
  return <PaymentRunView data={data} />;
}
