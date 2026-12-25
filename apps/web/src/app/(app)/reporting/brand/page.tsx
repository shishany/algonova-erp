import { loadBrands } from '../../../../lib/reporting';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { BrandView } from './brand-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  return <BrandView profiles={await loadBrands(session.actor, current.id)} />;
}
