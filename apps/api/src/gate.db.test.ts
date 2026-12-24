import { generateApiKey, createApiClient, issueApiKey, revokeApiKey, rotateApiKey } from '@algonova/gateway';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { registry } from './registry';
import { buildServer } from './server';

// Acceptance checks of api-and-webhooks.md §10 for the gate (checks 1–5, 7, 8, 15, 16 and the training company, §4.15).
// Run after `pnpm db:reset`. Keys are made here and shown only to the test; the database holds prefix and hash.
const PEPPER = 'test-pepper-'.padEnd(48, 'x');
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;

let app: FastifyInstance;
let admin: TestUser;
let service: TestUser;
let jordan: TestUser;
let jordanService: TestUser;

type Cmd = Parameters<typeof executeCommand>[1];
const exec = (cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa) =>
  executeCommand(pool(), cmd as Cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}

async function newClient(opts: {
  user: TestUser;
  as: TestUser;
  company?: string;
  scope?: string[];
  environment?: 'live' | 'test';
  rate?: number;
}) {
  const company = opts.company ?? COMPANY.sa;
  const environment = opts.environment ?? 'live';
  const c = await ok<{ id: string }>(
    createApiClient,
    opts.user,
    {
      name: `c-${randomUUID().slice(0, 8)}`,
      environment,
      runAsUserId: opts.as.id,
      scope: opts.scope ?? ['masterdata.party.*'],
      ratePerMinute: opts.rate ?? 600,
    },
    company,
  );
  const k = generateApiKey(environment, PEPPER);
  const issued = await ok<{ id: string }>(
    issueApiKey,
    opts.user,
    { clientId: c.id, prefix: k.prefix, keyHash: k.keyHash },
    company,
  );
  return { clientId: c.id, keyId: issued.id, key: k.key, prefix: k.prefix };
}

const call = (
  key: string,
  path: string,
  body: unknown,
  extra: Record<string, string> = {},
  method = 'POST',
) =>
  app.inject({
    method: method as 'POST',
    url: path,
    payload: body as object,
    headers: { authorization: `Bearer ${key}`, 'idempotency-key': randomUUID(), ...extra },
  });

