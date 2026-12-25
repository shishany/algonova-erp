import { CommandError, defineCommand } from '@algonova/kernel';
import { z } from 'zod';

// Clients and keys (api-and-webhooks.md §4.1, §8). Creating, rotating and revoking are human-only commands: none carries
// an `api` entry, and `integration.api_*` is on the human-only list as well. The key itself is made by the caller
// (`generateApiKey`) and only its prefix and hash reach a command, so the secret never lands in the command log or the
// idempotency store.

const uuid = z.string().uuid();
const firstId = (r: { id: string }[]): string => {
  const id = r[0]?.id;
  if (!id) throw new CommandError('failed', 'The database returned no row');
  return id;
};
const SCOPE = /^[a-z_]+(\.[a-z_*]+){0,2}$/;

const rows = async <T extends object>(
  ctx: { client: { query: (sql: string, p?: unknown[]) => Promise<{ rows: unknown[] }> } },
  sql: string,
  params: unknown[] = [],
) => (await ctx.client.query(sql, params)).rows as T[];

export const createApiClient = defineCommand({
  name: 'integration.api_client.create',
  permission: 'integration.api_client.create',
  schema: z.object({
    name: z.string().trim().min(2).max(80),
    kind: z.enum(['integration', 'bulk', 'partner', 'group_read']).default('integration'),
    environment: z.enum(['live', 'test']).default('live'),
    /** The user whose roles the client acts with. Give it a dedicated service user with the fewest roles that do the job. */
    runAsUserId: uuid,
    /** Names or patterns the client may call, e.g. `masterdata.party.*`. Empty means no calls. */
    scope: z
      .array(z.string().regex(SCOPE, 'a scope entry is a name or a pattern such as masterdata.party.*'))
      .max(200)
      .default([]),
    ratePerMinute: z.number().int().min(1).max(100000).default(60),
    dailyQuota: z.number().int().min(1).max(10000000).default(10000),
  }),
  async handler(ctx, i) {
    const member = await rows<{ ok: boolean }>(
      ctx,
      `select exists (select 1 from core.membership where company_id = $1 and user_id = $2 and active and status = 'active') as ok`,
      [ctx.companyId, i.runAsUserId],
    );
    if (!member[0]?.ok)
      throw new CommandError(
        'validation',
        'The user the client acts as must be an active member of this company',
      );
    const co = await rows<{ is_training: boolean }>(
      ctx,
      'select is_training from core.company where id = $1',
      [ctx.companyId],
    );
    if ((i.environment === 'test') !== Boolean(co[0]?.is_training))
      throw new CommandError(
        'validation',
        i.environment === 'test'
          ? 'A test client belongs only to a training company'
          : 'A training company can only have test clients',
      );
    const made = await rows<{ id: string }>(
      ctx,
      `insert into integration.api_client (company_id, name, kind, environment, run_as_user_id, scope, rate_per_minute, daily_quota)
       values ($1,$2,$3,$4,$5,$6::jsonb,$7,$8) returning id`,
      [
        ctx.companyId,
        i.name,
        i.kind,
        i.environment,
        i.runAsUserId,
        JSON.stringify(i.scope),
        i.ratePerMinute,
        i.dailyQuota,
      ],
    );
    await ctx.emit('integration.api_client.created', { clientId: firstId(made) });
    return { id: firstId(made) };
  },
});

export const issueApiKey = defineCommand({
  name: 'integration.api_key.issue',
  permission: 'integration.api_client.create',
  schema: z.object({
    clientId: uuid,
    prefix: z.string().regex(/^algn_(live|test)_[a-z0-9]{8}$/),
    keyHash: z.string().regex(/^[0-9a-f]{64}$/),
    expiresAt: z.string().datetime().optional(),
  }),
  async handler(ctx, i) {
    const client = await rows<{ environment: string }>(
      ctx,
      'select environment from integration.api_client where company_id = $1 and id = $2 and active',
      [ctx.companyId, i.clientId],
    );
    if (!client[0]) throw new CommandError('not_found', 'The client does not exist or is not visible');
    if (!i.prefix.startsWith(`algn_${client[0].environment}_`))
      throw new CommandError('validation', 'The key kind does not match the client environment');
    const made = await rows<{ id: string }>(
      ctx,
      'insert into integration.api_key (company_id, client_id, prefix, key_hash, expires_at) values ($1,$2,$3,$4,$5) returning id',
      [ctx.companyId, i.clientId, i.prefix, i.keyHash, i.expiresAt ?? null],
    );
    await ctx.emit('integration.api_key.created', { keyId: firstId(made), prefix: i.prefix });
    return { id: firstId(made), prefix: i.prefix };
  },
});

export const revokeApiKey = defineCommand({
  name: 'integration.api_key.revoke',
  permission: 'integration.api_client.edit',
  schema: z.object({ keyId: uuid }),
  async handler(ctx, i) {
    const cur = await rows<{ version: number; revoked_at: string | null; prefix: string }>(
      ctx,
      'select version, revoked_at, prefix from integration.api_key where company_id = $1 and id = $2',
      [ctx.companyId, i.keyId],
    );
    if (!cur[0]) throw new CommandError('not_found', 'The key does not exist or is not visible');
    if (!cur[0].revoked_at)
      await ctx.updateWithVersion('integration.api_key', i.keyId, cur[0].version, {
        revoked_at: new Date().toISOString(),
      });
    await ctx.emit('integration.api_key.revoked', { keyId: i.keyId, prefix: cur[0].prefix });
    return { revoked: true };
  },
});

/** A new key for the same client; the old one stops after the overlap so the receiver can switch over. */
export const rotateApiKey = defineCommand({
  name: 'integration.api_key.rotate',
  permission: 'integration.api_client.edit',
  schema: z.object({
    keyId: uuid,
    prefix: z.string().regex(/^algn_(live|test)_[a-z0-9]{8}$/),
    keyHash: z.string().regex(/^[0-9a-f]{64}$/),
    overlapHours: z.number().int().min(0).max(168).default(24),
  }),
  async handler(ctx, i) {
    const cur = await rows<{ version: number; client_id: string; prefix: string }>(
      ctx,
      'select version, client_id, prefix from integration.api_key where company_id = $1 and id = $2 and revoked_at is null',
      [ctx.companyId, i.keyId],
    );
    if (!cur[0]) throw new CommandError('not_found', 'The key does not exist, is revoked or is not visible');
    if (cur[0].prefix.slice(0, 9) !== i.prefix.slice(0, 9))
      throw new CommandError('validation', 'The new key must be of the same kind');
    const made = await rows<{ id: string }>(
      ctx,
      'insert into integration.api_key (company_id, client_id, prefix, key_hash) values ($1,$2,$3,$4) returning id',
      [ctx.companyId, cur[0].client_id, i.prefix, i.keyHash],
    );
    const until = new Date(Date.now() + i.overlapHours * 3_600_000).toISOString();
    await ctx.updateWithVersion('integration.api_key', i.keyId, cur[0].version, { expires_at: until });
    await ctx.emit('integration.api_key.rotated', { oldKeyId: i.keyId, newKeyId: firstId(made) });
    return { id: firstId(made), oldKeyEndsAt: until };
  },
});
