'use server';
import { approveTaskCommand, rejectTaskCommand } from '@algonova/workflow';
import { markRead } from '@algonova/notify';
import { cancelRequest, createRequest, submitRequest } from '@algonova/sample-purchasing';
import { executeCommand, getPool } from '@algonova/kernel';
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
  for (const p of ['/purchase-requests', '/approvals', '/']) revalidatePath(p);
  return { ok: true, data: result.data };
}

export async function createRequestAction(input: unknown, key: string): Promise<ActionResult> {
  return run(createRequest as never, input, key);
}
export async function submitRequestAction(input: unknown, key: string): Promise<ActionResult> {
  return run(submitRequest as never, input, key);
}
export async function cancelRequestAction(input: unknown, key: string): Promise<ActionResult> {
  return run(cancelRequest as never, input, key);
}
export async function approveTaskAction(input: unknown, key: string): Promise<ActionResult> {
  return run(approveTaskCommand as never, input, key);
}
export async function rejectTaskAction(input: unknown, key: string): Promise<ActionResult> {
  return run(rejectTaskCommand as never, input, key);
}
export async function markReadAction(input: unknown, key: string): Promise<ActionResult> {
  return run(markRead as never, input, key);
}
