import { type Actor, getPool, withActor } from '@algonova/kernel';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import {
  actorFor,
  adminPool,
  apiClient,
  closeAdminPool,
  createUser,
  signInPassword,
  signInWithTotp,
  type TestUser,
} from './stack';
import { COMPANY } from './env';

// Cross-company and two-factor checks (security-and-roles.md §10: 1, 2, 3, 4), through the database and through the API.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
afterAll(closeAdminPool);

let saUser: TestUser; // company administrator, Saudi company only
let joUser: TestUser; // company administrator, Jordan company only
let both: TestUser; // administrator in Saudi (default) and Jordan
let plain: TestUser; // staff member, no row-scope change

const branchCodes = async (actor: Actor, company: string | null) =>
  withActor(pool(), actor, company, async (c) =>
    (await c.query<{ code: string }>('select code from core.branch order by code')).rows.map((r) => r.code),
  );

beforeAll(async () => {
  saUser = await createUser({
    label: 'rls-sa',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  joUser = await createUser({
    label: 'rls-jo',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  both = await createUser({
    label: 'rls-both',
    memberships: [
      { company: COMPANY.sa, roles: ['company_administrator'], isDefault: true },
      { company: COMPANY.jo, roles: ['company_administrator'] },
    ],
  });
  plain = await createUser({
    label: 'rls-plain',
    memberships: [{ company: COMPANY.sa, roles: ['staff_member'] }],
  });
});

describe('database', () => {
  it('1. a user of company A cannot read company B rows, whatever company they name', async () => {
    expect(await branchCodes(actorFor(saUser), COMPANY.sa)).toEqual(['RUH']);
    expect(await branchCodes(actorFor(saUser), COMPANY.jo)).toEqual([]);
    expect(await branchCodes(actorFor(joUser), COMPANY.jo)).toEqual(['AMM']);
    expect(await branchCodes(actorFor(joUser), COMPANY.sa)).toEqual([]);
  });

  it('1b. company B rows cannot be written by a company A user, even inside a command', async () => {
    const attempt = withActor(pool(), actorFor(saUser), COMPANY.sa, async (c) => {
      await c.query('select audit.begin_command($1, $2)', [COMPANY.sa, 'test.cross']);
      await c.query(
        `insert into core.branch (company_id, code, name_en, name_ar) values ($1, 'X1', 'x', 'x')`,
        [COMPANY.jo],
      );
    });
    await expect(attempt).rejects.toThrow(/row-level security/);
  });

  it('2. a user with two memberships sees each company only while it is current', async () => {
    expect(await branchCodes(actorFor(both), COMPANY.sa)).toEqual(['RUH']);
    expect(await branchCodes(actorFor(both), COMPANY.jo)).toEqual(['AMM']);
    // Default membership when none is named.
    expect(await branchCodes(actorFor(both), null)).toEqual(['RUH']);
    expect(await branchCodes(actorFor(both), COMPANY.om)).toEqual([]);
  });

  it('4. a staff session without two-factor sees nothing', async () => {
    expect(await branchCodes(actorFor(saUser, 'aal1'), COMPANY.sa)).toEqual([]);
    const companies = await withActor(
      pool(),
      actorFor(saUser, 'aal1'),
      null,
      async (c) => (await c.query('select id from core.company')).rows,
    );
    expect(companies).toEqual([]);
  });

  it('writes outside a command are refused', async () => {
    const attempt = withActor(pool(), actorFor(saUser), COMPANY.sa, (c) =>
      c.query(
        `insert into core.branch (company_id, code, name_en, name_ar) values ($1, 'DIRECT', 'x', 'x')`,
        [COMPANY.sa],
      ),
    );
    await expect(attempt).rejects.toThrow(/row-level security/);
  });

  it('a role without the permission does not see the rows', async () => {
    // staff_member may view branches but not the audit log or memberships of others.
    expect(await branchCodes(actorFor(plain), COMPANY.sa)).toEqual(['RUH']);
    const log = await withActor(
      pool(),
      actorFor(plain),
      COMPANY.sa,
      async (c) => (await c.query('select 1 from audit.command_log')).rowCount,
    );
    expect(log).toBe(0);
  });

  describe('3. row scopes', () => {
    it('Branches: only the listed branches; Own: only rows the user created', async () => {
      const db = adminPool();
      const scoped = await createUser({
        label: 'rls-scope',
        memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
      });
      const second = await db.query<{ id: string }>(
        `insert into core.branch (company_id, code, name_en, name_ar) values ($1, 'JED', 'Jeddah', 'جدة') returning id`,
        [COMPANY.sa],
      );
      const main = await db.query<{ id: string }>(
        `select id from core.branch where company_id = $1 and code = 'RUH'`,
        [COMPANY.sa],
      );
      const membership = await db.query<{ id: string }>(`select id from core.membership where user_id = $1`, [
        scoped.id,
      ]);

      await db.query(
        `insert into core.membership_scope (company_id, membership_id, entity, kind, branch_ids) values ($1, $2, 'core.branch', 'branches', $3)`,
        [COMPANY.sa, membership.rows[0]!.id, [second.rows[0]!.id]],
      );
      expect(await branchCodes(actorFor(scoped), COMPANY.sa)).toEqual(['JED']);

      await db.query(
        `update core.membership_scope set kind = 'own', branch_ids = '{}' where membership_id = $1`,
        [membership.rows[0]!.id],
      );
      expect(await branchCodes(actorFor(scoped), COMPANY.sa)).toEqual([]); // the branches were created by the seed, not by this user

      await db.query(`update core.membership_scope set kind = 'company' where membership_id = $1`, [
        membership.rows[0]!.id,
      ]);
      expect(await branchCodes(actorFor(scoped), COMPANY.sa)).toEqual(['JED', 'RUH']);
      expect(main.rows).toHaveLength(1);
      // Test data is removed with the administrator connection (the application never deletes).
      await db.query('delete from core.membership_scope where membership_id = $1', [membership.rows[0]!.id]);
      await db.query('delete from core.branch where id = $1', [second.rows[0]!.id]);
    });
  });
});

describe('API with real tokens', () => {
  it('1 and 4. company data flows only with a two-factor token and the user’s own company', async () => {
    const withTotp = await signInWithTotp(saUser);
    expect(withTotp.aal).toBe('aal2');

    const own = await apiClient(withTotp, COMPANY.sa).from('branch').select('code');
    expect(own.error).toBeNull();
    expect(own.data?.map((r) => r.code)).toEqual(['RUH']);

    const other = await apiClient(withTotp, COMPANY.jo).from('branch').select('code');
    expect(other.data).toEqual([]);

    // A fresh password-only session (no two-factor) gets nothing.
    const aal1 = await signInPassword(saUser);
    const refused = await apiClient(aal1, COMPANY.sa).from('branch').select('code');
    expect(refused.data ?? []).toEqual([]);

    const insert = await apiClient(withTotp, COMPANY.sa)
      .from('branch')
      .insert({ company_id: COMPANY.sa, code: 'API', name_en: 'x', name_ar: 'x' });
    expect(insert.error).not.toBeNull();
  });

  it('2. switching the header switches the company for a user with two memberships', async () => {
    const session = await signInWithTotp(both);
    const sa = await apiClient(session, COMPANY.sa).from('branch').select('code');
    const jo = await apiClient(session, COMPANY.jo).from('branch').select('code');
    expect(sa.data?.map((r) => r.code)).toEqual(['RUH']);
    expect(jo.data?.map((r) => r.code)).toEqual(['AMM']);
  });
});
