import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';

// Reads for the People screens (employees-and-contracts.md §7). Every read runs with the caller's rights (row-level
// security): a person without the pay right gets no pay rows, without the identity right no numbers, and a manager
// sees the team's employment card only. Plain data; amounts are decimal strings, never numbers. Writes are commands in
// `app/(app)/hr/actions.ts`, never here.
type Q = { query: (sql: string, params?: unknown[]) => Promise<{ rows: Record<string, unknown>[] }> };
const run = <T>(actor: Actor, companyId: string, fn: (c: Q) => Promise<T>) =>
  withActor(getPool(), actor, companyId, (c) => fn(c as unknown as Q));
const s = (v: unknown) => (v === null || v === undefined ? null : String(v));
const str = (v: unknown) => String(v ?? '');
const num = (v: unknown) => Number(v ?? 0);

const PARTY = (a: string) => ({
  en: `coalesce(${a}.name_en, nullif(btrim(concat_ws(' ', ${a}.first_name_en, ${a}.second_name_en, ${a}.third_name_en, ${a}.family_name_en)), ''), ${a}.code)`,
  ar: `coalesce(${a}.name_ar, nullif(btrim(concat_ws(' ', ${a}.first_name_ar, ${a}.second_name_ar, ${a}.third_name_ar, ${a}.family_name_ar)), ''), ${a}.name_en, ${a}.code)`,
});

/** The rights the screens ask about, so a button or a tab the person cannot use is absent, not greyed out. */
export interface PeoplePerms {
  salary: boolean;
  identity: boolean;
  create: boolean;
  approve: boolean;
  contractCreate: boolean;
  contractEdit: boolean;
  contractApprove: boolean;
  assignmentCreate: boolean;
  documentCreate: boolean;
  deactivate: boolean;
  positionCreate: boolean;
  gradeView: boolean;
}
const PERM_KEYS: Record<keyof PeoplePerms, string> = {
  salary: 'hr.salary.view',
  identity: 'hr.employee.view_identity',
  create: 'hr.employee.create',
  approve: 'hr.employee.approve',
  contractCreate: 'hr.contract.create',
  contractEdit: 'hr.contract.edit',
  contractApprove: 'hr.contract.approve',
  assignmentCreate: 'hr.assignment.create',
  documentCreate: 'hr.document.create',
  deactivate: 'hr.employee.deactivate',
  positionCreate: 'hr.position.create',
  gradeView: 'hr.grade.view',
};
async function perms(c: Q): Promise<PeoplePerms> {
  const keys = Object.values(PERM_KEYS);
  const r = await c.query(
    `select k, core.has_permission(core.current_company_id(), k) as ok from unnest($1::text[]) as k`,
    [keys],
  );
  const held = new Set(r.rows.filter((x) => x.ok === true).map((x) => str(x.k)));
  return Object.fromEntries(
    Object.entries(PERM_KEYS).map(([name, key]) => [name, held.has(key)]),
  ) as unknown as PeoplePerms;
}

const todayRiyadh = async (c: Q) =>
  str((await c.query(`select core.business_date()::text as today`)).rows[0]?.today);

// =============================================================================================================
// Employees
export type EmployeeStatus = 'draft' | 'active' | 'on_notice' | 'left' | 'cancelled';
export interface EmployeeRow {
  id: string;
  number: string | null;
  status: EmployeeStatus;
  nameEn: string;
  nameAr: string;
  departmentEn: string | null;
  departmentAr: string | null;
  positionEn: string | null;
  positionAr: string | null;
  managerEn: string | null;
  managerAr: string | null;
  firstHiredOn: string | null;
  contractEnd: string | null;
  nextExpiry: string | null;
  documents: number;
}

