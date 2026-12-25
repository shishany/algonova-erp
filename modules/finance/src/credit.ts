import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { blockRole, callCommand, one, rows, setCreditLimit, today } from '@algonova/masterdata';
import { issueNumber } from '@algonova/numbering';
import type pg from 'pg';
import { z } from 'zod';
import { calc, decimalsOf, iso, money, uuid } from './posting';

// Credit management, first slice (credit-management.md §3.1–§3.8, §4, §5, §10; decisions in ADR-0012). The dated limit
// stays in `masterdata.credit_limit` and changes only through the party command (decision 1). Exposure is computed in
// the database from the receivables read models (`credit.exposure`). The score advises and never decides (decision 2):
// here a person sets the risk class; the scorecard, computed score, reviews and workflow scenarios are deferred.

export const SERIES_CREDIT = { limitRequest: 'credit.limit_request', exception: 'credit.exception' } as const;

const PURPOSES = ['order', 'delivery', 'invoicing', 'payment', 'posting'] as const;
type Purpose = (typeof PURPOSES)[number];

type RoleRow = {
  id: string;
  status: string;
  blocks: string[];
  block_reason: string | null;
};

async function customerRole(ctx: CommandContext, customerId: string): Promise<RoleRow> {
  const r = await rows<RoleRow>(
    ctx,
    "select id, status, blocks, block_reason from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer' and active",
    [ctx.companyId, customerId],
  );
  if (!r[0]) throw new CommandError('validation', 'The party is not a customer');
  return r[0];
}

/** A dated setting of the module (credit.setting); the caller supplies the delivered default only as a last resort. */
async function setting(ctx: CommandContext, key: string, on: string, fallback: string): Promise<string> {
  const r = await rows<{ v: string }>(
    ctx,
    `select value::text as v from credit.setting where company_id=$1 and key=$2 and active and valid_from <= $3::date
      order by valid_from desc limit 1`,
    [ctx.companyId, key, on],
  );
  return r[0]?.v ?? fallback;
}

export interface CreditCheck {
  result: 'ok' | 'within_tolerance' | 'over_limit' | 'blocked' | 'no_limit';
  limitAmount: string | null;
  limitCurrency: string | null;
  tolerancePct: string | null;
  exposure: string;
  exposureAfter: string;
  amountInLimitCurrency: string;
  /** Limit plus tolerance minus the exposure after the document (credit-management.md "Remaining credit"). */
  remaining: string | null;
  /** What the document takes above limit plus tolerance; an exception must cover it. */
  excess: string;
  blockReason: string | null;
  components: Record<string, unknown>;
  currency: string;
  roleId: string;
}

/** The credit check (§3.2 steps 2–3). Reads only; recording and holding are the callers' business. */
export async function evaluateCheck(
  ctx: CommandContext,
  i: {
    customerId: string;
    amount: string;
    currency: string;
    on: string;
    termsDays?: number;
    purpose?: Purpose;
  },
): Promise<CreditCheck> {
  const role = await customerRole(ctx, i.customerId);
  const purpose = i.purpose ?? 'invoicing';
  const limit = (
    await rows<{ amount: string; currency: string; tolerance_pct: string }>(
      ctx,
      `select amount::text, currency::text, tolerance_pct::text from masterdata.credit_limit
        where company_id=$1 and party_role_id=$2 and active and valid_from <= $3::date and $3::date <= coalesce(valid_to, 'infinity')`,
      [ctx.companyId, role.id, i.on],
    )
  )[0];
  const cur = limit?.currency ?? i.currency;
  const dec = await decimalsOf(ctx, cur);
  const components = (
    await one<{ c: Record<string, unknown> }>(ctx, 'select credit.exposure($1,$2,$3::date,$4) as c', [
      ctx.companyId,
      i.customerId,
      i.on,
      cur,
    ])
  ).c;
  const exposure = String(components.total);
  const rate = await calc(ctx, 'credit.rate_to($1,$2,$3,$4::date)', [ctx.companyId, i.currency, cur, i.on]);
  const amountConv = await calc(ctx, 'round($1::numeric * $2::numeric, $3::int)', [i.amount, rate, dec]);
  const after = await calc(ctx, '$1::numeric + $2::numeric', [exposure, amountConv]);
  const base = {
    limitAmount: limit?.amount ?? null,
    limitCurrency: limit?.currency ?? null,
    tolerancePct: limit?.tolerance_pct ?? null,
    exposure,
    exposureAfter: after,
    amountInLimitCurrency: amountConv,
    components: { ...components, rate_used: { from: i.currency, to: cur, rate } },
    currency: cur,
    roleId: role.id,
  };
  const blocked =
    role.status === 'blocked' ||
    role.blocks.includes(purpose) ||
    (purpose === 'invoicing' && role.blocks.includes('posting'));
  if (blocked)
    return {
      ...base,
      result: 'blocked',
      remaining: null,
      excess: '0',
      blockReason: role.block_reason ?? `blocked for ${purpose}`,
    };
  if (!limit) {
    const req = (
      await rows<{ d: number }>(
        ctx,
        `select terms_days_over as d from credit.requirement where company_id=$1 and active and valid_from <= $2::date
          and $2::date <= coalesce(valid_to, 'infinity') limit 1`,
        [ctx.companyId, i.on],
      )
    )[0];
    const required = req !== undefined && (i.termsDays ?? 0) > req.d;
    return {
      ...base,
      result: required ? 'no_limit' : 'ok',
      remaining: null,
      excess: '0',
      blockReason: null,
    };
  }
  const ceiling = await calc(ctx, 'round($1::numeric * (1 + $2::numeric / 100), $3::int)', [
    limit.amount,
    limit.tolerance_pct,
    dec,
  ]);
  const remaining = await calc(ctx, '$1::numeric - $2::numeric', [ceiling, after]);
  const result =
    (await calc(ctx, '$1::numeric <= $2::numeric', [after, limit.amount])) === 'true'
      ? 'ok'
      : (await calc(ctx, '$1::numeric <= $2::numeric', [after, ceiling])) === 'true'
        ? 'within_tolerance'
        : 'over_limit';
  const excess =
    result === 'over_limit' ? await calc(ctx, '$1::numeric - $2::numeric', [after, ceiling]) : '0';
  return { ...base, result, remaining, excess, blockReason: null };
}

