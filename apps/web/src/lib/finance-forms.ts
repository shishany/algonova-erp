import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the part-14 finance forms: the lists a form needs to offer (suppliers, accounts, tax codes, open bills,
// budget grid lines, asset categories, statement definitions). Every read runs with the caller's rights (row-level
// security); amounts are decimal strings. The writes are commands behind `fin/actions.ts`, never here.
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => fn(c as unknown as Q));
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const str = (v: unknown) => String(v ?? '');

const PARTY = (alias: string) => ({
  en: `coalesce(${alias}.name_en, nullif(btrim(concat_ws(' ', ${alias}.first_name_en, ${alias}.family_name_en)), ''), ${alias}.code)`,
  ar: `coalesce(${alias}.name_ar, nullif(btrim(concat_ws(' ', ${alias}.first_name_ar, ${alias}.family_name_ar)), ''), ${alias}.name_en, ${alias}.code)`,
});

export interface Option {
  id: string;
  en: string;
  ar: string;
  extra?: string;
}
const opt = (x: Record<string, unknown>, extra?: string): Option => ({
  id: str(x.id),
  en: str(x.en),
  ar: str(x.ar ?? x.en),
  extra,
});

async function today(c: Q) {
  const t = await c.query(`select (now() at time zone 'Asia/Riyadh')::date::text as today`);
  return str(t.rows[0]?.today);
}
async function partiesWithRole(c: Q, companyId: string, role: string): Promise<Option[]> {
  const p = PARTY('p');
  const r = await c.query(
    `select p.id, ${p.en} as en, ${p.ar} as ar
       from masterdata.party p
      where p.company_id = $1 and p.active
        and exists (select 1 from masterdata.party_role r where r.company_id = p.company_id and r.party_id = p.id and r.role = $2 and r.active)
      order by 2 limit 1000`,
    [companyId, role],
  );
  return r.rows.map((x) => opt(x));
}
async function costCentres(c: Q, companyId: string): Promise<Option[]> {
  const r = await c.query(
    `select id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar from org.cost_centre
      where company_id = $1 and active order by code limit 500`,
    [companyId],
  );
  return r.rows.map((x) => opt(x));
}

// =============================================================================================================
// New bill (payables.md §3.1)
export interface BillFormData {
  today: string;
  baseCurrency: string;
  suppliers: Option[];
  accounts: Option[];
  taxCodes: { key: string; en: string; ar: string; rate: string }[];
  currencies: string[];
  costCentres: Option[];
}

export async function loadBillForm(actor: Actor, companyId: string): Promise<BillFormData> {
  return run(actor, companyId, async (c) => {
    const base = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const acc = await c.query(
      `select id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar, type from ledger.account
        where company_id = $1 and active and not is_control and (type = 'expense' or (type = 'asset' and cash_flow_category = 'investing')) order by code limit 1000`,
      [companyId],
    );
    const tax = await c.query(
      `select k.key, k.name_en, k.name_ar,
              coalesce((select r.rate::text from tax.tax_rate r where r.tax_code = k.key
                          and r.valid_from <= (now() at time zone 'Asia/Riyadh')::date and (r.valid_to is null or r.valid_to >= (now() at time zone 'Asia/Riyadh')::date) order by r.valid_from desc limit 1), '0') as rate
         from tax.tax_code k
        where k.status = 'active' and k.direction in ('purchase', 'both') order by k.key`,
    );
    const cur = await c.query(`select code::text from core.currency where active order by code`);
    return {
      today: await today(c),
      baseCurrency: str(base.rows[0]?.cur ?? 'SAR'),
      suppliers: await partiesWithRole(c, companyId, 'supplier'),
      accounts: acc.rows.map((x) => opt(x)),
      taxCodes: tax.rows.map((x) => ({
        key: str(x.key),
        en: str(x.name_en),
        ar: str(x.name_ar),
        rate: str(x.rate),
      })),
      currencies: cur.rows.map((x) => str(x.code)),
      costCentres: await costCentres(c, companyId),
    };
  });
}

// =============================================================================================================
// New invoice (invoicing-and-receivables.md §3.1): the mirror of the bill form. Revenue accounts come from the posting
// rules, so a line names no account.
export interface InvoiceFormData {
  today: string;
  baseCurrency: string;
  customers: Option[];
  taxCodes: { key: string; en: string; ar: string; rate: string }[];
  currencies: string[];
  costCentres: Option[];
  businessLines: Option[];
}