const EMPLOYEE_SQL = (where: string) => {
  const p = PARTY('p');
  const m = PARTY('mp');
  return `select e.id, e.number, e.status, e.first_hired_on::text, ${p.en} as name_en, ${p.ar} as name_ar,
            d.name_en as dept_en, d.name_ar as dept_ar, po.name_en as pos_en, po.name_ar as pos_ar,
            ${m.en} as mgr_en, ${m.ar} as mgr_ar,
            (select max(t.ends_on)::text from hr.contract_term t join hr.contract k on k.company_id = t.company_id and k.id = t.contract_id
              where t.company_id = e.company_id and t.employee_id = e.id and t.active and t.valid_to is null and k.status = 'active' and k.active) as contract_end,
            (select min(x.expires_on)::text from hr.document_status x where x.company_id = e.company_id and x.employee_id = e.id and x.expires_on is not null) as next_expiry,
            (select count(*) from hr.document_status x where x.company_id = e.company_id and x.employee_id = e.id) as documents
       from hr.employee e
       join masterdata.party p on p.company_id = e.company_id and p.id = e.party_id
       left join lateral (select * from hr.assignment a where a.company_id = e.company_id and a.employee_id = e.id and a.active
                           and a.valid_from <= core.business_date() order by a.valid_from desc limit 1) a on true
       left join org.department d on d.company_id = e.company_id and d.id = a.department_id
       left join hr.position po on po.company_id = e.company_id and po.id = a.position_id
       left join hr.employee me on me.company_id = e.company_id and me.id = a.manager_employee_id
       left join masterdata.party mp on mp.company_id = me.company_id and mp.id = me.party_id
      where e.company_id = $1 and e.active ${where}
      order by (e.number is null) desc, e.number, name_en limit 1000`;
};
const toEmployee = (x: Record<string, unknown>): EmployeeRow => ({
  id: str(x.id),
  number: s(x.number),
  status: x.status as EmployeeStatus,
  nameEn: str(x.name_en),
  nameAr: str(x.name_ar ?? x.name_en),
  departmentEn: s(x.dept_en),
  departmentAr: s(x.dept_ar),
  positionEn: s(x.pos_en),
  positionAr: s(x.pos_ar),
  managerEn: s(x.mgr_en),
  managerAr: s(x.mgr_ar),
  firstHiredOn: s(x.first_hired_on),
  contractEnd: s(x.contract_end),
  nextExpiry: s(x.next_expiry),
  documents: num(x.documents),
});

export interface EmployeesPage {
  today: string;
  perms: PeoplePerms;
  employees: EmployeeRow[];
}
type Option = { id: string; nameEn: string; nameAr: string };
export interface Options {
  /** The company's own currency: the default for pay lines (rule 5 keeps each amount's currency). */
  currency: string;
  departments: Option[];
  positions: Option[];
  grades: Option[];
  branches: Option[];
  managers: Option[];
  documentTypes: { code: string; nameEn: string; nameAr: string; expires: boolean }[];
  elements: { code: string; nameEn: string; nameAr: string }[];
}

/** What the forms offer: departments, positions, grades, branches, possible managers, document types, pay elements. */
async function loadOptions(
  c: Q,
  companyId: string,
  today: string,
  exceptEmployee: string | null,
): Promise<Options> {
  const [dep, pos, gra, bra, mgr, dty, elm] = await Promise.all([
    c.query(
      `select id, name_en, name_ar from org.department where company_id = $1 and active order by name_en`,
      [companyId],
    ),
    c.query(
      `select id, name_en, name_ar from hr.position where company_id = $1 and active and status = 'active' order by code`,
      [companyId],
    ),
    c.query(
      `select id, name_en, name_ar from hr.grade where company_id = $1 and active order by sort_order`,
      [companyId],
    ),
    c.query(
      `select id, name_en, name_ar from core.branch where company_id = $1 and active order by name_en`,
      [companyId],
    ),
    c.query(
      `select e.id, ${PARTY('p').en} as name_en, ${PARTY('p').ar} as name_ar from hr.employee e
           join masterdata.party p on p.company_id = e.company_id and p.id = e.party_id
          where e.company_id = $1 and e.active and e.status in ('active', 'on_notice') and ($2::uuid is null or e.id <> $2::uuid) order by name_en`,
      [companyId, exceptEmployee],
    ),
    c.query(
      `select code, name_en, name_ar, expires from hr.document_type where company_id = $1 and active
            and (valid_to is null or valid_to >= $2::date) order by identity_kind = 'primary_id' desc, name_en`,
      [companyId, today],
    ),
    c.query(
      `select code, name_en, name_ar from hr.pay_element_type where company_id = $1 and active order by is_basic desc, code`,
      [companyId],
    ),
  ]);
  const cur = await c.query(`select base_currency::text as cur from core.company where id = $1`, [companyId]);
  return {
    currency: str(cur.rows[0]?.cur ?? 'SAR'),
    departments: opt(dep.rows),
    positions: opt(pos.rows),
    grades: opt(gra.rows),
    branches: opt(bra.rows),
    managers: opt(mgr.rows),
    documentTypes: dty.rows.map((x) => ({
      code: str(x.code),
      nameEn: str(x.name_en),
      nameAr: str(x.name_ar),
      expires: x.expires === true,
    })),
    elements: elm.rows.map((x) => ({ code: str(x.code), nameEn: str(x.name_en), nameAr: str(x.name_ar) })),
  };
}

