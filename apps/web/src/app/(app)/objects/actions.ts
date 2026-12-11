'use server';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { approveTerm, submitRequest, updateJobStatus } from '@algonova/operations';
import { revalidatePath } from 'next/cache';
import { getCurrentCompany, getSession } from '../../../lib/session';
import type { ObjectKind } from '../../../lib/objects';

export type ActionResult = { ok: true } | { ok: false; code: string; message?: string };

const PATHS: Record<ObjectKind, string> = {
  party: '/parties',
  deal: '/deals',
  agreement: '/agreements',
  request: '/requests',
  job: '/jobs',
  invoice: '/invoices',
  entry: '/journal',
};

/**
 * The buttons of an object page. Each button is a command the entity declares; the command checks the permission and
 * the rules again, whatever the page showed. The page never writes to a table itself.
 */
export async function runButtonAction(
  kind: ObjectKind,
  button: string,
  id: string,
  key: string,
): Promise<ActionResult> {
  const session = await getSession();
  if (!session || session.aal !== 'aal2') return { ok: false, code: 'forbidden' };
  const { current } = await getCurrentCompany(session);
  if (!current) return { ok: false, code: 'forbidden' };
  let command: Parameters<typeof executeCommand>[1];
  let input: unknown;
  if (kind === 'request' && button === 'submit') {
    command = submitRequest as never;
    input = { requestId: id };
  } else if (kind === 'job' && (button === 'start' || button === 'complete')) {
    command = updateJobStatus as never;
    input = { jobId: id, status: button === 'start' ? 'in_progress' : 'completed' };
  } else if (kind === 'agreement' && button === 'approve') {
    const term = await withActor(getPool(), session.actor, current.id, async (c) => {
      const r = await c.query(
        "select id from agreements.term where agreement_id=$1 and status<>'approved' and active order by sequence desc limit 1",
        [id],
      );
      return r.rows[0]?.id as string | undefined;
    });
    if (!term) return { ok: false, code: 'validation', message: 'There is no term waiting for approval' };
    command = approveTerm as never;
    input = { termId: term };
  } else return { ok: false, code: 'validation', message: 'Unknown button' };
  const result = await executeCommand(getPool(), command, {
    actor: session.actor,
    companyId: current.id,
    input,
    idempotencyKey: key,
    channel: 'web',
  });
  if (!result.ok) return { ok: false, code: result.code, message: result.message };
  revalidatePath(PATHS[kind]);
  revalidatePath(`${PATHS[kind]}/${id}`);
  return { ok: true };
}
