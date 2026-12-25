import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { z } from 'zod';
import { CATALOGUE, type Catalogue } from './catalogue';
import { credentialStage } from './modes';

// Connections and the owner's provider approval (integration-hub.md §4.2, §4.3, §5). Every connection starts in simulator mode and
// nothing here reaches an outside system. `go_live` and the provider approval are human-only commands (no `api` entry).

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);

const rows = async <T extends object>(ctx: CommandContext, sql: string, params: unknown[] = []) =>
  (await ctx.client.query(sql, params)).rows as T[];
const one = async <T extends object>(
  ctx: CommandContext,
  sql: string,
  params: unknown[] = [],
): Promise<T> => {
  const r = (await rows<T>(ctx, sql, params))[0];
  if (!r) throw new CommandError('not_found', 'The record does not exist or is not visible');
  return r;
};
const today = async (ctx: CommandContext) =>
  (await one<{ d: string }>(ctx, 'select core.business_date()::text as d')).d;

interface ConnectionRow {
  id: string;
  version: number;
  connector_key: string;
  mode: 'simulator' | 'sandbox' | 'live';
  status: string;
}
const connectionOf = (ctx: CommandContext, id: string) =>
  one<ConnectionRow>(
    ctx,
    'select id, version, connector_key, mode, status from integration.connection where company_id=$1 and id=$2 and active',
    [ctx.companyId, id],
  );

