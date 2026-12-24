import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { callCommand, one, rows, today } from '@algonova/masterdata';
import { issueNumber } from '@algonova/numbering';
import type pg from 'pg';
import { z } from 'zod';
import { proposeBlock } from './credit';
import { calc, decimalsOf, iso, money, uuid } from './posting';

// Collections and disputes, first slice (collections-and-disputes.md §3–§5, §10; decisions in ADR-0012). The schema owns
// reminders, contacts, promises and disputes; receivables keeps the invoice, receipt, aging, credit note and write-off
// commands, which this module only reads and refers to. Nothing here edits an invoice. Deferred: write-off proposals,
// letters and statements, contact consent by channel, the monthly root-cause report, KPIs and the screens.

export const SERIES_COLLECTIONS = { promise: 'collections.promise', dispute: 'collections.dispute' } as const;

async function setting(ctx: CommandContext, key: string, on: string, fallback: string): Promise<string> {
  const r = await rows<{ v: string }>(
    ctx,
    `select value::text as v from collections.setting where company_id=$1 and key=$2 and active and valid_from <= $3::date
      order by valid_from desc limit 1`,
    [ctx.companyId, key, on],
  );
  return r[0]?.v ?? fallback;
}

async function requireCustomerParty(ctx: CommandContext, customerId: string) {
  const r = await rows(
    ctx,
    "select 1 from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer' and active",
    [ctx.companyId, customerId],
  );
  if (!r[0]) throw new CommandError('validation', 'The party is not a customer');
}

/** One collection account per customer and company (§3.1); created on first need. */
async function ensureAccount(ctx: CommandContext, customerId: string): Promise<string> {
  const a = await rows<{ id: string }>(
    ctx,
    'select id from collections.account where company_id=$1 and customer_id=$2',
    [ctx.companyId, customerId],
  );
  if (a[0]) return a[0].id;
  await requireCustomerParty(ctx, customerId);
  return (
    await one<{ id: string }>(
      ctx,
      `insert into collections.account (company_id, customer_id, state, clear_since) values ($1,$2,'clear',$3) returning id`,
      [ctx.companyId, customerId, await today(ctx)],
    )
  ).id;
}

async function riskClass(ctx: CommandContext, customerId: string): Promise<string> {
  const r = await rows<{ risk_class: string }>(
    ctx,
    'select risk_class from credit.current_rating where company_id=$1 and customer_id=$2',
    [ctx.companyId, customerId],
  );
  return r[0]?.risk_class ?? 'unrated';
}

// ---------------------------------------------------------------------------------------------------------------
// Accounts, assignment and priority (§3.1, §3.2)

type OverdueRow = {
  customer_id: string;
  invoice_id: string;
  number: string;
  currency: string;
  due_date: string;
  days_past_due: number;
  collectable: string;
  outstanding: string;
  disputed: string;
  business_line_id: string | null;
};

/**
 * The nightly job: opens or updates one account per customer with a collectable overdue amount, takes the strategy from
 * the risk class (unrated uses the standard one), keeps the collector sticky, applies the assignment rules to the
 * rest and works out the priority with its reason. An account with nothing overdue for the dated days is closed (*clear*).
 */
