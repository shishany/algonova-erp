import { loadStatement } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { StatementsView } from './statements-view';

export default async function Page({
  searchParams,
}: {
  searchParams: Promise<{ def?: string; from?: string; to?: string }>;
}) {
  const q = await searchParams;
  const session = await requireSession();
  const { current, inGroup } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadStatement(session.actor, current.id, {
    scope: inGroup ? 'group' : 'company',
    definitionId: q.def,
    from: q.from,
    to: q.to,
  }).catch(() => null);
  return <StatementsView data={data} />;
}
