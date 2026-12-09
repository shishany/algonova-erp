// Reading and mapping the old system's (Tracker) export for the Phase 04 import (parties.md §9). Pure functions only:
// no database, no file access, so they are tested with made-up fixtures. The export itself is real client data and
// never enters this repository.

export type Row = Record<string, string | null>;

/** Parses CSV text (quoted fields, doubled quotes, line breaks inside quotes). The word `null` and empty cells become null. */
export function parseCsv(text: string): Row[] {
  const t = text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
  const rows: string[][] = [];
  let row: string[] = [];
  let field = '';
  let quoted = false;
  for (let k = 0; k < t.length; k++) {
    const c = t[k]!;
    if (quoted) {
      if (c === '"') {
        if (t[k + 1] === '"') {
          field += '"';
          k++;
        } else quoted = false;
      } else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ',') {
      row.push(field);
      field = '';
    } else if (c === '\n') {
      row.push(field.replace(/\r$/, ''));
      rows.push(row);
      row = [];
      field = '';
    } else field += c;
  }
  if (field !== '' || row.length) {
    row.push(field);
    rows.push(row);
  }
  const live = rows.filter((r) => r.length > 1 || (r[0] ?? '') !== '');
  const head = live[0] ?? [];
  return live.slice(1).map((r) => {
    const o: Row = {};
    head.forEach((h, k) => {
      const v = (r[k] ?? '').trim();
      o[h] = v === '' || v.toLowerCase() === 'null' ? null : v;
    });
    return o;
  });
}

export const hasArabic = (s: string | null | undefined) => !!s && /[؀-ۿ]/.test(s);
export const hasLatin = (s: string | null | undefined) => !!s && /[A-Za-z]/.test(s);

/** The kinds of problem a row can carry; the reconciliation counts them (never names the clients). */
export type Issue =
  | 'no_directory_record'
  | 'country_defaulted'
  | 'cr_invalid'
  | 'vat_invalid'
  | 'email_invalid'
  | 'several_phones'
  | 'phone_unusable'
  | 'arabic_name_is_latin_copy'
  | 'name_one_script_only'
  | 'generic_contact_name'
  | 'contact_channel_same_as_client'
  | 'due_date_defaulted'
  | 'completed_date_defaulted'
  | 'invoice_date_defaulted'
  | 'owner_not_mapped'
  | 'job_without_request'
  | 'zero_price_line';

export interface ClientIn {
  externalId: string;
  nameEn?: string;
  nameAr?: string;
  cr?: string;
  vat?: string;
  email?: string;
  mobile?: string;
  status: 'draft' | 'active' | 'blocked';
  blockReason?: string;
  parentExternalId?: string;
  importInfo: Record<string, unknown>;
  issues: Issue[];
}

/** Status mapping of parties.md §9 step 2: prospect → draft, active → active, inactive → blocked "imported inactive". */
export function mapStatus(s: string | null): {
  status: ClientIn['status'];
  blockReason?: string;
  known: boolean;
} {
  const v = (s ?? '').trim().toLowerCase();
  if (v === 'active') return { status: 'active', known: true };
  if (v === 'prospect') return { status: 'draft', known: true };
  if (v === 'inactive') return { status: 'blocked', blockReason: 'imported inactive', known: true };
  return { status: 'draft', known: false };
}

export function splitPhones(raw: string | null): string[] {
  if (!raw) return [];
  return raw
    .split(/[/;,]/)
    .map((p) => p.replace(/\s+/g, ' ').trim())
    .filter(Boolean);
}

/**
 * A phone number as the platform stores it (+ and 8–15 digits). Saudi local formats (05…, 5…, 01…) get +966; anything
 * else that is not already international is unusable and is kept only in the import record.
 */
export function normalizePhone(raw: string): string | null {
  let d = raw.replace(/[\s().-]/g, '');
  if (d.startsWith('00')) d = `+${d.slice(2)}`;
  if (d.startsWith('+')) return /^\+[0-9]{8,15}$/.test(d) ? d : null;
  if (/^0[1-9]\d{8}$/.test(d)) return `+966${d.slice(1)}`;
  // Nine digits: a Saudi mobile (5…) or a landline (area code 1…) written without the leading zero.
  if (/^[15]\d{8}$/.test(d)) return `+966${d}`;
  if (/^966\d{8,9}$/.test(d)) return `+${d}`;
  return null;
}

/** First usable number, the rest as typed (kept in the import record), and whether any number was unusable. */
export function pickPhones(raw: string | null): { main?: string; others: string[]; unusable: boolean } {
  const all = splitPhones(raw);
  const usable = all.map((p) => ({ p, n: normalizePhone(p) }));
  const main = usable.find((u) => u.n)?.n ?? undefined;
  return {
    main,
    others: usable.filter((u) => u.n !== main).map((u) => u.n ?? u.p),
    unusable: usable.some((u) => !u.n),
  };
}

const validEmail = (e: string) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(e);

