import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the part-17 screens: credit management and collections and disputes (credit-management.md §7,
// collections-and-disputes.md §7). Every read runs with the caller's rights (row-level security); plain data only,
// amounts are decimal strings, never numbers. Writes are commands in the page actions, never here.
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
// One connection runs one query at a time: queries asked for together (Promise.all) wait their turn in a queue.
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => {
    const client = c as unknown as Q;
    let tail: Promise<unknown> = Promise.resolve();
    const queued: Q = {
      query: (sql, params) => {
        const next = tail.then(() => client.query(sql, params));
        tail = next.catch(() => undefined);
        return next;
      },
    };
    return fn(queued);
  });
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const str = (v: unknown) => String(v ?? '');
const num = (v: unknown) => Number(v ?? 0);

const PARTY = (alias: string) => ({
  en: `coalesce(${alias}.name_en, nullif(btrim(concat_ws(' ', ${alias}.first_name_en, ${alias}.family_name_en)), ''), ${alias}.code)`,
  ar: `coalesce(${alias}.name_ar, nullif(btrim(concat_ws(' ', ${alias}.first_name_ar, ${alias}.family_name_ar)), ''), ${alias}.name_en, ${alias}.code)`,
});
const USER = (alias: string) => ({
  en: `coalesce(nullif(${alias}.display_name_en, ''), ${alias}.email)`,
  ar: `coalesce(nullif(${alias}.display_name_ar, ''), nullif(${alias}.display_name_en, ''), ${alias}.email)`,
});

// Exact decimal arithmetic on text, four places (CLAUDE.md rule 5).
const SCALE = 10_000n;
const units = (v: string | null): bigint => {
  const t = (v ?? '0').trim();
  const neg = t.startsWith('-');
  const [w = '0', f = ''] = t.replace('-', '').split('.');
  const n = BigInt(w || '0') * SCALE + BigInt(f.padEnd(4, '0').slice(0, 4) || '0');
  return neg ? -n : n;
};
const text = (n: bigint) => {
  const neg = n < 0n;
  const a = (neg ? -n : n).toString().padStart(5, '0');
  return `${neg ? '-' : ''}${a.slice(0, -4)}.${a.slice(-4)}`;
};

export type CreditStatus = 'ok' | 'within_tolerance' | 'over_limit' | 'blocked' | 'no_limit';
export type RiskClass = 'A' | 'B' | 'C' | 'D' | 'unrated';

/** The status of a customer's exposure against the limit: over only past the limit plus the tolerance. */
export function creditStatus(input: {
  blocked: boolean;
  limit: string | null;
  tolerancePct: string | null;
  exposure: string;
}): { status: CreditStatus; remaining: string | null; utilisationPct: number | null } {
  if (input.limit === null)
    return { status: input.blocked ? 'blocked' : 'no_limit', remaining: null, utilisationPct: null };
  const limit = units(input.limit);
  const exposure = units(input.exposure);
  const tolerance = (limit * units(input.tolerancePct ?? '0')) / (100n * SCALE);
  const remaining = limit + tolerance - exposure;
  const pct = limit === 0n ? null : Number((exposure * 1000n) / limit) / 10;
  const status: CreditStatus = input.blocked
    ? 'blocked'
    : exposure <= limit
      ? 'ok'
      : exposure <= limit + tolerance
        ? 'within_tolerance'
        : 'over_limit';
  return { status, remaining: text(remaining), utilisationPct: pct };
}

// =============================================================================================================
// Credit monitor (the exposure monitor of credit-management.md §7)
export interface CreditCustomer {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  riskClass: RiskClass;
  limit: string | null;
  tolerancePct: string | null;
  limitValidTo: string | null;
  currency: string;
  exposure: string;
  remaining: string | null;
  utilisationPct: number | null;
  status: CreditStatus;
  blockReason: string | null;
}
export interface CreditMonitor {
  today: string;
  customers: CreditCustomer[];
  pending: { limitRequests: number; exceptions: number; proposals: number };
}

