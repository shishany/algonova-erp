import pg from 'pg';

/** The signed-in user as the kernel sees them: verified token claims (the web server or API checks the token). */
export interface Actor {
  userId: string;
  /** Verified JWT claims. `aal` must be `aal2` for staff to reach any company data. */
  claims: Record<string, unknown>;
}

let sharedPool: pg.Pool | undefined;

/** One pool per process, from DATABASE_URL (the local Supabase Postgres in phase 02). */
export function getPool(connectionString = process.env.DATABASE_URL): pg.Pool {
  if (!connectionString) throw new Error('DATABASE_URL is not set');
  sharedPool ??= new pg.Pool({ connectionString, max: 10 });
  return sharedPool;
}

export async function closePool(): Promise<void> {
  await sharedPool?.end();
  sharedPool = undefined;
}

export type Queryable = Pick<pg.PoolClient, 'query'>;

/**
 * Runs `fn` in one transaction as the signed-in user: the role is `authenticated` and the token claims are set, so row-level
 * security applies exactly as it does for a request through the API. `companyId` becomes the current company.
 */
export async function withActor<T>(
  pool: pg.Pool,
  actor: Actor,
  companyId: string | null,
  fn: (client: pg.PoolClient) => Promise<T>,
): Promise<T> {
  const client = await pool.connect();
  try {
    await client.query('begin');
    await setActor(client, actor, companyId);
    const result = await fn(client);
    await client.query('commit');
    return result;
  } catch (error) {
    await client.query('rollback').catch(() => undefined);
    throw error;
  } finally {
    client.release();
  }
}

export async function setActor(client: Queryable, actor: Actor, companyId: string | null): Promise<void> {
  const claims = { ...actor.claims, sub: actor.userId, role: 'authenticated' };
  await client.query('set local role authenticated');
  await client.query(
    `select set_config('request.jwt.claims', $1, true),
            set_config('request.jwt.claim.sub', $2, true),
            set_config('app.company_id', $3, true)`,
    [JSON.stringify(claims), actor.userId, companyId ?? ''],
  );
}
