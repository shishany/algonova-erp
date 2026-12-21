import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { lookupRate, one, rows } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';
import { baseCurrency, baseOf, calc, decimalsOf, iso, money, uuid } from './posting';

// Budgets and budget control (budgets.md §3, §5, §10). Every write is a command. Not built here: the approval
// scenarios of the workflow engine (the approving rights stand in for them), upload and copy-with-uplift, spreading
// by phasing, project and branch control, purchase-order commitments (phase 06) and the screens.

const period = z.number().int().min(1).max(13);

/** Algonova's starting control: warn for expense accounts, none for income (budgets.md §5 rule 5, decision 1). */
export async function provisionBudgets(admin: pg.Pool, companyId: string): Promise<void> {
  for (const [type, mode] of [
    ['expense', 'warn'],
    ['income', 'none'],
  ] as const)
    await admin.query(
      `insert into budget.control_setting (company_id, account_type, mode, period_basis, valid_from, source_ref, source)
       select $1,$2::text,$3::text,'monthly',date '2026-01-01','Owner decision, 9 Dec 2026 (ADR-0010 / budgets.md §11)','seed'
        where not exists (select 1 from budget.control_setting where company_id=$1 and account_type=$2)`,
      [companyId, type, mode],
    );
}

export const createBudget = defineCommand({
  name: 'budget.budget.create',
  permission: 'budget.budget.create',
  schema: z.object({ fiscalYear: z.number().int(), name: z.string().trim().min(1) }),
  async handler(ctx, i) {
    const has = await rows(
      ctx,
      'select 1 from budget.budget where company_id=$1 and fiscal_year=$2 and active',
      [ctx.companyId, i.fiscalYear],
    );
    if (has.length) throw new CommandError('validation', `There is already a budget for ${i.fiscalYear}`);
    const r = await one<{ id: string }>(
      ctx,
      'insert into budget.budget (company_id, fiscal_year, name) values ($1,$2,$3) returning id',
      [ctx.companyId, i.fiscalYear, i.name],
    );
    await ctx.emit('budget.budget.created', { budgetId: r.id });
    return r;
  },
});