export async function loadCreditMonitor(actor: Actor, companyId: string): Promise<CreditMonitor> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const p = PARTY('p');
    const r = await c.query(
      `select p.id, p.code, ${p.en} as name_en, ${p.ar} as name_ar, pr.status as role_status, pr.blocks, pr.block_reason,
              cl.amount::text as limit_amount, cl.tolerance_pct::text, cl.valid_to::text as valid_to,
              coalesce(cl.currency, 'SAR')::text as currency,
              coalesce(cr.risk_class, 'unrated') as risk_class,
              credit.exposure($1, p.id, $2::date, coalesce(cl.currency, 'SAR')) as ex
         from masterdata.party_role pr
         join masterdata.party p on p.company_id = pr.company_id and p.id = pr.party_id
         left join masterdata.credit_limit cl on cl.company_id = pr.company_id and cl.party_role_id = pr.id and cl.active
              and cl.valid_from <= $2::date and $2::date <= coalesce(cl.valid_to, 'infinity')
         left join credit.current_rating cr on cr.company_id = pr.company_id and cr.customer_id = p.id
        where pr.company_id = $1 and pr.role = 'customer' and pr.active and p.active
        order by 3`,
      [companyId, today],
    );
    const customers: CreditCustomer[] = [];
    for (const x of r.rows) {
      const ex = x.ex as { total?: string };
      const exposure = str(ex.total ?? '0');
      const blocked = x.role_status === 'blocked' || (Array.isArray(x.blocks) && x.blocks.length > 0);
      const limit = s(x.limit_amount);
      // A customer with no limit and nothing owed is not part of the monitor.
      if (limit === null && units(exposure) === 0n && !blocked) continue;
      const k = creditStatus({ blocked, limit, tolerancePct: s(x.tolerance_pct), exposure });
      customers.push({
        id: str(x.id),
        code: str(x.code),
        nameEn: str(x.name_en),
        nameAr: str(x.name_ar ?? x.name_en),
        riskClass: str(x.risk_class) as RiskClass,
        limit,
        tolerancePct: s(x.tolerance_pct),
        limitValidTo: s(x.valid_to),
        currency: str(x.currency),
        exposure,
        remaining: k.remaining,
        utilisationPct: k.utilisationPct,
        status: k.status,
        blockReason: s(x.block_reason),
      });
    }
    const n = await c.query(
      `select (select count(*) from credit.limit_request where company_id = $1 and active and status = 'submitted') as r,
              (select count(*) from credit.exception where company_id = $1 and active and status = 'requested') as e,
              (select count(*) from credit.block_proposal where company_id = $1 and active and status = 'open') as b`,
      [companyId],
    );
    const row = n.rows[0] ?? {};
    return {
      today,
      customers,
      pending: { limitRequests: num(row.r), exceptions: num(row.e), proposals: num(row.b) },
    };
  });
}

// =============================================================================================================
// Credit position of one customer (§7 "Credit position")
export interface LimitRequestRow {
  id: string;
  number: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  type: 'new' | 'increase' | 'decrease' | 'temporary' | 'review';
  amount: string;
  currency: string;
  validFrom: string;
  validTo: string | null;
  reason: string;
  status: 'draft' | 'submitted' | 'approved' | 'rejected' | 'withdrawn';
  currentLimit: string | null;
  exposure: string | null;
  requestedBy: string;
  decisionNote: string | null;
}
export interface ExceptionRow {
  id: string;
  number: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  kind: 'document' | 'standing' | 'block_release';
  requested: string;
  approved: string | null;
  used: string;
  currency: string;
  expiresOn: string | null;
  status: 'requested' | 'approved' | 'rejected' | 'used' | 'expired' | 'cancelled';
  reason: string;
  requestedBy: string;
  createdAt: string;
  decisionNote: string | null;
}
export interface BlockProposalRow {
  id: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  status: 'open' | 'confirmed' | 'dismissed' | 'expired';
  purposes: string[];
  evidence: Record<string, unknown>;
  proposedOn: string;
  byRule: boolean;
  reason: string | null;
}

const LIMIT_REQUESTS = (where: string) => {
  const p = PARTY('p');
  return `select q.id, q.number, q.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, q.type,
                 q.requested_amount::text as amount, q.currency::text, q.valid_from::text, q.valid_to::text, q.reason, q.status,
                 q.snapshot->>'limit' as current_limit, q.snapshot->>'exposure' as exposure, q.requested_by::text, q.decision_note
            from credit.limit_request q join masterdata.party p on p.company_id = q.company_id and p.id = q.customer_id
           where q.company_id = $1 and q.active ${where} order by q.created_at desc limit 200`;
};
const limitRequest = (x: Record<string, unknown>): LimitRequestRow => ({
  id: str(x.id),
  number: str(x.number),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  type: str(x.type) as LimitRequestRow['type'],
  amount: str(x.amount),
  currency: str(x.currency),
  validFrom: str(x.valid_from),
  validTo: s(x.valid_to),
  reason: str(x.reason),
  status: str(x.status) as LimitRequestRow['status'],
  currentLimit: s(x.current_limit),
  exposure: s(x.exposure),
  requestedBy: str(x.requested_by),
  decisionNote: s(x.decision_note),
});
const EXCEPTIONS = (where: string) => {
  const p = PARTY('p');
  return `select e.id, e.number, e.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, e.kind,
                 e.requested_amount::text as requested, e.approved_amount::text as approved, e.used_amount::text as used,
                 e.currency::text, e.expires_on::text, e.status, e.reason, e.requested_by::text, e.created_at::text, e.decision_note
            from credit.exception e join masterdata.party p on p.company_id = e.company_id and p.id = e.customer_id
           where e.company_id = $1 and e.active ${where} order by e.created_at desc limit 200`;
};
const exception = (x: Record<string, unknown>): ExceptionRow => ({
  id: str(x.id),
  number: str(x.number),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  kind: str(x.kind) as ExceptionRow['kind'],
  requested: str(x.requested),
  approved: s(x.approved),
  used: str(x.used),
  currency: str(x.currency),
  expiresOn: s(x.expires_on),
  status: str(x.status) as ExceptionRow['status'],
  reason: str(x.reason),
  requestedBy: str(x.requested_by),
  createdAt: str(x.created_at).slice(0, 10),
  decisionNote: s(x.decision_note),
});
const PROPOSALS = (where: string) => {
  const p = PARTY('p');
  return `select b.id, b.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, b.status, b.purposes, b.evidence,
                 b.proposed_on::text, (b.rule_id is not null) as by_rule, b.reason
            from credit.block_proposal b join masterdata.party p on p.company_id = b.company_id and p.id = b.customer_id
           where b.company_id = $1 and b.active ${where} order by b.created_at desc limit 200`;
};
const proposal = (x: Record<string, unknown>): BlockProposalRow => ({
  id: str(x.id),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  status: str(x.status) as BlockProposalRow['status'],
  purposes: (x.purposes as string[]) ?? [],
  evidence: (x.evidence as Record<string, unknown>) ?? {},
  proposedOn: str(x.proposed_on),
  byRule: x.by_rule === true,
  reason: s(x.reason),
});

