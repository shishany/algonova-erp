import { issueNumber } from '@algonova/numbering';
import {
  applyFieldActions,
  defineEntity,
  defineScreen,
  defineValueList,
  evaluateRules,
  loadLayer,
  register,
  resolveForActor,
  validateAgainst,
  type EntityDef,
} from '@algonova/metadata';
import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import {
  defineScenario,
  registerOutcomeHandlers,
  startApproval,
  type InstanceRow,
  type WorkflowDefinition,
} from '@algonova/workflow';
import { provisionNotifyDefaults, syncCategories } from '@algonova/notify';
import { provisionPredelivered, syncScenarios } from '@algonova/workflow';
import { syncSystemDefinitions } from '@algonova/metadata';
import type pg from 'pg';
import { z } from 'zod';

// The sample module (prompts/phase-03-engine.md): Purchase request. Everything below is a definition or a command; no
// screen is hand-coded. It proves the engine end to end and is replaced by the procurement module in phase 06.

export const ENTITY = 'sample.purchase_request';
export const SCENARIO = 'sample.purchase_request.approval';
export const SERIES = 'sample.purchase_request';

export const purchaseRequest: EntityDef = defineEntity({
  key: ENTITY,
  module: 'sample',
  table: 'sample.purchase_request',
  label: { en: 'Purchase request', ar: 'طلب شراء' },
  plural: { en: 'Purchase requests', ar: 'طلبات الشراء' },
  numbering: SERIES,
  scenario: SCENARIO,
  statusField: 'status',
  extendable: true,
  searchFields: ['doc_no', 'title', 'department'],
  commands: ['sample.purchase_request.submit', 'sample.purchase_request.cancel'],
  fields: {
    doc_no: { type: 'text', label: { en: 'Number', ar: 'الرقم' }, readOnly: true },
    title: { type: 'text', label: { en: 'Title', ar: 'العنوان' }, required: true, maxLength: 200 },
    description: { type: 'longtext', label: { en: 'Description', ar: 'الوصف' } },
    department: { type: 'text', label: { en: 'Department', ar: 'الإدارة' } },
    request_date: {
      type: 'date',
      label: { en: 'Request date', ar: 'تاريخ الطلب' },
      required: true,
      default: 'today()',
    },
    delivery_date: { type: 'date', label: { en: 'Delivery date', ar: 'تاريخ التسليم' } },
    currency: {
      type: 'currency',
      label: { en: 'Currency', ar: 'العملة' },
      required: true,
      default: 'company.currency',
    },
    net_amount: {
      type: 'money',
      label: { en: 'Net amount', ar: 'صافي المبلغ' },
      currencyField: 'currency',
      required: true,
    },
    priority: {
      type: 'choice',
      label: { en: 'Priority', ar: 'الأولوية' },
      valueList: 'sample.priority',
      default: "'normal'",
    },
    status: {
      type: 'choice',
      label: { en: 'Status', ar: 'الحالة' },
      valueList: 'sample.purchase_request.status',
      readOnly: true,
    },
    internal_cost_rate: {
      type: 'decimal',
      label: { en: 'Internal cost rate', ar: 'سعر التكلفة الداخلي' },
      classification: 'sensitive',
    },
  },
  rules: [
    {
      key: 'delivery_not_before_request',
      on: 'submit',
      when: 'delivery_date < request_date',
      severity: 'error',
      message: {
        en: 'Delivery cannot be before the request date',
        ar: 'لا يمكن أن يسبق التسليم تاريخ الطلب',
      },
    },
    {
      key: 'large_without_description',
      on: 'submit',
      when: 'net_amount > 100000 and description is empty',
      severity: 'warning',
      mustAcknowledge: true,
      message: {
        en: 'A request this large should say why it is needed',
        ar: 'الطلب بهذا الحجم يجب أن يوضح سبب الحاجة إليه',
      },
    },
  ],
  fieldActions: [
    {
      key: 'default_delivery',
      field: 'request_date',
      when: 'delivery_date is empty',
      action: 'set',
      target: 'delivery_date',
      value: 'add_days(request_date, 14)',
    },
  ],
  buttons: [
    {
      key: 'submit',
      label: { en: 'Submit for approval', ar: 'إرسال للاعتماد' },
      command: 'sample.purchase_request.submit',
      when: "status = 'draft'",
      variant: 'primary',
    },
    {
      key: 'cancel',
      label: { en: 'Cancel request', ar: 'إلغاء الطلب' },
      command: 'sample.purchase_request.cancel',
      when: "status = 'draft'",
      variant: 'danger',
      confirm: { en: 'Cancel this request?', ar: 'إلغاء هذا الطلب؟' },
    },
  ],
});

