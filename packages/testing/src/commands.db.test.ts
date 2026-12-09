import { createBranch, editBranch, listBranches, setBranchActive } from '@algonova/identity';
import { executeCommand, getPool } from '@algonova/kernel';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { COMPANY } from './env';
import {
  actorFor,
  adminPool,
  apiClient,
  closeAdminPool,
  createUser,
  signInPassword,
  signInWithTotp,
  TEST_PASSWORD,
  type TestUser,
  authAdmin,
} from './stack';
import { stackEnv } from './env';
import { createClient } from '@supabase/supabase-js';

// Command bus and audit checks (audit-and-history.md §10 phase 02: 1–5).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
afterAll(async () => {
  // Test branches are removed with the administrator connection (the application never deletes).
  await adminPool().query(`delete from core.branch where source <> 'seed'`);
  await closeAdminPool();
});
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;

let admin: TestUser;
let reader: TestUser;
let other: TestUser;
let code = 0;
const uniqueCode = () => `T${Date.now().toString(36).toUpperCase().slice(-5)}${(code += 1)}`;

beforeAll(async () => {
  admin = await createUser({
    label: 'cmd-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  reader = await createUser({
    label: 'cmd-reader',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
  other = await createUser({
    label: 'cmd-other',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

describe('command bus and audit', () => {
  it('1. create, edit and deactivate each leave one command log entry and one change row with exactly the changed fields', async () => {
    const actor = actorFor(admin);
    const c = uniqueCode();
    const created = await executeCommand(pool(), createBranch, {
      actor,
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { code: c, nameEn: 'Test branch', nameAr: 'فرع تجريبي', city: 'Riyadh' },
    });
    expect(created.ok).toBe(true);
    if (!created.ok) return;
    const branch = created.data;

    const edited = await executeCommand(pool(), editBranch, {
      actor,
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: {
        id: branch.id,
        version: branch.version,
        nameEn: 'Renamed',
        nameAr: branch.nameAr,
        city: 'Riyadh',
      },
    });
    expect(edited.ok).toBe(true);
    if (!edited.ok) return;

    const off = await executeCommand(pool(), setBranchActive, {
      actor,
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { id: branch.id, version: edited.data.version, active: false },
    });
    expect(off.ok).toBe(true);

    const changes = await q<{ operation: string; changed: Record<string, unknown>; command_log_id: string }>(
      `select operation, changed, command_log_id from audit.change where record_id = $1 order by at`,
      [branch.id],
    );
    expect(changes.map((x) => x.operation)).toEqual(['created', 'changed', 'deactivated']);
    expect(changes[1]!.changed).toEqual({ name_en: ['Test branch', 'Renamed'] });
    expect(changes[2]!.changed).toEqual({ active: [true, false] });
    const logs = await q<{ id: string; command: string; result: string }>(
      `select id, command, result from audit.command_log where id = any($1) order by started_at`,
      [changes.map((x) => x.command_log_id)],
    );
    expect(logs.map((l) => [l.command, l.result])).toEqual([
      ['core.branch.create', 'done'],
      ['core.branch.edit', 'done'],
      ['core.branch.set_active', 'done'],
    ]);

    // Deactivated branches are hidden from lists by default.
    expect((await listBranches(actor, COMPANY.sa)).map((b) => b.code)).not.toContain(c);
    expect((await listBranches(actor, COMPANY.sa, true)).map((b) => b.code)).toContain(c);
  });

  it('2. a rejected command leaves a log entry with the reason and no change rows', async () => {
    const before = await q<{ n: string }>(`select count(*)::text as n from audit.change`);
    const denied = await executeCommand(pool(), createBranch, {
      actor: actorFor(reader),
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { code: uniqueCode(), nameEn: 'x', nameAr: 'x' },
    });
    expect(denied).toMatchObject({ ok: false, code: 'forbidden' });
    const invalid = await executeCommand(pool(), createBranch, {
      actor: actorFor(admin),
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { code: 'bad code' },
    });
    expect(invalid).toMatchObject({ ok: false, code: 'validation' });
    const wrongCompany = await executeCommand(pool(), createBranch, {
      actor: actorFor(other),
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { code: uniqueCode(), nameEn: 'x', nameAr: 'x' },
    });
    expect(wrongCompany.ok).toBe(false);

    const rejected = await q<{ command: string; result: string; reason: string }>(
      `select command, result, reason from audit.command_log where user_id = any($1) and result = 'rejected' order by started_at`,
      [[reader.id, admin.id]],
    );
    expect(rejected.map((r) => r.reason)).toEqual([
      expect.stringMatching(/Missing permission core\.branch\.create/),
      expect.stringMatching(/code/),
    ]);
    const after = await q<{ n: string }>(`select count(*)::text as n from audit.change`);
    expect(after[0]!.n).toBe(before[0]!.n);
  });

  it('3. no role can update or delete audit rows, not even the table owner', async () => {
    await adminPool().query(`insert into audit.access_log (kind) values ('export')`);
    const attempts = [
      `update audit.change set changed = '{}'::jsonb`,
      `delete from audit.change`,
      `update audit.access_log set kind = 'sign_in'`,
      `delete from audit.access_log`,
      `delete from audit.command_log`,
      `update audit.command_log set command = 'x' where result = 'done'`,
    ];
    for (const sql of attempts)
      await expect(adminPool().query(sql), sql).rejects.toThrow(/never (changed|deleted)/);
    // And the application role has no grant to try.
    await expect(
      adminPool().query(`set role authenticated; update audit.change set changed = '{}'::jsonb`),
    ).rejects.toThrow();
    await adminPool()
      .query('reset role')
      .catch(() => undefined);
  });

  it('a retried idempotency key returns the first result and writes nothing twice', async () => {
    const key = randomUUID();
    const input = { code: uniqueCode(), nameEn: 'Once', nameAr: 'مرة' };
    const req = { actor: actorFor(admin), companyId: COMPANY.sa, idempotencyKey: key, input };
    const first = await executeCommand(pool(), createBranch, req);
    const second = await executeCommand(pool(), createBranch, req);
    expect(first.ok && second.ok).toBe(true);
    if (!first.ok || !second.ok) return;
    expect(second.replayed).toBe(true);
    expect(second.data.id).toBe(first.data.id);
    const rows = await q(`select 1 from core.branch where code = $1`, [input.code]);
    expect(rows).toHaveLength(1);
  });

  it('a concurrent edit is refused with who changed the record', async () => {
    const actor = actorFor(admin);
    const made = await executeCommand(pool(), createBranch, {
      actor,
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { code: uniqueCode(), nameEn: 'A', nameAr: 'أ' },
    });
    if (!made.ok) throw new Error('setup failed');
    const edit = (nameEn: string, version: number) =>
      executeCommand(pool(), editBranch, {
        actor,
        companyId: COMPANY.sa,
        idempotencyKey: randomUUID(),
        input: { id: made.data.id, version, nameEn, nameAr: 'أ' },
      });
    expect((await edit('B', 1)).ok).toBe(true);
    const stale = await edit('C', 1);
    expect(stale).toMatchObject({ ok: false, code: 'conflict' });
    expect(stale.ok ? null : stale.details).toMatchObject({ expected: 1, changedBy: admin.id });
  });

  it('the main branch cannot be deactivated', async () => {
    const [main] = (await listBranches(actorFor(admin), COMPANY.sa)).filter((b) => b.isMain);
    const r = await executeCommand(pool(), setBranchActive, {
      actor: actorFor(admin),
      companyId: COMPANY.sa,
      idempotencyKey: randomUUID(),
      input: { id: main!.id, version: main!.version, active: false },
    });
    expect(r).toMatchObject({ ok: false, code: 'validation' });
  });

  it('4. sign-in, failed sign-in and export appear in the access log', async () => {
    const user = await createUser({
      label: 'cmd-access',
      memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
    });
    const env = stackEnv();
    const bad = createClient(env.apiUrl, env.publishableKey, { auth: { persistSession: false } });
    const failed = await bad.auth.signInWithPassword({ email: user.email, password: 'Wrong-Password-1234' });
    expect(failed.error).not.toBeNull();
    await signInPassword(user);
    await apiClient(await signInWithTotp(user), COMPANY.sa).rpc('log_access', {
      p_kind: 'export',
      p_company: COMPANY.sa,
      p_entity: 'core.branch',
    });
    const kinds = (
      await q<{ kind: string }>(`select distinct kind from audit.access_log where user_id = $1`, [user.id])
    ).map((r) => r.kind);
    expect(kinds).toEqual(expect.arrayContaining(['sign_in', 'sign_in_failed', 'two_factor', 'export']));
  });

  it('10. five failed sign-ins lock the account and the lock is logged', async () => {
    const user = await createUser({
      label: 'cmd-lock',
      memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
    });
    const env = stackEnv();
    const client = createClient(env.apiUrl, env.publishableKey, { auth: { persistSession: false } });
    for (let i = 0; i < 5; i++)
      await client.auth.signInWithPassword({ email: user.email, password: 'Wrong-Password-1234' });
    // Even the right password is refused while locked.
    const locked = await client.auth.signInWithPassword({ email: user.email, password: TEST_PASSWORD });
    expect(locked.error).not.toBeNull();
    const state = await q<{ failed_count: number; locked_until: string | null }>(
      `select failed_count, locked_until from core.sign_in_state where user_id = $1`,
      [user.id],
    );
    expect(state[0]!.locked_until).not.toBeNull();
    const kinds = (
      await q<{ kind: string }>(`select kind from audit.access_log where user_id = $1`, [user.id])
    ).map((r) => r.kind);
    expect(kinds).toContain('sign_in_locked');
    const events = await q(
      `select 1 from core.event_outbox where event = 'identity.sign_in.locked' and payload ->> 'user_id' = $1`,
      [user.id],
    );
    expect(events).toHaveLength(1);
    void authAdmin;
  });

  it('5. company B cannot read company A audit rows', async () => {
    const asJo = await q(`select 1 where false`);
    expect(asJo).toEqual([]);
    const { withActor } = await import('@algonova/kernel');
    const own = await withActor(
      pool(),
      actorFor(admin),
      COMPANY.sa,
      async (c) => (await c.query('select 1 from audit.command_log')).rowCount,
    );
    expect(own).toBeGreaterThan(0);
    const cross = await withActor(
      pool(),
      actorFor(other),
      COMPANY.sa,
      async (c) =>
        (await c.query('select 1 from audit.command_log where company_id = $1', [COMPANY.sa])).rowCount,
    );
    expect(cross).toBe(0);
    const crossChange = await withActor(
      pool(),
      actorFor(other),
      COMPANY.jo,
      async (c) => (await c.query('select 1 from audit.change where company_id = $1', [COMPANY.sa])).rowCount,
    );
    expect(crossChange).toBe(0);
  });
});
