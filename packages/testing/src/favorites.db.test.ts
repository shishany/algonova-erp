import { listFavorites, myPermissions, setFavorite } from '@algonova/identity';
import { type Actor, executeCommand, getPool, withActor } from '@algonova/kernel';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { COMPANY } from './env';
import { actorFor, adminPool, closeAdminPool, createUser, type TestUser } from './stack';

// Favorites are per person and per company (core/navigation-shell.md §10: 1, 2, 3).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
afterAll(closeAdminPool);

let admin: TestUser; // administrator of the Saudi company only
let both: TestUser; // staff member in the Saudi and Jordan companies
let jordan: TestUser; // administrator of the Jordan company only

beforeAll(async () => {
  admin = await createUser({
    label: 'fav-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  both = await createUser({
    label: 'fav-both',
    memberships: [
      { company: COMPANY.sa, roles: ['staff_member'], isDefault: true },
      { company: COMPANY.jo, roles: ['staff_member'] },
    ],
  });
  jordan = await createUser({
    label: 'fav-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

const pin = (
  actor: Actor,
  companyId: string,
  screenKey: string,
  favorite = true,
  key: string = randomUUID(),
) =>
  executeCommand(pool(), setFavorite, {
    actor,
    companyId,
    input: { screenKey, favorite },
    idempotencyKey: key,
    channel: 'test',
  });

const rowsSeen = (actor: Actor, companyId: string) =>
  withActor(pool(), actor, companyId, async (c) =>
    (await c.query<{ screen_key: string }>('select screen_key from core.favorite')).rows.map(
      (r) => r.screen_key,
    ),
  );

describe('favorites', () => {
  it('are kept per person and per company, in the order pinned', async () => {
    expect((await pin(actorFor(both), COMPANY.sa, 'invoices')).ok).toBe(true);
    expect((await pin(actorFor(both), COMPANY.sa, 'deals')).ok).toBe(true);
    expect((await pin(actorFor(both), COMPANY.jo, 'branches')).ok).toBe(true);
    expect(await listFavorites(actorFor(both), COMPANY.sa)).toEqual(['invoices', 'deals']);
    expect(await listFavorites(actorFor(both), COMPANY.jo)).toEqual(['branches']);
  });

  it("another company's rows and another person's rows are invisible, the administrator included", async () => {
    expect(await rowsSeen(actorFor(admin), COMPANY.sa)).toEqual([]);
    expect(await listFavorites(actorFor(jordan), COMPANY.jo)).toEqual([]);
    // Naming a company one does not belong to gives nothing.
    expect(await rowsSeen(actorFor(jordan), COMPANY.sa)).toEqual([]);
    expect(await rowsSeen(actorFor(both), COMPANY.sa)).toEqual(expect.not.arrayContaining(['branches']));
  });

  it('cannot be written for another company or another person, even inside a command', async () => {
    const write = (companyId: string, userId: string) =>
      withActor(pool(), actorFor(admin), COMPANY.sa, async (c) => {
        await c.query('select audit.begin_command($1, $2)', [COMPANY.sa, 'test.cross']);
        await c.query(`insert into core.favorite (company_id, user_id, screen_key) values ($1, $2, 'x')`, [
          companyId,
          userId,
        ]);
      });
    await expect(write(COMPANY.jo, admin.id)).rejects.toThrow(/row-level security/);
    await expect(write(COMPANY.sa, both.id)).rejects.toThrow(/row-level security/);
    const refused = await pin(actorFor(jordan), COMPANY.sa, 'invoices');
    expect(refused.ok).toBe(false);
  });

  it('are refused outside a command', async () => {
    const attempt = withActor(pool(), actorFor(admin), COMPANY.sa, (c) =>
      c.query(`insert into core.favorite (company_id, user_id, screen_key) values ($1, $2, 'x')`, [
        COMPANY.sa,
        admin.id,
      ]),
    );
    await expect(attempt).rejects.toThrow(/row-level security/);
  });

  it('unpinning keeps the record; a repeated request writes once; a bad screen id is rejected', async () => {
    const key = randomUUID();
    expect((await pin(actorFor(both), COMPANY.sa, 'invoices', false, key)).ok).toBe(true);
    const again = await pin(actorFor(both), COMPANY.sa, 'invoices', false, key);
    expect(again.ok && again.replayed).toBe(true);
    expect(await listFavorites(actorFor(both), COMPANY.sa)).toEqual(['deals']);
    const kept = await adminPool().query<{ active: boolean }>(
      `select active from core.favorite where company_id = $1 and user_id = $2 and screen_key = 'invoices'`,
      [COMPANY.sa, both.id],
    );
    expect(kept.rows).toEqual([{ active: false }]);
    // Pinned again, it goes to the end.
    await pin(actorFor(both), COMPANY.sa, 'invoices');
    expect(await listFavorites(actorFor(both), COMPANY.sa)).toEqual(['deals', 'invoices']);
    const bad = await pin(actorFor(both), COMPANY.sa, 'Not A Screen');
    expect(!bad.ok && bad.code).toBe('validation');
  });

  it('every role carries the permission, a role created later too; only held permissions are returned', async () => {
    const asked = ['core.favorite.edit', 'ar.invoice.view'];
    expect(await myPermissions(actorFor(both), COMPANY.sa, asked)).toEqual(['core.favorite.edit']);
    expect(await myPermissions(actorFor(admin), COMPANY.sa, asked)).toEqual(asked);
    const code = `fav_${Date.now().toString(36)}`;
    const role = await adminPool().query<{ id: string }>(
      `insert into core.role (company_id, code, name_en, name_ar) values ($1, $2, 'x', 'x') returning id`,
      [COMPANY.sa, code],
    );
    const granted = await adminPool().query(
      `select 1 from core.role_permission where role_id = $1 and permission_key like 'core.favorite.%'`,
      [role.rows[0]!.id],
    );
    expect(granted.rowCount).toBe(4);
    await adminPool().query('delete from core.role_permission where role_id = $1', [role.rows[0]!.id]);
    await adminPool().query('delete from core.role where id = $1', [role.rows[0]!.id]);
  });
});
