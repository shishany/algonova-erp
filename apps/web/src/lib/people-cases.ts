import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the onboarding and offboarding screens (onboarding-and-offboarding.md §7). Every read runs with the caller's
// rights: HR sees every case; a manager or another item owner sees the cases they have an item in and their own items
// only; nobody but the HR manager role reads exit interview notes. Writes are commands in `app/(app)/hr/actions.ts`.
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => fn(c as unknown as Q));
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const str = (v: unknown) => String(v ?? '');
const num = (v: unknown) => Number(v ?? 0);

export interface CasePerms {
  view: boolean;
  create: boolean;
  edit: boolean;
  complete: boolean;
  sign: boolean;
  override: boolean;
  exitInterview: boolean;
  checklistView: boolean;
  checklistCreate: boolean;
}
const PERM_KEYS: Record<keyof CasePerms, string> = {
  view: 'hr.case.view',
  create: 'hr.case.create',
  edit: 'hr.case.edit',
  complete: 'hr.case_item.complete',
  sign: 'hr.clearance.sign',
  override: 'hr.clearance.override',
  exitInterview: 'hr.exit_interview.view',
  checklistView: 'hr.checklist.view',
  checklistCreate: 'hr.checklist.create',
};
async function perms(c: Q): Promise<CasePerms> {
  const r = await c.query(
    `select k, core.has_permission(core.current_company_id(), k) as ok from unnest($1::text[]) as k`,
    [Object.values(PERM_KEYS)],
  );
  const held = new Set(r.rows.filter((x) => x.ok === true).map((x) => str(x.k)));
  return Object.fromEntries(
    Object.entries(PERM_KEYS).map(([k, key]) => [k, held.has(key)]),
  ) as unknown as CasePerms;
}
const todayRiyadh = async (c: Q) =>
  str((await c.query(`select core.business_date()::text as today`)).rows[0]?.today);

export type Direction = 'onboarding' | 'offboarding';
export type CaseStatus = 'open' | 'completed' | 'cleared' | 'closed';
export interface CaseCard {
  id: string;
  employeeId: string;
  number: string | null;
  nameEn: string;
  nameAr: string;
  direction: Direction;
  status: CaseStatus;
  anchorDate: string;
  requiredTotal: number;
  requiredDone: number;
  overdueItems: number;
  /** An onboarding case still open after the probation end date (setting `onboarding_overdue_after_probation`). */
  pastProbation: boolean;
  next: { titleEn: string; titleAr: string; dueOn: string } | null;
  overridden: boolean;
}

// Counts read through the definer `hr.case_progress`, so an item owner sees the progress without the other items.
const CASE_SQL = `
  select c.id, c.employee_id, c.direction, c.status, c.anchor_date::text, c.gate_override_by is not null as overridden,
         pp.employee_number, pp.name_en, pp.name_ar, pr.required_total, pr.required_open,
         (select count(*) from hr.case_item i where i.company_id = c.company_id and i.case_id = c.id and i.active
             and i.status = 'open' and i.due_on < $2::date) as overdue,
         (select json_build_object('titleEn', i.title_en, 'titleAr', i.title_ar, 'dueOn', i.due_on::text)
            from hr.case_item i where i.company_id = c.company_id and i.case_id = c.id and i.active and i.status = 'open'
           order by i.due_on, i.sort_order limit 1) as next,
         (c.direction = 'onboarding' and c.status = 'open'
          and coalesce((select s.value from hr.setting s where s.company_id = c.company_id and s.key = 'onboarding_overdue_after_probation'
                          and s.active and s.valid_from <= $2::date order by s.valid_from desc limit 1), 'true') = 'true'
          and exists (select 1 from hr.contract_term t join hr.contract k on k.company_id = t.company_id and k.id = t.contract_id
                       where t.company_id = c.company_id and t.employee_id = c.employee_id and t.active and k.period_id = c.period_id
                         and t.probation_ends_on is not null and t.probation_ends_on < $2::date)) as past_probation
    from hr.employee_case c
    cross join lateral hr.case_person(c.id) pp
    cross join lateral hr.case_progress(c.id) pr
   where c.company_id = $1 and c.active`;
const toCard = (x: Record<string, unknown>): CaseCard => {
  const next = x.next as { titleEn: string; titleAr: string; dueOn: string } | null;
  return {
    id: str(x.id),
    employeeId: str(x.employee_id),
    number: s(x.employee_number),
    nameEn: str(x.name_en),
    nameAr: str(x.name_ar),
    direction: str(x.direction) as Direction,
    status: str(x.status) as CaseStatus,
    anchorDate: str(x.anchor_date),
    requiredTotal: num(x.required_total),
    requiredDone: num(x.required_total) - num(x.required_open),
    overdueItems: num(x.overdue),
    pastProbation: x.past_probation === true,
    next: next ?? null,
    overridden: x.overridden === true,
  };
};