export const refreshAccounts = defineCommand({
  name: 'collections.account.refresh',
  permission: 'collections.step.run',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const base = (
      await one<{ c: string }>(ctx, 'select base_currency::text as c from core.company where id=$1', [
        ctx.companyId,
      ])
    ).c;
    const baseDec = await decimalsOf(ctx, base);
    const od = await rows<OverdueRow>(
      ctx,
      `select customer_id, invoice_id, number, currency::text, due_date::text, days_past_due, collectable::text, outstanding::text,
              disputed::text, business_line_id
         from collections.overdue_on($2::date) where company_id=$1 and collectable > 0 order by customer_id, due_date`,
      [ctx.companyId, on],
    );
    const byCustomer = new Map<string, OverdueRow[]>();
    for (const r of od) byCustomer.set(r.customer_id, [...(byCustomer.get(r.customer_id) ?? []), r]);
    const weights = await rows<{ from_days: number; weight: string }>(
      ctx,
      `select from_days, weight::text from collections.priority_weight where company_id=$1 and active and valid_from <= $2::date
        order by from_days desc, valid_from desc`,
      [ctx.companyId, on],
    );
    const reduction = await setting(ctx, 'promise_reduction_pct', on, '0');
    let opened = 0;
    let updated = 0;
    for (const [customerId, inv] of byCustomer) {
      const cls = await riskClass(ctx, customerId);
      const strategy = (
        await rows<{ id: string }>(
          ctx,
          `select id from collections.strategy where company_id=$1 and active and $2 = any (risk_classes) and valid_from <= $3::date
              and $3::date <= coalesce(valid_to, 'infinity') order by valid_from desc limit 1`,
          [ctx.companyId, cls, on],
        )
      )[0]?.id;
      const existing = (
        await rows<{ id: string; state: string; collector_id: string | null }>(
          ctx,
          'select id, state, collector_id from collections.account where company_id=$1 and customer_id=$2',
          [ctx.companyId, customerId],
        )
      )[0];
      const total = inv.reduce<Record<string, string>>(
        (m, r) => ({ ...m, [r.currency]: m[r.currency] ?? '0' }),
        {},
      );
      for (const r of inv)
        total[r.currency] = await calc(ctx, '$1::numeric + $2::numeric', [total[r.currency]!, r.collectable]);
      const oldest = Math.max(...inv.map((r) => r.days_past_due));
      // Priority = collectable converted at the dated rate x the age weight, less the open-promise reduction (§3.2 step 2).
      let score = '0';
      let unconverted = false;
      for (const r of inv) {
        const w = weights.find((x) => x.from_days <= r.days_past_due)?.weight ?? '1';
        const rate =
          r.currency === base
            ? '1'
            : (
                await rows<{ r: string | null }>(
                  ctx,
                  'select (select rate from core.exchange_rate_lookup($1,$2,$3,$4::date,$5) limit 1)::text as r',
                  [ctx.companyId, r.currency, base, on, 'daily'],
                )
              )[0]?.r;
        if (!rate) {
          unconverted = true;
          continue;
        }
        const part = await calc(ctx, 'round($1::numeric * $2::numeric * $3::numeric, $4::int)', [
          r.collectable,
          rate,
          w,
          baseDec,
        ]);
        score = await calc(ctx, '$1::numeric + $2::numeric', [score, part]);
      }
      const promised = await rows<{ n: string | null }>(
        ctx,
        `select sum(l.amount - l.received_amount)::text as n from collections.promise p join collections.promise_line l on l.company_id=p.company_id and l.promise_id=p.id
          where p.company_id=$1 and p.customer_id=$2 and p.state='open' and l.state='open' and l.due_on >= $3::date and l.currency=$4`,
        [ctx.companyId, customerId, on, base],
      );
      const hasPromise = promised[0]?.n != null;
      if (hasPromise && Number(reduction) > 0)
        score = await calc(ctx, 'round(greatest($1::numeric * (1 - $2::numeric / 100), 0), $3::int)', [
          score,
          reduction,
          baseDec,
        ]);
      const reason = `${base} ${score}, ${oldest} days, ${hasPromise ? 'open promise' : 'no promise'}${unconverted ? ', some amounts have no dated rate' : ''}`;
      // Collector: sticky first, then the assignment rules in order (§3.1 step 3).
      let collector = existing?.collector_id ?? null;
      let why = 'sticky';
      if (!collector) {
        const rules = await rows<{
          id: string;
          collector_id: string;
          business_line_id: string | null;
          min_amount: string | null;
          max_amount: string | null;
          amount_currency: string | null;
        }>(
          ctx,
          `select id, collector_id, business_line_id, min_amount::text, max_amount::text, amount_currency::text from collections.assignment_rule
            where company_id=$1 and active and valid_from <= $2::date and $2::date <= coalesce(valid_to,'infinity') order by rule_order`,
          [ctx.companyId, on],
        );
        for (const r of rules) {
          if (r.business_line_id && !inv.some((x) => x.business_line_id === r.business_line_id)) continue;
          if (r.min_amount || r.max_amount) {
            const amt = total[r.amount_currency!];
            if (amt === undefined) continue;
            if (
              r.min_amount &&
              (await calc(ctx, '$1::numeric < $2::numeric', [amt, r.min_amount])) === 'true'
            )
              continue;
            if (
              r.max_amount &&
              (await calc(ctx, '$1::numeric > $2::numeric', [amt, r.max_amount])) === 'true'
            )
              continue;
          }
          collector = r.collector_id;
          why = `rule ${r.id}`;
          break;
        }
      }
      // The next step the strategy asks for (earliest not yet done) shown on the account.
      let nextAction: string | null = null;
      let nextOn: string | null = null;
      if (strategy) {
        const steps = await rows<{ id: string; kind: string; days_past_due: number }>(
          ctx,
          'select id, kind, days_past_due from collections.strategy_step where company_id=$1 and strategy_id=$2 and active order by days_past_due',
          [ctx.companyId, strategy],
        );
        for (const r of inv) {
          for (const s of steps) {
            const done = await rows(
              ctx,
              `select 1 from collections.reminder_log where company_id=$1 and invoice_id=$2 and step_id=$3 and result <> 'skipped' limit 1`,
              [ctx.companyId, r.invoice_id, s.id],
            );
            if (done[0]) continue;
            const due = await calc(ctx, '($1::date + $2::int)', [r.due_date, s.days_past_due]);
            if (!nextOn || due < nextOn) {
              nextOn = due;
              nextAction = s.kind;
            }
            break;
          }
        }
      }
      if (!existing) {
        const a = await one<{ id: string }>(
          ctx,
          `insert into collections.account (company_id, customer_id, strategy_id, collector_id, state, overdue_by_currency, oldest_days, priority, priority_reason, next_action, next_action_on)
           values ($1,$2,$3,$4,'active',$5::jsonb,$6,$7,$8,$9,$10) returning id`,
          [
            ctx.companyId,
            customerId,
            strategy ?? null,
            collector,
            JSON.stringify(total),
            oldest,
            score,
            reason,
            nextAction,
            nextOn,
          ],
        );
        if (collector)
          await rows(
            ctx,
            `insert into collections.assignment_history (company_id, account_id, collector_id, assigned_from, reason, assigned_by) values ($1,$2,$3,$4,$5,$6)`,
            [ctx.companyId, a.id, collector, on, why, ctx.actor.userId],
          );
        opened++;
      } else {
        const keepState = ['referred', 'on_hold'].includes(existing.state) ? existing.state : 'active';
        await rows(
          ctx,
          `update collections.account set strategy_id=$3, collector_id=$4, state=$5, overdue_by_currency=$6::jsonb, oldest_days=$7, priority=$8,
              priority_reason=$9, next_action=$10, next_action_on=$11, clear_since=null where company_id=$1 and id=$2`,
          [
            ctx.companyId,
            existing.id,
            strategy ?? null,
            collector,
            keepState,
            JSON.stringify(total),
            oldest,
            score,
            reason,
            nextAction,
            nextOn,
          ],
        );
        if (collector && collector !== existing.collector_id)
          await rows(
            ctx,
            `insert into collections.assignment_history (company_id, account_id, collector_id, assigned_from, reason, assigned_by) values ($1,$2,$3,$4,$5,$6)`,
            [ctx.companyId, existing.id, collector, on, why, ctx.actor.userId],
          );
        updated++;
      }
    }
    // Accounts with nothing collectable overdue: start the clear clock, and close after the dated days.
    const clearAfter = await setting(ctx, 'clear_after_days', on, '30');
    const quiet = await rows<{ id: string; clear_since: string | null }>(
      ctx,
      `select id, clear_since::text from collections.account where company_id=$1 and active and state in ('active') and customer_id <> all ($2::uuid[])`,
      [ctx.companyId, [...byCustomer.keys()]],
    );
    let cleared = 0;
    for (const q of quiet) {
      const since = q.clear_since ?? on;
      const gone = Number(await calc(ctx, '($1::date - $2::date)', [on, since]));
      const toClear = gone >= Number(clearAfter);
      await rows(
        ctx,
        `update collections.account set overdue_by_currency='{}'::jsonb, oldest_days=0, priority=0, priority_reason=null, next_action=null, next_action_on=null,
            clear_since=$3, state=$4 where company_id=$1 and id=$2`,
        [ctx.companyId, q.id, since, toClear ? 'clear' : 'active'],
      );
      if (toClear) cleared++;
    }
    return { opened, updated, cleared };
  },
});

export const assignCollector = defineCommand({
  name: 'collections.account.assign',
  permission: 'collections.account.reassign',
  schema: z.object({ customerId: uuid, collectorId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    const id = await ensureAccount(ctx, i.customerId);
    await rows(ctx, 'update collections.account set collector_id=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      id,
      i.collectorId,
    ]);
    // The previous collector stays in the history (§3.1 step 3).
    await rows(
      ctx,
      `insert into collections.assignment_history (company_id, account_id, collector_id, assigned_from, reason, assigned_by) values ($1,$2,$3,$4,$5,$6)`,
      [ctx.companyId, id, i.collectorId, await today(ctx), `manager: ${i.reason}`, ctx.actor.userId],
    );
    return { accountId: id };
  },
});

/** "Do not chase before": no step runs until the date (§3.3 step 5). Passing no date lifts it. */
export const holdAccount = defineCommand({
  name: 'collections.account.hold',
  permission: 'collections.account.edit',
  schema: z.object({ customerId: uuid, until: iso.optional() }),
  async handler(ctx, i) {
    const id = await ensureAccount(ctx, i.customerId);
    await rows(
      ctx,
      `update collections.account set do_not_chase_before=$3, state=case when $3::date is not null and state='active' then 'on_hold' when $3::date is null and state='on_hold' then 'active' else state end
        where company_id=$1 and id=$2`,
      [ctx.companyId, id, i.until ?? null],
    );
    return { accountId: id };
  },
});

