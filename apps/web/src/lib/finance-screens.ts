import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the part-12 finance screens: payables, cheques and guarantees, custody and claims, budgets, fixed assets,
// statements and the close. Every read runs with the caller's rights (row-level security); plain data only, amounts
// are decimal strings, never numbers. Writes are commands in the page actions, never here.
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => fn(c as unknown as Q));
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const str = (v: unknown) => String(v ?? '');
const dt = (v: unknown) => (v instanceof Date ? v.toISOString().slice(0, 10) : (s(v)?.slice(0, 10) ?? null));
const bool = (v: unknown) => v === true;

/** A party's display name in both languages (organisation name, or the parts of a person's name). */
const PARTY = (alias: string) => ({
  en: `coalesce(${alias}.name_en, nullif(btrim(concat_ws(' ', ${alias}.first_name_en, ${alias}.family_name_en)), ''), ${alias}.code)`,
  ar: `coalesce(${alias}.name_ar, nullif(btrim(concat_ws(' ', ${alias}.first_name_ar, ${alias}.family_name_ar)), ''), ${alias}.name_en, ${alias}.code)`,
});

export interface Named {
  id: string;
  nameEn: string;
  nameAr: string;
}
const named = (x: Record<string, unknown>, id = 'id', en = 'name_en', ar = 'name_ar'): Named => ({
  id: str(x[id]),
  nameEn: str(x[en]),
  nameAr: str(x[ar] ?? x[en]),
});

/** The company's bank and cash accounts (a payment or a funding is made from one of them). */
async function bankAccounts(c: Q, companyId: string) {
  const r = await c.query(
    `select ledger_account_id as id, id as bank_id, code || ' · ' || name_en as name_en, code || ' · ' || name_ar as name_ar, currency::text
       from bank.account where company_id = $1 and active and state = 'active' order by (kind = 'cash'), code`,
    [companyId],
  );
  return r.rows.map((x) => ({ ...named(x), bankId: str(x.bank_id), currency: str(x.currency) }));
}
export type BankAccount = Awaited<ReturnType<typeof bankAccounts>>[number];

// =============================================================================================================
// Payables (payables.md §3.1, §3.3, §7)
export interface BillRow {
  id: string;
  number: string;
  kind: 'bill' | 'credit_note' | 'debit_note';
  supplierId: string;
  supplierEn: string;
  supplierAr: string;
  supplierInvoiceNo: string | null;
  invoiceDate: string;
  dueDate: string;
  currency: string;
  total: string;
  paid: string;
  status: 'draft' | 'approved' | 'partly_paid' | 'paid' | 'written_off' | 'cancelled';
}
export interface BillsPage {
  today: string;
  bills: BillRow[];
  banks: BankAccount[];
}

export async function loadBills(actor: Actor, companyId: string): Promise<BillsPage> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select b.id, b.number, b.kind, b.supplier_id, ${p.en} as supplier_en, ${p.ar} as supplier_ar, b.supplier_invoice_no,
              b.invoice_date::text, b.due_date::text, b.currency::text, b.total::text, b.status,
              coalesce((select sum(a.amount) from ap.allocation a where a.company_id = b.company_id and a.bill_id = b.id and a.active), 0)::text as paid
         from ap.bill b join masterdata.party p on p.company_id = b.company_id and p.id = b.supplier_id
        where b.company_id = $1 and b.active order by b.due_date desc, b.number desc limit 500`,
      [companyId],
    );
    const t = await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as today`);
    return {
      today: str(t.rows[0]?.today),
      bills: r.rows.map((x) => ({
        id: str(x.id),
        number: str(x.number),
        kind: x.kind as BillRow['kind'],
        supplierId: str(x.supplier_id),
        supplierEn: str(x.supplier_en),
        supplierAr: str(x.supplier_ar),
        supplierInvoiceNo: s(x.supplier_invoice_no),
        invoiceDate: str(x.invoice_date),
        dueDate: str(x.due_date),
        currency: str(x.currency),
        total: str(x.total),
        paid: str(x.paid),
        status: x.status as BillRow['status'],
      })),
      banks: await bankAccounts(c, companyId),
    };
  });
}

