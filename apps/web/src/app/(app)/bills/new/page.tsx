import { loadBillForm } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { BillForm } from './bill-form';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadBillForm(session.actor, current.id).catch(() => null);
  return <BillForm data={data} />;
}
