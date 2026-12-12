import { type Actor, getPool, withActor } from '@algonova/kernel';

/** Which of `keys` the signed-in person holds in the company. Used to show only the screens they may open. */
export async function myPermissions(
  actor: Actor,
  companyId: string,
  keys: readonly string[],
): Promise<string[]> {
  return withActor(getPool(), actor, companyId, async (client) => {
    const { rows } = await client.query<{ key: string }>(
      'select k as key from unnest($2::text[]) as k where core.has_permission($1, k)',
      [companyId, [...keys]],
    );
    return rows.map((r) => r.key);
  });
}
