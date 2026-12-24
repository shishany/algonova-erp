import { loadDocuments } from '../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { DocumentsView } from './documents-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadDocuments(session.actor, current.id).catch(() => null);
  return <DocumentsView page={page} />;
}
