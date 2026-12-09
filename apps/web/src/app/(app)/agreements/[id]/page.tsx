import { cookies } from 'next/headers';
import { notFound } from 'next/navigation';
import { loadObject } from '../../../../lib/objects';
import { LOCALE_COOKIE, readLocale } from '../../../../lib/preferences';
import { getCurrentCompany, requireSession } from '../../../../lib/session';
import { ObjectView } from '../../objects/object-view';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const locale = readLocale((await cookies()).get(LOCALE_COOKIE)?.value) ?? 'en';
  if (!current) return null;
  const page = await loadObject(session.actor, current.id, locale, 'agreement', id);
  if (!page) notFound();
  return <ObjectView page={page} />;
}
