import { loadBudgets } from '../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { BudgetsView } from './budgets-view';

export default async function Page({ searchParams }: { searchParams: Promise<{ version?: string }> }) {
  const { version } = await searchParams;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadBudgets(session.actor, current.id, version).catch(() => null);
  return <BudgetsView data={data} />;
}
