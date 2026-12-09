import { CommandError, defineCommand } from '@algonova/kernel';
import type pg from 'pg';
import { z } from 'zod';
import {
  addAdhocApprover,
  approveTask,
  claimTask,
  hashDefinition,
  loadInstance,
  passTask,
  processSla,
  provideInfo,
  recallInstance,
  registerOutcomeHandlers,
  rejectTask,
  releaseTask,
  requestInfo,
  returnTask,
  reverseApproval,
  revokeApproval,
  snoozeTask,
  startApproval,
  swapTask,
} from './engine';
import { validateDefinition } from './interpreter';
import { getScenario } from './scenarios';
import type { WorkflowDefinition } from './types';

const id = z.string().uuid();
const text = z.string().trim();

// Every action of workflow-engine.md §4.2 is a command: validated, permission-checked, idempotent and audited.
export const approveTaskCommand = defineCommand({
  name: 'workflow.task.approve',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, comment: text.optional() }),
  async handler(ctx, i) {
    const inst = await approveTask(ctx, i.taskId, i.comment);
    return { instanceId: inst.id, status: inst.status };
  },
});
export const rejectTaskCommand = defineCommand({
  name: 'workflow.task.reject',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, reason: text.min(1) }),
  async handler(ctx, i) {
    const inst = await rejectTask(ctx, i.taskId, i.reason);
    return { instanceId: inst.id, status: inst.status };
  },
});
export const returnTaskCommand = defineCommand({
  name: 'workflow.task.return',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, note: text.min(1), toStep: z.string().optional() }),
  async handler(ctx, i) {
    const inst = await returnTask(ctx, i.taskId, i.note, i.toStep);
    return { instanceId: inst.id, status: inst.status };
  },
});
export const passTaskCommand = defineCommand({
  name: 'workflow.task.pass',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, toUser: id, comment: text.optional() }),
  async handler(ctx, i) {
    await passTask(ctx, i.taskId, i.toUser, i.comment);
    return { ok: true };
  },
});
export const requestInfoCommand = defineCommand({
  name: 'workflow.task.request_info',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, question: text.min(1) }),
  async handler(ctx, i) {
    await requestInfo(ctx, i.taskId, i.question);
    return { ok: true };
  },
});
export const provideInfoCommand = defineCommand({
  name: 'workflow.task.provide_info',
  permission: 'workflow.instance.edit',
  schema: z.object({ taskId: id, answer: text.min(1) }),
  async handler(ctx, i) {
    await provideInfo(ctx, i.taskId, i.answer);
    return { ok: true };
  },
});
export const claimTaskCommand = defineCommand({
  name: 'workflow.task.claim',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id }),
  async handler(ctx, i) {
    await claimTask(ctx, i.taskId);
    return { ok: true };
  },
});
export const releaseTaskCommand = defineCommand({
  name: 'workflow.task.release',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id }),
  async handler(ctx, i) {
    await releaseTask(ctx, i.taskId);
    return { ok: true };
  },
});
export const snoozeTaskCommand = defineCommand({
  name: 'workflow.task.snooze',
  permission: 'workflow.task.act',
  schema: z.object({ taskId: id, until: z.string().min(10) }),
  async handler(ctx, i) {
    await snoozeTask(ctx, i.taskId, i.until);
    return { ok: true };
  },
});
export const swapTaskCommand = defineCommand({
  name: 'workflow.task.swap',
  permission: 'workflow.instance.administer',
  schema: z.object({ taskId: id, toUser: id, comment: text.optional() }),
  async handler(ctx, i) {
    await swapTask(ctx, i.taskId, i.toUser, i.comment);
    return { ok: true };
  },
});
export const recallCommand = defineCommand({
  name: 'workflow.instance.recall',
  permission: 'workflow.instance.edit',
  schema: z.object({ instanceId: id }),
  async handler(ctx, i) {
    await recallInstance(ctx, i.instanceId);
    return { ok: true };
  },
});
export const revokeCommand = defineCommand({
  name: 'workflow.instance.revoke',
  permission: 'workflow.task.act',
  schema: z.object({ instanceId: id, comment: text.optional() }),
  async handler(ctx, i) {
    await revokeApproval(ctx, i.instanceId, i.comment);
    return { ok: true };
  },
});
export const reverseCommand = defineCommand({
  name: 'workflow.instance.reverse',
  permission: 'workflow.instance.administer',
  schema: z.object({ instanceId: id, reason: text.min(1) }),
  async handler(ctx, i) {
    await reverseApproval(ctx, i.instanceId, i.reason);
    return { ok: true };
  },
});
export const addStepCommand = defineCommand({
  name: 'workflow.instance.add_step',
  permission: 'workflow.task.act',
  schema: z.object({ instanceId: id, userId: id, comment: text.optional() }),
  async handler(ctx, i) {
    await addAdhocApprover(ctx, i.instanceId, i.userId, i.comment);
    return { ok: true };
  },
});
export const runSlaCommand = defineCommand({
  name: 'workflow.sla.run',
  permission: 'workflow.instance.administer',
  schema: z.object({ now: z.string().optional() }),
  async handler(ctx, i) {
    return processSla(ctx, i.now ? new Date(i.now) : new Date());
  },
});

