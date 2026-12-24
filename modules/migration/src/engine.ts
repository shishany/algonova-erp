import {
  CommandError,
  defineCommand,
  executeCommand,
  getPool,
  withActor,
  type Actor,
  type CommandContext,
} from '@algonova/kernel';
import { one, rows, today } from '@algonova/masterdata';
import { createHash, randomUUID } from 'node:crypto';
import type pg from 'pg';
import { z } from 'zod';
import { CsvError, parseCsv, writeCsv } from './csv';
import {
  MESSAGES,
  definitionFor,
  rowHash,
  templateVersion,
  type ImportDefinition,
  type MessageCode,
  type RowIssue,
} from './definitions';

// The import engine, first slice (data-import.md §4.4 to §4.8, ADR-0014): stage rows, validate, dry run, apply with the
// unchanged-row skip, the bilingual report and the purge. Every row is loaded by calling its entity command.

const uuid = z.string().uuid();
const MAX_FILE_CHARS = 20_000_000;
const EXAMPLE_PREFIX = '(example)';

const need = async (ctx: CommandContext, key: string) => {
  const ok = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [ctx.companyId, key]);
  if (!ok.ok) throw new CommandError('forbidden', `Missing permission ${key}`);
};

const defOf = (entity: string): ImportDefinition => {
  const def = definitionFor(entity);
  if (!def) throw new CommandError('validation', `The entity ${entity} cannot be imported`);
  return def;
};

interface JobRow extends Record<string, unknown> {
  id: string;
  entity: string;
  mode: 'create_only' | 'update_only' | 'create_or_update';
  status: string;
  src_system: string;
  version: number;
}

const jobOf = (ctx: CommandContext, id: string) =>
  one<JobRow>(
    ctx,
    'select id, entity, mode, status, src_system, version from integration.import_job where company_id=$1 and id=$2 and active',
    [ctx.companyId, id],
  );

const setJob = async (ctx: CommandContext, job: JobRow, set: Record<string, unknown>) => {
  const fresh = await jobOf(ctx, job.id);
  await ctx.updateWithVersion('integration.import_job', job.id, fresh.version, set);
};

