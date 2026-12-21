// Finance manager workspace figures (finance-workspace.md §3.1, §7.3): real data only. A figure whose module is not
// built yet is reported as `null`, never as an invented number. Amounts are exact decimal strings in the base currency.

export interface WorkspaceClient {
  query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }>;
}

export interface WorkspaceFigures {
  baseCurrency: string;
  computedAt: string;
  receivables: {
    outstanding: string;
    overdue: string;
    overdueCount: number;
    top: { label: string; value: string }[];
  } | null;
  revenueThisMonth: string | null;
  costThisMonth: string | null;
  periodsOpen: { open: number; total: number } | null;
}

/** Reads the figures with the caller's rights: a card the person may not read comes back `null` (rule 8). */
export async function workspaceFigures(c: WorkspaceClient, companyId: string): Promise<WorkspaceFigures> {
  const q = async <T extends Record<string, unknown>>(sql: string, p: unknown[] = []) =>
    (await c.query(sql, p)).rows as T[];
  const can = async (key: string) =>
    ((await q<{ ok: boolean }>('select core.has_permission($1,$2) as ok', [companyId, key]))[0]?.ok ??
      false) === true;
  const base = (
    await q<{ c: string; today: string }>(
      `select base_currency::text as c, ((now() at time zone 'Asia/Riyadh')::date)::text as today from core.company where id = $1`,
      [companyId],
    )
  )[0]!;
  const out: WorkspaceFigures = {
    baseCurrency: base.c,
    computedAt: new Date().toISOString(),
    receivables: null,
    revenueThisMonth: null,
    costThisMonth: null,
    periodsOpen: null,
  };
  if (await can('ar.invoice.view')) {
    const sum = (
      await q<{ outstanding: string; overdue: string; n: string }>(
        `select coalesce(sum(o.outstanding * i.rate_to_base), 0)::text as outstanding,
                coalesce(sum(o.outstanding * i.rate_to_base) filter (where o.due_date < $2::date), 0)::text as overdue,
                count(*) filter (where o.due_date < $2::date)::text as n
           from ar.invoice_open o join ar.invoice i on i.company_id = o.company_id and i.id = o.invoice_id
          where o.company_id = $1 and o.outstanding > 0`,
        [companyId, base.today],
      )
    )[0]!;
    const top = await q<{ label: string; value: string }>(
      `select o.number as label, round(o.outstanding * i.rate_to_base, 2)::text as value
         from ar.invoice_open o join ar.invoice i on i.company_id = o.company_id and i.id = o.invoice_id
        where o.company_id = $1 and o.outstanding > 0 and o.due_date < $2::date
        order by o.due_date, o.number limit 5`,
      [companyId, base.today],
    );
    out.receivables = {
      outstanding: sum.outstanding,
      overdue: sum.overdue,
      overdueCount: Number(sum.n),
      top,
    };
  }
  if (await can('ledger.entry.view')) {
    const r = (
      await q<{ revenue: string; cost: string }>(
        `select coalesce(sum(l.credit - l.debit) filter (where a.type = 'income'), 0)::text as revenue,
                coalesce(sum(l.debit - l.credit) filter (where a.type = 'expense'), 0)::text as cost
           from ledger.line l
           join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
           join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
          where l.company_id = $1 and date_trunc('month', e.entry_date) = date_trunc('month', $2::date)`,
        [companyId, base.today],
      )
    )[0]!;
    out.revenueThisMonth = r.revenue;
    out.costThisMonth = r.cost;
    const p = (
      await q<{ open: string; total: string }>(
        `select count(*) filter (where ledger_state = 'open')::text as open, count(*)::text as total
           from ledger.period where company_id = $1 and fiscal_year = extract(year from $2::date)`,
        [companyId, base.today],
      )
    )[0]!;
    out.periodsOpen = { open: Number(p.open), total: Number(p.total) };
  }
  return out;
}

