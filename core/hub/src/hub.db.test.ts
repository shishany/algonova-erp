import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { SAMPLE_ECHO, buildCatalogue } from './catalogue';
import { createHubCommands } from './commands';
import { defineConnector } from './contract';
import { listConnectionHealth } from './health';

// Acceptance checks of integration-hub.md §10 for the first slice (1, 2, 3, 4, 6, 16). Run after `pnpm db:reset`.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

const stub = (key: string, patch: Record<string, unknown>) =>
  defineConnector({
    ...SAMPLE_ECHO,
    describe: { ...SAMPLE_ECHO.describe, key, status: 'beta', credentialKind: 'key', ...patch },
  });
const catalogue = buildCatalogue([
  SAMPLE_ECHO,
  stub('test.free', { needsApproval: false }),
  stub('test.paid', { needsApproval: true }),
  stub('test.money', { needsApproval: true, movesMoneyOrAuthority: true }),
]);
const hub = createHubCommands(catalogue);

let admin: TestUser;
let second: TestUser;
let staff: TestUser;
let jordan: TestUser;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, input: unknown, user: TestUser = admin): Promise<T> {
  const r = await exec(cmd, user, input);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const refused = async (cmd: unknown, input: unknown, user: TestUser = admin) => {
  const r = await exec(cmd, user, input);
  expect(r.ok, `${(cmd as { name: string }).name} should be refused`).toBe(false);
  return r.ok ? '' : r.message;
};
const name = () => `conn-${randomUUID().slice(0, 8)}`;
const connect = (connectorKey: string) =>
  ok<{ id: string; mode: string }>(hub.createConnection, { connectorKey, name: name() });
const credential = (connectionId: string, expiresOn?: string) =>
  ok(hub.addCredential, {
    connectionId,
    kind: 'key',
    secretRef: `secrets/${randomUUID().slice(0, 8)}`,
    expiresOn,
  });

beforeAll(async () => {
  // Earlier runs leave approvals for the stand-in connectors; start each run without them.
  await q(
    "update integration.provider_approval set active = false where company_id = $1 and connector_key like 'test.%'",
    [COMPANY.sa],
  );
  admin = await createUser({
    label: 'hub-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  second = await createUser({
    label: 'hub-second',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  staff = await createUser({
    label: 'hub-staff',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  jordan = await createUser({
    label: 'hub-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

describe('connections start in the simulator', () => {
  it('a new connection is a simulator, runs without an outside call and keeps a run log', async () => {
    const real = globalThis.fetch;
    globalThis.fetch = (() => {
      throw new Error('no outside call in simulator mode');
    }) as typeof fetch;
    try {
      const c = await connect('sample.echo');
      expect(c.mode).toBe('simulator');
      const t = await ok<{ ok: boolean }>(hub.runConnection, { connectionId: c.id, kind: 'test' });
      expect(t.ok).toBe(true);
      const p1 = await ok<{ counts: { records: number } }>(hub.runConnection, {
        connectionId: c.id,
        kind: 'pull',
      });
      expect(p1.counts.records).toBe(1);
      const log = await q<{ kind: string; mode: string; status: string }>(
        'select kind, mode, status from integration.connection_run where connection_id=$1 order by started_at',
        [c.id],
      );
      expect(log.map((l) => `${l.kind}:${l.mode}:${l.status}`)).toEqual([
        'test:simulator:ok',
        'pull:simulator:ok',
      ]);
    } finally {
      globalThis.fetch = real;
    }
  });

  it('a second run while one is running is skipped and logged', async () => {
    const c = await connect('sample.echo');
    await q(
      "insert into integration.connection_run (company_id, connection_id, kind, mode, status) values ($1,$2,'pull','simulator','running')",
      [COMPANY.sa, c.id],
    );
    const r = await ok<{ skipped?: boolean }>(hub.runConnection, { connectionId: c.id, kind: 'pull' });
    expect(r.skipped).toBe(true);
    const skipped = await q('select 1 from integration.connection_run where connection_id=$1 and status=$2', [
      c.id,
      'skipped',
    ]);
    expect(skipped).toHaveLength(1);
  });

  it('refuses a connector that is not in the catalogue and a person without the right', async () => {
    expect(await refused(hub.createConnection, { connectorKey: 'no.such', name: name() })).toMatch(
      /catalogue/,
    );
    expect(await refused(hub.createConnection, { connectorKey: 'sample.echo', name: name() }, staff)).toMatch(
      /permission/i,
    );
  });
});

describe('going live', () => {
  it('a connector that needs approval cannot go live without the owner approval; with one it can', async () => {
    const c = await connect('test.paid');
    await credential(c.id, '2099-01-01');
    expect(await refused(hub.goLive, { connectionId: c.id })).toMatch(/approval/);
    expect(
      await refused(hub.recordProviderApproval, {
        connectorKey: 'test.free',
        approvedByName: 'Owner',
        approvedOn: '2026-12-25',
        decisionRef: 'D-1',
        budgetLine: 'IT',
      }),
    ).toMatch(/needs no/);
    await ok(hub.recordProviderApproval, {
      connectorKey: 'test.paid',
      approvedByName: 'Moneer Shishani',
      approvedOn: '2026-12-25',
      decisionRef: 'ADR-9',
      budgetLine: 'IT-2027',
    });
    expect(await ok<{ mode: string }>(hub.goLive, { connectionId: c.id })).toMatchObject({
      mode: 'live',
      changed: true,
    });
    expect(await refused(hub.runConnection, { connectionId: c.id, kind: 'test' })).toMatch(/simulator/);
  });

  it('an expired approval does not count, and a credential is needed first', async () => {
    const c = await connect('test.paid');
    await q(
      "update integration.provider_approval set expires_on = '2026-12-26', approved_on = '2026-12-01' where company_id=$1 and connector_key='test.paid'",
      [COMPANY.sa],
    );
    await q(
      "update integration.provider_approval set expires_on = '2026-12-02' where company_id=$1 and connector_key='test.paid'",
      [COMPANY.sa],
    );
    expect(await refused(hub.goLive, { connectionId: c.id })).toMatch(/approval/);
    await q(
      "update integration.provider_approval set expires_on = null where company_id=$1 and connector_key='test.paid'",
      [COMPANY.sa],
    );
    expect(await refused(hub.goLive, { connectionId: c.id })).toMatch(/credential/);
  });

  it('a connector that moves money needs a different second administrator who holds the right', async () => {
    const c = await connect('test.money');
    await ok(hub.recordProviderApproval, {
      connectorKey: 'test.money',
      approvedByName: 'Moneer Shishani',
      approvedOn: '2026-12-25',
      decisionRef: 'ADR-9',
      budgetLine: 'IT-2027',
    });
    await credential(c.id);
    expect(await refused(hub.goLive, { connectionId: c.id })).toMatch(/second administrator/);
    expect(await refused(hub.goLive, { connectionId: c.id, secondApproverUserId: admin.id })).toMatch(
      /second administrator/,
    );
    expect(await refused(hub.goLive, { connectionId: c.id, secondApproverUserId: staff.id })).toMatch(
      /right to approve/,
    );
    expect(
      await ok<{ mode: string }>(hub.goLive, { connectionId: c.id, secondApproverUserId: second.id }),
    ).toMatchObject({ mode: 'live' });
  });

  it('the simulator-only sample connector has no live version; staff cannot set anything live', async () => {
    const c = await connect('sample.echo');
    expect(await refused(hub.goLive, { connectionId: c.id })).toMatch(/no live version/);
    expect(await refused(hub.goLive, { connectionId: c.id }, staff)).toMatch(/permission/i);
  });
});

describe('credentials and health', () => {
  it('stores only a reference, refuses what looks like a secret, and shows the expiry stage', async () => {
    const c = await connect('test.free');
    expect(
      await refused(hub.addCredential, {
        connectionId: c.id,
        kind: 'key',
        secretRef: 'sk_live_AbC123 with spaces',
      }),
    ).toMatch(/reference/);
    const soon = (await q<{ d: string }>('select (core.business_date() + 10)::text as d'))[0]!.d;
    const added = await ok<{ stage: string }>(hub.addCredential, {
      connectionId: c.id,
      kind: 'key',
      secretRef: 'vault/bank-key-1',
      expiresOn: soon,
    });
    expect(added.stage).toBe('due_14');
    const health = (await listConnectionHealth(pool(), actorFor(admin), COMPANY.sa)).find(
      (h) => h.id === c.id,
    );
    expect(health).toMatchObject({ status: 'expiring', expiring: true, testData: true, nextExpiry: soon });
    const cols = await q<{ column_name: string }>(
      "select column_name from information_schema.columns where table_schema='integration' and table_name='credential'",
    );
    expect(cols.map((x) => x.column_name)).not.toContain('secret');
  });
});

describe('isolation', () => {
  it("company B cannot read company A's connections, credentials, approvals or runs", async () => {
    for (const t of ['connection', 'credential', 'provider_approval', 'connection_run']) {
      expect(
        Number(
          (
            await q<{ n: string }>(`select count(*) as n from integration.${t} where company_id=$1`, [
              COMPANY.sa,
            ])
          )[0]!.n,
        ),
        t,
      ).toBeGreaterThan(0);
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) => (await c.query(`select id from integration.${t}`)).rows.length,
      );
      expect(seen, t).toBe(0);
    }
  });
});