async function addIssues(ctx: CommandContext, jobId: string, rowNo: number, issues: RowIssue[]) {
  for (const i of issues) {
    const msg = (MESSAGES as Record<string, { en: string; ar: string }>)[i.code];
    await rows(
      ctx,
      `insert into integration.import_error (company_id, job_id, row_no, field, code, message_en, message_ar, severity, category, original_value)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
      [
        ctx.companyId,
        jobId,
        rowNo,
        i.field,
        i.code,
        i.messageEn ?? msg?.en ?? i.code,
        i.messageAr ?? msg?.ar ?? i.code,
        i.severity,
        i.category ?? null,
        i.original ?? null,
      ],
    );
  }
}

const clearIssues = (ctx: CommandContext, jobId: string) =>
  rows(ctx, 'update integration.import_error set active=false where company_id=$1 and job_id=$2 and active', [
    ctx.companyId,
    jobId,
  ]);

interface StagedRow extends Record<string, unknown> {
  id: string;
  row_no: number;
  raw: Record<string, string>;
  normalised: Record<string, unknown> | null;
  status: string;
  row_hash: string | null;
}

const rowsOf = (ctx: CommandContext, jobId: string, statuses: string[]) =>
  rows<StagedRow>(
    ctx,
    `select id, row_no, raw, normalised, status, row_hash from integration.import_row
      where company_id=$1 and job_id=$2 and active and status = any($3::text[]) order by row_no`,
    [ctx.companyId, jobId, statuses],
  );

const setRow = (ctx: CommandContext, id: string, set: { status: string; [k: string]: unknown }) => {
  const cols = Object.keys(set);
  return rows(
    ctx,
    `update integration.import_row set ${cols.map((c, n) => `${c}=$${n + 3}`).join(', ')} where company_id=$1 and id=$2`,
    [ctx.companyId, id, ...cols.map((c) => set[c])],
  );
};

const linkOf = async (ctx: CommandContext, entity: string, src: string, key: string) =>
  (
    await rows<{ id: string; record_id: string; row_hash: string }>(
      ctx,
      'select id, record_id, row_hash from integration.import_link where company_id=$1 and entity=$2 and src_system=$3 and src_key=$4',
      [ctx.companyId, entity, src, key],
    )
  )[0];

// ---------------------------------------------------------------------------------------------------------------
export const createImportJob = defineCommand({
  name: 'integration.import.create_job',
  permission: 'integration.import_job.create',
  schema: z.object({
    entity: z.string(),
    mode: z.enum(['create_only', 'update_only', 'create_or_update']).default('create_or_update'),
    fileName: z.string().min(1),
    /** The file's text. Only `.csv` is read in this slice; a spreadsheet is refused with the reason (§4.2). */
    content: z.string().max(MAX_FILE_CHARS),
    srcSystem: z
      .string()
      .regex(/^[a-z0-9_.-]{1,40}$/)
      .default('file'),
  }),
  async handler(ctx, i) {
    const def = defOf(i.entity);
    await need(ctx, def.importPermission);
    if (!/\.csv$/i.test(i.fileName))
      throw new CommandError('validation', 'Only .csv files are read in this version; save the sheet as CSV');
    let table: string[][];
    try {
      table = parseCsv(i.content);
    } catch (e) {
      if (e instanceof CsvError) throw new CommandError('validation', e.message);
      throw e;
    }
    const header = (table[0] ?? []).map((h) => h.trim());
    if (header.length === 0) throw new CommandError('validation', 'The file has no header row');
    const missing = def.fields.filter((f) => f.required && !header.includes(f.key)).map((f) => f.key);
    if (missing.length)
      throw new CommandError('validation', `Required columns are missing: ${missing.join(', ')}`);
    let body = table.slice(1);
    // The bilingual template has the Arabic labels in its second line and an example in its third (§4.2).
    if (body[0] && def.fields.some((f) => body[0]!.includes(f.labelAr))) body = body.slice(1);
    body = body.filter((r) => !(r[0] ?? '').trim().startsWith(EXAMPLE_PREFIX));
    const limit = (
      await one<{ v: number }>(ctx, 'select integration.config_int($1, core.business_date()) as v', [
        'import.row_limit',
      ])
    ).v;
    if (body.length > limit)
      throw new CommandError('validation', `The file has ${body.length} rows; the limit is ${limit} per job`);
    const known = new Set(def.fields.map((f) => f.key));
    const staged = body.map((cells, n) => ({
      n: n + 2,
      raw: Object.fromEntries(
        header.map((h, c) => [h, cells[c] ?? '']).filter(([h]) => known.has(h as string)),
      ),
    }));
    const job = await one<{ id: string }>(
      ctx,
      `insert into integration.import_job (company_id, entity, mode, status, src_system, file_name, file_hash, template_version, row_count)
       values ($1,$2,$3,'staged',$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.entity,
        i.mode,
        i.srcSystem,
        i.fileName,
        createHash('sha256').update(i.content).digest('hex'),
        templateVersion(def),
        staged.length,
      ],
    );
    await rows(ctx, 'insert into integration.import_file (company_id, job_id, content) values ($1,$2,$3)', [
      ctx.companyId,
      job.id,
      i.content,
    ]);
    await rows(
      ctx,
      `insert into integration.import_row (company_id, job_id, row_no, raw)
       select $1, $2, (r->>'n')::int, r->'raw' from jsonb_array_elements($3::jsonb) r`,
      [ctx.companyId, job.id, JSON.stringify(staged)],
    );
    await ctx.emit('integration.import.staged', { jobId: job.id, entity: i.entity, rows: staged.length });
    return { jobId: job.id, rowCount: staged.length, templateVersion: templateVersion(def) };
  },
});

