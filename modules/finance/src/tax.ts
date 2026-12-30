import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';
import { baseCurrency, calc, decimalsOf, iso, postEntry, resolve, uuid, type PostLine } from './posting';

// Tax management (tax-management.md): the register built from posted documents, the return working paper with its
// checklist, filing and settlement. Input tax rows arrive with payables; withholding comes with supplier payments.

/** Money that may be negative: adjustments reduce or increase a box. */
const signed = z.string().regex(/^-?\d+(\.\d{1,4})?$/);

interface Period {
  id: string;
  starts_on: string;
  ends_on: string;
  status: 'open' | 'prepared' | 'filed';
  version: number;
  settlement_entry_id: string | null;
}

const periodOf = (ctx: CommandContext, id: string) =>
  one<Period & Record<string, unknown>>(
    ctx,
    `select id, starts_on::text, ends_on::text, status, version, settlement_entry_id
       from tax.return_period where company_id=$1 and id=$2`,
    [ctx.companyId, id],
  );

const notFiled = (p: Period) => {
  if (p.status === 'filed')
    throw new CommandError(
      'validation',
      'The return is filed; record the correction in the next open period',
    );
};

/** A change to the figures of a prepared return sends it back to open, to be prepared again. */
async function reopen(ctx: CommandContext, periodId: string) {
  const p = await periodOf(ctx, periodId);
  if (p.status === 'prepared')
    await ctx.updateWithVersion('tax.return_period', p.id, p.version, { status: 'open' });
}

// Taxed document lines that are not in the register yet, each with the period it belongs to: the one holding its tax
// date, or the next unfiled one when that period is already filed (§3.7). Payables adds its bill lines here.
const PENDING = `
  select l.id as source_id, i.id as document_id, i.number as document_number, i.entry_id, i.customer_id as party_id,
         l.tax_code, l.tax_rate, i.supply_date as tax_date, i.currency, i.rate_to_base,
         case when i.kind = 'credit_note' then -l.net else l.net end as base,
         case when i.kind = 'credit_note' then -l.tax_amount else l.tax_amount end as tax,
         t.id as period_id, t.id <> c.id as late
    from ar.invoice_line l
    join ar.invoice i on i.company_id = l.company_id and i.id = l.invoice_id
    join tax.return_period c on c.company_id = l.company_id and c.active and i.supply_date between c.starts_on and c.ends_on
    join lateral (select p.id from tax.return_period p
                   where p.company_id = l.company_id and p.active and p.starts_on >= c.starts_on and p.status <> 'filed'
                   order by p.starts_on limit 1) t on true
   where l.company_id = $1 and i.active and i.status not in ('draft', 'submitted', 'cancelled')
     and not exists (select 1 from tax.register_row r
                      where r.company_id = l.company_id and r.source_type = 'ar.invoice_line' and r.source_id = l.id)`;

/** Brings the register up to date with the posted documents. Safe to run again: a line is registered once. */
export async function syncRegister(ctx: CommandContext): Promise<number> {
  const dec = await decimalsOf(ctx, await baseCurrency(ctx));
  const added = await rows<{ period_id: string }>(
    ctx,
    `insert into tax.register_row (company_id, period_id, source_type, source_id, document_id, document_number, entry_id,
        tax_code, rate, direction, tax_date, party_id, currency, base, tax, base_company, tax_company, late)
     select $1, x.period_id, 'ar.invoice_line', x.source_id, x.document_id, x.document_number, x.entry_id, x.tax_code,
        x.tax_rate, 'output', x.tax_date, x.party_id, x.currency, x.base, x.tax,
        round(x.base * x.rate_to_base, $2::int), round(x.tax * x.rate_to_base, $2::int), x.late
       from (${PENDING}) x
     returning period_id`,
    [ctx.companyId, dec],
  );
  for (const id of new Set(added.map((a) => a.period_id))) await reopen(ctx, id);
  return added.length;
}

export const syncTaxRegister = defineCommand({
  name: 'tax.register.sync',
  permission: 'tax.register_row.create',
  schema: z.object({}),
  async handler(ctx) {
    return { added: await syncRegister(ctx) };
  },
});

