import { withActor, type Actor } from '@algonova/kernel';
import type pg from 'pg';
import { computeHealth, credentialStage, type Health, type Mode } from './modes';

export interface ConnectionHealth extends Health {
  id: string;
  name: string;
  connectorKey: string;
  mode: Mode;
  nextExpiry: string | null;
}

/** The monitor's list for one company: mode, status, lag, expiring credentials, test data (§4.8). Credentials show as references only. */
export async function listConnectionHealth(
  pool: pg.Pool,
  actor: Actor,
  companyId: string,
  now: Date = new Date(),
): Promise<ConnectionHealth[]> {
  return withActor(pool, actor, companyId, async (client) => {
    const today =
      (await client.query<{ d: string }>('select core.business_date()::text as d')).rows[0]?.d ?? '';
    const conns = await client.query<{
      id: string;
      name: string;
      connector_key: string;
      mode: Mode;
      status: string;
      expected_interval_minutes: number | null;
      last_success_at: Date | null;
      last_failure_at: Date | null;
    }>(
      'select id, name, connector_key, mode, status, expected_interval_minutes, last_success_at, last_failure_at from integration.connection where company_id=$1 and active order by name',
      [companyId],
    );
    const creds = await client.query<{ connection_id: string; expires_on: string | null }>(
      'select connection_id, expires_on::text from integration.credential where company_id=$1 and active',
      [companyId],
    );
    return conns.rows.map((c) => {
      const mine = creds.rows.filter((k) => k.connection_id === c.id);
      const dates = mine
        .map((k) => k.expires_on)
        .filter((d): d is string => d !== null)
        .sort();
      return {
        id: c.id,
        name: c.name,
        connectorKey: c.connector_key,
        mode: c.mode,
        nextExpiry: dates[0] ?? null,
        ...computeHealth(
          {
            status: c.status,
            mode: c.mode,
            expectedIntervalMinutes: c.expected_interval_minutes,
            lastSuccessAt: c.last_success_at?.toISOString() ?? null,
            lastFailureAt: c.last_failure_at?.toISOString() ?? null,
            credentialStages: mine.map((k) => credentialStage(k.expires_on, today)),
          },
          now.getTime(),
        ),
      };
    });
  });
}