export interface BillDetail {
  bill: BillRow & { net: string; tax: string; memo: string | null; entryId: string | null };
  lines: {
    lineNo: number;
    description: string;
    accountEn: string;
    accountAr: string;
    quantity: string;
    unitPrice: string;
    net: string;
    taxCode: string;
    taxAmount: string;
  }[];
  payments: { paymentId: string; number: string; date: string; amount: string; status: string }[];
  banks: BankAccount[];
}

export async function loadBill(actor: Actor, companyId: string, id: string): Promise<BillDetail | null> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select b.id, b.number, b.kind, b.supplier_id, ${p.en} as supplier_en, ${p.ar} as supplier_ar, b.supplier_invoice_no,
              b.invoice_date::text, b.due_date::text, b.currency::text, b.total::text, b.net::text, b.tax::text, b.status, b.memo, b.entry_id,
              coalesce((select sum(a.amount) from ap.allocation a where a.company_id = b.company_id and a.bill_id = b.id and a.active), 0)::text as paid
         from ap.bill b join masterdata.party p on p.company_id = b.company_id and p.id = b.supplier_id
        where b.company_id = $1 and b.id = $2`,
      [companyId, id],
    );
    const x = r.rows[0];
    if (!x) return null;
    const lines = await c.query(
      `select l.line_no, l.description, a.name_en as account_en, a.name_ar as account_ar, l.quantity::text, l.unit_price::text,
              l.net::text, l.tax_code, l.tax_amount::text
         from ap.bill_line l join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
        where l.company_id = $1 and l.bill_id = $2 and l.active order by l.line_no`,
      [companyId, id],
    );
    const pays = await c.query(
      `select pm.id, pm.number, pm.payment_date::text, a.amount::text, pm.status
         from ap.allocation a join ap.payment pm on pm.company_id = a.company_id and pm.id = a.payment_id
        where a.company_id = $1 and a.bill_id = $2 and a.active order by pm.payment_date`,
      [companyId, id],
    );
    return {
      bill: {
        id: str(x.id),
        number: str(x.number),
        kind: x.kind as BillRow['kind'],
        supplierId: str(x.supplier_id),
        supplierEn: str(x.supplier_en),
        supplierAr: str(x.supplier_ar),
        supplierInvoiceNo: s(x.supplier_invoice_no),
        invoiceDate: str(x.invoice_date),
        dueDate: str(x.due_date),
        currency: str(x.currency),
        total: str(x.total),
        paid: str(x.paid),
        net: str(x.net),
        tax: str(x.tax),
        memo: s(x.memo),
        entryId: s(x.entry_id),
        status: x.status as BillRow['status'],
      },
      lines: lines.rows.map((l) => ({
        lineNo: Number(l.line_no),
        description: str(l.description),
        accountEn: str(l.account_en),
        accountAr: str(l.account_ar),
        quantity: str(l.quantity),
        unitPrice: str(l.unit_price),
        net: str(l.net),
        taxCode: str(l.tax_code),
        taxAmount: str(l.tax_amount),
      })),
      payments: pays.rows.map((y) => ({
        paymentId: str(y.id),
        number: str(y.number),
        date: str(y.payment_date),
        amount: str(y.amount),
        status: str(y.status),
      })),
      banks: await bankAccounts(c, companyId),
    };
  });
}

export interface PaymentRow {
  id: string;
  number: string;
  supplierEn: string;
  supplierAr: string;
  date: string;
  amount: string;
  currency: string;
  method: string;
  status: 'recorded' | 'reversed';
  reference: string | null;
}

export async function loadPayments(actor: Actor, companyId: string): Promise<PaymentRow[]> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select pm.id, pm.number, ${p.en} as supplier_en, ${p.ar} as supplier_ar, pm.payment_date::text, pm.amount::text,
              pm.currency::text, pm.method, pm.status, pm.reference
         from ap.payment pm join masterdata.party p on p.company_id = pm.company_id and p.id = pm.supplier_id
        where pm.company_id = $1 and pm.active order by pm.payment_date desc, pm.number desc limit 500`,
      [companyId],
    );
    return r.rows.map((x) => ({
      id: str(x.id),
      number: str(x.number),
      supplierEn: str(x.supplier_en),
      supplierAr: str(x.supplier_ar),
      date: str(x.payment_date),
      amount: str(x.amount),
      currency: str(x.currency),
      method: str(x.method),
      status: x.status as PaymentRow['status'],
      reference: s(x.reference),
    }));
  });
}

