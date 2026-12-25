import { loadPromises } from '../../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { PromisesView } from './promises-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadPromises(session.actor, current.id).catch(() => null);
  return <PromisesView data={data} />;
}
