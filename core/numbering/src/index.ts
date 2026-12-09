import { evaluateCondition, type Condition } from '@algonova/expression';
import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { z } from 'zod';

/** Hijri year of a Gregorian date (Umm al-Qura), for `{hyyyy}` patterns. */
export function hijriYear(isoDate: string): number {
  const y = new Intl.DateTimeFormat('en-u-ca-islamic-umalqura', { year: 'numeric', timeZone: 'UTC' }).format(
    new Date(`${isoDate}T12:00:00Z`),
  );
  return Number(y.replace(/\D/g, '').slice(0, 4));
}

export interface IssueRequest {
  /** The series key, or the document type whose series are chosen by selection rules. */
  series?: string;
  documentType: string;
  documentId: string | null;
  /** The document date in Riyadh time decides year, month and the date control (numbering.md §6 rule 4). */
  docDate: string;
  branchId?: string | null;
  /** Fields the selection rules read (branch, subtype, channel…). */
  context?: Record<string, unknown>;
  /** The typed number for external series. */
  external?: string;
}
export interface IssuedNumber {
  number: string;
  value: number | null;
  counterId: string | null;
  seriesKey: string;
}

/** Chooses the series for a document type: the first whose selection rule matches, else the fallback (§4.1 step 2). */
export async function chooseSeries(
  ctx: CommandContext,
  documentType: string,
  fields: Record<string, unknown>,
): Promise<string> {
  const { rows } = await ctx.client.query<{
    key: string;
    selection_rule: Condition | null;
    is_fallback: boolean;
  }>(
    `select key, selection_rule, is_fallback from numbering.series
     where company_id = $1 and document_type = $2 and active order by order_no, key`,
    [ctx.companyId, documentType],
  );
  const hit = rows.find((r) => r.selection_rule && evaluateCondition(r.selection_rule, { fields }));
  const chosen = hit ?? rows.find((r) => r.is_fallback);
  if (!chosen) throw new CommandError('failed', `No numbering series for ${documentType}`);
  return chosen.key;
}

/**
 * Draws a number inside the command's own transaction (numbering.md §4.1): the counter is locked, incremented and logged with
 * the document, so a failure later in the command rolls the number back too. Never call from the client.
 */
export async function issueNumber(ctx: CommandContext, req: IssueRequest): Promise<IssuedNumber> {
  const key =
    req.series ?? (await chooseSeries(ctx, req.documentType, { branch_id: req.branchId, ...req.context }));
  try {
    const { rows } = await ctx.client.query<{
      r: { number: string; value: number | null; counter_id: string | null };
    }>('select numbering.issue($1, $2, $3, $4, $5, $6, $7) as r', [
      key,
      req.branchId ?? null,
      req.docDate,
      req.documentType,
      req.documentId,
      hijriYear(req.docDate),
      req.external ?? null,
    ]);
    const r = rows[0]!.r;
    return { number: r.number, value: r.value, counterId: r.counter_id, seriesKey: key };
  } catch (e) {
    const err = e as { code?: string; message?: string };
    // Date control, format and unknown series are the caller's mistake, not a crash.
    if (err.code === '22023' || err.code === 'P0002')
      throw new CommandError('validation', err.message ?? 'Numbering refused');
    if (err.code === '23505') throw new CommandError('validation', 'That number is already used');
    throw e;
  }
}

export const NUMBERING_EVENTS = [
  'numbering.number.issued',
  'numbering.gap.detected',
  'numbering.gap.explained',
  'numbering.counter.adjusted',
] as const;

const bilingual = z.object({ en: z.string().trim().min(1), ar: z.string().trim().min(1) });