// =============================================================================================================
// Cheques and guarantees (cash-and-banks.md §3.5, §3.6)
export interface ChequeRow {
  id: string;
  number: string;
  supplierEn: string;
  supplierAr: string;
  issuedOn: string;
  chequeDate: string;
  amount: string;
  currency: string;
  state: 'issued' | 'presented' | 'cleared' | 'stopped' | 'returned' | 'cancelled';
  reason: string | null;
}
export async function loadCheques(
  actor: Actor,
  companyId: string,
): Promise<{ today: string; cheques: ChequeRow[] }> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select k.id, k.number, ${p.en} as supplier_en, ${p.ar} as supplier_ar, k.issued_on::text, k.cheque_date::text,
              k.amount::text, k.currency::text, k.state, k.state_reason
         from bank.issued_cheque k join masterdata.party p on p.company_id = k.company_id and p.id = k.supplier_id
        where k.company_id = $1 and k.active order by k.cheque_date desc, k.number desc limit 500`,
      [companyId],
    );
    const t = await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as today`);
    return {
      today: str(t.rows[0]?.today),
      cheques: r.rows.map((x) => ({
        id: str(x.id),
        number: str(x.number),
        supplierEn: str(x.supplier_en),
        supplierAr: str(x.supplier_ar),
        issuedOn: str(x.issued_on),
        chequeDate: str(x.cheque_date),
        amount: str(x.amount),
        currency: str(x.currency),
        state: x.state as ChequeRow['state'],
        reason: s(x.state_reason),
      })),
    };
  });
}

