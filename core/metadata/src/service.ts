import { evaluate, parse, toValue, type Env, type Value } from '@algonova/expression';
import {
  CommandError,
  defineCommand,
  getPool,
  withActor,
  type Actor,
  type CommandContext,
} from '@algonova/kernel';
import { getScenario, registerOutcomeHandlers, startApproval, defineScenario } from '@algonova/workflow';
import type pg from 'pg';
import { z } from 'zod';
import { applyChanges, hashChanges, validateChangeSet, type Issue } from './changeset';
import { registry } from './define';
import { resolveScreen, zodFromResolved, type Language, type ResolvedScreen, type Scope } from './resolve';
import type {
  Change,
  CompanyLayer,
  EntityDef,
  EntityLayer,
  FieldActionDef,
  FieldDef,
  RuleDef,
} from './types';

// ---------------------------------------------------------------------------------------------------------------
// Sync of the system layer into `meta` (administrator connection; the application never writes global tables).
export async function syncSystemDefinitions(admin: pg.Pool): Promise<void> {
  for (const e of registry.entities.values()) {
    await admin.query(
      `insert into meta.entity (key, module, table_name, label_en, label_ar, plural_en, plural_ar, status_field, numbering_series, scenario, extendable, search_fields, definition)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)
       on conflict (key) do update set module=excluded.module, table_name=excluded.table_name, label_en=excluded.label_en, label_ar=excluded.label_ar,
         plural_en=excluded.plural_en, plural_ar=excluded.plural_ar, status_field=excluded.status_field, numbering_series=excluded.numbering_series,
         scenario=excluded.scenario, extendable=excluded.extendable, search_fields=excluded.search_fields, definition=excluded.definition, synced_at=now()`,
      [
        e.key,
        e.module,
        e.table,
        e.label.en,
        e.label.ar,
        e.plural.en,
        e.plural.ar,
        e.statusField ?? null,
        e.numbering ?? null,
        e.scenario ?? null,
        !!e.extendable,
        e.searchFields ?? [],
        JSON.stringify(e),
      ],
    );
  }
  for (const s of registry.screens.values()) {
    await admin.query(
      `insert into meta.screen (key, entity_key, page_type, group_capable, definition) values ($1,$2,$3,$4,$5)
       on conflict (key) do update set entity_key=excluded.entity_key, page_type=excluded.page_type, group_capable=excluded.group_capable, definition=excluded.definition, synced_at=now()`,
      [s.key, s.entity, s.pageType, !!s.groupCapable, JSON.stringify(s)],
    );
  }
  for (const v of registry.valueLists.values()) {
    await admin.query(
      `insert into meta.value_list (key, extendable, values) values ($1,$2,$3) on conflict (key) do update set extendable=excluded.extendable, values=excluded.values`,
      [v.key, !!v.extendable, JSON.stringify(v.values)],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// The company layer (§4.3, §5.5): the latest published snapshot.
export async function loadLayer(
  client: Pick<CommandContext['client'], 'query'>,
  companyId: string,
): Promise<{ versionNo: number; layer: CompanyLayer }> {
  const { rows } = await client.query<{ version_no: number; snapshot: CompanyLayer }>(
    `select version_no, snapshot from meta.layer_version where company_id = $1 and active order by version_no desc limit 1`,
    [companyId],
  );
  return rows[0] ? { versionNo: rows[0].version_no, layer: rows[0].snapshot } : { versionNo: 0, layer: {} };
}

function entityOrThrow(key: string): EntityDef {
  const e = registry.entities.get(key);
  if (!e) throw new CommandError('validation', `Unknown entity ${key}`);
  return e;
}

/** Fields a workflow of the entity's scenario tests: these cannot be hidden (§6 rule 1). */
function workflowFields(entity: EntityDef): Set<string> {
  const s = entity.scenario ? getScenario(entity.scenario) : undefined;
  return new Set(s?.conditionFields ?? []);
}
function extendableLists(): Set<string> {
  return new Set([...registry.valueLists.values()].filter((v) => v.extendable).map((v) => v.key));
}

export function validateForEntity(
  entityKey: string,
  current: EntityLayer | undefined,
  changes: Change[],
): Issue[] {
  const entity = entityOrThrow(entityKey);
  return validateChangeSet(entity, current, changes, {
    usedByWorkflow: workflowFields(entity),
    valueLists: extendableLists(),
  });
}

// Screen changes are approved through the workflow engine like any document (screen-engine.md §4.3 step 4).
defineScenario({
  code: 'meta.screen_change',
  module: 'meta',
  name: { en: 'Screen change', ar: 'تغيير الشاشات' },
  documentType: 'meta.change_set',
  conditionFields: ['entity', 'hash'],
  recipientRules: ['role', 'user', 'group'],
  editableFields: [],
  actions: [],
  events: ['workflow.approved', 'workflow.rejected'],
  predelivered: [
    {
      key: 'screen_change_default',
      name: { en: 'Screen change: administrator approval', ar: 'تغيير الشاشات: اعتماد مدير الشركة' },
      order: 999,
      fallback: true,
      definition: {
        steps: [
          {
            key: 'approve',
            type: 'approval',
            name: { en: 'Company administrator', ar: 'مدير الشركة' },
            recipients: [{ rule: 'role', role: 'company_administrator' }],
            allow: ['reject'],
            final: true,
          },
        ],
      },
    },
  ],
});

registerOutcomeHandlers('meta.screen_change', {
  async approved(ctx, instance) {
    const by = await ctx.client.query<{ by_user: string }>(
      `select by_user from workflow.action_log where company_id=$1 and instance_id=$2 and action='approve' order by at desc limit 1`,
      [ctx.companyId, instance.id],
    );
    const hash = (instance.context.fields as { hash?: string }).hash;
    await ctx.client.query(
      `update meta.change_set set status='approved', approved_by=$3, approved_at=now(), approved_hash=$4 where company_id=$1 and id=$2 and hash = $4`,
      [ctx.companyId, instance.document_id, by.rows[0]?.by_user ?? null, hash],
    );
  },
  async rejected(ctx, instance) {
    await ctx.client.query(`update meta.change_set set status='rejected' where company_id=$1 and id=$2`, [
      ctx.companyId,
      instance.document_id,
    ]);
  },
  async cancelled(ctx, instance) {
    await ctx.client.query(`update meta.change_set set status='draft' where company_id=$1 and id=$2`, [
      ctx.companyId,
      instance.document_id,
    ]);
  },
});

const changeSchema = z.custom<Change>(
  (v) => typeof v === 'object' && v !== null && typeof (v as { kind?: unknown }).kind === 'string',
);

export const saveChangeSetDraft = defineCommand({
  name: 'meta.change_set.save_draft',
  permission: 'meta.change_set.create',
  schema: z.object({
    entityKey: z.string(),
    title: z.string().default(''),
    changes: z.array(changeSchema).min(1),
  }),
  async handler(ctx, i) {
    entityOrThrow(i.entityKey);
    const hash = hashChanges(i.entityKey, i.changes);
    const existing = await ctx.client.query<{ id: string }>(
      `select id from meta.change_set where company_id=$1 and entity_key=$2 and status='draft' and active for update`,
      [ctx.companyId, i.entityKey],
    );
    let id: string;
    if (existing.rows[0]) {
      id = existing.rows[0].id;
      // Any edit changes the hash, so an earlier approval can never carry over.
      await ctx.client.query(
        `update meta.change_set set title=$3, changes=$4, hash=$5 where company_id=$1 and id=$2`,
        [ctx.companyId, id, i.title, JSON.stringify(i.changes), hash],
      );
    } else {
      const r = await ctx.client.query<{ id: string }>(
        `insert into meta.change_set (company_id, entity_key, title, changes, hash) values ($1,$2,$3,$4,$5) returning id`,
        [ctx.companyId, i.entityKey, i.title, JSON.stringify(i.changes), hash],
      );
      id = r.rows[0]!.id;
    }
    const { layer } = await loadLayer(ctx.client, ctx.companyId);
    return { id, hash, issues: validateForEntity(i.entityKey, layer[i.entityKey], i.changes) };
  },
});

export const submitChangeSet = defineCommand({
  name: 'meta.change_set.submit',
  permission: 'meta.change_set.edit',
  schema: z.object({ changeSetId: z.string().uuid() }),
  async handler(ctx, i) {
    const cs = await ctx.client.query<{
      entity_key: string;
      changes: Change[];
      hash: string;
      status: string;
    }>(
      `select entity_key, changes, hash, status from meta.change_set where company_id=$1 and id=$2 for update`,
      [ctx.companyId, i.changeSetId],
    );
    const row = cs.rows[0];
    if (!row) throw new CommandError('not_found', 'Unknown change set');
    if (row.status !== 'draft')
      throw new CommandError('validation', `A ${row.status} change set cannot be submitted`);
    const { layer } = await loadLayer(ctx.client, ctx.companyId);
    const issues = validateForEntity(row.entity_key, layer[row.entity_key], row.changes);
    if (issues.length) throw new CommandError('validation', issues.map((x) => x.message).join('; '), issues);
    const inst = await startApproval(ctx, {
      scenario: 'meta.screen_change',
      documentType: 'meta.change_set',
      documentId: i.changeSetId,
      fields: { entity: row.entity_key, hash: row.hash },
      docDate: (await ctx.client.query<{ d: string }>('select core.business_date()::text as d')).rows[0]!.d,
      requesterId: ctx.actor.userId,
      title: { en: `Screen change: ${row.entity_key}`, ar: `تغيير الشاشات: ${row.entity_key}` },
    });
    await ctx.client.query(
      `update meta.change_set set status='in_approval', submitted_by=auth.uid(), submitted_at=now(), workflow_instance_id=$3 where company_id=$1 and id=$2`,
      [ctx.companyId, i.changeSetId, inst.id],
    );
    await ctx.emit('meta.change_set.submitted', { changeSetId: i.changeSetId, entity: row.entity_key });
    return { instanceId: inst.id };
  },
});

async function publishSnapshot(
  ctx: CommandContext,
  snapshot: CompanyLayer,
  changeSetId: string | null,
  rolledBackTo: number | null,
): Promise<number> {
  const cur = await ctx.client.query<{ n: number }>(
    `select coalesce(max(version_no), 0) as n from meta.layer_version where company_id=$1`,
    [ctx.companyId],
  );
  const versionNo = cur.rows[0]!.n + 1;
  await ctx.client.query(
    `insert into meta.layer_version (company_id, version_no, change_set_id, snapshot, published_by, rolled_back_to) values ($1,$2,$3,$4,auth.uid(),$5)`,
    [ctx.companyId, versionNo, changeSetId, JSON.stringify(snapshot), rolledBackTo],
  );
  // Custom fields are never dropped: one that the snapshot no longer holds, or holds archived, is archived and its values stay.
  const present = new Set<string>();
  for (const [entityKey, l] of Object.entries(snapshot)) {
    for (const [code, f] of Object.entries(l.customFields)) {
      present.add(`${entityKey}.${code}`);
      await ctx.client.query(
        `insert into meta.custom_field (company_id, entity_key, code, type, label_en, label_ar, help_en, help_ar, required, searchable, archived, definition, added_in_version, archived_in_version)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13, case when $11 then $13::integer end)
         on conflict (company_id, entity_key, code) do update set label_en=excluded.label_en, label_ar=excluded.label_ar, required=excluded.required,
           archived=excluded.archived, archived_in_version = case when excluded.archived and not meta.custom_field.archived then $13::integer when not excluded.archived then null else meta.custom_field.archived_in_version end,
           definition=excluded.definition`,
        [
          ctx.companyId,
          entityKey,
          code,
          f.type,
          f.label.en,
          f.label.ar,
          f.help?.en ?? null,
          f.help?.ar ?? null,
          !!f.required,
          !!f.searchable,
          !!f.archived,
          JSON.stringify(f),
          versionNo,
        ],
      );
    }
  }
  const all = await ctx.client.query<{ entity_key: string; code: string }>(
    `select entity_key, code from meta.custom_field where company_id=$1 and not archived`,
    [ctx.companyId],
  );
  for (const r of all.rows) {
    if (!present.has(`${r.entity_key}.${r.code}`)) {
      await ctx.client.query(
        `update meta.custom_field set archived = true, archived_in_version = $4 where company_id=$1 and entity_key=$2 and code=$3`,
        [ctx.companyId, r.entity_key, r.code, versionNo],
      );
    }
  }
  return versionNo;
}

export const publishChangeSet = defineCommand({
  name: 'meta.change_set.publish',
  permission: 'meta.change_set.publish',
  schema: z.object({ changeSetId: z.string().uuid() }),
  async handler(ctx, i) {
    const cs = await ctx.client.query<{
      entity_key: string;
      changes: Change[];
      hash: string;
      status: string;
      approved_hash: string | null;
    }>(
      `select entity_key, changes, hash, status, approved_hash from meta.change_set where company_id=$1 and id=$2 for update`,
      [ctx.companyId, i.changeSetId],
    );
    const row = cs.rows[0];
    if (!row) throw new CommandError('not_found', 'Unknown change set');
    // The approval is bound to the change set's hash: any later edit needs a new approval (§4.3 step 4).
    if (row.status !== 'approved' || row.approved_hash !== hashChanges(row.entity_key, row.changes))
      throw new CommandError('forbidden', 'This change set is not approved in its present form');
    const { layer } = await loadLayer(ctx.client, ctx.companyId);
    const issues = validateForEntity(row.entity_key, layer[row.entity_key], row.changes);
    if (issues.length) throw new CommandError('validation', issues.map((x) => x.message).join('; '), issues);
    const next: CompanyLayer = {
      ...layer,
      [row.entity_key]: applyChanges(entityOrThrow(row.entity_key), layer[row.entity_key], row.changes),
    };
    const versionNo = await publishSnapshot(ctx, next, i.changeSetId, null);
    await ctx.client.query(
      `update meta.change_set set status='superseded' where company_id=$1 and entity_key=$2 and status='published'`,
      [ctx.companyId, row.entity_key],
    );
    await ctx.client.query(`update meta.change_set set status='published' where company_id=$1 and id=$2`, [
      ctx.companyId,
      i.changeSetId,
    ]);
    await ctx.emit('meta.change_set.published', {
      changeSetId: i.changeSetId,
      versionNo,
      entity: row.entity_key,
    });
    for (const c of row.changes)
      if (c.kind === 'addCustomField')
        await ctx.emit('meta.custom_field.added', { entity: row.entity_key, code: c.code });
    return { versionNo };
  },
});

/** Roll back by publishing an earlier version (§4.3 step 6). */
export const rollbackLayer = defineCommand({
  name: 'meta.layer.rollback',
  permission: 'meta.change_set.publish',
  schema: z.object({ toVersion: z.number().int().min(0) }),
  async handler(ctx, i) {
    const target =
      i.toVersion === 0
        ? { rows: [{ snapshot: {} as CompanyLayer }] }
        : await ctx.client.query<{ snapshot: CompanyLayer }>(
            `select snapshot from meta.layer_version where company_id=$1 and version_no=$2`,
            [ctx.companyId, i.toVersion],
          );
    if (!target.rows[0]) throw new CommandError('not_found', 'Unknown version');
    const versionNo = await publishSnapshot(ctx, target.rows[0].snapshot, null, i.toVersion);
    await ctx.emit('meta.change_set.rolled_back', { toVersion: i.toVersion, versionNo });
    return { versionNo };
  },
});

export const saveView = defineCommand({
  name: 'meta.saved_view.save',
  permission: 'meta.saved_view.create',
  schema: z.object({
    entityKey: z.string(),
    name: z.object({ en: z.string().min(1), ar: z.string().min(1) }),
    viewType: z.enum(['table', 'tree', 'board', 'calendar', 'timeline']).default('table'),
    definition: z
      .object({
        columns: z.array(z.string()).optional(),
        filters: z.array(z.string()).optional(),
        sort: z.array(z.object({ field: z.string(), dir: z.enum(['asc', 'desc']) })).optional(),
      })
      .default({}),
    sharedRole: z.string().optional(),
    isDefault: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    entityOrThrow(i.entityKey);
    const r = await ctx.client.query<{ id: string }>(
      `insert into meta.saved_view (company_id, entity_key, owner_user_id, shared_role, name_en, name_ar, view_type, definition, is_default) values ($1,$2,auth.uid(),$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        i.entityKey,
        i.sharedRole ?? null,
        i.name.en,
        i.name.ar,
        i.viewType,
        JSON.stringify(i.definition),
        i.isDefault,
      ],
    );
    return { id: r.rows[0]!.id };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Resolving a screen for a person (§4.1).
export async function resolveForActor(
  actor: Actor,
  companyId: string,
  screenKey: string,
  language: Language,
  scope: Scope = 'company',
): Promise<ResolvedScreen> {
  const screen = registry.screens.get(screenKey);
  if (!screen) throw new CommandError('not_found', `Unknown screen ${screenKey}`);
  const entity = entityOrThrow(screen.entity);
  return withActor(getPool(), actor, companyId, async (client) => {
    const { versionNo, layer } = await loadLayer(client, companyId);
    const fr = await client.query<{ field_code: string; access: string }>(
      'select * from core.my_field_rights($1)',
      [entity.key],
    );
    const perms = new Map<string, boolean>();
    for (const b of [...(entity.buttons ?? []), ...(layer[entity.key]?.buttons ?? [])]) {
      const p = b.command;
      if (!perms.has(p)) perms.set(p, true);
    }
    const view = await client.query<{ definition: { columns?: string[]; sort?: never; filters?: string[] } }>(
      `select definition from meta.saved_view where company_id=$1 and entity_key=$2 and owner_user_id = auth.uid() and is_default and active limit 1`,
      [companyId, entity.key],
    );
    return resolveScreen({
      entity,
      screen,
      layer: layer[entity.key],
      layerVersion: versionNo,
      view: view.rows[0]?.definition,
      rights: {
        hidden: new Set(fr.rows.filter((r) => r.access === 'hidden').map((r) => r.field_code)),
        readOnly: new Set(fr.rows.filter((r) => r.access === 'read_only').map((r) => r.field_code)),
      },
      can: () => true,
      language,
      scope,
      companyId,
    });
  });
}

// ---------------------------------------------------------------------------------------------------------------
// Server-side rules and field actions (§4.2, check 3): they run in the command whatever the client did.
export interface RuleOutcome {
  errors: { key: string; message: { en: string; ar: string } }[];
  warnings: { key: string; message: { en: string; ar: string }; mustAcknowledge: boolean }[];
  /** Rules that need an attachment or a note before the move. */
  needs: { key: string; attachment: boolean; note: boolean }[];
}

function envFor(
  record: Record<string, unknown>,
  types: Record<string, FieldDef['type']>,
  today: string,
): Env {
  return {
    today,
    get: (path) => {
      if (path.length !== 1) return undefined;
      const key = path[0]!;
      const raw = key in record ? record[key] : (record.custom as Record<string, unknown> | undefined)?.[key];
      return toValue(types[key] ?? 'text', raw) as Value;
    },
  };
}

export function fieldTypes(entity: EntityDef, layer?: EntityLayer): Record<string, FieldDef['type']> {
  return Object.fromEntries(
    [...Object.entries(entity.fields), ...Object.entries(layer?.customFields ?? {})].map(([k, f]) => [
      k,
      f.type,
    ]),
  );
}

export function evaluateRules(
  entity: EntityDef,
  layer: EntityLayer | undefined,
  moment: RuleDef['on'],
  record: Record<string, unknown>,
  today: string,
  to?: string,
): RuleOutcome {
  const env = envFor(record, fieldTypes(entity, layer), today);
  const out: RuleOutcome = { errors: [], warnings: [], needs: [] };
  for (const r of [...(entity.rules ?? []), ...(layer?.rules ?? [])]) {
    // Saving also meets the rules of the "save" moment when submitting (a rule that holds on save holds on submit too).
    if (r.on !== moment && !(moment === 'submit' && r.on === 'save')) continue;
    if (r.on === 'status_change' && r.to !== to) continue;
    if (evaluate(parse(r.when), env) !== true) continue;
    if (r.requireAttachment || r.requireNote)
      out.needs.push({ key: r.key, attachment: !!r.requireAttachment, note: !!r.requireNote });
    if (r.severity === 'error') out.errors.push({ key: r.key, message: r.message });
    else out.warnings.push({ key: r.key, message: r.message, mustAcknowledge: !!r.mustAcknowledge });
  }
  return out;
}

export function applyFieldActions(
  entity: EntityDef,
  layer: EntityLayer | undefined,
  changedField: string,
  record: Record<string, unknown>,
  today: string,
): {
  record: Record<string, unknown>;
  warnings: { en: string; ar: string }[];
  rejected: { en: string; ar: string } | null;
} {
  const types = fieldTypes(entity, layer);
  const out = { ...record };
  const warnings: { en: string; ar: string }[] = [];
  let rejected: { en: string; ar: string } | null = null;
  const actions: FieldActionDef[] = [...(entity.fieldActions ?? []), ...(layer?.fieldActions ?? [])].filter(
    (a) => a.field === changedField,
  );
  for (const a of actions) {
    const env = envFor(out, types, today);
    if (a.when && evaluate(parse(a.when), env) !== true) continue;
    if (a.action === 'set' || a.action === 'compute') {
      if (a.target && a.value) out[a.target] = String(evaluate(parse(a.value), env) ?? '');
    } else if (a.action === 'clear' && a.target) out[a.target] = null;
    else if (a.action === 'warn' && a.message) warnings.push(a.message);
    else if (a.action === 'reject' && a.message) rejected = a.message;
  }
  return { record: out, warnings, rejected };
}

/** Validates input for a command with the Zod schema generated from the resolved definition (§4.2 step 2). */
export function validateAgainst(
  screen: ResolvedScreen,
  input: unknown,
  mode: 'create' | 'edit' = 'create',
): Record<string, unknown> {
  const parsed = zodFromResolved(screen, mode).safeParse(input);
  if (!parsed.success)
    throw new CommandError(
      'validation',
      parsed.error.issues.map((x) => `${x.path.join('.')}: ${x.message}`).join('; '),
      parsed.error.issues,
    );
  return parsed.data;
}

// ---------------------------------------------------------------------------------------------------------------
// Reading records through a screen definition: only the fields the person may see leave the server (§4.1 step 3).
export interface RecordQuery {
  /** Status chip filter: one click on a status chip filters the table (ADR-0010). */
  status?: string;
  search?: string;
  limit?: number;
  id?: string;
}

export async function queryRecords(
  actor: Actor,
  companyId: string,
  screenKey: string,
  language: Language,
  q: RecordQuery = {},
): Promise<{
  screen: ResolvedScreen;
  rows: Record<string, unknown>[];
  statusCounts: Record<string, number>;
}> {
  const screen = await resolveForActor(actor, companyId, screenKey, language);
  const def = registry.screens.get(screenKey)!;
  const entity = entityOrThrow(def.entity);
  if (!/^[a-z_]+\.[a-z_]+$/.test(entity.table)) throw new CommandError('failed', 'Bad table');
  return withActor(getPool(), actor, companyId, async (client) => {
    const where = ['company_id = $1', 'active'];
    const params: unknown[] = [companyId];
    if (q.id) {
      params.push(q.id);
      where.push(`id = $${params.length}`);
    }
    if (q.status && entity.statusField) {
      params.push(q.status);
      where.push(`${entity.statusField} = $${params.length}`);
    }
    if (q.search && entity.searchFields?.length) {
      params.push(`%${q.search}%`);
      where.push(
        `(${entity.searchFields
          .filter((f) => /^[a-z_]+$/.test(f))
          .map((f) => `${f}::text ilike $${params.length}`)
          .join(' or ')})`,
      );
    }
    const r = await client.query(
      `select * from ${entity.table} where ${where.join(' and ')} order by created_at desc limit ${Math.min(q.limit ?? 100, 500)}`,
      params,
    );
    const counts: Record<string, number> = {};
    if (entity.statusField) {
      const c = await client.query<{ s: string; n: string }>(
        `select ${entity.statusField} as s, count(*) as n from ${entity.table} where company_id = $1 and active group by 1`,
        [companyId],
      );
      for (const x of c.rows) counts[x.s] = Number(x.n);
    }
    const { stripHidden } = await import('./resolve');
    return {
      screen,
      rows: r.rows.map(
        (row) => stripHidden(row as Record<string, unknown>, screen) as Record<string, unknown>,
      ),
      statusCounts: counts,
    };
  });
}
