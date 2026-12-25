import { loadLibrary } from '../../../../lib/reporting';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { TemplatesView } from './templates-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const library = await loadLibrary(session.actor, current.id);
  return <TemplatesView library={library} />;
}
