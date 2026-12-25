import { loadInvoiceForm } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { InvoiceForm } from './invoice-form';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadInvoiceForm(session.actor, current.id).catch(() => null);
  return <InvoiceForm data={data} />;
}
