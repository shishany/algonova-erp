'use server';
import { financeDesigner } from '@algonova/finance';
import { executeCommand, getPool } from '@algonova/kernel';
import {
  saveBrandProfile,
  setBrandProfileActive,
  uploadBrandAsset,
  type CheckIssue,
} from '@algonova/reporting';
import { revalidatePath } from 'next/cache';
import { devSkipsMfa } from '../../../lib/env';
import { getCurrentCompany, getSession } from '../../../lib/session';

// The report designer's page actions: each one runs a command (validated, permission-checked, idempotent, audited).
export type ActionResult<T = unknown> =
  | { ok: true; data: T }
  | { ok: false; code: string; message: string; issues?: CheckIssue[] };

async function run<I, O>(
  command: Parameters<typeof executeCommand<I, O>>[1],
  input: unknown,
  idempotencyKey: string,
): Promise<ActionResult<O>> {
  const session = await getSession();
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa()))
    return { ok: false, code: 'forbidden', message: 'Sign in first' };
  const { current } = await getCurrentCompany(session);
  if (!current) return { ok: false, code: 'forbidden', message: 'No company' };
  const result = await executeCommand(getPool(), command, {
    actor: session.actor,
    companyId: current.id,
    input,
    idempotencyKey,
    channel: 'web',
  });
  if (!result.ok) {
    const issues = (result.details as { issues?: CheckIssue[] } | undefined)?.issues;
    return { ok: false, code: result.code, message: result.message, ...(issues ? { issues } : {}) };
  }
  revalidatePath('/reporting/templates');
  revalidatePath('/reporting/brand');
  return { ok: true, data: result.data };
}

const D = financeDesigner;
export async function copyTemplateAction(input: unknown, key: string) {
  return run(D.copy, input, key);
}
export async function saveTemplateAction(input: unknown, key: string) {
  return run(D.save, input, key);
}
export async function submitTemplateAction(input: unknown, key: string) {
  return run(D.submit, input, key);
}
export async function publishTemplateAction(input: unknown, key: string) {
  return run(D.publish, input, key);
}
export async function returnTemplateAction(input: unknown, key: string) {
  return run(D.returnToDraft, input, key);
}
export async function setTemplateActiveAction(input: unknown, key: string) {
  return run(D.setActive, input, key);
}
export async function saveBrandAction(input: unknown, key: string) {
  return run(saveBrandProfile, input, key);
}
export async function uploadBrandAssetAction(input: unknown, key: string) {
  return run(uploadBrandAsset, input, key);
}
export async function setBrandActiveAction(input: unknown, key: string) {
  return run(setBrandProfileActive, input, key);
}
