import { loadRevaluations } from '../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { RevaluationView } from './revaluation-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadRevaluations(session.actor, current.id).catch(() => null);
  return <RevaluationView data={data} />;
}
