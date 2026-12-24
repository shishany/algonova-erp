import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the consolidation screens (consolidation.md §7), with the caller's rights. Plain data only: amounts are
// decimal strings, never numbers. The group sees amounts per company, never documents (§8).
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => fn(c as unknown as Q));
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const d = (v: unknown) => (v instanceof Date ? v.toISOString().slice(0, 10) : (s(v)?.slice(0, 10) ?? null));

export interface GroupCompany {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  baseCurrency: string;
  isParent: boolean;
}

export interface PairView {
  id: string;
  /** Group scope shows both sides; company scope shows the person's own role. */
  role: 'seller' | 'buyer' | null;
  sellerId: string | null;
  buyerId: string | null;
  partnerId: string | null;
  period: string;
  currencyA: string;
  totalA: string | null;
  currencyB: string | null;
  totalB: string | null;
  difference: string;
  cause: 'none' | 'timing' | 'rate' | 'missing_side' | 'amount';
  state: 'open' | 'resolved' | 'accepted';
  reason: string | null;
  /** An offer the buyer has not yet turned into its own bill. */
  pendingLines: { description: string; quantity: string; unitPrice: string; discount: string }[] | null;
}

export interface Worklist {
  scope: 'group' | 'company';
  companyId: string;
  companies: GroupCompany[];
  pairs: PairView[];
  expenseAccounts: { id: string; code: string; nameEn: string; nameAr: string }[];
  taxCodes: { key: string; nameEn: string; nameAr: string }[];
}

async function companiesOf(c: Q, companyId: string): Promise<GroupCompany[]> {
  const r = await c.query(
    'select id, code, name_en, name_ar, base_currency::text, is_parent from consol.group_companies($1)',
    [companyId],
  );
  return r.rows.map((x) => ({
    id: String(x.id),
    code: String(x.code),
    nameEn: String(x.name_en),
    nameAr: String(x.name_ar),
    baseCurrency: String(x.base_currency),
    isParent: x.is_parent === true,
  }));
}

/** The intercompany worklist (§3.3): the whole group at the parent, a company's own side elsewhere. */
export async function loadWorklist(actor: Actor, companyId: string): Promise<Worklist> {
  return run(actor, companyId, async (c) => {
    const companies = await companiesOf(c, companyId);
    const isParent = companies.find((x) => x.id === companyId)?.isParent === true;
    let pairs: PairView[];
    if (isParent) {
      const r = await c.query(
        `select pair_id, seller_company_id, buyer_company_id, period::text, currency_a::text, total_a::text, currency_b::text,
                total_b::text, difference::text, cause, state, reason from consol.group_pairs($1)`,
        [companyId],
      );
      pairs = r.rows.map((x) => ({
        id: String(x.pair_id),
        role: null,
        sellerId: String(x.seller_company_id),
        buyerId: String(x.buyer_company_id),
        partnerId: null,
        period: String(x.period),
        currencyA: String(x.currency_a),
        totalA: s(x.total_a),
        currencyB: s(x.currency_b),
        totalB: s(x.total_b),
        difference: String(x.difference),
        cause: x.cause as PairView['cause'],
        state: x.state as PairView['state'],
        reason: s(x.reason),
        pendingLines: null,
      }));
    } else {
      const r = await c.query(
        `select pair_id, role, partner_company_id, period::text, own_currency::text, own_total::text, other_currency::text,
                other_total::text, difference::text, cause, state, reason, pending_lines from consol.my_pairs($1)`,
        [companyId],
      );
      pairs = r.rows.map((x) => {
        const seller = x.role === 'seller';
        return {
          id: String(x.pair_id),
          role: x.role as 'seller' | 'buyer',
          sellerId: seller ? companyId : String(x.partner_company_id),
          buyerId: seller ? String(x.partner_company_id) : companyId,
          partnerId: String(x.partner_company_id),
          period: String(x.period),
          // `A` is always the seller's side and `B` the buyer's, as in the group scope.
          currencyA: String(seller ? x.own_currency : x.other_currency),
          totalA: s(seller ? x.own_total : x.other_total),
          currencyB: s(seller ? x.other_currency : x.own_currency),
          totalB: s(seller ? x.other_total : x.own_total),
          difference: String(x.difference),
          cause: x.cause as PairView['cause'],
          state: x.state as PairView['state'],
          reason: s(x.reason),
          pendingLines: (x.pending_lines as PairView['pendingLines']) ?? null,
        };
      });
    }
    const accounts = isParent
      ? { rows: [] }
      : await c.query(
          `select id, code, name_en, name_ar from ledger.account where company_id = $1 and active and type = 'expense' order by code`,
          [companyId],
        );
    const taxes = isParent
      ? { rows: [] }
      : await c.query(
          `select key, name_en, name_ar from tax.tax_code where status = 'active' and direction in ('purchase', 'both') order by key`,
        );
    return {
      scope: isParent ? 'group' : 'company',
      companyId,
      companies,
      pairs,
      expenseAccounts: accounts.rows.map((x) => ({
        id: String(x.id),
        code: String(x.code),
        nameEn: String(x.name_en),
        nameAr: String(x.name_ar),
      })),
      taxCodes: taxes.rows.map((x) => ({
        key: String(x.key),
        nameEn: String(x.name_en),
        nameAr: String(x.name_ar),
      })),
    };
  });
}

