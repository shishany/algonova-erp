import { loadVersions } from '../../../../lib/consolidation';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { VersionsView } from './versions-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadVersions(session.actor, current.id).catch(() => null);
  return <VersionsView page={page} />;
}
