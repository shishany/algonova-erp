import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { randomUUID } from 'node:crypto';
import { lookupRate, one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import { createInvoiceDocument } from './index';
import {
  SERIES,
  baseCurrency,
  baseOf,
  calc,
  decimalsOf,
  draw,
  iso,
  money,
  postEntry,
  reverseEntry,
  uuid,
  type PostLine,
} from './posting';

// Fixed assets (fixed-assets.md §3, §5, §10). Every write is a command; the schedule is computed by the database from
// the dated category terms and the anchors, never stored. Not built here: leases, tax depreciation books, the screens,
// the mobile scan, the approval scenarios of the workflow engine (the approving rights stand in for them), the
// capitalise flag on a bill line (a line is capitalised by its account and the category threshold), foreign-currency
// acquisition other than from a bill, the employee's view of assets in their custody, the handover form and the
// asset-return task when staff leave, and the elimination of an intercompany asset transfer in the consolidation.

const firstOfMonth = (d: string) => `${d.slice(0, 7)}-01`;
const monthsBetween = (from: string, to: string) =>
  (Number(to.slice(0, 4)) - Number(from.slice(0, 4))) * 12 +
  (Number(to.slice(5, 7)) - Number(from.slice(5, 7)));
const addMonths = (d: string, n: number) => {
  const total = Number(d.slice(0, 4)) * 12 + (Number(d.slice(5, 7)) - 1) + n;
  return `${Math.floor(total / 12)}-${String((total % 12) + 1).padStart(2, '0')}-01`;
};

type AssetRow = {
  id: string;
  version: number;
  number: string;
  category_id: string;
  name_en: string;
  status: string;
  cost: string;
  cost_centre_id: string | null;
  business_line_id: string | null;
  project_id: string | null;
  branch_id: string | null;
  location: string | null;
  custodian_party_id: string | null;
  residual: string;
  in_service_on: string;
  depreciation_from: string;
  remaining_months: number | null;
  opening_accumulated: string;
};

const ASSET_COLUMNS = `id, version, number, category_id, name_en, status, cost::text, cost_centre_id, business_line_id, project_id, branch_id,
  location, custodian_party_id, residual::text, in_service_on::text, depreciation_from::text, remaining_months, opening_accumulated::text`;

async function assetOf(ctx: CommandContext, id: string): Promise<AssetRow> {
  const r = await rows<AssetRow>(
    ctx,
    `select ${ASSET_COLUMNS} from assets.asset where company_id=$1 and id=$2`,
    [ctx.companyId, id],
  );
  if (!r[0]) throw new CommandError('not_found', 'The asset does not exist or is not visible');
  return r[0];
}

type CategoryRow = {
  id: string;
  code: string;
  method: string;
  life_months: number | null;
  rate: string | null;
  residual_pct: string;
  asset_account_id: string;
  accumulated_account_id: string;
  expense_account_id: string;
  gain_loss_account_id: string;
  reserve_account_id: string;
  capitalisation_threshold: string;
};

const categoryOf = async (ctx: CommandContext, id: string) =>
  one<CategoryRow>(
    ctx,
    `select id, code, method, life_months, rate::text, residual_pct::text, asset_account_id, accumulated_account_id, expense_account_id,
            gain_loss_account_id, reserve_account_id, capitalisation_threshold::text
       from assets.category where company_id=$1 and id=$2`,
    [ctx.companyId, id],
  );

const dimsOf = (a: AssetRow) => ({
  costCentreId: a.cost_centre_id ?? undefined,
  businessLineId: a.business_line_id ?? undefined,
  projectId: a.project_id ?? undefined,
  branchId: a.branch_id ?? undefined,
});

/** Categories are dated configuration: a change is a new row from a new date, so assets keep their own terms. */
export const createAssetCategory = defineCommand({
  name: 'assets.category.create',
  permission: 'assets.category.create',
  schema: z.object({
    code: z.string().trim().min(1),
    nameEn: z.string().trim().min(1),
    nameAr: z.string().trim().min(1),
    method: z.enum(['straight_line', 'reducing_balance']),
    lifeMonths: z.number().int().positive().optional(),
    /** Yearly percentage, for reducing balance. */
    rate: money.optional(),
    residualPct: money.default('0'),
    assetAccountId: uuid,
    accumulatedAccountId: uuid,
    expenseAccountId: uuid,
    gainLossAccountId: uuid,
    reserveAccountId: uuid,
    capitalisationThreshold: money,
    thresholdSource: z.string().trim().min(1),
    validFrom: iso,
  }),
  async handler(ctx, i) {
    if (i.method === 'straight_line' && !i.lifeMonths)
      throw new CommandError('validation', 'A straight-line category needs a life in months');
    if (i.method === 'reducing_balance' && !i.rate)
      throw new CommandError('validation', 'A reducing-balance category needs a yearly rate');
    return one<{ id: string }>(
      ctx,
      `insert into assets.category (company_id, code, name_en, name_ar, method, life_months, rate, residual_pct, asset_account_id,
         accumulated_account_id, expense_account_id, gain_loss_account_id, reserve_account_id, capitalisation_threshold,
         threshold_source, valid_from)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16) returning id`,
      [
        ctx.companyId,
        i.code,
        i.nameEn,
        i.nameAr,
        i.method,
        i.lifeMonths ?? null,
        i.rate ?? null,
        i.residualPct,
        i.assetAccountId,
        i.accumulatedAccountId,
        i.expenseAccountId,
        i.gainLossAccountId,
        i.reserveAccountId,
        i.capitalisationThreshold,
        i.thresholdSource,
        i.validFrom,
      ],
    );
  },
});

async function newAsset(
  ctx: CommandContext,
  a: {
    category: CategoryRow;
    nameEn: string;
    nameAr: string;
    serial?: string;
    billId?: string;
    billLineId?: string;
    origin: 'bill' | 'opening' | 'manual' | 'transfer';
    cost: string;
    costTx: string;
    currency: string;
    rate: string;
    residual?: string;
    openingAccumulated?: string;
    inServiceOn: string;
    depreciationFrom?: string;
    remainingMonths?: number;
    location?: string;
    custodianPartyId?: string;
    costCentreId?: string | null;
    businessLineId?: string | null;
    projectId?: string | null;
    branchId?: string | null;
  },
) {
  const dec = await decimalsOf(ctx, await baseCurrency(ctx));
  const residual =
    a.residual ??
    (await calc(ctx, 'round($1::numeric * $2::numeric / 100, $3::int)', [
      a.cost,
      a.category.residual_pct,
      dec,
    ]));
  const number = await draw(ctx, SERIES.asset, a.inServiceOn);
  return one<{ id: string; number: string }>(
    ctx,
    `insert into assets.asset (company_id, number, category_id, name_en, name_ar, serial, bill_id, bill_line_id, origin, cost, cost_tx,
        currency, rate_to_base, residual, opening_accumulated, in_service_on, depreciation_from, remaining_months, location,
        custodian_party_id, cost_centre_id, business_line_id, project_id, branch_id)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24) returning id, number`,
    [
      ctx.companyId,
      number,
      a.category.id,
      a.nameEn,
      a.nameAr,
      a.serial ?? null,
      a.billId ?? null,
      a.billLineId ?? null,
      a.origin,
      a.cost,
      a.costTx,
      a.currency,
      a.rate,
      residual,
      a.openingAccumulated ?? '0',
      a.inServiceOn,
      a.depreciationFrom ?? a.inServiceOn,
      a.remainingMonths ?? null,
      a.location ?? null,
      a.custodianPartyId ?? null,
      a.costCentreId ?? null,
      a.businessLineId ?? null,
      a.projectId ?? null,
      a.branchId ?? null,
    ],
  );
}

/** An asset entered by hand or from an opening balance (base currency). It is a draft until it is activated. */
export const createAsset = defineCommand({
  name: 'assets.asset.create',
  permission: 'assets.asset.create',
  schema: z.object({
    categoryId: uuid,
    nameEn: z.string().trim().min(1),
    nameAr: z.string().trim().min(1),
    serial: z.string().optional(),
    origin: z.enum(['manual', 'opening']).default('manual'),
    cost: money,
    residual: money.optional(),
    inServiceOn: iso,
    /** Opening assets: what was already depreciated, the first month still to depreciate, and the life left. */
    openingAccumulated: money.optional(),
    depreciationFrom: iso.optional(),
    remainingMonths: z.number().int().positive().optional(),
    location: z.string().optional(),
    custodianPartyId: uuid.optional(),
    costCentreId: uuid.optional(),
    businessLineId: uuid.optional(),
    projectId: uuid.optional(),
    branchId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const category = await categoryOf(ctx, i.categoryId);
    const base = await baseCurrency(ctx);
    const a = await newAsset(ctx, { ...i, category, costTx: i.cost, currency: base, rate: '1' });
    await ctx.emit('assets.asset.created', { assetId: a.id });
    return a;
  },
});

/**
 * The acquisitions worklist (§3.1 step 1): a bill line on a category's asset account whose net, in the base currency,
 * reaches that category's dated capitalisation threshold becomes a draft asset linked to the bill line. Run again, it
 * creates nothing twice.
 */
export const scanBillForAssets = defineCommand({
  name: 'assets.acquisition.scan',
  permission: 'assets.asset.create',
  schema: z.object({ billId: uuid }),
  async handler(ctx, i) {
    const b = await rows<{ currency: string; rate_to_base: string; invoice_date: string; number: string }>(
      ctx,
      "select currency::text, rate_to_base::text, invoice_date::text, number from ap.bill where company_id=$1 and id=$2 and kind='bill' and status<>'cancelled'",
      [ctx.companyId, i.billId],
    );
    if (!b[0]) throw new CommandError('not_found', 'The bill does not exist or is not a bill');
    const dec = await decimalsOf(ctx, await baseCurrency(ctx));
    const lines = await rows<{
      id: string;
      line_no: number;
      description: string;
      account_id: string;
      net: string;
      cost_centre_id: string | null;
      business_line_id: string | null;
    }>(
      ctx,
      `select id, line_no, description, account_id, net::text, cost_centre_id, business_line_id
         from ap.bill_line where company_id=$1 and bill_id=$2 and active order by line_no`,
      [ctx.companyId, i.billId],
    );
    const created: string[] = [];
    for (const l of lines) {
      const cat = await rows<CategoryRow>(
        ctx,
        `select id, code, method, life_months, rate::text, residual_pct::text, asset_account_id, accumulated_account_id, expense_account_id,
                gain_loss_account_id, reserve_account_id, capitalisation_threshold::text
           from assets.category where company_id=$1 and asset_account_id=$2 and active and valid_from <= $3::date
          order by valid_from desc limit 1`,
        [ctx.companyId, l.account_id, b[0].invoice_date],
      );
      if (!cat[0]) continue;
      const cost = await baseOf(ctx, l.net, b[0].rate_to_base, dec);
      if ((await calc(ctx, '$1::numeric < $2::numeric', [cost, cat[0].capitalisation_threshold])) === 'true')
        continue;
      const has = await rows(ctx, 'select 1 from assets.asset where company_id=$1 and bill_line_id=$2', [
        ctx.companyId,
        l.id,
      ]);
      if (has.length) continue;
      const a = await newAsset(ctx, {
        category: cat[0],
        nameEn: l.description,
        nameAr: l.description,
        billId: i.billId,
        billLineId: l.id,
        origin: 'bill',
        cost,
        costTx: l.net,
        currency: b[0].currency,
        rate: b[0].rate_to_base,
        inServiceOn: b[0].invoice_date,
        costCentreId: l.cost_centre_id,
        businessLineId: l.business_line_id,
      });
      created.push(a.id);
    }
    return { created };
  },
});

/** Puts an asset in service: it gets its first schedule anchor and depreciates from its start month (§3.1 step 2). */
export const activateAsset = defineCommand({
  name: 'assets.asset.activate',
  permission: 'assets.asset.activate',
  schema: z.object({ assetId: uuid }),
  async handler(ctx, i) {
    const a = await assetOf(ctx, i.assetId);
    if (a.status !== 'draft') throw new CommandError('validation', 'Only a draft asset can be activated');
    const c = await categoryOf(ctx, a.category_id);
    const nbv = await calc(ctx, '$1::numeric - $2::numeric', [a.cost, a.opening_accumulated]);
    await rows(
      ctx,
      `insert into assets.schedule_anchor (company_id, asset_id, from_month, nbv, months, kind)
       values ($1,$2,$3,$4,$5,'start')`,
      [
        ctx.companyId,
        a.id,
        firstOfMonth(a.depreciation_from),
        nbv,
        c.method === 'straight_line' ? (a.remaining_months ?? c.life_months) : null,
      ],
    );
    await ctx.updateWithVersion('assets.asset', a.id, a.version, {
      status: 'in_service',
      activated_on: a.in_service_on,
    });
    await ctx.emit('assets.asset.activated', { assetId: a.id });
    return { activated: true };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Depreciation (§3.2)

/** The monthly run of one period: posts once, does nothing when run again, and waits in the worklist if the period is closed. */
export const runDepreciation = defineCommand({
  name: 'assets.depreciation.run',
  permission: 'assets.depreciation.run',
  schema: z.object({ periodId: uuid }),
  async handler(ctx, i) {
    const p = await one<{ starts_on: string; ends_on: string; ledger_state: string; assets_state: string }>(
      ctx,
      'select starts_on::text, ends_on::text, ledger_state, assets_state from ledger.period where company_id=$1 and id=$2',
      [ctx.companyId, i.periodId],
    );
    const live = await rows<{ id: string; status: string; version: number; total: string }>(
      ctx,
      "select id, status, version, total::text from assets.depreciation_run where company_id=$1 and period_id=$2 and active and status in ('posted','blocked')",
      [ctx.companyId, i.periodId],
    );
    if (live[0]?.status === 'posted')
      return { runId: live[0].id, status: 'posted' as const, total: live[0].total, alreadyPosted: true };
    if (p.ledger_state === 'closed' || p.assets_state === 'closed') {
      if (live[0]) return { runId: live[0].id, status: 'blocked' as const, total: '0', alreadyPosted: false };
      const r = await one<{ id: string }>(
        ctx,
        `insert into assets.depreciation_run (company_id, period_id, month, status, reason)
         values ($1,$2,$3,'blocked','The period is closed for fixed assets') returning id`,
        [ctx.companyId, i.periodId, p.starts_on],
      );
      await ctx.emit('assets.depreciation.blocked', { runId: r.id, periodId: i.periodId });
      return { runId: r.id, status: 'blocked' as const, total: '0', alreadyPosted: false };
    }
    const due = await rows<{
      asset_id: string;
      amount: string;
      accumulated: string;
      expense_account_id: string;
      accumulated_account_id: string;
      cost_centre_id: string | null;
      business_line_id: string | null;
      project_id: string | null;
      branch_id: string | null;
    }>(
      ctx,
      `select asset_id, amount::text, accumulated::text, expense_account_id, accumulated_account_id, cost_centre_id, business_line_id,
              project_id, branch_id from assets.due($1,$2::date)`,
      [ctx.companyId, p.starts_on],
    );
    // A cost centre must be valid in the month it is charged (§5 rule 7).
    for (const d of due)
      if (d.cost_centre_id) {
        const ok = await one<{ ok: boolean }>(
          ctx,
          `select exists (select 1 from org.cost_centre where company_id=$1 and id=$2 and valid_from <= $4::date
                           and (valid_to is null or valid_to >= $3::date)) as ok`,
          [ctx.companyId, d.cost_centre_id, p.starts_on, p.ends_on],
        );
        if (!ok.ok)
          throw new CommandError('validation', 'A cost centre of an asset is not valid in this month');
      }
    let runId: string;
    let runVersion: number;
    if (live[0]) {
      runId = live[0].id;
      runVersion = live[0].version;
    } else {
      const r = await one<{ id: string }>(
        ctx,
        `insert into assets.depreciation_run (company_id, period_id, month, status) values ($1,$2,$3,'posted') returning id`,
        [ctx.companyId, i.periodId, p.starts_on],
      );
      runId = r.id;
      runVersion = 1;
    }
    let total = '0';
    let entryId: string | null = null;
    if (due.length) {
      const groups = new Map<string, { d: (typeof due)[number]; amount: string }>();
      for (const d of due) {
        const key = [
          d.expense_account_id,
          d.accumulated_account_id,
          d.cost_centre_id,
          d.business_line_id,
          d.project_id,
          d.branch_id,
        ].join('|');
        const g = groups.get(key) ?? { d, amount: '0' };
        g.amount = await calc(ctx, '$1::numeric + $2::numeric', [g.amount, d.amount]);
        groups.set(key, g);
        total = await calc(ctx, '$1::numeric + $2::numeric', [total, d.amount]);
      }
      const lines: PostLine[] = [];
      for (const g of groups.values()) {
        const dims = {
          costCentreId: g.d.cost_centre_id ?? undefined,
          businessLineId: g.d.business_line_id ?? undefined,
          projectId: g.d.project_id ?? undefined,
          branchId: g.d.branch_id ?? undefined,
        };
        lines.push({
          accountId: g.d.expense_account_id,
          debit: g.amount,
          description: 'Depreciation',
          ...dims,
        });
        lines.push({
          accountId: g.d.accumulated_account_id,
          credit: g.amount,
          description: 'Accumulated depreciation',
          ...dims,
        });
      }
      entryId = await postEntry(ctx, {
        journalType: 'general',
        entryDate: p.ends_on,
        group: 'assets',
        sourceType: 'assets.depreciation_run',
        sourceId: runId,
        memo: `Depreciation ${p.starts_on.slice(0, 7)}`,
        lines,
      });
      for (const d of due)
        await rows(
          ctx,
          `insert into assets.depreciation_row (company_id, run_id, asset_id, month, amount, accumulated, cost_centre_id, business_line_id, project_id, branch_id)
           values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
          [
            ctx.companyId,
            runId,
            d.asset_id,
            p.starts_on,
            d.amount,
            d.accumulated,
            d.cost_centre_id,
            d.business_line_id,
            d.project_id,
            d.branch_id,
          ],
        );
    }
    await ctx.updateWithVersion('assets.depreciation_run', runId, runVersion, {
      status: 'posted',
      total,
      asset_count: due.length,
      entry_id: entryId,
      reason: null,
    });
    await ctx.emit('assets.depreciation.posted', { runId, periodId: i.periodId, total });
    return { runId, status: 'posted' as const, total, alreadyPosted: false };
  },
});

/** A posted run is reversed, never edited (§5 rule 5): its entry is reversed and its months become free to run again. */
export const reverseDepreciationRun = defineCommand({
  name: 'assets.depreciation.reverse',
  permission: 'assets.depreciation.reverse',
  schema: z.object({ runId: uuid, reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const r = await one<{ status: string; version: number; entry_id: string | null }>(
      ctx,
      'select status, version, entry_id from assets.depreciation_run where company_id=$1 and id=$2',
      [ctx.companyId, i.runId],
    );
    if (r.status !== 'posted') throw new CommandError('validation', 'Only a posted run can be reversed');
    const later = await rows(
      ctx,
      `select 1 from assets.depreciation_row x join assets.depreciation_run y on y.company_id=x.company_id and y.id=x.run_id
        where x.company_id=$1 and not x.reversed and x.month > (select month from assets.depreciation_run where company_id=$1 and id=$2) limit 1`,
      [ctx.companyId, i.runId],
    );
    if (later.length) throw new CommandError('validation', 'Reverse the later months first');
    const reversal = r.entry_id ? await reverseEntry(ctx, r.entry_id, i.reason) : null;
    await rows(ctx, 'update assets.depreciation_row set reversed=true where company_id=$1 and run_id=$2', [
      ctx.companyId,
      i.runId,
    ]);
    await ctx.updateWithVersion('assets.depreciation_run', i.runId, r.version, {
      status: 'reversed',
      reversal_entry_id: reversal,
      reason: i.reason,
    });
    await ctx.emit('assets.depreciation.reversed', { runId: i.runId });
    return { reversed: true };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Revaluation (§3.3)

export const revalueAsset = defineCommand({
  name: 'assets.asset.revalue',
  permission: 'assets.revaluation.approve',
  schema: z.object({
    assetId: uuid,
    /** The first day of the month the new value applies from. */
    effectiveMonth: iso,
    newValue: money,
    newLifeMonths: z.number().int().positive().optional(),
    reason: z.string().trim().min(3),
  }),
  async handler(ctx, i) {
    const month = firstOfMonth(i.effectiveMonth);
    const a = await assetOf(ctx, i.assetId);
    if (a.status !== 'in_service')
      throw new CommandError('validation', 'Only an asset in service can be revalued');
    const c = await categoryOf(ctx, a.category_id);
    if ((await calc(ctx, '$1::numeric < $2::numeric', [i.newValue, a.residual])) === 'true')
      throw new CommandError('validation', 'The new value is below the residual value');
    // Never retroactive: everything before the month is posted, and nothing from it on is.
    const later = await rows(
      ctx,
      'select 1 from assets.depreciation_row where company_id=$1 and asset_id=$2 and month >= $3::date and not reversed limit 1',
      [ctx.companyId, a.id, month],
    );
    if (later.length)
      throw new CommandError(
        'validation',
        'Depreciation is already posted from that month; a revaluation is never retroactive',
      );
    const open = await one<{ n: number }>(
      ctx,
      "select assets.unposted_through($1,$2,($3::date - interval '1 month')::date) as n",
      [ctx.companyId, a.id, month],
    );
    if (open.n > 0) throw new CommandError('validation', 'Run the depreciation up to the month before first');
    const book = await one<{ nbv: string }>(ctx, 'select nbv::text from assets.book($1,$2)', [
      ctx.companyId,
      a.id,
    ]);
    const diff = await calc(ctx, '$1::numeric - $2::numeric', [i.newValue, book.nbv]);
    if (Number(diff) === 0) throw new CommandError('validation', 'The new value equals the book value');
    const abs = await calc(ctx, 'abs($1::numeric)', [diff]);
    const up = Number(diff) > 0;
    const dims = dimsOf(a);
    const entryId = await postEntry(ctx, {
      journalType: 'general',
      entryDate: month,
      group: 'assets',
      sourceType: 'assets.revaluation',
      sourceId: randomUUID(),
      memo: `Revaluation ${a.number}`,
      lines: [
        {
          accountId: c.asset_account_id,
          ...(up ? { debit: abs } : { credit: abs }),
          description: `Revaluation ${a.number}`,
          ...dims,
        },
        {
          accountId: c.reserve_account_id,
          ...(up ? { credit: abs } : { debit: abs }),
          description: `Revaluation reserve ${a.number}`,
          ...dims,
        },
      ],
    });
    // The schedule restarts from the month on the new value, over the life that is left (or the one given).
    let months: number | null = null;
    if (c.method === 'straight_line') {
      const anchor = await one<{ from_month: string; months: number }>(
        ctx,
        `select from_month::text, months from assets.schedule_anchor where company_id=$1 and asset_id=$2 and active and from_month <= $3::date
          order by from_month desc limit 1`,
        [ctx.companyId, a.id, month],
      );
      const left = anchor.months - monthsBetween(anchor.from_month, month);
      months = i.newLifeMonths ?? left;
      if (months <= 0)
        throw new CommandError('validation', 'The asset has no life left; give a new life in months');
    }
    await rows(
      ctx,
      `insert into assets.revaluation (company_id, asset_id, effective_month, old_value, new_value, difference, new_life_months, reason, entry_id, approved_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
      [
        ctx.companyId,
        a.id,
        month,
        book.nbv,
        i.newValue,
        diff,
        i.newLifeMonths ?? null,
        i.reason,
        entryId,
        ctx.actor.userId,
      ],
    );
    await rows(
      ctx,
      `insert into assets.schedule_anchor (company_id, asset_id, from_month, nbv, months, kind, reason)
       values ($1,$2,$3,$4,$5,'revaluation',$6)
       on conflict (company_id, asset_id, from_month) do nothing`,
      [ctx.companyId, a.id, month, i.newValue, months, i.reason],
    );
    await ctx.emit('assets.asset.revalued', { assetId: a.id, difference: diff });
    return { difference: diff, entryId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Transfer and custody (§3.4, §3.7)

/** Location, cost centre, business line, branch or custodian from a date: depreciation follows the cost centre from then. */
export const transferAsset = defineCommand({
  name: 'assets.asset.transfer',
  permission: 'assets.transfer.create',
  schema: z.object({
    assetId: uuid,
    effectiveDate: iso,
    toCostCentreId: uuid.optional(),
    toBusinessLineId: uuid.optional(),
    toBranchId: uuid.optional(),
    toLocation: z.string().optional(),
    toCustodianPartyId: uuid.optional(),
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const a = await assetOf(ctx, i.assetId);
    if (a.status !== 'in_service')
      throw new CommandError('validation', 'Only an asset in service can be transferred');
    const to = {
      cc: i.toCostCentreId ?? a.cost_centre_id,
      bl: i.toBusinessLineId ?? a.business_line_id,
      branch: i.toBranchId ?? a.branch_id,
      location: i.toLocation ?? a.location,
      custodian: i.toCustodianPartyId ?? a.custodian_party_id,
    };
    const t = await one<{ id: string }>(
      ctx,
      `insert into assets.transfer (company_id, asset_id, kind, effective_date, from_location, to_location, from_cost_centre_id, to_cost_centre_id,
         from_business_line_id, to_business_line_id, from_branch_id, to_branch_id, from_custodian_party_id, to_custodian_party_id, note)
       values ($1,$2,'internal',$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) returning id`,
      [
        ctx.companyId,
        a.id,
        i.effectiveDate,
        a.location,
        to.location,
        a.cost_centre_id,
        to.cc,
        a.business_line_id,
        to.bl,
        a.branch_id,
        to.branch,
        a.custodian_party_id,
        to.custodian,
        i.note ?? null,
      ],
    );
    await ctx.updateWithVersion('assets.asset', a.id, a.version, {
      cost_centre_id: to.cc,
      business_line_id: to.bl,
      branch_id: to.branch,
      location: to.location,
      custodian_party_id: to.custodian,
    });
    await ctx.emit('assets.asset.transferred', { assetId: a.id, transferId: t.id });
    return t;
  },
});

/** One custodian at a time; the handover records both people and the date (§3.7). */
export const handOverAsset = defineCommand({
  name: 'assets.asset.handover',
  permission: 'assets.handover.create',
  schema: z.object({ assetId: uuid, toPartyId: uuid, handedOn: iso, note: z.string().optional() }),
  async handler(ctx, i) {
    const a = await assetOf(ctx, i.assetId);
    if (a.status === 'disposed') throw new CommandError('validation', 'A disposed asset has no custodian');
    const h = await one<{ id: string }>(
      ctx,
      'insert into assets.handover (company_id, asset_id, from_party_id, to_party_id, handed_on, note) values ($1,$2,$3,$4,$5,$6) returning id',
      [ctx.companyId, a.id, a.custodian_party_id, i.toPartyId, i.handedOn, i.note ?? null],
    );
    await ctx.updateWithVersion('assets.asset', a.id, a.version, { custodian_party_id: i.toPartyId });
    return h;
  },
});

async function requireDepreciationPosted(ctx: CommandContext, a: AssetRow, onDate: string, what: string) {
  const open = await one<{ n: number }>(ctx, 'select assets.unposted_through($1,$2,$3::date) as n', [
    ctx.companyId,
    a.id,
    firstOfMonth(onDate),
  ]);
  if (open.n > 0)
    throw new CommandError(
      'validation',
      `Run the depreciation up to ${firstOfMonth(onDate).slice(0, 7)} before ${what}`,
    );
}

/**
 * To another company of the group (§3.4, decision 3): the asset leaves at its net book value against the intercompany
 * receivable account the seller names, and the other company accepts the offer with its own command. The two sides meet
 * only in the offer; neither command writes the other company's tables.
 */
export const transferAssetToCompany = defineCommand({
  name: 'assets.asset.transfer_company',
  permission: 'assets.transfer.create',
  schema: z.object({
    assetId: uuid,
    toCompanyId: uuid,
    effectiveDate: iso,
    receivableAccountId: uuid,
  }),
  async handler(ctx, i) {
    const a = await assetOf(ctx, i.assetId);
    if (a.status !== 'in_service')
      throw new CommandError('validation', 'Only an asset in service can be transferred');
    const grouped = await one<{ ok: boolean }>(
      ctx,
      'select consol.group_parent($1) is not null and consol.group_parent($1) is not distinct from consol.group_parent($2) and $1 <> $2 as ok',
      [ctx.companyId, i.toCompanyId],
    );
    if (!grouped.ok) throw new CommandError('validation', 'The two companies are not in the same group');
    await requireDepreciationPosted(ctx, a, i.effectiveDate, 'transferring');
    const c = await categoryOf(ctx, a.category_id);
    const book = await one<{ gross: string; accumulated: string; nbv: string }>(
      ctx,
      'select gross::text, accumulated::text, nbv::text from assets.book($1,$2)',
      [ctx.companyId, a.id],
    );
    const anchor = await rows<{ from_month: string; months: number | null }>(
      ctx,
      `select from_month::text, months from assets.schedule_anchor where company_id=$1 and asset_id=$2 and active and from_month <= $3::date
        order by from_month desc limit 1`,
      [ctx.companyId, a.id, firstOfMonth(i.effectiveDate)],
    );
    const left =
      c.method === 'straight_line' && anchor[0]?.months
        ? Math.max(
            anchor[0].months -
              monthsBetween(anchor[0].from_month, addMonths(firstOfMonth(i.effectiveDate), 1)),
            1,
          )
        : null;
    const dims = dimsOf(a);
    const base = await baseCurrency(ctx);
    const lines: PostLine[] = (
      [
        {
          accountId: c.accumulated_account_id,
          debit: book.accumulated,
          description: `Transfer ${a.number}`,
          ...dims,
        },
        {
          accountId: i.receivableAccountId,
          debit: book.nbv,
          description: `Intercompany transfer ${a.number}`,
          ...dims,
        },
        { accountId: c.asset_account_id, credit: book.gross, description: `Transfer ${a.number}`, ...dims },
      ] as PostLine[]
    ).filter((l) => Number(l.debit ?? l.credit ?? 0) > 0);
    const entryId = await postEntry(ctx, {
      journalType: 'general',
      entryDate: i.effectiveDate,
      group: 'assets',
      sourceType: 'assets.transfer_company',
      sourceId: randomUUID(),
      memo: `Intercompany transfer ${a.number}`,
      lines,
    });
    const t = await one<{ id: string }>(
      ctx,
      `insert into assets.transfer (company_id, asset_id, kind, effective_date, to_company_id, gross_cost, accumulated, nbv, currency,
         remaining_months, state, entry_id)
       values ($1,$2,'company',$3,$4,$5,$6,$7,$8,$9,'offered',$10) returning id`,
      [
        ctx.companyId,
        a.id,
        i.effectiveDate,
        i.toCompanyId,
        book.gross,
        book.accumulated,
        book.nbv,
        base,
        left,
        entryId,
      ],
    );
    await ctx.updateWithVersion('assets.asset', a.id, a.version, {
      status: 'disposed',
      disposed_on: i.effectiveDate,
    });
    await ctx.emit('assets.asset.transferred', {
      assetId: a.id,
      transferId: t.id,
      toCompanyId: i.toCompanyId,
    });
    return { transferId: t.id, entryId, nbv: book.nbv };
  },
});

/** The buyer's own command: it registers the asset in its books with the seller's history, against its own payable. */
export const acceptAssetTransfer = defineCommand({
  name: 'assets.asset.accept_transfer',
  permission: 'assets.asset.create',
  schema: z.object({
    transferId: uuid,
    categoryId: uuid,
    payableAccountId: uuid,
    costCentreId: uuid.optional(),
    businessLineId: uuid.optional(),
    location: z.string().optional(),
  }),
  async handler(ctx, i) {
    const o = await rows<{
      transfer_id: string;
      effective_date: string;
      name_en: string;
      name_ar: string;
      gross_cost: string;
      accumulated: string;
      nbv: string;
      currency: string;
      residual: string;
      in_service_on: string;
      remaining_months: number | null;
      state: string;
    }>(
      ctx,
      `select transfer_id, effective_date::text, name_en, name_ar, gross_cost::text, accumulated::text, nbv::text, currency::text,
              residual::text, in_service_on::text, remaining_months, state from assets.my_offers($1) where transfer_id=$2`,
      [ctx.companyId, i.transferId],
    );
    const offer = o[0];
    if (!offer || offer.state !== 'offered')
      throw new CommandError('validation', 'No open asset offer to accept');
    const c = await categoryOf(ctx, i.categoryId);
    const base = await baseCurrency(ctx);
    const dec = await decimalsOf(ctx, base);
    let rate = '1';
    if (offer.currency !== base) {
      const r = await lookupRate(ctx, offer.currency, base, offer.effective_date);
      if (!r)
        throw new CommandError(
          'validation',
          `No dated rate from ${offer.currency} to ${base} on ${offer.effective_date}`,
        );
      rate = r.rate;
    }
    // Both sides translate separately and the cost is their sum, so the entry always balances.
    const acc = await baseOf(ctx, offer.accumulated, rate, dec);
    const nbv = await baseOf(ctx, offer.nbv, rate, dec);
    const cost = await calc(ctx, '$1::numeric + $2::numeric', [acc, nbv]);
    const residual = await baseOf(ctx, offer.residual, rate, dec);
    const start = addMonths(firstOfMonth(offer.effective_date), 1);
    const a = await newAsset(ctx, {
      category: c,
      nameEn: offer.name_en,
      nameAr: offer.name_ar,
      origin: 'transfer',
      cost,
      costTx: cost,
      currency: base,
      rate: '1',
      residual,
      openingAccumulated: acc,
      inServiceOn: offer.in_service_on,
      depreciationFrom: start,
      remainingMonths: offer.remaining_months ?? undefined,
      location: i.location,
      costCentreId: i.costCentreId,
      businessLineId: i.businessLineId,
    });
    const dims = { costCentreId: i.costCentreId, businessLineId: i.businessLineId };
    const lines: PostLine[] = (
      [
        { accountId: c.asset_account_id, debit: cost, description: `Transfer in ${a.number}`, ...dims },
        { accountId: c.accumulated_account_id, credit: acc, description: `Transfer in ${a.number}`, ...dims },
        {
          accountId: i.payableAccountId,
          credit: nbv,
          description: `Intercompany transfer ${a.number}`,
          ...dims,
        },
      ] as PostLine[]
    ).filter((l) => Number(l.debit ?? l.credit ?? 0) > 0);
    const entryId = await postEntry(ctx, {
      journalType: 'general',
      entryDate: offer.effective_date,
      group: 'assets',
      sourceType: 'assets.transfer_in',
      sourceId: a.id,
      memo: `Intercompany transfer in ${a.number}`,
      lines,
    });
    await rows(ctx, 'select assets.offer_accept($1,$2,$3)', [ctx.companyId, i.transferId, a.id]);
    // The asset arrives already in service, with its history as its opening balance.
    const asset = await assetOf(ctx, a.id);
    await rows(
      ctx,
      `insert into assets.schedule_anchor (company_id, asset_id, from_month, nbv, months, kind)
       values ($1,$2,$3,$4,$5,'start')`,
      [
        ctx.companyId,
        a.id,
        start,
        nbv,
        c.method === 'straight_line' ? (offer.remaining_months ?? c.life_months) : null,
      ],
    );
    await ctx.updateWithVersion('assets.asset', a.id, asset.version, {
      status: 'in_service',
      activated_on: offer.effective_date,
    });
    await ctx.emit('assets.asset.transferred', { assetId: a.id, transferId: i.transferId, received: true });
    return { assetId: a.id, entryId, payable: nbv };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Disposal (§3.6)

/**
 * A sale creates a sales invoice in receivables (its line credits the category's gain and loss account) and the
 * disposal entry takes the asset's net book value out against that same account, so the account carries the gain or the
 * loss; a scrap posts the loss. Depreciation must be posted up to the disposal month; it stops after it.
 */
export const disposeAsset = defineCommand({
  name: 'assets.asset.dispose',
  permission: 'assets.disposal.approve',
  schema: z.object({
    assetId: uuid,
    disposedOn: iso,
    kind: z.enum(['sale', 'scrap']),
    proceeds: money.optional(),
    customerId: uuid.optional(),
    taxCode: z.string().optional(),
    memo: z.string().optional(),
  }),
  async handler(ctx, i) {
    const a = await assetOf(ctx, i.assetId);
    if (a.status !== 'in_service')
      throw new CommandError('validation', 'Only an asset in service can be disposed of');
    await requireDepreciationPosted(ctx, a, i.disposedOn, 'disposing');
    const c = await categoryOf(ctx, a.category_id);
    const book = await one<{ gross: string; accumulated: string; nbv: string }>(
      ctx,
      'select gross::text, accumulated::text, nbv::text from assets.book($1,$2)',
      [ctx.companyId, a.id],
    );
    let proceeds = '0';
    let invoiceId: string | null = null;
    if (i.kind === 'sale') {
      if (!i.customerId || !i.proceeds || Number(i.proceeds) <= 0 || !i.taxCode)
        throw new CommandError('validation', 'A sale needs a customer, the proceeds and a tax code');
      const inv = await createInvoiceDocument(ctx, {
        kind: 'invoice',
        customerId: i.customerId,
        issueDate: i.disposedOn,
        currency: await baseCurrency(ctx),
        businessLineId: a.business_line_id ?? undefined,
        memo: i.memo ?? `Sale of ${a.number}`,
        lines: [
          {
            description: `Sale of ${a.number} ${a.name_en}`,
            quantity: '1',
            unitPrice: i.proceeds,
            discount: '0',
            taxCode: i.taxCode,
            incomeAccountId: c.gain_loss_account_id,
            costCentreId: a.cost_centre_id ?? undefined,
            businessLineId: a.business_line_id ?? undefined,
          },
        ],
      });
      invoiceId = inv.id;
      proceeds = i.proceeds;
      await ctx.emit('ar.invoice.issued', { invoiceId: inv.id });
    }
    const dims = dimsOf(a);
    const lines: PostLine[] = (
      [
        {
          accountId: c.accumulated_account_id,
          debit: book.accumulated,
          description: `Disposal ${a.number}`,
          ...dims,
        },
        { accountId: c.gain_loss_account_id, debit: book.nbv, description: `Disposal ${a.number}`, ...dims },
        { accountId: c.asset_account_id, credit: book.gross, description: `Disposal ${a.number}`, ...dims },
      ] as PostLine[]
    ).filter((l) => Number(l.debit ?? l.credit ?? 0) > 0);
    const entryId = await postEntry(ctx, {
      journalType: 'general',
      entryDate: i.disposedOn,
      group: 'assets',
      sourceType: 'assets.disposal',
      sourceId: a.id,
      memo: `Disposal ${a.number}`,
      lines,
    });
    const gainLoss = await calc(ctx, '$1::numeric - $2::numeric', [proceeds, book.nbv]);
    await rows(
      ctx,
      `insert into assets.disposal (company_id, asset_id, disposed_on, kind, proceeds, invoice_id, nbv, gain_loss, entry_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9)`,
      [ctx.companyId, a.id, i.disposedOn, i.kind, proceeds, invoiceId, book.nbv, gainLoss, entryId],
    );
    await ctx.updateWithVersion('assets.asset', a.id, a.version, {
      status: 'disposed',
      disposed_on: i.disposedOn,
    });
    await ctx.emit('assets.asset.disposed', { assetId: a.id, kind: i.kind, gainLoss });
    return { gainLoss, nbv: book.nbv, invoiceId, entryId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Count (§3.5)

export const openAssetCount = defineCommand({
  name: 'assets.count.open',
  permission: 'assets.count.create',
  schema: z.object({ location: z.string().trim().min(1), countedOn: iso }),
  async handler(ctx, i) {
    const s = await one<{ id: string }>(
      ctx,
      'insert into assets.count_session (company_id, location, counted_on) values ($1,$2,$3) returning id',
      [ctx.companyId, i.location, i.countedOn],
    );
    const l = await rows(
      ctx,
      `insert into assets.count_line (company_id, session_id, asset_id)
       select company_id, $3, id from assets.asset where company_id=$1 and active and status='in_service' and location=$2 returning id`,
      [ctx.companyId, i.location, s.id],
    );
    return { sessionId: s.id, expected: l.length };
  },
});

/** Staff confirm by scan or tick; an asset that was not on the list becomes an extra. */
export const recordAssetCount = defineCommand({
  name: 'assets.count.record',
  permission: 'assets.count.edit',
  schema: z.object({
    sessionId: uuid,
    results: z
      .array(z.object({ assetId: uuid, state: z.enum(['found', 'damaged']), note: z.string().optional() }))
      .min(1),
  }),
  async handler(ctx, i) {
    const s = await one<{ status: string }>(
      ctx,
      'select status from assets.count_session where company_id=$1 and id=$2',
      [ctx.companyId, i.sessionId],
    );
    if (s.status !== 'open') throw new CommandError('validation', 'The count is completed');
    for (const r of i.results) {
      const line = await rows<{ id: string; version: number; expected: boolean }>(
        ctx,
        'select id, version, expected from assets.count_line where company_id=$1 and session_id=$2 and asset_id=$3',
        [ctx.companyId, i.sessionId, r.assetId],
      );
      if (line[0]) {
        await ctx.updateWithVersion('assets.count_line', line[0].id, line[0].version, {
          found_state: r.state,
          note: r.note ?? null,
        });
      } else {
        await rows(
          ctx,
          `insert into assets.count_line (company_id, session_id, asset_id, expected, found_state, note) values ($1,$2,$3,false,$4,$5)`,
          [
            ctx.companyId,
            i.sessionId,
            r.assetId,
            r.state === 'damaged' ? 'damaged' : 'extra',
            r.note ?? null,
          ],
        );
      }
    }
    return { recorded: i.results.length };
  },
});

/** Closing the count: what was not confirmed is missing. Missing, extra and damaged assets are the differences worklist. */
export const completeAssetCount = defineCommand({
  name: 'assets.count.complete',
  permission: 'assets.count.edit',
  schema: z.object({ sessionId: uuid }),
  async handler(ctx, i) {
    const s = await one<{ status: string; version: number }>(
      ctx,
      'select status, version from assets.count_session where company_id=$1 and id=$2',
      [ctx.companyId, i.sessionId],
    );
    if (s.status !== 'open') throw new CommandError('validation', 'The count is already completed');
    await rows(
      ctx,
      "update assets.count_line set found_state='missing' where company_id=$1 and session_id=$2 and found_state='pending'",
      [ctx.companyId, i.sessionId],
    );
    await ctx.updateWithVersion('assets.count_session', i.sessionId, s.version, {
      status: 'completed',
      completed_at: new Date().toISOString(),
    });
    const diff = await rows<{ asset_id: string; found_state: string }>(
      ctx,
      "select asset_id, found_state from assets.count_line where company_id=$1 and session_id=$2 and found_state in ('missing','extra','damaged') and not resolved",
      [ctx.companyId, i.sessionId],
    );
    await ctx.emit('assets.count.completed', { sessionId: i.sessionId, differences: diff.length });
    return { differences: diff };
  },
});

/** A difference is resolved by a transfer, a disposal or a note; the note is recorded here. */
export const resolveCountDifference = defineCommand({
  name: 'assets.count.resolve',
  permission: 'assets.count.edit',
  schema: z.object({ sessionId: uuid, assetId: uuid, note: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const l = await one<{ id: string; version: number }>(
      ctx,
      'select id, version from assets.count_line where company_id=$1 and session_id=$2 and asset_id=$3',
      [ctx.companyId, i.sessionId, i.assetId],
    );
    await ctx.updateWithVersion('assets.count_line', l.id, l.version, { resolved: true, note: i.note });
    return { resolved: true };
  },
});