/** A new draft version: the original (once) or a forecast. A revision is made with `reviseBudget`. */
export const createBudgetVersion = defineCommand({
  name: 'budget.version.create',
  permission: 'budget.version.create',
  schema: z.object({
    budgetId: uuid,
    kind: z.enum(['original', 'forecast']),
    validFrom: iso,
    /** The date the budget rates are looked up on (the version's budget rate set). */
    rateDate: iso,
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const n = await one<{ n: number }>(
      ctx,
      'select coalesce(max(number),0)::int + 1 as n from budget.version where company_id=$1 and budget_id=$2',
      [ctx.companyId, i.budgetId],
    );
    const r = await one<{ id: string }>(
      ctx,
      `insert into budget.version (company_id, budget_id, kind, number, valid_from, rate_date, note)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [ctx.companyId, i.budgetId, i.kind, n.n, i.validFrom, i.rateDate, i.note ?? null],
    );
    return { ...r, number: n.n };
  },
});

const lineInput = z.object({
  accountId: uuid,
  costCentreId: uuid.optional(),
  businessLineId: uuid.optional(),
  projectId: uuid.optional(),
  branchId: uuid.optional(),
  periodNo: period,
  amount: money,
  /** The currency the amount is planned in; converted at the version's budget rate and stored with it. */
  currency: z.string().length(3).optional(),
});

/**
 * Saves lines into a draft version (idempotent per key and month: a second save of the same key changes its amount).
 * The right is the cost centre owner's; what a person may write is decided by the row policies of the table.
 */
export const saveBudgetLines = defineCommand({
  name: 'budget.line.save',
  permission: 'budget.line.create_own',
  schema: z.object({ versionId: uuid, lines: z.array(lineInput).min(1).max(1000) }),
  async handler(ctx, i) {
    const v = await rows<{ status: string; rate_date: string }>(
      ctx,
      'select status, rate_date::text from budget.version where company_id=$1 and id=$2',
      [ctx.companyId, i.versionId],
    );
    if (!v[0]) throw new CommandError('not_found', 'The budget version does not exist or is not visible');
    if (v[0].status !== 'draft')
      throw new CommandError('validation', 'The lines of an approved version cannot change; make a revision');
    const base = await baseCurrency(ctx);
    const baseDec = await decimalsOf(ctx, base);
    let saved = 0;
    for (const l of i.lines) {
      const currency = l.currency ?? base;
      let rate = '1';
      let rateDate: string | null = null;
      let rateSource: string | null = null;
      if (currency !== base) {
        const r = await lookupRate(ctx, currency, base, v[0].rate_date, 'budget');
        if (!r)
          throw new CommandError(
            'validation',
            `No budget rate from ${currency} to ${base} on ${v[0].rate_date}`,
          );
        rate = r.rate;
        rateDate = r.rate_date;
        rateSource = r.kind;
      }
      const amountBase = await baseOf(ctx, l.amount, rate, baseDec);
      const existing = await rows<{ id: string; version: number }>(
        ctx,
        `select id, version from budget.line
          where company_id=$1 and version_id=$2 and account_id=$3 and period_no=$4 and active
            and cost_centre_id is not distinct from $5 and business_line_id is not distinct from $6
            and project_id is not distinct from $7 and branch_id is not distinct from $8`,
        [
          ctx.companyId,
          i.versionId,
          l.accountId,
          l.periodNo,
          l.costCentreId ?? null,
          l.businessLineId ?? null,
          l.projectId ?? null,
          l.branchId ?? null,
        ],
      );
      if (existing[0]) {
        await ctx.updateWithVersion('budget.line', existing[0].id, existing[0].version, {
          amount: amountBase,
          currency,
          amount_tx: l.amount,
          rate_to_base: rate,
          rate_date: rateDate,
          rate_source: rateSource,
        });
      } else {
        await rows(
          ctx,
          `insert into budget.line (company_id, version_id, account_id, cost_centre_id, business_line_id, project_id, branch_id,
                                    period_no, amount, currency, amount_tx, rate_to_base, rate_date, rate_source)
           values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
          [
            ctx.companyId,
            i.versionId,
            l.accountId,
            l.costCentreId ?? null,
            l.businessLineId ?? null,
            l.projectId ?? null,
            l.branchId ?? null,
            l.periodNo,
            amountBase,
            currency,
            l.amount,
            rate,
            rateDate,
            rateSource,
          ],
        );
      }
      saved++;
    }
    return { saved };
  },
});

/** The owner approves a draft: an original becomes the budget, a revision supersedes the version it revises. */
export const approveBudgetVersion = defineCommand({
  name: 'budget.version.approve',
  permission: 'budget.version.approve',
  schema: z.object({ versionId: uuid }),
  async handler(ctx, i) {
    const v = await one<{
      id: string;
      status: string;
      kind: string;
      version: number;
      revises_version_id: string | null;
    }>(
      ctx,
      'select id, status, kind, version, revises_version_id from budget.version where company_id=$1 and id=$2',
      [ctx.companyId, i.versionId],
    );
    if (v.status !== 'draft') throw new CommandError('validation', 'Only a draft version can be approved');
    const n = await one<{ n: number }>(
      ctx,
      'select count(*)::int as n from budget.line where company_id=$1 and version_id=$2 and active',
      [ctx.companyId, i.versionId],
    );
    if (n.n === 0) throw new CommandError('validation', 'A budget version without lines cannot be approved');
    await ctx.updateWithVersion('budget.version', v.id, v.version, {
      status: 'approved',
      approved_by: ctx.actor.userId,
      approved_at: new Date().toISOString(),
    });
    if (v.revises_version_id) {
      const old = await one<{ id: string; version: number; status: string }>(
        ctx,
        'select id, version, status from budget.version where company_id=$1 and id=$2',
        [ctx.companyId, v.revises_version_id],
      );
      if (old.status === 'approved')
        await ctx.updateWithVersion('budget.version', old.id, old.version, { status: 'superseded' });
    }
    await ctx.emit('budget.version.approved', { versionId: v.id, kind: v.kind });
    return { approved: true };
  },
});