export interface CasesPage {
  today: string;
  perms: CasePerms;
  cases: CaseCard[];
}
export async function loadCases(actor: Actor, companyId: string): Promise<CasesPage> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const r = await c.query(`${CASE_SQL} order by c.status = 'closed', c.anchor_date desc`, [
      companyId,
      today,
    ]);
    return { today, perms: await perms(c), cases: r.rows.map(toCard) };
  });
}

/** The People overview tiles (§7): open onboarding, offboarding not cleared, overdue items. */
export interface CaseCounts {
  openOnboarding: number;
  offboardingNotCleared: number;
  overdueItems: number;
}
export async function loadCaseCounts(actor: Actor, companyId: string): Promise<CaseCounts | null> {
  return run(actor, companyId, async (c) => {
    if (!(await perms(c)).view) return null;
    const r = (
      await c.query(
        `select
           (select count(*) from hr.employee_case x where x.company_id = $1 and x.active and x.direction = 'onboarding' and x.status = 'open') as onb,
           (select count(*) from hr.employee_case x where x.company_id = $1 and x.active and x.direction = 'offboarding' and x.status = 'open') as off,
           (select count(*) from hr.case_item i join hr.employee_case x on x.company_id = i.company_id and x.id = i.case_id
             where i.company_id = $1 and i.active and i.status = 'open' and x.status <> 'closed'
               and i.due_on < core.business_date()) as overdue`,
        [companyId],
      )
    ).rows[0];
    return {
      openOnboarding: num(r?.onb),
      offboardingNotCleared: num(r?.off),
      overdueItems: num(r?.overdue),
    };
  });
}

export interface CaseItemRow {
  id: string;
  titleEn: string;
  titleAr: string;
  ownerKind: string;
  ownerUserId: string | null;
  ownerRole: string | null;
  ownerName: Name;
  mine: boolean;
  dueOn: string;
  required: boolean;
  area: string | null;
  action: 'task' | 'issue_item' | 'collect_document' | 'exit_interview';
  status: 'open' | 'done' | 'skipped';
  doneAt: string | null;
  doneByName: Name;
  skipReason: string | null;
  note: string | null;
}
export interface IssuedItemRow {
  id: string;
  description: string;
  reference: string | null;
  issuedOn: string;
  returnedOn: string | null;
  condition: 'good' | 'damaged' | 'lost' | null;
  note: string | null;
}
export interface SignatureRow {
  area: string;
  signedByName: Name;
  signedAt: string;
  withdrawnAt: string | null;
  withdrawnByName: Name;
  reason: string | null;
}
export interface CaseDetail extends CaseCard {
  today: string;
  perms: CasePerms;
  isSelf: boolean;
  leavingKind: string | null;
  openedAt: string;
  closedAt: string | null;
  closedReason: string | null;
  overrideReason: string | null;
  items: CaseItemRow[];
  issued: IssuedItemRow[] | null;
  areas: string[];
  signatures: SignatureRow[];
  unreturned: number;
  exitInterview: { heldOn: string; reasons: string[]; notes: string | null } | null;
  /** Members who can be given an item (HR only). */
  members: { id: string; name: Name }[];
}

/** A person's display name in both languages, from the core's user list (names are data, not labels). */
export type Name = { en: string; ar: string } | null;
const USER_NAME = (col: string) =>
  `(select json_build_object('en', coalesce(nullif(u.display_name_en, ''), u.email),
                             'ar', coalesce(nullif(u.display_name_ar, ''), nullif(u.display_name_en, ''), u.email))
      from core.app_user u where u.id = ${col})`;
const nameOf = (v: unknown): Name => (v ? (v as { en: string; ar: string }) : null);

