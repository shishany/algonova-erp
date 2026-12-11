import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';
import '@algonova/masterdata';
import '@algonova/operations';
import '@algonova/finance';
import { queryRecords, registry, resolveForActor, type ResolvedScreen } from '@algonova/metadata';
import type { Locale } from '@algonova/i18n/config';

// Object pages and lists drawn from the screen engine's definitions (party, deal, agreement, request, job). The engine
// returns only the fields this person may see; this file adds what a page needs around them: names for links, the
// value-list labels, and the related tables. Plain data only, so the client component can render it in either language.

export type ObjectKind = 'party' | 'deal' | 'agreement' | 'request' | 'job' | 'invoice' | 'entry';

export const OBJECTS: Record<ObjectKind, { entity: string; list: string; object: string; path: string }> = {
  party: {
    entity: 'masterdata.party',
    list: 'masterdata.party.list',
    object: 'masterdata.party.object',
    path: '/parties',
  },
  deal: { entity: 'crm.deal', list: 'crm.deal.list', object: 'crm.deal.object', path: '/deals' },
  agreement: {
    entity: 'agreements.agreement',
    list: 'agreements.agreement.list',
    object: 'agreements.agreement.object',
    path: '/agreements',
  },
  request: {
    entity: 'work.request',
    list: 'work.request.list',
    object: 'work.request.object',
    path: '/requests',
  },
  job: { entity: 'work.job', list: 'work.job.list', object: 'work.job.object', path: '/jobs' },
  invoice: { entity: 'ar.invoice', list: 'ar.invoice.list', object: 'ar.invoice.object', path: '/invoices' },
  entry: {
    entity: 'ledger.entry',
    list: 'ledger.entry.list',
    object: 'ledger.entry.object',
    path: '/journal',
  },
};
const PATH_OF_ENTITY: Record<string, string> = Object.fromEntries(
  Object.values(OBJECTS).map((o) => [o.entity, o.path]),
);

export interface Bi {
  en: string;
  ar: string;
}
export interface Option {
  code: string;
  label: string;
  tone?: string;
}
export type Cell =
  | string
  | number
  | null
  | { t: Bi; href?: string }
  | { money: { amount: string; currency: string } }
  | { date: string }
  | { choice: string; list: string };
export interface RelatedTable {
  key: string;
  title: Bi;
  columns: { key: string; label: Bi }[];
  rows: Record<string, Cell>[];
}

type Row = Record<string, unknown>;
const bi = (en: unknown, ar: unknown): Bi => {
  const e = (en as string | null) ?? '';
  const a = (ar as string | null) ?? '';
  return { en: e || a, ar: a || e };
};

const LINK_SOURCES: Record<string, { sql: string; path?: string }> = {
  'masterdata.party': {
    sql: 'select id, name_en as en, name_ar as ar from masterdata.party where id = any($1)',
    path: '/parties',
  },
  'org.business_line': {
    sql: 'select id, name_en as en, name_ar as ar from org.business_line where id = any($1)',
  },
  'masterdata.product': {
    sql: 'select id, name_en as en, name_ar as ar from masterdata.product where id = any($1)',
  },
  'core.app_user': {
    sql: 'select id, display_name_en as en, display_name_ar as ar from core.app_user where id = any($1)',
  },
  'crm.stage': { sql: 'select id, name_en as en, name_ar as ar from crm.stage where id = any($1)' },
};

type Client = { query: (sql: string, p?: unknown[]) => Promise<{ rows: Row[] }> };

/** Names for every link field of the rows, by record id (one query per kind of record). */
async function linkLabels(c: Client, screen: ResolvedScreen, rows: Row[]) {
  const out: Record<string, { t: Bi; href?: string }> = {};
  const byTarget = new Map<string, Set<string>>();
  for (const f of screen.fields) {
    if (f.type !== 'link' || !f.to) continue;
    for (const r of rows) {
      const v = r[f.code];
      if (typeof v !== 'string') continue;
      const set = byTarget.get(f.to) ?? new Set<string>();
      set.add(v);
      byTarget.set(f.to, set);
    }
  }
  for (const [to, ids] of byTarget) {
    const src = LINK_SOURCES[to];
    if (!src) continue;
    const res = await c.query(src.sql, [[...ids]]);
    for (const x of res.rows)
      out[x.id as string] = {
        t: bi(x.en, x.ar),
        href: src.path ? `${src.path}/${x.id as string}` : undefined,
      };
  }
  return out;
}