// ---------------------------------------------------------------------------------------------------------------
const needEntityRights = async (ctx: CommandContext, job: JobRow) => {
  await need(ctx, defOf(job.entity).importPermission);
};

export const validateImportJob = defineCommand({
  name: 'integration.import.validate',
  permission: 'integration.import_job.edit',
  schema: z.object({ jobId: uuid }),
  async handler(ctx, i) {
    const job = await jobOf(ctx, i.jobId);
    await needEntityRights(ctx, job);
    if (!['staged', 'validated', 'dry_run_done'].includes(job.status))
      throw new CommandError('validation', `A job that is ${job.status} cannot be validated again`);
    const def = defOf(job.entity);
    await clearIssues(ctx, job.id);
    const staged = await rowsOf(ctx, job.id, [
      'staged',
      'valid',
      'rejected',
      'dry_run_ok',
      'skipped_unchanged',
    ]);
    const seen = new Set<string>();
    const counts = { valid: 0, rejected: 0, skipped_unchanged: 0 };
    const assumptions: Record<string, number> = {};
    for (const r of staged) {
      const n = def.normalise(r.raw);
      const issues = [...n.issues];
      const key = n.values.externalId as string | undefined;
      if (key) {
        if (seen.has(key))
          issues.push({ field: 'external_id', code: 'duplicate_in_file', severity: 'error' });
        seen.add(key);
      }
      if (!issues.some((x) => x.severity === 'error') && def.resolve)
        issues.push(...(await def.resolve(ctx, n.values)));
      let status = 'valid';
      let hash: string | null = null;
      if (!issues.some((x) => x.severity === 'error') && key) {
        hash = rowHash(n.values);
        const link = await linkOf(ctx, job.entity, job.src_system, key);
        if (link && job.mode === 'create_only')
          issues.push({ field: 'external_id', code: 'exists_create_only', severity: 'error' });
        else if (!link && job.mode === 'update_only')
          issues.push({ field: 'external_id', code: 'missing_update_only', severity: 'error' });
        else if (link && link.row_hash === hash) status = 'skipped_unchanged';
      }
      if (issues.some((x) => x.severity === 'error')) status = 'rejected';
      // An assumption counts only for a row that will load; a rejected row applied nothing.
      if (status !== 'rejected')
        for (const a of issues.filter((x) => x.severity === 'assumption'))
          assumptions[a.category ?? a.code] = (assumptions[a.category ?? a.code] ?? 0) + 1;
      await addIssues(ctx, job.id, r.row_no, issues);
      await setRow(ctx, r.id, { status, normalised: JSON.stringify(n.values), row_hash: hash });
      counts[status as keyof typeof counts] += 1;
    }
    await setJob(ctx, job, { status: 'validated', assumptions: JSON.stringify(assumptions) });
    return { ...counts, read: staged.length, assumptions };
  },
});

const asRequest = (ctx: CommandContext, key: string, input: unknown, dryRun: boolean) => ({
  actor: ctx.actor as Actor,
  companyId: ctx.companyId,
  input,
  idempotencyKey: key,
  channel: 'import' as const,
  dryRun,
});