export interface GuaranteeRow {
  id: string;
  reference: string;
  bankName: string;
  beneficiary: string;
  purpose: string;
  amount: string;
  margin: string;
  encashed: string;
  currency: string;
  startsOn: string;
  expiresOn: string;
  state: 'requested' | 'active' | 'released' | 'encashed' | 'cancelled';
}
export async function loadGuarantees(
  actor: Actor,
  companyId: string,
): Promise<{ today: string; guarantees: GuaranteeRow[] }> {
  return run(actor, companyId, async (c) => {
    const r = await c.query(
      `select id, reference, bank_name, beneficiary_name, purpose, amount::text, margin_amount::text, encashed_amount::text,
              currency::text, starts_on::text, expires_on::text, state
         from bank.guarantee where company_id = $1 and active order by expires_on limit 500`,
      [companyId],
    );
    const t = await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as today`);
    return {
      today: str(t.rows[0]?.today),
      guarantees: r.rows.map((x) => ({
        id: str(x.id),
        reference: str(x.reference),
        bankName: str(x.bank_name),
        beneficiary: str(x.beneficiary_name),
        purpose: str(x.purpose),
        amount: str(x.amount),
        margin: str(x.margin_amount),
        encashed: str(x.encashed_amount),
        currency: str(x.currency),
        startsOn: str(x.starts_on),
        expiresOn: str(x.expires_on),
        state: x.state as GuaranteeRow['state'],
      })),
    };
  });
}

// =============================================================================================================
// Custody and expense claims (payables.md §3.4, §3.5)
export interface CustodyRow {
  id: string;
  holderEn: string;
  holderAr: string;
  currency: string;
  limit: string;
  balance: string;
  state: 'active' | 'closed';
}
export interface ClaimRow {
  id: string;
  number: string;
  employeeEn: string;
  employeeAr: string;
  periodStart: string;
  periodEnd: string;
  currency: string;
  total: string;
  origin: 'manual' | 'custody';
  status: 'draft' | 'submitted' | 'manager_approved' | 'approved' | 'rejected' | 'cancelled';
  reason: string | null;
  lines: number;
}
export async function loadCustody(
  actor: Actor,
  companyId: string,
): Promise<{ custody: CustodyRow[]; claims: ClaimRow[]; banks: BankAccount[] }> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const cu = await c.query(
      `select a.id, ${p.en} as holder_en, ${p.ar} as holder_ar, a.currency::text, a.limit_amount::text, a.balance::text, a.state
         from ap.custody_account a join masterdata.party p on p.company_id = a.company_id and p.id = a.employee_party_id
        where a.company_id = $1 and a.active order by a.state, ${p.en}`,
      [companyId],
    );
    const cl = await c.query(
      `select k.id, k.number, ${p.en} as employee_en, ${p.ar} as employee_ar, k.period_start::text, k.period_end::text,
              k.currency::text, k.total::text, k.origin, k.status, k.decision_reason,
              (select count(*) from ap.claim_line l where l.company_id = k.company_id and l.claim_id = k.id and l.active) as lines
         from ap.claim k join masterdata.party p on p.company_id = k.company_id and p.id = k.employee_party_id
        where k.company_id = $1 and k.active order by k.period_end desc, k.number desc limit 500`,
      [companyId],
    );
    return {
      custody: cu.rows.map((x) => ({
        id: str(x.id),
        holderEn: str(x.holder_en),
        holderAr: str(x.holder_ar),
        currency: str(x.currency),
        limit: str(x.limit_amount),
        balance: str(x.balance),
        state: x.state as CustodyRow['state'],
      })),
      claims: cl.rows.map((x) => ({
        id: str(x.id),
        number: str(x.number),
        employeeEn: str(x.employee_en),
        employeeAr: str(x.employee_ar),
        periodStart: str(x.period_start),
        periodEnd: str(x.period_end),
        currency: str(x.currency),
        total: str(x.total),
        origin: x.origin as ClaimRow['origin'],
        status: x.status as ClaimRow['status'],
        reason: s(x.decision_reason),
        lines: Number(x.lines),
      })),
      banks: await bankAccounts(c, companyId),
    };
  });
}

// =============================================================================================================
// Budgets (budgets.md §3, §7)
export interface BudgetVersionRow {
  id: string;
  budgetId: string;
  fiscalYear: number;
  budgetName: string;
  kind: 'original' | 'revised' | 'forecast';
  number: number;
  status: 'draft' | 'approved' | 'superseded';
  validFrom: string;
  total: string;
  lines: number;
}
export interface VarianceRow {
  accountId: string;
  accountEn: string;
  accountAr: string;
  budget: string;
  actual: string;
  variance: string;
}
export interface ExceptionRow {
  id: string;
  accountEn: string;
  accountAr: string;
  docDate: string;
  amountOver: string;
  reason: string;
  state: 'requested' | 'approved' | 'rejected' | 'used';
  note: string | null;
}
export interface ControlRow {
  accountType: string;
  mode: 'none' | 'warn' | 'block';
  periodBasis: string;
  validFrom: string;
  sourceRef: string;
}
export interface BudgetsPage {
  currency: string;
  versions: BudgetVersionRow[];
  selected: string | null;
  variance: VarianceRow[];
  exceptions: ExceptionRow[];
  controls: ControlRow[];
}

export async function loadBudgets(actor: Actor, companyId: string, versionId?: string): Promise<BudgetsPage> {
  return run(actor, companyId, async (c) => {
    const cur = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const v = await c.query(
      `select v.id, v.budget_id, b.fiscal_year, b.name, v.kind, v.number, v.status, v.valid_from::text,
              coalesce((select sum(l.amount) from budget.line l where l.company_id = v.company_id and l.version_id = v.id and l.active), 0)::text as total,
              (select count(*) from budget.line l where l.company_id = v.company_id and l.version_id = v.id and l.active) as lines
         from budget.version v join budget.budget b on b.company_id = v.company_id and b.id = v.budget_id
        where v.company_id = $1 and v.active order by b.fiscal_year desc, v.number desc`,
      [companyId],
    );
    const versions = v.rows.map((x) => ({
      id: str(x.id),
      budgetId: str(x.budget_id),
      fiscalYear: Number(x.fiscal_year),
      budgetName: str(x.name),
      kind: x.kind as BudgetVersionRow['kind'],
      number: Number(x.number),
      status: x.status as BudgetVersionRow['status'],
      validFrom: str(x.valid_from),
      total: str(x.total),
      lines: Number(x.lines),
    }));
    const selected =
      versions.find((x) => x.id === versionId)?.id ??
      versions.find((x) => x.status === 'approved')?.id ??
      versions[0]?.id ??
      null;
    let variance: VarianceRow[] = [];
    if (selected) {
      const r = await c.query(
        `select a.id, a.name_en, a.name_ar, sum(x.budget_amount)::text as budget, sum(x.actual_amount)::text as actual, sum(x.variance)::text as variance
           from budget.variance($1, $2) x join ledger.account a on a.company_id = $1 and a.id = x.account_id
          group by a.id, a.code, a.name_en, a.name_ar order by a.code`,
        [companyId, selected],
      );
      variance = r.rows.map((x) => ({
        accountId: str(x.id),
        accountEn: str(x.name_en),
        accountAr: str(x.name_ar),
        budget: str(x.budget),
        actual: str(x.actual),
        variance: str(x.variance),
      }));
    }
    const ex = await c.query(
      `select e.id, a.name_en, a.name_ar, e.doc_date::text, e.amount_over::text, e.reason, e.state, e.decision_note
         from budget.exception e join ledger.account a on a.company_id = e.company_id and a.id = e.account_id
        where e.company_id = $1 and e.active order by (e.state = 'requested') desc, e.doc_date desc limit 200`,
      [companyId],
    );
    const ct = await c.query(
      `select account_type, mode, period_basis, valid_from::text, source_ref from budget.control_setting
        where company_id = $1 and active order by account_type, valid_from desc`,
      [companyId],
    );
    return {
      currency: str(cur.rows[0]?.cur ?? 'SAR'),
      versions,
      selected,
      variance,
      exceptions: ex.rows.map((x) => ({
        id: str(x.id),
        accountEn: str(x.name_en),
        accountAr: str(x.name_ar),
        docDate: str(x.doc_date),
        amountOver: str(x.amount_over),
        reason: str(x.reason),
        state: x.state as ExceptionRow['state'],
        note: s(x.decision_note),
      })),
      controls: ct.rows.map((x) => ({
        accountType: str(x.account_type),
        mode: x.mode as ControlRow['mode'],
        periodBasis: str(x.period_basis),
        validFrom: str(x.valid_from),
        sourceRef: str(x.source_ref),
      })),
    };
  });
}

// =============================================================================================================
// Fixed assets (fixed-assets.md §3, §7)
export interface AssetRow {
  id: string;
  number: string;
  nameEn: string;
  nameAr: string;
  categoryEn: string;
  categoryAr: string;
  cost: string;
  accumulated: string;
  nbv: string;
  currency: string;
  status: 'draft' | 'in_service' | 'disposed';
  location: string | null;
  custodianEn: string | null;
  custodianAr: string | null;
  inServiceOn: string;
}
export interface DepreciationRunRow {
  id: string;
  month: string;
  status: 'posted' | 'blocked' | 'reversed';
  total: string;
  assetCount: number;
  reason: string | null;
}
export interface AssetsPage {
  currency: string;
  assets: AssetRow[];
  runs: DepreciationRunRow[];
  periods: { id: string; month: string; assetsState: string }[];
  countDifferences: number;
}

export async function loadAssets(actor: Actor, companyId: string): Promise<AssetsPage> {
  return run(actor, companyId, async (c) => {
    const cur = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const p = PARTY('p');
    const a = await c.query(
      `select s.id, s.number, s.name_en, s.name_ar, k.name_en as cat_en, k.name_ar as cat_ar, s.cost::text, s.currency::text,
              s.status, s.location, s.in_service_on::text, ${p.en} as cust_en, ${p.ar} as cust_ar,
              (s.opening_accumulated + coalesce((select sum(r.amount) from assets.depreciation_row r
                  join assets.depreciation_run u on u.company_id = r.company_id and u.id = r.run_id and u.status = 'posted' and u.active
                 where r.company_id = s.company_id and r.asset_id = s.id and not r.reversed), 0))::text as accumulated
         from assets.asset s join assets.category k on k.company_id = s.company_id and k.id = s.category_id
         left join masterdata.party p on p.company_id = s.company_id and p.id = s.custodian_party_id
        where s.company_id = $1 and s.active order by s.number limit 500`,
      [companyId],
    );
    const runs = await c.query(
      `select id, month::text, status, total::text, asset_count, reason from assets.depreciation_run
        where company_id = $1 and active order by month desc limit 36`,
      [companyId],
    );
    const per = await c.query(
      `select id, starts_on::text, assets_state from ledger.period
        where company_id = $1 and active and starts_on <= (now() at time zone 'Asia/Riyadh')::date order by starts_on desc limit 12`,
      [companyId],
    );
    let countDifferences = 0;
    try {
      const d = await c.query(
        `select count(*) as n from assets.count_line l where l.company_id = $1 and l.active and l.found_state in ('missing', 'extra', 'damaged') and not l.resolved`,
        [companyId],
      );
      countDifferences = Number(d.rows[0]?.n ?? 0);
    } catch {
      countDifferences = 0;
    }
    return {
      currency: str(cur.rows[0]?.cur ?? 'SAR'),
      assets: a.rows.map((x) => {
        const nbv = (Number(x.cost) - Number(x.accumulated)).toFixed(4);
        return {
          id: str(x.id),
          number: str(x.number),
          nameEn: str(x.name_en),
          nameAr: str(x.name_ar),
          categoryEn: str(x.cat_en),
          categoryAr: str(x.cat_ar),
          cost: str(x.cost),
          accumulated: str(x.accumulated),
          nbv,
          currency: str(x.currency),
          status: x.status as AssetRow['status'],
          location: s(x.location),
          custodianEn: s(x.cust_en),
          custodianAr: s(x.cust_ar),
          inServiceOn: str(x.in_service_on),
        };
      }),
      runs: runs.rows.map((x) => ({
        id: str(x.id),
        month: str(x.month),
        status: x.status as DepreciationRunRow['status'],
        total: str(x.total),
        assetCount: Number(x.asset_count),
        reason: s(x.reason),
      })),
      periods: per.rows.map((x) => ({
        id: str(x.id),
        month: str(x.starts_on),
        assetsState: str(x.assets_state),
      })),
      countDifferences,
    };
  });
}

// =============================================================================================================
// Financial statements, trial balance, close (financial-statements.md §3, §7)
export interface DefinitionRow {
  id: string;
  key: string;
  kind: string;
  nameEn: string;
  nameAr: string;
  number: number;
}
export interface StatementRun {
  currency: string;
  from: string;
  to: string;
  provisional: boolean;
  softClosed: boolean;
  computedAt: string;
  context: 'company' | 'group';
  columns: { key: string; en: string; ar: string }[];
  rows: {
    key: string;
    kind: string;
    level: number;
    en: string;
    ar: string;
    amounts: Record<string, string | null>;
  }[];
  blockers: string[];
  hash: string | null;
  prior: boolean;
}
export interface StatementsPage {
  scope: 'company' | 'group';
  definitions: DefinitionRow[];
  definitionId: string | null;
  from: string;
  to: string;
  run: StatementRun | null;
  error: string | null;
}

export async function loadStatement(
  actor: Actor,
  companyId: string,
  opts: { scope: 'company' | 'group'; definitionId?: string; from?: string; to?: string },
): Promise<StatementsPage> {
  return run(actor, companyId, async (c) => {
    const defs = await c
      .query(
        `select distinct on (key) id, key, kind, name_en, name_ar, number from statements.definition
        where company_id = $1 and active and kind in ('balance_sheet', 'income', 'cash_flow', 'custom')
        order by key, number desc`,
        [companyId],
      )
      .catch(async () =>
        c.query(
          `select distinct on (key) id, key, kind, name_en, name_ar, number from statements.definition
          where company_id = $1 and active order by key, number desc`,
          [companyId],
        ),
      );
    const definitions = defs.rows.map((x) => ({
      id: str(x.id),
      key: str(x.key),
      kind: str(x.kind),
      nameEn: str(x.name_en),
      nameAr: str(x.name_ar),
      number: Number(x.number),
    }));
    const today = (await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as d`)).rows[0]
      ?.d as string;
    const to = opts.to ?? today;
    const from = opts.from ?? `${to.slice(0, 4)}-01-01`;
    const definitionId =
      definitions.find((d) => d.id === opts.definitionId)?.id ??
      definitions.find((d) => d.kind === 'balance_sheet')?.id ??
      definitions[0]?.id ??
      null;
    // The page passes 'group' only when the person chose the Group context.
    const scope = opts.scope;
    let runDoc: StatementRun | null = null;
    let error: string | null = null;
    if (definitionId) {
      try {
        const r = await c.query(`select statements.run($1, $2, $3::date, $4::date, $5) as doc`, [
          companyId,
          definitionId,
          from,
          to,
          scope,
        ]);
        const doc = r.rows[0]?.doc as Record<string, unknown>;
        const cols = (doc.columns as Record<string, unknown>[]) ?? [];
        const rws = (doc.rows as Record<string, unknown>[]) ?? [];
        runDoc = {
          currency: str(doc.currency),
          from: str(doc.from ?? from),
          to: str(doc.to ?? to),
          provisional: bool(doc.provisional),
          softClosed: bool(doc.soft_closed),
          computedAt: str(doc.computed_at),
          context: scope,
          columns: cols.map((k) => ({
            key: str(k.key),
            en: str(k.label_en),
            ar: str(k.label_ar ?? k.label_en),
          })),
          rows: rws.map((k) => ({
            key: str(k.key),
            kind: str(k.kind),
            level: Number(k.level ?? 0),
            en: str(k.label_en),
            ar: str(k.label_ar ?? k.label_en),
            amounts: Object.fromEntries(
              Object.entries((k.amounts as Record<string, unknown>) ?? {}).map(([a, b]) => [a, s(b)]),
            ),
          })),
          blockers: ((doc.blockers as Record<string, unknown>[]) ?? []).map((b) => str(b.key)),
          hash: s(doc.rows_hash),
          prior: doc.comparatives_marked === true,
        };
      } catch (e) {
        error = e instanceof Error ? e.message : 'failed';
      }
    }
    return { scope, definitions, definitionId, from, to, run: runDoc, error };
  });
}

