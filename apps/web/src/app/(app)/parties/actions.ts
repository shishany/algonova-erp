'use server';
import { executeCommand, getPool } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { moveDeal } from '@algonova/operations';
import { revalidatePath } from 'next/cache';
import { getCurrentCompany, getSession } from '../../../lib/session';

export type ActionResult = { ok: true; data?: unknown } | { ok: false; code: string; message?: string };

async function run(
  command: Parameters<typeof executeCommand>[1],
  input: unknown,
  key: string,
): Promise<ActionResult> {
  const session = await getSession();
  if (!session || session.aal !== 'aal2') return { ok: false, code: 'forbidden' };
  const { current } = await getCurrentCompany(session);
  if (!current) return { ok: false, code: 'forbidden' };
  const result = await executeCommand(getPool(), command, {
    actor: session.actor,
    companyId: current.id,
    input,
    idempotencyKey: key,
    channel: 'web',
  });
  if (!result.ok) return { ok: false, code: result.code, message: result.message };
  for (const p of ['/parties', '/deals']) revalidatePath(p);
  return { ok: true, data: result.data };
}

export async function createPartyAction(input: unknown, key: string): Promise<ActionResult> {
  return run(createParty as never, input, key);
}
export async function moveDealAction(input: unknown, key: string): Promise<ActionResult> {
  return run(moveDeal as never, input, key);
}
