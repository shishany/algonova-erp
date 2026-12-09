import {
  conditionFields,
  evaluateCondition,
  type Condition,
  type ConditionContext,
} from '@algonova/expression';
import type { ScenarioDef, Step, WorkflowDefinition } from './types';

export interface DefinitionIssue {
  step?: string;
  rule: string;
  message: string;
}

/** Design-time validation (workflow-engine.md §4.3 step 2): every path ends, recipients are typed, conditions use scenario fields. */
export function validateDefinition(
  def: WorkflowDefinition,
  scenario?: Pick<ScenarioDef, 'conditionFields' | 'recipientRules'>,
): DefinitionIssue[] {
  const issues: DefinitionIssue[] = [];
  const keys = new Set(def.steps.map((s) => s.key));
  if (keys.size !== def.steps.length)
    issues.push({ rule: 'duplicate_key', message: 'Step keys must be unique' });
  if (def.steps.length === 0) issues.push({ rule: 'empty', message: 'A workflow needs at least one step' });
  const checkCond = (c: Condition | undefined, step?: string) => {
    if (!scenario) return;
    for (const f of conditionFields(c))
      if (!scenario.conditionFields.includes(f))
        issues.push({
          step,
          rule: 'unknown_field',
          message: `${f} is not a condition field of this scenario`,
        });
  };
  checkCond(def.start);
  const order = def.steps.map((s) => s.key);
  const target = (s: Step, t: string | null | undefined, fallthrough = false): string | null | undefined =>
    t === undefined && fallthrough ? (order[order.indexOf(s.key) + 1] ?? null) : t;
  for (const s of def.steps) {
    checkCond(s.when, s.key);
    checkCond(s.condition, s.key);
    for (const t of [s.next, s.yes, s.no])
      if (typeof t === 'string' && !keys.has(t))
        issues.push({
          step: s.key,
          rule: 'dangling',
          message: `Step ${s.key} points to ${t}, which does not exist`,
        });
    if (s.type === 'approval') {
      if (!s.recipients?.length)
        issues.push({
          step: s.key,
          rule: 'no_recipients',
          message: `Approval step ${s.key} has nobody to act`,
        });
      for (const r of s.recipients ?? []) {
        if (scenario && r.rule !== 'unmapped' && !scenario.recipientRules.includes(r.rule))
          issues.push({
            step: s.key,
            rule: 'unsupported_recipient',
            message: `The scenario does not support the ${r.rule} recipient rule`,
          });
        if (r.rule === 'unmapped')
          issues.push({
            step: s.key,
            rule: 'needs_mapping',
            message: `Recipient ${r.reference} needs mapping to a person or rule`,
          });
      }
    }
    if (s.type === 'condition' && s.condition === undefined)
      issues.push({ step: s.key, rule: 'no_condition', message: 'A condition step needs a condition' });
    if (s.type === 'parallel')
      for (const g of s.group?.steps ?? [])
        if (!keys.has(g))
          issues.push({ step: s.key, rule: 'dangling', message: `Group member ${g} does not exist` });
  }
  // Every path must be able to end. A loop is fine when it can be left (a condition or a final step), as retry loops are;
  // a loop that can never end is refused. A reference to a missing step ends the path and is reported as dangling above.
  const succ = (s: Step): (string | null)[] => {
    if (s.type === 'condition') return [target(s, s.yes) ?? null, s.no === undefined ? null : s.no];
    if (s.final) return [null];
    return [target(s, s.next, true) ?? null];
  };
  const canEnd = new Map<string, boolean>();
  const reach = (k: string, stack: Set<string>): boolean => {
    if (canEnd.has(k)) return canEnd.get(k)!;
    if (stack.has(k)) return false;
    stack.add(k);
    const s = def.steps.find((x) => x.key === k)!;
    const ok = succ(s).some((n) => n === null || !keys.has(n) || reach(n, stack));
    stack.delete(k);
    if (ok) canEnd.set(k, true);
    return ok;
  };
  const entry = def.entry ?? def.steps[0]?.key;
  const seen = new Set<string>();
  const visit = (k: string | null | undefined) => {
    if (k === null || k === undefined || !keys.has(k) || seen.has(k)) return;
    seen.add(k);
    for (const n of succ(def.steps.find((x) => x.key === k)!)) visit(n);
  };
  visit(entry);
  for (const k of seen)
    if (!reach(k, new Set()))
      issues.push({ step: k, rule: 'cycle', message: `The path from ${k} loops and can never end` });
  return issues;
}

export type EvalCtx = ConditionContext;

