'use server';
import {
  addDisputeLine,
  addDisputeMessage,
  assignCollector,
  cancelException,
  cancelPromise,
  closeDispute,
  completeAction,
  confirmBlock,
  decideException,
  decideLimitRequest,
  holdAccount,
  linkCreditNote,
  openDispute,
  proposeBlock,
  rateCustomer,
  recordContact,
  recordPromise,
  referAccount,
  releaseBlock,
 track-a-finance

  runRevaluation,
  reverseRevaluation,
 main
  requestException,
  resolveDisputeLine,
  runCreditCheck,
  setDisputeState,
  submitLimitRequest,
  withdrawLimitRequest,
  acceptCheck,
  activateAsset,
  activateGuarantee,
  allocatePayment,
  approveBudgetVersion,
  approveClaimAsFinance,
  approveClaimAsManager,
  cancelGuarantee,
  cancelIssuedCheque,
  clearIssuedCheque,
  closeMonth,
  createAsset,
  createBudget,
  createBudgetVersion,
  decideBudgetException,
  disposeAsset,
  enterBill,
  issuePack,
  issueInvoice,
  fundCustody,
  markCloseTaskDone,
  presentIssuedCheque,
  recordPayment,
  refreshClose,
  rejectClaim,
  releaseGuarantee,
  reverseDepreciationRun,
  reversePayment,
  runDepreciation,
  saveBudgetLines,
  saveStatementDefinition,
  signOffArea,
  softCloseMonth,
  startClose,
  stopCheque,
  submitClaim,
  transferAsset,
} from '@algonova/finance';
import { executeCommand, getPool } from '@algonova/kernel';
import { revalidatePath } from 'next/cache';
import { devSkipsMfa } from '../../../lib/env';
import { getCurrentCompany, getSession } from '../../../lib/session';

export type ActionResult = { ok: true; data?: unknown } | { ok: false; code: string; message?: string };

// Every write on these screens is a command (CLAUDE.md rule 4). Only the commands listed here can be called, and they
// run in the company the person is working in, with their own rights.
const COMMANDS = {
  runRevaluation,
  reverseRevaluation,
  recordPayment,
  allocatePayment,
  reversePayment,
  presentIssuedCheque,
  clearIssuedCheque,
  stopCheque,
  cancelIssuedCheque,
  activateGuarantee,
  releaseGuarantee,
  cancelGuarantee,
  fundCustody,
  submitClaim,
  approveClaimAsManager,
  rejectClaim,
  approveClaimAsFinance,
  decideBudgetException,
  approveBudgetVersion,
  runDepreciation,
  reverseDepreciationRun,
  activateAsset,
  startClose,
  refreshClose,
  acceptCheck,
  markCloseTaskDone,
  signOffArea,
  softCloseMonth,
  closeMonth,
  enterBill,
  issueInvoice,
  createBudget,
  createBudgetVersion,
  saveBudgetLines,
  createAsset,
  disposeAsset,
  transferAsset,
  saveStatementDefinition,
  issuePack,
  runCreditCheck,
  requestException,
  decideException,
  cancelException,
  submitLimitRequest,
  withdrawLimitRequest,
  decideLimitRequest,
  confirmBlock,
  releaseBlock,
  rateCustomer,
  assignCollector,
  holdAccount,
  referAccount,
  recordContact,
  recordPromise,
  cancelPromise,
  completeAction,
  openDispute,
  proposeBlock,
  addDisputeLine,
  setDisputeState,
  resolveDisputeLine,
  linkCreditNote,
  closeDispute,
  addDisputeMessage,
} as const;
export type FinanceCommand = keyof typeof COMMANDS;

export async function financeAction(
  name: FinanceCommand,
  input: unknown,
  key: string,
): Promise<ActionResult> {
  const command = COMMANDS[name];
  if (!command) return { ok: false, code: 'forbidden' };
  const session = await getSession();
  // Same rule as `requireSession`: a two-factor session, or the local dev flag.
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return { ok: false, code: 'forbidden' };
  const { current } = await getCurrentCompany(session);
  if (!current) return { ok: false, code: 'forbidden' };
  const result = await executeCommand(getPool(), command as never, {
    actor: session.actor,
    companyId: current.id,
    input,
    idempotencyKey: key,
    channel: 'web',
  });
  if (!result.ok) return { ok: false, code: result.code, message: result.message };
  for (const p of [
    '/bills',
    '/invoices',
    '/payments',
    '/cheques',
    '/guarantees',
    '/custody',
    '/claims',
    '/budgets',
    '/assets',
    '/close',
    '/finance',
    '/statements',
    '/credit',
    '/collections',
 track-a-finance

    '/revaluation',
 main
  ]) {
    revalidatePath(p, 'layout');
  }
  return { ok: true, data: result.data };
}