export interface GroupRow {
  code: string;
  nameEn: string;
  nameAr: string;
  baseCurrency: string;
  reportingCurrency: string;
  rate: string | null;
  rateDate: string | null;
  provisional: boolean;
  owed: string;
  overdue: string;
  overdueCount: number;
  revenue: string;
  cost: string;
  owedReporting: string | null;
  overdueReporting: string | null;
  revenueReporting: string | null;
  costReporting: string | null;
}

export interface GroupFigures {
  reportingCurrency: string;
  rateDate: string | null;
  provisional: boolean;
  /** Intercompany pairs still open (a missing side or an unresolved difference); zero when every pair is matched or accepted. */
  intercompanyUnresolved: number;
  rows: GroupRow[];
  /** What matched intercompany pairs took out of the totals (consolidation.md §3.6: the management view eliminates matched pairs only). */
  eliminated: { owed: string; revenue: string; cost: string };
  /** Totals in the reporting currency; a company with no dated rate is left out and the figure stays provisional. */
  totals: { owed: string; overdue: string; revenue: string; cost: string };
}

/** The Group overview (consolidation.md §3.1): aggregates by company from `consol.group_overview`, totals added exactly. */
export async function groupFigures(c: WorkspaceClient, parentId: string): Promise<GroupFigures> {
  const r = (
    await c.query(
      `with g as (select * from consol.group_overview($1))
       select code, name_en, name_ar, base_currency::text, reporting_currency::text, rate::text, rate_date::text, provisional,
              owed::text, overdue::text, overdue_count, revenue::text, cost::text,
              owed_reporting::text, overdue_reporting::text, revenue_reporting::text, cost_reporting::text, intercompany_unresolved,
              (sum(eliminated_owed_reporting) over ())::text as e_owed, (sum(eliminated_revenue_reporting) over ())::text as e_rev,
              (sum(eliminated_cost_reporting) over ())::text as e_cost,
              (sum(owed_reporting) over ())::text as t_owed, (sum(overdue_reporting) over ())::text as t_over,
              (sum(revenue_reporting) over ())::text as t_rev, (sum(cost_reporting) over ())::text as t_cost
         from g order by code`,
      [parentId],
    )
  ).rows as Record<string, string | number | boolean | null>[];
  const rows: GroupRow[] = r.map((x) => ({
    code: String(x.code),
    nameEn: String(x.name_en),
    nameAr: String(x.name_ar),
    baseCurrency: String(x.base_currency),
    reportingCurrency: String(x.reporting_currency),
    rate: (x.rate as string | null) ?? null,
    rateDate: (x.rate_date as string | null) ?? null,
    provisional: x.provisional === true,
    owed: String(x.owed),
    overdue: String(x.overdue),
    overdueCount: Number(x.overdue_count),
    revenue: String(x.revenue),
    cost: String(x.cost),
    owedReporting: (x.owed_reporting as string | null) ?? null,
    overdueReporting: (x.overdue_reporting as string | null) ?? null,
    revenueReporting: (x.revenue_reporting as string | null) ?? null,
    costReporting: (x.cost_reporting as string | null) ?? null,
  }));
  const first = r[0];
  const dates = rows
    .map((x) => x.rateDate)
    .filter((d): d is string => d !== null)
    .sort();
  return {
    reportingCurrency: rows[0]?.reportingCurrency ?? '',
    rateDate: dates[0] ?? null,
    // Provisional while a rate is missing or any intercompany pair is still open (consolidation.md §3.1 rule 3).
    provisional: rows.length === 0 || rows.some((x) => x.provisional),
    intercompanyUnresolved: Number(first?.intercompany_unresolved ?? 0),
    rows,
    eliminated: {
      owed: String(first?.e_owed ?? '0'),
      revenue: String(first?.e_rev ?? '0'),
      cost: String(first?.e_cost ?? '0'),
    },
    totals: {
      owed: String(first?.t_owed ?? '0'),
      overdue: String(first?.t_over ?? '0'),
      revenue: String(first?.t_rev ?? '0'),
      cost: String(first?.t_cost ?? '0'),
    },
  };
}
