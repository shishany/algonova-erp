import { loadTemplates } from '../../../lib/people-cases';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { ChecklistsView } from './checklists-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadTemplates(session.actor, current.id).catch(() => null);
  return <ChecklistsView page={page} />;
}