export async function loadEmployees(actor: Actor, companyId: string): Promise<EmployeesPage> {
  return run(actor, companyId, async (c) => ({
    today: await todayRiyadh(c),
    perms: await perms(c),
    employees: (await c.query(EMPLOYEE_SQL(''), [companyId])).rows.map(toEmployee),
  }));
}

export interface Pending {
  id: string;
  number: string | null;
  kind: string;
  employeeId: string;
  nameEn: string;
  nameAr: string;
  effectiveOn: string;
  reason: string;
  status: 'pending_approval' | 'approved' | 'rejected' | 'cancelled';
  decisionNote: string | null;
  payload: ChangePayload;
  contractId: string;
}
export interface ChangePayload {
  payLines?: { elementCode: string; amount: string; currency: string }[];
  assignment?: Record<string, string | undefined>;
  endsOn?: string;
  probationDays?: number;
  noticeDays?: number;
  hoursPerWeek?: number;
  bandReason?: string;
}

const CHANGE_SQL = (where: string) => {
  const p = PARTY('p');
  return `select ch.id, ch.number, ch.kind, ch.employee_id, ${p.en} as name_en, ${p.ar} as name_ar, ch.effective_on::text,
                 ch.reason, ch.status, ch.decision_note, ch.payload, ch.contract_id
            from hr.contract_change ch
            join hr.employee e on e.company_id = ch.company_id and e.id = ch.employee_id
            join masterdata.party p on p.company_id = e.company_id and p.id = e.party_id
           where ch.company_id = $1 and ch.active ${where}
           order by (ch.status = 'pending_approval') desc, ch.effective_on desc, ch.number desc limit 300`;
};
const toChange = (x: Record<string, unknown>): Pending => ({
  id: str(x.id),
  number: s(x.number),
  kind: str(x.kind),
  employeeId: str(x.employee_id),
  nameEn: str(x.name_en),
  nameAr: str(x.name_ar ?? x.name_en),
  effectiveOn: str(x.effective_on),
  reason: str(x.reason),
  status: x.status as Pending['status'],
  decisionNote: s(x.decision_note),
  payload: (x.payload ?? {}) as ChangePayload,
  contractId: str(x.contract_id),
});

// =============================================================================================================
// Overview
export interface DocumentRow {
  documentId: string;
  employeeId: string;
  nameEn: string;
  nameAr: string;
  typeCode: string;
  typeEn: string;
  typeAr: string;
  expiresOn: string | null;
  daysLeft: number | null;
  state: 'valid' | 'expiring' | 'lapsed';
  status: 'active' | 'renewal_in_progress' | 'closed';
}
const DOC_SQL = (where: string) => {
  const p = PARTY('p');
  return `select s.document_id, s.employee_id, ${p.en} as name_en, ${p.ar} as name_ar, s.type_code, s.type_name_en, s.type_name_ar,
                 s.expires_on::text, s.days_left, s.state, s.status
            from hr.document_status s
            join hr.employee e on e.company_id = s.company_id and e.id = s.employee_id
            join masterdata.party p on p.company_id = e.company_id and p.id = e.party_id
           where s.company_id = $1 and e.status in ('draft', 'active', 'on_notice') ${where}
           order by s.expires_on nulls last, name_en limit 500`;
};
const toDoc = (x: Record<string, unknown>): DocumentRow => ({
  documentId: str(x.document_id),
  employeeId: str(x.employee_id),
  nameEn: str(x.name_en),
  nameAr: str(x.name_ar ?? x.name_en),
  typeCode: str(x.type_code),
  typeEn: str(x.type_name_en),
  typeAr: str(x.type_name_ar),
  expiresOn: s(x.expires_on),
  daysLeft: x.days_left === null || x.days_left === undefined ? null : num(x.days_left),
  state: x.state as DocumentRow['state'],
  status: x.status as DocumentRow['status'],
});

