import { createHash } from 'node:crypto';
import { addBusinessDays } from '@algonova/expression';
import { canonicalJson, CommandError, type CommandContext } from '@algonova/kernel';
import { advance, nextOf, selectDefinition, simulatePath } from './interpreter';
import type { RecipientRule, Step, WorkflowDefinition } from './types';

// The database side of the workflow engine (workflow-engine.md §4–§7). Every function runs inside a command's transaction as
// the signed-in user, so row-level security applies; the pure walk is in interpreter.ts.

export interface DocumentSnapshot {
  scenario: string;
  documentType: string;
  documentId: string;
  /** The values conditions may test, by scenario condition field. Amounts are strings (exact decimals). */
  fields: Record<string, unknown>;
  currency?: string;
  /** The document date (Riyadh time), used for validity and dated rates. */
  docDate: string;
  requesterId: string;
  createdBy?: string;
  title?: { en: string; ar: string };
}

export interface InstanceRow {
  id: string;
  scenario_code: string;
  document_type: string;
  document_id: string;
  definition_id: string;
  version_no: number;
  version_hash: string;
  status: 'running' | 'approved' | 'rejected' | 'cancelled' | 'reversed';
  requester_id: string;
  context: DocumentSnapshot;
  position: Position;
  adhoc_steps: { taskId: string; stepRunId: string }[];
  version: number;
  outcome_reason?: string | null;
}
interface Position {
  /** Active blocking steps: step key → step_run id. */
  active: Record<string, string>;
  /** The parallel group being waited on, if any. */
  group?: { key: string; completion: 'all' | 'any' | 'n'; n?: number; members: string[]; done: string[] };
  /** Step keys finished, in order. */
  history: string[];
}

export type OutcomeName = 'approved' | 'rejected' | 'cancelled' | 'reversed' | 'returned';
export type OutcomeHandlers = Partial<
  Record<OutcomeName, (ctx: CommandContext, instance: InstanceRow) => Promise<void>>
>;
const outcomeHandlers = new Map<string, OutcomeHandlers>();
const actionHandlers = new Map<
  string,
  (ctx: CommandContext, instance: InstanceRow, step: Step) => Promise<void>
>();

/** A module reacts to the outcome of its scenario with its own commands: post, release, reopen (§4.1 step 4). */
export function registerOutcomeHandlers(scenario: string, handlers: OutcomeHandlers): void {
  outcomeHandlers.set(scenario, handlers);
}
/** A command the scenario offers to Action steps. */
export function registerWorkflowAction(
  command: string,
  fn: (ctx: CommandContext, instance: InstanceRow, step: Step) => Promise<void>,
): void {
  actionHandlers.set(command, fn);
}

export const hashDefinition = (def: WorkflowDefinition): string =>
  createHash('sha256').update(canonicalJson(def)).digest('hex');

async function businessDate(ctx: CommandContext): Promise<string> {
  const { rows } = await ctx.client.query<{ d: string }>('select core.business_date()::text as d');
  return rows[0]!.d;
}

async function holidays(ctx: CommandContext): Promise<Set<string>> {
  const { rows } = await ctx.client.query<{ v: string[] | null }>(
    `select core.config_value('calendar.holidays', $1, null) as v`,
    [ctx.companyId],
  );
  return new Set(rows[0]?.v ?? []);
}

async function log(
  ctx: CommandContext,
  instanceId: string,
  action: string,
  extra: {
    taskId?: string | null;
    comment?: string | null;
    from?: string | null;
    to?: string | null;
    onBehalfOf?: string | null;
    attachments?: unknown[];
  } = {},
): Promise<void> {
  await ctx.client.query(
    `insert into workflow.action_log (company_id, instance_id, task_id, action, by_user, on_behalf_of, channel, comment, attachments, from_step, to_step)
     values ($1,$2,$3,$4,$5,$6,'web',$7,$8,$9,$10)`,
    [
      ctx.companyId,
      instanceId,
      extra.taskId ?? null,
      action,
      ctx.actor.userId,
      extra.onBehalfOf ?? null,
      extra.comment ?? null,
      JSON.stringify(extra.attachments ?? []),
      extra.from ?? null,
      extra.to ?? null,
    ],
  );
}

// Dated rates arrive with the currencies module (phase 04). Until then no rate exists, so a threshold in another currency
// takes the stricter path (workflow-engine.md §5).
const noRate = (_from: string, _to: string): string | undefined => undefined;

function evalCtx(snap: DocumentSnapshot) {
  return { fields: snap.fields, currency: snap.currency, rateFor: noRate };
}

// ---------------------------------------------------------------------------------------------------------------
// Definitions and versions.
export interface LoadedDefinition {
  id: string;
  name: { en: string; ar: string };
  order: number;
  validFrom: string | null;
  validTo: string | null;
  fallback: boolean;
  versionNo: number;
  hash: string;
  json: WorkflowDefinition;
  start?: WorkflowDefinition['start'];
}