const word = () =>
  Array.from({ length: 12 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join('');
const partyBody = (n: string) => ({
  kind: 'organisation',
  nameEn: `${word()} ${n} ${word()}`,
  nameAr: `شركة ${n}`,
  country: 'SA',
  roles: ['customer'],
});

beforeAll(async () => {
  app = buildServer({ pool: pool(), registry, pepper: PEPPER });
  admin = await createUser({
    label: 'gate-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  service = await createUser({
    label: 'gate-svc',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  jordan = await createUser({
    label: 'gate-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  jordanService = await createUser({
    label: 'gate-jo-svc',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  await q('update core.company set is_training = false where id = any($1)', [[COMPANY.sa, COMPANY.jo]]);
});
afterAll(async () => {
  await q('update core.company set is_training = false where id = any($1)', [[COMPANY.sa, COMPANY.jo]]);
  await app.close();
  await closeAdminPool();
});

describe('the gate', () => {
  it('runs an exposed command by key with the same rules as a screen, on the api channel, once per idempotency key', async () => {
    const k = await newClient({ user: admin, as: service });
    const key = randomUUID();
    const body = partyBody('A');
    const r1 = await call(k.key, '/v1/masterdata/party/create', body, { 'idempotency-key': key });
    expect(r1.statusCode).toBe(200);
    const id = r1.json().data.id as string;
    expect(r1.headers['access-control-allow-origin']).toBeUndefined();
    const r2 = await call(k.key, '/v1/masterdata/party/create', body, { 'idempotency-key': key });
    expect(r2.statusCode).toBe(200);
    expect(r2.json()).toMatchObject({ replayed: true, data: { id } });
    const other = await call(k.key, '/v1/masterdata/party/create', partyBody('B'), {
      'idempotency-key': key,
    });
    expect(other.statusCode).toBe(409);
    expect(other.json().error.code).toBe('conflict.idempotency');
    const log = await q<{ channel: string }>(
      "select channel from audit.command_log where company_id=$1 and command='masterdata.party.create' and idempotency_key=$2 and result='done'",
      [COMPANY.sa, key],
    );
    expect(log[0]?.channel).toBe('api');
    expect(await q('select 1 from masterdata.party where id=$1', [id])).toHaveLength(1);
  });

  it('answers the same for an internal command, a human-only command, a missing one and one outside the scope', async () => {
    const k = await newClient({ user: admin, as: service, scope: ['masterdata.party.*', 'workflow.task.*'] });
    const narrow = await newClient({ user: admin, as: service, scope: ['masterdata.product.create'] });
    const answers = await Promise.all([
      call(k.key, '/v1/masterdata/party/merge', {}), // exists, internal
      call(k.key, '/v1/workflow/task/act', {}), // human only, in scope
      call(k.key, '/v1/nothing/here/at_all', {}), // does not exist
      call(narrow.key, '/v1/masterdata/party/create', partyBody('C')), // exposed, outside the scope
      call(k.key, '/v1/masterdata/party/create', {}, {}, 'GET'), // wrong method
    ]);
    for (const a of answers) {
      expect(a.statusCode).toBe(404);
      const e = a.json().error;
      expect([e.code, e.message.en, e.message.ar]).toEqual([
        'not_found',
        answers[0]!.json().error.message.en,
        answers[0]!.json().error.message.ar,
      ]);
    }
  });

  it('refuses a call without an idempotency key, bad input and a call from a browser origin', async () => {
    const k = await newClient({ user: admin, as: service });
    const none = await app.inject({
      method: 'POST',
      url: '/v1/masterdata/party/create',
      payload: partyBody('D'),
      headers: { authorization: `Bearer ${k.key}` },
    });
    expect(none.statusCode).toBe(422);
    const bad = await call(k.key, '/v1/masterdata/party/create', { kind: 'thing' });
    expect(bad.statusCode).toBe(422);
    expect(bad.json().error.code).toBe('validation.failed');
    const origin = await call(k.key, '/v1/masterdata/party/create', partyBody('E'), {
      origin: 'https://example.com',
    });
    expect(origin.statusCode).toBe(403);
    expect(origin.headers['access-control-allow-origin']).toBeUndefined();
  });

  it('refuses a wrong key, locks repeated bad keys, and stops a revoked key at once', async () => {
    const k = await newClient({ user: admin, as: service });
    expect(
      (await call('algn_live_zzzzzzzz' + 'a'.repeat(43), '/v1/masterdata/party/create', {})).statusCode,
    ).toBe(401);
    expect((await call('nonsense', '/v1/masterdata/party/create', {})).statusCode).toBe(401);
    expect((await call(k.key, '/v1/masterdata/party/create', partyBody('F'))).statusCode).toBe(200);
    await ok(revokeApiKey, admin, { keyId: k.keyId });
    expect((await call(k.key, '/v1/masterdata/party/create', partyBody('G'))).statusCode).toBe(401);
    const locked = buildServer({ pool: pool(), registry, pepper: PEPPER });
    for (let i = 0; i < 10; i++)
      await locked.inject({
        method: 'POST',
        url: '/v1/masterdata/party/create',
        headers: { authorization: `Bearer algn_live_qqqqqqqq${'b'.repeat(43)}` },
        remoteAddress: '10.9.9.9',
      });
    const after = await locked.inject({
      method: 'POST',
      url: '/v1/masterdata/party/create',
      headers: { authorization: 'Bearer x' },
      remoteAddress: '10.9.9.9',
    });
    expect(after.statusCode).toBe(429);
    expect(after.headers['retry-after']).toBeDefined();
    await locked.close();
  });

  it('a rotated key works in both slots during the overlap and the old one ends after it', async () => {
    const k = await newClient({ user: admin, as: service });
    const fresh = generateApiKey('live', PEPPER);
    await ok(rotateApiKey, admin, {
      keyId: k.keyId,
      prefix: fresh.prefix,
      keyHash: fresh.keyHash,
      overlapHours: 2,
    });
    expect((await call(k.key, '/v1/masterdata/party/create', partyBody('H'))).statusCode).toBe(200);
    expect((await call(fresh.key, '/v1/masterdata/party/create', partyBody('I'))).statusCode).toBe(200);
    await q("update integration.api_key set expires_at = now() - interval '1 minute' where id = $1", [
      k.keyId,
    ]);
    expect((await call(k.key, '/v1/masterdata/party/create', partyBody('J'))).statusCode).toBe(401);
    expect((await call(fresh.key, '/v1/masterdata/party/create', partyBody('K'))).statusCode).toBe(200);
  });

  it('spends the bucket by cost and answers 429 with Retry-After', async () => {
    const k = await newClient({ user: admin, as: service, rate: 4 });
    const first = await call(k.key, '/v1/masterdata/party/create', partyBody('L'));
    expect(first.statusCode).toBe(200);
    expect(first.headers['x-ratelimit-remaining']).toBe('2');
    expect((await call(k.key, '/v1/masterdata/party/create', partyBody('M'))).statusCode).toBe(200);
    const third = await call(k.key, '/v1/masterdata/party/create', partyBody('N'));
    expect(third.statusCode).toBe(429);
    expect(Number(third.headers['retry-after'])).toBeGreaterThan(0);
  });

  it('a person without the permission is refused even through a key (the roles of the user it acts as decide)', async () => {
    const staff = await createUser({
      label: 'gate-staff',
      memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
    });
    const k = await newClient({ user: admin, as: staff });
    const r = await call(k.key, '/v1/masterdata/party/create', partyBody('O'));
    expect(r.statusCode).toBe(403);
    expect(r.json().error.code).toBe('permission.denied');
  });
});

describe('the training company', () => {
  it('a test key reaches only a training company and a live key never reaches one', async () => {
    const refusedTest = await exec(
      createApiClient,
      jordan,
      { name: 'nope', environment: 'test', runAsUserId: jordanService.id, scope: [] },
      COMPANY.jo,
    );
    expect(refusedTest.ok).toBe(false);
    const live = await newClient({ user: jordan, as: jordanService, company: COMPANY.jo });
    expect(
      (await call(live.key, '/v1/masterdata/party/create', { ...partyBody('P'), country: 'JO' })).statusCode,
    ).toBe(200);
    await q('update core.company set is_training = true where id = $1', [COMPANY.jo]);
    expect((await call(live.key, '/v1/masterdata/party/create', partyBody('Q'))).statusCode).toBe(401);
    const test = await newClient({
      user: jordan,
      as: jordanService,
      company: COMPANY.jo,
      environment: 'test',
    });
    expect(
      (await call(test.key, '/v1/masterdata/party/create', { ...partyBody('R'), country: 'JO' })).statusCode,
    ).toBe(200);
    await q('update core.company set is_training = false where id = $1', [COMPANY.jo]);
    expect((await call(test.key, '/v1/masterdata/party/create', partyBody('S'))).statusCode).toBe(401);
  });
});

describe('secrets and isolation', () => {
  it('no key appears in any table, and every call (accepted or refused) is in the access log', async () => {
    const k = await newClient({ user: admin, as: service });
    await call(k.key, '/v1/masterdata/party/create', partyBody('T'));
    await call(k.key, '/v1/nothing/here/at_all', {});
    const secret = k.key.slice(k.prefix.length);
    for (const t of [
      'integration.api_key',
      'integration.api_client',
      'integration.api_access_log',
      'audit.idempotency',
      'audit.command_log',
    ]) {
      const hit = await q<{ n: string }>(`select count(*) as n from ${t} x where x::text like $1`, [
        `%${secret}%`,
      ]);
      expect(hit[0]?.n, t).toBe('0');
    }
    const logged = await q<{ status: number; command: string }>(
      'select status, command from integration.api_access_log where key_prefix = $1 order by logged_at',
      [k.prefix],
    );
    expect(logged.map((l) => l.status)).toEqual([200, 404]);
  });

  it("company B cannot read company A's clients, keys or access log", async () => {
    for (const t of ['api_client', 'api_key', 'api_access_log']) {
      expect(
        Number(
          (
            await q<{ n: string }>(`select count(*) as n from integration.${t} where company_id=$1`, [
              COMPANY.sa,
            ])
          )[0]?.n,
        ),
        t,
      ).toBeGreaterThan(0);
      const seen = await withActor(
        pool(),
        actorFor(jordan),
        COMPANY.jo,
        async (c) =>
          (await c.query(`select id from integration.${t} where company_id = $1`, [COMPANY.sa])).rows.length,
      );
      expect(seen, t).toBe(0);
    }
  });

  it('a person without the right cannot create a client', async () => {
    const staff = await createUser({
      label: 'gate-staff2',
      memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
    });
    const r = await exec(createApiClient, staff, { name: 'x1', runAsUserId: service.id, scope: [] });
    expect(r.ok).toBe(false);
  });
});
