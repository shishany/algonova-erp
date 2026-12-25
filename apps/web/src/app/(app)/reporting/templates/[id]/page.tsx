import { notFound } from 'next/navigation';
import { loadDesigner } from '../../../../../lib/reporting';
import { getCurrentCompany, requireSession } from '../../../../../lib/session';
import { DesignerView } from './designer-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!/^[0-9a-f-]{36}$/.test(id)) notFound();
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadDesigner(session.actor, current.id, id);
  if (!data) notFound();
  return <DesignerView data={data} />;
}