export interface VersionRow {
  id: string;
  period: string;
  number: number;
  state: 'draft' | 'final' | 'superseded';
  forced: boolean;
  forceReason: string | null;
  signedOffAt: string | null;
  residual: string;
  openPairs: number;
  eliminations: number;
}

export interface VersionsPage {
  parentId: string;
  isParent: boolean;
  tolerance: string | null;
  reportingCurrency: string | null;
  versions: VersionRow[];
  openPairs: number;
}

/** The versions list and the run page's blockers: open pairs, tolerance, and what each version left over. */
export async function loadVersions(actor: Actor, companyId: string): Promise<VersionsPage> {
  return run(actor, companyId, async (c) => {
    const isParent =
      (await c.query('select consol.group_parent($1) = $1 as p', [companyId])).rows[0]?.p === true;
    const v = await c.query(
      `select v.id, v.period::text, v.number, v.state, v.forced, v.force_reason, v.signed_off_at::text, v.intercompany_residual::text,
              v.open_pairs, (select count(*) from consol.entry e where e.version_id = v.id and e.kind = 'elimination')::int as elim
         from consol.version v where v.company_id = $1 and v.active order by v.period desc, v.number desc`,
      [companyId],
    );
    const g = await c.query(
      `select reporting_currency::text, tolerance::text from consol.group_setting where company_id = $1 and active
        order by valid_from desc limit 1`,
      [companyId],
    );
    const open = await c.query(
      `select count(*)::int as n from consol.intercompany_pair where company_id = $1 and active and state = 'open'`,
      [companyId],
    );
    return {
      parentId: companyId,
      isParent,
      tolerance: s(g.rows[0]?.tolerance),
      reportingCurrency: s(g.rows[0]?.reporting_currency),
      openPairs: Number(open.rows[0]?.n ?? 0),
      versions: v.rows.map((x) => ({
        id: String(x.id),
        period: String(x.period),
        number: Number(x.number),
        state: x.state as VersionRow['state'],
        forced: x.forced === true,
        forceReason: s(x.force_reason),
        signedOffAt: s(x.signed_off_at),
        residual: String(x.intercompany_residual),
        openPairs: Number(x.open_pairs),
        eliminations: Number(x.elim),
      })),
    };
  });
}

export interface EliminationLine {
  account: string;
  debit: string;
  credit: string;
  rate: string | null;
  rateDate: string | null;
}
export interface EliminationRow {
  id: string;
  versionId: string;
  versionNumber: number;
  versionState: string;
  period: string;
  date: string;
  sellerId: string | null;
  buyerId: string | null;
  pairState: string | null;
  lines: EliminationLine[];
}

export interface EliminationsPage {
  companies: GroupCompany[];
  currency: string | null;
  rows: EliminationRow[];
}

/** Every elimination entry of the consolidation ledger with its lines and the pair behind it (§3.5, §7). */
export async function loadEliminations(actor: Actor, companyId: string): Promise<EliminationsPage> {
  return run(actor, companyId, async (c) => {
    const companies = await companiesOf(c, companyId).catch(() => []);
    const e = await c.query(
      `select e.id, e.version_id, v.number, v.state, v.period::text, e.entry_date::text,
              p.seller_company_id, p.buyer_company_id, p.state as pair_state
         from consol.entry e join consol.version v on v.id = e.version_id
         left join consol.intercompany_pair p on p.id = e.pair_id
        where e.company_id = $1 and e.kind = 'elimination' and e.active order by v.period desc, v.number desc, e.created_at`,
      [companyId],
    );
    const ids = e.rows.map((x) => String(x.id));
    const l = ids.length
      ? await c.query(
          `select entry_id, group_account_code, debit::text, credit::text, source_rate::text, source_rate_date::text
             from consol.line where entry_id = any($1::uuid[]) order by created_at`,
          [ids],
        )
      : { rows: [] };
    const g = await c.query(
      `select reporting_currency::text as cur from consol.group_setting where company_id = $1 and active order by valid_from desc limit 1`,
      [companyId],
    );
    return {
      companies,
      currency: s(g.rows[0]?.cur),
      rows: e.rows.map((x) => ({
        id: String(x.id),
        versionId: String(x.version_id),
        versionNumber: Number(x.number),
        versionState: String(x.state),
        period: String(x.period),
        date: d(x.entry_date) ?? '',
        sellerId: s(x.seller_company_id),
        buyerId: s(x.buyer_company_id),
        pairState: s(x.pair_state),
        lines: l.rows
          .filter((y) => String(y.entry_id) === String(x.id))
          .map((y) => ({
            account: String(y.group_account_code),
            debit: String(y.debit),
            credit: String(y.credit),
            rate: s(y.source_rate),
            rateDate: s(y.source_rate_date),
          })),
      })),
    };
  });
}