async function logCheck(
  ctx: CommandContext,
  c: CreditCheck,
  d: {
    customerId: string;
    documentType: string;
    documentKey: string;
    documentId?: string;
    amount: string;
    currency: string;
    on: string;
    exceptionId?: string;
  },
): Promise<string> {
  // A re-check replaces the open result and keeps the earlier one in the log (§3.2 step 6).
  await rows(
    ctx,
    'update credit.check_log set superseded=true where company_id=$1 and document_key=$2 and not superseded',
    [ctx.companyId, d.documentKey],
  );
  const r = await one<{ id: string }>(
    ctx,
    `insert into credit.check_log (company_id, customer_id, document_type, document_key, document_id, amount, currency,
        limit_amount, limit_currency, tolerance_pct, components, exposure, exposure_after, result, block_reason,
        exception_id, checked_on, checked_by)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11::jsonb,$12,$13,$14,$15,$16,$17,$18) returning id`,
    [
      ctx.companyId,
      d.customerId,
      d.documentType,
      d.documentKey,
      d.documentId ?? null,
      d.amount,
      d.currency,
      c.limitAmount,
      c.limitCurrency,
      c.tolerancePct,
      JSON.stringify(c.components),
      c.exposure,
      c.exposureAfter,
      c.result,
      c.blockReason,
      d.exceptionId ?? null,
      d.on,
      ctx.actor.userId,
    ],
  );
  return r.id;
}

// ---------------------------------------------------------------------------------------------------------------
// Exceptions: approved room above the limit (§3.4). They expire (decision 5).

type ExceptionRow = {
  id: string;
  kind: string;
  approved: string;
  used: string;
};

/** An approved, unexpired exception that covers `excess` (document or standing), oldest expiry first. */
async function findException(
  ctx: CommandContext,
  customerId: string,
  currency: string,
  excess: string,
  on: string,
): Promise<ExceptionRow | undefined> {
  return (
    await rows<ExceptionRow>(
      ctx,
      `select id, kind, approved_amount::text as approved, used_amount::text as used from credit.exception
        where company_id=$1 and customer_id=$2 and active and status='approved' and kind in ('document','standing')
          and currency=$3 and expires_on >= $4::date and approved_amount - used_amount >= $5::numeric
        order by expires_on, created_at limit 1`,
      [ctx.companyId, customerId, currency, on, excess],
    )
  )[0];
}

async function useException(ctx: CommandContext, ex: ExceptionRow, amount: string, documentId?: string) {
  const used = await calc(ctx, '$1::numeric + $2::numeric', [ex.used, amount]);
  const spent =
    ex.kind === 'document' || (await calc(ctx, '$1::numeric >= $2::numeric', [used, ex.approved])) === 'true';
  await rows(
    ctx,
    `update credit.exception set used_amount=$3, status=$4, document_id=coalesce($5, document_id) where company_id=$1 and id=$2`,
    [ctx.companyId, ex.id, used, spent ? 'used' : 'approved', documentId ?? null],
  );
}

/** True when a credit block on the customer has an approved, unexpired release for one document (§3.4 step 4). */
export async function hasBlockRelease(ctx: CommandContext, customerId: string, on: string): Promise<boolean> {
  const r = await rows<{ n: number }>(
    ctx,
    `select count(*)::int as n from credit.exception e
      where e.company_id=$1 and e.customer_id=$2 and e.active and e.kind='block_release' and e.status='approved' and e.expires_on >= $3::date
        and exists (select 1 from credit.block_proposal b join masterdata.party_role r on r.company_id=b.company_id and r.id=b.party_role_id
                     where b.company_id=e.company_id and b.customer_id=e.customer_id and b.status='confirmed' and b.released_at is null
                       and r.block_reason is not distinct from b.block_reason)`,
    [ctx.companyId, customerId, on],
  );
  return (r[0]?.n ?? 0) > 0;
}

export interface CreditGate {
  check: CreditCheck;
  skipped?: boolean;
  exceptionId?: string;
  warning?: string;
}

/**
 * The credit check as part of the command that issues a customer document (§3.2 step 1): it cannot be skipped from a
 * screen. A customer document over the limit or on a credit block is held (the command refuses) unless an approved
 * exception covers it; the exception is then used. Run `credit.check.run` first to log the result and open the request.
 */
