import type { Condition } from '@algonova/expression';
import type { RecipientRule, SlaDef, Step, WorkflowDefinition } from './types';

/**
 * Import of the legacy workflow library (workflow-engine.md §9). Steps map to the new step types; SQL queries map to typed
 * rules when they match a known shape, otherwise they are kept as named placeholders and listed for manual mapping with
 * the reason. Nothing from the legacy system is run or copied except its structure.
 */
export interface LegacyStep {
  ID: string;
  Sequence: string;
  Active: string;
  StepType: string;
  Description: string;
  AssignedToType: string;
  UserID: string;
  UserIdQuery: string;
  ConditionQuery: string;
  StoredProcedureName: string;
  ActionQuery: string;
  AllowReject: string;
  AllowPass: string;
  AllowReturn: string;
  ReturnType: string;
  TrueNextStepID: string;
  FalseNextStepID: string;
  FinalActionStep: string;
  EditableFields: string;
  WaitAnotherWorkflow: string;
  NewWorkflowQuery: string;
}
export interface LegacyWorkflow {
  ID: string;
  Active: string;
  StartConditionQuery: string;
  Description: string;
  screen: { table: string; settings: Record<string, string>; events: Record<string, string> };
  steps: LegacyStep[];
}
export interface LegacyNotification {
  ID: string;
  Active: string;
  MenuID: string;
  WorkflowStepID: string;
  MenuSLAID: string;
  ConditionQuery: string;
  UserType: string;
  UserQuery: string;
  UserID: string;
  ShowInSystem: string;
  SendEmail: string;
  SendSMS: string;
  EmailSubject: string;
  EmailMessage: string;
  MobileMessage: string;
}
export interface LegacySla {
  ID: string;
  Active: string;
  MenuID: string;
  WorkflowStepID: string;
  PeriodValue: string;
  PeriodType: string;
  WorkflowAction: string;
  UserID: string;
  UserIdQuery: string;
}
export interface LegacyCross {
  ID: string;
  Active: string;
  MenuID: string;
  ConditionQuery: string;
  NewWorkflowQuery: string;
  NewWorkflowUserQuery: string;
}

export interface MappingItem {
  step?: string;
  kind:
    | 'recipient_query'
    | 'condition_query'
    | 'procedure'
    | 'user_reference'
    | 'dangling_next'
    | 'start_query'
    | 'translation'
    | 'other';
  reason: string;
}
export interface ImportedWorkflow {
  legacyId: string;
  active: boolean;
  definition: WorkflowDefinition;
  options: { allowRevoke: boolean; allowReverse: boolean; allowSwap: boolean; createdUserLock: boolean };
  /** Predicate names the legacy SQL conditions became (opaque until mapped by hand). */
  predicates: string[];
  mapping: MappingItem[];
}

const key = (id: string) => `s${id}`;
const flag = (v: string | undefined) => v === '1';
export const predicate = (name: string): Condition => ({
  any: [{ all: [{ field: name, op: '=', value: 'true' }] }],
});

function recipientsOf(s: LegacyStep, mapping: MappingItem[]): RecipientRule[] {
  const type = s.AssignedToType;
  if (type === 'User' && s.UserID)
    return [{ rule: 'unmapped', reference: `user:${s.UserID}`, note: 'Legacy person; map by external id' }];
  if (type === 'General') return [{ rule: 'group', group: 'general' }];
  const q = (s.UserIdQuery || '').trim();
  if (q) {
    if (/GetEmpManagerUsers/i.test(q)) return [{ rule: 'managerOf', of: 'requester' }];
    const lit = /^select\s+(\d+)(\s+as\s+\w+)?\s*;?$/i.exec(q);
    if (lit) return [{ rule: 'unmapped', reference: `user:${lit[1]}`, note: 'Fixed person in a query' }];
    mapping.push({
      step: key(s.ID),
      kind: 'recipient_query',
      reason: 'Recipient is a free SQL query; map it to a role, team, manager or person rule',
    });
    return [{ rule: 'unmapped', reference: `query:${s.ID}`, note: 'Free recipient query' }];
  }
  mapping.push({ step: key(s.ID), kind: 'other', reason: `No recipient (assigned-to type "${type}")` });
  return [{ rule: 'unmapped', reference: `none:${s.ID}`, note: 'No recipient in the legacy step' }];
}

