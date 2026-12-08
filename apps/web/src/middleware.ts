import { type NextRequest, NextResponse } from 'next/server';
import { DIR_COOKIE, LOCALE_COOKIE, readDir, readLocale, readTheme, THEME_COOKIE } from './lib/preferences';

/**
 * `?lang=ar&dir=rtl&theme=dark` on any URL sets the preview preferences (used for links and screenshots).
 * The values are stored as cookies and are visible to this same request, so the server renders them directly.
 */
export function middleware(request: NextRequest) {
  const q = request.nextUrl.searchParams;
  const updates: [string, string | undefined][] = [
    [LOCALE_COOKIE, readLocale(q.get('lang'))],
    [DIR_COOKIE, readDir(q.get('dir'))],
    [THEME_COOKIE, readTheme(q.get('theme'))],
  ];
  const set = updates.filter((u): u is [string, string] => u[1] !== undefined);
  if (set.length === 0) return NextResponse.next();
  for (const [name, value] of set) request.cookies.set(name, value);
  // A new language without an explicit direction takes the language's own direction.
  if (q.get('lang') && !q.get('dir')) request.cookies.delete(DIR_COOKIE);
  const response = NextResponse.next({ request });
  for (const [name, value] of set)
    response.cookies.set(name, value, { path: '/', maxAge: 31_536_000, sameSite: 'lax' });
  if (q.get('lang') && !q.get('dir')) response.cookies.delete(DIR_COOKIE);
  return response;
}

export const config = { matcher: ['/((?!_next|favicon.ico).*)'] };