export async function creditGate(
  ctx: CommandContext,
  i: { customerId: string; amount: string; currency: string; on: string; termsDays?: number },
): Promise<CreditGate> {
  // A company without the delivered credit configuration has no check yet (provisionCredit gives it).
  const configured = await rows(
    ctx,
    'select 1 from credit.exposure_formula where company_id=$1 and active limit 1',
    [ctx.companyId],
  );
  if (!configured[0]) {
    const empty = {
      result: 'ok',
      limitAmount: null,
      limitCurrency: null,
      tolerancePct: null,
      exposure: '0',
      exposureAfter: '0',
      amountInLimitCurrency: '0',
      remaining: null,
      excess: '0',
      blockReason: null,
      components: {},
      currency: i.currency,
      roleId: '',
    } as CreditCheck;
    return { check: empty, skipped: true };
  }
  const check = await evaluateCheck(ctx, i);
  if (check.result === 'blocked') {
    const ex = (
      await rows<ExceptionRow>(
        ctx,
        `select id, kind, approved_amount::text as approved, used_amount::text as used from credit.exception
          where company_id=$1 and customer_id=$2 and active and kind='block_release' and status='approved' and expires_on >= $3::date
          order by expires_on limit 1`,
        [ctx.companyId, i.customerId, i.on],
      )
    )[0];
    if (!ex || !(await hasBlockRelease(ctx, i.customerId, i.on)))
      throw new CommandError(
        'validation',
        `Held for a credit decision: the customer is blocked (${check.blockReason}); a block release for this document is needed`,
      );
    return { check, exceptionId: ex.id };
  }
  if (check.result === 'over_limit') {
    const ex = await findException(ctx, i.customerId, check.currency, check.excess, i.on);
    if (!ex)
      throw new CommandError(
        'validation',
        `Held for a credit exception: the document takes ${check.currency} ${check.excess} above the limit`,
      );
    return { check, exceptionId: ex.id };
  }
  return {
    check,
    warning:
      check.result === 'within_tolerance'
        ? `Within tolerance; remaining credit ${check.remaining} ${check.currency}`
        : check.result === 'no_limit'
          ? 'The customer has no credit limit and the terms need one'
          : undefined,
  };
}

/** After the document exists: log the check with its document and use the exception that covered it. */
export async function creditGateRecord(
  ctx: CommandContext,
  g: CreditGate,
  d: {
    customerId: string;
    documentType: string;
    documentId: string;
    amount: string;
    currency: string;
    on: string;
  },
): Promise<void> {
  if (g.skipped) return;
  if (g.exceptionId) {
    const ex = (
      await rows<ExceptionRow>(
        ctx,
        `select id, kind, approved_amount::text as approved, used_amount::text as used from credit.exception where company_id=$1 and id=$2`,
        [ctx.companyId, g.exceptionId],
      )
    )[0]!;
    if (ex.kind === 'block_release')
      await rows(
        ctx,
        `update credit.exception set status='used', used_amount=approved_amount, document_id=$3 where company_id=$1 and id=$2`,
        [ctx.companyId, ex.id, d.documentId],
      );
    else await useException(ctx, ex, g.check.excess, d.documentId);
  }
  await logCheck(ctx, g.check, {
    ...d,
    documentKey: `${d.documentType}:${d.documentId}`,
    exceptionId: g.exceptionId,
  });
}

// ---------------------------------------------------------------------------------------------------------------
// Commands

const docTypes = z.string().min(1);

export const runCreditCheck = defineCommand({
  name: 'credit.check.run',
  permission: 'credit.check.create',
  schema: z.object({
    customerId: uuid,
    documentType: docTypes,
    /** The caller's own key for the document (a draft id or a number); a re-check with the same key supersedes the open one. */
    documentKey: z.string().min(1),
    amount: money,
    currency: z.string().length(3),
    date: iso.optional(),
    termsDays: z.number().int().min(0).optional(),
    purpose: z.enum(PURPOSES).default('invoicing'),
    /** Open an exception request when the result is over limit or blocked. */
    requestException: z.object({ reason: z.string().min(3) }).optional(),
  }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const c = await evaluateCheck(ctx, {
      customerId: i.customerId,
      amount: i.amount,
      currency: i.currency,
      on,
      termsDays: i.termsDays,
      purpose: i.purpose,
    });
    let exceptionId: string | undefined;
    let held = false;
    if (c.result === 'over_limit') {
      const ex = await findException(ctx, i.customerId, c.currency, c.excess, on);
      exceptionId = ex?.id;
      held = !ex;
    } else if (c.result === 'blocked') held = !(await hasBlockRelease(ctx, i.customerId, on));
    const logId = await logCheck(ctx, c, {
      customerId: i.customerId,
      documentType: i.documentType,
      documentKey: i.documentKey,
      amount: i.amount,
      currency: i.currency,
      on,
      exceptionId,
    });
    let requestId: string | undefined;
    if (held && i.requestException) {
      requestId = (
        await createException(ctx, {
          customerId: i.customerId,
          kind: c.result === 'blocked' ? 'block_release' : 'document',
          amount: c.result === 'blocked' ? i.amount : c.excess,
          currency: c.result === 'blocked' ? i.currency : c.currency,
          reason: i.requestException.reason,
          checkLogId: logId,
        })
      ).id;
    }
    if (c.result === 'blocked' || c.result === 'over_limit')
      await ctx.emit(c.result === 'blocked' ? 'credit.check.blocked' : 'credit.check.over_limit', {
        customerId: i.customerId,
        checkLogId: logId,
      });
    return {
      checkLogId: logId,
      result: c.result,
      held,
      remaining: c.remaining,
      excess: c.excess,
      exposure: c.exposure,
      exposureAfter: c.exposureAfter,
      limitAmount: c.limitAmount,
      limitCurrency: c.limitCurrency,
      exceptionId,
      exceptionRequestId: requestId,
      blockReason: c.blockReason,
    };
  },
});

async function createException(
  ctx: CommandContext,
  i: {
    customerId: string;
    kind: 'document' | 'standing' | 'block_release';
    amount: string;
    currency: string;
    reason: string;
    checkLogId?: string;
    reviewer?: string;
  },
) {
  const number = (
    await issueNumber(ctx, {
      series: SERIES_CREDIT.exception,
      documentType: SERIES_CREDIT.exception,
      documentId: null,
      docDate: await today(ctx),
    })
  ).number;
  return one<{ id: string; number: string }>(
    ctx,
    `insert into credit.exception (company_id, number, customer_id, kind, requested_amount, currency, reason, check_log_id, requested_by, standing_reviewer)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id, number`,
    [
      ctx.companyId,
      number,
      i.customerId,
      i.kind,
      i.amount,
      i.currency,
      i.reason,
      i.checkLogId ?? null,
      ctx.actor.userId,
      i.reviewer ?? null,
    ],
  );
}

