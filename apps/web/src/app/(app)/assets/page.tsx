import { loadAssetForms } from '../../../lib/finance-forms';
import { loadAssets } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { AssetsView } from './assets-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadAssets(session.actor, current.id).catch(() => null);
  const forms = await loadAssetForms(session.actor, current.id).catch(() => null);
  return <AssetsView data={data} forms={forms} />;
}