export interface TaxBox {
  number: number;
  nameEn: string;
  nameAr: string;
  direction: 'output' | 'input';
  base: string;
  tax: string;
  adjustment: string;
  rows: number;
}
export interface WorkingPaper {
  boxes: TaxBox[];
  outputTax: string;
  inputTax: string;
  recoveryFactor: string;
  recoverableInputTax: string;
  /** Output tax less recoverable input tax; negative means refundable. */
  netPayable: string;
  checks: {
    /** Register rows whose tax code is in no return box. */
    withoutBox: number;
    /** Documents whose register tax differs from the tax their entry posted. */
    unreconciled: number;
    /** Postings on the tax accounts in the period that no register row explains (for example a manual journal). */
    unregistered: number;
  };
}

/** The boxes, totals and checklist of one period, from the register and the adjustments (§3.3). */
export async function returnWorkingPaper(ctx: CommandContext, periodId: string): Promise<WorkingPaper> {
  const p = await periodOf(ctx, periodId);
  const dec = await decimalsOf(ctx, await baseCurrency(ctx));
  const country = (
    await one<{ c: string }>(ctx, 'select country::text as c from core.company where id=$1', [ctx.companyId])
  ).c;
  const args = [ctx.companyId, periodId, country, p.ends_on, dec];
  const figures = `
    with reg as (
      select b.number, sum(r.base_company) as base, sum(r.tax_company) as tax, count(*) as n
        from tax.register_row r
        join tax.box_definition b on b.country = $3 and b.direction = r.direction and r.tax_code = any (b.tax_codes)
         and r.tax_date >= b.valid_from and (b.valid_to is null or r.tax_date <= b.valid_to)
       where r.company_id = $1 and r.period_id = $2 group by b.number),
    adj as (
      select box_number as number, sum(amount) as amount from tax.adjustment
       where company_id = $1 and period_id = $2 and active group by box_number),
    box as (
      select b.number, b.name_en, b.name_ar, b.direction,
             round(coalesce(reg.base, 0), $5::int) as base, round(coalesce(reg.tax, 0), $5::int) as tax,
             round(coalesce(adj.amount, 0), $5::int) as adjustment, coalesce(reg.n, 0)::int as rows
        from tax.box_definition b
        left join reg on reg.number = b.number
        left join adj on adj.number = b.number
       where b.country = $3 and b.valid_from <= $4::date and (b.valid_to is null or b.valid_to >= $4::date))`;
  const boxes = await rows<{
    number: number;
    name_en: string;
    name_ar: string;
    direction: 'output' | 'input';
    base: string;
    tax: string;
    adjustment: string;
    rows: number;
  }>(
    ctx,
    `${figures} select number, name_en, name_ar, direction, base::text, tax::text, adjustment::text, rows from box order by number`,
    args,
  );
  const totals = await one<{
    output: string;
    input: string;
    factor: string;
    recoverable: string;
    net: string;
  }>(
    ctx,
    `${figures},
     f as (select coalesce((select factor from tax.recovery_factor
                             where company_id = $1 and period_id = $2 and active), 1) as factor),
     t as (select round(coalesce(sum(tax + adjustment) filter (where direction = 'output'), 0), $5::int) as output,
                  round(coalesce(sum(tax + adjustment) filter (where direction = 'input'), 0), $5::int) as input from box)
     select t.output::text, t.input::text, f.factor::text, round(t.input * f.factor, $5::int)::text as recoverable,
            (t.output - round(t.input * f.factor, $5::int))::text as net
       from t cross join f`,
    args,
  );
  const checks = await one<{ without_box: number; unreconciled: number; unregistered: number }>(
    ctx,
    `with taxed as (
       select distinct account_id from ledger.posting_rule
        where company_id = $1 and role in ('tax_output', 'tax_input'))
     select
       (select count(*) from tax.register_row r
         where r.company_id = $1 and r.period_id = $2 and not exists (
           select 1 from tax.box_definition b where b.country = $3 and b.direction = r.direction
              and r.tax_code = any (b.tax_codes) and r.tax_date >= b.valid_from
              and (b.valid_to is null or r.tax_date <= b.valid_to)))::int as without_box,
       (select count(*) from (
          select r.entry_id, sum(r.tax_company) as registered from tax.register_row r
           where r.company_id = $1 and r.period_id = $2 and r.source_type = 'ar.invoice_line'
           group by r.entry_id) x
         where x.registered <> (select coalesce(sum(l.credit - l.debit), 0) from ledger.line l
                                 where l.company_id = $1 and l.entry_id = x.entry_id
                                   and l.account_id in (select account_id from taxed)))::int as unreconciled,
       (select count(*) from ledger.line l
          join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
         where l.company_id = $1 and l.account_id in (select account_id from taxed)
           and e.status = 'posted' and e.source_type not in ('tax.settlement', 'ledger.reversal')
           and e.entry_date between $4::date and $5::date
           and not exists (select 1 from tax.register_row r where r.company_id = $1 and r.entry_id = e.id))::int
         as unregistered`,
    [ctx.companyId, periodId, country, p.starts_on, p.ends_on],
  );
  return {
    boxes: boxes.map((b) => ({
      number: b.number,
      nameEn: b.name_en,
      nameAr: b.name_ar,
      direction: b.direction,
      base: b.base,
      tax: b.tax,
      adjustment: b.adjustment,
      rows: b.rows,
    })),
    outputTax: totals.output,
    inputTax: totals.input,
    recoveryFactor: totals.factor,
    recoverableInputTax: totals.recoverable,
    netPayable: totals.net,
    checks: {
      withoutBox: checks.without_box,
      unreconciled: checks.unreconciled,
      unregistered: checks.unregistered,
    },
  };
}