export const dryRunImportJob = defineCommand({
  name: 'integration.import.dry_run',
  permission: 'integration.import_job.edit',
  schema: z.object({ jobId: uuid }),
  async handler(ctx, i) {
    const job = await jobOf(ctx, i.jobId);
    await needEntityRights(ctx, job);
    if (!['validated', 'dry_run_done'].includes(job.status))
      throw new CommandError('validation', 'Validate the job before a dry run');
    const def = defOf(job.entity);
    const pool = getPool();
    const counts = { would_create: 0, would_update: 0, skipped_unchanged: 0, rejected: 0 };
    const attempt = randomUUID();
    for (const r of await rowsOf(ctx, job.id, ['valid', 'dry_run_ok', 'skipped_unchanged', 'rejected'])) {
      if (r.status === 'skipped_unchanged') {
        counts.skipped_unchanged += 1;
        continue;
      }
      if (r.status === 'rejected') {
        counts.rejected += 1;
        continue;
      }
      const { command, input } = def.toCommand(r.normalised ?? {}, job.src_system);
      const result = await executeCommand(
        pool,
        command,
        asRequest(ctx, `dry:${attempt}:${r.row_no}`, input, true),
      );
      if (result.ok) {
        const updated = Boolean((result.data as { updated?: boolean } | null)?.updated);
        counts[updated ? 'would_update' : 'would_create'] += 1;
        await setRow(ctx, r.id, { status: 'dry_run_ok' });
      } else {
        counts.rejected += 1;
        await addIssues(ctx, job.id, r.row_no, [
          {
            field: null,
            code: 'command_refused',
            severity: 'error',
            messageEn: result.message,
            messageAr: result.message,
          },
        ]);
        await setRow(ctx, r.id, { status: 'rejected' });
      }
    }
    await setJob(ctx, job, { status: 'dry_run_done' });
    return counts;
  },
});

export const applyImportJob = defineCommand({
  name: 'integration.import.apply',
  permission: 'integration.import_job.edit',
  schema: z.object({ jobId: uuid }),
  async handler(ctx, i) {
    const job = await jobOf(ctx, i.jobId);
    await needEntityRights(ctx, job);
    if (!['validated', 'dry_run_done'].includes(job.status))
      throw new CommandError('validation', 'Validate the job before it is applied');
    const def = defOf(job.entity);
    const pool = getPool();
    await rows(
      ctx,
      "update integration.import_error set active=false where company_id=$1 and job_id=$2 and active and code='command_refused'",
      [ctx.companyId, job.id],
    );
    await setJob(ctx, job, { status: 'importing' });
    const counts = { created: 0, updated: 0, skipped: 0, rejected: 0 };
    const staged = await rowsOf(ctx, job.id, ['valid', 'dry_run_ok', 'skipped_unchanged', 'rejected']);
    const failedBeforeApply = new Set(
      (
        await rows<{ row_no: number }>(
          ctx,
          "select distinct row_no from integration.import_error where company_id=$1 and job_id=$2 and active and severity='error' and code <> 'command_refused'",
          [ctx.companyId, job.id],
        )
      ).map((e) => e.row_no),
    );
    for (const r of staged) {
      if (failedBeforeApply.has(r.row_no)) {
        counts.rejected += 1;
        continue;
      }
      const values = r.normalised ?? {};
      const key = values.externalId as string;
      const hash = rowHash(values);
      const link = await linkOf(ctx, job.entity, job.src_system, key);
      if (link && link.row_hash === hash) {
        counts.skipped += 1;
        await setRow(ctx, r.id, { status: 'skipped_unchanged', row_hash: hash });
        continue;
      }
      if (def.resolve) {
        const refIssues = await def.resolve(ctx, values);
        if (refIssues.length) {
          counts.rejected += 1;
          await addIssues(ctx, job.id, r.row_no, refIssues);
          await setRow(ctx, r.id, { status: 'rejected' });
          continue;
        }
      }
      const { command, input } = def.toCommand(values, job.src_system);
      // One idempotency key per job and row: stopping and applying again never loads a row twice.
      const result = await executeCommand(
        pool,
        command,
        asRequest(ctx, `import:${job.id}:${r.row_no}`, input, false),
      );
      if (!result.ok) {
        counts.rejected += 1;
        await addIssues(ctx, job.id, r.row_no, [
          {
            field: null,
            code: 'command_refused',
            severity: 'error',
            messageEn: result.message,
            messageAr: result.message,
          },
        ]);
        await setRow(ctx, r.id, { status: 'rejected' });
        continue;
      }
      const data = result.data as { id: string; updated?: boolean };
      const outcome = data.updated ? 'updated' : 'created';
      counts[outcome] += 1;
      await setRow(ctx, r.id, { status: 'applied', record_id: data.id, row_hash: hash, outcome });
      if (link)
        await rows(
          ctx,
          'update integration.import_link set record_id=$3, last_job_id=$4, last_row_no=$5, row_hash=$6 where company_id=$1 and id=$2',
          [ctx.companyId, link.id, data.id, job.id, r.row_no, hash],
        );
      else
        await rows(
          ctx,
          `insert into integration.import_link (company_id, entity, src_system, src_key, record_id, last_job_id, last_row_no, row_hash)
           values ($1,$2,$3,$4,$5,$6,$7,$8)`,
          [ctx.companyId, job.entity, job.src_system, key, data.id, job.id, r.row_no, hash],
        );
    }
    const date = await today(ctx);
    const days = (
      await one<{ v: number }>(ctx, 'select integration.config_int($1, $2::date) as v', [
        'import.retention_days',
        date,
      ])
    ).v;
    await setJob(ctx, job, {
      status: 'completed',
      counts: JSON.stringify({ read: staged.length, ...counts }),
      completed_at: new Date().toISOString(),
      purge_after: (await one<{ d: string }>(ctx, 'select ($1::date + $2::int)::text as d', [date, days])).d,
    });
    await ctx.emit('integration.import.completed', { jobId: job.id, ...counts });
    return { read: staged.length, ...counts };
  },
});