export interface CreditApprovals {
  userId: string;
  limitRequests: LimitRequestRow[];
  exceptions: ExceptionRow[];
  proposals: BlockProposalRow[];
}

/** The three worklists: limit requests, exceptions and block proposals (the open ones first, then recent history). */
export async function loadCreditApprovals(actor: Actor, companyId: string): Promise<CreditApprovals> {
  return run(actor, companyId, async (c) => {
    const [a, b, d] = await Promise.all([
      c.query(LIMIT_REQUESTS(''), [companyId]),
      c.query(EXCEPTIONS(''), [companyId]),
      c.query(PROPOSALS(''), [companyId]),
    ]);
    return {
      userId: actor.userId,
      limitRequests: a.rows.map(limitRequest),
      exceptions: b.rows.map(exception),
      proposals: d.rows.map(proposal),
    };
  });
}

export interface CreditPosition {
  today: string;
  userId: string;
  customer: CreditCustomer;
  components: {
    openInvoices: string;
    advances: string;
    disputed: string;
    cover: string;
    unbilledWork: string;
    postDatedCheques: string;
    total: string;
    counted: Record<string, boolean>;
    rates: Record<string, string>;
  };
  covers: {
    id: string;
    kind: string;
    amount: string;
    currency: string;
    validTo: string;
    issuer: string | null;
  }[];
  ratingNote: string | null;
  analystRating: number | null;
  limitRequests: LimitRequestRow[];
  exceptions: ExceptionRow[];
  proposals: BlockProposalRow[];
  checks: {
    id: string;
    documentType: string;
    documentKey: string;
    amount: string;
    currency: string;
    result: CreditStatus;
    checkedOn: string;
  }[];
}

export async function loadCreditPosition(
  actor: Actor,
  companyId: string,
  customerId: string,
): Promise<CreditPosition | null> {
  const monitor = await loadCreditMonitor(actor, companyId);
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    // The customer may have no limit and nothing owed, so it is read on its own.
    const who = await c.query(
      `select p.id, p.code, ${p.en} as name_en, ${p.ar} as name_ar, pr.status as role_status, pr.blocks, pr.block_reason,
              cl.amount::text as limit_amount, cl.tolerance_pct::text, cl.valid_to::text as valid_to,
              coalesce(cl.currency, 'SAR')::text as currency, coalesce(cr.risk_class, 'unrated') as risk_class,
              cr.analyst_rating, null::text as note,
              credit.exposure($1, p.id, $2::date, coalesce(cl.currency, 'SAR')) as ex
         from masterdata.party_role pr
         join masterdata.party p on p.company_id = pr.company_id and p.id = pr.party_id
         left join masterdata.credit_limit cl on cl.company_id = pr.company_id and cl.party_role_id = pr.id and cl.active
              and cl.valid_from <= $2::date and $2::date <= coalesce(cl.valid_to, 'infinity')
         left join credit.current_rating cr on cr.company_id = pr.company_id and cr.customer_id = p.id
        where pr.company_id = $1 and pr.role = 'customer' and pr.active and p.id = $3`,
      [companyId, monitor.today, customerId],
    );
    const x = who.rows[0];
    if (!x) return null;
    const ex = x.ex as Record<string, unknown>;
    const exposure = str(ex.total ?? '0');
    const blocked = x.role_status === 'blocked' || (Array.isArray(x.blocks) && x.blocks.length > 0);
    const limit = s(x.limit_amount);
    const k = creditStatus({ blocked, limit, tolerancePct: s(x.tolerance_pct), exposure });
    const [cov, lr, ex2, bp, ck] = await Promise.all([
      c.query(
        `select id, kind, amount::text, currency::text, valid_to::text, issuer from credit.cover
          where company_id = $1 and customer_id = $2 and active and valid_to >= $3::date order by valid_to`,
        [companyId, customerId, monitor.today],
      ),
      c.query(LIMIT_REQUESTS('and q.customer_id = $2').replace('limit 200', 'limit 20'), [
        companyId,
        customerId,
      ]),
      c.query(EXCEPTIONS('and e.customer_id = $2').replace('limit 200', 'limit 20'), [companyId, customerId]),
      c.query(PROPOSALS('and b.customer_id = $2').replace('limit 200', 'limit 20'), [companyId, customerId]),
      c.query(
        `select id, document_type, document_key, amount::text, currency::text, result, checked_on::text
           from credit.check_log where company_id = $1 and customer_id = $2 and active and not superseded
          order by created_at desc limit 10`,
        [companyId, customerId],
      ),
    ]);
    return {
      today: monitor.today,
      userId: actor.userId,
      customer: {
        id: str(x.id),
        code: str(x.code),
        nameEn: str(x.name_en),
        nameAr: str(x.name_ar ?? x.name_en),
        riskClass: str(x.risk_class) as RiskClass,
        limit,
        tolerancePct: s(x.tolerance_pct),
        limitValidTo: s(x.valid_to),
        currency: str(x.currency),
        exposure,
        remaining: k.remaining,
        utilisationPct: k.utilisationPct,
        status: k.status,
        blockReason: s(x.block_reason),
      },
      components: {
        openInvoices: str(ex.open_invoices),
        advances: str(ex.advances),
        disputed: str(ex.disputed),
        cover: str(ex.cover),
        unbilledWork: str(ex.unbilled_work),
        postDatedCheques: str(ex.post_dated_cheques),
        total: exposure,
        counted: (ex.counted as Record<string, boolean>) ?? {},
        rates: (ex.rates as Record<string, string>) ?? {},
      },
      covers: cov.rows.map((v) => ({
        id: str(v.id),
        kind: str(v.kind),
        amount: str(v.amount),
        currency: str(v.currency),
        validTo: str(v.valid_to),
        issuer: s(v.issuer),
      })),
      ratingNote: null,
      analystRating:
        x.analyst_rating === null || x.analyst_rating === undefined ? null : num(x.analyst_rating),
      limitRequests: lr.rows.map(limitRequest),
      exceptions: ex2.rows.map(exception),
      proposals: bp.rows.map(proposal),
      checks: ck.rows.map((v) => ({
        id: str(v.id),
        documentType: str(v.document_type),
        documentKey: str(v.document_key),
        amount: str(v.amount),
        currency: str(v.currency),
        result: str(v.result) as CreditStatus,
        checkedOn: str(v.checked_on),
      })),
    };
  });
}

