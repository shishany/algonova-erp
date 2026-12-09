import { getMyProfile } from '@algonova/identity';
import { getCurrentCompany, requireSession } from '../../lib/session';
import { AppFrame } from './app-frame';

export const dynamic = 'force-dynamic';

/** Everything behind sign-in. The middleware already sent users without two-factor away; this checks again. */
export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const session = await requireSession();
  const [{ companies, current }, profile] = await Promise.all([
    getCurrentCompany(session),
    getMyProfile(session.actor),
  ]);
  return (
    <AppFrame
      companies={companies}
      currentId={current?.id ?? null}
      user={{
        email: session.email ?? '',
        nameEn: profile?.displayNameEn ?? '',
        nameAr: profile?.displayNameAr ?? '',
      }}
    >
      {children}
    </AppFrame>
  );
}
