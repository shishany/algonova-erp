import { createHash } from 'node:crypto';
import type pg from 'pg';
import type { ZodType } from 'zod';
import { type Actor, setActor, withActor } from './db';
import { CommandError, VersionConflictError } from './errors';

export type Channel =
  | 'web'
  | 'mobile'
  | 'api'
  | 'email_link'
  | 'whatsapp'
  | 'import'
  | 'job'
  | 'script'
  | 'test';

/** What a handler receives: a client already running as the signed-in user inside the command's transaction. */
export interface CommandContext {
  client: pg.PoolClient;
  actor: Actor;
  companyId: string;
  commandLogId: string;
  /** Writes `set` to a company row if its `version` is still `expectedVersion`; otherwise a VersionConflictError. */
  updateWithVersion: (
    table: string,
    id: string,
    expectedVersion: number,
    set: Record<string, unknown>,
  ) => Promise<Record<string, unknown>>;
  emit: (event: string, payload?: Record<string, unknown>) => Promise<void>;
}

/**
 * How a module offers a command to the outside (api-and-webhooks.md §4.2). A command without this is `internal`: nothing is
 * reachable from the API until the module that owns the command says so here.
 */
export interface ApiExposure {
  /** `api` is for keys and sessions; `api_agent` also gives the command to agents as a tool. */
  exposure: 'api' | 'api_agent';
  summaryEn: string;
  summaryAr: string;
  /** What a call spends from the rate bucket: a command 2 by default, an export or render 20. */
  cost?: number;
}

export interface CommandDefinition<I, O> {
  /** Unique, `module.object.verb`, e.g. `core.branch.create`. */
  name: string;
  /** The catalogue permission needed; may depend on the input (e.g. deactivate vs edit). */
  permission: string | ((input: I) => string);
  schema: ZodType<I>;
  handler: (ctx: CommandContext, input: I) => Promise<O>;
  /** Absent means internal: closed by default. */
  api?: ApiExposure;
}

/** Every write is a command: validated, permission-checked, idempotent and audited (CLAUDE.md rule 4). */
export function defineCommand<I, O>(definition: CommandDefinition<I, O>): CommandDefinition<I, O> {
  return definition;
}

export interface CommandRequest {
  actor: Actor;
  companyId: string;
  input: unknown;
  /** A retried request with the same key gets the first result and writes nothing twice. */
  idempotencyKey: string;
  channel?: Channel;
  requestId?: string;
  /**
   * Runs everything (validation, permission, handler, numbering draws) and then rolls the whole transaction back, so a dry
   * run proves what a command would do and writes nothing, not even a log row (data-import.md §4.7 rule 2).
   */
  dryRun?: boolean;
}

export type CommandResult<O> =
  | { ok: true; data: O; replayed: boolean; commandLogId: string | null }
  | { ok: false; code: CommandError['code']; message: string; details?: unknown };

const IDENT = /^[a-z_]+\.[a-z_]+$/;

/** Thrown after a dry run's handler succeeded, to roll the transaction back and carry the result out. */
class DryRunRollback extends Error {
  constructor(readonly data: unknown) {
    super('dry run');
  }
}

function first<T>(rows: T[]): T {
  const row = rows[0];
  if (row === undefined) throw new CommandError('failed', 'The database returned no row');
  return row;
}