const status = defineValueList({
  key: 'sample.purchase_request.status',
  values: [
    { code: 'draft', label: { en: 'Draft', ar: 'مسودة' }, order: 1 },
    { code: 'in_approval', label: { en: 'In approval', ar: 'قيد الاعتماد' }, order: 2 },
    { code: 'approved', label: { en: 'Approved', ar: 'معتمد' }, order: 3 },
    { code: 'rejected', label: { en: 'Rejected', ar: 'مرفوض' }, order: 4 },
    { code: 'cancelled', label: { en: 'Cancelled', ar: 'ملغى' }, order: 5 },
  ],
});
const priority = defineValueList({
  key: 'sample.priority',
  extendable: true,
  values: [
    { code: 'low', label: { en: 'Low', ar: 'منخفضة' }, order: 1 },
    { code: 'normal', label: { en: 'Normal', ar: 'عادية' }, order: 2 },
    { code: 'high', label: { en: 'High', ar: 'عالية' }, order: 3 },
  ],
});

export const listScreen = defineScreen({
  key: 'sample.purchase_request.list',
  entity: ENTITY,
  pageType: 'list',
  viewTypes: ['table', 'board'],
  columns: [
    { field: 'doc_no' },
    { field: 'title' },
    { field: 'department' },
    { field: 'net_amount' },
    { field: 'delivery_date' },
    { field: 'status', chip: true },
  ],
  filters: ['status', 'priority'],
  sort: [{ field: 'request_date', dir: 'desc' }],
  boardField: 'status',
  clickBudget: 2,
});
export const objectScreen = defineScreen({
  key: 'sample.purchase_request.object',
  entity: ENTITY,
  pageType: 'object',
  sections: [
    {
      key: 'main',
      label: { en: 'Request', ar: 'الطلب' },
      fields: ['doc_no', 'title', 'description', 'department', 'priority', 'status'],
    },
    {
      key: 'money',
      label: { en: 'Amount and dates', ar: 'المبلغ والتواريخ' },
      fields: ['net_amount', 'currency', 'request_date', 'delivery_date', 'internal_cost_rate'],
    },
  ],
  buttons: ['submit', 'cancel'],
});
export const overviewScreen = defineScreen({
  key: 'sample.purchase_request.overview',
  entity: ENTITY,
  pageType: 'overview',
  title: { en: 'Purchasing', ar: 'المشتريات' },
  groupCapable: false,
  clickBudget: 2,
  cards: [
    {
      key: 'waiting',
      kind: 'kpi',
      label: { en: 'Waiting for approval', ar: 'بانتظار الاعتماد' },
      upIsGood: false,
      action: { label: { en: 'Open the list', ar: 'افتح القائمة' }, screen: 'sample.purchase_request.list' },
      peek: { screen: 'sample.purchase_request.list', rows: 5 },
    },
    {
      key: 'approved',
      kind: 'kpi',
      label: { en: 'Approved this month', ar: 'المعتمد هذا الشهر' },
      upIsGood: true,
      action: { label: { en: 'Open the list', ar: 'افتح القائمة' }, screen: 'sample.purchase_request.list' },
    },
  ],
});

register({
  entities: [purchaseRequest],
  screens: [listScreen, objectScreen, overviewScreen],
  valueLists: [status, priority],
});

// ---------------------------------------------------------------------------------------------------------------
// The scenario: condition fields, recipient rules, and two company workflows plus the fallback (workflow check 1).
const nm = (en: string, ar: string) => ({ en, ar });