export function createHubCommands(catalogue: Catalogue = CATALOGUE) {
  const connector = (key: string) => {
    const c = catalogue.get(key);
    if (!c) throw new CommandError('validation', `The connector ${key} is not in the catalogue`);
    return c;
  };

  const createConnection = defineCommand({
    name: 'integration.connection.create',
    permission: 'integration.connection.create',
    schema: z.object({
      connectorKey: z.string(),
      name: z.string().trim().min(2).max(80),
      expectedIntervalMinutes: z.number().int().min(1).max(525600).optional(),
      settings: z.record(z.string(), z.unknown()).default({}),
    }),
    async handler(ctx, i) {
      const c = connector(i.connectorKey);
      if (c.describe.status === 'planned')
        throw new CommandError('validation', 'This connector is planned and cannot be connected yet');
      // Every new connection starts in simulator mode (§4.2 rule 1).
      const made = await one<{ id: string }>(
        ctx,
        `insert into integration.connection (company_id, connector_key, name, mode, status, expected_interval_minutes, settings)
         values ($1,$2,$3,'simulator','active',$4,$5::jsonb) returning id`,
        [
          ctx.companyId,
          i.connectorKey,
          i.name,
          i.expectedIntervalMinutes ?? null,
          JSON.stringify(i.settings),
        ],
      );
      await ctx.emit('integration.connection.created', { connectionId: made.id, connector: i.connectorKey });
      return { id: made.id, mode: 'simulator' as const };
    },
  });

  const recordProviderApproval = defineCommand({
    name: 'integration.provider_approval.record',
    permission: 'integration.provider_approval.create',
    schema: z.object({
      connectorKey: z.string(),
      approvedByName: z.string().trim().min(2),
      approvedOn: iso,
      decisionRef: z.string().trim().min(2),
      budgetLine: z.string().trim().min(2),
      expiresOn: iso.optional(),
      note: z.string().optional(),
    }),
    async handler(ctx, i) {
      const c = connector(i.connectorKey);
      if (!c.describe.needsApproval)
        throw new CommandError('validation', 'This connector needs no provider approval');
      const made = await one<{ id: string }>(
        ctx,
        `insert into integration.provider_approval (company_id, connector_key, approved_by_name, approved_on, decision_ref, budget_line, expires_on, note)
         values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
        [
          ctx.companyId,
          i.connectorKey,
          i.approvedByName,
          i.approvedOn,
          i.decisionRef,
          i.budgetLine,
          i.expiresOn ?? null,
          i.note ?? null,
        ],
      );
      await ctx.emit('integration.provider_approval.recorded', { connector: i.connectorKey });
      return { id: made.id };
    },
  });

  const addCredential = defineCommand({
    name: 'integration.credential.add',
    permission: 'integration.connection.edit',
    schema: z.object({
      connectionId: uuid,
      kind: z.enum([
        'key',
        'token_pair',
        'username_password',
        'client_certificate',
        'signing_key',
        'file_transfer_key',
      ]),
      /** The name of the secret in the secrets store, never its value. */
      secretRef: z
        .string()
        .regex(
          /^[a-z0-9][a-z0-9_.:/-]{2,79}$/,
          'a secret reference is a short lower-case name, not the secret itself',
        ),
      expiresOn: iso.optional(),
      slot: z.union([z.literal(1), z.literal(2)]).default(1),
    }),
    async handler(ctx, i) {
      await connectionOf(ctx, i.connectionId);
      const made = await one<{ id: string }>(
        ctx,
        `insert into integration.credential (company_id, connection_id, kind, secret_ref, expires_on, slot, authorised_by)
         values ($1,$2,$3,$4,$5,$6,$7) returning id`,
        [ctx.companyId, i.connectionId, i.kind, i.secretRef, i.expiresOn ?? null, i.slot, ctx.actor.userId],
      );
      return { id: made.id, stage: credentialStage(i.expiresOn ?? null, await today(ctx)) };
    },
  });

  const runConnection = defineCommand({
    name: 'integration.connection.run',
    permission: 'integration.connection.edit',
    schema: z.object({ connectionId: uuid, kind: z.enum(['test', 'pull']).default('test') }),
    async handler(ctx, i) {
      const conn = await connectionOf(ctx, i.connectionId);
      const c = connector(conn.connector_key);
      if (conn.mode !== 'simulator')
        throw new CommandError(
          'validation',
          'Only simulator runs are available in this version; no outside call is made',
        );
      if (
        (
          await rows(
            ctx,
            "select 1 from integration.connection_run where company_id=$1 and connection_id=$2 and status='running'",
            [ctx.companyId, conn.id],
          )
        ).length
      ) {
        await rows(
          ctx,
          `insert into integration.connection_run (company_id, connection_id, kind, mode, status, finished_at) values ($1,$2,$3,'simulator','skipped',now())`,
          [ctx.companyId, conn.id, i.kind],
        );
        return { skipped: true as const };
      }
      const started = Date.now();
      let counts: Record<string, number> = {};
      let ok = true;
      let message = '';
      if (i.kind === 'pull') {
        const state = await rows<{ cursor: string | null }>(
          ctx,
          "select settings->>'sim_cursor' as cursor from integration.connection where id=$1",
          [conn.id],
        );
        const pulled = c.simulate.pull?.(state[0]?.cursor ?? null);
        if (!pulled) throw new CommandError('validation', 'This connector does not pull');
        counts = { records: pulled.records.length };
        await rows(
          ctx,
          `update integration.connection set settings = jsonb_set(settings, '{sim_cursor}', to_jsonb($2::text)) where company_id=$1 and id=$3`,
          [ctx.companyId, pulled.cursor ?? '', conn.id],
        );
      } else {
        const t = c.simulate.test();
        ok = t.ok;
        message = t.messageEn;
      }
      const run = await one<{ id: string }>(
        ctx,
        `insert into integration.connection_run (company_id, connection_id, kind, mode, status, counts, duration_ms, error_message, finished_at)
         values ($1,$2,$3,'simulator',$4,$5::jsonb,$6,$7,now()) returning id`,
        [
          ctx.companyId,
          conn.id,
          i.kind,
          ok ? 'ok' : 'failed',
          JSON.stringify(counts),
          Date.now() - started,
          ok ? null : message,
        ],
      );
      await rows(
        ctx,
        `update integration.connection set ${ok ? 'last_success_at' : 'last_failure_at'} = now() where company_id=$1 and id=$2`,
        [ctx.companyId, conn.id],
      );
      return { runId: run.id, ok, counts };
    },
  });

  const goLive = defineCommand({
    name: 'integration.connection.go_live',
    permission: 'integration.connection.go_live',
    schema: z.object({ connectionId: uuid, secondApproverUserId: uuid.optional() }),
    async handler(ctx, i) {
      const conn = await connectionOf(ctx, i.connectionId);
      const c = connector(conn.connector_key);
      if (conn.mode === 'live') return { mode: 'live' as const, changed: false };
      if (c.describe.status === 'planned' || c.describe.status === 'simulator')
        throw new CommandError('validation', 'This connector has no live version yet');
      if (c.describe.needsApproval) {
        // The owner's approval is data: with a date, a decision reference and a budget line, still in force today.
        const ok = await rows(
          ctx,
          `select 1 from integration.provider_approval where company_id=$1 and connector_key=$2 and active
             and approved_on <= core.business_date() and (expires_on is null or expires_on > core.business_date())`,
          [ctx.companyId, conn.connector_key],
        );
        if (!ok.length)
          throw new CommandError(
            'validation',
            'The owner has not recorded an approval for this provider; it cannot go live',
          );
      }
      if (c.describe.credentialKind) {
        const cred = await rows(
          ctx,
          'select 1 from integration.credential where company_id=$1 and connection_id=$2 and active and (expires_on is null or expires_on >= core.business_date())',
          [ctx.companyId, conn.id],
        );
        if (!cred.length)
          throw new CommandError(
            'validation',
            'A credential that has not expired is needed before going live',
          );
      }
      if (c.describe.movesMoneyOrAuthority) {
        const second = i.secondApproverUserId;
        if (!second || second === ctx.actor.userId)
          throw new CommandError(
            'validation',
            'A second administrator, different from you, must approve a connection that moves money or sends to an authority',
          );
        const may = await rows(
          ctx,
          `select 1 from core.membership m
             join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
             join core.role_permission rp on rp.company_id = m.company_id and rp.role_id = mr.role_id and rp.active
            where m.company_id=$1 and m.user_id=$2 and m.active and m.status='active' and rp.permission_key='integration.connection.approve_live'`,
          [ctx.companyId, second],
        );
        if (!may.length)
          throw new CommandError(
            'validation',
            'The second approver does not hold the right to approve going live',
          );
      }
      await ctx.updateWithVersion('integration.connection', conn.id, conn.version, {
        mode: 'live',
        went_live_by: ctx.actor.userId,
        second_approver_id: i.secondApproverUserId ?? null,
      });
      await ctx.emit('integration.connection.live', { connectionId: conn.id });
      return { mode: 'live' as const, changed: true };
    },
  });

  return { createConnection, recordProviderApproval, addCredential, runConnection, goLive };
}

export const hubCommands = createHubCommands();
