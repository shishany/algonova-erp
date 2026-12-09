import {
  CommandError,
  type Actor,
  type CommandContext,
  defineCommand,
  getPool,
  withActor,
} from '@algonova/kernel';
import { z } from 'zod';

export interface Branch {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  isMain: boolean;
  city: string | null;
  timeZone: string;
  active: boolean;
  version: number;
}

const BRANCH_COLUMNS = `id, code, name_en as "nameEn", name_ar as "nameAr", is_main as "isMain", city,
                        time_zone as "timeZone", active, version`;

/** Branches the user may see in the company (row-level security decides; phase 02 scopes: Company, Branches, Own). */
export async function listBranches(
  actor: Actor,
  companyId: string,
  includeInactive = false,
): Promise<Branch[]> {
  return withActor(getPool(), actor, companyId, async (client) => {
    const { rows } = await client.query<Branch>(
      `select ${BRANCH_COLUMNS} from core.branch where company_id = $1 and ($2 or active) order by is_main desc, code`,
      [companyId, includeInactive],
    );
    return rows;
  });
}

const text = z.string().trim().min(1).max(200);

export const createBranch = defineCommand({
  name: 'core.branch.create',
  permission: 'core.branch.create',
  schema: z.object({
    code: z
      .string()
      .trim()
      .regex(/^[A-Z0-9][A-Z0-9-]{1,9}$/, 'code: 2–10 capitals, digits or dashes'),
    nameEn: text,
    nameAr: text,
    city: z.string().trim().max(100).optional(),
    timeZone: z.string().trim().min(1).max(60).default('Asia/Riyadh'),
  }),
  async handler(ctx: CommandContext, input) {
    const { rows } = await ctx.client.query<Branch>(
      `insert into core.branch (company_id, code, name_en, name_ar, city, time_zone)
       values ($1, $2, $3, $4, $5, $6) returning ${BRANCH_COLUMNS}`,
      [ctx.companyId, input.code, input.nameEn, input.nameAr, input.city ?? null, input.timeZone],
    );
    const branch = rows[0];
    if (!branch) throw new CommandError('failed', 'The branch was not created');
    await ctx.emit('core.branch.created', { branchId: branch.id });
    return branch;
  },
});

export const editBranch = defineCommand({
  name: 'core.branch.edit',
  permission: 'core.branch.edit',
  schema: z.object({
    id: z.uuid(),
    version: z.number().int().positive(),
    nameEn: text,
    nameAr: text,
    city: z.string().trim().max(100).nullable().optional(),
  }),
  async handler(ctx, input) {
    const row = await ctx.updateWithVersion('core.branch', input.id, input.version, {
      name_en: input.nameEn,
      name_ar: input.nameAr,
      city: input.city ?? null,
    });
    return { id: row.id as string, version: row.version as number };
  },
});

/** Deactivate (or reactivate) a branch: records are never deleted. The main branch cannot be deactivated. */
export const setBranchActive = defineCommand({
  name: 'core.branch.set_active',
  permission: 'core.branch.deactivate',
  schema: z.object({ id: z.uuid(), version: z.number().int().positive(), active: z.boolean() }),
  async handler(ctx, input) {
    if (!input.active) {
      const { rows } = await ctx.client.query<{ is_main: boolean }>(
        'select is_main from core.branch where id = $1',
        [input.id],
      );
      if (rows[0]?.is_main) throw new CommandError('validation', 'The main branch cannot be deactivated');
    }
    const row = await ctx.updateWithVersion('core.branch', input.id, input.version, { active: input.active });
    await ctx.emit(input.active ? 'core.branch.reactivated' : 'core.branch.deactivated', {
      branchId: input.id,
    });
    return { id: row.id as string, version: row.version as number, active: row.active as boolean };
  },
});
