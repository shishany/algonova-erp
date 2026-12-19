import { createServerClient } from '@supabase/ssr';
import { type NextRequest, NextResponse } from 'next/server';
import { devSkipsMfa, supabaseEnv } from './lib/env';
import { DIR_COOKIE, LOCALE_COOKIE, readDir, readLocale, readTheme, THEME_COOKIE } from './lib/preferences';

/**
 * 1. `?lang=ar&dir=rtl&theme=dark` on any URL sets the preview preferences (used for links and screenshots).
 * 2. The Supabase session is refreshed, and pages need a signed-in user: staff must also have passed two-factor,
 *    unless `ALGONOVA_DEV_SKIP_MFA=true` (local dev only, off by default — see `lib/env.ts`).
 */
export async function middleware(request: NextRequest) {
  const q = request.nextUrl.searchParams;
  const updates: [string, string | undefined][] = [
    [LOCALE_COOKIE, readLocale(q.get('lang'))],
    [DIR_COOKIE, readDir(q.get('dir'))],
    [THEME_COOKIE, readTheme(q.get('theme'))],
  ];
  const set = updates.filter((u): u is [string, string] => u[1] !== undefined);
  for (const [name, value] of set) request.cookies.set(name, value);
  // A new language without an explicit direction takes the language's own direction.
  const resetDir = Boolean(q.get('lang')) && !q.get('dir');
  if (resetDir) request.cookies.delete(DIR_COOKIE);

  let response = NextResponse.next({ request });
  const carry: { name: string; value: string; options?: Record<string, unknown> }[] = [];

  const env = supabaseEnv();
  const supabase = createServerClient(env.url, env.key, {
    cookies: {
      getAll: () => request.cookies.getAll(),
      setAll(list) {
        for (const { name, value, options } of list) {
          request.cookies.set(name, value);
          carry.push({ name, value, options });
        }
        response = NextResponse.next({ request });
      },
    },
  });
  const { data } = await supabase.auth.getClaims();
  const claims = data?.claims;
  const path = request.nextUrl.pathname;
  const isAuthPage = path === '/sign-in' || path === '/two-factor';
  const isOpen = path.startsWith('/styleguide');
  const skipMfa = devSkipsMfa();
  const aal2 = skipMfa || claims?.aal === 'aal2';

  let redirectTo: string | null = null;
  if (!isOpen) {
    if (!claims) redirectTo = isAuthPage && path === '/sign-in' ? null : '/sign-in';
    else if (!aal2 && path !== '/two-factor') redirectTo = '/two-factor';
    else if (aal2 && isAuthPage) redirectTo = '/';
  }
  if (redirectTo) {
    const url = request.nextUrl.clone();
    url.pathname = redirectTo;
    url.search = '';
    response = NextResponse.redirect(url);
  }

  for (const c of carry) response.cookies.set(c.name, c.value, c.options);
  for (const [name, value] of set)
    response.cookies.set(name, value, { path: '/', maxAge: 31_536_000, sameSite: 'lax' });
  if (resetDir) response.cookies.delete(DIR_COOKIE);
  return response;
}

export const config = { matcher: ['/((?!_next|favicon.ico).*)'] };
