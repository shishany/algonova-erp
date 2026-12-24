import { loadEmployees } from '../../../lib/people';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { EmployeesView } from './employees-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const page = await loadEmployees(session.actor, current.id).catch(() => null);
  return <EmployeesView page={page} />;
}
