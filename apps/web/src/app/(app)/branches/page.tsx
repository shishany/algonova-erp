import { listBranches } from '@algonova/identity';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { BranchesView } from './branches-view';

export default async function BranchesPage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const branches = current ? await listBranches(session.actor, current.id, true) : [];
  return <BranchesView branches={branches} />;
}
