'use server';
import { createBranch, setBranchActive } from '@algonova/identity';
import { executeCommand, getPool } from '@algonova/kernel';
import { revalidatePath } from 'next/cache';
import { getCurrentCompany, getSession } from '../../../lib/session';

export type ActionResult = { ok: true } | { ok: false; code: string };

async function run<I, O>(
  command: Parameters<typeof executeCommand<I, O>>[1],
  input: unknown,
  idempotencyKey: string,
): Promise<ActionResult> {
  const session = await getSession();
  if (!session || session.aal !== 'aal2') return { ok: false, code: 'forbidden' };
  const { current } = await getCurrentCompany(session);
  if (!current) return { ok: false, code: 'forbidden' };
  const result = await executeCommand(getPool(), command, {
    actor: session.actor,
    companyId: current.id,
    input,
    idempotencyKey,
    channel: 'web',
  });
  if (!result.ok) return { ok: false, code: result.code };
  revalidatePath('/branches');
  revalidatePath('/');
  return { ok: true };
}

export async function createBranchAction(input: unknown, idempotencyKey: string): Promise<ActionResult> {
  return run(createBranch, input, idempotencyKey);
}

export async function setBranchActiveAction(input: unknown, idempotencyKey: string): Promise<ActionResult> {
  return run(setBranchActive, input, idempotencyKey);
}
