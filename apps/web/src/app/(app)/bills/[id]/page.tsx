import { notFound } from 'next/navigation';
import { loadBill } from '../../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { BillView } from './bill-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const detail = await loadBill(session.actor, current.id, id).catch(() => null);
  if (!detail) notFound();
  return <BillView detail={detail} />;
}