export function importWorkflow(w: LegacyWorkflow): ImportedWorkflow {
  const mapping: MappingItem[] = [];
  const predicates: string[] = [];
  const ids = new Set(w.steps.map((s) => s.ID));
  const sorted = [...w.steps].sort(
    (a, b) => Number(a.Sequence || 0) - Number(b.Sequence || 0) || Number(a.ID) - Number(b.ID),
  );
  const link = (from: LegacyStep, id: string): string | null => {
    if (!id || id === '0') return null;
    if (!ids.has(id)) {
      mapping.push({
        step: key(from.ID),
        kind: 'dangling_next',
        reason: `Legacy data points to step ${id}, which is not in this workflow; the path ends here`,
      });
      return null;
    }
    return key(id);
  };
  const steps: Step[] = sorted.map((s): Step => {
    const base: Step = {
      key: key(s.ID),
      type: 'approval',
      name: { en: s.Description || `Step ${s.Sequence}`, ar: s.Description || `Step ${s.Sequence}` },
    };
    const cond = s.ConditionQuery?.trim();
    if (s.Active === '0') base.when = predicate('__inactive');
    else if (cond && s.StepType !== 'Condition') {
      predicates.push(`cond_${s.ID}`);
      base.when = predicate(`cond_${s.ID}`);
      mapping.push({
        step: key(s.ID),
        kind: 'condition_query',
        reason: 'Step condition is SQL; rewrite it over the scenario fields',
      });
    }
    const t = link(s, s.TrueNextStepID);
    const f = link(s, s.FalseNextStepID);
    switch (s.StepType) {
      case 'Condition': {
        predicates.push(`cond_${s.ID}`);
        mapping.push({
          step: key(s.ID),
          kind: 'condition_query',
          reason: cond
            ? 'Branch condition is SQL; rewrite it over the scenario fields'
            : 'Condition step without a query',
        });
        return { ...base, type: 'condition', condition: predicate(`cond_${s.ID}`), yes: t, no: f };
      }
      case 'Run Procedure':
        mapping.push({
          step: key(s.ID),
          kind: 'procedure',
          reason: `Runs ${s.StoredProcedureName || 'a query'}; map it to a command the scenario offers`,
        });
        return {
          ...base,
          type: 'action',
          action: { command: `legacy.${(s.StoredProcedureName || 'query').toLowerCase()}` },
          next: t,
          final: flag(s.FinalActionStep) || undefined,
        };
      case 'Notification':
        return { ...base, type: 'notification', notification: { template: 'legacy' }, next: t };
      default: {
        const recipients = recipientsOf(s, mapping);
        if (recipients.some((r) => r.rule === 'unmapped' && r.reference.startsWith('user:')))
          mapping.push({
            step: key(s.ID),
            kind: 'user_reference',
            reason: 'Fixed person: map the legacy user to a person by external id',
          });
        const allow: Step['allow'] = [];
        if (flag(s.AllowReject)) allow.push('reject');
        if (flag(s.AllowReturn)) allow.push('return');
        if (flag(s.AllowPass)) allow.push('pass');
        return {
          ...base,
          type: 'approval',
          recipients,
          allow,
          return:
            s.ReturnType === 'Beginning'
              ? 'beginning'
              : s.ReturnType === 'Last Step'
                ? 'last'
                : s.ReturnType === 'Optional'
                  ? 'chosen'
                  : undefined,
          next: t,
          final: flag(s.FinalActionStep) || undefined,
          editableFields: s.EditableFields
            ? s.EditableFields.split(',')
                .map((x) => x.trim())
                .filter(Boolean)
            : undefined,
        };
      }
    }
  });
  const def: WorkflowDefinition = { steps, entry: sorted[0] ? key(sorted[0].ID) : undefined };
  if (w.StartConditionQuery?.trim()) {
    predicates.push('start');
    def.start = predicate('start');
    mapping.push({
      kind: 'start_query',
      reason: 'Start condition is SQL; rewrite it over the scenario fields',
    });
  }
  if (w.steps.length === 0)
    mapping.push({
      kind: 'other',
      reason: 'The legacy workflow has no steps (an empty shell); imported as an inactive draft',
    });
  const st = w.screen?.settings ?? {};
  return {
    legacyId: w.ID,
    active: w.Active === '1' && w.steps.length > 0,
    definition: def,
    options: {
      allowRevoke: flag(st.AllowRevoke),
      allowReverse: flag(st.AllowReverse),
      allowSwap: flag(st.AllowSwap),
      createdUserLock: flag(st.CreatedUserLock),
    },
    predicates,
    mapping,
  };
}