export async function loadActiveDefinitions(
  ctx: CommandContext,
  scenario: string,
): Promise<LoadedDefinition[]> {
  const { rows } = await ctx.client.query(
    `select d.id, d.name_en, d.name_ar, d.order_no, d.valid_from::text, d.valid_to::text, d.is_fallback, v.version_no, v.hash, v.definition_json
     from workflow.definition d join workflow.version v on v.company_id = d.company_id and v.definition_id = d.id and v.version_no = d.current_version
     where d.company_id = $1 and d.scenario_code = $2 and d.active and d.status = 'active'`,
    [ctx.companyId, scenario],
  );
  return rows.map((r) => ({
    id: r.id,
    name: { en: r.name_en, ar: r.name_ar },
    order: r.order_no,
    validFrom: r.valid_from,
    validTo: r.valid_to,
    fallback: r.is_fallback,
    versionNo: r.version_no,
    hash: r.hash,
    json: r.definition_json,
    start: r.definition_json.start,
  }));
}

async function loadVersion(ctx: CommandContext, instance: InstanceRow): Promise<WorkflowDefinition> {
  const { rows } = await ctx.client.query<{ definition_json: WorkflowDefinition }>(
    `select definition_json from workflow.version where company_id = $1 and definition_id = $2 and version_no = $3`,
    [ctx.companyId, instance.definition_id, instance.version_no],
  );
  if (!rows[0]) throw new CommandError('failed', 'The workflow version of this approval is missing');
  return rows[0].definition_json;
}

export async function loadInstance(ctx: CommandContext, id: string, forUpdate = true): Promise<InstanceRow> {
  const { rows } = await ctx.client.query<InstanceRow>(
    `select * from workflow.instance where company_id = $1 and id = $2 ${forUpdate ? 'for update' : ''}`,
    [ctx.companyId, id],
  );
  if (!rows[0]) throw new CommandError('not_found', 'The approval does not exist or is not visible');
  return rows[0];
}

// ---------------------------------------------------------------------------------------------------------------
// Recipients (§6 rule 4): typed rules only. Nobody resolved → the fallback group and an alert; the requester never approves.
export interface Recipient {
  userId: string | null;
  group: string | null;
  onBehalfOf?: string | null;
}

async function roleUsers(ctx: CommandContext, role: string): Promise<string[]> {
  const { rows } = await ctx.client.query<{ u: string }>('select workflow.role_holders($1) as u', [role]);
  return rows.map((r) => r.u);
}
async function teamUsers(ctx: CommandContext, team: string): Promise<string[]> {
  const { rows } = await ctx.client.query<{ u: string }>('select workflow.team_members_of($1) as u', [team]);
  return rows.map((r) => r.u);
}

export async function resolveRecipients(
  ctx: CommandContext,
  snap: DocumentSnapshot,
  step: Step,
  scenarioCode: string,
  on: string,
  alert = true,
): Promise<{ recipients: Recipient[]; unresolved: boolean }> {
  const users = new Set<string>();
  const groups = new Set<string>();
  for (const r of step.recipients ?? []) {
    const rule: RecipientRule = r;
    if (rule.rule === 'user') users.add(rule.userId);
    else if (rule.rule === 'role') (await roleUsers(ctx, rule.role)).forEach((u) => users.add(u));
    else if (rule.rule === 'team') (await teamUsers(ctx, rule.team)).forEach((u) => users.add(u));
    else if (rule.rule === 'group') groups.add(rule.group);
    // managerOf needs the organisation chart (phase 04) and unmapped needs a person: both resolve to nobody for now.
  }
  if (step.excludeRequester !== false) {
    users.delete(snap.requesterId);
    if (snap.createdBy) users.delete(snap.createdBy);
  }
  // Substitution: a deputy receives the tasks of a person who is away (§4.2 Delegate).
  const out: Recipient[] = [];
  for (const u of users) {
    const { rows } = await ctx.client.query<{ deputy_id: string }>(
      `select deputy_id from workflow.substitution where company_id = $1 and user_id = $2 and active
         and from_date <= $3 and to_date >= $3 and (scenarios is null or $4 = any (scenarios)) order by created_at desc limit 1`,
      [ctx.companyId, u, on, scenarioCode],
    );
    const deputy = rows[0]?.deputy_id;
    out.push(
      deputy && deputy !== snap.requesterId
        ? { userId: deputy, group: null, onBehalfOf: u }
        : { userId: u, group: null },
    );
  }
  for (const g of groups) out.push({ userId: null, group: g });
  if (out.length === 0) {
    out.push({ userId: null, group: 'workflow_admins' });
    if (alert)
      await ctx.emit('workflow.recipient.unresolved', {
        documentType: snap.documentType,
        documentId: snap.documentId,
        step: step.key,
      });
    return { recipients: out, unresolved: true };
  }
  return { recipients: out, unresolved: false };
}

