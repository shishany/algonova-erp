import { listBranches } from '@algonova/identity';
import { getCurrentCompany, requireSession } from '../../lib/session';
import { HomeView } from './home-view';

export default async function HomePage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const branches = current ? await listBranches(session.actor, current.id) : [];
  return <HomeView branchCount={branches.length} />;
}
