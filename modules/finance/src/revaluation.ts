import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { lookupRate, one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import { baseCurrency, calc, decimalsOf, iso, postEntry, resolve, uuid } from './posting';

// Multi-currency revaluation (general-ledger.md §3.6 rule 3, §10 check 7). At a period end the foreign-currency
// balances of the receivable and payable control accounts and of the bank-linked ledger accounts are revalued at the
// period-end rate. The difference posts to the unrealised difference account and is reversed on the next day, so the
// realised difference is always measured against the original document rates.

/** Assumption (recorded for the owner): the period-end rate is the dated "month_end" rate; when none exists the daily rate of that day is used. */
export const REVALUATION_RATE_TYPE = 'month_end';
export const REVALUATION_FALLBACK_RATE_TYPE = 'daily';

type Group = 'ar' | 'ap' | 'banks';
const SOURCE: Record<Group, string> = { ar: 'ar', ap: 'ap', banks: 'ledger' };

type Balance = {
  account_id: string;
  party_id: string | null;
  currency: string;
  control_source: string | null;
  tx: string;
  base: string;
};

const isMonthEnd = (d: string) => {
  const t = new Date(`${d}T00:00:00Z`);
  const n = new Date(t.getTime() + 86400000);
  return n.getUTCDate() === 1;
};
const addDay = (d: string) =>
  new Date(new Date(`${d}T00:00:00Z`).getTime() + 86400000).toISOString().slice(0, 10);

/** Is the period of this date open for the group? Reversals are posted automatically only into open periods. */
async function openFor(ctx: CommandContext, on: string, group: Group): Promise<boolean> {
  const r = await rows<{ s: string }>(
    ctx,
    `select ledger.period_state(p, $3) as s from ledger.period p where p.company_id=$1 and p.active and $2::date between p.starts_on and p.ends_on`,
    [ctx.companyId, on, group],
  );
  return r[0]?.s === 'open';
}

type EntryRow = {
  id: string;
  module_group: Group;
  entry_id: string;
  reversal_entry_id: string | null;
  version: number;
};

/** Posts the mirror of each pending entry of the run whose period is open (or all of them when forced). */
async function reversePending(ctx: CommandContext, runId: string, force: boolean) {
  const run = await one<{ id: string; reversal_date: string; version: number; state: string }>(
    ctx,
    'select id, reversal_date::text, version, state from ledger.revaluation_run where company_id=$1 and id=$2',
    [ctx.companyId, runId],
  );
  const entries = await rows<EntryRow>(
    ctx,
    `select id, module_group, entry_id, reversal_entry_id, version from ledger.revaluation_entry where company_id=$1 and run_id=$2 order by module_group`,
    [ctx.companyId, runId],
  );
  for (const e of entries) {
    if (e.reversal_entry_id) continue;
    if (!force && !(await openFor(ctx, run.reversal_date, e.module_group))) continue;
    const lines = await rows<{
      account_id: string;
      debit: string;
      credit: string;
      party_id: string | null;
      description: string | null;
      currency: string;
      amount_tx: string;
      rate_to_base: string;
    }>(
      ctx,
      `select account_id, debit::text, credit::text, party_id, description, currency::text, amount_tx::text, rate_to_base::text from ledger.line where company_id=$1 and entry_id=$2 order by line_no`,
      [ctx.companyId, e.entry_id],
    );
    const id = await postEntry(ctx, {
      journalType: 'general',
      entryDate: run.reversal_date,
      group: e.module_group,
      sourceType: `${SOURCE[e.module_group]}.revaluation_reversal`,
      sourceId: runId,
      memo: `Reversal of the currency revaluation of the run ${runId.slice(0, 8)}`,
      lines: lines.map((l) => ({
        accountId: l.account_id,
        debit: Number(l.credit) !== 0 ? l.credit : undefined,
        credit: Number(l.debit) !== 0 ? l.debit : undefined,
        partyId: l.party_id ?? undefined,
        description: l.description ?? undefined,
        currency: l.currency,
        amountTx: l.amount_tx,
        rateToBase: l.rate_to_base,
      })),
    });
    await ctx.updateWithVersion('ledger.revaluation_entry', e.id, e.version, { reversal_entry_id: id });
  }
  const left = await one<{ n: string }>(
    ctx,
    'select count(*)::text as n from ledger.revaluation_entry where company_id=$1 and run_id=$2 and reversal_entry_id is null',
    [ctx.companyId, runId],
  );
  if (left.n === '0' && run.state !== 'reversed')
    await ctx.updateWithVersion('ledger.revaluation_run', runId, run.version, {
      state: 'reversed',
      reversed_at: new Date().toISOString(),
    });
  return Number(left.n);
}

export const runRevaluation = defineCommand({
  name: 'ledger.revaluation.run',
  permission: 'ledger.revaluation.create',
  schema: z.object({
    asOf: iso,
    // Limits the run to some currencies (used by tests and by a partial rerun); empty means all foreign currencies.
    currencies: z.array(z.string().length(3)).optional(),
    memo: z.string().optional(),
  }),
  async handler(ctx, i) {
    const dup = await rows<{ id: string }>(
      ctx,
      'select id from ledger.revaluation_run where company_id=$1 and as_of=$2 and active',
      [ctx.companyId, i.asOf],
    );
    if (dup[0]) throw new CommandError('validation', `The currencies are already revalued as of ${i.asOf}`);
    const base = await baseCurrency(ctx);
    const baseDec = await decimalsOf(ctx, base);
    const bal = await rows<Balance>(
      ctx,
      `select l.account_id, l.party_id, l.currency::text, a.control_source,
              sum(case when l.debit > 0 then l.amount_tx else -l.amount_tx end)::text as tx,
              sum(l.debit - l.credit)::text as base
         from ledger.line l
         join ledger.entry e on e.company_id = l.company_id and e.id = l.entry_id
         join ledger.account a on a.company_id = l.company_id and a.id = l.account_id
        where l.company_id = $1 and e.entry_date <= $2::date and l.currency <> $3
          and ($4::text[] is null or l.currency::text = any($4))
          and (a.control_source in ('ar','ap')
               or l.account_id in (select ledger_account_id from bank.account where company_id = $1 and active))
        group by l.account_id, l.party_id, l.currency, a.control_source
       having sum(case when l.debit > 0 then l.amount_tx else -l.amount_tx end) <> 0 or sum(l.debit - l.credit) <> 0
        order by l.currency, l.account_id`,
      [ctx.companyId, i.asOf, base, i.currencies?.length ? i.currencies : null],
    );
    // One rate per currency and date: month-end rate when the date is a month end, else (or when missing) the daily rate.
    const rates = new Map<string, { rate: string; kind: string; date: string }>();
    const missing: string[] = [];
    for (const cur of new Set(bal.map((b) => b.currency))) {
      const needed = bal.some((b) => b.currency === cur && Number(b.tx) !== 0);
      if (!needed) continue;
      let r = isMonthEnd(i.asOf) ? await lookupRate(ctx, cur, base, i.asOf, REVALUATION_RATE_TYPE) : null;
      r ??= await lookupRate(ctx, cur, base, i.asOf, REVALUATION_FALLBACK_RATE_TYPE);
      if (r) rates.set(cur, { rate: r.rate, kind: r.kind, date: r.rate_date });
      else missing.push(cur);
    }
    if (missing.length)
      throw new CommandError(
        'validation',
        `No dated rate to ${base} on ${i.asOf} for ${missing.join(', ')}; enter the period-end rate first`,
      );
    const reversalDate = addDay(i.asOf);
    const calcLines: Array<{
      b: Balance;
      group: Group;
      rate: string;
      kind: string;
      rateDate: string;
      revalued: string;
      diff: string;
    }> = [];
    for (const b of bal) {
      const r = rates.get(b.currency);
      const rate = r?.rate ?? '1';
      const revalued =
        Number(b.tx) === 0
          ? '0'
          : await calc(ctx, 'round($1::numeric * $2::numeric, $3::int)', [b.tx, rate, baseDec]);
      const diff = await calc(ctx, 'round($1::numeric - $2::numeric, $3::int)', [revalued, b.base, baseDec]);
      if (Number(diff) === 0) continue;
      const group: Group = b.control_source === 'ar' ? 'ar' : b.control_source === 'ap' ? 'ap' : 'banks';
      calcLines.push({
        b,
        group,
        rate,
        kind: r?.kind ?? 'none',
        rateDate: r?.date ?? i.asOf,
        revalued,
        diff,
      });
    }
    const total = await one<{ v: string }>(
      ctx,
      'select coalesce(sum(x::numeric),0)::text as v from unnest($1::text[]) x',
      [calcLines.map((c) => c.diff)],
    );
    const run = await one<{ id: string }>(
      ctx,
      `insert into ledger.revaluation_run (company_id, as_of, rate_type, total_difference, reversal_date, memo)
       values ($1,$2,$3,$4,$5,$6) returning id`,
      [ctx.companyId, i.asOf, REVALUATION_RATE_TYPE, total.v, reversalDate, i.memo ?? null],
    );
    for (const c of calcLines)
      await one(
        ctx,
        `insert into ledger.revaluation_line (company_id, run_id, account_id, party_id, currency, balance_tx, carried_base, rate, rate_kind, rate_date, revalued_base, difference)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) returning id`,
        [
          ctx.companyId,
          run.id,
          c.b.account_id,
          c.b.party_id,
          c.b.currency,
          c.b.tx,
          c.b.base,
          c.rate,
          c.kind,
          c.rateDate,
          c.revalued,
          c.diff,
        ],
      );
    const unrealised = calcLines.length
      ? await resolve(ctx, 'ledger.revaluation', 'fx_unrealised', i.asOf)
      : '';
    for (const group of ['ar', 'ap', 'banks'] as Group[]) {
      const part = calcLines.filter((c) => c.group === group);
      if (!part.length) continue;
      let gain = '0';
      let loss = '0';
      const lines = [];
      for (const c of part) {
        const up = Number(c.diff) > 0; // the foreign balance is worth more: debit the account, credit unrealised
        const abs = await calc(ctx, 'abs($1::numeric)', [c.diff]);
        if (up) gain = await calc(ctx, '$1::numeric + $2::numeric', [gain, abs]);
        else loss = await calc(ctx, '$1::numeric + $2::numeric', [loss, abs]);
        lines.push({
          accountId: c.b.account_id,
          // A revaluation line moves the base value only: it carries the currency (a bank account takes nothing else) with no foreign amount.
          currency: c.b.currency,
          amountTx: '0',
          rateToBase: c.rate,
          rateDate: c.rateDate,
          debit: up ? abs : undefined,
          credit: up ? undefined : abs,
          partyId: c.b.party_id ?? undefined,
          description: `Revaluation ${c.b.currency} at ${c.rate}`,
        });
      }
      if (Number(gain) !== 0)
        lines.push({ accountId: unrealised, credit: gain, description: 'Unrealised gain' });
      if (Number(loss) !== 0)
        lines.push({ accountId: unrealised, debit: loss, description: 'Unrealised loss' });
      const entryId = await postEntry(ctx, {
        journalType: 'general',
        entryDate: i.asOf,
        group,
        sourceType: `${SOURCE[group]}.revaluation`,
        sourceId: run.id,
        memo: `Currency revaluation as of ${i.asOf}`,
        lines,
      });
      await one(
        ctx,
        `insert into ledger.revaluation_entry (company_id, run_id, module_group, entry_id) values ($1,$2,$3,$4) returning id`,
        [ctx.companyId, run.id, group, entryId],
      );
    }
    // The reversal goes in at once when the next period is open; otherwise it waits for the reverse command.
    const pending = await reversePending(ctx, run.id, false);
    await ctx.emit('ledger.revaluation.posted', { runId: run.id, asOf: i.asOf, lines: calcLines.length });
    return { id: run.id, total: total.v, lines: calcLines.length, pendingReversals: pending };
  },
});

export const reverseRevaluation = defineCommand({
  name: 'ledger.revaluation.reverse',
  permission: 'ledger.revaluation.create',
  schema: z.object({ runId: uuid }),
  async handler(ctx, i) {
    const pending = await reversePending(ctx, i.runId, true);
    await ctx.emit('ledger.revaluation.reversed', { runId: i.runId });
    return { pendingReversals: pending };
  },
});
