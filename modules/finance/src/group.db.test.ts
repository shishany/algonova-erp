import { getPool, withActor } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';

// The Group context (consolidation.md §3.1, §8, §12): the group permission, aggregates by company in the parent's
// currency at a dated rate, no company rows, and every use logged. Run after `pnpm db:reset`.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const as = async <T extends object>(user: TestUser, company: string, sql: string, params: unknown[] = []) =>
  withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);
afterAll(closeAdminPool);

let viewer: TestUser; // group viewer, member of the parent company only
let jordanAdmin: TestUser; // administrator of Jordan, no group permission
let saAdmin: TestUser;

beforeAll(async () => {
  viewer = await createUser({
    label: 'g-viewer',
    memberships: [{ company: COMPANY.sa, roles: ['group_viewer'] }],
  });
  saAdmin = await createUser({
    label: 'g-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  jordanAdmin = await createUser({
    label: 'g-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
  await adminPool().query(
    `insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, rate, rate_source, source_ref)
     values ($1,'daily','JOD','SAR', core.business_date(), 5.2900000, 'manual', 'group test') on conflict do nothing`,
    [COMPANY.sa],
  );
});

describe('Group context', () => {
  it('shows the Group to a holder of the group permission, as one row per company in the parent currency', async () => {
    const ids = await as<{ ids: string[] }>(viewer, COMPANY.sa, 'select core.my_group_ids() as ids');
    expect(ids[0]!.ids).toEqual([COMPANY.sa]);
    const rows = await as<{
      code: string;
      reporting_currency: string;
      rate: string;
      revenue_reporting: string | null;
      provisional: boolean;
    }>(viewer, COMPANY.sa, 'select * from consol.group_overview($1)', [COMPANY.sa]);
    expect(rows.map((r) => r.code).sort()).toEqual(['ALG-JO', 'ALG-OM', 'ALG-SA']);
    expect(rows.every((r) => r.reporting_currency === 'SAR')).toBe(true);
    const jo = rows.find((r) => r.code === 'ALG-JO')!;
    expect(Number(jo.rate)).toBe(5.29);
    const om = rows.find((r) => r.code === 'ALG-OM')!;
    expect(Number(om.rate)).toBeGreaterThan(9); // OMR to SAR through the dated pegs, never a constant in code
  });

  it('hides the Group from everyone else and refuses the call', async () => {
    const ids = await as<{ ids: string[] }>(saAdmin, COMPANY.sa, 'select core.my_group_ids() as ids');
    expect(ids[0]!.ids).toEqual([]);
    await expect(
      as(saAdmin, COMPANY.sa, 'select * from consol.group_overview($1)', [COMPANY.sa]),
    ).rejects.toThrow();
    await expect(
      as(jordanAdmin, COMPANY.jo, 'select * from consol.group_overview($1)', [COMPANY.sa]),
    ).rejects.toThrow();
  });

  it('gives a group user no access to a company they do not belong to', async () => {
    const own = await as<{ n: string }>(viewer, COMPANY.sa, 'select count(*)::text as n from core.company');
    expect(own[0]!.n).toBe('1'); // the viewer sees only the parent as a company
    const branches = await as<{ n: string }>(
      viewer,
      COMPANY.sa,
      'select count(*)::text as n from core.branch where company_id = $1',
      [COMPANY.jo],
    );
    expect(branches[0]!.n).toBe('0'); // Jordan's own rows stay invisible: only aggregates cross companies
  });

  it('refuses a company administrator granting the group permission, and logs each use of the Group', async () => {
    const role = (
      await adminPool().query<{ id: string }>('select id from core.role where company_id=$1 and code=$2', [
        COMPANY.sa,
        'company_administrator',
      ])
    ).rows[0]!.id;
    await expect(
      as(
        saAdmin,
        COMPANY.sa,
        `insert into core.role_permission (company_id, role_id, permission_key) values ($1,$2,'consol.group.view')`,
        [COMPANY.sa, role],
      ),
    ).rejects.toThrow();
    const n = await adminPool().query<{ n: string }>(
      `select count(*)::text as n from audit.command_log where command = 'consol.group.view' and user_id = $1`,
      [viewer.id],
    );
    expect(Number(n.rows[0]!.n)).toBeGreaterThanOrEqual(1);
  });
});