export interface TrialBalancePage {
  currency: string;
  from: string;
  to: string;
  rows: {
    code: string;
    nameEn: string;
    nameAr: string;
    type: string;
    opening: string;
    debit: string;
    credit: string;
    closing: string;
  }[];
  totals: { debit: string; credit: string };
}
export async function loadTrialBalance(
  actor: Actor,
  companyId: string,
  opts: { from?: string; to?: string },
): Promise<TrialBalancePage> {
  return run(actor, companyId, async (c) => {
    const today = (await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as d`)).rows[0]
      ?.d as string;
    const to = opts.to ?? today;
    const from = opts.from ?? `${to.slice(0, 7)}-01`;
    const cur = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const r = await c.query(
      `select code, name_en, name_ar, type, opening::text, debit::text, credit::text, closing::text
         from statements.trial_balance($1, $2::date, $3::date) order by code`,
      [companyId, from, to],
    );
    const rows = r.rows.map((x) => ({
      code: str(x.code),
      nameEn: str(x.name_en),
      nameAr: str(x.name_ar),
      type: str(x.type),
      opening: str(x.opening),
      debit: str(x.debit),
      credit: str(x.credit),
      closing: str(x.closing),
    }));
    const sum = (k: 'debit' | 'credit') => rows.reduce((a, b) => a + Number(b[k]), 0).toFixed(4);
    return {
      currency: str(cur.rows[0]?.cur ?? 'SAR'),
      from,
      to,
      rows,
      totals: { debit: sum('debit'), credit: sum('credit') },
    };
  });
}

export interface CloseTask {
  key: string;
  seq: number;
  area: string;
  kind: 'check' | 'manual';
  nameEn: string;
  nameAr: string;
  state: 'pending' | 'passed' | 'failed' | 'accepted' | 'done';
  acceptedReason: string | null;
}
export interface ClosePage {
  month: string;
  months: string[];
  checklistId: string | null;
  state: 'open' | 'soft_closed' | 'closed' | null;
  tasks: CloseTask[];
  areas: {
    area: string;
    tasks: number;
    blocking: number;
    signed: boolean;
    signedByEn: string | null;
    signedByAr: string | null;
  }[];
  progress: { done: number; total: number; percent: number };
  blockersOpen: number;
}

export async function loadClose(actor: Actor, companyId: string, month?: string): Promise<ClosePage> {
  return run(actor, companyId, async (c) => {
    const today = (await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as d`)).rows[0]
      ?.d as string;
    const m = `${(month ?? today).slice(0, 7)}-01`;
    const existing = await c.query(
      `select to_char(period_start, 'YYYY-MM-DD') as m from statements.checklist where company_id = $1 and active order by period_start desc limit 24`,
      [companyId],
    );
    const months = existing.rows.map((x) => str(x.m));
    const cl = await c.query(
      `select id from statements.checklist where company_id = $1 and period_start = $2::date and active`,
      [companyId, m],
    );
    const id = s(cl.rows[0]?.id);
    if (!id) {
      return {
        month: m,
        months,
        checklistId: null,
        state: null,
        tasks: [],
        areas: [],
        progress: { done: 0, total: 0, percent: 0 },
        blockersOpen: 0,
      };
    }
    const st = (await c.query(`select statements.close_status($1, $2) as j`, [companyId, id])).rows[0]
      ?.j as Record<string, unknown>;
    const signoffs = (st.signoffs as Record<string, unknown>[]) ?? [];
    return {
      month: m,
      months,
      checklistId: id,
      state: st.state as ClosePage['state'],
      tasks: ((st.tasks as Record<string, unknown>[]) ?? []).map((t) => ({
        key: str(t.key),
        seq: Number(t.seq),
        area: str(t.area),
        kind: t.kind as CloseTask['kind'],
        nameEn: str(t.name_en),
        nameAr: str(t.name_ar),
        state: t.state as CloseTask['state'],
        acceptedReason: s(t.accepted_reason),
      })),
      areas: ((st.areas as Record<string, unknown>[]) ?? []).map((a) => {
        const sg = signoffs.find((x) => x.area === a.area);
        return {
          area: str(a.area),
          tasks: Number(a.tasks),
          blocking: Number(a.blocking),
          signed: a.signed === true,
          signedByEn: sg ? s(sg.name_en) : null,
          signedByAr: sg ? s(sg.name_ar ?? sg.name_en) : null,
        };
      }),
      progress: st.progress as ClosePage['progress'],
      blockersOpen: Number(st.blockers_open ?? 0),
    };
  });
}

export { dt };
