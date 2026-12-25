import { loadDisputes } from '../../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { DisputesView } from './disputes-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadDisputes(session.actor, current.id).catch(() => null);
  return <DisputesView data={data} />;
}