export const referAccount = defineCommand({
  name: 'collections.account.refer',
  permission: 'collections.account.reassign',
  schema: z.object({
    customerId: uuid,
    referredTo: z.string().min(2).optional(),
    note: z.string().min(3).optional(),
    returned: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    const id = await ensureAccount(ctx, i.customerId);
    if (i.returned) {
      await rows(
        ctx,
        `update collections.account set state='active', referred_to=null, referred_note=null where company_id=$1 and id=$2 and state='referred'`,
        [ctx.companyId, id],
      );
      await ctx.emit('collections.account.returned', { accountId: id });
      return { state: 'active' as const };
    }
    if (!i.referredTo || !i.note)
      throw new CommandError('validation', 'A referral names who it went to and gives a hand-off note');
    await rows(
      ctx,
      `update collections.account set state='referred', referred_to=$3, referred_note=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, id, i.referredTo, i.note],
    );
    await ctx.emit('collections.account.referred', { accountId: id });
    return { state: 'referred' as const };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Contacts (§3.4): notes are fill-once; a correction is a new note linked to the old one.

export const recordContact = defineCommand({
  name: 'collections.contact.record',
  permission: 'collections.contact.create',
  schema: z.object({
    customerId: uuid,
    channel: z.enum(['call', 'email', 'visit', 'message', 'note']),
    summary: z.string().min(2),
    partyContactId: uuid.optional(),
    outcomeCode: z.string().optional(),
    nextActionOn: iso.optional(),
    correctsId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const accountId = await ensureAccount(ctx, i.customerId);
    if (i.outcomeCode) {
      const o = await rows<{ starts: string }>(
        ctx,
        'select starts from collections.outcome_code where company_id=$1 and code=$2 and active',
        [ctx.companyId, i.outcomeCode],
      );
      if (!o[0]) throw new CommandError('validation', `Unknown outcome code ${i.outcomeCode}`);
    }
    const c = await one<{ id: string }>(
      ctx,
      `insert into collections.contact (company_id, account_id, customer_id, channel, party_contact_id, summary, outcome_code, next_action_on, corrects_id, recorded_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
      [
        ctx.companyId,
        accountId,
        i.customerId,
        i.channel,
        i.partyContactId ?? null,
        i.summary,
        i.outcomeCode ?? null,
        i.nextActionOn ?? null,
        i.correctsId ?? null,
        ctx.actor.userId,
      ],
    );
    await rows(ctx, 'update collections.account set last_contact_at=now() where company_id=$1 and id=$2', [
      ctx.companyId,
      accountId,
    ]);
    // "Paid already" asks for a bank check and pauses chasing for a short, dated number of days (§3.4 step 2).
    if (i.outcomeCode === 'paid_already') {
      const t = await today(ctx);
      const days = await setting(ctx, 'paid_already_pause_days', t, '3');
      const until = await calc(ctx, '($1::date + $2::numeric::int)', [t, days]);
      await rows(ctx, `update collections.account set do_not_chase_before=$3 where company_id=$1 and id=$2`, [
        ctx.companyId,
        accountId,
        until,
      ]);
      await rows(
        ctx,
        `insert into collections.action (company_id, account_id, kind, due_on, assigned_to, note) values ($1,$2,'review',$3,$4,'Check the bank lines: the customer says it has paid')`,
        [ctx.companyId, accountId, t, ctx.actor.userId],
      );
    }
    await ctx.emit('collections.contact.recorded', { contactId: c.id });
    return { id: c.id, accountId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Promises to pay (§3.5)

export const recordPromise = defineCommand({
  name: 'collections.promise.record',
  permission: 'collections.promise.create',
  schema: z.object({
    customerId: uuid,
    invoiceIds: z.array(uuid).default([]),
    promisedBy: z.string().optional(),
    channel: z.string().optional(),
    lines: z.array(z.object({ dueOn: iso, amount: money, currency: z.string().length(3) })).min(1),
  }),
  async handler(ctx, i) {
    await requireCustomerParty(ctx, i.customerId);
    const t = await today(ctx);
    const rule = (
      await rows<{ max_days_ahead: number; max_open_promises: number }>(
        ctx,
        `select max_days_ahead, max_open_promises from collections.promise_rule where company_id=$1 and active and valid_from <= $2::date and $2::date <= coalesce(valid_to,'infinity') limit 1`,
        [ctx.companyId, t],
      )
    )[0];
    if (!rule)
      throw new CommandError('validation', 'No promise rule applies today; the finance manager sets one');
    const open = Number(
      (
        await one<{ n: number }>(
          ctx,
          `select count(*)::int as n from collections.promise where company_id=$1 and customer_id=$2 and state='open' and active`,
          [ctx.companyId, i.customerId],
        )
      ).n,
    );
    if (open >= rule.max_open_promises)
      throw new CommandError(
        'validation',
        `The customer already has ${open} open promises (the limit is ${rule.max_open_promises})`,
      );
    const latest = i.lines
      .map((l) => l.dueOn)
      .sort()
      .at(-1)!;
    const horizon = await calc(ctx, '($1::date + $2::int)', [t, rule.max_days_ahead]);
    let approvedBy: string | null = null;
    if (latest > horizon) {
      const may = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
        ctx.companyId,
        'collections.promise.approve_far',
      ]);
      if (!may.ok)
        throw new CommandError('forbidden', `A promise beyond ${horizon} needs the collections manager`);
      approvedBy = ctx.actor.userId;
    }
    if (i.lines.some((l) => l.dueOn < t))
      throw new CommandError('validation', 'A promise line cannot be dated in the past');
    for (const id of i.invoiceIds) {
      const inv = await rows(
        ctx,
        `select 1 from ar.invoice where company_id=$1 and id=$2 and customer_id=$3 and kind <> 'credit_note'`,
        [ctx.companyId, id, i.customerId],
      );
      if (!inv[0]) throw new CommandError('validation', 'A named invoice does not belong to the customer');
    }
    const number = (
      await issueNumber(ctx, {
        series: SERIES_COLLECTIONS.promise,
        documentType: SERIES_COLLECTIONS.promise,
        documentId: null,
        docDate: t,
      })
    ).number;
    const p = await one<{ id: string }>(
      ctx,
      `insert into collections.promise (company_id, number, customer_id, invoice_ids, promised_by, channel, recorded_on, recorded_by, approved_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning id`,
      [
        ctx.companyId,
        number,
        i.customerId,
        i.invoiceIds,
        i.promisedBy ?? null,
        i.channel ?? null,
        t,
        ctx.actor.userId,
        approvedBy,
      ],
    );
    for (const l of [...i.lines].sort((a, b) => a.dueOn.localeCompare(b.dueOn)))
      await rows(
        ctx,
        'insert into collections.promise_line (company_id, promise_id, due_on, amount, currency) values ($1,$2,$3,$4,$5)',
        [ctx.companyId, p.id, l.dueOn, l.amount, l.currency],
      );
    await ensureAccount(ctx, i.customerId);
    await ctx.emit('collections.promise.recorded', { promiseId: p.id });
    return { id: p.id, number };
  },
});

export const cancelPromise = defineCommand({
  name: 'collections.promise.cancel',
  permission: 'collections.promise.edit',
  schema: z.object({ promiseId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    const p = await one<{ state: string }>(
      ctx,
      'select state from collections.promise where company_id=$1 and id=$2',
      [ctx.companyId, i.promiseId],
    );
    if (p.state !== 'open') throw new CommandError('validation', `A ${p.state} promise cannot be cancelled`);
    await rows(
      ctx,
      `update collections.promise set state='cancelled', cancel_reason=$3 where company_id=$1 and id=$2`,
      [ctx.companyId, i.promiseId, i.reason],
    );
    return { state: 'cancelled' as const };
  },
});

/**
 * The promise job (§3.5 step 3), each business day. For each line past its date plus the grace, it sums what receipts
 * allocated to the covered invoices since the promise was recorded and decides the line: kept, partly kept or broken.
 * Instalments draw on the same receipts in date order. A line decided *kept* whose allocation was reversed re-opens at
 * the next run (§10 check 14). A broken promise returns the customer to the worklist the next day; a second one in
 * 90 days adds an escalation task (§3.5 step 4).
 */
export const checkPromises = defineCommand({
  name: 'collections.promise.check',
  permission: 'collections.step.run',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const grace = Number(
      (
        await rows<{ g: number }>(
          ctx,
          `select grace_business_days as g from collections.promise_rule where company_id=$1 and active and valid_from <= $2::date and $2::date <= coalesce(valid_to,'infinity') limit 1`,
          [ctx.companyId, on],
        )
      )[0]?.g ?? 1,
    );
    const promises = await rows<{
      id: string;
      customer_id: string;
      invoice_ids: string[];
      recorded_on: string;
      state: string;
    }>(
      ctx,
      `select id, customer_id, invoice_ids, recorded_on::text, state from collections.promise where company_id=$1 and active and state in ('open','partly_kept','kept','broken')
        and exists (select 1 from collections.promise_line l where l.company_id=$1 and l.promise_id=collections.promise.id)`,
      [ctx.companyId],
    );
    let kept = 0;
    let broken = 0;
    for (const p of promises) {
      const lines = await rows<{
        id: string;
        due_on: string;
        amount: string;
        currency: string;
        state: string;
        received_amount: string;
      }>(
        ctx,
        'select id, due_on::text, amount::text, currency::text, state, received_amount::text from collections.promise_line where company_id=$1 and promise_id=$2 and active order by due_on, created_at',
        [ctx.companyId, p.id],
      );
      const consumed: Record<string, string> = {};
      const recv: Record<string, string> = {};
      for (const cur of new Set(lines.map((l) => l.currency))) {
        recv[cur] = (
          await one<{ s: string }>(
            ctx,
            `select coalesce(sum(a.amount),0)::text as s from ar.allocation a join ar.invoice inv on inv.company_id=a.company_id and inv.id=a.invoice_id
              where a.company_id=$1 and a.active and inv.customer_id=$2 and inv.currency=$3 and a.allocated_on >= $4::date
                and (cardinality($5::uuid[])=0 or a.invoice_id = any ($5::uuid[]))`,
            [ctx.companyId, p.customer_id, cur, p.recorded_on, p.invoice_ids],
          )
        ).s;
        consumed[cur] = '0';
      }
      let changed = false;
      for (const l of lines) {
        const decideOn = await rows<{ d: string }>(
          ctx,
          'select collections.add_business_days($1,$2::date,$3)::text as d',
          [ctx.companyId, l.due_on, grace],
        );
        const pastGrace = decideOn[0]!.d <= on;
        const avail = await calc(ctx, 'greatest($1::numeric - $2::numeric, 0)', [
          recv[l.currency],
          consumed[l.currency],
        ]);
        const got = await calc(ctx, 'least($1::numeric, $2::numeric)', [avail, l.amount]);
        consumed[l.currency] = await calc(ctx, '$1::numeric + $2::numeric', [consumed[l.currency], got]);
        if (!pastGrace) continue;
        const next =
          (await calc(ctx, '$1::numeric >= $2::numeric', [got, l.amount])) === 'true'
            ? 'kept'
            : Number(got) > 0
              ? 'partly_kept'
              : 'broken';
        let state = next;
        if (l.state === 'kept' && next !== 'kept') state = 'open'; // an allocation was reversed: re-opened, decided again next run
        if (l.state === state && l.received_amount === got) continue;
        await rows(
          ctx,
          `update collections.promise_line set state=$3, received_amount=$4, checked_on=$5 where company_id=$1 and id=$2`,
          [ctx.companyId, l.id, state, got, on],
        );
        changed = true;
      }
      if (!changed) continue;
      const after = await rows<{ state: string }>(
        ctx,
        'select state from collections.promise_line where company_id=$1 and promise_id=$2 and active',
        [ctx.companyId, p.id],
      );
      const states = after.map((x) => x.state);
      let pState = 'open';
      if (!states.includes('open'))
        pState = states.every((s) => s === 'kept')
          ? 'kept'
          : states.some((s) => s === 'kept' || s === 'partly_kept')
            ? 'partly_kept'
            : 'broken';
      if (pState !== p.state) {
        await rows(ctx, 'update collections.promise set state=$3 where company_id=$1 and id=$2', [
          ctx.companyId,
          p.id,
          pState,
        ]);
        if (pState === 'kept') {
          kept++;
          await ctx.emit('collections.promise.kept', { promiseId: p.id });
        }
      }
      if (states.includes('broken')) {
        const was = lines.some((l) => l.state === 'broken');
        if (!was) {
          broken++;
          const accountId = await ensureAccount(ctx, p.customer_id);
          const nextDay = (
            await one<{ d: string }>(ctx, 'select collections.add_business_days($1,$2::date,1)::text as d', [
              ctx.companyId,
              on,
            ])
          ).d;
          const coll = (
            await one<{ c: string | null }>(
              ctx,
              'select collector_id::text as c from collections.account where company_id=$1 and id=$2',
              [ctx.companyId, accountId],
            )
          ).c;
          await rows(
            ctx,
            `insert into collections.action (company_id, account_id, kind, due_on, assigned_to, note) values ($1,$2,'call_task',$3,$4,'A promise to pay was broken')`,
            [ctx.companyId, accountId, nextDay, coll],
          );
          await ctx.emit('collections.promise.broken', { promiseId: p.id, customerId: p.customer_id });
          const recent = Number(
            (
              await one<{ n: number }>(
                ctx,
                `select count(distinct l.promise_id)::int as n from collections.promise_line l join collections.promise pr on pr.company_id=l.company_id and pr.id=l.promise_id where l.company_id=$1 and pr.customer_id=$2 and l.state='broken' and l.checked_on > $3::date - 90`,
                [ctx.companyId, p.customer_id, on],
              )
            ).n,
          );
          if (recent >= 2)
            await rows(
              ctx,
              `insert into collections.action (company_id, account_id, kind, due_on, note) values ($1,$2,'escalation',$3,'A second broken promise in 90 days')`,
              [ctx.companyId, accountId, nextDay],
            );
        }
      }
    }
    return { kept, broken };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Strategy steps (§3.3): evaluated per invoice, sent per customer, on business days, once per invoice and step.

export const runSteps = defineCommand({
  name: 'collections.step.run',
  permission: 'collections.step.run',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const open = (
      await one<{ ok: boolean }>(ctx, 'select collections.is_business_day($1,$2::date) as ok', [
        ctx.companyId,
        on,
      ])
    ).ok;
    // A step that falls on a weekend or a holiday runs on the next working day (the job simply waits for it).
    if (!open) return { ran: false, sent: 0, tasks: 0, proposed: 0, skipped: 0 };
    const grace = Number(
      (
        await rows<{ g: number }>(
          ctx,
          `select grace_business_days as g from collections.promise_rule where company_id=$1 and active and valid_from <= $2::date and $2::date <= coalesce(valid_to,'infinity') limit 1`,
          [ctx.companyId, on],
        )
      )[0]?.g ?? 1,
    );
    const accounts = await rows<{
      id: string;
      customer_id: string;
      strategy_id: string | null;
      collector_id: string | null;
      do_not_chase_before: string | null;
    }>(
      ctx,
      `select id, customer_id, strategy_id, collector_id, do_not_chase_before::text from collections.account where company_id=$1 and active and state in ('active','on_hold') and strategy_id is not null`,
      [ctx.companyId],
    );
    let sent = 0;
    let tasks = 0;
    let proposed = 0;
    let skipped = 0;
    for (const a of accounts) {
      const steps = await rows<{
        id: string;
        kind: string;
        days_past_due: number;
        channel: string;
        template: string | null;
        audience: string;
      }>(
        ctx,
        'select id, kind, days_past_due, channel, template, audience from collections.strategy_step where company_id=$1 and strategy_id=$2 and active order by days_past_due desc',
        [ctx.companyId, a.strategy_id],
      );
      const inv = await rows<OverdueRow>(
        ctx,
        `select customer_id, invoice_id, number, currency::text, due_date::text, days_past_due, collectable::text, outstanding::text, disputed::text, business_line_id
           from collections.overdue_on($3::date) where company_id=$1 and customer_id=$2 and outstanding > 0 order by due_date`,
        [ctx.companyId, a.customer_id, on],
      );
      const group = new Map<string, { step: (typeof steps)[number]; invoices: OverdueRow[] }>();
      for (const r of inv) {
        // Only the latest step the invoice has reached runs; earlier ones are superseded.
        const step = steps.find((s) => s.days_past_due <= r.days_past_due);
        if (!step) continue;
        const done = await rows(
          ctx,
          `select 1 from collections.reminder_log where company_id=$1 and invoice_id=$2 and step_id=$3 and result <> 'skipped' limit 1`,
          [ctx.companyId, r.invoice_id, step.id],
        );
        if (done[0]) continue;
        let reason: string | null = null;
        if (a.do_not_chase_before && a.do_not_chase_before > on) reason = 'do not chase before';
        else if (Number(r.collectable) <= 0) reason = 'disputed';
        else {
          const pr = await rows(
            ctx,
            `select 1 from collections.promise p join collections.promise_line l on l.company_id=p.company_id and l.promise_id=p.id
              where p.company_id=$1 and p.customer_id=$2 and p.state='open' and l.state='open' and (cardinality(p.invoice_ids)=0 or $3 = any (p.invoice_ids))
                and collections.add_business_days($1, l.due_on, $4) >= $5::date limit 1`,
            [ctx.companyId, a.customer_id, r.invoice_id, grace, on],
          );
          if (pr[0]) reason = 'open promise';
        }
        if (reason) {
          const ins = await rows(
            ctx,
            `insert into collections.reminder_log (company_id, account_id, invoice_id, step_id, channel, template, run_on, result, skip_reason) values ($1,$2,$3,$4,$5,$6,$7,'skipped',$8) on conflict (company_id, invoice_id, step_id, run_on) do nothing returning id`,
            [ctx.companyId, a.id, r.invoice_id, step.id, step.channel, step.template, on, reason],
          );
          if (ins[0]) skipped++;
          continue;
        }
        const g = group.get(step.id) ?? { step, invoices: [] };
        g.invoices.push(r);
        group.set(step.id, g);
      }
      for (const { step, invoices } of group.values()) {
        const log = async (result: string) => {
          for (const r of invoices)
            await rows(
              ctx,
              `insert into collections.reminder_log (company_id, account_id, invoice_id, step_id, channel, template, run_on, result) values ($1,$2,$3,$4,$5,$6,$7,$8) on conflict (company_id, invoice_id, step_id, run_on) do update set result=excluded.result, skip_reason=null`,
              [ctx.companyId, a.id, r.invoice_id, step.id, step.channel, step.template, on, result],
            );
        };
        if (step.kind === 'reminder' || step.kind === 'letter') {
          await log('sent');
          sent++;
          await ctx.emit('collections.step.sent', {
            accountId: a.id,
            step: step.kind,
            channel: step.channel,
            invoices: invoices.map((x) => x.number),
          });
        } else if (step.kind === 'block_proposal') {
          await callCommand(ctx, proposeBlock, {
            customerId: a.customer_id,
            purposes: ['order', 'invoicing'],
            evidence: {
              source: 'collections strategy',
              daysPastDue: Math.max(...invoices.map((x) => x.days_past_due)),
              invoices: invoices.map((x) => x.number),
            },
          });
          await log('proposed');
          proposed++;
        } else {
          const kind =
            step.kind === 'call_task'
              ? 'call_task'
              : step.kind === 'escalation'
                ? 'escalation'
                : step.kind === 'referral'
                  ? 'review'
                  : 'proposal';
          await rows(
            ctx,
            `insert into collections.action (company_id, account_id, step_id, kind, due_on, assigned_to, note) values ($1,$2,$3,$4,$5,$6,$7)`,
            [
              ctx.companyId,
              a.id,
              step.id,
              kind,
              on,
              step.kind === 'escalation' || step.audience === 'manager' ? null : a.collector_id,
              `${step.kind}: ${invoices.map((x) => x.number).join(', ')}`,
            ],
          );
          await log('task_created');
          tasks++;
        }
      }
    }
    return { ran: true, sent, tasks, proposed, skipped };
  },
});

export const completeAction = defineCommand({
  name: 'collections.action.complete',
  permission: 'collections.account.edit',
  schema: z.object({ actionId: uuid, outcome: z.string().optional(), skip: z.boolean().default(false) }),
  async handler(ctx, i) {
    await one(ctx, "select id from collections.action where company_id=$1 and id=$2 and state='open'", [
      ctx.companyId,
      i.actionId,
    ]);
    await rows(ctx, 'update collections.action set state=$3, outcome=$4 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.actionId,
      i.skip ? 'skipped' : 'done',
      i.outcome ?? null,
    ]);
    return { ok: true };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Dispute cases (§3.6). A dispute pauses only the disputed amount (decision 2); an accepted line ends in a credit note
// issued by receivables, and the case closes only when it is (decision 6). A case never changes money by itself.

const disputeLine = z.object({ invoiceId: uuid, invoiceLineId: uuid.optional(), amount: money });

export const openDispute = defineCommand({
  name: 'collections.dispute.open',
  permission: 'collections.dispute.create',
  schema: z.object({
    customerId: uuid,
    reasonCode: z.string().min(1),
    description: z.string().min(3),
    ownerId: uuid.optional(),
    lines: z.array(disputeLine).min(1),
  }),
  async handler(ctx, i) {
    await requireCustomerParty(ctx, i.customerId);
    const t = await today(ctx);
    const reason = (
      await rows<{ deadline_business_days: number }>(
        ctx,
        'select deadline_business_days from collections.dispute_reason where company_id=$1 and code=$2 and active',
        [ctx.companyId, i.reasonCode],
      )
    )[0];
    if (!reason) throw new CommandError('validation', `Unknown dispute reason ${i.reasonCode}`);
    const due = (
      await one<{ d: string }>(ctx, 'select collections.add_business_days($1,$2::date,$3)::text as d', [
        ctx.companyId,
        t,
        reason.deadline_business_days,
      ])
    ).d;
    const number = (
      await issueNumber(ctx, {
        series: SERIES_COLLECTIONS.dispute,
        documentType: SERIES_COLLECTIONS.dispute,
        documentId: null,
        docDate: t,
      })
    ).number;
    const c = await one<{ id: string }>(
      ctx,
      `insert into collections.dispute_case (company_id, number, customer_id, reason_code, description, owner_id, due_on, opened_by) values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        number,
        i.customerId,
        i.reasonCode,
        i.description,
        i.ownerId ?? null,
        due,
        ctx.actor.userId,
      ],
    );
    for (const l of i.lines) await addLine(ctx, c.id, l);
    await ensureAccount(ctx, i.customerId);
    await ctx.emit('collections.dispute.opened', { caseId: c.id, customerId: i.customerId });
    return { id: c.id, number, dueOn: due };
  },
});

async function addLine(ctx: CommandContext, caseId: string, l: z.infer<typeof disputeLine>) {
  const cur = await one<{ currency: string }>(
    ctx,
    'select currency::text from ar.invoice where company_id=$1 and id=$2',
    [ctx.companyId, l.invoiceId],
  );
  // The database refuses an amount above the open balance, a foreign customer's invoice, and a second open line for the same amount.
  return one<{ id: string }>(
    ctx,
    `insert into collections.dispute_line (company_id, case_id, invoice_id, invoice_line_id, disputed_amount, currency) values ($1,$2,$3,$4,$5,$6) returning id`,
    [ctx.companyId, caseId, l.invoiceId, l.invoiceLineId ?? null, l.amount, cur.currency],
  );
}

export const addDisputeLine = defineCommand({
  name: 'collections.dispute.line.add',
  permission: 'collections.dispute.edit',
  schema: z.object({ caseId: uuid, line: disputeLine }),
  async handler(ctx, i) {
    return addLine(ctx, i.caseId, i.line);
  },
});

export const setDisputeState = defineCommand({
  name: 'collections.dispute.state',
  permission: 'collections.dispute.edit',
  schema: z.object({ caseId: uuid, state: z.enum(['in_review', 'awaiting_customer']) }),
  async handler(ctx, i) {
    const c = await one<{ state: string; due_on: string; awaiting_since: string | null }>(
      ctx,
      'select state, due_on::text, awaiting_since::text from collections.dispute_case where company_id=$1 and id=$2',
      [ctx.companyId, i.caseId],
    );
    const t = await today(ctx);
    if (['resolved', 'closed'].includes(c.state))
      throw new CommandError('validation', `A ${c.state} case cannot change state`);
    if (i.state === 'awaiting_customer') {
      await rows(
        ctx,
        `update collections.dispute_case set state='awaiting_customer', awaiting_since=$3 where company_id=$1 and id=$2`,
        [ctx.companyId, i.caseId, t],
      );
    } else if (c.state === 'awaiting_customer' && c.awaiting_since) {
      // Awaiting the customer stops the deadline clock: the due date moves by the business days spent waiting.
      const waited = (
        await one<{ n: number }>(ctx, 'select collections.business_days_between($1,$2::date,$3::date) as n', [
          ctx.companyId,
          c.awaiting_since,
          t,
        ])
      ).n;
      const due = (
        await one<{ d: string }>(ctx, 'select collections.add_business_days($1,$2::date,$3)::text as d', [
          ctx.companyId,
          c.due_on,
          waited,
        ])
      ).d;
      await rows(
        ctx,
        `update collections.dispute_case set state='in_review', due_on=$3, awaiting_since=null, awaiting_days=awaiting_days+$4 where company_id=$1 and id=$2`,
        [ctx.companyId, i.caseId, due, waited],
      );
    } else {
      await rows(ctx, `update collections.dispute_case set state='in_review' where company_id=$1 and id=$2`, [
        ctx.companyId,
        i.caseId,
      ]);
    }
    return { state: i.state };
  },
});

export const resolveDisputeLine = defineCommand({
  name: 'collections.dispute.line.resolve',
  permission: 'collections.dispute.edit',
  schema: z.object({
    lineId: uuid,
    acceptedAmount: money.default('0'),
    rejectedAmount: money.default('0'),
    withdrawnAmount: money.default('0'),
    creditNoteId: uuid.optional(),
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const l = await one<{ disputed_amount: string; invoice_id: string; outcome: string }>(
      ctx,
      'select disputed_amount::text, invoice_id, outcome from collections.dispute_line where company_id=$1 and id=$2',
      [ctx.companyId, i.lineId],
    );
    if (l.outcome !== 'pending') throw new CommandError('validation', 'The line is already resolved');
    const sum = await calc(ctx, '$1::numeric + $2::numeric + $3::numeric', [
      i.acceptedAmount,
      i.rejectedAmount,
      i.withdrawnAmount,
    ]);
    if ((await calc(ctx, '$1::numeric = $2::numeric', [sum, l.disputed_amount])) !== 'true')
      throw new CommandError(
        'validation',
        `The outcomes add up to ${sum}, not the disputed ${l.disputed_amount}`,
      );
    const accepted = Number(i.acceptedAmount) > 0;
    const outcome = accepted
      ? Number(i.acceptedAmount) === Number(l.disputed_amount)
        ? 'accepted'
        : 'partly_accepted'
      : Number(i.withdrawnAmount) > 0 && Number(i.rejectedAmount) === 0
        ? 'withdrawn'
        : 'rejected';
    if (i.creditNoteId) await checkCreditNote(ctx, i.creditNoteId, l.invoice_id, i.acceptedAmount);
    await rows(
      ctx,
      `update collections.dispute_line set outcome=$3, accepted_amount=$4, rejected_amount=$5, withdrawn_amount=$6, credit_note_id=$7, resolved_on=$8, resolution_note=$9 where company_id=$1 and id=$2`,
      [
        ctx.companyId,
        i.lineId,
        outcome,
        i.acceptedAmount,
        i.rejectedAmount,
        i.withdrawnAmount,
        i.creditNoteId ?? null,
        await today(ctx),
        i.note ?? null,
      ],
    );
    // Segregation of duties, starter rule (warn): the person who confirms a credit note's amount did not issue the invoice.
    const issuer = await rows<{ created_by: string | null }>(
      ctx,
      'select created_by from ar.invoice where company_id=$1 and id=$2',
      [ctx.companyId, l.invoice_id],
    );
    return {
      outcome,
      warnings:
        accepted && issuer[0]?.created_by === ctx.actor.userId
          ? ['The person who issued the invoice also confirmed the credit amount']
          : [],
    };
  },
});

async function checkCreditNote(
  ctx: CommandContext,
  creditNoteId: string,
  invoiceId: string,
  accepted: string,
) {
  const cn = await rows<{ total: string; original: string | null; kind: string }>(
    ctx,
    'select total::text, original_invoice_id::text as original, kind from ar.invoice where company_id=$1 and id=$2',
    [ctx.companyId, creditNoteId],
  );
  if (!cn[0] || cn[0].kind !== 'credit_note' || cn[0].original !== invoiceId)
    throw new CommandError(
      'validation',
      'The credit note must be an issued credit note of the disputed invoice',
    );
  if ((await calc(ctx, '$1::numeric < $2::numeric', [cn[0].total, accepted])) === 'true')
    throw new CommandError(
      'validation',
      `The credit note ${cn[0].total} is below the accepted amount ${accepted}`,
    );
}

/** Once receivables issues the credit note (`ar.credit_note.issue`), the accepted line is linked to it (§3.6 step 6). */
export const linkCreditNote = defineCommand({
  name: 'collections.dispute.line.link_credit_note',
  permission: 'collections.dispute.edit',
  schema: z.object({ lineId: uuid, creditNoteId: uuid }),
  async handler(ctx, i) {
    const l = await one<{ invoice_id: string; accepted_amount: string; outcome: string }>(
      ctx,
      'select invoice_id, accepted_amount::text, outcome from collections.dispute_line where company_id=$1 and id=$2',
      [ctx.companyId, i.lineId],
    );
    if (!['accepted', 'partly_accepted'].includes(l.outcome))
      throw new CommandError('validation', 'Only an accepted line takes a credit note');
    await checkCreditNote(ctx, i.creditNoteId, l.invoice_id, l.accepted_amount);
    await rows(ctx, 'update collections.dispute_line set credit_note_id=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.lineId,
      i.creditNoteId,
    ]);
    return { ok: true };
  },
});

export const closeDispute = defineCommand({
  name: 'collections.dispute.close',
  permission: 'collections.dispute.edit',
  schema: z.object({ caseId: uuid, rootCauseCode: z.string().min(1), changeNote: z.string().optional() }),
  async handler(ctx, i) {
    const rc = await rows(
      ctx,
      'select 1 from collections.root_cause where company_id=$1 and code=$2 and active',
      [ctx.companyId, i.rootCauseCode],
    );
    if (!rc[0]) throw new CommandError('validation', `Unknown root cause ${i.rootCauseCode}`);
    // The database refuses a pending line, a missing root cause and an accepted line without its credit note.
    await rows(
      ctx,
      `update collections.dispute_case set state='resolved' where company_id=$1 and id=$2 and state <> 'closed'`,
      [ctx.companyId, i.caseId],
    );
    await rows(
      ctx,
      `update collections.dispute_case set state='closed', closed_on=$3, root_cause_code=$4, change_note=$5 where company_id=$1 and id=$2`,
      [ctx.companyId, i.caseId, await today(ctx), i.rootCauseCode, i.changeNote ?? null],
    );
    await ctx.emit('collections.dispute.closed', { caseId: i.caseId });
    return { state: 'closed' as const };
  },
});

export const addDisputeMessage = defineCommand({
  name: 'collections.dispute.message.add',
  permission: 'collections.dispute.edit',
  schema: z.object({
    caseId: uuid,
    direction: z.enum(['to_customer', 'from_customer', 'internal']),
    body: z.string().min(1),
  }),
  async handler(ctx, i) {
    return one<{ id: string }>(
      ctx,
      'insert into collections.dispute_message (company_id, case_id, direction, body, author_id) values ($1,$2,$3,$4,$5) returning id',
      [ctx.companyId, i.caseId, i.direction, i.body, ctx.actor.userId],
    );
  },
});

/** The daily job: an open case past its due date is flagged late and notifies its owner (§3.6 step 5). Awaiting-customer cases are on hold. */
export const flagLateDisputes = defineCommand({
  name: 'collections.dispute.flag_late',
  permission: 'collections.step.run',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const r = await rows<{ id: string }>(
      ctx,
      `update collections.dispute_case set late=true where company_id=$1 and state in ('open','in_review') and not late and due_on < $2::date returning id`,
      [ctx.companyId, on],
    );
    for (const c of r) await ctx.emit('collections.dispute.late', { caseId: c.id });
    return { late: r.length };
  },
});

// ---------------------------------------------------------------------------------------------------------------
/** Delivered, editable configuration, each row dated with its source. The days are examples the owner replaces (§3.3 step 2). */
export async function provisionCollections(admin: pg.Pool, companyId: string): Promise<void> {
  const q = <T extends pg.QueryResultRow = pg.QueryResultRow>(sql: string, p: unknown[] = []) =>
    admin.query<T>(sql, p);
  const src = 'collections-and-disputes.md §3.3 (example days; the owner sets the real ones)';
  const strategies: Array<[string, string, string, string[], Array<[number, string, string, string]>]> = [
    [
      'standard',
      'Standard',
      'عادية',
      ['A', 'B', 'unrated'],
      [
        [1, 'reminder', 'email', 'customer'],
        [7, 'call_task', 'none', 'collector'],
        [21, 'letter', 'print', 'customer'],
        [45, 'escalation', 'none', 'manager'],
      ],
    ],
    [
      'firm',
      'Firm',
      'حازمة',
      ['C'],
      [
        [1, 'reminder', 'email', 'customer'],
        [3, 'call_task', 'none', 'collector'],
        [14, 'letter', 'print', 'customer'],
        [30, 'escalation', 'none', 'manager'],
        [45, 'block_proposal', 'none', 'manager'],
      ],
    ],
    [
      'close_watch',
      'Close watch',
      'متابعة لصيقة',
      ['D'],
      [
        [0, 'reminder', 'email', 'customer'],
        [1, 'call_task', 'none', 'collector'],
        [7, 'letter', 'print', 'customer'],
        [14, 'escalation', 'none', 'manager'],
        [21, 'block_proposal', 'none', 'manager'],
        [60, 'referral', 'none', 'owner'],
      ],
    ],
  ];
  for (const [code, en, ar, classes, steps] of strategies) {
    if (
      (await q('select 1 from collections.strategy where company_id=$1 and code=$2', [companyId, code]))
        .rows[0]
    )
      continue;
    const s = await q<{ id: string }>(
      `insert into collections.strategy (company_id, code, name_en, name_ar, risk_classes, valid_from, source_ref, source) values ($1,$2,$3,$4,$5,date '2026-01-01',$6,'seed') returning id`,
      [companyId, code, en, ar, classes, src],
    );
    let n = 0;
    for (const [days, kind, channel, audience] of steps)
      await q(
        `insert into collections.strategy_step (company_id, strategy_id, step_order, days_past_due, kind, channel, audience, source) values ($1,$2,$3,$4,$5,$6,$7,'seed')`,
        [companyId, s.rows[0]!.id, ++n, days, kind, channel, audience],
      );
  }
  for (const [from, weight] of [
    [0, '1'],
    [30, '1.5'],
    [60, '2'],
    [90, '3'],
  ] as const)
    await q(
      `insert into collections.priority_weight (company_id, from_days, weight, valid_from, source_ref, source) select $1,$2::int,$3::numeric,date '2026-01-01','Algonova example weights; the owner sets the real ones','seed' where not exists (select 1 from collections.priority_weight where company_id=$1 and from_days=$2::int)`,
      [companyId, from, weight],
    );
  for (const [key, value, why] of [
    ['clear_after_days', '30', 'collections-and-disputes.md §3.1 (dated days)'],
    ['untouched_business_days', '5', 'collections-and-disputes.md §3.2 step 4'],
    ['promise_reduction_pct', '50', 'Algonova example; the owner sets the real one'],
    ['paid_already_pause_days', '3', 'collections-and-disputes.md §3.4 step 2'],
  ] as const)
    await q(
      `insert into collections.setting (company_id, key, value, valid_from, source_ref, source) select $1,$2::text,$3::numeric,date '2026-01-01',$4,'seed' where not exists (select 1 from collections.setting where company_id=$1 and key=$2)`,
      [companyId, key, value, why],
    );
  await q(
    `insert into collections.promise_rule (company_id, max_days_ahead, max_open_promises, grace_business_days, valid_from, source_ref, source) select $1,30,2,1,date '2026-01-01','ADR-0012 decision 3 (collections-and-disputes.md §3.5)','seed' where not exists (select 1 from collections.promise_rule where company_id=$1)`,
    [companyId],
  );
  for (const [code, en, ar, starts] of [
    ['reached', 'Reached', 'تم الوصول', 'none'],
    ['no_answer', 'No answer', 'لا رد', 'none'],
    ['promised', 'Promised to pay', 'وعد بالسداد', 'promise'],
    ['disputed', 'Disputed', 'اعترض', 'dispute'],
    ['refused', 'Refused', 'رفض', 'none'],
    ['will_check', 'Will check', 'سيراجع', 'none'],
    ['paid_already', 'Says it has paid', 'يفيد بأنه سدد', 'task'],
    ['wrong_person', 'Wrong person', 'شخص غير معني', 'none'],
  ] as const)
    await q(
      `insert into collections.outcome_code (company_id, code, name_en, name_ar, starts, valid_from, source) values ($1,$2,$3,$4,$5,date '2026-01-01','seed') on conflict (company_id, code) do nothing`,
      [companyId, code, en, ar, starts],
    );
  for (const [code, en, ar, role, days] of [
    ['price', 'Price', 'السعر', 'finance', 3],
    ['quantity', 'Quantity or service not delivered', 'الكمية أو الخدمة غير مسلّمة', 'job_owner', 5],
    ['tax', 'Tax', 'الضريبة', 'finance', 3],
    ['duplicate', 'Duplicate invoice', 'فاتورة مكررة', 'finance', 2],
    ['quality', 'Quality', 'الجودة', 'operations', 7],
    ['payment_not_applied', 'Payment not applied', 'دفعة غير مطبقة', 'finance', 2],
    ['other', 'Other', 'أخرى', 'finance', 5],
  ] as const)
    await q(
      `insert into collections.dispute_reason (company_id, code, name_en, name_ar, owner_role, deadline_business_days, valid_from, source_ref, source) values ($1,$2,$3,$4,$5,$6,date '2026-01-01','collections-and-disputes.md §3.6 (example deadlines)','seed') on conflict (company_id, code) do nothing`,
      [companyId, code, en, ar, role, days],
    );
  for (const [code, en, ar] of [
    ['pricing_error', 'Pricing error', 'خطأ في التسعير'],
    ['scope_not_agreed', 'Scope not agreed', 'نطاق غير متفق عليه'],
    ['delivery_delay', 'Delivery delay', 'تأخر التسليم'],
    ['duplicate_billing', 'Duplicate billing', 'فوترة مكررة'],
    ['customer_cash_flow', 'Customer cash flow', 'التدفق النقدي للعميل'],
    ['wrong_details', 'Wrong customer details', 'بيانات عميل خاطئة'],
    ['other', 'Other', 'أخرى'],
  ] as const)
    await q(
      `insert into collections.root_cause (company_id, code, name_en, name_ar, valid_from, source) values ($1,$2,$3,$4,date '2026-01-01','seed') on conflict (company_id, code) do nothing`,
      [companyId, code, en, ar],
    );
  for (const [key, prefix, en, ar] of [
    [SERIES_COLLECTIONS.promise, 'PRM', 'Promise to pay', 'وعد بالسداد'],
    [SERIES_COLLECTIONS.dispute, 'DSP', 'Dispute case', 'حالة نزاع'],
  ] as const) {
    if ((await q('select 1 from numbering.series where company_id=$1 and key=$2', [companyId, key])).rows[0])
      continue;
    const s = await q<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source) values ($1,$2,$2,$3,$4,'standard','create','company',true,'seed') returning id`,
      [companyId, key, en, ar],
    );
    await q(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01','{prefix}-{seq:6}',$3,'never','seed')`,
      [companyId, s.rows[0]!.id, prefix],
    );
  }
}
