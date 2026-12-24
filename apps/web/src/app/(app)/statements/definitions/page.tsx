import { loadDefinitionEditor } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { DefinitionEditor } from './definition-editor';

export default async function Page({ searchParams }: { searchParams: Promise<{ key?: string }> }) {
  const { key } = await searchParams;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadDefinitionEditor(session.actor, current.id, key).catch(() => null);
  return <DefinitionEditor data={data} />;
}