/** One client of the Conformity register joined to its directory record (the shared account list). */
export function mapClient(ca: Row, dir: Row | undefined): ClientIn {
  const issues: Issue[] = [];
  if (!dir) issues.push('no_directory_record');
  const names = [dir?.name ?? ca.name, ca.name_ar].filter((n): n is string => !!n);
  let nameAr = names.find(hasArabic);
  const nameEn =
    names.find((n) => hasLatin(n) && !hasArabic(n)) ?? (nameAr && hasLatin(nameAr) ? nameAr : undefined);
  if (!(nameAr && nameEn)) issues.push('name_one_script_only');
  if (!nameAr) {
    // Saudi organisations need an Arabic name. The old system copied the English name into that field; so does the
    // import, and the party is counted for review (nobody is asked to invent a translation).
    nameAr = ca.name_ar ?? dir?.name ?? ca.name ?? undefined;
    issues.push('arabic_name_is_latin_copy');
  }
  issues.push('country_defaulted');
  let cr = ca.cr ?? undefined;
  if (cr && !/^\d{10}$/.test(cr)) {
    issues.push('cr_invalid');
    cr = undefined;
  }
  let vat = ca.vat ?? undefined;
  if (vat && !/^\d{15}$/.test(vat)) {
    issues.push('vat_invalid');
    vat = undefined;
  }
  let email = dir?.email ?? undefined;
  if (email && !validEmail(email)) {
    issues.push('email_invalid');
    email = undefined;
  }
  const phones = pickPhones(dir?.phone ?? null);
  if (phones.others.length) issues.push('several_phones');
  if (phones.unusable) issues.push('phone_unusable');
  const st = mapStatus(ca.status ?? dir?.account_status ?? null);
  return {
    externalId: ca.client_code ?? '',
    nameEn: nameEn ?? undefined,
    nameAr,
    cr,
    vat,
    email,
    mobile: phones.main,
    status: st.status,
    blockReason: st.blockReason,
    parentExternalId: ca.parent_client_id ?? undefined,
    importInfo: {
      directoryId: ca.directory_id ?? null,
      clientType: dir?.client_type ?? null,
      registerType: ca.type ?? null,
      trackerStatus: ca.status ?? null,
      otherPhones: phones.others,
      trackerCreatedAt: dir?.created_at ?? null,
    },
    issues,
  };
}

export interface ContactIn {
  externalId: string;
  clientExternalId: string;
  nameEn: string;
  generic: boolean;
  email?: string;
  mobile?: string;
  jobTitle?: string;
  isPrimary: boolean;
  issues: Issue[];
}

/** Names used by at least this many contacts are labels, not people. */
export const GENERIC_NAME_MIN_REPEATS = 5;

export function mapContact(
  c: Row,
  clientCode: string,
  client: ClientIn | undefined,
  repeats: number,
): ContactIn {
  const issues: Issue[] = [];
  const generic = repeats >= GENERIC_NAME_MIN_REPEATS || !c.name;
  if (generic) issues.push('generic_contact_name');
  const phones = pickPhones(c.phone ?? null);
  if (phones.unusable) issues.push('phone_unusable');
  let email = c.email ?? undefined;
  if (email && !validEmail(email)) {
    issues.push('email_invalid');
    email = undefined;
  }
  let mobile = phones.main;
  if (email && client?.email && email.toLowerCase() === client.email.toLowerCase()) {
    email = undefined;
    issues.push('contact_channel_same_as_client');
  }
  if (mobile && client?.mobile && mobile === client.mobile) {
    mobile = undefined;
    if (!issues.includes('contact_channel_same_as_client')) issues.push('contact_channel_same_as_client');
  }
  const base = c.name ?? clientCode;
  return {
    externalId: c.id ?? '',
    clientExternalId: clientCode,
    // A label shared by many contacts becomes unique with the client code, so no two people look the same.
    nameEn: generic ? `${base} (${clientCode})` : base,
    generic,
    email,
    mobile,
    jobTitle: c.contact_role ?? undefined,
    isPrimary: c.is_primary === 'true',
    issues,
  };
}

/** Old job status → work.job status (and what the job waits on). */
export function mapJobStatus(s: string | null): {
  status: 'in_progress' | 'waiting' | 'completed' | 'cancelled';
  waitingOn?: 'client' | 'third_party';
  known: boolean;
} {
  switch ((s ?? '').trim().toLowerCase()) {
    case 'completed':
      return { status: 'completed', known: true };
    case 'cancelled':
      return { status: 'cancelled', known: true };
    case 'waiting':
      return { status: 'waiting', waitingOn: 'client', known: true };
    case 'with cb':
      return { status: 'waiting', waitingOn: 'third_party', known: true };
    case 'in progress':
    case 'open':
      return { status: 'in_progress', known: true };
    default:
      return { status: 'in_progress', known: false };
  }
}

/** The fee as a decimal string with at most four places; null when it is not a plain number. */
export function toMoney(v: unknown): string | null {
  if (v === null || v === undefined || v === '') return null;
  const s = String(v).trim();
  if (!/^\d+(\.\d+)?$/.test(s)) return null;
  const [w, f = ''] = s.split('.');
  return f.length > 4 ? `${w}.${f.slice(0, 4)}` : s;
}

/** Counts of issues across mapped rows (each issue once per row). */
export function tally(issues: Issue[][]): Record<string, number> {
  const out: Record<string, number> = {};
  for (const list of issues) for (const k of new Set(list)) out[k] = (out[k] ?? 0) + 1;
  return out;
}