export const requestException = defineCommand({
  name: 'credit.exception.request',
  permission: 'credit.exception.create',
  schema: z.object({
    customerId: uuid,
    kind: z.enum(['document', 'standing', 'block_release']).default('document'),
    amount: money,
    currency: z.string().length(3),
    reason: z.string().min(3),
    checkLogId: uuid.optional(),
    reviewerId: uuid.optional(),
  }),
  async handler(ctx, i) {
    await customerRole(ctx, i.customerId);
    if (i.kind === 'standing' && !i.reviewerId)
      throw new CommandError('validation', 'A standing exception needs a reviewer');
    const r = await createException(ctx, { ...i, reviewer: i.reviewerId });
    await ctx.emit('credit.exception.requested', { exceptionId: r.id });
    return r;
  },
});

export const decideException = defineCommand({
  name: 'credit.exception.decide',
  permission: 'credit.exception.approve',
  schema: z.object({
    exceptionId: uuid,
    reject: z.boolean().default(false),
    approvedAmount: money.optional(),
    expiresOn: iso.optional(),
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const e = await one<{ kind: string; status: string; requested_amount: string }>(
      ctx,
      'select kind, status, requested_amount::text from credit.exception where company_id=$1 and id=$2',
      [ctx.companyId, i.exceptionId],
    );
    if (e.status !== 'requested')
      throw new CommandError('validation', `The exception is already ${e.status}`);
    if (!i.reject && e.kind === 'standing') {
      const may = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
        ctx.companyId,
        'credit.exception.approve_standing',
      ]);
      if (!may.ok)
        throw new CommandError(
          'forbidden',
          'A standing exception needs the right credit.exception.approve_standing',
        );
    }
    const t = await today(ctx);
    if (i.reject) {
      await rows(
        ctx,
        `update credit.exception set status='rejected', decided_by=$3, decided_at=now(), decision_note=$4 where company_id=$1 and id=$2`,
        [ctx.companyId, i.exceptionId, ctx.actor.userId, i.note ?? null],
      );
      return { status: 'rejected' as const };
    }
    const validity = await setting(ctx, 'exception_validity_days', t, '14');
    const expires = i.expiresOn ?? (await calc(ctx, '($1::date + $2::numeric::int)', [t, validity]));
    const amount = i.approvedAmount ?? e.requested_amount;
    await rows(
      ctx,
      `update credit.exception set status='approved', approved_amount=$3, expires_on=$4, decided_by=$5, decided_at=now(), decision_note=$6 where company_id=$1 and id=$2`,
      [ctx.companyId, i.exceptionId, amount, expires, ctx.actor.userId, i.note ?? null],
    );
    await ctx.emit('credit.exception.approved', { exceptionId: i.exceptionId });
    return { status: 'approved' as const, expiresOn: expires };
  },
});

