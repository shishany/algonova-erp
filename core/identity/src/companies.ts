import { type Actor, getPool, withActor } from '@algonova/kernel';

export interface MyCompany {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  baseCurrency: string;
  isDefault: boolean;
}

/** The companies the signed-in user belongs to. Empty for a session without two-factor (staff). */
export async function listMyCompanies(actor: Actor): Promise<MyCompany[]> {
  return withActor(getPool(), actor, null, async (client) => {
    const { rows } = await client.query<MyCompany>(
      `select c.id, c.code, c.name_en as "nameEn", c.name_ar as "nameAr", c.base_currency as "baseCurrency",
              m.is_default_company as "isDefault"
         from core.company c
         join core.membership m on m.company_id = c.id and m.user_id = $1
        where m.active order by m.is_default_company desc, c.code`,
      [actor.userId],
    );
    return rows;
  });
}

export interface MyProfile {
  id: string;
  email: string | null;
  displayNameEn: string;
  displayNameAr: string;
  language: 'ar' | 'en';
}

export async function getMyProfile(actor: Actor): Promise<MyProfile | null> {
  return withActor(getPool(), actor, null, async (client) => {
    const { rows } = await client.query<MyProfile>(
      `select id, email, display_name_en as "displayNameEn", display_name_ar as "displayNameAr", language
         from core.app_user where id = $1`,
      [actor.userId],
    );
    return rows[0] ?? null;
  });
}

/** Writes a sign-out (or other access) entry to the access log. */
export async function logAccess(
  actor: Actor,
  companyId: string | null,
  kind: string,
  detail: Record<string, unknown> = {},
): Promise<void> {
  await withActor(getPool(), actor, companyId, (client) =>
    client.query('select core.log_access($1, $2, null, null, $3)', [kind, companyId, JSON.stringify(detail)]),
  );
}