/** Delegation: any user their own, an administrator for others (§4.2). */
export const createSubstitution = defineCommand({
  name: 'workflow.substitution.create',
  permission: 'workflow.substitution.create',
  schema: z.object({
    userId: id.optional(),
    deputyId: id,
    from: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    to: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    scenarios: z.array(z.string()).optional(),
    kind: z.enum(['planned', 'unplanned']).default('planned'),
  }),
  async handler(ctx, i) {
    const user = i.userId ?? ctx.actor.userId;
    if (user !== ctx.actor.userId) {
      const ok = await ctx.client.query<{ ok: boolean }>(
        `select core.has_permission($1, 'workflow.instance.administer') as ok`,
        [ctx.companyId],
      );
      if (!ok.rows[0]!.ok)
        throw new CommandError('forbidden', 'Only an administrator sets a substitution for someone else');
    }
    if (user === i.deputyId) throw new CommandError('validation', 'A person cannot be their own deputy');
    const r = await ctx.client.query<{ id: string }>(
      `insert into workflow.substitution (company_id, user_id, deputy_id, from_date, to_date, scenarios, kind) values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [ctx.companyId, user, i.deputyId, i.from, i.to, i.scenarios ?? null, i.kind],
    );
    return { id: r.rows[0]!.id };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Governance (§4.3): a workflow change is itself a document of the scenario "Workflow change". The approval is bound to
// the definition's hash and expires; any later edit needs a new approval.
const bilingual = z.object({ en: text.min(1), ar: text.min(1) });

export const saveWorkflowDraft = defineCommand({
  name: 'workflow.definition.save_draft',
  permission: 'workflow.definition.edit',
  schema: z.object({
    definitionId: id.optional(),
    scenario: z.string(),
    name: bilingual,
    orderNo: z.number().int().default(100),
    validFrom: z.string().optional(),
    validTo: z.string().optional(),
    definition: z.custom<WorkflowDefinition>(),
  }),
  async handler(ctx, i) {
    const scenario = getScenario(i.scenario);
    if (!scenario) throw new CommandError('validation', `Unknown scenario ${i.scenario}`);
    const issues = validateDefinition(i.definition, scenario).filter((x) => x.rule !== 'needs_mapping');
    if (issues.length) throw new CommandError('validation', issues.map((x) => x.message).join('; '), issues);
    const draft = { json: i.definition, hash: hashDefinition(i.definition) };
    if (i.definitionId) {
      const cur = await ctx.client.query<{ is_read_only: boolean }>(
        `select is_read_only from workflow.definition where company_id=$1 and id=$2`,
        [ctx.companyId, i.definitionId],
      );
      if (!cur.rows[0]) throw new CommandError('not_found', 'Unknown workflow');
      if (cur.rows[0].is_read_only)
        throw new CommandError('forbidden', 'This workflow is read-only; copy it first');
      // Any edit clears an earlier approval (workflow-engine.md §4.3 step 4).
      await ctx.client.query(
        `update workflow.definition set name_en=$3, name_ar=$4, order_no=$5, valid_from=$6, valid_to=$7, draft_json=$8 where company_id=$1 and id=$2`,
        [
          ctx.companyId,
          i.definitionId,
          i.name.en,
          i.name.ar,
          i.orderNo,
          i.validFrom ?? null,
          i.validTo ?? null,
          JSON.stringify(draft),
        ],
      );
      return { definitionId: i.definitionId, hash: draft.hash };
    }
    const r = await ctx.client.query<{ id: string }>(
      `insert into workflow.definition (company_id, scenario_code, name_en, name_ar, order_no, valid_from, valid_to, draft_json)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.scenario,
        i.name.en,
        i.name.ar,
        i.orderNo,
        i.validFrom ?? null,
        i.validTo ?? null,
        JSON.stringify(draft),
      ],
    );
    return { definitionId: r.rows[0]!.id, hash: draft.hash };
  },
});

