import { loadCreditApprovals } from '../../../../lib/credit-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { ApprovalsView } from './approvals-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadCreditApprovals(session.actor, current.id).catch(() => null);
  return <ApprovalsView data={data} />;
}