/** The reference walk of the legacy graph, written from the legacy fields alone (no importer code): the parity oracle. */
export function legacyPath(
  w: LegacyWorkflow,
  outcome: (predicate: string) => boolean,
  limit = 150,
): string[] {
  const byId = new Map(w.steps.map((s) => [s.ID, s]));
  if (w.StartConditionQuery?.trim() && !outcome('start')) return [];
  const first = [...w.steps].sort(
    (a, b) => Number(a.Sequence || 0) - Number(b.Sequence || 0) || Number(a.ID) - Number(b.ID),
  )[0];
  const path: string[] = [];
  let cur = first?.ID;
  let n = 0;
  while (cur && byId.has(cur)) {
    if (n++ > 500 || path.length >= limit) break;
    const s = byId.get(cur)!;
    const next = s.TrueNextStepID && s.TrueNextStepID !== '0' ? s.TrueNextStepID : undefined;
    if (s.Active === '0') {
      cur = next;
      continue;
    }
    if (s.StepType === 'Condition') {
      const yes = outcome(`cond_${s.ID}`);
      cur = yes ? next : s.FalseNextStepID && s.FalseNextStepID !== '0' ? s.FalseNextStepID : undefined;
      continue;
    }
    if (s.ConditionQuery?.trim() && !outcome(`cond_${s.ID}`)) {
      cur = next;
      continue;
    }
    path.push(key(s.ID));
    if (s.FinalActionStep === '1') break;
    cur = next;
  }
  return path.slice(0, limit);
}

export function importSla(s: LegacySla): {
  hours: number;
  action: 'remind' | 'escalate' | 'reject' | 'delegate';
  sla: SlaDef;
  mapping: MappingItem[];
} {
  const mapping: MappingItem[] = [];
  const v = Number(s.PeriodValue || 0);
  const hours = s.PeriodType === 'Days' ? v * 24 : s.PeriodType === 'Minutes' ? v / 60 : v;
  const action =
    s.WorkflowAction === 'Reject'
      ? 'reject'
      : s.WorkflowAction === 'Delegate'
        ? 'delegate'
        : s.UserID || s.UserIdQuery
          ? 'escalate'
          : 'remind';
  if (s.UserIdQuery)
    mapping.push({ kind: 'recipient_query', reason: 'Escalation recipient is SQL; map it to a rule' });
  if (!(hours > 0))
    mapping.push({ kind: 'other', reason: 'The legacy deadline has no period; set one before activating' });
  return {
    hours: Math.max(hours, 0.01),
    action,
    sla: {
      hours: Math.max(hours, 0.01),
      then: [
        { remind: true },
        ...(action === 'remind' ? [] : [{ after: Math.max(hours, 0.01) * 2, escalate: action }]),
      ],
    },
    mapping,
  };
}

export function importNotification(n: LegacyNotification): {
  channels: string[];
  trigger: 'workflow_step' | 'sla' | 'document_event';
  hasText: boolean;
  mapping: MappingItem[];
} {
  const mapping: MappingItem[] = [];
  const channels = [
    flag(n.ShowInSystem) && 'in_app',
    flag(n.SendEmail) && 'email',
    flag(n.SendSMS) && 'sms',
  ].filter((c): c is string => !!c);
  if (channels.length === 0) channels.push('in_app');
  if (n.ConditionQuery?.trim())
    mapping.push({ kind: 'condition_query', reason: 'Condition is SQL; rewrite it over the record fields' });
  if (n.UserQuery?.trim() && n.UserType === 'Query')
    mapping.push({
      kind: 'recipient_query',
      reason: 'Recipients are a SQL query; map them to a recipient resolver',
    });
  const hasText = !!(n.EmailSubject?.trim() || n.EmailMessage?.trim() || n.MobileMessage?.trim());
  mapping.push({
    kind: 'translation',
    reason: 'The legacy text has one language; the template needs both Arabic and English before publishing',
  });
  return {
    channels,
    trigger:
      n.WorkflowStepID && n.WorkflowStepID !== '0'
        ? 'workflow_step'
        : n.MenuSLAID && n.MenuSLAID !== '0'
          ? 'sla'
          : 'document_event',
    hasText,
    mapping,
  };
}

export function importCross(c: LegacyCross): { step: Step; mapping: MappingItem[] } {
  const mapping: MappingItem[] = [];
  if (c.NewWorkflowQuery?.trim())
    mapping.push({
      kind: 'other',
      reason: 'The documents that start the other workflow come from SQL; map them to a document link field',
    });
  if (c.ConditionQuery?.trim()) mapping.push({ kind: 'condition_query', reason: 'Condition is SQL' });
  return {
    step: {
      key: `x${c.ID}`,
      type: 'subworkflow',
      name: { en: `Cross ${c.ID}`, ar: `Cross ${c.ID}` },
      sub: {
        scenario: `menu_${c.MenuID}`,
        documentType: `menu_${c.MenuID}`,
        documentIdField: 'record_id',
        waitForIt: false,
      },
    },
    mapping,
  };
}