/** A revision: a copy of an approved version with its lines, as a draft; the earlier version stays for comparison. */
export const reviseBudget = defineCommand({
  name: 'budget.version.revise',
  permission: 'budget.version.create',
  schema: z.object({
    versionId: uuid,
    validFrom: iso,
    rateDate: iso.optional(),
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const v = await one<{ budget_id: string; status: string; kind: string; rate_date: string }>(
      ctx,
      'select budget_id, status, kind, rate_date::text from budget.version where company_id=$1 and id=$2',
      [ctx.companyId, i.versionId],
    );
    if (v.kind === 'forecast' || !['approved', 'superseded'].includes(v.status))
      throw new CommandError('validation', 'Only an approved original or revision can be revised');
    const open = await rows(
      ctx,
      "select 1 from budget.version where company_id=$1 and budget_id=$2 and status='draft' and kind='revised' and active",
      [ctx.companyId, v.budget_id],
    );
    if (open.length) throw new CommandError('validation', 'There is already a revision in draft');
    const n = await one<{ n: number }>(
      ctx,
      'select coalesce(max(number),0)::int + 1 as n from budget.version where company_id=$1 and budget_id=$2',
      [ctx.companyId, v.budget_id],
    );
    const r = await one<{ id: string }>(
      ctx,
      `insert into budget.version (company_id, budget_id, kind, number, valid_from, rate_date, revises_version_id, note)
       values ($1,$2,'revised',$3,$4,$5,$6,$7) returning id`,
      [ctx.companyId, v.budget_id, n.n, i.validFrom, i.rateDate ?? v.rate_date, i.versionId, i.note ?? null],
    );
    const copied = await rows(
      ctx,
      `insert into budget.line (company_id, version_id, account_id, cost_centre_id, business_line_id, project_id, branch_id,
                                period_no, amount, currency, amount_tx, rate_to_base, rate_date, rate_source)
       select company_id, $3, account_id, cost_centre_id, business_line_id, project_id, branch_id,
              period_no, amount, currency, amount_tx, rate_to_base, rate_date, rate_source
         from budget.line where company_id=$1 and version_id=$2 and active returning id`,
      [ctx.companyId, i.versionId, r.id],
    );
    return { id: r.id, number: n.n, copiedLines: copied.length };
  },
});

/** Dated control settings: a change is a new row from a new date, with its source. */
export const setBudgetControl = defineCommand({
  name: 'budget.control.set',
  permission: 'budget.control_setting.create',
  schema: z.object({
    accountType: z.enum(['asset', 'liability', 'equity', 'income', 'expense']),
    mode: z.enum(['none', 'warn', 'block']),
    periodBasis: z.enum(['monthly', 'quarterly', 'annual']).default('monthly'),
    validFrom: iso,
    sourceRef: z.string().trim().min(1),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      `insert into budget.control_setting (company_id, account_type, mode, period_basis, valid_from, source_ref)
       values ($1,$2,$3,$4,$5,$6)
       on conflict (company_id, account_type, valid_from) where active
       do update set mode = excluded.mode, period_basis = excluded.period_basis, source_ref = excluded.source_ref
       returning id`,
      [ctx.companyId, i.accountType, i.mode, i.periodBasis, i.validFrom, i.sourceRef],
    );
    return r;
  },
});

export const requestBudgetException = defineCommand({
  name: 'budget.exception.request',
  permission: 'budget.exception.create',
  schema: z.object({
    accountId: uuid,
    costCentreId: uuid.optional(),
    businessLineId: uuid.optional(),
    docDate: iso,
    amountOver: money,
    reason: z.string().trim().min(3),
  }),
  async handler(ctx, i) {
    if (Number(i.amountOver) <= 0) throw new CommandError('validation', 'The amount over must be above zero');
    const r = await one<{ id: string }>(
      ctx,
      `insert into budget.exception (company_id, account_id, cost_centre_id, business_line_id, doc_date, amount_over, reason)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [
        ctx.companyId,
        i.accountId,
        i.costCentreId ?? null,
        i.businessLineId ?? null,
        i.docDate,
        i.amountOver,
        i.reason,
      ],
    );
    await ctx.emit('budget.exception.requested', { exceptionId: r.id });
    return r;
  },
});

export const decideBudgetException = defineCommand({
  name: 'budget.exception.decide',
  permission: 'budget.exception.approve',
  schema: z.object({ exceptionId: uuid, approve: z.boolean(), note: z.string().optional() }),
  async handler(ctx, i) {
    const x = await one<{ id: string; state: string; version: number }>(
      ctx,
      'select id, state, version from budget.exception where company_id=$1 and id=$2',
      [ctx.companyId, i.exceptionId],
    );
    if (x.state !== 'requested') throw new CommandError('validation', 'The exception is already decided');
    await ctx.updateWithVersion('budget.exception', x.id, x.version, {
      state: i.approve ? 'approved' : 'rejected',
      decided_by: ctx.actor.userId,
      decided_at: new Date().toISOString(),
      decision_note: i.note ?? null,
    });
    if (i.approve) await ctx.emit('budget.exception.approved', { exceptionId: x.id });
    return { state: i.approve ? 'approved' : 'rejected' };
  },
});

export interface BudgetWarning {
  accountId: string;
  costCentreId: string | null;
  businessLineId: string | null;
  mode: 'warn' | 'block';
  available: string;
  over: string;
}

/**
 * The budget check of a bill or claim being approved (budgets.md §3.3). `lines` carry base-currency amounts. A warn
 * account only reports the overspend; a block account refuses unless an approved exception that covers the key and the
 * overspend is given, and the exceptions that were needed come back to be spent once the document exists.
 */
export async function controlBudget(
  ctx: CommandContext,
  p: {
    date: string;
    lines: Array<{
      accountId: string;
      costCentreId?: string | null;
      businessLineId?: string | null;
      amount: string;
    }>;
    exceptionIds?: string[];
    excludeClaimId?: string;
  },
): Promise<{ warnings: BudgetWarning[]; spend: string[] }> {
  const groups = new Map<
    string,
    { accountId: string; cc: string | null; bl: string | null; amount: string }
  >();
  for (const l of p.lines) {
    const key = `${l.accountId}|${l.costCentreId ?? ''}|${l.businessLineId ?? ''}`;
    const g = groups.get(key) ?? {
      accountId: l.accountId,
      cc: l.costCentreId ?? null,
      bl: l.businessLineId ?? null,
      amount: '0',
    };
    g.amount = await calc(ctx, '$1::numeric + $2::numeric', [g.amount, l.amount]);
    groups.set(key, g);
  }
  const warnings: BudgetWarning[] = [];
  const spend: string[] = [];
  const blocked: string[] = [];
  for (const g of groups.values()) {
    const c = await one<{ ctl_mode: string; avail_amount: string; over_amount: string }>(
      ctx,
      `select ctl_mode, avail_amount::text, over_amount::text from budget.check_line($1,$2,$3,$4,$5,$6::numeric,$7)`,
      [ctx.companyId, g.accountId, g.cc, g.bl, p.date, g.amount, p.excludeClaimId ?? null],
    );
    if (c.ctl_mode === 'none' || Number(c.over_amount) <= 0) continue;
    const w: BudgetWarning = {
      accountId: g.accountId,
      costCentreId: g.cc,
      businessLineId: g.bl,
      mode: c.ctl_mode as 'warn' | 'block',
      available: c.avail_amount,
      over: c.over_amount,
    };
    if (c.ctl_mode === 'warn') {
      warnings.push(w);
      continue;
    }
    let covered: string | undefined;
    for (const id of p.exceptionIds ?? []) {
      const ok = await one<{ ok: boolean }>(
        ctx,
        'select budget.exception_covers($1,$2,$3,$4,$5,$6::numeric) as ok',
        [ctx.companyId, id, g.accountId, g.cc, g.bl, c.over_amount],
      );
      if (ok.ok && !spend.includes(id)) {
        covered = id;
        break;
      }
    }
    if (covered) {
      spend.push(covered);
      warnings.push(w);
    } else blocked.push(`${c.over_amount} over (${c.avail_amount} available)`);
  }
  if (blocked.length)
    throw new CommandError(
      'validation',
      `Over budget: ${blocked.join('; ')}. Ask for a budget exception and enter the document once it is approved.`,
    );
  return { warnings, spend };
}

/** Spends the exceptions a document needed, once it exists. */
export async function spendBudgetExceptions(ctx: CommandContext, ids: string[], billId: string) {
  for (const id of ids) await rows(ctx, 'select budget.use_exception($1,$2,$3)', [ctx.companyId, id, billId]);
}