const largeRequests: WorkflowDefinition = {
  start: {
    any: [{ all: [{ field: 'netAmount', currency: 'SAR', op: '>', value: '100000' }] }],
  },
  steps: [
    {
      key: 'manager',
      type: 'approval',
      name: nm('Purchasing manager', 'مدير المشتريات'),
      recipients: [{ rule: 'role', role: 'purchasing_manager' }],
      allow: ['reject', 'return', 'pass', 'requestInfo'],
      return: 'previous',
      sla: {
        hours: 24,
        calendar: 'SA',
        then: [{ remind: true }, { after: 48, escalate: 'managerOf(assignee)' }],
      },
    },
    {
      key: 'finance',
      type: 'approval',
      name: nm('Finance director', 'المدير المالي'),
      recipients: [{ rule: 'role', role: 'finance_director' }],
      allow: ['reject', 'return'],
      return: 'beginning',
      final: true,
    },
  ],
};
const highPriority: WorkflowDefinition = {
  start: { any: [{ all: [{ field: 'priority', op: '=', value: 'high' }] }] },
  steps: [
    {
      key: 'manager',
      type: 'approval',
      name: nm('Purchasing manager (fast track)', 'مدير المشتريات (مسار سريع)'),
      recipients: [{ rule: 'role', role: 'purchasing_manager' }],
      allow: ['reject'],
      final: true,
    },
  ],
};
const fallback: WorkflowDefinition = {
  steps: [
    {
      key: 'manager',
      type: 'approval',
      name: nm('Purchasing manager', 'مدير المشتريات'),
      recipients: [{ rule: 'role', role: 'purchasing_manager' }],
      allow: ['reject', 'return', 'pass', 'requestInfo'],
      return: 'previous',
      final: true,
    },
  ],
};

export const scenario = defineScenario({
  code: SCENARIO,
  module: 'sample',
  name: nm('Purchase request', 'طلب شراء'),
  documentType: ENTITY,
  conditionFields: ['netAmount', 'currency', 'department', 'priority'],
  recipientRules: ['role', 'user', 'team', 'group', 'managerOf'],
  editableFields: ['delivery_date'],
  actions: [],
  events: ['workflow.approved', 'workflow.rejected', 'workflow.returned'],
  predelivered: [
    {
      key: 'large',
      name: nm('Large purchase requests', 'طلبات الشراء الكبيرة'),
      order: 10,
      validFrom: '2026-01-01',
      definition: largeRequests,
    },
    {
      key: 'high_priority',
      name: nm('High priority purchase requests', 'طلبات الشراء العاجلة'),
      order: 20,
      validFrom: '2026-01-01',
      definition: highPriority,
    },
    {
      key: 'fallback',
      name: nm('Default purchase request approval', 'اعتماد طلب الشراء الافتراضي'),
      order: 999,
      fallback: true,
      definition: fallback,
    },
  ],
});

// The document reacts to the outcome with its own commands (workflow-engine.md §4.1 step 4).
async function setStatus(ctx: CommandContext, instance: InstanceRow, to: string): Promise<void> {
  await ctx.updateWithVersion(
    'sample.purchase_request',
    instance.document_id,
    await currentVersion(ctx, instance.document_id),
    { status: to },
  );
}
async function currentVersion(ctx: CommandContext, id: string): Promise<number> {
  const r = await ctx.client.query<{ version: number }>(
    'select version from sample.purchase_request where company_id=$1 and id=$2',
    [ctx.companyId, id],
  );
  if (!r.rows[0]) throw new CommandError('not_found', 'The purchase request does not exist');
  return r.rows[0].version;
}
registerOutcomeHandlers(SCENARIO, {
  approved: (ctx, i) => setStatus(ctx, i, 'approved'),
  rejected: (ctx, i) => setStatus(ctx, i, 'rejected'),
  cancelled: (ctx, i) => setStatus(ctx, i, i.outcome_reason === 'recalled' ? 'draft' : 'cancelled'),
  reversed: (ctx, i) => setStatus(ctx, i, 'draft'),
});

// ---------------------------------------------------------------------------------------------------------------
// Commands. Validation uses the Zod schema generated from the resolved definition (custom fields included), then the rules.
const today = async (ctx: CommandContext) =>
  (await ctx.client.query<{ d: string }>('select core.business_date()::text as d')).rows[0]!.d;