export interface PartnerRow {
  id: string;
  memberId: string;
  partnerId: string;
  partyName: string | null;
}
export interface PartnersPage {
  isParent: boolean;
  companies: GroupCompany[];
  rows: PartnerRow[];
  /** Parties of each member the person may read (the member's own books), for the register form. */
  parties: Record<string, { id: string; name: string }[]>;
}

export async function loadPartners(actor: Actor, companyId: string): Promise<PartnersPage> {
  const base = await run(actor, companyId, async (c) => {
    const companies = await companiesOf(c, companyId);
    const isParent = companies.find((x) => x.id === companyId)?.isParent === true;
    const r = await c.query(
      `select pp.id, pp.member_company_id, pp.partner_company_id,
              coalesce(p.name_en, p.name_ar, p.legal_name_en) as party_name
         from consol.partner_party pp
         left join masterdata.party p on p.company_id = pp.member_company_id and p.id = pp.party_id
        where pp.company_id = $1 and pp.active order by pp.created_at`,
      [companyId],
    );
    return {
      isParent,
      companies,
      rows: r.rows.map((x) => ({
        id: String(x.id),
        memberId: String(x.member_company_id),
        partnerId: String(x.partner_company_id),
        partyName: s(x.party_name),
      })),
    };
  });
  // A party is only listed to a person who is a member of its company (consolidation.md §8), so each member is read in its own context.
  const parties: PartnersPage['parties'] = {};
  if (base.isParent) {
    for (const co of base.companies) {
      parties[co.id] = await run(actor, co.id, async (c) => {
        const r = await c.query(
          `select id, coalesce(name_en, name_ar, legal_name_en, code) as name from masterdata.party
            where company_id = $1 and active order by 2 limit 200`,
          [co.id],
        );
        return r.rows.map((x) => ({ id: String(x.id), name: String(x.name) }));
      }).catch(() => []);
    }
  }
  return { ...base, parties };
}

export interface VersionEntry {
  id: string;
  kind: 'translated' | 'reserve' | 'elimination' | 'carried';
  memberId: string | null;
  memo: string;
  lines: EliminationLine[];
}
export interface VersionDetail {
  version: VersionRow;
  reportingCurrency: string | null;
  tolerance: string | null;
  companies: GroupCompany[];
  entries: VersionEntry[];
  /** The rates each translated line used: company, kind of rate and date, so a blocker or a surprise can be traced. */
  rates: { memberId: string | null; rate: string; rateDate: string | null; lines: number }[];
}

/** The run page of one version: its steps, the rates used, what was eliminated and what is left over (§3.6). */
export async function loadVersionDetail(
  actor: Actor,
  companyId: string,
  versionId: string,
): Promise<VersionDetail | null> {
  const page = await loadVersions(actor, companyId);
  const version = page.versions.find((v) => v.id === versionId);
  if (!version) return null;
  return run(actor, companyId, async (c) => {
    const companies = await companiesOf(c, companyId).catch(() => []);
    const e = await c.query(
      `select id, kind, member_company_id, memo from consol.entry where version_id = $1 and company_id = $2 and active order by created_at`,
      [versionId, companyId],
    );
    const ids = e.rows.map((x) => String(x.id));
    const l = ids.length
      ? await c.query(
          `select entry_id, group_account_code, debit::text, credit::text, source_rate::text, source_rate_date::text
             from consol.line where entry_id = any($1::uuid[]) order by created_at`,
          [ids],
        )
      : { rows: [] };
    const entries: VersionEntry[] = e.rows.map((x) => ({
      id: String(x.id),
      kind: x.kind as VersionEntry['kind'],
      memberId: s(x.member_company_id),
      memo: String(x.memo),
      lines: l.rows
        .filter((y) => String(y.entry_id) === String(x.id))
        .map((y) => ({
          account: String(y.group_account_code),
          debit: String(y.debit),
          credit: String(y.credit),
          rate: s(y.source_rate),
          rateDate: s(y.source_rate_date),
        })),
    }));
    const seen = new Map<
      string,
      { memberId: string | null; rate: string; rateDate: string | null; lines: number }
    >();
    for (const en of entries) {
      for (const ln of en.lines) {
        if (!ln.rate) continue;
        const key = `${en.memberId ?? ''}|${ln.rate}|${ln.rateDate ?? ''}`;
        const cur = seen.get(key);
        if (cur) cur.lines += 1;
        else seen.set(key, { memberId: en.memberId, rate: ln.rate, rateDate: ln.rateDate, lines: 1 });
      }
    }
    return {
      version,
      reportingCurrency: page.reportingCurrency,
      tolerance: page.tolerance,
      companies,
      entries,
      rates: [...seen.values()],
    };
  });
}