export const createSeries = defineCommand({
  name: 'numbering.series.create',
  permission: 'numbering.series.create',
  schema: z.object({
    key: z.string().regex(/^[a-z_]+\.[a-z_]+$/),
    documentType: z.string().min(1),
    name: bilingual,
    kind: z.enum(['gapless', 'standard', 'external']),
    assignAt: z.enum(['create', 'final']).default('create'),
    scope: z.enum(['company', 'branch', 'group']).default('company'),
    selectionRule: z.custom<Condition>().nullish(),
    isFallback: z.boolean().default(true),
    countsAsInvoice: z.boolean().default(false),
    version: z.object({
      validFrom: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
      pattern: z.string().regex(/\{seq:[0-9]+\}/, 'The pattern must contain {seq:n}'),
      prefix: z.string().default(''),
      reset: z.enum(['never', 'yearly', 'monthly', 'hijri_yearly']).default('never'),
      externalFormat: z.string().optional(),
    }),
  }),
  async handler(ctx, i) {
    const s = await ctx.client.query<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, selection_rule, is_fallback, counts_as_invoice)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) returning id`,
      [
        ctx.companyId,
        i.key,
        i.documentType,
        i.name.en,
        i.name.ar,
        i.kind,
        i.kind === 'gapless' ? 'final' : i.assignAt,
        i.scope,
        i.selectionRule ? JSON.stringify(i.selectionRule) : null,
        i.isFallback,
        i.countsAsInvoice,
      ],
    );
    await ctx.client.query(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, external_format)
       values ($1,$2,$3,$4,$5,$6,$7)`,
      [
        ctx.companyId,
        s.rows[0]!.id,
        i.version.validFrom,
        i.version.pattern,
        i.version.prefix,
        i.version.reset,
        i.version.externalFormat ?? null,
      ],
    );
    return { id: s.rows[0]!.id };
  },
});

/** A change to a series that has issued numbers is a new version valid from a later date (numbering.md §4.4). */
export const addSeriesVersion = defineCommand({
  name: 'numbering.series.add_version',
  permission: 'numbering.series.edit',
  schema: z.object({
    seriesKey: z.string(),
    validFrom: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    pattern: z.string().regex(/\{seq:[0-9]+\}/),
    prefix: z.string().default(''),
    reset: z.enum(['never', 'yearly', 'monthly', 'hijri_yearly']).default('never'),
  }),
  async handler(ctx, i) {
    const s = await ctx.client.query<{ id: string }>(
      'select id from numbering.series where company_id=$1 and key=$2',
      [ctx.companyId, i.seriesKey],
    );
    if (!s.rows[0]) throw new CommandError('not_found', 'Unknown series');
    const issued = await ctx.client.query<{ d: string | null }>(
      `select max(v.valid_from)::text as d from numbering.series_version v where v.company_id=$1 and v.series_id=$2 and v.first_issued_at is not null`,
      [ctx.companyId, s.rows[0].id],
    );
    if (issued.rows[0]?.d && i.validFrom <= issued.rows[0].d)
      throw new CommandError('validation', 'A series that has issued numbers changes only from a later date');
    await ctx.client.query(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset) values ($1,$2,$3,$4,$5,$6)`,
      [ctx.companyId, s.rows[0].id, i.validFrom, i.pattern, i.prefix, i.reset],
    );
    return { ok: true };
  },
});

export const explainGap = defineCommand({
  name: 'numbering.gap.explain',
  permission: 'numbering.gap.explain',
  schema: z.object({ gapId: z.string().uuid(), reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    const r = await ctx.client.query(
      `update numbering.gap set reason=$3, reason_by=auth.uid(), reason_at=now() where company_id=$1 and id=$2 and reason is null returning id`,
      [ctx.companyId, i.gapId, i.reason],
    );
    if (!r.rows[0]) throw new CommandError('not_found', 'The gap does not exist or already has a reason');
    await ctx.emit('numbering.gap.explained', { gapId: i.gapId });
    return { ok: true };
  },
});

/** Forward only; records the old value, the new value and the reason (§4.4). */
export const adjustCounter = defineCommand({
  name: 'numbering.counter.adjust',
  permission: 'numbering.counter.adjust',
  schema: z.object({
    counterId: z.string().uuid(),
    newValue: z.number().int().positive(),
    reason: z.string().trim().min(3),
  }),
  async handler(ctx, i) {
    const c = await ctx.client.query<{ last_value: string }>(
      'select last_value from numbering.counter where company_id=$1 and id=$2',
      [ctx.companyId, i.counterId],
    );
    if (!c.rows[0]) throw new CommandError('not_found', 'Unknown counter');
    const old = Number(c.rows[0].last_value);
    if (i.newValue <= old) throw new CommandError('validation', 'A counter can only move forward');
    // The adjustment is the only writer of the counter besides issue(); it goes through a security-definer helper.
    await ctx.client.query('select numbering.adjust_counter($1, $2, $3)', [
      i.counterId,
      i.newValue,
      i.reason,
    ]);
    await ctx.emit('numbering.counter.adjusted', { counterId: i.counterId, from: old, to: i.newValue });
    return { from: old, to: i.newValue };
  },
});

export async function detectGaps(ctx: CommandContext): Promise<number> {
  const r = await ctx.client.query<{ n: number }>('select numbering.detect_gaps($1) as n', [ctx.companyId]);
  return r.rows[0]!.n;
}