async function resolved(ctx: CommandContext) {
  return resolveForActor(ctx.actor, ctx.companyId, 'sample.purchase_request.object', 'en');
}

export const createRequest = defineCommand({
  name: 'sample.purchase_request.create',
  permission: 'sample.purchase_request.create',
  schema: z.object({
    values: z.record(z.string(), z.unknown()),
    branchId: z.string().uuid().optional(),
    acknowledge: z.array(z.string()).default([]),
  }),
  async handler(ctx, input) {
    const screen = await resolved(ctx);
    const date = await today(ctx);
    const base = { request_date: date, ...input.values };
    // Field actions run on the server too, whatever the client did (screen engine §4.2 step 1).
    const { layer } = await loadLayer(ctx.client, ctx.companyId);
    let record: Record<string, unknown> = base;
    for (const f of Object.keys(input.values))
      record = applyFieldActions(purchaseRequest, layer[ENTITY], f, record, date).record;
    const values = validateAgainst(screen, record, 'create');
    const outcome = evaluateRules(purchaseRequest, layer[ENTITY], 'save', values, date);
    if (outcome.errors.length)
      throw new CommandError(
        'validation',
        outcome.errors.map((e) => e.message.en).join('; '),
        outcome.errors,
      );
    const num = await issueNumber(ctx, {
      series: SERIES,
      documentType: ENTITY,
      documentId: null,
      docDate: String(values.request_date ?? date),
      branchId: input.branchId,
    });
    const cols = [
      'company_id',
      'doc_no',
      'title',
      'description',
      'department',
      'request_date',
      'delivery_date',
      'currency',
      'net_amount',
      'priority',
      'branch_id',
      'custom',
      'internal_cost_rate',
    ];
    const r = await ctx.client.query<{ id: string; version: number }>(
      `insert into sample.purchase_request (${cols.join(',')}) values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning id, version`,
      [
        ctx.companyId,
        num.number,
        values.title,
        values.description ?? null,
        values.department ?? null,
        values.request_date ?? date,
        values.delivery_date ?? null,
        values.currency,
        values.net_amount,
        values.priority ?? 'normal',
        input.branchId ?? null,
        JSON.stringify(values.custom ?? {}),
        values.internal_cost_rate ?? null,
      ],
    );
    await ctx.emit('sample.purchase_request.created', { documentType: ENTITY, documentId: r.rows[0]!.id });
    return { id: r.rows[0]!.id, number: num.number, warnings: outcome.warnings };
  },
});

export const updateRequest = defineCommand({
  name: 'sample.purchase_request.update',
  permission: 'sample.purchase_request.edit',
  schema: z.object({
    id: z.string().uuid(),
    expectedVersion: z.number().int(),
    values: z.record(z.string(), z.unknown()),
  }),
  async handler(ctx, input) {
    const cur = await ctx.client.query<{ status: string }>(
      'select status from sample.purchase_request where company_id=$1 and id=$2',
      [ctx.companyId, input.id],
    );
    if (!cur.rows[0])
      throw new CommandError('not_found', 'The purchase request does not exist or is not visible');
    // Workflow-managed fields: while an approval runs, the document is read-only (screen engine §6 rule 6).
    if (cur.rows[0].status !== 'draft')
      throw new CommandError('validation', 'The request is locked while it is in approval or decided');
    const screen = await resolved(ctx);
    const values = validateAgainst(screen, input.values, 'edit');
    const set: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(values)) {
      if (k === 'custom') set.custom = JSON.stringify(v);
      else if (/^[a-z_]+$/.test(k)) set[k] = v;
    }
    if (Object.keys(set).length === 0) throw new CommandError('validation', 'Nothing to change');
    await ctx.updateWithVersion('sample.purchase_request', input.id, input.expectedVersion, set);
    return { id: input.id };
  },
});