/** Value-list options of every choice field on the screen, in the person's language. */
const EXTRA_LISTS = [
  'agreements.term.status',
  'agreements.billing_pattern',
  'work.request_line.decision',
  'agreements.agreement.status',
  'work.request.status',
  'work.job.status',
  'ar.invoice.status',
];
function listsOf(screen: ResolvedScreen, locale: Locale): Record<string, Option[]> {
  const lists: Record<string, Option[]> = {};
  for (const key of EXTRA_LISTS)
    lists[key] = (registry.valueLists.get(key)?.values ?? []).map((v) => ({
      code: v.code,
      label: v.label[locale],
    }));
  for (const f of screen.fields)
    if (f.valueList)
      lists[f.valueList] = (registry.valueLists.get(f.valueList)?.values ?? [])
        .slice()
        .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
        .map((v) => ({ code: v.code, label: v.label[locale] }));
  return lists;
}

const plain = <T>(v: T): T => JSON.parse(JSON.stringify(v)) as T;

export interface ListPage {
  kind: ObjectKind;
  screen: ResolvedScreen;
  rows: Row[];
  lists: Record<string, Option[]>;
  links: Record<string, { t: Bi; href?: string }>;
  counts: Record<string, number>;
}

export async function loadList(
  actor: Actor,
  companyId: string,
  locale: Locale,
  kind: ObjectKind,
): Promise<ListPage> {
  const { screen, rows, statusCounts } = await queryRecords(actor, companyId, OBJECTS[kind].list, locale, {
    limit: 500,
  });
  const links = await withActor(getPool(), actor, companyId, (c) => linkLabels(c as Client, screen, rows));
  return { kind, screen, rows: plain(rows), lists: listsOf(screen, locale), links, counts: statusCounts };
}

export interface ObjectPage {
  kind: ObjectKind;
  screen: ResolvedScreen;
  record: Row;
  lists: Record<string, Option[]>;
  links: Record<string, { t: Bi; href?: string }>;
  related: RelatedTable[];
  /** Buttons whose `when` condition holds for this record. */
  visibleButtons: string[];
}

export async function loadObject(
  actor: Actor,
  companyId: string,
  locale: Locale,
  kind: ObjectKind,
  id: string,
): Promise<ObjectPage | null> {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  const { screen, rows } = await queryRecords(actor, companyId, OBJECTS[kind].object, locale, { id });
  const record = rows[0];
  if (!record) return null;
  return withActor(getPool(), actor, companyId, async (client) => {
    const c = client as Client;
    const links = await linkLabels(c, screen, [record]);
    const related = await relatedOf(c, kind, id, record);
    return {
      kind,
      screen,
      record: plain(record),
      lists: listsOf(screen, locale),
      links,
      related,
      visibleButtons: screen.buttons.filter((b) => whenHolds(b.when, record)).map((b) => b.key),
    };
  });
}

/** The conditions buttons use are `field = 'value'` joined by `or`; anything else hides the button. */
function whenHolds(when: string | undefined, record: Row): boolean {
  if (!when) return true;
  return when.split(/\s+or\s+/).some((part) => {
    const m = /^\s*([a-z_]+)\s*=\s*'([^']*)'\s*$/.exec(part);
    return !!m && String(record[m[1] ?? '']) === m[2];
  });
}

const t = (en: string, ar: string): Bi => ({ en, ar });
const link = (kind: ObjectKind, id: unknown, text: Bi): Cell => ({
  t: text,
  href: `${OBJECTS[kind].path}/${id as string}`,
});
const money = (amount: unknown, currency: unknown): Cell =>
  amount === null || amount === undefined
    ? null
    : { money: { amount: String(amount), currency: String(currency) } };
const date = (v: unknown): Cell =>
  v ? { date: v instanceof Date ? v.toISOString().slice(0, 10) : String(v) } : null;

