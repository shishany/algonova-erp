import type { CommandDefinition } from '@algonova/kernel';

// Exposure and the human-only list (api-and-webhooks.md §4.2, ADR-0014 decision 1). Closed by default: a command is
// reachable from outside only when its module gave it an `api` entry, and a command on the human-only list is never
// reachable by a key or an agent, even when a module marks it.

/**
 * Commands a person must run. A pattern ends in `*` to cover a family. A module adds to this list when it specifies a
 * decision that must be a person's. Starts with the specification's list; kept wide on purpose (the conservative reading).
 */
export const HUMAN_ONLY: readonly string[] = [
  // Approving or rejecting a workflow task, and handing one's authority to someone else.
  'workflow.task.*',
  'workflow.instance.*',
  'workflow.substitution.*',
  // Confirming or releasing a payment, cheques and guarantees.
  'ap.payment.*',
  'bank.cheque.*',
  'bank.guarantee.*',
  'masterdata.party.confirm_bank_account',
  'masterdata.party.decide_change',
  // Signing off a period or a migration step, closing, reopening.
  'statements.close.*',
  'statements.signoff.*',
  'ledger.period.*',
  'consol.run.signoff',
  'integration.migration.*',
  // Changing roles, permissions or security settings.
  'identity.*',
  'core.role.*',
  'core.membership.*',
  'core.security.*',
  // Keys, clients and subscriptions.
  'integration.api_client.*',
  'integration.api_key.*',
  'integration.subscription.*',
  // Accepting a reconciliation or intercompany difference.
  'bank.reconciliation.*',
  'consol.intercompany.*',
  // Loading opening balances is a finance decision.
  'integration.opening.*',
];

const toRegex = (pattern: string) =>
  new RegExp(`^${pattern.replace(/[.+?^${}()|[\]\\]/g, '\\$&').replace(/\*/g, '[a-z0-9_.]*')}$`);

/** `*` at the end (or inside) stands for any run of name characters. An empty list matches nothing. */
export function matchesAny(patterns: readonly string[], name: string): boolean {
  return patterns.some((p) => toRegex(p).test(name));
}

export const isHumanOnly = (name: string) => matchesAny(HUMAN_ONLY, name);

type AnyCommand = CommandDefinition<never, unknown>;

export interface ExposedCommand {
  command: AnyCommand;
  summaryEn: string;
  summaryAr: string;
  cost: number;
  agent: boolean;
}

const NAME = /^[a-z_]+\.[a-z_]+\.[a-z_]+$/;

/** What a guard test checks about one exposed command (§4.2 rule 2). Empty means fine. */
export function exposureProblems(c: AnyCommand): string[] {
  const out: string[] = [];
  if (!c.api) return out;
  if (!NAME.test(c.name)) out.push(`${c.name}: the name must be module.object.action`);
  if (!c.schema || typeof (c.schema as { safeParse?: unknown }).safeParse !== 'function')
    out.push(`${c.name}: exposed without a Zod schema`);
  if (typeof c.permission === 'string' ? c.permission.trim() === '' : typeof c.permission !== 'function')
    out.push(`${c.name}: exposed without a permission`);
  if (!c.api.summaryEn?.trim() || !c.api.summaryAr?.trim())
    out.push(`${c.name}: exposed without both summaries`);
  if (isHumanOnly(c.name)) out.push(`${c.name}: is on the human-only list and cannot be exposed`);
  return out;
}

export interface Registry {
  /** Reachable commands only; everything else is absent, so a lookup cannot reveal what exists. */
  exposed: ReadonlyMap<string, ExposedCommand>;
}

/** Builds the registry from every command a module offers. Commands without an `api` entry, or human-only, are left out. */
export function buildRegistry(commands: readonly AnyCommand[]): Registry {
  const exposed = new Map<string, ExposedCommand>();
  for (const c of commands) {
    if (!c.api || isHumanOnly(c.name) || exposureProblems(c).length) continue;
    exposed.set(c.name, {
      command: c,
      summaryEn: c.api.summaryEn,
      summaryAr: c.api.summaryAr,
      cost: c.api.cost ?? 2,
      agent: c.api.exposure === 'api_agent',
    });
  }
  return { exposed };
}

/** Finds every command in the exports of a module, so a module's release can hand over its whole namespace. */
export function commandsIn(...namespaces: Record<string, unknown>[]): AnyCommand[] {
  const found: AnyCommand[] = [];
  for (const ns of namespaces)
    for (const v of Object.values(ns)) {
      const c = v as Partial<AnyCommand> | null;
      if (
        c &&
        typeof c === 'object' &&
        typeof c.name === 'string' &&
        typeof c.handler === 'function' &&
        c.schema
      )
        found.push(c as AnyCommand);
    }
  return found;
}
