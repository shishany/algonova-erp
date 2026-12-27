import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows, today } from '@algonova/masterdata';
import { z } from 'zod';

// Onboarding and offboarding (onboarding-and-offboarding.md, ADR-0015). Checklists run as cases: one case per employment
// period and direction, copied from the template valid on the anchor date, with items that have an owner, a due date and
// a state. Offboarding adds clearance per area, and the settlement gate that end of service (#90) reads.
// Issued items are the plain stand-in of decision 2 (equipment and cards, no values) until the asset module exists.
// Not built: the personal task per item (the tasks module does not exist yet; `case_item.task_id` stays empty), and the
// listener for `tasks.task.completed`. The case opens inside `hr.employee.activate` and `hr.employee.end_employment`
// (same module, same transaction) instead of through an outbox listener.

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const reason = z.string().trim().min(3);

export type Direction = 'onboarding' | 'offboarding';
export const LEAVING_KINDS = [
  'resignation',
  'termination',
  'contract_end',
  'retirement',
  'death',
  'other',
] as const;
export const EXIT_REASONS = [
  'pay',
  'career',
  'manager',
  'workload',
  'location',
  'family',
  'health',
  'study',
  'relocation',
  'contract_end',
  'other',
] as const;
/** Without a dated `clearance_gate` setting the gate blocks (decision 1, confirmed by the owner). */
export const DEFAULT_CLEARANCE_GATE = 'block' as const;

const has = async (ctx: CommandContext, permission: string) =>
  (await one<{ ok: boolean }>(ctx, 'select core.has_permission($1, $2) as ok', [ctx.companyId, permission]))
    .ok;

// ---------------------------------------------------------------------------------------------------------------
// Templates
const templateItem = z.object({
  titleEn: z.string().trim().min(1),
  titleAr: z.string().trim().min(1),
  ownerKind: z.enum(['user', 'role', 'manager', 'hr']),
  ownerUserId: uuid.optional(),
  ownerRole: z
    .string()
    .regex(/^[a-z_]+$/)
    .optional(),
  offsetDays: z.number().int().min(-365).max(365).default(0),
  required: z.boolean().default(true),
  clearanceArea: z
    .string()
    .regex(/^[a-z_]+$/)
    .optional(),
  action: z.enum(['task', 'issue_item', 'collect_document', 'exit_interview']).default('task'),
});
export type TemplateItemInput = z.input<typeof templateItem>;

/**
 * Saves a dated version of a checklist template (§4). A later version closes the earlier one the day before; a version
 * already used by a case is never rewritten (§5 rule 1: running cases keep their copy).
 */
