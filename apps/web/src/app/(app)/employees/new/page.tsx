import { loadHireForm } from '../../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { HireForm } from './hire-form';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadHireForm(session.actor, current.id).catch(() => null);
  return <HireForm data={data} />;
}