export const submitWorkflowChange = defineCommand({
  name: 'workflow.definition.submit_change',
  permission: 'workflow.definition.edit',
  schema: z.object({ definitionId: id }),
  async handler(ctx, i) {
    const d = await ctx.client.query<{
      draft_json: { json: WorkflowDefinition; hash: string } | null;
      name_en: string;
      name_ar: string;
      scenario_code: string;
    }>(
      `select draft_json, name_en, name_ar, scenario_code from workflow.definition where company_id=$1 and id=$2 for update`,
      [ctx.companyId, i.definitionId],
    );
    const row = d.rows[0];
    if (!row?.draft_json) throw new CommandError('validation', 'There is no draft to submit');
    await ctx.client.query(
      `update workflow.definition set status = 'in_review' where company_id=$1 and id=$2`,
      [ctx.companyId, i.definitionId],
    );
    const inst = await startApproval(ctx, {
      scenario: 'workflow.change',
      documentType: 'workflow.definition',
      documentId: i.definitionId,
      fields: { scenario: row.scenario_code, hash: row.draft_json.hash },
      docDate: (await ctx.client.query<{ d: string }>('select core.business_date()::text as d')).rows[0]!.d,
      requesterId: ctx.actor.userId,
      title: { en: `Workflow change: ${row.name_en}`, ar: `تغيير مسار عمل: ${row.name_ar}` },
    });
    return { instanceId: inst.id };
  },
});

export const publishWorkflow = defineCommand({
  name: 'workflow.definition.publish',
  permission: 'workflow.definition.publish',
  schema: z.object({ definitionId: id, upgradeRunning: z.boolean().default(false) }),
  async handler(ctx, i) {
    const d = await ctx.client.query<{
      draft_json: {
        json: WorkflowDefinition;
        hash: string;
        approval?: { hash: string; by: string | null; expires: string };
      } | null;
      scenario_code: string;
      current_version: number | null;
    }>(
      `select draft_json, scenario_code, current_version from workflow.definition where company_id=$1 and id=$2 for update`,
      [ctx.companyId, i.definitionId],
    );
    const row = d.rows[0];
    if (!row?.draft_json) throw new CommandError('validation', 'There is no draft to publish');
    const { json, hash, approval } = row.draft_json;
    if (!approval || approval.hash !== hash)
      throw new CommandError(
        'forbidden',
        'This version is not approved: a workflow change needs approval of this exact definition',
      );
    if (new Date(approval.expires).getTime() < Date.now())
      throw new CommandError('forbidden', 'The approval has expired; submit the change again');
    const scenario = getScenario(row.scenario_code);
    const issues = validateDefinition(json, scenario).filter((x) => x.rule !== 'needs_mapping');
    if (issues.length) throw new CommandError('validation', issues.map((x) => x.message).join('; '));
    const versionNo = (row.current_version ?? 0) + 1;
    await ctx.client.query(
      `insert into workflow.version (company_id, definition_id, version_no, definition_json, hash, published_by, approved_by, approval_expires_at)
       values ($1,$2,$3,$4,$5,auth.uid(),$6,$7)`,
      [ctx.companyId, i.definitionId, versionNo, JSON.stringify(json), hash, approval.by, approval.expires],
    );
    await ctx.client.query(
      `update workflow.definition set current_version = $3, status = 'active', draft_json = null where company_id=$1 and id=$2`,
      [ctx.companyId, i.definitionId, versionNo],
    );
    // Running instances finish on their own version; upgrading them is off by default (decision 3) and not built yet.
    return { versionNo };
  },
});