export interface VacancyRow {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  departmentEn: string | null;
  departmentAr: string | null;
  planned: number;
  occupied: number;
}
export interface OverviewPage {
  today: string;
  perms: PeoplePerms;
  headcount: number;
  joiners: number;
  leavers: number;
  endingSoon: number;
  expiring: number;
  lapsed: number;
  vacancies: number;
  waitingChanges: number;
  draftEmployees: number;
  packages: { currency: string; amount: string }[] | null;
  changes: Pending[];
  documents: DocumentRow[];
  vacant: VacancyRow[];
}

async function positionRows(c: Q, companyId: string, today: string): Promise<VacancyRow[]> {
  const r = await c.query(
    `select po.id, po.code, po.name_en, po.name_ar, d.name_en as dept_en, d.name_ar as dept_ar,
            coalesce((select h.planned from hr.position_headcount h where h.company_id = po.company_id and h.position_id = po.id and h.active
                       and $2::date between h.valid_from and coalesce(h.valid_to, 'infinity'::date)), 0) as planned,
            hr.position_occupancy(po.id, $2::date) as occupied
       from hr.position po left join org.department d on d.company_id = po.company_id and d.id = po.department_id
      where po.company_id = $1 and po.active and po.status = 'active' order by po.code`,
    [companyId, today],
  );
  return r.rows.map((x) => ({
    id: str(x.id),
    code: str(x.code),
    nameEn: str(x.name_en),
    nameAr: str(x.name_ar),
    departmentEn: s(x.dept_en),
    departmentAr: s(x.dept_ar),
    planned: num(x.planned),
    occupied: num(x.occupied),
  }));
}

export async function loadOverview(actor: Actor, companyId: string): Promise<OverviewPage> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const pm = await perms(c);
    const k =
      (
        await c.query(
          `select
           (select count(*) from hr.employee e where e.company_id = $1 and e.active and e.status in ('active', 'on_notice')) as headcount,
           (select count(*) from hr.employment_period p where p.company_id = $1 and p.active
               and date_trunc('month', p.started_on) = date_trunc('month', $2::date)) as joiners,
           (select count(*) from hr.employment_period p where p.company_id = $1 and p.active and p.ended_on is not null
               and date_trunc('month', p.ended_on) = date_trunc('month', $2::date)) as leavers,
           (select count(*) from hr.contract_term t join hr.contract k on k.company_id = t.company_id and k.id = t.contract_id
              where t.company_id = $1 and t.active and t.valid_to is null and k.active and k.status = 'active'
                and t.ends_on is not null and t.ends_on - $2::date <= 90) as ending,
           (select count(*) from hr.document_status s join hr.employee e on e.company_id = s.company_id and e.id = s.employee_id
              where s.company_id = $1 and e.status in ('active', 'on_notice') and s.days_left between 0 and 30) as expiring,
           (select count(*) from hr.document_status s join hr.employee e on e.company_id = s.company_id and e.id = s.employee_id
              where s.company_id = $1 and e.status in ('active', 'on_notice') and s.days_left < 0) as lapsed,
           (select count(*) from hr.contract_change ch where ch.company_id = $1 and ch.active and ch.status = 'pending_approval') as waiting,
           (select count(*) from hr.employee e where e.company_id = $1 and e.active and e.status = 'draft') as drafts`,
          [companyId, today],
        )
      ).rows[0] ?? {};
    const positions = await positionRows(c, companyId, today);
    const vacant = positions.filter((x) => x.planned > x.occupied);
    let packages: OverviewPage['packages'] = null;
    if (pm.salary) {
      const r = await c.query(
        `select l.currency::text, sum(l.amount)::text as amount
           from hr.pay_line l join hr.employee e on e.company_id = l.company_id and e.id = l.employee_id
          where l.company_id = $1 and l.active and e.status in ('active', 'on_notice')
            and $2::date between l.valid_from and coalesce(l.valid_to, 'infinity'::date)
          group by l.currency order by l.currency`,
        [companyId, today],
      );
      packages = r.rows.map((x) => ({ currency: str(x.currency), amount: str(x.amount) }));
    }
    const changes = (await c.query(CHANGE_SQL(`and ch.status = 'pending_approval'`), [companyId])).rows
      .slice(0, 5)
      .map(toChange);
    const documents = (
      await c.query(DOC_SQL(`and (s.state <> 'valid') and s.status <> 'closed'`), [companyId])
    ).rows
      .slice(0, 6)
      .map(toDoc);
    return {
      today,
      perms: pm,
      headcount: num(k.headcount),
      joiners: num(k.joiners),
      leavers: num(k.leavers),
      endingSoon: num(k.ending),
      expiring: num(k.expiring),
      lapsed: num(k.lapsed),
      vacancies: vacant.reduce((n, x) => n + (x.planned - x.occupied), 0),
      waitingChanges: num(k.waiting),
      draftEmployees: num(k.drafts),
      packages,
      changes,
      documents,
      vacant: vacant.slice(0, 6),
    };
  });
}