async function dueAt(ctx: CommandContext, step: Step): Promise<string | null> {
  if (!step.sla) return null;
  const { rows } = await ctx.client.query<{ today: string; ts: string }>(
    `select core.business_date()::text as today, now()::text as ts`,
  );
  const days = Math.max(1, Math.ceil(step.sla.hours / 24));
  const date = addBusinessDays(rows[0]!.today, days, await holidays(ctx));
  const clock = new Date(rows[0]!.ts).toISOString().slice(10);
  return `${date}${clock}`;
}

// ---------------------------------------------------------------------------------------------------------------
// Running.
async function enter(
  ctx: CommandContext,
  instance: InstanceRow,
  def: WorkflowDefinition,
  stepKey: string,
  pos: Position,
): Promise<void> {
  const step = def.steps.find((s) => s.key === stepKey)!;
  const due = await dueAt(ctx, step);
  const run = await ctx.client.query<{ id: string }>(
    `insert into workflow.step_run (company_id, instance_id, step_key, status, due_at) values ($1,$2,$3,'active',$4) returning id`,
    [ctx.companyId, instance.id, stepKey, due],
  );
  const stepRunId = run.rows[0]!.id;
  pos.active[stepKey] = stepRunId;
  await ctx.emit('workflow.step.entered', { instanceId: instance.id, step: stepKey });
  if (step.type !== 'approval') return;
  const on = await businessDate(ctx);
  const { recipients } = await resolveRecipients(ctx, instance.context, step, instance.scenario_code, on);
  for (const r of recipients) {
    const t = await ctx.client.query<{ id: string }>(
      `insert into workflow.task (company_id, instance_id, step_run_id, step_key, assignee_user, candidate_group, due_at, on_behalf_of, title_en, title_ar)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
      [
        ctx.companyId,
        instance.id,
        stepRunId,
        stepKey,
        r.userId,
        r.group,
        due,
        r.onBehalfOf ?? null,
        instance.context.title?.en ?? step.name.en,
        instance.context.title?.ar ?? step.name.ar,
      ],
    );
    await ctx.emit('workflow.task.created', {
      taskId: t.rows[0]!.id,
      instanceId: instance.id,
      assignee: r.userId,
      group: r.group,
      documentType: instance.document_type,
      documentId: instance.document_id,
    });
  }
}

async function savePosition(
  ctx: CommandContext,
  instance: InstanceRow,
  patch: { status?: InstanceRow['status'] } = {},
  reason?: string,
): Promise<void> {
  const ended = !!patch.status && patch.status !== 'running';
  await ctx.client.query(
    `update workflow.instance set position = $3, status = coalesce($4, status),
            ended_at = case when $5 then now() else ended_at end, outcome_reason = coalesce($6, outcome_reason)
     where company_id = $1 and id = $2`,
    [
      ctx.companyId,
      instance.id,
      JSON.stringify(instance.position),
      patch.status ?? null,
      ended,
      reason ?? null,
    ],
  );
  if (patch.status) instance.status = patch.status;
}

/** Walks from a step (or the start) until people must act or the workflow ends. */
async function run(
  ctx: CommandContext,
  instance: InstanceRow,
  def: WorkflowDefinition,
  from: string | null | undefined,
): Promise<void> {
  const a = advance(def, from, evalCtx(instance.context));
  for (const v of a.visited.filter((x) => x.skipped)) {
    await ctx.client.query(
      `insert into workflow.step_run (company_id, instance_id, step_key, status, outcome, completed_at) values ($1,$2,$3,'skipped','skipped',now())`,
      [ctx.companyId, instance.id, v.key],
    );
  }
  for (const eff of a.effects) {
    if (eff.type === 'action' && eff.action)
      await actionHandlers.get(eff.action.command)?.(ctx, instance, eff);
    if (eff.type === 'notification')
      await ctx.emit('workflow.notification', {
        instanceId: instance.id,
        step: eff.key,
        rule: eff.notification?.rule,
      });
    instance.position.history.push(eff.key);
  }
  if (a.looped) throw new CommandError('failed', 'The workflow loops without a person to act');
  if (a.blocking.length === 0) return finish(ctx, instance, 'approved');
  if (a.group) {
    const g = def.steps.find((s) => s.key === a.group)!;
    instance.position.group = {
      key: g.key,
      completion: g.group!.completion,
      n: g.group!.n,
      members: a.blocking,
      done: [],
    };
  }
  for (const key of a.blocking) await enter(ctx, instance, def, key, instance.position);
  await savePosition(ctx, instance);
}

async function finish(
  ctx: CommandContext,
  instance: InstanceRow,
  outcome: 'approved' | 'rejected' | 'cancelled' | 'reversed',
  reason?: string,
): Promise<void> {
  instance.position.active = {};
  delete instance.position.group;
  instance.outcome_reason = reason ?? null;
  await savePosition(ctx, instance, { status: outcome }, reason);
  await ctx.client.query(
    `update workflow.task set status = 'cancelled' where company_id = $1 and instance_id = $2 and status in ('open','claimed','info_requested')`,
    [ctx.companyId, instance.id],
  );
  await ctx.client.query(
    `update workflow.step_run set status = 'cancelled', completed_at = now() where company_id = $1 and instance_id = $2 and status = 'active'`,
    [ctx.companyId, instance.id],
  );
  await ctx.emit(`workflow.${outcome}`, {
    instanceId: instance.id,
    requester: instance.requester_id,
    scenario: instance.scenario_code,
    documentType: instance.document_type,
    documentId: instance.document_id,
  });
  await outcomeHandlers.get(instance.scenario_code)?.[outcome]?.(ctx, instance);
}

/** workflow.submit(scenario, documentId): the module calls this from its own submit command (§4.1 step 1). */
export async function startApproval(ctx: CommandContext, snap: DocumentSnapshot): Promise<InstanceRow> {
  const defs = await loadActiveDefinitions(ctx, snap.scenario);
  const chosen = selectDefinition(defs, snap.docDate, evalCtx(snap));
  if (!chosen) throw new CommandError('failed', `No workflow and no fallback for ${snap.scenario}`);
  const ins = await ctx.client.query<InstanceRow>(
    `insert into workflow.instance (company_id, scenario_code, document_type, document_id, definition_id, version_no, version_hash, requester_id, context, position)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning *`,
    [
      ctx.companyId,
      snap.scenario,
      snap.documentType,
      snap.documentId,
      chosen.id,
      chosen.versionNo,
      chosen.hash,
      snap.requesterId,
      JSON.stringify(snap),
      JSON.stringify({ active: {}, history: [] } satisfies Position),
    ],
  );
  const instance = ins.rows[0]!;
  await ctx.emit('workflow.started', {
    instanceId: instance.id,
    scenario: snap.scenario,
    documentType: snap.documentType,
    documentId: snap.documentId,
  });
  await log(ctx, instance.id, 'submit');
  await run(ctx, instance, chosen.json, null);
  return instance;
}

export interface SimulatedStep {
  key: string;
  type: string;
  name: { en: string; ar: string };
  recipients: Recipient[];
  dueInDays: number | null;
}

/** Dry run on a real record (§4.3 step 3): which workflow would run, every step and the people who would receive tasks. */
export async function simulateApproval(
  ctx: CommandContext,
  snap: DocumentSnapshot,
): Promise<{ definitionId: string; versionNo: number; steps: SimulatedStep[] }> {
  const defs = await loadActiveDefinitions(ctx, snap.scenario);
  const chosen = selectDefinition(defs, snap.docDate, evalCtx(snap));
  if (!chosen) throw new CommandError('failed', `No workflow and no fallback for ${snap.scenario}`);
  const path = simulatePath(chosen.json, evalCtx(snap));
  const steps: SimulatedStep[] = [];
  for (const key of path) {
    const s = chosen.json.steps.find((x) => x.key === key)!;
    const recipients =
      s.type === 'approval'
        ? (await resolveRecipients(ctx, snap, s, snap.scenario, snap.docDate, false)).recipients
        : [];
    steps.push({
      key,
      type: s.type,
      name: s.name,
      recipients,
      dueInDays: s.sla ? Math.max(1, Math.ceil(s.sla.hours / 24)) : null,
    });
  }
  return { definitionId: chosen.id, versionNo: chosen.versionNo, steps };
}

// ---------------------------------------------------------------------------------------------------------------
// Actions of §4.2.
interface TaskRow {
  id: string;
  instance_id: string;
  step_run_id: string;
  step_key: string;
  assignee_user: string | null;
  candidate_group: string | null;
  status: string;
  on_behalf_of: string | null;
}

async function loadTask(
  ctx: CommandContext,
  taskId: string,
): Promise<{ task: TaskRow; instance: InstanceRow; def: WorkflowDefinition; step: Step }> {
  const t = await ctx.client.query<TaskRow>(
    `select * from workflow.task where company_id = $1 and id = $2 for update`,
    [ctx.companyId, taskId],
  );
  const task = t.rows[0];
  if (!task) throw new CommandError('not_found', 'The task does not exist or is not visible');
  const instance = await loadInstance(ctx, task.instance_id);
  const def = await loadVersion(ctx, instance);
  const step = def.steps.find((s) => s.key === task.step_key) ?? {
    key: task.step_key,
    type: 'approval' as const,
    name: { en: task.step_key, ar: task.step_key },
  };
  return { task, instance, def, step };
}

function requireHuman(ctx: CommandContext): void {
  // AI agents may submit and prepare, never approve (§6 rule 3).
  if (ctx.actor.claims.agent_id || ctx.actor.claims.principal_kind === 'agent')
    throw new CommandError('forbidden', 'An AI agent cannot take an approval decision');
}

function ensureOpenForActor(ctx: CommandContext, task: TaskRow, instance: InstanceRow): void {
  if (instance.status !== 'running') throw new CommandError('validation', 'This approval has ended');
  if (!['open', 'claimed'].includes(task.status))
    throw new CommandError('validation', `The task is ${task.status}`);
  if (task.assignee_user !== ctx.actor.userId)
    throw new CommandError('forbidden', 'This task is not assigned to you');
}

async function selfApprovalAllowed(ctx: CommandContext, instance: InstanceRow): Promise<boolean> {
  const { rows } = await ctx.client.query<{ v: string[] | null }>(
    `select core.config_value('workflow.self_approval_scenarios', $1, null) as v`,
    [ctx.companyId],
  );
  return (rows[0]?.v ?? []).includes(instance.scenario_code);
}

async function completeStepIfDone(
  ctx: CommandContext,
  instance: InstanceRow,
  def: WorkflowDefinition,
  step: Step,
  task: TaskRow,
): Promise<void> {
  const tasks = await ctx.client.query<{ id: string; status: string; decision: string | null }>(
    `select id, status, decision from workflow.task where company_id = $1 and step_run_id = $2`,
    [ctx.companyId, task.step_run_id],
  );
  const approved = tasks.rows.filter((t) => t.status === 'done' && t.decision === 'approve').length;
  const adhocOpen = instance.adhoc_steps.some(
    (a) => a.stepRunId === task.step_run_id && tasks.rows.find((t) => t.id === a.taskId)?.status !== 'done',
  );
  const need =
    step.completion === 'all'
      ? tasks.rows.filter((t) => t.status !== 'cancelled').length
      : step.completion === 'n'
        ? (step.n ?? 1)
        : 1;
  if (approved < need || adhocOpen) return;
  await ctx.client.query(
    `update workflow.task set status = 'cancelled' where company_id = $1 and step_run_id = $2 and status in ('open','claimed','info_requested')`,
    [ctx.companyId, task.step_run_id],
  );
  await ctx.client.query(
    `update workflow.step_run set status = 'done', outcome = 'approved', completed_at = now() where company_id = $1 and id = $2`,
    [ctx.companyId, task.step_run_id],
  );
  instance.position.active = Object.fromEntries(
    Object.entries(instance.position.active).filter(([key]) => key !== step.key),
  );
  instance.position.history.push(step.key);

  const g = instance.position.group;
  if (g?.members.includes(step.key)) {
    g.done.push(step.key);
    const needed = g.completion === 'all' ? g.members.length : g.completion === 'any' ? 1 : (g.n ?? 1);
    if (g.done.length < needed) return savePosition(ctx, instance);
    // The group is complete: cancel the members still open and carry on after the group.
    for (const [k, runId] of Object.entries(instance.position.active)) {
      if (!g.members.includes(k)) continue;
      await ctx.client.query(
        `update workflow.task set status = 'cancelled' where company_id = $1 and step_run_id = $2 and status in ('open','claimed')`,
        [ctx.companyId, runId],
      );
      await ctx.client.query(
        `update workflow.step_run set status = 'cancelled', completed_at = now() where company_id = $1 and id = $2`,
        [ctx.companyId, runId],
      );
      instance.position.active = Object.fromEntries(
        Object.entries(instance.position.active).filter(([key]) => key !== k),
      );
    }
    delete instance.position.group;
    const groupStep = def.steps.find((s) => s.key === g.key)!;
    const after = nextOf(def, groupStep);
    if (groupStep.final || after === null) return finish(ctx, instance, 'approved');
    return run(ctx, instance, def, after);
  }
  if (step.final) return finish(ctx, instance, 'approved');
  const nxt = nextOf(def, step);
  if (nxt === null) return finish(ctx, instance, 'approved');
  await run(ctx, instance, def, nxt);
}

export async function approveTask(
  ctx: CommandContext,
  taskId: string,
  comment?: string,
  attachments: unknown[] = [],
): Promise<InstanceRow> {
  requireHuman(ctx);
  const { task, instance, def, step } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  const isRequester =
    instance.requester_id === ctx.actor.userId || instance.context.createdBy === ctx.actor.userId;
  const exception = isRequester && (await selfApprovalAllowed(ctx, instance));
  if (isRequester && !exception) throw new CommandError('forbidden', 'You cannot approve your own request');
  await ctx.client.query(
    `update workflow.task set status = 'done', decision = 'approve', decided_at = now() where company_id = $1 and id = $2`,
    [ctx.companyId, taskId],
  );
  await log(ctx, instance.id, exception ? 'approve_self_exception' : 'approve', {
    taskId,
    comment,
    from: step.key,
    onBehalfOf: task.on_behalf_of,
    attachments,
  });
  await completeStepIfDone(ctx, instance, def, step, task);
  return instance;
}

export async function rejectTask(ctx: CommandContext, taskId: string, reason: string): Promise<InstanceRow> {
  requireHuman(ctx);
  const { task, instance, step } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  if (!(step.allow ?? []).includes('reject'))
    throw new CommandError('validation', 'This step does not allow rejecting');
  if (!reason.trim()) throw new CommandError('validation', 'A reason is required to reject');
  await ctx.client.query(
    `update workflow.task set status = 'done', decision = 'reject', decided_at = now() where company_id = $1 and id = $2`,
    [ctx.companyId, taskId],
  );
  await log(ctx, instance.id, 'reject', {
    taskId,
    comment: reason,
    from: step.key,
    onBehalfOf: task.on_behalf_of,
  });
  await finish(ctx, instance, step.onReject === 'cancel' ? 'cancelled' : 'rejected', reason);
  return instance;
}

export async function returnTask(
  ctx: CommandContext,
  taskId: string,
  note: string,
  toStep?: string,
): Promise<InstanceRow> {
  requireHuman(ctx);
  const { task, instance, def, step } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  if (!(step.allow ?? []).includes('return'))
    throw new CommandError('validation', 'This step does not allow returning');
  if (!note.trim()) throw new CommandError('validation', 'A note is required to return');
  const rule = step.return ?? 'previous';
  const history = instance.position.history;
  const target =
    rule === 'beginning'
      ? (def.entry ?? def.steps[0]!.key)
      : rule === 'chosen'
        ? toStep
        : (history.at(-1) ?? def.entry ?? def.steps[0]!.key);
  if (!target || !def.steps.some((s) => s.key === target))
    throw new CommandError('validation', 'Choose a step to return to');
  await ctx.client.query(
    `update workflow.task set status = 'done', decision = 'return', decided_at = now() where company_id = $1 and id = $2`,
    [ctx.companyId, taskId],
  );
  await ctx.client.query(
    `update workflow.task set status = 'cancelled' where company_id = $1 and instance_id = $2 and status in ('open','claimed','info_requested')`,
    [ctx.companyId, instance.id],
  );
  await ctx.client.query(
    `update workflow.step_run set status = 'cancelled', completed_at = now() where company_id = $1 and instance_id = $2 and status = 'active'`,
    [ctx.companyId, instance.id],
  );
  instance.position.active = {};
  delete instance.position.group;
  await log(ctx, instance.id, 'return', { taskId, comment: note, from: step.key, to: target });
  await ctx.emit('workflow.returned', { instanceId: instance.id, to: target });
  await outcomeHandlers.get(instance.scenario_code)?.returned?.(ctx, instance);
  await run(ctx, instance, def, target);
  return instance;
}

export async function passTask(
  ctx: CommandContext,
  taskId: string,
  toUser: string,
  comment?: string,
): Promise<void> {
  requireHuman(ctx);
  const { task, instance, step } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  if (!(step.allow ?? []).includes('pass'))
    throw new CommandError('validation', 'This step does not allow passing on');
  if (toUser === instance.requester_id)
    throw new CommandError('forbidden', 'A task cannot be passed to the requester');
  await ctx.client.query(`update workflow.task set assignee_user = $3 where company_id = $1 and id = $2`, [
    ctx.companyId,
    taskId,
    toUser,
  ]);
  await log(ctx, instance.id, 'pass', { taskId, comment, from: step.key, to: toUser });
  await ctx.emit('workflow.task.created', {
    taskId,
    instanceId: instance.id,
    assignee: toUser,
    documentType: instance.document_type,
    documentId: instance.document_id,
  });
}

export async function requestInfo(ctx: CommandContext, taskId: string, question: string): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  await ctx.client.query(
    `update workflow.task set status = 'info_requested' where company_id = $1 and id = $2`,
    [ctx.companyId, taskId],
  );
  await log(ctx, instance.id, 'request_info', { taskId, comment: question });
  await ctx.emit('workflow.info.requested', {
    taskId,
    instanceId: instance.id,
    requester: instance.requester_id,
  });
}

/** The requester answers and the task resumes (§4.2). */
export async function provideInfo(ctx: CommandContext, taskId: string, answer: string): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  if (instance.requester_id !== ctx.actor.userId)
    throw new CommandError('forbidden', 'Only the requester answers');
  if (task.status !== 'info_requested') throw new CommandError('validation', 'No information was requested');
  await ctx.client.query(`update workflow.task set status = 'open' where company_id = $1 and id = $2`, [
    ctx.companyId,
    taskId,
  ]);
  await log(ctx, instance.id, 'provide_info', { taskId, comment: answer });
}

export async function claimTask(ctx: CommandContext, taskId: string): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  if (task.assignee_user || !task.candidate_group)
    throw new CommandError('validation', 'Only a group task can be claimed');
  if (instance.status !== 'running') throw new CommandError('validation', 'This approval has ended');
  if (instance.requester_id === ctx.actor.userId)
    throw new CommandError('forbidden', 'You cannot claim a task on your own request');
  const ok = await ctx.client.query<{ ok: boolean }>(
    `select (core.has_permission($1, 'workflow.instance.administer')
             or exists (select 1 from core.membership m join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id
                        join core.role r on r.company_id = mr.company_id and r.id = mr.role_id
                        where m.company_id = $1 and m.user_id = auth.uid() and r.code = $2)) as ok`,
    [ctx.companyId, task.candidate_group],
  );
  if (!ok.rows[0]!.ok) throw new CommandError('forbidden', 'You are not in this group');
  await ctx.client.query(
    `update workflow.task set assignee_user = $3, status = 'claimed' where company_id = $1 and id = $2`,
    [ctx.companyId, taskId, ctx.actor.userId],
  );
  await log(ctx, instance.id, 'claim', { taskId });
}

export async function releaseTask(ctx: CommandContext, taskId: string): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  if (task.status !== 'claimed' || task.assignee_user !== ctx.actor.userId)
    throw new CommandError('validation', 'You have not claimed this task');
  await ctx.client.query(
    `update workflow.task set assignee_user = null, status = 'open' where company_id = $1 and id = $2`,
    [ctx.companyId, taskId],
  );
  await log(ctx, instance.id, 'release', { taskId });
}

export async function snoozeTask(ctx: CommandContext, taskId: string, until: string): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  ensureOpenForActor(ctx, task, instance);
  await ctx.client.query(`update workflow.task set snoozed_until = $3 where company_id = $1 and id = $2`, [
    ctx.companyId,
    taskId,
    until,
  ]);
  await log(ctx, instance.id, 'snooze', { taskId, comment: until });
}

/** Reassigns a pending task to someone else (needs the administer permission). */
export async function swapTask(
  ctx: CommandContext,
  taskId: string,
  toUser: string,
  comment?: string,
): Promise<void> {
  const { task, instance } = await loadTask(ctx, taskId);
  if (instance.status !== 'running' || !['open', 'claimed'].includes(task.status))
    throw new CommandError('validation', 'Only a pending task can be swapped');
  if (toUser === instance.requester_id)
    throw new CommandError('forbidden', 'A task cannot go to the requester');
  await ctx.client.query(
    `update workflow.task set assignee_user = $3, candidate_group = null, status = 'open' where company_id = $1 and id = $2`,
    [ctx.companyId, taskId, toUser],
  );
  await log(ctx, instance.id, 'swap', { taskId, comment, from: task.assignee_user, to: toUser });
}

export async function recallInstance(ctx: CommandContext, instanceId: string): Promise<void> {
  const instance = await loadInstance(ctx, instanceId);
  if (instance.requester_id !== ctx.actor.userId)
    throw new CommandError('forbidden', 'Only the requester can recall');
  if (instance.status !== 'running') throw new CommandError('validation', 'This approval has ended');
  const d = await ctx.client.query(
    `select 1 from workflow.task where company_id = $1 and instance_id = $2 and decision is not null limit 1`,
    [ctx.companyId, instanceId],
  );
  if (d.rows[0]) throw new CommandError('validation', 'A recall is possible only before the first decision');
  await log(ctx, instance.id, 'recall');
  await finish(ctx, instance, 'cancelled', 'recalled');
  await ctx.emit('workflow.recalled', { instanceId });
}

/** Cancels an approval already given; the step returns to pending (§4.2). */
export async function revokeApproval(
  ctx: CommandContext,
  instanceId: string,
  comment?: string,
): Promise<void> {
  const instance = await loadInstance(ctx, instanceId);
  if (instance.status !== 'running')
    throw new CommandError('validation', 'Only a running approval can be revoked');
  const last = await ctx.client.query<{ id: string; step_run_id: string; step_key: string }>(
    `select id, step_run_id, step_key from workflow.task where company_id = $1 and instance_id = $2 and decision = 'approve' and assignee_user = $3
     order by decided_at desc limit 1`,
    [ctx.companyId, instanceId, ctx.actor.userId],
  );
  const t = last.rows[0];
  if (!t) throw new CommandError('validation', 'You have no approval on this document to revoke');
  await ctx.client.query(
    `update workflow.task set status = 'cancelled' where company_id = $1 and instance_id = $2 and status in ('open','claimed')`,
    [ctx.companyId, instanceId],
  );
  await ctx.client.query(
    `update workflow.step_run set status = 'cancelled', completed_at = now() where company_id = $1 and instance_id = $2 and status = 'active'`,
    [ctx.companyId, instanceId],
  );
  await ctx.client.query(
    `update workflow.task set status = 'open', decision = null, decided_at = null where company_id = $1 and id = $2`,
    [ctx.companyId, t.id],
  );
  await ctx.client.query(
    `update workflow.step_run set status = 'active', outcome = null, completed_at = null where company_id = $1 and id = $2`,
    [ctx.companyId, t.step_run_id],
  );
  instance.position = {
    active: { [t.step_key]: t.step_run_id },
    history: instance.position.history.filter((k) => k !== t.step_key),
  };
  await savePosition(ctx, instance);
  await log(ctx, instance.id, 'revoke', { taskId: t.id, comment, from: t.step_key });
  await ctx.emit('workflow.revoked', { instanceId });
}

/** Undoes a completed approval and its effects, by the module's reversing commands (never by deleting) (§4.2). */
export async function reverseApproval(
  ctx: CommandContext,
  instanceId: string,
  reason: string,
): Promise<void> {
  const instance = await loadInstance(ctx, instanceId);
  if (instance.status !== 'approved')
    throw new CommandError('validation', 'Only an approved document can be reversed');
  if (!reason.trim()) throw new CommandError('validation', 'A reason is required');
  await log(ctx, instance.id, 'reverse', { comment: reason });
  await finish(ctx, instance, 'reversed', reason);
}

/** An extra approver on this document only, within authority (§4.2). */
export async function addAdhocApprover(
  ctx: CommandContext,
  instanceId: string,
  userId: string,
  comment?: string,
): Promise<void> {
  const instance = await loadInstance(ctx, instanceId);
  if (instance.status !== 'running') throw new CommandError('validation', 'This approval has ended');
  if (userId === instance.requester_id)
    throw new CommandError('forbidden', 'The requester cannot be an approver');
  const key = Object.keys(instance.position.active)[0];
  const runId = key ? instance.position.active[key] : undefined;
  if (!key || !runId) throw new CommandError('validation', 'There is no current step');
  const t = await ctx.client.query<{ id: string }>(
    `insert into workflow.task (company_id, instance_id, step_run_id, step_key, assignee_user, title_en, title_ar) values ($1,$2,$3,$4,$5,$6,$7) returning id`,
    [
      ctx.companyId,
      instanceId,
      runId,
      key,
      userId,
      instance.context.title?.en ?? '',
      instance.context.title?.ar ?? '',
    ],
  );
  instance.adhoc_steps.push({ taskId: t.rows[0]!.id, stepRunId: runId });
  await ctx.client.query(`update workflow.instance set adhoc_steps = $3 where company_id = $1 and id = $2`, [
    ctx.companyId,
    instanceId,
    JSON.stringify(instance.adhoc_steps),
  ]);
  await log(ctx, instanceId, 'add_step', { comment, to: userId });
  await ctx.emit('workflow.task.created', {
    taskId: t.rows[0]!.id,
    instanceId,
    assignee: userId,
    documentType: instance.document_type,
    documentId: instance.document_id,
  });
}

/** Reminders and escalations on business days (§6 rule 5). Run by the job service as a command. */
export async function processSla(
  ctx: CommandContext,
  now: Date = new Date(),
): Promise<{ reminded: number; escalated: number }> {
  const { rows } = await ctx.client.query<{
    id: string;
    instance_id: string;
    step_key: string;
    due_at: string;
    assignee_user: string | null;
  }>(
    `select t.id, t.instance_id, t.step_key, t.due_at, t.assignee_user from workflow.task t
      where t.company_id = $1 and t.status in ('open','claimed') and t.due_at is not null and t.due_at < $2 for update`,
    [ctx.companyId, now.toISOString()],
  );
  let reminded = 0;
  let escalated = 0;
  for (const t of rows) {
    const instance = await loadInstance(ctx, t.instance_id, false);
    if (instance.status !== 'running') continue;
    const def = await loadVersion(ctx, instance);
    const step = def.steps.find((s) => s.key === t.step_key);
    const prior = await ctx.client.query<{ action: string }>(
      `select action from workflow.action_log where company_id = $1 and task_id = $2 and action in ('sla_reminder','sla_escalated')`,
      [ctx.companyId, t.id],
    );
    const did = new Set(prior.rows.map((p) => p.action));
    if (!did.has('sla_reminder')) {
      await log(ctx, instance.id, 'sla_reminder', { taskId: t.id, from: t.step_key });
      await ctx.emit('workflow.sla.breached', {
        taskId: t.id,
        instanceId: instance.id,
        assignee: t.assignee_user,
        documentType: instance.document_type,
        documentId: instance.document_id,
      });
      reminded += 1;
    }
    const esc = step?.sla?.then?.find((x) => x.escalate);
    const hoursLate = (now.getTime() - new Date(t.due_at).getTime()) / 3_600_000;
    if (esc && !did.has('sla_escalated') && hoursLate >= (esc.after ?? 0)) {
      await ctx.client.query(
        `update workflow.task set assignee_user = null, candidate_group = 'workflow_admins', status = 'open' where company_id = $1 and id = $2`,
        [ctx.companyId, t.id],
      );
      await log(ctx, instance.id, 'sla_escalated', { taskId: t.id, from: t.step_key, to: 'workflow_admins' });
      escalated += 1;
    }
  }
  return { reminded, escalated };
}