/** A save that skips the client still meets every server rule: submitting runs the rules, then starts the approval. */
export const submitRequest = defineCommand({
  name: 'sample.purchase_request.submit',
  permission: 'sample.purchase_request.edit',
  schema: z.object({ id: z.string().uuid(), acknowledge: z.array(z.string()).default([]) }),
  async handler(ctx, input) {
    const r = await ctx.client.query(
      `select * from sample.purchase_request where company_id=$1 and id=$2 for update`,
      [ctx.companyId, input.id],
    );
    const row = r.rows[0];
    if (!row) throw new CommandError('not_found', 'The purchase request does not exist or is not visible');
    if (row.status !== 'draft')
      throw new CommandError('validation', `A ${row.status} request cannot be submitted`);
    const date = await today(ctx);
    const { layer } = await loadLayer(ctx.client, ctx.companyId);
    const outcome = evaluateRules(
      purchaseRequest,
      layer[ENTITY],
      'submit',
      { ...row, net_amount: row.net_amount, custom: row.custom },
      date,
    );
    if (outcome.errors.length)
      throw new CommandError(
        'validation',
        outcome.errors.map((e) => e.message.en).join('; '),
        outcome.errors,
      );
    const unacknowledged = outcome.warnings.filter(
      (w) => w.mustAcknowledge && !input.acknowledge.includes(w.key),
    );
    if (unacknowledged.length)
      throw new CommandError(
        'validation',
        `Acknowledge: ${unacknowledged.map((w) => w.message.en).join('; ')}`,
        unacknowledged,
      );
    await ctx.updateWithVersion('sample.purchase_request', input.id, row.version, { status: 'in_approval' });
    const instance = await startApproval(ctx, {
      scenario: SCENARIO,
      documentType: ENTITY,
      documentId: input.id,
      fields: {
        netAmount: String(row.net_amount),
        currency: row.currency,
        department: row.department,
        priority: row.priority,
      },
      currency: row.currency,
      docDate: String(
        row.request_date instanceof Date ? row.request_date.toISOString().slice(0, 10) : row.request_date,
      ).slice(0, 10),
      requesterId: ctx.actor.userId,
      createdBy: row.created_by ?? undefined,
      title: { en: `${row.doc_no}: ${row.title}`, ar: `${row.doc_no}: ${row.title}` },
    });
    return { instanceId: instance.id, warnings: outcome.warnings };
  },
});

export const cancelRequest = defineCommand({
  name: 'sample.purchase_request.cancel',
  permission: 'sample.purchase_request.edit',
  schema: z.object({ id: z.string().uuid() }),
  async handler(ctx, input) {
    const r = await ctx.client.query<{ status: string; version: number }>(
      'select status, version from sample.purchase_request where company_id=$1 and id=$2',
      [ctx.companyId, input.id],
    );
    if (!r.rows[0])
      throw new CommandError('not_found', 'The purchase request does not exist or is not visible');
    if (r.rows[0].status !== 'draft')
      throw new CommandError('validation', 'Only a draft can be cancelled; recall an approval first');
    await ctx.updateWithVersion('sample.purchase_request', input.id, r.rows[0].version, {
      status: 'cancelled',
    });
    return { id: input.id };
  },
});

/** Series, notification defaults and workflows for a company (administrator connection). */
export async function provisionSampleSeries(admin: pg.Pool, companyId: string): Promise<void> {
  const exists = await admin.query('select 1 from numbering.series where company_id=$1 and key=$2', [
    companyId,
    SERIES,
  ]);
  if (exists.rows[0]) return;
  const s = await admin.query<{ id: string }>(
    `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source)
     values ($1,$2,$3,'Purchase request','طلب شراء','standard','create','company',true,'seed') returning id`,
    [companyId, SERIES, ENTITY],
  );
  await admin.query(
    `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01','{prefix}-{yyyy}-{seq:5}','PR','yearly','seed')`,
    [companyId, s.rows[0]!.id],
  );
}

/** Everything a company needs for the engine and the sample: system sync, pre-delivered workflows, notification defaults, series. */
export async function provisionEngine(admin: pg.Pool, companyIds: string[]): Promise<void> {
  await syncSystemDefinitions(admin);
  await syncScenarios(admin);
  await syncCategories(admin);
  for (const id of companyIds) {
    await provisionPredelivered(admin, id);
    await provisionNotifyDefaults(admin, id);
    await provisionSampleSeries(admin, id);
  }
}