// =============================================================================================================
// Collections (collections-and-disputes.md §7)
export interface OverdueByCurrency {
  currency: string;
  overdue: string;
  disputed: string;
  collectable: string;
}
export interface AccountRow {
  id: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  code: string;
  state: 'active' | 'clear' | 'referred' | 'on_hold';
  riskClass: RiskClass;
  strategyEn: string | null;
  strategyAr: string | null;
  collectorId: string | null;
  collectorEn: string | null;
  collectorAr: string | null;
  overdue: OverdueByCurrency[];
  oldestDays: number;
  priority: string;
  priorityReason: string | null;
  lastContactAt: string | null;
  nextAction: string | null;
  nextActionOn: string | null;
  doNotChaseBefore: string | null;
  referredTo: string | null;
}
export interface CollectionsWorkspace {
  today: string;
  userId: string;
  accounts: AccountRow[];
  openActions: number;
  actionsDueToday: number;
  promisesDue: number;
  lateDisputes: number;
  overdueTotal: OverdueByCurrency[];
}

/** Overdue totals per currency, read from the read model (`collections.overdue_on`), never added across currencies. */
async function overdueTotals(c: Q, today: string, companyId: string, customerId?: string) {
  const r = await c.query(
    `select o.customer_id, o.currency::text, sum(o.outstanding)::text as overdue, sum(o.disputed)::text as disputed,
            sum(o.collectable)::text as collectable
       from collections.overdue_on($2::date) o
      where o.company_id = $1 and ($3::uuid is null or o.customer_id = $3)
      group by o.customer_id, o.currency order by 2`,
    [companyId, today, customerId ?? null],
  );
  return r.rows.map((x) => ({
    customerId: str(x.customer_id),
    currency: str(x.currency),
    overdue: str(x.overdue),
    disputed: str(x.disputed),
    collectable: str(x.collectable),
  }));
}

const account = (x: Record<string, unknown>, overdue: OverdueByCurrency[]): AccountRow => ({
  id: str(x.id),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  code: str(x.code),
  state: str(x.state) as AccountRow['state'],
  riskClass: str(x.risk_class) as RiskClass,
  strategyEn: s(x.strategy_en),
  strategyAr: s(x.strategy_ar),
  collectorId: s(x.collector_id),
  collectorEn: s(x.collector_en),
  collectorAr: s(x.collector_ar),
  overdue,
  oldestDays: num(x.oldest_days),
  priority: str(x.priority),
  priorityReason: s(x.priority_reason),
  lastContactAt: s(x.last_contact_at)?.slice(0, 10) ?? null,
  nextAction: s(x.next_action),
  nextActionOn: s(x.next_action_on),
  doNotChaseBefore: s(x.do_not_chase_before),
  referredTo: s(x.referred_to),
});
const ACCOUNTS = (where: string) => {
  const p = PARTY('p');
  const u = USER('u');
  return `select a.id, a.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, p.code, a.state,
                 coalesce(cr.risk_class, 'unrated') as risk_class, st.name_en as strategy_en, st.name_ar as strategy_ar,
                 a.collector_id::text, ${u.en} as collector_en, ${u.ar} as collector_ar, a.oldest_days, a.priority::text,
                 a.priority_reason, a.last_contact_at::text, a.next_action, a.next_action_on::text, a.do_not_chase_before::text,
                 a.referred_to
            from collections.account a
            join masterdata.party p on p.company_id = a.company_id and p.id = a.customer_id
            left join credit.current_rating cr on cr.company_id = a.company_id and cr.customer_id = a.customer_id
            left join collections.strategy st on st.company_id = a.company_id and st.id = a.strategy_id
            left join core.app_user u on u.id = a.collector_id
           where a.company_id = $1 and a.active ${where}`;
};