async function relatedOf(c: Client, kind: ObjectKind, id: string, record: Row): Promise<RelatedTable[]> {
  const out: RelatedTable[] = [];
  if (kind === 'party') {
    const contacts = await c.query(
      `select p.id, p.name_en, p.name_ar, r.job_title_en as title, r.is_primary
         from masterdata.party_relationship r join masterdata.party p on p.company_id=r.company_id and p.id=r.from_party_id
        where r.to_party_id=$1 and r.kind='contact_of' and r.active and r.valid_to is null order by p.code limit 200`,
      [id],
    );
    out.push({
      key: 'contacts',
      title: t('Contacts', 'جهات الاتصال'),
      columns: [
        { key: 'name', label: t('Name', 'الاسم') },
        { key: 'title', label: t('Role', 'الدور') },
      ],
      rows: contacts.rows.map((r) => ({
        name: link('party', r.id, bi(r.name_en, r.name_ar)),
        title: (r.title as string | null) ?? null,
      })),
    });
    const ends = await c.query(
      `select p.id, p.name_en, p.name_ar, case when r.from_party_id=$1 then 'to' else 'from' end as dir
         from masterdata.party_relationship r
         join masterdata.party p on p.company_id=r.company_id and p.id = case when r.from_party_id=$1 then r.to_party_id else r.from_party_id end
        where (r.from_party_id=$1 or r.to_party_id=$1) and r.kind='end_client_of' and r.active and r.valid_to is null`,
      [id],
    );
    out.push({
      key: 'endClients',
      title: t('Broker and end clients', 'الوسيط والعملاء النهائيون'),
      columns: [
        { key: 'name', label: t('Name', 'الاسم') },
        { key: 'relation', label: t('Relation', 'العلاقة') },
      ],
      rows: ends.rows.map((r) => ({
        name: link('party', r.id, bi(r.name_en, r.name_ar)),
        relation: { t: r.dir === 'to' ? t('Works through', 'يعمل عبر') : t('End client', 'عميل نهائي') },
      })),
    });
    const ag = await c.query(
      'select id, number, reference, status from agreements.agreement where client_party_id=$1 and active order by created_at desc limit 100',
      [id],
    );
    out.push({
      key: 'agreements',
      title: t('Agreements', 'الاتفاقيات'),
      columns: [
        { key: 'number', label: t('Number', 'الرقم') },
        { key: 'reference', label: t('Reference', 'المرجع') },
        { key: 'status', label: t('Status', 'الحالة') },
      ],
      rows: ag.rows.map((r) => ({
        number: link('agreement', r.id, t(String(r.number ?? r.reference), String(r.number ?? r.reference))),
        reference: r.reference as string,
        status: { choice: r.status as string, list: 'agreements.agreement.status' },
      })),
    });
    const rq = await c.query(
      'select id, number, subject, status from work.request where client_party_id=$1 and active order by created_at desc limit 100',
      [id],
    );
    out.push({
      key: 'requests',
      title: t('Requests', 'الطلبات'),
      columns: [
        { key: 'number', label: t('Number', 'الرقم') },
        { key: 'subject', label: t('Subject', 'الموضوع') },
        { key: 'status', label: t('Status', 'الحالة') },
      ],
      rows: rq.rows.map((r) => ({
        number: link('request', r.id, t(String(r.number), String(r.number))),
        subject: r.subject as string,
        status: { choice: r.status as string, list: 'work.request.status' },
      })),
    });
    const jb = await c.query(
      'select id, number, subject, status, fee, currency from work.job where client_party_id=$1 and active order by created_at desc limit 100',
      [id],
    );
    out.push({
      key: 'jobs',
      title: t('Jobs', 'المهام'),
      columns: [
        { key: 'number', label: t('Number', 'الرقم') },
        { key: 'subject', label: t('Subject', 'الموضوع') },
        { key: 'fee', label: t('Fee', 'الأتعاب') },
        { key: 'status', label: t('Status', 'الحالة') },
      ],
      rows: jb.rows.map((r) => ({
        number: link('job', r.id, t(String(r.number), String(r.number))),
        subject: r.subject as string,
        fee: money(r.fee, r.currency),
        status: { choice: r.status as string, list: 'work.job.status' },
      })),
    });
  }
  if (kind === 'invoice') {
    const lines = await c.query(
      'select line_no, description, quantity, unit_price, net, tax_code, tax_rate, tax_amount from ar.invoice_line where invoice_id=$1 and active order by line_no',
      [id],
    );
    out.push({
      key: 'lines',
      title: t('Lines', 'البنود'),
      columns: [
        { key: 'description', label: t('Description', 'الوصف') },
        { key: 'net', label: t('Net', 'الصافي') },
        { key: 'tax', label: t('VAT', 'الضريبة') },
      ],
      rows: lines.rows.map((r) => ({
        description: r.description as string,
        net: money(r.net, record.currency),
        tax: money(r.tax_amount, record.currency),
      })),
    });
  }
  if (kind === 'entry') {
    const lines = await c.query(
      'select l.line_no, a.code, a.name_en, a.name_ar, l.debit, l.credit from ledger.line l join ledger.account a on a.company_id=l.company_id and a.id=l.account_id where l.entry_id=$1 order by l.line_no',
      [id],
    );
    out.push({
      key: 'lines',
      title: t('Lines', 'البنود'),
      columns: [
        { key: 'account', label: t('Account', 'الحساب') },
        { key: 'debit', label: t('Debit', 'مدين') },
        { key: 'credit', label: t('Credit', 'دائن') },
      ],
      rows: lines.rows.map((r) => ({
        account: {
          t: t(`${r.code as string} ${r.name_en as string}`, `${r.code as string} ${r.name_ar as string}`),
        },
        debit: Number(r.debit) > 0 ? money(r.debit, 'SAR') : null,
        credit: Number(r.credit) > 0 ? money(r.credit, 'SAR') : null,
      })),
    });
  }
  if (kind === 'agreement') {
    const terms = await c.query(
      'select sequence, starts_on, ends_on, signed_on, notice_on, status from agreements.term where agreement_id=$1 and active order by sequence',
      [id],
    );
    out.push({
      key: 'terms',
      title: t('Terms', 'الفترات'),
      columns: [
        { key: 'sequence', label: t('No.', 'م') },
        { key: 'starts', label: t('Starts', 'تبدأ') },
        { key: 'ends', label: t('Ends', 'تنتهي') },
        { key: 'notice', label: t('Notice by', 'الإشعار قبل') },
        { key: 'status', label: t('Status', 'الحالة') },
      ],
      rows: terms.rows.map((r) => ({
        sequence: r.sequence as number,
        starts: date(r.starts_on),
        ends: date(r.ends_on),
        notice: date(r.notice_on),
        status: { choice: String(r.status), list: 'agreements.term.status' },
      })),
    });
    const lines = await c.query(
      `select l.quantity, l.unit_price, l.billing_pattern, p.name_en, p.name_ar
         from agreements.agreement_line l join agreements.term tm on tm.company_id=l.company_id and tm.id=l.term_id
         join masterdata.product p on p.company_id=l.company_id and p.id=l.product_id
        where tm.agreement_id=$1 and l.active order by tm.sequence, p.code`,
      [id],
    );
    out.push({
      key: 'lines',
      title: t('Priced services', 'الخدمات المسعّرة'),
      columns: [
        { key: 'service', label: t('Service', 'الخدمة') },
        { key: 'price', label: t('Price', 'السعر') },
        { key: 'pattern', label: t('Billed', 'الفوترة') },
      ],
      rows: lines.rows.map((r) => ({
        service: { t: bi(r.name_en, r.name_ar) },
        price: money(r.unit_price, record.currency),
        pattern: { choice: String(r.billing_pattern), list: 'agreements.billing_pattern' },
      })),
    });
  }
  if (kind === 'request') {
    const lines = await c.query(
      `select l.line_no, l.quantity, l.unit_price, l.decision, p.name_en, p.name_ar
         from work.request_line l join masterdata.product p on p.company_id=l.company_id and p.id=l.product_id
        where l.request_id=$1 and l.active order by l.line_no`,
      [id],
    );
    out.push({
      key: 'lines',
      title: t('Lines', 'البنود'),
      columns: [
        { key: 'no', label: t('No.', 'م') },
        { key: 'service', label: t('Service', 'الخدمة') },
        { key: 'price', label: t('Price', 'السعر') },
        { key: 'decision', label: t('Decision', 'القرار') },
      ],
      rows: lines.rows.map((r) => ({
        no: r.line_no as number,
        service: { t: bi(r.name_en, r.name_ar) },
        price: money(r.unit_price, record.currency),
        decision: { choice: String(r.decision), list: 'work.request_line.decision' },
      })),
    });
    const jobs = await c.query(
      `select j.id, j.number, j.status, j.fee, j.currency from work.job j join work.request_line l on l.company_id=j.company_id and l.id=j.request_line_id
        where l.request_id=$1 and j.active order by j.number`,
      [id],
    );
    out.push({
      key: 'jobs',
      title: t('Jobs', 'المهام'),
      columns: [
        { key: 'number', label: t('Number', 'الرقم') },
        { key: 'fee', label: t('Fee', 'الأتعاب') },
        { key: 'status', label: t('Status', 'الحالة') },
      ],
      rows: jobs.rows.map((r) => ({
        number: link('job', r.id, t(String(r.number), String(r.number))),
        fee: money(r.fee, r.currency),
        status: { choice: r.status as string, list: 'work.job.status' },
      })),
    });
  }
  if (kind === 'job') {
    const req = await c.query(
      `select r.id, r.number from work.request r join work.request_line l on l.company_id=r.company_id and l.request_id=r.id
         join work.job j on j.company_id=l.company_id and j.request_line_id=l.id where j.id=$1`,
      [id],
    );
    out.push({
      key: 'request',
      title: t('Request', 'الطلب'),
      columns: [{ key: 'number', label: t('Number', 'الرقم') }],
      rows: req.rows.map((r) => ({ number: link('request', r.id, t(String(r.number), String(r.number))) })),
    });
    const bills = await c.query(
      'select invoice_ref, invoiced_on, amount, currency from work.job_billing where job_id=$1 and active order by invoiced_on',
      [id],
    );
    out.push({
      key: 'billing',
      title: t('Invoices', 'الفواتير'),
      columns: [
        { key: 'ref', label: t('Invoice', 'الفاتورة') },
        { key: 'on', label: t('Date', 'التاريخ') },
        { key: 'amount', label: t('Amount', 'المبلغ') },
      ],
      rows: bills.rows.map((r) => ({
        ref: r.invoice_ref as string,
        on: date(r.invoiced_on),
        amount: money(r.amount, r.currency),
      })),
    });
  }
  return out;
}

export { PATH_OF_ENTITY, resolveForActor };
