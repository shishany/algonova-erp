import { loadCases } from '../../../lib/people-cases';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { CasesView } from './cases-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadCases(session.actor, current.id).catch(() => null);
  return <CasesView page={page} />;
}