export async function loadCollections(actor: Actor, companyId: string): Promise<CollectionsWorkspace> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const [rows, totals, n] = await Promise.all([
      c.query(`${ACCOUNTS("and a.state <> 'clear'")} order by a.priority desc, p.code limit 500`, [
        companyId,
      ]),
      overdueTotals(c, today, companyId),
      c.query(
        `select (select count(*) from collections.action where company_id = $1 and active and state = 'open') as open_actions,
                (select count(*) from collections.action where company_id = $1 and active and state = 'open' and due_on <= $2::date) as due_today,
                (select count(*) from collections.promise_line where company_id = $1 and active and state = 'open' and due_on <= $2::date) as promises_due,
                (select count(*) from collections.dispute_case where company_id = $1 and active and state <> 'closed' and late) as late_disputes`,
        [companyId, today],
      ),
    ]);
    const by = new Map<string, OverdueByCurrency[]>();
    const sum = new Map<string, { overdue: bigint; disputed: bigint; collectable: bigint }>();
    for (const t of totals) {
      const { customerId, ...o } = t;
      by.set(customerId, [...(by.get(customerId) ?? []), o]);
      const acc = sum.get(t.currency) ?? { overdue: 0n, disputed: 0n, collectable: 0n };
      sum.set(t.currency, {
        overdue: acc.overdue + units(t.overdue),
        disputed: acc.disputed + units(t.disputed),
        collectable: acc.collectable + units(t.collectable),
      });
    }
    const row = n.rows[0] ?? {};
    return {
      today,
      userId: actor.userId,
      accounts: rows.rows.map((x) => account(x, by.get(str(x.customer_id)) ?? [])),
      openActions: num(row.open_actions),
      actionsDueToday: num(row.due_today),
      promisesDue: num(row.promises_due),
      lateDisputes: num(row.late_disputes),
      overdueTotal: [...sum.entries()].map(([currency, v]) => ({
        currency,
        overdue: text(v.overdue),
        disputed: text(v.disputed),
        collectable: text(v.collectable),
      })),
    };
  });
}

export interface OverdueInvoice {
  id: string;
  number: string;
  currency: string;
  dueDate: string;
  daysPastDue: number;
  outstanding: string;
  disputed: string;
  collectable: string;
}
export interface PromiseRow {
  id: string;
  number: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  recordedOn: string;
  promisedBy: string | null;
  state: 'open' | 'kept' | 'partly_kept' | 'broken' | 'cancelled';
  lines: { dueOn: string; amount: string; received: string; currency: string; state: string }[];
}
export interface DisputeRow {
  id: string;
  number: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  reasonCode: string;
  reasonEn: string;
  reasonAr: string;
  description: string;
  dueOn: string;
  state: 'open' | 'in_review' | 'awaiting_customer' | 'resolved' | 'closed';
  late: boolean;
  ownerEn: string | null;
  ownerAr: string | null;
  disputed: { currency: string; amount: string }[];
  lineCount: number;
  pendingLines: number;
}
export interface ContactRow {
  id: string;
  channel: string;
  happenedAt: string;
  summary: string;
  outcomeEn: string | null;
  outcomeAr: string | null;
  nextActionOn: string | null;
}
export interface ActionRow {
  id: string;
  kind: 'call_task' | 'escalation' | 'proposal' | 'review';
  dueOn: string;
  state: 'open' | 'done' | 'skipped';
  note: string | null;
}
export interface Option {
  code: string;
  en: string;
  ar: string;
}
export interface CollectionAccountPage {
  today: string;
  userId: string;
  customerId: string;
  customerEn: string;
  customerAr: string;
  account: AccountRow | null;
  overdue: OverdueByCurrency[];
  invoices: OverdueInvoice[];
  contacts: ContactRow[];
  actions: ActionRow[];
  promises: PromiseRow[];
  disputes: DisputeRow[];
  outcomes: Option[];
  reasons: Option[];
  collectors: { id: string; en: string; ar: string }[];
}

const options = (rows: Record<string, unknown>[]): Option[] =>
  rows.map((x) => ({ code: str(x.code), en: str(x.name_en), ar: str(x.name_ar ?? x.name_en) }));