export const cancelImportJob = defineCommand({
  name: 'integration.import.cancel',
  permission: 'integration.import_job.edit',
  schema: z.object({ jobId: uuid }),
  async handler(ctx, i) {
    const job = await jobOf(ctx, i.jobId);
    if (['completed', 'importing', 'cancelled'].includes(job.status))
      throw new CommandError('validation', `A job that is ${job.status} cannot be cancelled`);
    await setJob(ctx, job, { status: 'cancelled' });
    return { cancelled: true };
  },
});

// ---------------------------------------------------------------------------------------------------------------
/** The bilingual report in the order of the original rows (§4.8). Cells that start with = + - @ are written as text. */
export async function importReport(
  pool: pg.Pool,
  actor: Actor,
  companyId: string,
  jobId: string,
): Promise<{ csv: string; counts: Record<string, unknown>; assumptions: Record<string, unknown> }> {
  return withActor(pool, actor, companyId, async (client) => {
    const job = await client.query<{ counts: Record<string, unknown>; assumptions: Record<string, unknown> }>(
      'select counts, assumptions from integration.import_job where company_id=$1 and id=$2',
      [companyId, jobId],
    );
    if (!job.rows[0]) throw new CommandError('not_found', 'The job does not exist or is not visible');
    const errs = await client.query<Record<string, string | number | null>>(
      `select row_no, severity, field, code, message_en, message_ar, category, original_value
         from integration.import_error where company_id=$1 and job_id=$2 and active order by row_no, id`,
      [companyId, jobId],
    );
    const csv = writeCsv([
      [
        'row',
        'severity',
        'field',
        'code',
        'message (English)',
        'الرسالة (العربية)',
        'category',
        'original value',
      ],
      ...errs.rows.map((e) => [
        String(e.row_no),
        String(e.severity),
        String(e.field ?? ''),
        String(e.code),
        String(e.message_en),
        String(e.message_ar),
        String(e.category ?? ''),
        String(e.original_value ?? ''),
      ]),
    ]);
    return { csv, counts: job.rows[0].counts, assumptions: job.rows[0].assumptions };
  });
}

/** Run by the worker every day as the service role: removes raw files and staged values past their date (§6 rule 8). */
export async function purgeExpiredImportData(pool: pg.Pool, on?: string): Promise<number> {
  const res = await pool.query<{ n: number }>(
    on ? 'select integration.purge_expired($1::date) as n' : 'select integration.purge_expired() as n',
    on ? [on] : [],
  );
  return res.rows[0]?.n ?? 0;
}

export type { MessageCode };
