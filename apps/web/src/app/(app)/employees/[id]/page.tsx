import { notFound } from 'next/navigation';
import { loadEmployee } from '../../../../lib/people';
import { loadEmployeeCases } from '../../../../lib/people-cases';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { EmployeeView } from './employee-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  if (!current) return null;
  const detail = await loadEmployee(session.actor, current.id, id).catch(() => null);
  if (!detail) notFound();
  const cases = await loadEmployeeCases(session.actor, current.id, id).catch(() => []);
  return <EmployeeView detail={detail} cases={cases} />;
}
