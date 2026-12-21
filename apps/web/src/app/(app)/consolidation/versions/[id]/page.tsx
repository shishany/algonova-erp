import { loadVersionDetail } from '../../../../../lib/consolidation';
import { getCurrentCompany, requireSession } from '../../../../../lib/session';
import { VersionDetailView } from './version-detail-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const detail = await loadVersionDetail(session.actor, current.id, id).catch(() => null);
  return <VersionDetailView detail={detail} />;
}