// =============================================================================================================
// Worklists
export interface ChangesPage {
  today: string;
  perms: PeoplePerms;
  changes: Pending[];
  /** Current pay lines per employee, for the side-by-side view (empty without the pay right). */
  current: Record<
    string,
    { elementCode: string; nameEn: string; nameAr: string; amount: string; currency: string }[]
  >;
  elements: Record<string, { nameEn: string; nameAr: string }>;
  options: Options;
}
export async function loadChanges(actor: Actor, companyId: string): Promise<ChangesPage> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const pm = await perms(c);
    const changes = (await c.query(CHANGE_SQL(''), [companyId])).rows.map(toChange);
    const current: ChangesPage['current'] = {};
    const elements: ChangesPage['elements'] = {};
    const types = await c.query(
      `select code, name_en, name_ar from hr.pay_element_type where company_id = $1 and active`,
      [companyId],
    );
    for (const t of types.rows) elements[str(t.code)] = { nameEn: str(t.name_en), nameAr: str(t.name_ar) };
    if (pm.salary && changes.length > 0) {
      const r = await c.query(
        `select l.employee_id, t.code, t.name_en, t.name_ar, l.amount::text, l.currency::text
           from hr.pay_line l join hr.pay_element_type t on t.company_id = l.company_id and t.id = l.element_type_id
          where l.company_id = $1 and l.active and l.employee_id = any($2::uuid[])
            and $3::date between l.valid_from and coalesce(l.valid_to, 'infinity'::date) order by t.is_basic desc, t.code`,
        [companyId, [...new Set(changes.map((x) => x.employeeId))], today],
      );
      for (const x of r.rows) {
        (current[str(x.employee_id)] ??= []).push({
          elementCode: str(x.code),
          nameEn: str(x.name_en),
          nameAr: str(x.name_ar),
          amount: str(x.amount),
          currency: str(x.currency),
        });
      }
    }
    return {
      today,
      perms: pm,
      changes,
      current,
      elements,
      options: await loadOptions(c, companyId, today, null),
    };
  });
}

export interface DocumentsPage {
  today: string;
  perms: PeoplePerms;
  documents: DocumentRow[];
  currency: string;
}
export async function loadDocuments(actor: Actor, companyId: string): Promise<DocumentsPage> {
  return run(actor, companyId, async (c) => ({
    today: await todayRiyadh(c),
    perms: await perms(c),
    documents: (await c.query(DOC_SQL(''), [companyId])).rows.map(toDoc),
    currency: str(
      (await c.query(`select base_currency::text as cur from core.company where id = $1`, [companyId]))
        .rows[0]?.cur ?? 'SAR',
    ),
  }));
}