const PROMISES = (where: string) => {
  const p = PARTY('p');
  return `select q.id, q.number, q.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, q.recorded_on::text, q.promised_by, q.state,
                 coalesce((select jsonb_agg(jsonb_build_object('dueOn', l.due_on, 'amount', l.amount::text, 'received', l.received_amount::text,
                           'currency', l.currency, 'state', l.state) order by l.due_on)
                             from collections.promise_line l where l.company_id = q.company_id and l.promise_id = q.id and l.active), '[]'::jsonb) as lines
            from collections.promise q join masterdata.party p on p.company_id = q.company_id and p.id = q.customer_id
           where q.company_id = $1 and q.active ${where} order by q.created_at desc limit 200`;
};
const promise = (x: Record<string, unknown>): PromiseRow => ({
  id: str(x.id),
  number: str(x.number),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  recordedOn: str(x.recorded_on),
  promisedBy: s(x.promised_by),
  state: str(x.state) as PromiseRow['state'],
  lines: ((x.lines as Record<string, unknown>[]) ?? []).map((l) => ({
    dueOn: str(l.dueOn).slice(0, 10),
    amount: str(l.amount),
    received: str(l.received),
    currency: str(l.currency),
    state: str(l.state),
  })),
});
const DISPUTES = (where: string) => {
  const p = PARTY('p');
  const u = USER('u');
  return `select d.id, d.number, d.customer_id, ${p.en} as customer_en, ${p.ar} as customer_ar, d.reason_code,
                 coalesce(r.name_en, d.reason_code) as reason_en, coalesce(r.name_ar, r.name_en, d.reason_code) as reason_ar,
                 d.description, d.due_on::text, d.state, d.late, ${u.en} as owner_en, ${u.ar} as owner_ar,
                 coalesce((select jsonb_agg(jsonb_build_object('currency', g.currency, 'amount', g.amount::text))
                             from (select l.currency, sum(l.disputed_amount) as amount from collections.dispute_line l
                                    where l.company_id = d.company_id and l.case_id = d.id and l.active group by l.currency) g), '[]'::jsonb) as disputed,
                 (select count(*) from collections.dispute_line l where l.company_id = d.company_id and l.case_id = d.id and l.active) as line_count,
                 (select count(*) from collections.dispute_line l where l.company_id = d.company_id and l.case_id = d.id and l.active and l.outcome = 'pending') as pending_lines
            from collections.dispute_case d
            join masterdata.party p on p.company_id = d.company_id and p.id = d.customer_id
            left join collections.dispute_reason r on r.company_id = d.company_id and r.code = d.reason_code
            left join core.app_user u on u.id = d.owner_id
           where d.company_id = $1 and d.active ${where} order by d.created_at desc limit 200`;
};
const dispute = (x: Record<string, unknown>): DisputeRow => ({
  id: str(x.id),
  number: str(x.number),
  customerId: str(x.customer_id),
  customerEn: str(x.customer_en),
  customerAr: str(x.customer_ar ?? x.customer_en),
  reasonCode: str(x.reason_code),
  reasonEn: str(x.reason_en),
  reasonAr: str(x.reason_ar),
  description: str(x.description),
  dueOn: str(x.due_on),
  state: str(x.state) as DisputeRow['state'],
  late: x.late === true,
  ownerEn: s(x.owner_en),
  ownerAr: s(x.owner_ar),
  disputed: ((x.disputed as Record<string, unknown>[]) ?? []).map((g) => ({
    currency: str(g.currency),
    amount: str(g.amount),
  })),
  lineCount: num(x.line_count),
  pendingLines: num(x.pending_lines),
});

