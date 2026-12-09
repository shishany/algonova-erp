import { cookies } from 'next/headers';
import { listMyTasks, previewRecord } from '../../../lib/engine';
import { LOCALE_COOKIE, readLocale } from '../../../lib/preferences';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { ApprovalsView } from './approvals-view';

export default async function ApprovalsPage() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const locale = readLocale((await cookies()).get(LOCALE_COOKIE)?.value) ?? 'en';
  if (!current) return null;
  const tasks = await listMyTasks(session.actor, current.id, locale);
  // Previews are loaded with the page so a decision needs no extra click (the inbox's whole point).
  const previews = Object.fromEntries(
    await Promise.all(
      tasks.map(
        async (t) => [t.id, await previewRecord(session.actor, current.id, t.documentId, locale)] as const,
      ),
    ),
  );
  return <ApprovalsView tasks={tasks} previews={previews} />;
}