export async function loadInvoiceForm(actor: Actor, companyId: string): Promise<InvoiceFormData> {
  return run(actor, companyId, async (c) => {
    const base = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const tax = await c.query(
      `select k.key, k.name_en, k.name_ar,
              coalesce((select r.rate::text from tax.tax_rate r where r.tax_code = k.key
                          and r.valid_from <= (now() at time zone 'Asia/Riyadh')::date and (r.valid_to is null or r.valid_to >= (now() at time zone 'Asia/Riyadh')::date) order by r.valid_from desc limit 1), '0') as rate
         from tax.tax_code k
        where k.status = 'active' and k.direction in ('sale', 'both') order by k.key`,
    );
    const cur = await c.query(`select code::text from core.currency where active order by code`);
    const bl = await c.query(
      `select id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar from org.business_line
        where company_id = $1 and active order by code limit 200`,
      [companyId],
    );
    return {
      today: await today(c),
      baseCurrency: str(base.rows[0]?.cur ?? 'SAR'),
      customers: await partiesWithRole(c, companyId, 'customer'),
      taxCodes: tax.rows.map((x) => ({
        key: str(x.key),
        en: str(x.name_en),
        ar: str(x.name_ar),
        rate: str(x.rate),
      })),
      currencies: cur.rows.map((x) => str(x.code)),
      costCentres: await costCentres(c, companyId),
      businessLines: bl.rows.map((x) => opt(x)),
    };
  });
}

// =============================================================================================================
// Payment run (payables.md §3.3)
export interface RunBill {
  id: string;
  number: string;
  supplierId: string;
  supplierEn: string;
  supplierAr: string;
  currency: string;
  dueDate: string;
  outstanding: string;
}
export interface PaymentRunData {
  today: string;
  bills: RunBill[];
  banks: { id: string; en: string; ar: string; currency: string }[];
}