export const cancelException = defineCommand({
  name: 'credit.exception.cancel',
  permission: 'credit.exception.edit',
  schema: z.object({ exceptionId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    const e = await one<{ status: string }>(
      ctx,
      'select status from credit.exception where company_id=$1 and id=$2',
      [ctx.companyId, i.exceptionId],
    );
    if (!['requested', 'approved'].includes(e.status))
      throw new CommandError('validation', `A ${e.status} exception cannot be cancelled`);
    await rows(
      ctx,
      `update credit.exception set status='cancelled', decision_note=$3 where company_id=$1 and id=$2`,
      [ctx.companyId, i.exceptionId, i.reason],
    );
    return { status: 'cancelled' as const };
  },
});

/** The daily job: approved exceptions past their date expire (§3.4). Safe to run again. */
export const expireExceptions = defineCommand({
  name: 'credit.exception.expire',
  permission: 'credit.exception.edit',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const r = await rows<{ id: string }>(
      ctx,
      `update credit.exception set status='expired' where company_id=$1 and status='approved' and expires_on < $2::date returning id`,
      [ctx.companyId, on],
    );
    for (const x of r) await ctx.emit('credit.exception.expired', { exceptionId: x.id });
    return { expired: r.length };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Limit requests (§3.3). Approval calls the party command; the previous limit closes, the new one opens.

export const submitLimitRequest = defineCommand({
  name: 'credit.limit.request',
  permission: 'credit.limit_request.create',
  schema: z.object({
    customerId: uuid,
    type: z.enum(['new', 'increase', 'decrease', 'temporary', 'review']),
    amount: money,
    currency: z.string().length(3),
    tolerancePct: z
      .string()
      .regex(/^\d+(\.\d{1,4})?$/)
      .default('0'),
    validFrom: iso,
    validTo: iso.optional(),
    reason: z.string().min(3),
  }),
  async handler(ctx, i) {
    const role = await customerRole(ctx, i.customerId);
    const t = await today(ctx);
    // The snapshot the approver sees: not live figures that may change while it waits (§3.3 step 2).
    const check = await evaluateCheck(ctx, {
      customerId: i.customerId,
      amount: '0',
      currency: i.currency,
      on: t,
    });
    const cls = await rows<{ risk_class: string }>(
      ctx,
      'select risk_class from credit.current_rating where company_id=$1 and customer_id=$2',
      [ctx.companyId, i.customerId],
    );
    const od = await rows<{ n: string | null; d: number | null }>(
      ctx,
      `select sum(outstanding)::text as n, max(days_past_due)::int as d from collections.overdue_on($3::date) where company_id=$1 and customer_id=$2`,
      [ctx.companyId, i.customerId, t],
    );
    const snapshot = {
      takenOn: t,
      limit: check.limitAmount,
      limitCurrency: check.limitCurrency,
      exposure: check.exposure,
      exposureCurrency: check.currency,
      riskClass: cls[0]?.risk_class ?? 'unrated',
      overdue: od[0]?.n ?? '0',
      oldestDaysPastDue: od[0]?.d ?? 0,
      components: check.components,
    };
    const number = (
      await issueNumber(ctx, {
        series: SERIES_CREDIT.limitRequest,
        documentType: SERIES_CREDIT.limitRequest,
        documentId: null,
        docDate: t,
      })
    ).number;
    const r = await one<{ id: string }>(
      ctx,
      `insert into credit.limit_request (company_id, number, customer_id, party_role_id, type, requested_amount, currency, tolerance_pct, valid_from, valid_to, reason, snapshot, requested_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12::jsonb,$13) returning id`,
      [
        ctx.companyId,
        number,
        i.customerId,
        role.id,
        i.type,
        i.amount,
        i.currency,
        i.tolerancePct,
        i.validFrom,
        i.validTo ?? null,
        i.reason,
        JSON.stringify(snapshot),
        ctx.actor.userId,
      ],
    );
    await ctx.emit('credit.limit.requested', { requestId: r.id });
    return { id: r.id, number, snapshot };
  },
});

export const withdrawLimitRequest = defineCommand({
  name: 'credit.limit.withdraw',
  permission: 'credit.limit_request.edit',
  schema: z.object({ requestId: uuid }),
  async handler(ctx, i) {
    const r = await one<{ status: string; requested_by: string }>(
      ctx,
      'select status, requested_by from credit.limit_request where company_id=$1 and id=$2',
      [ctx.companyId, i.requestId],
    );
    if (r.status !== 'submitted')
      throw new CommandError('validation', `A ${r.status} request cannot be withdrawn`);
    await rows(
      ctx,
      `update credit.limit_request set status='withdrawn', decided_by=$3, decided_at=now() where company_id=$1 and id=$2`,
      [ctx.companyId, i.requestId, ctx.actor.userId],
    );
    return { status: 'withdrawn' as const };
  },
});

export const decideLimitRequest = defineCommand({
  name: 'credit.limit.decide',
  permission: 'credit.limit_request.approve',
  schema: z.object({ requestId: uuid, reject: z.boolean().default(false), note: z.string().optional() }),
  async handler(ctx, i) {
    const r = await one<{
      status: string;
      requested_by: string;
      type: string;
      customer_id: string;
      party_role_id: string;
      requested_amount: string;
      currency: string;
      tolerance_pct: string;
      valid_from: string;
      valid_to: string | null;
      reason: string;
    }>(
      ctx,
      `select status, requested_by, type, customer_id, party_role_id, requested_amount::text, currency::text, tolerance_pct::text,
              valid_from::text, valid_to::text, reason from credit.limit_request where company_id=$1 and id=$2`,
      [ctx.companyId, i.requestId],
    );
    if (r.status !== 'submitted') throw new CommandError('validation', `The request is already ${r.status}`);
    if (r.requested_by === ctx.actor.userId)
      throw new CommandError('forbidden', 'The requester cannot approve their own limit request');
    if (i.reject) {
      if (!i.note) throw new CommandError('validation', 'A rejection needs a reason');
      await rows(
        ctx,
        `update credit.limit_request set status='rejected', decided_by=$3, decided_at=now(), decision_note=$4 where company_id=$1 and id=$2`,
        [ctx.companyId, i.requestId, ctx.actor.userId, i.note],
      );
      await ctx.emit('credit.limit.rejected', { requestId: i.requestId });
      return { status: 'rejected' as const };
    }
    // A temporary limit remembers the one it interrupts, so the previous limit resumes after it (§3.3 step 3).
    const prev = (
      await rows<{ amount: string; currency: string; tolerance_pct: string }>(
        ctx,
        `select amount::text, currency::text, tolerance_pct::text from masterdata.credit_limit
          where company_id=$1 and party_role_id=$2 and active and valid_from <= $3::date and $3::date <= coalesce(valid_to, 'infinity')`,
        [ctx.companyId, r.party_role_id, r.valid_from],
      )
    )[0];
    await callCommand(ctx, setCreditLimit, {
      partyRoleId: r.party_role_id,
      amount: r.requested_amount,
      currency: r.currency,
      tolerancePct: r.tolerance_pct,
      validFrom: r.valid_from,
      reason: `Limit request ${i.requestId}: ${r.reason}`,
    });
    await rows(
      ctx,
      `update credit.limit_request set status='approved', decided_by=$3, decided_at=now(), decision_note=$4,
          resume_amount=$5, resume_currency=$6, resume_tolerance_pct=$7 where company_id=$1 and id=$2`,
      [
        ctx.companyId,
        i.requestId,
        ctx.actor.userId,
        i.note ?? null,
        r.type === 'temporary' ? (prev?.amount ?? '0') : null,
        r.type === 'temporary' ? (prev?.currency ?? r.currency) : null,
        r.type === 'temporary' ? (prev?.tolerance_pct ?? '0') : null,
      ],
    );
    await ctx.emit('credit.limit.approved', { requestId: i.requestId });
    return { status: 'approved' as const };
  },
});

/** The daily job: a temporary limit past its date gives way to the one it interrupted (§10 check 5). Safe to run again. */
export const resumeLimits = defineCommand({
  name: 'credit.limit.resume',
  permission: 'credit.limit_request.edit',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const due = await rows<{
      id: string;
      party_role_id: string;
      valid_to: string;
      resume_amount: string;
      resume_currency: string;
      resume_tolerance_pct: string;
    }>(
      ctx,
      `select id, party_role_id, valid_to::text, resume_amount::text, resume_currency::text, resume_tolerance_pct::text
         from credit.limit_request
        where company_id=$1 and status='approved' and type='temporary' and resumed_on is null and valid_to < $2::date`,
      [ctx.companyId, on],
    );
    for (const d of due) {
      const from = await calc(ctx, '($1::date + 1)', [d.valid_to]);
      await callCommand(ctx, setCreditLimit, {
        partyRoleId: d.party_role_id,
        amount: d.resume_amount,
        currency: d.resume_currency,
        tolerancePct: d.resume_tolerance_pct,
        validFrom: from,
        reason: `The temporary limit ended on ${d.valid_to}; the previous limit resumes`,
      });
      await rows(ctx, 'update credit.limit_request set resumed_on=$3 where company_id=$1 and id=$2', [
        ctx.companyId,
        d.id,
        from,
      ]);
      await ctx.emit('credit.limit.changed', { requestId: d.id });
    }
    return { resumed: due.length };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Block proposals (§3.5): rules and people propose; a person confirms and releases (decision 4).

export const proposeBlock = defineCommand({
  name: 'credit.block.propose',
  permission: 'credit.block.create',
  schema: z.object({
    customerId: uuid,
    purposes: z.array(z.enum(PURPOSES)).min(1).default(['order', 'invoicing']),
    evidence: z.record(z.string(), z.unknown()),
    ruleId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const role = await customerRole(ctx, i.customerId);
    const open = await rows<{ id: string }>(
      ctx,
      `select id from credit.block_proposal where company_id=$1 and party_role_id=$2 and status='open' and active and rule_id is not distinct from $3`,
      [ctx.companyId, role.id, i.ruleId ?? null],
    );
    if (open[0]) return { id: open[0].id, created: false };
    const r = await one<{ id: string }>(
      ctx,
      `insert into credit.block_proposal (company_id, customer_id, party_role_id, rule_id, evidence, proposed_on, proposed_by, purposes)
       values ($1,$2,$3,$4,$5::jsonb,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.customerId,
        role.id,
        i.ruleId ?? null,
        JSON.stringify(i.evidence),
        await today(ctx),
        ctx.actor.userId,
        i.purposes,
      ],
    );
    await ctx.emit('credit.block.proposed', { proposalId: r.id });
    return { id: r.id, created: true };
  },
});

/**
 * The rules never block by themselves: this job writes proposals with their evidence and expires an open rule
 * proposal when the rule stops firing (§3.5, §10 check 7). Safe to run again.
 */
export const evaluateBlockRules = defineCommand({
  name: 'credit.block.evaluate',
  permission: 'credit.block.create',
  schema: z.object({ date: iso.optional() }),
  async handler(ctx, i) {
    const on = i.date ?? (await today(ctx));
    const rules = await rows<{
      id: string;
      kind: string;
      threshold_amount: string | null;
      threshold_currency: string | null;
      threshold_days: number | null;
      threshold_pct: string | null;
      purposes: string[];
    }>(
      ctx,
      `select id, kind, threshold_amount::text, threshold_currency::text, threshold_days, threshold_pct::text, purposes
         from credit.block_rule where company_id=$1 and active and valid_from <= $2::date and $2::date <= coalesce(valid_to, 'infinity')`,
      [ctx.companyId, on],
    );
    let proposed = 0;
    let expired = 0;
    for (const rule of rules) {
      const firing = new Map<string, Record<string, unknown>>();
      if (rule.kind === 'overdue_balance') {
        // Overdue past the days, with no open promise or dispute covering it: the collectable part counts.
        const dec = await decimalsOf(ctx, rule.threshold_currency!);
        const cands = await rows<{
          customer_id: string;
          currency: string;
          collectable: string;
          oldest: number;
          invoices: string[];
        }>(
          ctx,
          `select o.customer_id, o.currency::text, sum(o.collectable)::text as collectable, max(o.days_past_due)::int as oldest,
                  array_agg(o.number order by o.due_date) as invoices
             from collections.overdue_on($3::date) o
            where o.company_id=$1 and o.days_past_due > $2 and o.collectable > 0
              and not exists (select 1 from collections.promise p join collections.promise_line l on l.company_id=p.company_id and l.promise_id=p.id
                               where p.company_id=o.company_id and p.customer_id=o.customer_id and p.state='open' and l.state='open'
                                 and (cardinality(p.invoice_ids)=0 or o.invoice_id = any (p.invoice_ids)))
            group by o.customer_id, o.currency`,
          [ctx.companyId, rule.threshold_days, on],
        );
        const perCustomer = new Map<string, { total: string; oldest: number; invoices: string[] }>();
        for (const c of cands) {
          const rate = await calc(ctx, 'credit.rate_to($1,$2,$3,$4::date)', [
            ctx.companyId,
            c.currency,
            rule.threshold_currency,
            on,
          ]);
          const conv = await calc(ctx, 'round($1::numeric * $2::numeric, $3::int)', [
            c.collectable,
            rate,
            dec,
          ]);
          const cur = perCustomer.get(c.customer_id) ?? { total: '0', oldest: 0, invoices: [] };
          cur.total = await calc(ctx, '$1::numeric + $2::numeric', [cur.total, conv]);
          cur.oldest = Math.max(cur.oldest, c.oldest);
          cur.invoices.push(...c.invoices);
          perCustomer.set(c.customer_id, cur);
        }
        for (const [cust, v] of perCustomer)
          if ((await calc(ctx, '$1::numeric > $2::numeric', [v.total, rule.threshold_amount])) === 'true')
            firing.set(cust, {
              rule: 'overdue_balance',
              overdue: v.total,
              currency: rule.threshold_currency,
              oldestDaysPastDue: v.oldest,
              invoices: v.invoices,
            });
      } else {
        const cands = await rows<{ customer_id: string }>(
          ctx,
          `select r.party_id as customer_id from masterdata.party_role r join masterdata.credit_limit l on l.company_id=r.company_id and l.party_role_id=r.id
            where r.company_id=$1 and r.role='customer' and r.active and l.active and l.valid_from <= $2::date and $2::date <= coalesce(l.valid_to,'infinity')`,
          [ctx.companyId, on],
        );
        for (const c of cands) {
          const k = await evaluateCheck(ctx, {
            customerId: c.customer_id,
            amount: '0',
            currency: 'SAR',
            on,
          }).catch(() => undefined);
          if (!k || !k.limitAmount) continue;
          const over = await calc(ctx, 'round($1::numeric * (1 + $2::numeric / 100), 4)', [
            k.limitAmount,
            rule.threshold_pct,
          ]);
          if ((await calc(ctx, '$1::numeric > $2::numeric', [k.exposure, over])) === 'true')
            firing.set(c.customer_id, {
              rule: 'over_limit',
              exposure: k.exposure,
              limit: k.limitAmount,
              currency: k.currency,
              overByPct: rule.threshold_pct,
            });
        }
      }
      for (const [cust, evidence] of firing) {
        const p = await proposeBlockInternal(ctx, cust, rule.id, rule.purposes, evidence, on);
        if (p) proposed++;
      }
      const open = await rows<{ id: string; customer_id: string }>(
        ctx,
        `select id, customer_id from credit.block_proposal where company_id=$1 and rule_id=$2 and status='open' and active`,
        [ctx.companyId, rule.id],
      );
      for (const o of open)
        if (!firing.has(o.customer_id)) {
          await rows(
            ctx,
            `update credit.block_proposal set status='expired', decided_at=now(), reason='The rule stopped firing' where company_id=$1 and id=$2`,
            [ctx.companyId, o.id],
          );
          expired++;
        }
    }
    return { proposed, expired };
  },
});

async function proposeBlockInternal(
  ctx: CommandContext,
  customerId: string,
  ruleId: string,
  purposes: string[],
  evidence: Record<string, unknown>,
  on: string,
): Promise<boolean> {
  const role = await customerRole(ctx, customerId);
  if (role.status === 'blocked' || purposes.every((p) => role.blocks.includes(p))) return false;
  const open = await rows(
    ctx,
    `select 1 from credit.block_proposal where company_id=$1 and party_role_id=$2 and rule_id=$3 and status='open' and active`,
    [ctx.companyId, role.id, ruleId],
  );
  if (open[0]) return false;
  const r = await one<{ id: string }>(
    ctx,
    `insert into credit.block_proposal (company_id, customer_id, party_role_id, rule_id, evidence, proposed_on, proposed_by, purposes)
     values ($1,$2,$3,$4,$5::jsonb,$6,$7,$8) returning id`,
    [ctx.companyId, customerId, role.id, ruleId, JSON.stringify(evidence), on, ctx.actor.userId, purposes],
  );
  await ctx.emit('credit.block.proposed', { proposalId: r.id });
  return true;
}

export const confirmBlock = defineCommand({
  name: 'credit.block.confirm',
  permission: 'credit.block.confirm',
  schema: z.object({
    proposalId: uuid,
    purposes: z.array(z.enum(PURPOSES)).min(1).optional(),
    note: z.string().optional(),
    dismiss: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    const p = await one<{ status: string; customer_id: string; purposes: string[]; party_role_id: string }>(
      ctx,
      'select status, customer_id, purposes, party_role_id from credit.block_proposal where company_id=$1 and id=$2',
      [ctx.companyId, i.proposalId],
    );
    if (p.status !== 'open') throw new CommandError('validation', `The proposal is already ${p.status}`);
    if (i.dismiss) {
      if (!i.note) throw new CommandError('validation', 'Dismissing a proposal needs a reason');
      await rows(
        ctx,
        `update credit.block_proposal set status='dismissed', decided_by=$3, decided_at=now(), reason=$4 where company_id=$1 and id=$2`,
        [ctx.companyId, i.proposalId, ctx.actor.userId, i.note],
      );
      return { status: 'dismissed' as const };
    }
    const purposes = (i.purposes ?? p.purposes) as Purpose[];
    const reason = `credit: proposal ${i.proposalId}${i.note ? ` — ${i.note}` : ''}`;
    // The block is placed by the parties command (modules never write another module's tables).
    await callCommand(ctx, blockRole, {
      partyId: p.customer_id,
      role: 'customer',
      purposes,
      reason,
      unblock: false,
    });
    await rows(
      ctx,
      `update credit.block_proposal set status='confirmed', purposes=$3, decided_by=$4, decided_at=now(), reason=$5, block_reason=$6 where company_id=$1 and id=$2`,
      [ctx.companyId, i.proposalId, purposes, ctx.actor.userId, i.note ?? null, reason],
    );
    await ctx.emit('credit.block.applied', { proposalId: i.proposalId, customerId: p.customer_id });
    return { status: 'confirmed' as const };
  },
});

export const releaseBlock = defineCommand({
  name: 'credit.block.release',
  permission: 'credit.block.release',
  schema: z.object({ proposalId: uuid, note: z.string().min(3) }),
  async handler(ctx, i) {
    const p = await one<{
      status: string;
      customer_id: string;
      party_role_id: string;
      block_reason: string | null;
      released_at: string | null;
      decided_by: string | null;
    }>(
      ctx,
      'select status, customer_id, party_role_id, block_reason, released_at::text, decided_by from credit.block_proposal where company_id=$1 and id=$2',
      [ctx.companyId, i.proposalId],
    );
    if (p.status !== 'confirmed' || p.released_at)
      throw new CommandError('validation', 'There is no credit block to release on this proposal');
    const role = await customerRole(ctx, p.customer_id);
    // A credit release never lifts another kind of block (§3.5 step 5): the role's block must still be this one.
    if (role.block_reason !== p.block_reason)
      throw new CommandError(
        'validation',
        'The customer block is no longer this credit block; an administrative block is not lifted here',
      );
    await callCommand(ctx, blockRole, {
      partyId: p.customer_id,
      role: 'customer',
      purposes: [],
      reason: i.note,
      unblock: true,
    });
    await rows(
      ctx,
      `update credit.block_proposal set released_by=$3, released_at=now(), release_note=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, i.proposalId, ctx.actor.userId, i.note],
    );
    await ctx.emit('credit.block.released', { proposalId: i.proposalId, customerId: p.customer_id });
    // Segregation of duties, starter rule (warn): whoever confirmed the block does not release it.
    return {
      status: 'released' as const,
      warnings:
        p.decided_by === ctx.actor.userId ? ['The person who confirmed the block also released it'] : [],
    };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Cover and risk class.

export const recordCover = defineCommand({
  name: 'credit.cover.record',
  permission: 'credit.cover.create',
  schema: z.object({
    customerId: uuid,
    kind: z.enum(['guarantee', 'deposit', 'insurance', 'other']),
    amount: money,
    currency: z.string().length(3),
    validFrom: iso,
    validTo: iso,
    issuer: z.string().optional(),
    reference: z.string().optional(),
  }),
  async handler(ctx, i) {
    await customerRole(ctx, i.customerId);
    return one<{ id: string }>(
      ctx,
      `insert into credit.cover (company_id, customer_id, kind, amount, currency, valid_from, valid_to, issuer, reference)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning id`,
      [
        ctx.companyId,
        i.customerId,
        i.kind,
        i.amount,
        i.currency,
        i.validFrom,
        i.validTo,
        i.issuer ?? null,
        i.reference ?? null,
      ],
    );
  },
});

/** A person sets the class (decision 2). A change of class publishes `credit.score.changed`; it never touches a limit or a block. */
export const rateCustomer = defineCommand({
  name: 'credit.score.rate',
  permission: 'credit.rating.create',
  schema: z.object({
    customerId: uuid,
    riskClass: z.enum(['A', 'B', 'C', 'D', 'unrated']),
    analystRating: z.number().int().min(0).max(100).optional(),
    note: z.string().optional(),
    overrideReason: z.string().min(3).optional(),
  }),
  async handler(ctx, i) {
    await customerRole(ctx, i.customerId);
    const prev = await rows<{ risk_class: string }>(
      ctx,
      'select risk_class from credit.current_rating where company_id=$1 and customer_id=$2',
      [ctx.companyId, i.customerId],
    );
    const r = await one<{ id: string }>(
      ctx,
      `insert into credit.rating (company_id, customer_id, risk_class, analyst_rating, note, rated_on, is_override, override_reason)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.customerId,
        i.riskClass,
        i.analystRating ?? null,
        i.note ?? null,
        await today(ctx),
        i.overrideReason !== undefined,
        i.overrideReason ?? null,
      ],
    );
    const before = prev[0]?.risk_class ?? 'unrated';
    if (before !== i.riskClass)
      await ctx.emit('credit.score.changed', { customerId: i.customerId, from: before, to: i.riskClass });
    return { id: r.id, changed: before !== i.riskClass };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// The position (§7), read only: limit, exposure and its components, remaining credit, class, blocks.
export async function creditPosition(ctx: CommandContext, customerId: string, on?: string) {
  const d = on ?? (await today(ctx));
  const c = await evaluateCheck(ctx, { customerId, amount: '0', currency: 'SAR', on: d });
  const cls = await rows<{ risk_class: string }>(
    ctx,
    'select risk_class from credit.current_rating where company_id=$1 and customer_id=$2',
    [ctx.companyId, customerId],
  );
  return { ...c, riskClass: cls[0]?.risk_class ?? 'unrated', on: d };
}

// ---------------------------------------------------------------------------------------------------------------
/** Gives a company the delivered credit configuration (dated, each with its source) and numbering. Safe to run again. */
export async function provisionCredit(admin: pg.Pool, companyId: string): Promise<void> {
  const q = <T extends pg.QueryResultRow = pg.QueryResultRow>(sql: string, p: unknown[] = []) =>
    admin.query<T>(sql, p);
  await q(
    `insert into credit.exposure_formula (company_id, valid_from, source_ref, source)
     select $1, date '2026-01-01', 'ADR-0012 decision 3 (credit-management.md §3.1)', 'seed'
      where not exists (select 1 from credit.exposure_formula where company_id=$1)`,
    [companyId],
  );
  for (const [key, value, src] of [
    ['exception_validity_days', '14', 'ADR-0012 decision 5'],
    ['standing_exception_max_days', '90', 'ADR-0012 decision 5'],
    ['exception_owner_amount', '0', 'The owner sets this; zero means no owner step yet'],
    ['limit_owner_amount', '0', 'The owner sets this; zero means no owner step yet'],
    ['cover_expiry_notice_days', '30', 'credit-management.md §3.8'],
  ] as const)
    await q(
      `insert into credit.setting (company_id, key, value, valid_from, source_ref, source)
       select $1,$2::text,$3::numeric,date '2026-01-01',$4,'seed' where not exists (select 1 from credit.setting where company_id=$1 and key=$2)`,
      [companyId, key, value, src],
    );
  await q(
    `insert into credit.requirement (company_id, terms_days_over, valid_from, source_ref, source)
     select $1, 30, date '2026-01-01', 'credit-management.md §3.2 (payment terms longer than 30 days)', 'seed'
      where not exists (select 1 from credit.requirement where company_id=$1)`,
    [companyId],
  );
  for (const [key, prefix, en, ar] of [
    [SERIES_CREDIT.limitRequest, 'LR', 'Credit limit request', 'طلب حد ائتماني'],
    [SERIES_CREDIT.exception, 'CX', 'Credit exception', 'استثناء ائتماني'],
  ] as const) {
    if ((await q('select 1 from numbering.series where company_id=$1 and key=$2', [companyId, key])).rows[0])
      continue;
    const s = await q<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source)
       values ($1,$2,$2,$3,$4,'standard','create','company',true,'seed') returning id`,
      [companyId, key, en, ar],
    );
    await q(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01','{prefix}-{seq:6}',$3,'never','seed')`,
      [companyId, s.rows[0]!.id, prefix],
    );
  }
}