export async function executeCommand<I, O>(
  pool: pg.Pool,
  command: CommandDefinition<I, O>,
  request: CommandRequest,
): Promise<CommandResult<O>> {
  const channel = request.channel ?? 'web';
  const payloadHash = createHash('sha256')
    .update(JSON.stringify(request.input ?? null))
    .digest('hex');

  try {
    return await withActor(pool, request.actor, request.companyId, async (client) => {
      const begun = await client.query<{ id: string }>(
        'select audit.begin_command($1, $2, $3, $4, $5, $6) as id',
        [
          request.companyId,
          command.name,
          channel,
          request.requestId ?? null,
          request.idempotencyKey,
          payloadHash,
        ],
      );
      const commandLogId = first(begun.rows).id;

      const claimed = await client.query<{ claim: { command_log_id: string; response: O } | null }>(
        'select audit.claim_idempotency($1, $2, $3, $4) as claim',
        [request.companyId, request.idempotencyKey, command.name, commandLogId],
      );
      const replay = first(claimed.rows).claim;
      if (replay) {
        await client.query('select audit.finish_command($1, $2, $3)', [commandLogId, 'done', 'replayed']);
        return {
          ok: true as const,
          data: replay.response,
          replayed: true,
          commandLogId: replay.command_log_id,
        };
      }

      const parsed = command.schema.safeParse(request.input);
      if (!parsed.success) {
        throw new CommandError(
          'validation',
          parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; '),
          parsed.error.issues,
        );
      }
      const permission =
        typeof command.permission === 'function' ? command.permission(parsed.data) : command.permission;
      const allowed = await client.query<{ ok: boolean }>('select core.has_permission($1, $2) as ok', [
        request.companyId,
        permission,
      ]);
      if (!first(allowed.rows).ok) throw new CommandError('forbidden', `Missing permission ${permission}`);

      const data = await command.handler(makeContext(client, request, commandLogId), parsed.data);
      if (request.dryRun) throw new DryRunRollback(data);
      await client.query('select audit.complete_idempotency($1, $2, $3)', [
        request.companyId,
        request.idempotencyKey,
        JSON.stringify(data ?? null),
      ]);
      await client.query('select audit.finish_command($1, $2, $3)', [commandLogId, 'done', null]);
      return { ok: true as const, data, replayed: false, commandLogId };
    });
  } catch (error) {
    if (error instanceof DryRunRollback)
      return { ok: true, data: error.data as O, replayed: false, commandLogId: null };
    // The transaction rolled back, including its own log entry. A new one records why the command did not run.
    const failure = toCommandError(error);
    await recordRejection(pool, command.name, request, channel, payloadHash, failure);
    return { ok: false, code: failure.code, message: failure.message, details: failure.details };
  }
}

function toCommandError(error: unknown): CommandError {
  if (error instanceof CommandError) return error;
  const e = error as { code?: string; message?: string };
  // 42501 is insufficient privilege: a row-level security policy refused the write.
  if (e.code === '42501') return new CommandError('forbidden', e.message ?? 'Not allowed');
  if (e.code === '23505' || e.code === '23514' || e.code === '23503')
    return new CommandError('validation', e.message ?? 'Rejected by the database');
  return new CommandError('failed', e.message ?? 'The command failed');
}

async function recordRejection(
  pool: pg.Pool,
  name: string,
  request: CommandRequest,
  channel: Channel,
  payloadHash: string,
  failure: CommandError,
): Promise<void> {
  try {
    await withActor(pool, request.actor, request.companyId, (client) =>
      client.query('select audit.record_rejection($1, $2, $3, $4, $5, $6, $7, $8)', [
        request.companyId,
        name,
        failure.code === 'failed' ? 'failed' : 'rejected',
        failure.message,
        channel,
        request.requestId ?? null,
        request.idempotencyKey,
        payloadHash,
      ]),
    );
  } catch {
    // The caller still gets the original failure; a missing log row is visible in the audit checks.
  }
}

function makeContext(client: pg.PoolClient, request: CommandRequest, commandLogId: string): CommandContext {
  return {
    client,
    actor: request.actor,
    companyId: request.companyId,
    commandLogId,
    async updateWithVersion(table, id, expectedVersion, set) {
      if (!IDENT.test(table)) throw new CommandError('failed', `Invalid table ${table}`);
      const columns = Object.keys(set);
      if (columns.length === 0) throw new CommandError('validation', 'Nothing to change');
      if (!columns.every((c) => /^[a-z_]+$/.test(c))) throw new CommandError('failed', 'Invalid column');
      const assignments = columns.map((c, i) => `${c} = $${i + 3}`).join(', ');
      const updated = await client.query(
        `update ${table} set ${assignments} where id = $1 and version = $2 returning *`,
        [id, expectedVersion, ...columns.map((c) => set[c])],
      );
      if (updated.rows[0]) return updated.rows[0] as Record<string, unknown>;
      const current = await client.query<{
        version: number;
        updated_by: string | null;
        updated_at: string | null;
      }>(`select version, updated_by, updated_at from ${table} where id = $1`, [id]);
      if (!current.rows[0])
        throw new CommandError('not_found', 'The record does not exist or is not visible');
      throw new VersionConflictError(expectedVersion, current.rows[0].updated_by, current.rows[0].updated_at);
    },
    async emit(event, payload = {}) {
      await client.query('select core.emit_event($1, $2, $3)', [
        request.companyId,
        event,
        JSON.stringify(payload),
      ]);
    },
  };
}

export { setActor };