export interface GradeRow {
  id: string;
  code: string;
  nameEn: string;
  nameAr: string;
  sortOrder: number;
  bands: { currency: string; min: string; max: string }[];
}
export interface PositionsPage {
  today: string;
  perms: PeoplePerms;
  positions: (VacancyRow & { gradeFrom: string | null; gradeTo: string | null })[];
  grades: GradeRow[];
}
export async function loadPositions(actor: Actor, companyId: string): Promise<PositionsPage> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const pm = await perms(c);
    const base = await positionRows(c, companyId, today);
    const g = await c.query(
      `select po.id, gf.code as gf, gt.code as gt from hr.position po
         left join hr.grade gf on gf.company_id = po.company_id and gf.id = po.grade_from_id
         left join hr.grade gt on gt.company_id = po.company_id and gt.id = po.grade_to_id
        where po.company_id = $1 and po.active`,
      [companyId],
    );
    const range = new Map(g.rows.map((x) => [str(x.id), { from: s(x.gf), to: s(x.gt) }]));
    const gr = await c.query(
      `select id, code, name_en, name_ar, sort_order from hr.grade where company_id = $1 and active order by sort_order`,
      [companyId],
    );
    const grades: GradeRow[] = gr.rows.map((x) => ({
      id: str(x.id),
      code: str(x.code),
      nameEn: str(x.name_en),
      nameAr: str(x.name_ar),
      sortOrder: num(x.sort_order),
      bands: [],
    }));
    if (pm.salary) {
      const b = await c.query(
        `select grade_id, currency::text, min_basic::text, max_basic::text from hr.grade_band
          where company_id = $1 and active and $2::date between valid_from and coalesce(valid_to, 'infinity'::date) order by currency`,
        [companyId, today],
      );
      for (const x of b.rows)
        grades
          .find((y) => y.id === str(x.grade_id))
          ?.bands.push({ currency: str(x.currency), min: str(x.min_basic), max: str(x.max_basic) });
    }
    return {
      today,
      perms: pm,
      positions: base.map((x) => ({
        ...x,
        gradeFrom: range.get(x.id)?.from ?? null,
        gradeTo: range.get(x.id)?.to ?? null,
      })),
      grades,
    };
  });
}

// =============================================================================================================
// One employee
export interface AssignmentRow {
  id: string;
  kind: string;
  validFrom: string;
  validTo: string | null;
  departmentEn: string | null;
  departmentAr: string | null;
  positionEn: string | null;
  positionAr: string | null;
  gradeEn: string | null;
  gradeAr: string | null;
  managerEn: string | null;
  managerAr: string | null;
  branchEn: string | null;
  branchAr: string | null;
  reason: string | null;
}
export interface EmployeeDetail {
  today: string;
  perms: PeoplePerms;
  employee: EmployeeRow & { partyId: string; preparedBy: string; userId: string | null };
  periods: {
    startedOn: string;
    endedOn: string | null;
    endKind: string | null;
    lastWorkingDay: string | null;
  }[];
  assignments: AssignmentRow[];
  contract: {
    id: string;
    number: string | null;
    status: string;
    startedOn: string;
    endedOn: string | null;
    kind: string;
    endsOn: string | null;
    probationDays: number;
    probationEndsOn: string | null;
    noticeDays: number;
    hoursPerWeek: string;
    platformRef: string | null;
  } | null;
  /** Null when the reader has no pay right: the tab is then absent, not empty. */
  payLines:
    | {
        id: string;
        elementCode: string;
        nameEn: string;
        nameAr: string;
        isBasic: boolean;
        amount: string;
        currency: string;
        validFrom: string;
        validTo: string | null;
      }[]
    | null;
  changes: Pending[];
  documents: (DocumentRow & {
    issuedOn: string | null;
    cost: string | null;
    costCurrency: string | null;
    paidBy: string | null;
  })[];
  /** What a draft still lacks before it can be activated (§3.1 step 3). */
  missing: ('assignment' | 'contract' | 'basicPay' | 'primaryId')[];
  options: Options;
}

const opt = (rows: Record<string, unknown>[], id = 'id') =>
  rows.map((x) => ({ id: str(x[id]), nameEn: str(x.name_en), nameAr: str(x.name_ar ?? x.name_en) }));

