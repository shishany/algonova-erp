'use server';
import { setFavorite } from '@algonova/identity';
import { executeCommand, getPool } from '@algonova/kernel';
import { randomUUID } from 'node:crypto';
import { getCurrentCompany, getSession } from '../../lib/session';

/** Pins or unpins a screen for the signed-in person in the company they are working in. */
export async function setFavoriteAction(screenKey: string, favorite: boolean): Promise<boolean> {
  const session = await getSession();
  if (!session || session.aal !== 'aal2') return false;
  const { current } = await getCurrentCompany(session);
  if (!current) return false;
  const result = await executeCommand(getPool(), setFavorite, {
    actor: session.actor,
    companyId: current.id,
    input: { screenKey, favorite },
    idempotencyKey: randomUUID(),
  });
  return result.ok;
}
