import { type Actor, defineCommand, getPool, withActor } from '@algonova/kernel';
import { z } from 'zod';

/** The signed-in person's pinned screens in one company, in the order pinned (core/navigation-shell.md §3.3). */
export async function listFavorites(actor: Actor, companyId: string): Promise<string[]> {
  return withActor(getPool(), actor, companyId, async (client) => {
    const { rows } = await client.query<{ screenKey: string }>(
      `select screen_key as "screenKey" from core.favorite
       where company_id = $1 and user_id = $2 and active order by pinned_at, screen_key`,
      [companyId, actor.userId],
    );
    return rows.map((r) => r.screenKey);
  });
}

/** Pin or unpin a screen for oneself. Unpinning deactivates the row: records are never deleted. */
export const setFavorite = defineCommand({
  name: 'core.favorite.set',
  permission: 'core.favorite.edit',
  schema: z.object({
    screenKey: z.string().regex(/^[a-z][a-z0-9_.-]{0,59}$/, 'screenKey: a screen id'),
    favorite: z.boolean(),
  }),
  async handler(ctx, input) {
    if (input.favorite) {
      await ctx.client.query(
        `insert into core.favorite (company_id, user_id, screen_key) values ($1, $2, $3)
         on conflict (company_id, user_id, screen_key) do update set
           active = true,
           pinned_at = case when core.favorite.active then core.favorite.pinned_at else now() end`,
        [ctx.companyId, ctx.actor.userId, input.screenKey],
      );
    } else {
      await ctx.client.query(
        `update core.favorite set active = false
         where company_id = $1 and user_id = $2 and screen_key = $3 and active`,
        [ctx.companyId, ctx.actor.userId, input.screenKey],
      );
    }
    return { screenKey: input.screenKey, favorite: input.favorite };
  },
});
