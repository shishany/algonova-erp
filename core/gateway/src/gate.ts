import { executeCommand, type CommandResult } from '@algonova/kernel';
import { createHash, randomUUID } from 'node:crypto';
import type pg from 'pg';
import { matchesAny, type Registry } from './exposure';
import { keyMatches, parseApiKey } from './keys';
import type { FailureLock, RateLimiter } from './limits';

// The gate (api-and-webhooks.md §4.1 to §4.7, ADR-0014 decision 5a): authentication, exposure, human-only, scope, rate limit
// by cost, idempotency, the error mapping and the access log. It is framework-free so it is tested without a server; the
// Fastify app in `apps/api` only passes requests in and writes the answer out.

export interface GateRequest {
  method: string;
  path: string;
  headers: Record<string, string | string[] | undefined>;
  body: unknown;
  ip: string;
}

export interface GateResponse {
  status: number;
  headers: Record<string, string>;
  body: unknown;
}

export interface GateDeps {
  /** A connection that may call the service-role functions (the same DATABASE_URL as the commands). */
  pool: pg.Pool;
  registry: Registry;
  pepper: string;
  limiter: RateLimiter;
  lock: FailureLock;
  now?: () => number;
  /** Per company ceiling over all of its keys, calls per minute (dated configuration later; §4.3 rule 1). */
  companyCeilingPerMinute?: number;
  /** Pre-authentication ceiling per address, calls per minute. */
  addressCeilingPerMinute?: number;
}

interface KeyRow {
  key_id: string;
  client_id: string;
  company_id: string;
  key_hash: string;
  expires_at: Date | null;
  revoked_at: Date | null;
  client_active: boolean;
  client_state: string;
  environment: 'live' | 'test';
  scope: string[];
  run_as_user_id: string;
  rate_per_minute: number;
  daily_quota: number;
  company_training: boolean;
  company_status: string;
}

const MESSAGES = {
  unauthenticated: { en: 'The key is missing or not valid', ar: 'المفتاح مفقود أو غير صالح' },
  not_found: { en: 'There is nothing at this address', ar: 'لا يوجد شيء في هذا العنوان' },
  rate_limited: { en: 'Too many calls; try again later', ar: 'عدد الطلبات كبير؛ حاول لاحقا' },
  origin: { en: 'A key cannot be used from a browser', ar: 'لا يمكن استخدام المفتاح من المتصفح' },
  idem_missing: {
    en: 'The Idempotency-Key header is required (16 to 64 characters)',
    ar: 'ترويسة Idempotency-Key مطلوبة (من 16 إلى 64 حرفا)',
  },
  idem_conflict: {
    en: 'This Idempotency-Key was already used with different data',
    ar: 'تم استخدام مفتاح عدم التكرار هذا مع بيانات مختلفة',
  },
  unavailable: { en: 'The service could not complete the call', ar: 'تعذر على الخدمة إكمال الطلب' },
} as const;

const header = (h: GateRequest['headers'], name: string): string | undefined => {
  const v = h[name] ?? h[name.toLowerCase()];
  return Array.isArray(v) ? v[0] : v;
};

const CODE_STATUS: Record<string, { status: number; code: string; retryable: boolean }> = {
  validation: { status: 422, code: 'validation.failed', retryable: false },
  forbidden: { status: 403, code: 'permission.denied', retryable: false },
  not_found: { status: 404, code: 'not_found', retryable: false },
  conflict: { status: 409, code: 'conflict.version', retryable: false },
  failed: { status: 503, code: 'unavailable', retryable: true },
};