export async function loadCase(actor: Actor, companyId: string, id: string): Promise<CaseDetail | null> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const pm = await perms(c);
    const head = (await c.query(`${CASE_SQL} and c.id = $3`, [companyId, today, id])).rows[0];
    if (!head) return null;
    const more = (
      await c.query(
        `select c.leaving_kind, c.opened_at::text, c.closed_at::text, c.closed_reason, c.gate_override_reason,
                hr.is_self(c.company_id, c.employee_id) as is_self, pr.areas, pr.unreturned
           from hr.employee_case c cross join lateral hr.case_progress(c.id) pr where c.company_id = $1 and c.id = $2`,
        [companyId, id],
      )
    ).rows[0];
    if (!more) return null;
    const items = (
      await c.query(
        `select i.id, i.title_en, i.title_ar, i.owner_kind, i.owner_user_id, i.owner_role, i.due_on::text, i.required,
                i.clearance_area, i.action, i.status, i.done_at::text, i.skip_reason, i.note,
                hr.owns(i.company_id, i.owner_user_id, i.owner_role) as mine,
                ${USER_NAME('i.owner_user_id')} as owner_name, ${USER_NAME('i.done_by')} as done_by_name
           from hr.case_item i where i.company_id = $1 and i.case_id = $2 and i.active order by i.sort_order`,
        [companyId, id],
      )
    ).rows.map(
      (x): CaseItemRow => ({
        id: str(x.id),
        titleEn: str(x.title_en),
        titleAr: str(x.title_ar),
        ownerKind: str(x.owner_kind),
        ownerUserId: s(x.owner_user_id),
        ownerRole: s(x.owner_role),
        ownerName: nameOf(x.owner_name),
        mine: x.mine === true,
        dueOn: str(x.due_on),
        required: x.required === true,
        area: s(x.clearance_area),
        action: str(x.action) as CaseItemRow['action'],
        status: str(x.status) as CaseItemRow['status'],
        doneAt: s(x.done_at),
        doneByName: nameOf(x.done_by_name),
        skipReason: s(x.skip_reason),
        note: s(x.note),
      }),
    );
    const issuedRows = (
      await c.query(
        `select id, description, reference, issued_on::text, returned_on::text, condition, note from hr.issued_item
          where company_id = $1 and employee_id = $2 and active order by issued_on, created_at`,
        [companyId, str(head.employee_id)],
      )
    ).rows;
    const signatures = (
      await c.query(
        `select area, signed_at::text, withdrawn_at::text, reason, ${USER_NAME('signed_by')} as signed_by_name,
                ${USER_NAME('withdrawn_by')} as withdrawn_by_name
           from hr.clearance_signature where company_id = $1 and case_id = $2 and active order by signed_at`,
        [companyId, id],
      )
    ).rows.map(
      (x): SignatureRow => ({
        area: str(x.area),
        signedAt: str(x.signed_at),
        signedByName: nameOf(x.signed_by_name),
        withdrawnAt: s(x.withdrawn_at),
        withdrawnByName: nameOf(x.withdrawn_by_name),
        reason: s(x.reason),
      }),
    );
    let exitInterview: CaseDetail['exitInterview'] = null;
    if (pm.exitInterview) {
      const x = (
        await c.query(
          `select held_on::text, reasons, notes from hr.exit_interview where company_id = $1 and case_id = $2 and active`,
          [companyId, id],
        )
      ).rows[0];
      if (x)
        exitInterview = { heldOn: str(x.held_on), reasons: (x.reasons as string[]) ?? [], notes: s(x.notes) };
    }
    const members = pm.edit
      ? (
          await c.query(
            `select m.user_id, ${USER_NAME('m.user_id')} as name from core.membership m
              where m.company_id = $1 and m.active and m.status = 'active'`,
            [companyId],
          )
        ).rows.map((x) => ({ id: str(x.user_id), name: nameOf(x.name) }))
      : [];
    return {
      ...toCard(head),
      today,
      perms: pm,
      isSelf: more.is_self === true,
      leavingKind: s(more.leaving_kind),
      openedAt: str(more.opened_at),
      closedAt: s(more.closed_at),
      closedReason: s(more.closed_reason),
      overrideReason: s(more.gate_override_reason),
      items,
      // The issued items are HR's and the employee's own; an owner who cannot read them sees none (null hides the card).
      issued:
        pm.view || more.is_self === true || issuedRows.length > 0
          ? issuedRows.map((x) => ({
              id: str(x.id),
              description: str(x.description),
              reference: s(x.reference),
              issuedOn: str(x.issued_on),
              returnedOn: s(x.returned_on),
              condition: s(x.condition) as IssuedItemRow['condition'],
              note: s(x.note),
            }))
          : null,
      areas: (more.areas as string[]) ?? [],
      signatures,
      unreturned: num(more.unreturned),
      exitInterview,
      members,
    };
  });
}