/** Chooses the workflow for a document: the first active one, in order, within validity, whose start condition matches (§4.1 step 2). */
export function selectDefinition<
  T extends {
    order: number;
    validFrom?: string | null;
    validTo?: string | null;
    start?: Condition;
    fallback?: boolean;
  },
>(candidates: T[], on: string, ctx: EvalCtx): T | undefined {
  const live = candidates
    .filter((c) => !c.fallback)
    .filter((c) => (!c.validFrom || c.validFrom <= on) && (!c.validTo || c.validTo >= on))
    .sort((a, b) => a.order - b.order);
  return live.find((c) => evaluateCondition(c.start, ctx)) ?? candidates.find((c) => c.fallback);
}

export interface Advance {
  /** Steps visited in order, including skipped ones (marked) and non-blocking ones. */
  visited: { key: string; type: Step['type']; skipped: boolean; branch?: 'yes' | 'no' }[];
  /** Approval steps now waiting for people (more than one in a parallel group). */
  blocking: string[];
  /** The group a blocking set belongs to, if any. */
  group?: string;
  /** Non-blocking steps to run (actions, notifications) in order. */
  effects: Step[];
  ended: boolean;
  looped: boolean;
  /** True when the last step reached was marked final or had no next step. */
  endedAtStep?: string;
}

const nextOf = (def: WorkflowDefinition, s: Step): string | null => {
  if (s.next === null) return null;
  if (s.next !== undefined) return s.next;
  const i = def.steps.findIndex((x) => x.key === s.key);
  return def.steps[i + 1]?.key ?? null;
};

/**
 * Walks from `from` until people must act or the workflow ends. A step whose own condition is false is skipped; condition
 * steps branch; actions and notifications are collected as effects. Pure: the same walk serves the real run, the simulation
 * and the parity test, so they cannot disagree.
 */
export function advance(def: WorkflowDefinition, from: string | null | undefined, ctx: EvalCtx): Advance {
  const out: Advance = { visited: [], blocking: [], effects: [], ended: false, looped: false };
  let key: string | null | undefined = from ?? def.entry ?? def.steps[0]?.key ?? null;
  let guard = 0;
  while (key !== null && key !== undefined) {
    if (guard++ > 500) {
      out.looped = true; // a loop of conditions and actions with nobody to act: the caller stops the run
      return out;
    }
    const step: Step | undefined = def.steps.find((s) => s.key === key);
    if (!step) {
      // A dangling reference ends the walk: the validator reports it at design time.
      out.ended = true;
      return out;
    }
    if (step.when && !evaluateCondition(step.when, ctx)) {
      out.visited.push({ key: step.key, type: step.type, skipped: true });
      key = nextOf(def, step);
      continue;
    }
    if (step.type === 'condition') {
      const yes = evaluateCondition(step.condition, ctx);
      out.visited.push({ key: step.key, type: step.type, skipped: false, branch: yes ? 'yes' : 'no' });
      key = yes
        ? step.yes === undefined
          ? nextOf(def, step)
          : step.yes
        : step.no === undefined
          ? null
          : step.no;
      continue;
    }
    out.visited.push({ key: step.key, type: step.type, skipped: false });
    if (step.type === 'approval') {
      out.blocking = [step.key];
      return out;
    }
    if (step.type === 'parallel') {
      out.blocking = step.group?.steps ?? [];
      out.group = step.key;
      return out;
    }
    if (step.type === 'wait' || step.type === 'subworkflow') {
      out.blocking = [step.key];
      return out;
    }
    out.effects.push(step); // action, notification
    key = nextOf(def, step);
  }
  out.ended = true;
  out.endedAtStep = out.visited.at(-1)?.key;
  return out;
}

/** The steps people or the engine act on in a whole run when every approval is approved (condition steps only branch): used by simulation and the parity test. */
export function simulatePath(def: WorkflowDefinition, ctx: EvalCtx, limit = 150): string[] {
  const path: string[] = [];
  let from: string | null | undefined = undefined;
  let rounds = 0;
  for (;;) {
    if (rounds++ > 600 || path.length >= limit) return path.slice(0, limit);
    const a = advance(def, from, ctx);
    for (const v of a.visited) if (!v.skipped && v.type !== 'condition') path.push(v.key);
    if (a.looped || a.ended || a.blocking.length === 0) return path.slice(0, limit);
    if (a.group) {
      const g = def.steps.find((s) => s.key === a.group)!;
      for (const b of a.blocking) path.push(b);
      from = nextOf(def, g);
      if (from === null) return path;
      continue;
    }
    const cur = def.steps.find((s) => s.key === a.blocking[0])!;
    if (cur.final) return path;
    const nxt = nextOf(def, cur);
    if (nxt === null) return path;
    from = nxt;
  }
}

export { nextOf };
