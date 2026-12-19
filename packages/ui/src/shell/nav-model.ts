/**
 * Pure rules of the navigation shell (core/navigation-shell.md): which screens a person sees, which one is open and
 * how the command palette matches what they type. No React here, so it can be tested.
 */

export interface ScreenRef {
  id: string;
  href: string;
  /** The screen shows when the person holds any of these; none listed means everyone. */
  permissions?: readonly string[];
}

export function allowedScreens<S extends ScreenRef>(screens: readonly S[], held: ReadonlySet<string>): S[] {
  return screens.filter((s) => !s.permissions?.length || s.permissions.some((p) => held.has(p)));
}

/** The screen whose address the path is in (`/invoices/7` is in `/invoices`); the longest match wins. */
export function screenAt<S extends ScreenRef>(screens: readonly S[], pathname: string): S | undefined {
  return screens
    .filter((s) => pathname === s.href || (s.href !== '/' && pathname.startsWith(`${s.href}/`)))
    .sort((a, b) => b.href.length - a.href.length)[0];
}

/** Lower case, without diacritics, with the Arabic letter variants people type interchangeably folded together. */
export function normaliseSearch(text: string): string {
  return text
    .normalize('NFKD')
    .replace(/[\p{Mn}ـ]/gu, '') // combining marks (accents, harakat, hamza) and the Arabic tatweel
    .replace(/ٱ/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .toLowerCase()
    .trim();
}

/** Every word typed must appear in one of the names. An empty query matches everything. */
export function matchesSearch(names: readonly string[], query: string): boolean {
  const haystack = names.map(normaliseSearch).join(' ');
  return normaliseSearch(query)
    .split(/\s+/)
    .every((word) => haystack.includes(word));
}