/** My items (§7): the open items assigned to the signed-in person or a queue they hold, across every case they can see. */
export interface MyItem {
  id: string;
  caseId: string;
  direction: Direction;
  nameEn: string;
  nameAr: string;
  number: string | null;
  titleEn: string;
  titleAr: string;
  dueOn: string;
  required: boolean;
  area: string | null;
  action: CaseItemRow['action'];
}
export async function loadMyItems(
  actor: Actor,
  companyId: string,
): Promise<{ today: string; perms: CasePerms; items: MyItem[] }> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const r = await c.query(
      `select i.id, i.case_id, i.direction, i.title_en, i.title_ar, i.due_on::text, i.required, i.clearance_area, i.action,
              pp.employee_number, pp.name_en, pp.name_ar
         from hr.case_item i
         join hr.employee_case x on x.company_id = i.company_id and x.id = i.case_id
         cross join lateral hr.case_person(i.case_id) pp
        where i.company_id = $1 and i.active and i.status = 'open' and x.status <> 'closed'
          and hr.owns(i.company_id, i.owner_user_id, i.owner_role)
        order by i.due_on, i.sort_order`,
      [companyId],
    );
    return {
      today,
      perms: await perms(c),
      items: r.rows.map((x) => ({
        id: str(x.id),
        caseId: str(x.case_id),
        direction: str(x.direction) as Direction,
        nameEn: str(x.name_en),
        nameAr: str(x.name_ar),
        number: s(x.employee_number),
        titleEn: str(x.title_en),
        titleAr: str(x.title_ar),
        dueOn: str(x.due_on),
        required: x.required === true,
        area: s(x.clearance_area),
        action: str(x.action) as CaseItemRow['action'],
      })),
    };
  });
}

/** The checklist templates (§7): every version with its items, the current one first. */
export interface TemplateRow {
  id: string;
  code: string;
  direction: Direction;
  nameEn: string;
  nameAr: string;
  leavingKind: string | null;
  departmentId: string | null;
  departmentEn: string | null;
  departmentAr: string | null;
  validFrom: string;
  validTo: string | null;
  sourceRef: string;
  used: number;
  items: {
    titleEn: string;
    titleAr: string;
    ownerKind: string;
    ownerRole: string | null;
    offsetDays: number;
    required: boolean;
    area: string | null;
    action: string;
  }[];
}
export async function loadTemplates(
  actor: Actor,
  companyId: string,
): Promise<{ today: string; perms: CasePerms; templates: TemplateRow[] } | null> {
  return run(actor, companyId, async (c) => {
    const pm = await perms(c);
    if (!pm.checklistView) return null;
    const r = await c.query(
      `select t.id, t.code, t.direction, t.name_en, t.name_ar, t.leaving_kind, t.department_id, d.name_en as dept_en, d.name_ar as dept_ar,
              t.valid_from::text, t.valid_to::text, t.source_ref,
              (select count(*) from hr.employee_case c where c.company_id = t.company_id and c.template_id = t.id) as used,
              coalesce((select json_agg(json_build_object('titleEn', i.title_en, 'titleAr', i.title_ar, 'ownerKind', i.owner_kind,
                         'ownerRole', i.owner_role, 'offsetDays', i.offset_days, 'required', i.required, 'area', i.clearance_area,
                         'action', i.action) order by i.sort_order)
                 from hr.checklist_template_item i where i.company_id = t.company_id and i.template_id = t.id and i.active), '[]') as items
         from hr.checklist_template t left join org.department d on d.company_id = t.company_id and d.id = t.department_id
        where t.company_id = $1 and t.active
        order by t.direction, t.code, t.valid_from desc`,
      [companyId],
    );
    return {
      today: await todayRiyadh(c),
      perms: pm,
      templates: r.rows.map((x) => ({
        id: str(x.id),
        code: str(x.code),
        direction: str(x.direction) as Direction,
        nameEn: str(x.name_en),
        nameAr: str(x.name_ar),
        leavingKind: s(x.leaving_kind),
        departmentId: s(x.department_id),
        departmentEn: s(x.dept_en),
        departmentAr: s(x.dept_ar),
        validFrom: str(x.valid_from),
        validTo: s(x.valid_to),
        sourceRef: str(x.source_ref),
        used: num(x.used),
        items: (x.items as TemplateRow['items']) ?? [],
      })),
    };
  });
}

/** The cases of one employee, for the card's tab (§7: the case page is also a tab on the employee card). */
export async function loadEmployeeCases(
  actor: Actor,
  companyId: string,
  employeeId: string,
): Promise<CaseCard[]> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const r = await c.query(`${CASE_SQL} and c.employee_id = $3 order by c.opened_at`, [
      companyId,
      today,
      employeeId,
    ]);
    return r.rows.map(toCard);
  });
}
