import { PERMISSION_KEYS } from '@algonova/identity';
import { afterAll, describe, expect, it } from 'vitest';
import { adminPool, closeAdminPool } from './stack';

// Guard tests (data-model-conventions.md §12) run against the real migrated database.
afterAll(closeAdminPool);

const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;

const TABLES = `
  select c.oid, n.nspname as schema, c.relname as name, c.relrowsecurity as rls, obj_description(c.oid) as comment
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname in ('core', 'audit', 'meta', 'numbering', 'workflow', 'collab', 'notify', 'sample', 'masterdata', 'org', 'tax', 'crm', 'agreements', 'work', 'commission', 'conformity', 'ledger', 'ar', 'bank', 'integration') and c.relkind in ('r', 'p') and not c.relispartition`;

describe('guard tests', () => {
  it('1. every company table has the standard columns with the right types', async () => {
    const tables = await q<{ schema: string; name: string }>(
      `select schema, name from (${TABLES}) t where comment is null or comment !~ '^(global|system|log):'`,
    );
    expect(tables.length).toBeGreaterThan(5);
    const expected: Record<string, string> = {
      id: 'uuid',
      company_id: 'uuid',
      created_at: 'timestamp with time zone',
      created_by: 'uuid',
      updated_at: 'timestamp with time zone',
      updated_by: 'uuid',
      active: 'boolean',
      source: 'text',
      external_id: 'text',
      version: 'integer',
    };
    for (const t of tables) {
      const cols = await q<{ column_name: string; data_type: string }>(
        `select column_name, data_type from information_schema.columns where table_schema = $1 and table_name = $2`,
        [t.schema, t.name],
      );
      const types = Object.fromEntries(cols.map((c) => [c.column_name, c.data_type]));
      for (const [name, type] of Object.entries(expected))
        expect(types[name], `${t.schema}.${t.name}.${name}`).toBe(type);
    }
  });

  it('2. every table has row-level security; company tables have company policies and the audit trigger', async () => {
    const all = await q<{ schema: string; name: string; rls: boolean; comment: string | null }>(
      `select schema, name, rls, comment from (${TABLES}) t`,
    );
    for (const t of all) expect(t.rls, `${t.schema}.${t.name} has RLS`).toBe(true);
    const company = all.filter((t) => !/^(global|system|log):/.test(t.comment ?? ''));
    for (const t of company) {
      if (t.name === 'company') continue;
      const policies = await q<{ policyname: string }>(
        `select policyname from pg_policies where schemaname = $1 and tablename = $2`,
        [t.schema, t.name],
      );
      const names = policies.map((p) => p.policyname);
      expect(names, `${t.name} policies`).toEqual(
        expect.arrayContaining(['company_read', 'company_insert', 'company_update']),
      );
      const triggers = await q<{ tgname: string }>(
        `select tgname from pg_trigger where tgrelid = $1::regclass and not tgisinternal`,
        [`${t.schema}.${t.name}`],
      );
      expect(
        triggers.map((x) => x.tgname),
        `${t.name} triggers`,
      ).toEqual(expect.arrayContaining(['standard_columns', 'audit_change']));
    }
  });

  it('3. no application role may delete or truncate on any table', async () => {
    const grants = await q<{
      table_schema: string;
      table_name: string;
      grantee: string;
      privilege_type: string;
    }>(
      `select table_schema, table_name, grantee, privilege_type from information_schema.role_table_grants
       where table_schema in ('core', 'audit', 'meta', 'numbering', 'workflow', 'collab', 'notify', 'sample', 'masterdata', 'org', 'tax', 'crm', 'agreements', 'work', 'commission', 'conformity', 'ledger', 'ar', 'bank', 'integration') and grantee in ('anon', 'authenticated', 'service_role', 'PUBLIC')
         and privilege_type in ('DELETE', 'TRUNCATE')`,
    );
    expect(grants).toEqual([]);
  });

  it('3b. application roles have no write grants on the audit tables', async () => {
    const grants = await q<{ table_name: string; grantee: string; privilege_type: string }>(
      `select table_name, grantee, privilege_type from information_schema.role_table_grants
       where table_schema = 'audit' and grantee in ('anon', 'authenticated', 'service_role', 'PUBLIC')
         and privilege_type in ('INSERT', 'UPDATE')`,
    );
    expect(grants).toEqual([]);
  });

  it('4. every foreign key is indexed, and links between company tables are composite on (company_id, id)', async () => {
    const fks = await q<{ conname: string; rel: string; cols: string[]; frel: string; fcols: string[] }>(
      `select c.conname, c.conrelid::regclass::text as rel,
              array(select a.attname::text from unnest(c.conkey) with ordinality u(k, o) join pg_attribute a on a.attrelid = c.conrelid and a.attnum = u.k order by u.o) as cols,
              c.confrelid::regclass::text as frel,
              array(select a.attname::text from unnest(c.confkey) with ordinality u(k, o) join pg_attribute a on a.attrelid = c.confrelid and a.attnum = u.k order by u.o) as fcols
       from pg_constraint c join pg_namespace n on n.oid = c.connamespace
       where c.contype = 'f' and n.nspname in ('core', 'audit', 'meta', 'numbering', 'workflow', 'collab', 'notify', 'sample', 'masterdata', 'org', 'tax', 'crm', 'agreements', 'work', 'commission', 'conformity', 'ledger', 'ar', 'bank', 'integration')`,
    );
    expect(fks.length).toBeGreaterThan(10);
    for (const fk of fks) {
      const indexed = await q<{ ok: boolean }>(
        `select exists (select 1 from pg_index i where i.indrelid = $1::regclass
           and (i.indkey::int2[])[0:$2] = (select array_agg(k order by o) from (
             select a.attnum as k, o from unnest($3::text[]) with ordinality u(n, o)
             join pg_attribute a on a.attrelid = $1::regclass and a.attname = u.n) s)) as ok`,
        [fk.rel, fk.cols.length - 1, fk.cols],
      );
      expect(indexed[0]!.ok, `${fk.rel}(${fk.cols.join(',')}) has an index`).toBe(true);
      // A link to a company-owned table (other than the company itself) must carry the company.
      const companyOwned = ![
        'auth.users',
        'core.company',
        'core.app_user',
        'core.permission',
        'core.role_template',
        'core.currency',
        'core.unit',
        'core.rate_type',
        'tax.party_tax_status',
        'tax.product_tax_category',
        'tax.tax_code',
        'tax.authority',
        'conformity.tariff_version',
        'conformity.regulation',
      ].includes(fk.frel);
      if (companyOwned) {
        expect(fk.cols, fk.conname).toContain('company_id');
        expect(fk.fcols, fk.conname).toContain('company_id');
      }
    }
  });

  it('5. every global, system and log table carries its comment, and nothing else lacks standard columns', async () => {
    const tables = await q<{ schema: string; name: string; comment: string | null }>(
      `select schema, name, comment from (${TABLES}) t`,
    );
    for (const t of tables) {
      const hasCompany =
        (
          await q(
            `select 1 from information_schema.columns where table_schema = $1 and table_name = $2 and column_name = 'company_id'`,
            [t.schema, t.name],
          )
        ).length > 0;
      if (!hasCompany)
        expect(t.comment, `${t.name} needs a global:/system:/log: comment`).toMatch(/^(global|system|log):/);
    }
  });

  it('6. no real, double precision or money column exists', async () => {
    const bad = await q(
      `select table_name, column_name, data_type from information_schema.columns
       where table_schema in ('core', 'audit', 'meta', 'numbering', 'workflow', 'collab', 'notify', 'sample', 'masterdata', 'org', 'tax', 'crm', 'agreements', 'work', 'commission', 'conformity', 'ledger', 'ar', 'bank', 'integration') and (data_type in ('real', 'double precision', 'money') or udt_name = 'money')`,
    );
    expect(bad).toEqual([]);
  });

  it('the permission catalogue in code equals the one in the database', async () => {
    const rows = await q<{ key: string }>('select key from core.permission order by key');
    expect(rows.map((r) => r.key).sort()).toEqual([...PERMISSION_KEYS].sort());
  });
});
