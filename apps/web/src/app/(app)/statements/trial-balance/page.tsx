import { loadTrialBalance } from '../../../../lib/finance-screens';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { TrialBalanceView } from './trial-balance-view';

export default async function Page({
  searchParams,
}: {
  searchParams: Promise<{ from?: string; to?: string }>;
}) {
  const q = await searchParams;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const data = await loadTrialBalance(session.actor, current.id, q).catch(() => null);
  return <TrialBalanceView data={data} />;
}
