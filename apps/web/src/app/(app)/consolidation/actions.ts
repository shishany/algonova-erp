'use server';
import {
  acceptIntercompanyDifference,
  acceptIntercompanyMirror,
  registerPartnerParty,
  rematchIntercompanyPair,
  runConsolidation,
  signOffConsolidation,
} from '@algonova/finance';
import { executeCommand, getPool } from '@algonova/kernel';
import { revalidatePath } from 'next/cache';
import { devSkipsMfa } from '../../../lib/env';
import { getCurrentCompany, getSession } from '../../../lib/session';

export type ActionResult = { ok: true; data?: unknown } | { ok: false; code: string; message?: string };

// Every write is a command (CLAUDE.md rule 4): the screens only call these, in the company the person works in.
async function run(
  command: Parameters<typeof executeCommand>[1],
  input: unknown,
  key: string,
): Promise<ActionResult> {
  const session = await getSession();
  // Same rule as `requireSession`: a two-factor session, or the local dev flag (`pnpm db:create-staff`).
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return { ok: false, code: 'forbidden' };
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
  revalidatePath('/consolidation', 'layout');
  revalidatePath('/finance');
  return { ok: true, data: result.data };
}

export async function acceptDifferenceAction(input: unknown, key: string) {
  return run(acceptIntercompanyDifference as never, input, key);
}
export async function rematchPairAction(input: unknown, key: string) {
  return run(rematchIntercompanyPair as never, input, key);
}
export async function acceptMirrorAction(input: unknown, key: string) {
  return run(acceptIntercompanyMirror as never, input, key);
}
export async function registerPartnerAction(input: unknown, key: string) {
  return run(registerPartnerParty as never, input, key);
}
export async function runConsolidationAction(input: unknown, key: string) {
  return run(runConsolidation as never, input, key);
}
export async function signOffAction(input: unknown, key: string) {
  return run(signOffConsolidation as never, input, key);
}