export async function loadPaymentRun(actor: Actor, companyId: string): Promise<PaymentRunData> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select o.bill_id, o.number, o.supplier_id, ${p.en} as en, ${p.ar} as ar, o.currency::text, o.due_date::text, o.outstanding::text
         from ap.bill_open o join masterdata.party p on p.company_id = o.company_id and p.id = o.supplier_id
         join ap.bill b on b.company_id = o.company_id and b.id = o.bill_id
        where o.company_id = $1 and o.outstanding > 0 and b.kind = 'bill' and b.active and b.status in ('approved', 'partly_paid')
        order by o.due_date, o.number limit 1000`,
      [companyId],
    );
    const banks = await c.query(
      `select ledger_account_id as id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar, currency::text
         from bank.account where company_id = $1 and active and state = 'active' order by (kind = 'cash'), code`,
      [companyId],
    );
    return {
      today: await today(c),
      bills: r.rows.map((x) => ({
        id: str(x.bill_id),
        number: str(x.number),
        supplierId: str(x.supplier_id),
        supplierEn: str(x.en),
        supplierAr: str(x.ar),
        currency: str(x.currency),
        dueDate: str(x.due_date),
        outstanding: str(x.outstanding),
      })),
      banks: banks.rows.map((x) => ({
        id: str(x.id),
        en: str(x.en),
        ar: str(x.ar),
        currency: str(x.currency),
      })),
    };
  });
}

// =============================================================================================================
// Budget grid (budgets.md §3.2)
export interface BudgetGridData {
  currency: string;
  version: {
    id: string;
    fiscalYear: number;
    number: number;
    kind: string;
    status: 'draft' | 'approved' | 'superseded';
    budgetName: string;
  } | null;
  /** Every account a budget can be planned on, with its twelve monthly amounts (blank when none is saved). */
  accounts: { id: string; en: string; ar: string; type: string; months: (string | null)[] }[];
  /** Lines that carry a dimension (cost centre, line, project, branch): shown in the total, not edited here. */
  dimensioned: number;
  actuals: Record<string, string>;
  budgets: { id: string; fiscalYear: number; name: string }[];
}

export async function loadBudgetGrid(
  actor: Actor,
  companyId: string,
  versionId?: string,
): Promise<BudgetGridData> {
  return run(actor, companyId, async (c) => {
    const cur = await c.query(`select base_currency::text as cur from core.company where id = $1`, [
      companyId,
    ]);
    const bs = await c.query(
      `select id, fiscal_year, name from budget.budget where company_id = $1 and active order by fiscal_year desc`,
      [companyId],
    );
    const budgets = bs.rows.map((x) => ({
      id: str(x.id),
      fiscalYear: Number(x.fiscal_year),
      name: str(x.name),
    }));
    const vs = await c.query(
      `select v.id, b.fiscal_year, v.number, v.kind, v.status, b.name from budget.version v
         join budget.budget b on b.company_id = v.company_id and b.id = v.budget_id
        where v.company_id = $1 and v.active and ($2::uuid is null or v.id = $2)
        order by (v.status = 'draft') desc, b.fiscal_year desc, v.number desc limit 1`,
      [companyId, versionId ?? null],
    );
    const v = vs.rows[0];
    const empty = {
      currency: str(cur.rows[0]?.cur ?? 'SAR'),
      accounts: [],
      dimensioned: 0,
      actuals: {},
      budgets,
    };
    if (!v) return { ...empty, version: null };
    const id = str(v.id);
    const acc = await c.query(
      `select id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar, type from ledger.account
        where company_id = $1 and active and not is_control and type in ('expense', 'income') order by type desc, code limit 1000`,
      [companyId],
    );
    const lines = await c.query(
      `select account_id, period_no, amount::text,
              (cost_centre_id is not null or business_line_id is not null or project_id is not null or branch_id is not null) as dim
         from budget.line where company_id = $1 and version_id = $2 and active`,
      [companyId, id],
    );
    const by = new Map<string, (string | null)[]>();
    let dimensioned = 0;
    for (const l of lines.rows) {
      if (l.dim === true) {
        dimensioned++;
        continue;
      }
      const arr = by.get(str(l.account_id)) ?? Array<string | null>(12).fill(null);
      const p = Number(l.period_no);
      if (p >= 1 && p <= 12) arr[p - 1] = str(l.amount);
      by.set(str(l.account_id), arr);
    }
    const actual = await c
      .query(
        `select x.account_id, sum(x.actual_amount)::text as actual from budget.variance($1, $2) x group by x.account_id`,
        [companyId, id],
      )
      .catch(() => ({ rows: [] as Record<string, unknown>[] }));
    return {
      ...empty,
      version: {
        id,
        fiscalYear: Number(v.fiscal_year),
        number: Number(v.number),
        kind: str(v.kind),
        status: str(v.status) as 'draft' | 'approved' | 'superseded',
        budgetName: str(v.name),
      },
      accounts: acc.rows.map((x) => ({
        id: str(x.id),
        en: str(x.en),
        ar: str(x.ar),
        type: str(x.type),
        months: by.get(str(x.id)) ?? Array<string | null>(12).fill(null),
      })),
      dimensioned,
      actuals: Object.fromEntries(actual.rows.map((x) => [str(x.account_id), str(x.actual)])),
    };
  });
}

// =============================================================================================================
// Asset forms (fixed-assets.md §3.1, §3.4, §3.6)
export interface AssetFormsData {
  today: string;
  categories: Option[];
  costCentres: Option[];
  custodians: Option[];
  customers: Option[];
  taxCodes: { key: string; en: string; ar: string }[];
}

export async function loadAssetForms(actor: Actor, companyId: string): Promise<AssetFormsData> {
  return run(actor, companyId, async (c) => {
    const cat = await c.query(
      `select id, code || ' · ' || name_en as en, code || ' · ' || name_ar as ar from assets.category
        where company_id = $1 and active order by code`,
      [companyId],
    );
    const p = PARTY('p');
    const people = await c.query(
      `select p.id, ${p.en} as en, ${p.ar} as ar from masterdata.party p
        where p.company_id = $1 and p.active and exists (select 1 from masterdata.party_role r where r.company_id = p.company_id and r.party_id = p.id and r.role in ('employee', 'staff') and r.active)
        order by 2 limit 1000`,
      [companyId],
    );
    const tax = await c.query(
      `select key, name_en, name_ar from tax.tax_code where status = 'active' and direction in ('sale', 'both') order by key`,
    );
    return {
      today: await today(c),
      categories: cat.rows.map((x) => opt(x)),
      costCentres: await costCentres(c, companyId),
      custodians: people.rows.map((x) => opt(x)),
      customers: await partiesWithRole(c, companyId, 'customer'),
      taxCodes: tax.rows.map((x) => ({ key: str(x.key), en: str(x.name_en), ar: str(x.name_ar) })),
    };
  });
}

// =============================================================================================================
// Statement definition editor and pack builder (financial-statements.md §3.1, §3.8)
export interface EditorRow {
  key: string;
  kind: 'heading' | 'accounts' | 'formula' | 'total' | 'spacer';
  labelEn: string;
  labelAr: string;
  groupAccounts: string[];
  formula: string;
  sign: 1 | -1;
  level: number;
}
export interface EditorColumn {
  key: string;
  kind: 'period' | 'ytd' | 'prior_period' | 'prior_year' | 'budget' | 'variance';
  labelEn: string;
  labelAr: string;
  refA: string;
  refB: string;
}
export interface DefinitionEditorData {
  today: string;
  definitions: { key: string; kind: string; nameEn: string; nameAr: string; number: number; id: string }[];
  selected: {
    key: string;
    kind: 'balance_sheet' | 'income' | 'custom';
    nameEn: string;
    nameAr: string;
    number: number;
    validFrom: string;
    rows: EditorRow[];
    columns: EditorColumn[];
  } | null;
  groupAccounts: { code: string; en: string; ar: string }[];
  packTemplates: { key: string; en: string; ar: string }[];
  issued: { id: string; issuedOn: string; from: string; to: string; languages: string }[];
}

export async function loadDefinitionEditor(
  actor: Actor,
  companyId: string,
  key?: string,
): Promise<DefinitionEditorData> {
  return run(actor, companyId, async (c) => {
    const defs = await c.query(
      `select distinct on (key) id, key, kind, name_en, name_ar, number, valid_from::text from statements.definition
        where company_id = $1 and active order by key, number desc`,
      [companyId],
    );
    const definitions = defs.rows.map((x) => ({
      id: str(x.id),
      key: str(x.key),
      kind: str(x.kind),
      nameEn: str(x.name_en),
      nameAr: str(x.name_ar),
      number: Number(x.number),
    }));
    const pick = defs.rows.find((x) => str(x.key) === key);
    let selected: DefinitionEditorData['selected'] = null;
    if (pick) {
      const rs = await c.query(
        `select row_key, kind, label_en, label_ar, group_accounts, formula, sign, level from statements.def_row
          where company_id = $1 and definition_id = $2 and active order by seq`,
        [companyId, pick.id],
      );
      const cs = await c.query(
        `select col_key, kind, label_en, label_ar, ref_a, ref_b from statements.def_column
          where company_id = $1 and definition_id = $2 and active order by seq`,
        [companyId, pick.id],
      );
      selected = {
        key: str(pick.key),
        kind: (['balance_sheet', 'income', 'custom'].includes(str(pick.kind))
          ? str(pick.kind)
          : 'custom') as 'custom',
        nameEn: str(pick.name_en),
        nameAr: str(pick.name_ar),
        number: Number(pick.number),
        validFrom: str(pick.valid_from),
        rows: rs.rows.map((x) => ({
          key: str(x.row_key),
          kind: str(x.kind) as EditorRow['kind'],
          labelEn: str(x.label_en),
          labelAr: str(x.label_ar),
          groupAccounts: Array.isArray(x.group_accounts) ? (x.group_accounts as string[]) : [],
          formula: str(x.formula),
          sign: Number(x.sign) === -1 ? -1 : 1,
          level: Number(x.level),
        })),
        columns: cs.rows.map((x) => ({
          key: str(x.col_key),
          kind: str(x.kind) as EditorColumn['kind'],
          labelEn: str(x.label_en),
          labelAr: str(x.label_ar),
          refA: str(x.ref_a),
          refB: str(x.ref_b),
        })),
      };
    }
    const ga = await c
      .query(
        `select code, name_en, name_ar from ledger.group_account where company_id = $1 and active order by code limit 600`,
        [companyId],
      )
      .catch(() => ({ rows: [] as Record<string, unknown>[] }));
    const tpl = await c
      .query(
        `select key, name_en, name_ar from statements.pack_template where company_id = $1 and active order by key`,
        [companyId],
      )
      .catch(() => ({ rows: [] as Record<string, unknown>[] }));
    const issued = await c
      .query(
        `select id, issued_at::text, period_from::text, period_to::text, array_to_string(languages, '+') as languages from statements.pack
          where company_id = $1 and active order by issued_at desc limit 10`,
        [companyId],
      )
      .catch(() => ({ rows: [] as Record<string, unknown>[] }));
    return {
      today: await today(c),
      definitions,
      selected,
      groupAccounts: ga.rows.map((x) => ({ code: str(x.code), en: str(x.name_en), ar: str(x.name_ar) })),
      packTemplates: tpl.rows.map((x) => ({ key: str(x.key), en: str(x.name_en), ar: str(x.name_ar) })),
      issued: issued.rows.map((x) => ({
        id: str(x.id),
        issuedOn: str(x.issued_at).slice(0, 10),
        from: str(x.period_from),
        to: str(x.period_to),
        languages: str(s(x.languages)),
      })),
    };
  });
}