export function createGate(deps: GateDeps) {
  const now = deps.now ?? Date.now;
  const company = deps.companyCeilingPerMinute ?? 600;
  const perAddress = deps.addressCeilingPerMinute ?? 120;

  const problem = (
    requestId: string,
    status: number,
    code: string,
    message: { en: string; ar: string },
    extra: Record<string, unknown> = {},
    headers: Record<string, string> = {},
  ): GateResponse => ({
    status,
    headers: { 'x-request-id': requestId, ...headers },
    body: {
      error: {
        code,
        status,
        message,
        request_id: requestId,
        retryable: status >= 500 || status === 429,
        ...extra,
      },
    },
  });
  // One answer for a command that does not exist, is internal, is human-only or is outside the scope (§4.2 rule 4).
  const notFound = (id: string) => problem(id, 404, 'not_found', MESSAGES.not_found);

  async function log(
    id: string,
    req: GateRequest,
    start: number,
    res: GateResponse,
    ctx: { companyId?: string; clientId?: string; prefix?: string; command?: string },
    result: string,
  ) {
    try {
      await deps.pool.query(
        `insert into integration.api_access_log (company_id, client_id, key_prefix, ip, method, path, command, status, result, duration_ms, request_id)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)`,
        [
          ctx.companyId ?? null,
          ctx.clientId ?? null,
          ctx.prefix ?? null,
          req.ip,
          req.method,
          req.path.slice(0, 200),
          ctx.command ?? null,
          res.status,
          result,
          Math.max(0, now() - start),
          id,
        ],
      );
    } catch {
      // A missing log row is visible in the audit checks; the caller still gets the answer.
    }
  }

  return async function handle(req: GateRequest): Promise<GateResponse> {
    const start = now();
    const id = randomUUID();
    const ctx: { companyId?: string; clientId?: string; prefix?: string; command?: string } = {};
    const done = async (res: GateResponse, result: string) => {
      await log(id, req, start, res, ctx, result);
      return res;
    };

    // 1. Pre-authentication: the address limit and the lock, before any database work.
    if (deps.lock.locked(`ip:${req.ip}`, start))
      return done(
        problem(id, 429, 'rate_limited', MESSAGES.rate_limited, {}, { 'retry-after': '900' }),
        'locked',
      );
    const addr = deps.limiter.take(`ip:${req.ip}`, 1, perAddress, start);
    if (!addr.ok)
      return done(
        problem(
          id,
          429,
          'rate_limited',
          MESSAGES.rate_limited,
          {},
          { 'retry-after': String(addr.retryAfterSeconds) },
        ),
        'rate_limited',
      );

    // 2. A key is for servers: a browser origin is refused and no cross-origin header is ever sent (§4.1 rule 5).
    if (header(req.headers, 'origin'))
      return done(problem(id, 403, 'origin_not_allowed', MESSAGES.origin), 'origin');

    // 3. Authentication. Every failure looks the same.
    const auth = header(req.headers, 'authorization') ?? '';
    const parsed = /^Bearer (\S+)$/.exec(auth) ? parseKey(auth.slice(7)) : null;
    const fail = (reason: string) => {
      deps.lock.fail(`ip:${req.ip}`, start);
      if (parsed) deps.lock.fail(`prefix:${parsed.prefix}`, start);
      return done(problem(id, 401, 'unauthenticated', MESSAGES.unauthenticated), reason);
    };
    if (!parsed) return fail('bad_key');
    ctx.prefix = parsed.prefix;
    if (deps.lock.locked(`prefix:${parsed.prefix}`, start))
      return done(problem(id, 401, 'unauthenticated', MESSAGES.unauthenticated), 'locked');
    const found = await deps.pool.query<KeyRow>('select * from integration.api_key_lookup($1)', [
      parsed.prefix,
    ]);
    const row = found.rows[0];
    if (!row || !keyMatches(parsed.key, deps.pepper, row.key_hash)) return fail('bad_key');
    if (
      row.revoked_at ||
      (row.expires_at && row.expires_at.getTime() <= start) ||
      !row.client_active ||
      row.client_state !== 'active' ||
      row.company_status !== 'active' ||
      // A test key reaches only training companies and a live key never reaches one (§4.15).
      (row.environment === 'test') !== row.company_training ||
      row.environment !== parsed.environment
    )
      return fail('not_usable');
    ctx.companyId = row.company_id;
    ctx.clientId = row.client_id;
    deps.lock.clear(`prefix:${parsed.prefix}`);
    void deps.pool
      .query('select integration.api_key_touch($1, $2)', [row.key_id, req.ip])
      .catch(() => undefined);

    // 4. Exposure, human-only and scope: one answer for all three.
    const m = /^\/v1\/([a-z_]+)\/([a-z_]+)\/([a-z_]+)$/.exec(req.path);
    if (req.method !== 'POST' || !m) return done(notFound(id), 'not_found');
    const name = `${m[1]}.${m[2]}.${m[3]}`;
    ctx.command = name;
    const target = deps.registry.exposed.get(name);
    if (!target || !matchesAny(row.scope, name)) return done(notFound(id), 'not_found');

    // 5. Rate by cost: the key, then the company's ceiling.
    const byKey = deps.limiter.take(`key:${row.key_id}`, target.cost, row.rate_per_minute, start);
    const byCompany = byKey.ok
      ? deps.limiter.take(`co:${row.company_id}`, target.cost, company, start)
      : byKey;
    if (!byKey.ok || !byCompany.ok)
      return done(
        problem(
          id,
          429,
          'rate_limited',
          MESSAGES.rate_limited,
          {},
          { 'retry-after': String(byCompany.retryAfterSeconds) },
        ),
        'rate_limited',
      );

    // 6. Idempotency: a key is needed, and the same key with other data is a conflict (§4.5).
    const idem = header(req.headers, 'idempotency-key');
    if (!idem || idem.length < 16 || idem.length > 64)
      return done(
        problem(id, 422, 'validation.failed', MESSAGES.idem_missing, {
          fields: [{ path: 'Idempotency-Key' }],
        }),
        'validation',
      );
    const input = req.body ?? {};
    const payloadHash = createHash('sha256')
      .update(JSON.stringify(input ?? null))
      .digest('hex');
    const earlier = await deps.pool.query<{ payload_hash: string; request_id: string | null }>(
      `select payload_hash, request_id from audit.command_log
        where company_id = $1 and user_id = $2 and idempotency_key = $3 and result = 'done' limit 1`,
      [row.company_id, row.run_as_user_id, idem],
    );
    if (earlier.rows[0] && earlier.rows[0].payload_hash !== payloadHash)
      return done(
        problem(id, 409, 'conflict.idempotency', MESSAGES.idem_conflict, {
          original_request_id: earlier.rows[0].request_id,
        }),
        'conflict',
      );

    // 7. The command itself: the same validation, permission, audit and events as the screen (channel `api`).
    let result: CommandResult<unknown>;
    try {
      result = await executeCommand(deps.pool, target.command, {
        actor: {
          userId: row.run_as_user_id,
          claims: { aal: 'aal2', aud: 'authenticated', amr: [{ method: 'api_key' }] },
        },
        companyId: row.company_id,
        input,
        idempotencyKey: idem,
        channel: 'api',
        requestId: id,
      });
    } catch {
      return done(problem(id, 503, 'unavailable', MESSAGES.unavailable), 'failed');
    }
    const limitHeaders = { 'x-ratelimit-remaining': String(Math.min(byKey.remaining, byCompany.remaining)) };
    if (result.ok)
      return done(
        {
          status: 200,
          headers: { 'x-request-id': id, ...limitHeaders },
          body: { data: result.data, request_id: id, replayed: result.replayed },
        },
        'ok',
      );
    if (/idempotency key was already used/i.test(result.message))
      return done(problem(id, 409, 'conflict.idempotency', MESSAGES.idem_conflict), 'conflict');
    const mapped = CODE_STATUS[result.code] ?? { status: 503, code: 'unavailable', retryable: true };
    const msg = { en: result.message, ar: result.message };
    return done(
      problem(
        id,
        mapped.status,
        mapped.code,
        msg,
        result.code === 'validation' ? { details: result.details } : {},
        limitHeaders,
      ),
      result.code,
    );
  };
}

function parseKey(raw: string) {
  const p = parseApiKey(raw);
  return p ? { ...p, key: raw } : null;
}