// A workflow change is approved like any document: when the approval ends well, the draft carries the approval of its hash.
registerOutcomeHandlers('workflow.change', {
  async approved(ctx, instance) {
    const hash = (instance.context.fields as { hash?: string }).hash;
    const by = await ctx.client.query<{ by_user: string }>(
      `select by_user from workflow.action_log where company_id=$1 and instance_id=$2 and action = 'approve' order by at desc limit 1`,
      [ctx.companyId, instance.id],
    );
    await ctx.client.query(
      `update workflow.definition set draft_json = jsonb_set(draft_json, '{approval}', $3::jsonb), status = 'inactive'
        where company_id=$1 and id=$2 and draft_json ->> 'hash' = $4`,
      [
        ctx.companyId,
        instance.document_id,
        JSON.stringify({
          hash,
          by: by.rows[0]?.by_user ?? null,
          expires: new Date(Date.now() + 7 * 86_400_000).toISOString(),
        }),
        hash,
      ],
    );
  },
  async rejected(ctx, instance) {
    await ctx.client.query(`update workflow.definition set status = 'draft' where company_id=$1 and id=$2`, [
      ctx.companyId,
      instance.document_id,
    ]);
  },
  async cancelled(ctx, instance) {
    await ctx.client.query(`update workflow.definition set status = 'draft' where company_id=$1 and id=$2`, [
      ctx.companyId,
      instance.document_id,
    ]);
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Sync and provisioning (administrator connection; the application never writes global tables).
import { allScenarios } from './scenarios';

export async function syncScenarios(admin: pg.Pool): Promise<void> {
  for (const s of allScenarios()) {
    await admin.query(
      `insert into workflow.scenario (code, module, name_en, name_ar, version, document_type, condition_fields, recipient_rules, editable_fields, actions, events, predelivered)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)
       on conflict (code) do update set module=excluded.module, name_en=excluded.name_en, name_ar=excluded.name_ar, version=excluded.version,
         document_type=excluded.document_type, condition_fields=excluded.condition_fields, recipient_rules=excluded.recipient_rules,
         editable_fields=excluded.editable_fields, actions=excluded.actions, events=excluded.events, predelivered=excluded.predelivered, synced_at=now()`,
      [
        s.code,
        s.module,
        s.name.en,
        s.name.ar,
        s.version ?? 1,
        s.documentType,
        JSON.stringify(s.conditionFields),
        JSON.stringify(s.recipientRules),
        JSON.stringify(s.editableFields),
        JSON.stringify(s.actions),
        JSON.stringify(s.events),
        JSON.stringify(s.predelivered),
      ],
    );
  }
}

/** Creates the pre-delivered workflows of every scenario for a company, once (read-only templates; companies copy them). */
export async function provisionPredelivered(admin: pg.Pool, companyId: string): Promise<number> {
  let n = 0;
  for (const s of allScenarios()) {
    for (const p of s.predelivered) {
      const exists = await admin.query(
        `select 1 from workflow.definition where company_id=$1 and scenario_code=$2 and name_en=$3`,
        [companyId, s.code, p.name.en],
      );
      if (exists.rows[0]) continue;
      const d = await admin.query<{ id: string }>(
        `insert into workflow.definition (company_id, scenario_code, name_en, name_ar, order_no, status, valid_from, valid_to, is_predelivered, is_fallback, is_read_only, current_version, source)
         values ($1,$2,$3,$4,$5,'active',$6,$7,true,$8,true,1,'seed') returning id`,
        [
          companyId,
          s.code,
          p.name.en,
          p.name.ar,
          p.order,
          p.validFrom ?? null,
          p.validTo ?? null,
          !!p.fallback,
        ],
      );
      await admin.query(
        `insert into workflow.version (company_id, definition_id, version_no, definition_json, hash, source) values ($1,$2,1,$3,$4,'seed')`,
        [companyId, d.rows[0]!.id, JSON.stringify(p.definition), hashDefinition(p.definition)],
      );
      n += 1;
    }
  }
  return n;
}

export { loadInstance };
