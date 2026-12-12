import { getMyProfile, listFavorites, myPermissions } from '@algonova/identity';
import { cookies } from 'next/headers';
import { loadBell } from '../../lib/engine';
import { SCREEN_PERMISSIONS } from '../../lib/navigation';
import { LOCALE_COOKIE, MODULE_COOKIE, readLocale, SIDEBAR_COOKIE } from '../../lib/preferences';
import { getCurrentCompany, requireSession } from '../../lib/session';
import { AppFrame } from './app-frame';

export const dynamic = 'force-dynamic';

/** Everything behind sign-in. The middleware already sent users without two-factor away; this checks again. */
export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const session = await requireSession();
  const [{ companies, current, group, inGroup }, profile] = await Promise.all([
    getCurrentCompany(session),
    getMyProfile(session.actor),
  ]);
  const jar = await cookies();
  const locale = readLocale(jar.get(LOCALE_COOKIE)?.value) ?? 'en';
  const fmt = new Intl.DateTimeFormat(locale, {
    dateStyle: 'medium',
    timeStyle: 'short',
    timeZone: 'Asia/Riyadh',
  });
  const [bell, permissions, favorites] = current
    ? await Promise.all([
        loadBell(session.actor, current.id),
        myPermissions(session.actor, current.id, SCREEN_PERMISSIONS),
        listFavorites(session.actor, current.id),
      ])
    : [{ items: [], unread: 0 }, [], []];
  return (
    <AppFrame
      companies={companies}
      currentId={current?.id ?? null}
      hasGroup={group !== null}
      inGroup={inGroup}
      user={{
        email: session.email ?? '',
        nameEn: profile?.displayNameEn ?? '',
        nameAr: profile?.displayNameAr ?? '',
      }}
      permissions={permissions}
      favorites={favorites}
      rememberedModule={jar.get(MODULE_COOKIE)?.value ?? null}
      initialCollapsed={jar.get(SIDEBAR_COOKIE)?.value === 'collapsed'}
      bell={bell.items.map((b) => ({
        id: b.id,
        title: b.subject,
        time: fmt.format(new Date(b.at)),
        unread: !b.read,
      }))}
    >
      {children}
    </AppFrame>
  );
}