export async function loadEmployee(
  actor: Actor,
  companyId: string,
  id: string,
): Promise<EmployeeDetail | null> {
  return run(actor, companyId, async (c) => {
    const today = await todayRiyadh(c);
    const pm = await perms(c);
    const er = await c.query(EMPLOYEE_SQL('and e.id = $2'), [companyId, id]);
    const row = er.rows[0];
    if (!row) return null;
    const meta =
      (
        await c.query(
          `select party_id, prepared_by, user_id from hr.employee where company_id = $1 and id = $2`,
          [companyId, id],
        )
      ).rows[0] ?? {};
    const periods = (
      await c.query(
        `select started_on::text, ended_on::text, end_kind, last_working_day::text from hr.employment_period
          where company_id = $1 and employee_id = $2 and active order by started_on desc`,
        [companyId, id],
      )
    ).rows.map((x) => ({
      startedOn: str(x.started_on),
      endedOn: s(x.ended_on),
      endKind: s(x.end_kind),
      lastWorkingDay: s(x.last_working_day),
    }));
    const m = PARTY('mp');
    const assignments = (
      await c.query(
        `select a.id, a.kind, a.valid_from::text, a.valid_to::text, d.name_en as dept_en, d.name_ar as dept_ar,
                po.name_en as pos_en, po.name_ar as pos_ar, g.name_en as grade_en, g.name_ar as grade_ar,
                b.name_en as branch_en, b.name_ar as branch_ar, ${m.en} as mgr_en, ${m.ar} as mgr_ar, a.reason
           from hr.assignment a
           left join org.department d on d.company_id = a.company_id and d.id = a.department_id
           left join hr.position po on po.company_id = a.company_id and po.id = a.position_id
           left join hr.grade g on g.company_id = a.company_id and g.id = a.grade_id
           left join core.branch b on b.company_id = a.company_id and b.id = a.branch_id
           left join hr.employee me on me.company_id = a.company_id and me.id = a.manager_employee_id
           left join masterdata.party mp on mp.company_id = me.company_id and mp.id = me.party_id
          where a.company_id = $1 and a.employee_id = $2 and a.active order by a.valid_from desc`,
        [companyId, id],
      )
    ).rows.map(
      (x): AssignmentRow => ({
        id: str(x.id),
        kind: str(x.kind),
        validFrom: str(x.valid_from),
        validTo: s(x.valid_to),
        departmentEn: s(x.dept_en),
        departmentAr: s(x.dept_ar),
        positionEn: s(x.pos_en),
        positionAr: s(x.pos_ar),
        gradeEn: s(x.grade_en),
        gradeAr: s(x.grade_ar),
        managerEn: s(x.mgr_en),
        managerAr: s(x.mgr_ar),
        branchEn: s(x.branch_en),
        branchAr: s(x.branch_ar),
        reason: s(x.reason),
      }),
    );
    const cr = (
      await c.query(
        `select k.id, k.number, k.status, k.started_on::text, k.ended_on::text, t.kind, t.ends_on::text, t.probation_days,
                t.probation_ends_on::text, t.notice_days, t.hours_per_week::text, t.labour_platform_ref
           from hr.contract k left join hr.contract_term t on t.company_id = k.company_id and t.contract_id = k.id and t.active and t.valid_to is null
          where k.company_id = $1 and k.employee_id = $2 and k.active and k.status in ('draft', 'pending_approval', 'active')
          order by k.started_on desc limit 1`,
        [companyId, id],
      )
    ).rows[0];
    const contract = cr
      ? {
          id: str(cr.id),
          number: s(cr.number),
          status: str(cr.status),
          startedOn: str(cr.started_on),
          endedOn: s(cr.ended_on),
          kind: str(cr.kind),
          endsOn: s(cr.ends_on),
          probationDays: num(cr.probation_days),
          probationEndsOn: s(cr.probation_ends_on),
          noticeDays: num(cr.notice_days),
          hoursPerWeek: str(cr.hours_per_week),
          platformRef: s(cr.labour_platform_ref),
        }
      : null;
    let payLines: EmployeeDetail['payLines'] = null;
    if (cr) {
      const pl = (
        await c.query(
          `select l.id, t.code, t.name_en, t.name_ar, t.is_basic, l.amount::text, l.currency::text, l.valid_from::text, l.valid_to::text
             from hr.pay_line l join hr.pay_element_type t on t.company_id = l.company_id and t.id = l.element_type_id
            where l.company_id = $1 and l.contract_id = $2 and l.active and coalesce(l.valid_to, 'infinity'::date) >= $3::date
            order by l.valid_from, t.is_basic desc, t.code`,
          [companyId, str(cr.id), today],
        )
      ).rows;
      // RLS gives no rows without the pay right; the tab exists only with it (or for the employee about themself).
      if (pm.salary || pl.length > 0) {
        payLines = pl.map((x) => ({
          id: str(x.id),
          elementCode: str(x.code),
          nameEn: str(x.name_en),
          nameAr: str(x.name_ar),
          isBasic: x.is_basic === true,
          amount: str(x.amount),
          currency: str(x.currency),
          validFrom: str(x.valid_from),
          validTo: s(x.valid_to),
        }));
        // Every read of pay is logged (§5 rule 12).
        if (payLines.length > 0) await c.query(`select hr.log_access($1, 'pay', array['pay_lines'])`, [id]);
      }
    }
    const changes = (await c.query(CHANGE_SQL('and ch.employee_id = $2'), [companyId, id])).rows.map(
      toChange,
    );
    const dr = await c.query(
      `select s.document_id, s.employee_id, '' as name_en, '' as name_ar, s.type_code, s.type_name_en, s.type_name_ar,
              s.expires_on::text, s.days_left, s.state, s.status,
              m.issued_on::text, m.cost::text, m.currency::text as cost_currency, m.paid_by
         from hr.document_status s
         left join hr.document_term m on m.company_id = s.company_id and m.document_id = s.document_id and m.state = 'current' and m.active
        where s.company_id = $1 and s.employee_id = $2 order by s.expires_on nulls last`,
      [companyId, id],
    );
    const documents = dr.rows.map((x) => ({
      ...toDoc(x),
      issuedOn: s(x.issued_on),
      cost: s(x.cost),
      costCurrency: s(x.cost_currency),
      paidBy: s(x.paid_by),
    }));
    const status = str(row.status);
    const missing: EmployeeDetail['missing'] = [];
    if (status === 'draft') {
      if (assignments.length === 0) missing.push('assignment');
      if (!contract) missing.push('contract');
      else if (payLines && !payLines.some((l) => l.isBasic)) missing.push('basicPay');
      const primary = (
        await c.query(
          `select 1 from hr.employee_document d join hr.document_type t on t.company_id = d.company_id and t.id = d.type_id
            where d.company_id = $1 and d.employee_id = $2 and d.active and t.identity_kind = 'primary_id' limit 1`,
          [companyId, id],
        )
      ).rows[0];
      if (!primary) missing.push('primaryId');
    }
    const options = await loadOptions(c, companyId, today, id);
    return {
      today,
      perms: pm,
      employee: {
        ...toEmployee(row),
        partyId: str(meta.party_id),
        preparedBy: str(meta.prepared_by),
        userId: s(meta.user_id),
      },
      periods,
      assignments,
      contract,
      payLines,
      changes,
      documents,
      missing,
      options,
    };
  });
}

