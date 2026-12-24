import { loadDefinitionEditor } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { PackBuilder } from './pack-builder';

export default async function Page() {
  const session = await requireSession();
  const { current, inGroup } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadDefinitionEditor(session.actor, current.id).catch(() => null);
  return <PackBuilder data={data} inGroup={inGroup} />;
}
