import { loadBudgetGrid } from '../../../../lib/finance-forms';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { BudgetGrid } from './budget-grid';

export default async function Page({ searchParams }: { searchParams: Promise<{ version?: string }> }) {
  const { version } = await searchParams;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadBudgetGrid(session.actor, current.id, version).catch(() => null);
  return <BudgetGrid data={data} />;
}