export const saveChecklist = defineCommand({
  name: 'hr.checklist.save',
  permission: 'hr.checklist.create',
  schema: z.object({
    code: z.string().regex(/^[a-z0-9_]+$/),
    direction: z.enum(['onboarding', 'offboarding']),
    nameEn: z.string().trim().min(1),
    nameAr: z.string().trim().min(1),
    leavingKind: z.enum(LEAVING_KINDS).optional(),
    departmentId: uuid.optional(),
    validFrom: iso,
    sourceRef: z.string().trim().min(1),
    items: z.array(templateItem).min(1),
  }),
  async handler(ctx, i) {
    if (i.leavingKind && i.direction !== 'offboarding')
      throw new CommandError('validation', 'A leaving kind applies to offboarding templates only');
    for (const it of i.items) {
      if (it.ownerKind === 'user' && !it.ownerUserId)
        throw new CommandError('validation', `"${it.titleEn}" is owned by a person: choose who`);
      if (it.ownerKind === 'role' && !it.ownerRole)
        throw new CommandError('validation', `"${it.titleEn}" is owned by a role queue: choose the role`);
      if (it.action === 'exit_interview' && i.direction !== 'offboarding')
        throw new CommandError('validation', 'The exit interview belongs to offboarding');
      if (it.clearanceArea && i.direction !== 'offboarding')
        throw new CommandError('validation', 'Clearance areas belong to offboarding');
    }
    const same = await rows<{ id: string; used: boolean }>(
      ctx,
      `select t.id, exists (select 1 from hr.employee_case c where c.company_id=t.company_id and c.template_id=t.id) as used
         from hr.checklist_template t where t.company_id=$1 and t.code=$2 and t.valid_from=$3 and t.active`,
      [ctx.companyId, i.code, i.validFrom],
    );
    let id: string;
    if (same[0]) {
      if (same[0].used)
        throw new CommandError(
          'validation',
          'This version is already used by a case; save a new version from a later date',
        );
      id = same[0].id;
      await rows(
        ctx,
        `update hr.checklist_template set name_en=$3, name_ar=$4, direction=$5, leaving_kind=$6, department_id=$7, source_ref=$8
          where company_id=$1 and id=$2`,
        [
          ctx.companyId,
          id,
          i.nameEn,
          i.nameAr,
          i.direction,
          i.leavingKind ?? null,
          i.departmentId ?? null,
          i.sourceRef,
        ],
      );
      await rows(
        ctx,
        'update hr.checklist_template_item set active=false where company_id=$1 and template_id=$2 and active',
        [ctx.companyId, id],
      );
    } else {
      const later = await rows(
        ctx,
        `select 1 from hr.checklist_template where company_id=$1 and code=$2 and active and valid_from > $3`,
        [ctx.companyId, i.code, i.validFrom],
      );
      if (later[0]) throw new CommandError('validation', 'A later version of this template already exists');
      await rows(
        ctx,
        `update hr.checklist_template set valid_to = ($3::date - 1)
          where company_id=$1 and code=$2 and active and valid_from < $3 and coalesce(valid_to,'infinity'::date) >= $3::date`,
        [ctx.companyId, i.code, i.validFrom],
      );
      id = (
        await one<{ id: string }>(
          ctx,
          `insert into hr.checklist_template (company_id, code, direction, name_en, name_ar, leaving_kind, department_id, valid_from, source_ref)
           values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning id`,
          [
            ctx.companyId,
            i.code,
            i.direction,
            i.nameEn,
            i.nameAr,
            i.leavingKind ?? null,
            i.departmentId ?? null,
            i.validFrom,
            i.sourceRef,
          ],
        )
      ).id;
    }
    let order = 0;
    for (const it of i.items) {
      order += 1;
      await rows(
        ctx,
        `insert into hr.checklist_template_item (company_id, template_id, sort_order, title_en, title_ar, owner_kind, owner_user_id,
           owner_role, anchor, offset_days, required, clearance_area, action)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)`,
        [
          ctx.companyId,
          id,
          order,
          it.titleEn,
          it.titleAr,
          it.ownerKind,
          it.ownerKind === 'user' ? it.ownerUserId : null,
          it.ownerKind === 'role' ? it.ownerRole : null,
          i.direction === 'onboarding' ? 'start' : 'last_working_day',
          it.offsetDays ?? 0,
          it.required ?? true,
          it.clearanceArea ?? null,
          it.action ?? 'task',
        ],
      );
    }
    return { id, items: order };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Opening a case
type CaseRow = {
  id: string;
  employee_id: string;
  direction: Direction;
  status: 'open' | 'completed' | 'cleared' | 'closed';
  anchor_date: string;
};
async function caseOf(ctx: CommandContext, id: string): Promise<CaseRow> {
  const r = await rows<CaseRow>(
    ctx,
    `select id, employee_id, direction, status, anchor_date::text from hr.employee_case where company_id=$1 and id=$2 and active`,
    [ctx.companyId, id],
  );
  if (!r[0]) throw new CommandError('not_found', 'The case does not exist or is not visible');
  return r[0];
}

/**
 * Opens the case of an employment period in one direction, once (§5 rule 2): a second call returns the existing case.
 * Used by activation, by end of employment and by `hr.case.open`. Without a template the case is not opened.
 */
export async function openCaseTx(
  ctx: CommandContext,
  opts: { employeeId: string; direction: Direction; anchorDate?: string; leavingKind?: string | null },
): Promise<{ caseId: string | null; opened: boolean; items: number }> {
  const period = await rows<{
    id: string;
    started_on: string;
    last_working_day: string | null;
    end_kind: string | null;
  }>(
    ctx,
    `select id, started_on::text, last_working_day::text, end_kind from hr.employment_period
      where company_id=$1 and employee_id=$2 and active order by started_on desc limit 1`,
    [ctx.companyId, opts.employeeId],
  );
  if (!period[0]) throw new CommandError('validation', 'The employee has no employment period');
  const p = period[0];
  const existing = await rows<{ id: string }>(
    ctx,
    'select id from hr.employee_case where company_id=$1 and period_id=$2 and direction=$3 and active',
    [ctx.companyId, p.id, opts.direction],
  );
  if (existing[0]) return { caseId: existing[0].id, opened: false, items: 0 };
  const anchor =
    opts.anchorDate ?? (opts.direction === 'onboarding' ? p.started_on : (p.last_working_day ?? null));
  if (!anchor) throw new CommandError('validation', 'The last working day is not set yet');
  const leavingKind = opts.direction === 'offboarding' ? (opts.leavingKind ?? p.end_kind ?? null) : null;
  const dept = await rows<{ department_id: string | null }>(
    ctx,
    `select department_id from hr.assignment where company_id=$1 and employee_id=$2 and active
        and $3::date between valid_from and coalesce(valid_to,'infinity'::date) order by valid_from desc limit 1`,
    [ctx.companyId, opts.employeeId, anchor],
  );
  // The most specific template that matches (decision 3): leaving kind first, then department, valid on the anchor date.
  const tpl = await rows<{ id: string }>(
    ctx,
    `select id from hr.checklist_template
      where company_id=$1 and direction=$2 and active and $3::date between valid_from and coalesce(valid_to,'infinity'::date)
        and (leaving_kind is null or leaving_kind = $4) and (department_id is null or department_id = $5)
      order by (leaving_kind is not null) desc, (department_id is not null) desc, valid_from desc limit 1`,
    [ctx.companyId, opts.direction, anchor, leavingKind, dept[0]?.department_id ?? null],
  );
  if (!tpl[0]) return { caseId: null, opened: false, items: 0 };
  const c = await one<{ id: string }>(
    ctx,
    `insert into hr.employee_case (company_id, employee_id, period_id, direction, anchor_date, leaving_kind, template_id)
     values ($1,$2,$3,$4,$5,$6,$7) returning id`,
    [ctx.companyId, opts.employeeId, p.id, opts.direction, anchor, leavingKind, tpl[0].id],
  );
  const items = await rows<{
    id: string;
    sort_order: number;
    title_en: string;
    title_ar: string;
    owner_kind: string;
    owner_user_id: string | null;
    owner_role: string | null;
    due_on: string;
    required: boolean;
    clearance_area: string | null;
    action: string;
  }>(
    ctx,
    `select id, sort_order, title_en, title_ar, owner_kind, owner_user_id, owner_role,
            ($3::date + offset_days)::text as due_on, required, clearance_area, action
       from hr.checklist_template_item where company_id=$1 and template_id=$2 and active order by sort_order`,
    [ctx.companyId, tpl[0].id, anchor],
  );
  for (const it of items) {
    let user = it.owner_user_id;
    let role = it.owner_kind === 'hr' ? 'hr' : it.owner_role;
    if (it.owner_kind === 'manager') {
      // The employee's manager on the due date (decision 4); with no manager, the item goes to the HR queue.
      const m = await rows<{ user_id: string | null }>(
        ctx,
        `select m.user_id from hr.assignment a join hr.employee m on m.company_id=a.company_id and m.id=a.manager_employee_id
          where a.company_id=$1 and a.employee_id=$2 and a.active
            and $3::date between a.valid_from and coalesce(a.valid_to,'infinity'::date)
          order by a.valid_from desc limit 1`,
        [ctx.companyId, opts.employeeId, it.due_on > anchor ? it.due_on : anchor],
      );
      user = m[0]?.user_id ?? null;
      role = user ? null : 'hr';
    }
    await rows(
      ctx,
      `insert into hr.case_item (company_id, case_id, employee_id, direction, template_item_id, sort_order, title_en, title_ar,
         owner_kind, owner_user_id, owner_role, due_on, required, clearance_area, action)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)`,
      [
        ctx.companyId,
        c.id,
        opts.employeeId,
        opts.direction,
        it.id,
        it.sort_order,
        it.title_en,
        it.title_ar,
        it.owner_kind,
        user,
        role,
        it.due_on,
        it.required,
        it.clearance_area,
        it.action,
      ],
    );
  }
  await ctx.emit('hr.case.opened', {
    caseId: c.id,
    employeeId: opts.employeeId,
    direction: opts.direction,
    anchorDate: anchor,
  });
  return { caseId: c.id, opened: true, items: items.length };
}

/** Opens a case by hand: for people already active or on notice when the module goes live (§9). */
export const openCase = defineCommand({
  name: 'hr.case.open',
  permission: 'hr.case.create',
  schema: z.object({ employeeId: uuid, direction: z.enum(['onboarding', 'offboarding']) }),
  async handler(ctx, i) {
    const e = await rows<{ status: string }>(
      ctx,
      'select status from hr.employee where company_id=$1 and id=$2 and active',
      [ctx.companyId, i.employeeId],
    );
    if (!e[0]) throw new CommandError('not_found', 'The employee does not exist or is not visible');
    if (i.direction === 'onboarding' && e[0].status !== 'active')
      throw new CommandError('validation', 'Onboarding is for an active employee');
    if (i.direction === 'offboarding' && !['on_notice', 'left'].includes(e[0].status))
      throw new CommandError('validation', 'Offboarding needs a last working day: end the employment first');
    const r = await openCaseTx(ctx, { employeeId: i.employeeId, direction: i.direction });
    if (!r.caseId) throw new CommandError('validation', 'No checklist template applies to this person');
    return r;
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Progress
type Progress = {
  required_total: number;
  required_open: number;
  unreturned: number;
  areas: string[];
  signed: string[];
};
const progressOf = (ctx: CommandContext, caseId: string) =>
  one<Progress>(ctx, 'select * from hr.case_progress($1)', [caseId]);

/** Moves a case to completed (onboarding) or cleared (offboarding) when its conditions hold, and back when they no longer do. */
async function refresh(ctx: CommandContext, caseId: string) {
  const c = await caseOf(ctx, caseId);
  if (c.status === 'closed') return c.status;
  const p = await progressOf(ctx, caseId);
  if (c.direction === 'onboarding') {
    if (c.status === 'open' && p.required_open === 0) {
      await rows(
        ctx,
        `update hr.employee_case set status='completed', completed_at=now() where company_id=$1 and id=$2`,
        [ctx.companyId, caseId],
      );
      await ctx.emit('hr.onboarding.completed', { caseId, employeeId: c.employee_id });
      return 'completed';
    }
    return c.status;
  }
  const allSigned = p.areas.every((a) => p.signed.includes(a));
  const cleared = allSigned && p.unreturned === 0 && (p.areas.length > 0 || p.required_open === 0);
  if (cleared && c.status === 'open') {
    const at = await today(ctx);
    await rows(
      ctx,
      `update hr.employee_case set status='cleared', cleared_at=now() where company_id=$1 and id=$2`,
      [ctx.companyId, caseId],
    );
    await ctx.emit('hr.offboarding.cleared', { caseId, employeeId: c.employee_id, clearedOn: at });
    return 'cleared';
  }
  if (!cleared && c.status === 'cleared') {
    await rows(
      ctx,
      `update hr.employee_case set status='open', cleared_at=null where company_id=$1 and id=$2`,
      [ctx.companyId, caseId],
    );
    return 'open';
  }
  return c.status;
}

type ItemRow = {
  id: string;
  case_id: string;
  employee_id: string;
  direction: Direction;
  status: string;
  required: boolean;
  action: string;
  owner_user_id: string | null;
  owner_role: string | null;
  clearance_area: string | null;
};
async function itemOf(ctx: CommandContext, id: string): Promise<ItemRow> {
  const r = await rows<ItemRow>(
    ctx,
    `select id, case_id, employee_id, direction, status, required, action, owner_user_id, owner_role, clearance_area
       from hr.case_item where company_id=$1 and id=$2 and active`,
    [ctx.companyId, id],
  );
  if (!r[0]) throw new CommandError('not_found', 'The item does not exist or is not yours');
  return r[0];
}
const ownsItem = async (ctx: CommandContext, it: ItemRow) =>
  (
    await one<{ ok: boolean }>(ctx, 'select hr.owns($1, $2, $3) as ok', [
      ctx.companyId,
      it.owner_user_id,
      it.owner_role,
    ])
  ).ok;
async function mustBeOpenCase(ctx: CommandContext, caseId: string) {
  const c = await caseOf(ctx, caseId);
  if (c.status === 'closed') throw new CommandError('validation', 'The case is closed');
  return c;
}

// ---------------------------------------------------------------------------------------------------------------
// Items
/** The owner (or HR) marks an item done (§3.1 step 4). The kind of item decides what must exist first. */
export const completeItem = defineCommand({
  name: 'hr.case_item.complete',
  permission: 'hr.case_item.complete',
  schema: z.object({ itemId: uuid, note: z.string().trim().optional() }),
  async handler(ctx, i) {
    const it = await itemOf(ctx, i.itemId);
    if (!(await ownsItem(ctx, it)) && !(await has(ctx, 'hr.case.edit')))
      throw new CommandError('forbidden', 'Only the owner of this item, or HR, can complete it');
    await mustBeOpenCase(ctx, it.case_id);
    if (it.status !== 'open') return { id: it.id, status: it.status, unchanged: true };
    if (it.action === 'issue_item') {
      if (it.direction === 'onboarding') {
        const r = await rows(
          ctx,
          'select 1 from hr.issued_item where company_id=$1 and case_item_id=$2 and active',
          [ctx.companyId, it.id],
        );
        if (!r[0])
          throw new CommandError(
            'validation',
            'Record what was issued first, or skip the item with a reason',
          );
      } else {
        const p = await progressOf(ctx, it.case_id);
        if (p.unreturned > 0)
          throw new CommandError(
            'validation',
            `${p.unreturned} issued item(s) are neither returned nor marked lost`,
          );
      }
    }
    if (it.action === 'exit_interview')
      throw new CommandError(
        'validation',
        'The exit interview item is done by recording the interview, or skipped',
      );
    await rows(
      ctx,
      `update hr.case_item set status='done', done_by=$3, done_at=now(), note=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, it.id, ctx.actor.userId, i.note ?? null],
    );
    await ctx.emit('hr.case_item.done', { itemId: it.id, caseId: it.case_id });
    const status = await refresh(ctx, it.case_id);
    return { id: it.id, status: 'done', caseStatus: status };
  },
});

/** Skipping needs a reason; a required item is skipped by HR only, never by its own owner (§3.1 step 4, §5 rule 4). */
export const skipItem = defineCommand({
  name: 'hr.case_item.skip',
  permission: 'hr.case_item.complete',
  schema: z.object({ itemId: uuid, reason }),
  async handler(ctx, i) {
    const it = await itemOf(ctx, i.itemId);
    const hr = await has(ctx, 'hr.case.edit');
    if (it.required && !hr)
      throw new CommandError(
        'forbidden',
        'A required item cannot be skipped by its owner; ask the HR officer',
      );
    if (!hr && !(await ownsItem(ctx, it)))
      throw new CommandError('forbidden', 'Only the owner of this item, or HR, can skip it');
    await mustBeOpenCase(ctx, it.case_id);
    if (it.status !== 'open') throw new CommandError('validation', 'The item is no longer open');
    await rows(
      ctx,
      `update hr.case_item set status='skipped', done_by=$3, done_at=now(), skip_reason=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, it.id, ctx.actor.userId, i.reason],
    );
    const status = await refresh(ctx, it.case_id);
    return { id: it.id, status: 'skipped', caseStatus: status };
  },
});

/** HR gives an open item to a named person or a role queue. */
export const assignItem = defineCommand({
  name: 'hr.case_item.assign',
  permission: 'hr.case.edit',
  schema: z
    .object({
      itemId: uuid,
      userId: uuid.optional(),
      role: z
        .string()
        .regex(/^[a-z_]+$/)
        .optional(),
    })
    .refine((v) => Boolean(v.userId) !== Boolean(v.role), 'Choose a person or a role queue'),
  async handler(ctx, i) {
    const it = await itemOf(ctx, i.itemId);
    await mustBeOpenCase(ctx, it.case_id);
    if (it.status !== 'open') throw new CommandError('validation', 'The item is no longer open');
    if (i.userId) {
      const m = await rows(
        ctx,
        `select 1 from core.membership where company_id=$1 and user_id=$2 and active and status='active'`,
        [ctx.companyId, i.userId],
      );
      if (!m[0]) throw new CommandError('validation', 'That person is not a member of this company');
    }
    await rows(
      ctx,
      `update hr.case_item set owner_kind=$3, owner_user_id=$4, owner_role=$5 where company_id=$1 and id=$2`,
      [ctx.companyId, it.id, i.userId ? 'user' : 'role', i.userId ?? null, i.role ?? null],
    );
    return { id: it.id };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Clearance
/** Whether the signed-in person is the employee of the case (a definer check: item owners cannot read the employee). */
const isLeaver = async (ctx: CommandContext, employeeId: string) =>
  (await one<{ ok: boolean }>(ctx, 'select hr.is_self($1, $2) as ok', [ctx.companyId, employeeId])).ok;

/**
 * An area signs that the leaver owes nothing (§3.2 step 3). The signer holds the clearance right or owns an item of the
 * area; never the leaver (§5 rule 7). The assets area also needs every issued item returned or marked lost (rule 5).
 */
export const signClearance = defineCommand({
  name: 'hr.clearance.sign',
  permission: 'hr.case_item.complete',
  schema: z.object({ caseId: uuid, area: z.string().regex(/^[a-z_]+$/) }),
  async handler(ctx, i) {
    const c = await mustBeOpenCase(ctx, i.caseId);
    if (c.direction !== 'offboarding')
      throw new CommandError('validation', 'Clearance belongs to offboarding');
    if (await isLeaver(ctx, c.employee_id))
      throw new CommandError('forbidden', 'Nobody signs a clearance on their own record');
    const p = await progressOf(ctx, c.id);
    if (!p.areas.includes(i.area))
      throw new CommandError('validation', `This case has no clearance area "${i.area}"`);
    if (p.signed.includes(i.area))
      throw new CommandError('validation', 'This area has already signed; withdraw it first');
    if (!(await has(ctx, 'hr.clearance.sign'))) {
      const own = await one<{ ok: boolean }>(
        ctx,
        `select exists (select 1 from hr.case_item i where i.company_id=$1 and i.case_id=$2 and i.clearance_area=$3 and i.active
                          and hr.owns(i.company_id, i.owner_user_id, i.owner_role)) as ok`,
        [ctx.companyId, c.id, i.area],
      );
      if (!own.ok)
        throw new CommandError(
          'forbidden',
          'Only the owner of this area, or a holder of the clearance right, can sign it',
        );
    }
    const open = await one<{ n: number }>(ctx, 'select hr.area_open_items($1, $2) as n', [c.id, i.area]);
    if (open.n > 0)
      throw new CommandError('validation', `${open.n} required item(s) of this area are still open`);
    if (i.area === 'assets' && p.unreturned > 0)
      throw new CommandError(
        'validation',
        `${p.unreturned} issued item(s) are neither returned nor marked lost`,
      );
    const s = await one<{ id: string }>(
      ctx,
      `insert into hr.clearance_signature (company_id, case_id, employee_id, area, signed_by) values ($1,$2,$3,$4,$5) returning id`,
      [ctx.companyId, c.id, c.employee_id, i.area, ctx.actor.userId],
    );
    const status = await refresh(ctx, c.id);
    return { id: s.id, caseStatus: status };
  },
});

/** A signature is withdrawn by its signer or a holder of the clearance right, with a reason (acceptance 7). */
export const withdrawClearance = defineCommand({
  name: 'hr.clearance.withdraw',
  permission: 'hr.case_item.complete',
  schema: z.object({ caseId: uuid, area: z.string().regex(/^[a-z_]+$/), reason }),
  async handler(ctx, i) {
    const c = await mustBeOpenCase(ctx, i.caseId);
    const s = await rows<{ id: string; signed_by: string }>(
      ctx,
      `select id, signed_by from hr.clearance_signature
        where company_id=$1 and case_id=$2 and area=$3 and active and withdrawn_at is null`,
      [ctx.companyId, c.id, i.area],
    );
    if (!s[0]) throw new CommandError('validation', 'This area has not signed');
    if (s[0].signed_by !== ctx.actor.userId && !(await has(ctx, 'hr.clearance.sign')))
      throw new CommandError(
        'forbidden',
        'Only the signer, or a holder of the clearance right, can withdraw it',
      );
    await rows(
      ctx,
      `update hr.clearance_signature set withdrawn_by=$3, withdrawn_at=now(), reason=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, s[0].id, ctx.actor.userId, i.reason],
    );
    const status = await refresh(ctx, c.id);
    return { id: s[0].id, caseStatus: status };
  },
});

/**
 * The HR manager lets the final settlement go ahead before the case is cleared (§5 rule 6). The reason is kept on the
 * case, shown on the settlement and logged with the command.
 */
export const overrideClearance = defineCommand({
  name: 'hr.clearance.override',
  permission: 'hr.clearance.override',
  schema: z.object({ caseId: uuid, reason }),
  async handler(ctx, i) {
    const c = await mustBeOpenCase(ctx, i.caseId);
    if (c.direction !== 'offboarding')
      throw new CommandError('validation', 'The gate belongs to offboarding');
    if (await isLeaver(ctx, c.employee_id))
      throw new CommandError('forbidden', 'Nobody overrides the gate on their own record');
    if (c.status === 'cleared')
      throw new CommandError('validation', 'The case is cleared; no override is needed');
    await rows(
      ctx,
      `update hr.employee_case set gate_override_by=$3, gate_override_at=now(), gate_override_reason=$4 where company_id=$1 and id=$2`,
      [ctx.companyId, c.id, ctx.actor.userId, i.reason],
    );
    await ctx.emit('hr.clearance.overridden', { caseId: c.id, employeeId: c.employee_id });
    return { id: c.id };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Issued items (the plain stand-in of decision 2)
async function canHandleItems(ctx: CommandContext, employeeId: string, caseItemId?: string) {
  if (await has(ctx, 'hr.case.edit')) return;
  if (caseItemId) {
    const it = await itemOf(ctx, caseItemId);
    if (it.employee_id === employeeId && it.action === 'issue_item' && (await ownsItem(ctx, it))) return;
  }
  throw new CommandError('forbidden', 'Only HR, or the owner of the equipment item, records issued items');
}

export const issueItem = defineCommand({
  name: 'hr.issued_item.issue',
  permission: 'hr.case_item.complete',
  schema: z.object({
    employeeId: uuid,
    description: z.string().trim().min(2),
    reference: z.string().trim().optional(),
    issuedOn: iso,
    caseItemId: uuid.optional(),
  }),
  async handler(ctx, i) {
    await canHandleItems(ctx, i.employeeId, i.caseItemId);
    const r = await one<{ id: string }>(
      ctx,
      `insert into hr.issued_item (company_id, employee_id, description, reference, issued_on, case_item_id)
       values ($1,$2,$3,$4,$5,$6) returning id`,
      [ctx.companyId, i.employeeId, i.description, i.reference || null, i.issuedOn, i.caseItemId ?? null],
    );
    return r;
  },
});

export const returnItem = defineCommand({
  name: 'hr.issued_item.return',
  permission: 'hr.case_item.complete',
  schema: z.object({
    issuedItemId: uuid,
    returnedOn: iso,
    condition: z.enum(['good', 'damaged', 'lost']),
    note: z.string().trim().optional(),
    caseItemId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const x = await rows<{ employee_id: string; returned_on: string | null; issued_on: string }>(
      ctx,
      `select employee_id, returned_on::text, issued_on::text from hr.issued_item where company_id=$1 and id=$2 and active`,
      [ctx.companyId, i.issuedItemId],
    );
    if (!x[0]) throw new CommandError('not_found', 'The issued item does not exist or is not visible');
    await canHandleItems(ctx, x[0].employee_id, i.caseItemId);
    if (x[0].returned_on) throw new CommandError('validation', 'The item is already returned');
    if (i.returnedOn < x[0].issued_on)
      throw new CommandError('validation', 'An item cannot come back before it was issued');
    if (i.condition === 'lost' && (!i.note || i.note.length < 3))
      throw new CommandError('validation', 'A lost item needs a note for finance');
    await rows(
      ctx,
      `update hr.issued_item set returned_on=$3, condition=$4, note=$5, return_case_item_id=$6 where company_id=$1 and id=$2`,
      [ctx.companyId, i.issuedItemId, i.returnedOn, i.condition, i.note ?? null, i.caseItemId ?? null],
    );
    // A return may complete the offboarding equipment case: refresh any open offboarding case of the employee.
    const c = await rows<{ id: string }>(
      ctx,
      `select id from hr.employee_case where company_id=$1 and employee_id=$2 and direction='offboarding' and active and status <> 'closed'`,
      [ctx.companyId, x[0].employee_id],
    );
    for (const r of c) await refresh(ctx, r.id);
    if (i.condition === 'lost')
      await ctx.emit('hr.issued_item.lost', { issuedItemId: i.issuedItemId, employeeId: x[0].employee_id });
    return { id: i.issuedItemId };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Exit interview (decision 5: optional, HR manager only, never an input to a rating or score)
export const recordExitInterview = defineCommand({
  name: 'hr.exit_interview.record',
  permission: 'hr.exit_interview.view',
  schema: z.object({
    caseId: uuid,
    heldOn: iso,
    reasons: z.array(z.enum(EXIT_REASONS)).default([]),
    notes: z.string().trim().optional(),
  }),
  async handler(ctx, i) {
    const c = await mustBeOpenCase(ctx, i.caseId);
    if (c.direction !== 'offboarding')
      throw new CommandError('validation', 'The exit interview belongs to offboarding');
    if (await isLeaver(ctx, c.employee_id))
      throw new CommandError('forbidden', 'Nobody records their own exit interview');
    const r = await one<{ id: string }>(
      ctx,
      `insert into hr.exit_interview (company_id, case_id, employee_id, interviewer_id, held_on, reasons, notes)
       values ($1,$2,$3,$4,$5,$6,$7)
       on conflict (company_id, case_id) where active
       do update set held_on = excluded.held_on, reasons = excluded.reasons, notes = excluded.notes returning id`,
      [
        ctx.companyId,
        c.id,
        c.employee_id,
        ctx.actor.userId,
        i.heldOn,
        [...new Set(i.reasons)],
        i.notes || null,
      ],
    );
    await rows(
      ctx,
      `update hr.case_item set status='done', done_by=$3, done_at=now()
        where company_id=$1 and case_id=$2 and action='exit_interview' and status='open' and active`,
      [ctx.companyId, c.id, ctx.actor.userId],
    );
    await refresh(ctx, c.id);
    return r;
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Closing
/**
 * Closes a case (§3.2 step 5). A completed onboarding, or a cleared offboarding after the last working day, closes with
 * the case right. Anything else needs the HR manager's override right and a reason, and the open items are listed.
 */
export const closeCase = defineCommand({
  name: 'hr.case.close',
  permission: 'hr.case.edit',
  schema: z.object({ caseId: uuid, reason: z.string().trim().optional() }),
  async handler(ctx, i) {
    const c = await caseOf(ctx, i.caseId);
    if (c.status === 'closed') return { id: c.id, status: 'closed', unchanged: true };
    const now = await today(ctx);
    const normal = c.status === 'completed' || (c.status === 'cleared' && now > c.anchor_date);
    let open: unknown = null;
    if (!normal) {
      if (!(await has(ctx, 'hr.clearance.override')))
        throw new CommandError(
          'forbidden',
          c.direction === 'offboarding'
            ? 'Only the HR manager closes a case that is not cleared, or before the last working day has passed'
            : 'Only the HR manager closes an onboarding case that is not completed',
        );
      if (!i.reason || i.reason.length < 3)
        throw new CommandError('validation', 'A reason is needed to close this case');
      open = await rows(
        ctx,
        `select title_en, title_ar, owner_user_id, owner_role, due_on::text, required from hr.case_item
          where company_id=$1 and case_id=$2 and status='open' and active order by sort_order`,
        [ctx.companyId, c.id],
      );
    }
    await rows(
      ctx,
      `update hr.employee_case set status='closed', closed_at=now(), closed_by=$3, closed_reason=$4, open_at_close=$5
        where company_id=$1 and id=$2`,
      [ctx.companyId, c.id, ctx.actor.userId, i.reason ?? null, open === null ? null : JSON.stringify(open)],
    );
    await ctx.emit('hr.case.closed', { caseId: c.id, employeeId: c.employee_id, direction: c.direction });
    return { id: c.id, status: 'closed', openItems: Array.isArray(open) ? open.length : 0 };
  },
});

// ---------------------------------------------------------------------------------------------------------------
/** The seeded templates of §9: a short onboarding and a short offboarding, marked "to confirm" by the owner. */
export const SEED_TEMPLATES: {
  code: string;
  direction: Direction;
  nameEn: string;
  nameAr: string;
  items: TemplateItemInput[];
}[] = [
  {
    code: 'standard_onboarding',
    direction: 'onboarding',
    nameEn: 'Standard onboarding',
    nameAr: 'التعيين المعتاد',
    items: [
      {
        titleEn: 'Collect missing documents',
        titleAr: 'استكمال الوثائق الناقصة',
        ownerKind: 'hr',
        offsetDays: -7,
        action: 'collect_document',
      },
      {
        titleEn: 'Attach the signed contract copy',
        titleAr: 'إرفاق نسخة العقد الموقعة',
        ownerKind: 'hr',
        offsetDays: 0,
      },
      { titleEn: 'Confirm the bank account', titleAr: 'تأكيد الحساب البنكي', ownerKind: 'hr', offsetDays: 0 },
      {
        titleEn: 'Issue workstation and equipment',
        titleAr: 'تسليم مكان العمل والعهدة',
        ownerKind: 'hr',
        offsetDays: 0,
        action: 'issue_item',
      },
      {
        titleEn: 'Request accounts and access',
        titleAr: 'طلب الحسابات والصلاحيات',
        ownerKind: 'hr',
        offsetDays: -3,
      },
      {
        titleEn: 'Welcome meeting with the manager',
        titleAr: 'لقاء ترحيبي مع المدير',
        ownerKind: 'manager',
        offsetDays: 0,
      },
      {
        titleEn: 'Safety briefing',
        titleAr: 'تعريف بالسلامة',
        ownerKind: 'hr',
        offsetDays: 1,
        required: false,
      },
      {
        titleEn: 'Set the probation review date',
        titleAr: 'تحديد موعد تقييم فترة التجربة',
        ownerKind: 'manager',
        offsetDays: 7,
      },
    ],
  },
  {
    code: 'standard_offboarding',
    direction: 'offboarding',
    nameEn: 'Standard offboarding',
    nameAr: 'إنهاء الخدمة المعتاد',
    items: [
      {
        titleEn: 'Hand over work and open tasks',
        titleAr: 'تسليم الأعمال والمهام المفتوحة',
        ownerKind: 'manager',
        offsetDays: -5,
        clearanceArea: 'manager',
      },
      {
        titleEn: 'Equipment and cards returned',
        titleAr: 'إعادة العهدة والبطاقات',
        ownerKind: 'hr',
        offsetDays: 0,
        clearanceArea: 'assets',
        action: 'issue_item',
      },
      {
        titleEn: 'Accounts and access closed',
        titleAr: 'إغلاق الحسابات والصلاحيات',
        ownerKind: 'hr',
        offsetDays: 0,
        clearanceArea: 'it',
      },
      {
        titleEn: 'Custody and petty cash settled',
        titleAr: 'تسوية العهد النقدية والمصروفات النثرية',
        ownerKind: 'role',
        ownerRole: 'finance_manager',
        offsetDays: -2,
        clearanceArea: 'finance',
      },
      {
        titleEn: 'Outstanding advances and claims listed',
        titleAr: 'حصر السلف والمطالبات القائمة',
        ownerKind: 'role',
        ownerRole: 'finance_manager',
        offsetDays: -2,
        clearanceArea: 'finance',
      },
      {
        titleEn: 'Offer an exit interview',
        titleAr: 'عرض مقابلة نهاية الخدمة',
        ownerKind: 'hr',
        offsetDays: -3,
        required: false,
        action: 'exit_interview',
      },
      {
        titleEn: 'Experience letter requested',
        titleAr: 'طلب شهادة الخبرة',
        ownerKind: 'hr',
        offsetDays: 0,
        required: false,
        clearanceArea: 'hr',
      },
      {
        titleEn: 'Personnel file complete',
        titleAr: 'اكتمال الملف الوظيفي',
        ownerKind: 'hr',
        offsetDays: 0,
        clearanceArea: 'hr',
      },
    ],
  },
];
