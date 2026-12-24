import { cookies } from 'next/headers';
import { loadList } from '../../../lib/objects';
import { LOCALE_COOKIE, readLocale } from '../../../lib/preferences';
import { getCurrentCompany, requireSession } from '../../../lib/session';
import { ListView } from '../objects/list-view';

export default async function Page() {
  const session = await requireSession();
  const { current } = await getCurrentCompany(session);
  const locale = readLocale((await cookies()).get(LOCALE_COOKIE)?.value) ?? 'en';
  if (!current) return null;
  return (
    <ListView
      page={await loadList(session.actor, current.id, locale, 'invoice')}
      basePath="/invoices"
      newHref="/invoices/new"
    />
  );
}