// =============================================================================================================
// Hire form
export interface HireForm {
  today: string;
  perms: PeoplePerms;
  /** People with the employee role who are not yet employees of the company. */
  parties: { id: string; nameEn: string; nameAr: string }[];
  options: Options;
}
export async function loadHireForm(actor: Actor, companyId: string): Promise<HireForm> {
  return run(actor, companyId, async (c) => {
    const p = PARTY('p');
    const r = await c.query(
      `select p.id, ${p.en} as name_en, ${p.ar} as name_ar from masterdata.party p
         join masterdata.party_role r on r.company_id = p.company_id and r.party_id = p.id and r.role = 'employee' and r.active and r.status <> 'blocked'
        where p.company_id = $1 and p.active and p.kind = 'person'
          and not exists (select 1 from hr.employee e where e.company_id = p.company_id and e.party_id = p.id and e.active)
        order by name_en limit 500`,
      [companyId],
    );
    const today = await todayRiyadh(c);
    return {
      today,
      perms: await perms(c),
      parties: opt(r.rows),
      options: await loadOptions(c, companyId, today, null),
    };
  });
}

/** Reads one document number, which logs the read (§5 rule 12); null when the reader has no identity right. */
export async function readDocumentNumber(
  actor: Actor,
  companyId: string,
  documentId: string,
): Promise<string | null> {
  return run(actor, companyId, async (c) => {
    const r = await c.query(`select hr.read_document_number($1) as number`, [documentId]);
    return s(r.rows[0]?.number);
  });
}