export async function loadCollectionAccount(
  actor: Actor,
  companyId: string,
  customerId: string,
): Promise<CollectionAccountPage | null> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const p = PARTY('p');
    const who = await c.query(
      `select p.id, ${p.en} as name_en, ${p.ar} as name_ar from masterdata.party p where p.company_id = $1 and p.id = $2`,
      [companyId, customerId],
    );
    const w = who.rows[0];
    if (!w) return null;
    const [acc, tot, inv, con, act, pro, dis, out, rea, col] = await Promise.all([
      c.query(`${ACCOUNTS('and a.customer_id = $2')} limit 1`, [companyId, customerId]),
      overdueTotals(c, today, companyId, customerId),
      c.query(
        `select o.invoice_id, o.number, o.currency::text, o.due_date::text, o.days_past_due, o.outstanding::text, o.disputed::text, o.collectable::text
           from collections.overdue_on($3::date) o where o.company_id = $1 and o.customer_id = $2 order by o.due_date`,
        [companyId, customerId, today],
      ),
      c.query(
        `select k.id, k.channel, k.happened_at::text, k.summary, k.next_action_on::text, oc.name_en as outcome_en, oc.name_ar as outcome_ar
           from collections.contact k left join collections.outcome_code oc on oc.company_id = k.company_id and oc.code = k.outcome_code
          where k.company_id = $1 and k.customer_id = $2 and k.active order by k.happened_at desc limit 30`,
        [companyId, customerId],
      ),
      c.query(
        `select a.id, a.kind, a.due_on::text, a.state, a.note from collections.action a
           join collections.account x on x.company_id = a.company_id and x.id = a.account_id
          where a.company_id = $1 and x.customer_id = $2 and a.active and a.state = 'open' order by a.due_on`,
        [companyId, customerId],
      ),
      c.query(PROMISES('and q.customer_id = $2'), [companyId, customerId]),
      c.query(DISPUTES('and d.customer_id = $2'), [companyId, customerId]),
      c.query(
        `select code, name_en, name_ar from collections.outcome_code where company_id = $1 and active order by code`,
        [companyId],
      ),
      c.query(
        `select code, name_en, name_ar from collections.dispute_reason where company_id = $1 and active order by code`,
        [companyId],
      ),
      c.query(
        `select distinct u.id::text, ${USER('u').en} as en, ${USER('u').ar} as ar
           from core.membership m join core.app_user u on u.id = m.user_id
          where m.company_id = $1 and m.status = 'active' order by 2`,
        [companyId],
      ),
    ]);
    return {
      today,
      userId: actor.userId,
      customerId,
      customerEn: str(w.name_en),
      customerAr: str(w.name_ar ?? w.name_en),
      account: acc.rows[0]
        ? account(
            acc.rows[0],
            tot.map(({ customerId: _c, ...o }) => o),
          )
        : null,
      overdue: tot.map(({ customerId: _c, ...o }) => o),
      invoices: inv.rows.map((x) => ({
        id: str(x.invoice_id),
        number: str(x.number),
        currency: str(x.currency),
        dueDate: str(x.due_date),
        daysPastDue: num(x.days_past_due),
        outstanding: str(x.outstanding),
        disputed: str(x.disputed),
        collectable: str(x.collectable),
      })),
      contacts: con.rows.map((x) => ({
        id: str(x.id),
        channel: str(x.channel),
        happenedAt: str(x.happened_at).slice(0, 10),
        summary: str(x.summary),
        outcomeEn: s(x.outcome_en),
        outcomeAr: s(x.outcome_ar),
        nextActionOn: s(x.next_action_on),
      })),
      actions: act.rows.map((x) => ({
        id: str(x.id),
        kind: str(x.kind) as ActionRow['kind'],
        dueOn: str(x.due_on),
        state: str(x.state) as ActionRow['state'],
        note: s(x.note),
      })),
      promises: pro.rows.map(promise),
      disputes: dis.rows.map(dispute),
      outcomes: options(out.rows),
      reasons: options(rea.rows),
      collectors: col.rows.map((x) => ({ id: str(x.id), en: str(x.en), ar: str(x.ar ?? x.en) })),
    };
  });
}

export async function loadPromises(
  actor: Actor,
  companyId: string,
): Promise<{ today: string; promises: PromiseRow[] }> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const r = await c.query(PROMISES(''), [companyId]);
    return { today, promises: r.rows.map(promise) };
  });
}

export interface DisputeLineRow {
  id: string;
  invoiceId: string;
  invoiceNumber: string;
  currency: string;
  disputed: string;
  outcome: 'pending' | 'accepted' | 'partly_accepted' | 'rejected' | 'withdrawn';
  accepted: string;
  rejected: string;
  withdrawn: string;
  creditNoteId: string | null;
  creditNoteNumber: string | null;
  note: string | null;
  creditNotes: { id: string; number: string; total: string }[];
}
export interface DisputeMessageRow {
  id: string;
  direction: 'to_customer' | 'from_customer' | 'internal';
  body: string;
  sentAt: string;
}
export interface DisputeList {
  today: string;
  disputes: DisputeRow[];
}
export interface DisputeCase {
  today: string;
  dispute: DisputeRow;
  lines: DisputeLineRow[];
  messages: DisputeMessageRow[];
  rootCauses: Option[];
  rootCauseCode: string | null;
}

export async function loadDisputes(actor: Actor, companyId: string): Promise<DisputeList> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const r = await c.query(DISPUTES(''), [companyId]);
    return { today, disputes: r.rows.map(dispute) };
  });
}