export const addTaxAdjustment = defineCommand({
  name: 'tax.adjustment.record',
  permission: 'tax.adjustment.create',
  schema: z.object({
    periodId: uuid,
    boxNumber: z.number().int().positive(),
    amount: signed,
    reason: z.string().trim().min(3),
    attachmentRef: z.string().optional(),
    /** The filed period the correction belongs to (§3.7). */
    linkedPeriodId: uuid.optional(),
  }),
  async handler(ctx, i) {
    notFiled(await periodOf(ctx, i.periodId));
    const box = await rows(
      ctx,
      `select 1 from tax.box_definition b join core.company c on c.country = b.country
        where c.id = $1 and b.number = $2`,
      [ctx.companyId, i.boxNumber],
    );
    if (!box[0]) throw new CommandError('validation', `The return has no box ${i.boxNumber}`);
    if (Number(i.amount) === 0) throw new CommandError('validation', 'The adjustment cannot be zero');
    const r = await one<{ id: string }>(
      ctx,
      `insert into tax.adjustment (company_id, period_id, box_number, amount, reason, attachment_ref, linked_period_id)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [
        ctx.companyId,
        i.periodId,
        i.boxNumber,
        i.amount,
        i.reason,
        i.attachmentRef ?? null,
        i.linkedPeriodId ?? null,
      ],
    );
    await reopen(ctx, i.periodId);
    await ctx.emit('tax.adjustment.recorded', { adjustmentId: r.id, periodId: i.periodId });
    return { id: r.id };
  },
});

export const setRecoveryFactor = defineCommand({
  name: 'tax.recovery_factor.set',
  // The finance manager's right. The second (owner) approval of §6 comes with the workflow scenario.
  permission: 'tax.recovery_factor.create',
  schema: z.object({
    periodId: uuid,
    factor: z.string().regex(/^(0(\.\d{1,4})?|1(\.0{1,4})?)$/),
    basis: z.string().trim().min(3),
    sourceRef: z.string().trim().min(3),
  }),
  async handler(ctx, i) {
    notFiled(await periodOf(ctx, i.periodId));
    const old = await rows<{ id: string; version: number }>(
      ctx,
      'select id, version from tax.recovery_factor where company_id=$1 and period_id=$2 and active',
      [ctx.companyId, i.periodId],
    );
    if (old[0])
      await ctx.updateWithVersion('tax.recovery_factor', old[0].id, old[0].version, { active: false });
    const r = await one<{ id: string }>(
      ctx,
      `insert into tax.recovery_factor (company_id, period_id, factor, basis, source_ref)
       values ($1,$2,$3,$4,$5) returning id`,
      [ctx.companyId, i.periodId, i.factor, i.basis, i.sourceRef],
    );
    await reopen(ctx, i.periodId);
    return { id: r.id };
  },
});

export const prepareReturn = defineCommand({
  name: 'tax.return.prepare',
  permission: 'tax.return_period.prepare',
  schema: z.object({ periodId: uuid }),
  async handler(ctx, i) {
    const period = await periodOf(ctx, i.periodId);
    notFiled(period);
    await syncRegister(ctx);
    const paper = await returnWorkingPaper(ctx, i.periodId);
    const { withoutBox, unreconciled, unregistered } = paper.checks;
    if (withoutBox || unreconciled || unregistered) {
      // Diagnostic detail only (no behaviour change): names the actual offending entries so this error is
      // actionable instead of a bare count. Temporary while the shared test fixture (`COMPANY.sa` reused across
      // every *.db.test.ts file) is investigated for cross-file register pollution.
      let detail = '';
      if (unregistered) {
        const offenders = await rows<{ entry_date: string; source_type: string; code: string }>(
          ctx,
          `select e.entry_date::text, e.source_type, a.code
             from ledger.line l
             join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
             join ledger.account a on a.id = l.account_id
            where l.company_id = $1
              and l.account_id in (select account_id from ledger.posting_rule
                                     where company_id = $1 and role in ('tax_output', 'tax_input'))
              and e.status = 'posted' and e.source_type not in ('tax.settlement', 'ledger.reversal')
              and e.entry_date between $2::date and $3::date
              and not exists (select 1 from tax.register_row r where r.company_id = $1 and r.entry_id = e.id)
            limit 5`,
          [ctx.companyId, period.starts_on, period.ends_on],
        );
        detail = offenders.length
          ? ` [unregistered: ${offenders.map((o) => `${o.entry_date} ${o.source_type} ${o.code}`).join('; ')}]`
          : '';
      }
      throw new CommandError(
        'validation',
        `The return cannot be prepared: ${withoutBox} lines in no box, ${unreconciled} documents not reconciled, ${unregistered} tax postings without a register line${detail}`,
      );
    }
    const old = await rows<{ id: string; version: number }>(
      ctx,
      'select id, version from tax.return_box_value where company_id=$1 and period_id=$2 and active',
      [ctx.companyId, i.periodId],
    );
    for (const o of old)
      await ctx.updateWithVersion('tax.return_box_value', o.id, o.version, { active: false });
    for (const b of paper.boxes)
      await rows(
        ctx,
        `insert into tax.return_box_value (company_id, period_id, box_number, base, tax, adjustment, rows_count)
         values ($1,$2,$3,$4,$5,$6,$7)`,
        [ctx.companyId, i.periodId, b.number, b.base, b.tax, b.adjustment, b.rows],
      );
    const p = await periodOf(ctx, i.periodId);
    await ctx.updateWithVersion('tax.return_period', p.id, p.version, {
      status: 'prepared',
      prepared_by: ctx.actor.userId,
      prepared_at: new Date().toISOString(),
      net_payable: paper.netPayable,
    });
    await ctx.emit('tax.period.prepared', { periodId: i.periodId });
    return { netPayable: paper.netPayable };
  },
});

export const fileReturn = defineCommand({
  name: 'tax.return.file',
  permission: 'tax.return_period.file',
  schema: z.object({ periodId: uuid, filedOn: iso, filingRef: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const p = await periodOf(ctx, i.periodId);
    if (p.status !== 'prepared') throw new CommandError('validation', 'Prepare the return before filing it');
    const waiting = await one<{ n: number }>(
      ctx,
      `select count(*)::int as n from (${PENDING}) x where x.period_id = $2`,
      [ctx.companyId, i.periodId],
    );
    if (waiting.n > 0)
      throw new CommandError(
        'validation',
        `${waiting.n} lines were posted after the return was prepared; prepare it again`,
      );
    await ctx.updateWithVersion('tax.return_period', p.id, p.version, {
      status: 'filed',
      filed_on: i.filedOn,
      filing_ref: i.filingRef,
    });
    // There is always a next period to take late documents (§3.2).
    const later = await rows(
      ctx,
      'select 1 from tax.return_period where company_id=$1 and starts_on > $2::date and active limit 1',
      [ctx.companyId, p.ends_on],
    );
    if (!later[0])
      await generatePeriods(ctx, Number(await calc(ctx, 'extract(year from $1::date + 1)', [p.ends_on])));
    await ctx.emit('tax.period.filed', { periodId: i.periodId });
    return { filed: true };
  },
});

/** Posts output and input tax of a filed return to the authority account, payable or refundable (§3.4). */
export const settleReturn = defineCommand({
  name: 'tax.return.settle',
  permission: 'tax.return_period.file',
  schema: z.object({ periodId: uuid, entryDate: iso.optional() }),
  async handler(ctx, i) {
    const p = await periodOf(ctx, i.periodId);
    if (p.status !== 'filed') throw new CommandError('validation', 'Only a filed return is settled');
    if (p.settlement_entry_id) return { entryId: p.settlement_entry_id };
    const on = i.entryDate ?? p.ends_on;
    const paper = await returnWorkingPaper(ctx, i.periodId);
    const s = await one<Record<string, string>>(
      ctx,
      `select coalesce(sum(tax) filter (where b.direction = 'output'), 0)::text as out_tax,
              coalesce(sum(tax) filter (where b.direction = 'input'), 0)::text as in_tax,
              coalesce(sum(adjustment) filter (where b.direction = 'output'), 0)::text as out_adj,
              coalesce(sum(adjustment) filter (where b.direction = 'input'), 0)::text as in_adj
         from jsonb_to_recordset($1::jsonb) as b (direction text, tax numeric, adjustment numeric)`,
      [JSON.stringify(paper.boxes)],
    );
    const unrecovered = await calc(ctx, '$1::numeric - $2::numeric', [
      paper.inputTax,
      paper.recoverableInputTax,
    ]);
    // Signed amounts: positive is a debit. Debits and credits balance because net = output - recoverable input.
    const parts: Array<[string, string]> = [
      ['tax_output', s.out_tax!],
      ['tax_input', await calc(ctx, '-($1::numeric)', [s.in_tax])],
      ['tax_adjustment', await calc(ctx, '$1::numeric - $2::numeric', [s.out_adj, s.in_adj])],
      ['tax_unrecovered', unrecovered],
      ['tax_payable', await calc(ctx, '-($1::numeric)', [paper.netPayable])],
    ];
    const lines: PostLine[] = [];
    for (const [role, amount] of parts) {
      if (Number(amount) === 0) continue;
      const abs = await calc(ctx, 'abs($1::numeric)', [amount]);
      lines.push({
        accountId: await resolve(ctx, 'tax.return.settled', role, on),
        ...(Number(amount) > 0 ? { debit: abs } : { credit: abs }),
        description: 'VAT settlement',
      });
    }
    if (lines.length === 0) return { entryId: null };
    const entryId = await postEntry(ctx, {
      journalType: 'general',
      entryDate: on,
      group: 'ledger',
      sourceType: 'tax.settlement',
      sourceId: i.periodId,
      memo: `VAT settlement ${p.starts_on} – ${p.ends_on}`,
      lines,
    });
    const now = await periodOf(ctx, i.periodId);
    await ctx.updateWithVersion('tax.return_period', now.id, now.version, { settlement_entry_id: entryId });
    await ctx.emit('tax.period.settled', { periodId: i.periodId, entryId });
    return { entryId };
  },
});

// ===============================================================================================================
// Periods and provisioning
const PERIODS_SQL = `
  insert into tax.return_period (company_id, starts_on, ends_on, due_on, source)
  select f.company_id, s::date, (s + f.step - interval '1 day')::date,
         (date_trunc('month', s + f.step + (f.due_months_after - 1) * interval '1 month') + interval '1 month - 1 day')::date, $3
    from (select company_id, due_months_after, valid_from, valid_to,
                 case frequency when 'monthly' then interval '1 month' else interval '3 months' end as step
            from tax.filing_profile where company_id = $1 and active) f
    cross join lateral generate_series(make_date($2, 1, 1)::timestamp, make_date($2, 12, 1)::timestamp, f.step) as s
   where s::date >= f.valid_from and (f.valid_to is null or s::date <= f.valid_to)
     and not exists (select 1 from tax.return_period p where p.company_id = f.company_id and p.active
                       and daterange(p.starts_on, p.ends_on, '[]') && daterange(s::date, (s + f.step - interval '1 day')::date, '[]'))`;

const generatePeriods = (ctx: CommandContext, year: number) =>
  rows(ctx, PERIODS_SQL, [ctx.companyId, year, 'system']);

export const generateReturnPeriods = defineCommand({
  name: 'tax.return_period.generate_year',
  permission: 'tax.return_period.create',
  schema: z.object({ year: z.number().int().min(2000).max(2100) }),
  async handler(ctx, i) {
    await generatePeriods(ctx, i.year);
    return { year: i.year };
  },
});

/** A Saudi company gets a quarterly filing profile and its return periods. Other countries wait for their adviser. */
export async function provisionTax(admin: pg.Pool, companyId: string, years: number[]): Promise<void> {
  await admin.query(
    `insert into tax.filing_profile (company_id, frequency, valid_from, source_ref, source)
     select id, 'quarterly', date '2026-01-01',
            'VAT Implementing Regulations: quarterly up to SAR 40 million of taxable supplies; to confirm with the tax adviser', 'seed'
       from core.company c where c.id = $1 and c.country = 'SA'
        and not exists (select 1 from tax.filing_profile f where f.company_id = c.id)`,
    [companyId],
  );
  for (const year of years) await admin.query(PERIODS_SQL, [companyId, year, 'seed']);
}
