import { notFound } from 'next/navigation';
import { loadCreditPosition } from '../../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { PositionView } from './position-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  if (!/^[0-9a-f-]{36}$/i.test(id)) notFound();
  const data = await loadCreditPosition(session.actor, current.id, id).catch(() => null);
  if (!data) notFound();
  return <PositionView data={data} />;
}