export async function loadDisputeCase(
  actor: Actor,
  companyId: string,
  id: string,
): Promise<DisputeCase | null> {
  return run(actor, companyId, async (c) => {
    const today = str((await c.query(`select core.business_date()::text as d`)).rows[0]?.d);
    const d = await c.query(DISPUTES('and d.id = $2'), [companyId, id]);
    if (!d.rows[0]) return null;
    const [l, m, rc, root] = await Promise.all([
      c.query(
        `select l.id, l.invoice_id, i.number as invoice_number, l.currency::text, l.disputed_amount::text as disputed, l.outcome,
                l.accepted_amount::text as accepted, l.rejected_amount::text as rejected, l.withdrawn_amount::text as withdrawn,
                l.credit_note_id, cn.number as credit_note_number, l.resolution_note,
                coalesce((select jsonb_agg(jsonb_build_object('id', k.id, 'number', k.number, 'total', k.total::text) order by k.number)
                            from ar.invoice k where k.company_id = l.company_id and k.original_invoice_id = l.invoice_id
                             and k.kind = 'credit_note' and k.status <> 'cancelled'), '[]'::jsonb) as credit_notes
           from collections.dispute_line l join ar.invoice i on i.company_id = l.company_id and i.id = l.invoice_id
           left join ar.invoice cn on cn.company_id = l.company_id and cn.id = l.credit_note_id
          where l.company_id = $1 and l.case_id = $2 and l.active order by i.number`,
        [companyId, id],
      ),
      c.query(
        `select id, direction, body, sent_at::text from collections.dispute_message
          where company_id = $1 and case_id = $2 and active order by sent_at`,
        [companyId, id],
      ),
      c.query(
        `select code, name_en, name_ar from collections.root_cause where company_id = $1 and active order by code`,
        [companyId],
      ),
      c.query(`select root_cause_code from collections.dispute_case where company_id = $1 and id = $2`, [
        companyId,
        id,
      ]),
    ]);
    return {
      today,
      dispute: dispute(d.rows[0]),
      lines: l.rows.map((x) => ({
        id: str(x.id),
        invoiceId: str(x.invoice_id),
        invoiceNumber: str(x.invoice_number),
        currency: str(x.currency),
        disputed: str(x.disputed),
        outcome: str(x.outcome) as DisputeLineRow['outcome'],
        accepted: str(x.accepted),
        rejected: str(x.rejected),
        withdrawn: str(x.withdrawn),
        creditNoteId: s(x.credit_note_id),
        creditNoteNumber: s(x.credit_note_number),
        note: s(x.resolution_note),
        creditNotes: ((x.credit_notes as Record<string, unknown>[]) ?? []).map((k) => ({
          id: str(k.id),
          number: str(k.number),
          total: str(k.total),
        })),
      })),
      messages: m.rows.map((x) => ({
        id: str(x.id),
        direction: str(x.direction) as DisputeMessageRow['direction'],
        body: str(x.body),
        sentAt: str(x.sent_at).slice(0, 10),
      })),
      rootCauses: options(rc.rows),
      rootCauseCode: s(root.rows[0]?.root_cause_code),
    };
  });
}
 track-a-finance


// ---------------------------------------------------------------------------------------------------------------
// Currency revaluation (general-ledger.md §3.6 rule 3): the runs, what each carried and moved, and whether the
// reversal has been posted.
export interface RevaluationLineRow {
  id: string;
  accountCode: string;
  accountEn: string;
  accountAr: string;
  partyEn: string | null;
  partyAr: string | null;
  currency: string;
  balanceTx: string;
  carriedBase: string;
  rate: string;
  rateKind: string;
  revaluedBase: string;
  difference: string;
}
export interface RevaluationRunRow {
  id: string;
  asOf: string;
  reversalDate: string;
  state: 'posted' | 'reversed';
  totalDifference: string;
  rateType: string;
  memo: string | null;
  pendingReversals: number;
  lines: RevaluationLineRow[];
}
export interface RevaluationPage {
  today: string;
  base: string;
  canRun: boolean;
  runs: RevaluationRunRow[];
}

export async function loadRevaluations(actor: Actor, companyId: string): Promise<RevaluationPage> {
  return run(actor, companyId, async (c) => {
    const head = (
      await c.query(
        `select core.business_date()::text as today,
                (select base_currency::text from core.company where id = $1) as base,
                core.has_permission($1, 'ledger.revaluation.create') as can_run`,
        [companyId],
      )
    ).rows[0];
    const runs = (
      await c.query(
        `select r.id, r.as_of::text, r.reversal_date::text, r.state, r.total_difference::text, r.rate_type, r.memo,
                (select count(*) from ledger.revaluation_entry e where e.run_id = r.id and e.reversal_entry_id is null)::int as pending
           from ledger.revaluation_run r where r.company_id = $1 and r.active order by r.as_of desc limit 24`,
        [companyId],
      )
    ).rows;
    const party = PARTY('p');
    const lines = runs.length
      ? (
          await c.query(
            `select l.id, l.run_id, a.code, a.name_en, a.name_ar, ${party.en} as party_en, ${party.ar} as party_ar,
                    l.currency::text, l.balance_tx::text, l.carried_base::text, l.rate::text, l.rate_kind,
                    l.revalued_base::text, l.difference::text
               from ledger.revaluation_line l
               join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
               left join masterdata.party p on p.company_id = l.company_id and p.id = l.party_id
              where l.company_id = $1 and l.run_id = any($2::uuid[]) order by a.code, l.currency, l.created_at`,
            [companyId, runs.map((r) => r.id)],
          )
        ).rows
      : [];
    return {
      today: str(head?.today),
      base: str(head?.base),
      canRun: head?.can_run === true,
      runs: runs.map((r) => ({
        id: str(r.id),
        asOf: str(r.as_of),
        reversalDate: str(r.reversal_date),
        state: r.state === 'reversed' ? ('reversed' as const) : ('posted' as const),
        totalDifference: str(r.total_difference),
        rateType: str(r.rate_type),
        memo: s(r.memo),
        pendingReversals: num(r.pending),
        lines: lines
          .filter((l) => l.run_id === r.id)
          .map((l) => ({
            id: str(l.id),
            accountCode: str(l.code),
            accountEn: str(l.name_en),
            accountAr: str(l.name_ar),
            partyEn: s(l.party_en),
            partyAr: s(l.party_ar),
            currency: str(l.currency),
            balanceTx: str(l.balance_tx),
            carriedBase: str(l.carried_base),
            rate: str(l.rate),
            rateKind: str(l.rate_kind),
            revaluedBase: str(l.revalued_base),
            difference: str(l.difference),
          })),
      })),
    };
  });
}
 main
