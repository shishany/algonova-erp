'use server';
import {
  activateEmployee,
  addDocument,
  approveContractChange,
  assignItem,
  changeAssignment,
  closeCase,
  completeItem,
  createContract,
  createEmployee,
  endEmployment,
  issueItem,
  openCase,
  overrideClearance,
  recordExitInterview,
  rehireEmployee,
  rejectContractChange,
  renewDocument,
  requestContractChange,
  returnItem,
  saveChecklist,
  signClearance,
  skipItem,
  withdrawClearance,
} from '@algonova/hr';
import { executeCommand, getPool } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { revalidatePath } from 'next/cache';
import { devSkipsMfa } from '../../../lib/env';
import { readDocumentNumber } from '../../../lib/people';
import { getCurrentCompany, getSession } from '../../../lib/session';

export type HrResult = { ok: true; data?: unknown } | { ok: false; code: string; message?: string };

// Every write on the People screens is a command (CLAUDE.md rule 4). Only the commands listed here can be called, and
// they run in the company the person is working in, with their own rights; the segregation of duties (nobody approves
// their own preparation) is enforced by the commands, not by this file.
const COMMANDS = {
  createParty,
  createEmployee,
  changeAssignment,
  createContract,
  addDocument,
  renewDocument,
  activateEmployee,
  requestContractChange,
  approveContractChange,
  rejectContractChange,
  endEmployment,
  rehireEmployee,
  // Onboarding and offboarding (onboarding-and-offboarding.md §6).
  saveChecklist,
  openCase,
  completeItem,
  skipItem,
  assignItem,
  signClearance,
  withdrawClearance,
  overrideClearance,
  issueItem,
  returnItem,
  recordExitInterview,
  closeCase,
} as const;
export type HrCommand = keyof typeof COMMANDS;

async function context() {
  const session = await getSession();
  // Same rule as `requireSession`: a two-factor session, or the local dev flag.
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return null;
  const { current } = await getCurrentCompany(session);
  return current ? { session, company: current.id } : null;
}

export async function hrAction(name: HrCommand, input: unknown, key: string): Promise<HrResult> {
  const command = COMMANDS[name];
  if (!command) return { ok: false, code: 'forbidden' };
  const ctx = await context();
  if (!ctx) return { ok: false, code: 'forbidden' };
  const result = await executeCommand(getPool(), command as never, {
    actor: ctx.session.actor,
    companyId: ctx.company,
    input,
    idempotencyKey: key,
    channel: 'web',
  });
  if (!result.ok) return { ok: false, code: result.code, message: result.message };
  for (const p of [
    '/people',
    '/employees',
    '/contract-changes',
    '/employee-documents',
    '/positions',
    '/cases',
    '/my-items',
    '/checklists',
  ]) {
    revalidatePath(p, 'layout');
  }
  return { ok: true, data: result.data };
}

/** Shows one document number; the read is logged by the database function and refused without the identity right. */
export async function revealDocumentNumber(documentId: string): Promise<{ ok: boolean; number?: string }> {
  const ctx = await context();
  if (!ctx) return { ok: false };
  try {
    const number = await readDocumentNumber(ctx.session.actor, ctx.company, documentId);
    return number ? { ok: true, number } : { ok: false };
  } catch {
    return { ok: false };
  }
}
