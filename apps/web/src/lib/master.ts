import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

export interface PartyRow {
  id: string;
  code: string | null;
  kind: string;
  nameEn: string | null;
  nameAr: string | null;
  country: string;
  status: string;
  roles: string[];
  completeness: string;
}

/** Parties the signed-in person may see (row-level security decides), with their roles. */
export async function loadParties(actor: Actor, companyId: string): Promise<PartyRow[]> {
  return withActor(getPool(), actor, companyId, async (c) => {
    const r = await c.query(
      `select p.id, p.code, p.kind, p.name_en as "nameEn", p.name_ar as "nameAr", p.country, p.status, p.completeness::text,
              coalesce(array_agg(r.role order by r.role) filter (where r.role is not null), '{}') as roles
         from masterdata.party p left join masterdata.party_role r on r.company_id = p.company_id and r.party_id = p.id and r.active
        where p.active group by p.id order by p.code nulls last limit 500`,
    );
    return r.rows as PartyRow[];
  });
}

export interface DealStage {
  key: string;
  nameEn: string;
  nameAr: string;
  outcome: string;
  probability: string;
}
export interface DealRow {
  id: string;
  code: string | null;
  title: string;
  stageKey: string;
  value: string | null;
  currency: string;
  expectedClose: string;
  accountEn: string | null;
  accountAr: string | null;
}
export interface DealsPage {
  stages: DealStage[];
  deals: DealRow[];
  /** Pipeline totals per currency: the open value and the weighted value; never converted. */
  totals: { currency: string; open: string; weighted: string }[];
}

export async function loadDeals(actor: Actor, companyId: string): Promise<DealsPage> {
  return withActor(getPool(), actor, companyId, async (c) => {
    const stages = await c.query(
      `select distinct on (key) key, name_en as "nameEn", name_ar as "nameAr", outcome, default_probability::text as probability, order_no
         from crm.stage where active order by key, order_no`,
    );
    const deals = await c.query(
      `select d.id, d.code, d.title, s.key as "stageKey", d.value::text, d.currency, d.expected_close::text as "expectedClose",
              p.name_en as "accountEn", p.name_ar as "accountAr"
         from crm.deal d join crm.stage s on s.company_id = d.company_id and s.id = d.stage_id
         join masterdata.party p on p.company_id = d.company_id and p.id = d.account_party_id
        where d.active order by d.expected_close limit 500`,
    );
    const totals = await c.query(
      `select d.currency, coalesce(sum(d.value), 0)::text as open,
              coalesce(sum(crm.weighted_value(d.value, d.probability, s.default_probability, s.outcome)), 0)::text as weighted
         from crm.deal d join crm.stage s on s.company_id = d.company_id and s.id = d.stage_id
        where d.active and s.outcome = 'open' group by d.currency order by d.currency`,
    );
    const order = (stages.rows as { key: string; order_no: number }[]).sort(
      (a, b) => a.order_no - b.order_no,
    );
    return {
      stages: order as unknown as DealStage[],
      deals: deals.rows as DealRow[],
      totals: totals.rows as DealsPage['totals'],
    };
  });
}
