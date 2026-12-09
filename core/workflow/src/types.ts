import type { Condition } from '@algonova/expression';

export interface Bilingual {
  en: string;
  ar: string;
}

export type StepType =
  | 'approval'
  | 'condition'
  | 'action'
  | 'notification'
  | 'wait'
  | 'parallel'
  | 'subworkflow';
export type ActionName = 'reject' | 'return' | 'pass' | 'requestInfo';

export type RecipientRule =
  | { rule: 'user'; userId: string }
  | { rule: 'role'; role: string }
  | { rule: 'team'; team: string }
  | { rule: 'group'; group: string }
  | { rule: 'managerOf'; of: 'requester' | 'assignee' }
  /** A legacy user reference that needs mapping to a person before it can run (flagged by the importer). */
  | { rule: 'unmapped'; reference: string; note?: string };

export interface SlaDef {
  hours: number;
  calendar?: string;
  then?: { remind?: boolean; after?: number; escalate?: string }[];
}

export interface Step {
  key: string;
  type: StepType;
  name: Bilingual;
  /** A false step condition skips the step. */
  when?: Condition;
  /** The step after this one completes (approve). Undefined: the next step in order. Null: the workflow ends here. */
  next?: string | null;
  /** Condition steps branch. */
  yes?: string | null;
  no?: string | null;
  condition?: Condition;
  recipients?: RecipientRule[];
  completion?: 'single' | 'all' | 'n';
  n?: number;
  excludeRequester?: boolean;
  editableFields?: string[];
  return?: 'beginning' | 'previous' | 'chosen' | 'last';
  allow?: ActionName[];
  sla?: SlaDef;
  /** The last approval: finishing it ends the instance with the outcome `approved`. */
  final?: boolean;
  onReject?: 'cancel' | 'reject';
  /** Action steps run a command the scenario offers. */
  action?: { command: string; args?: Record<string, unknown> };
  /** Notification steps name a notification rule or inline template. */
  notification?: { rule?: string; template?: string };
  /** Parallel groups run these approval steps at once. */
  group?: { steps: string[]; completion: 'all' | 'any' | 'n'; n?: number };
  wait?: { untilField?: string };
  sub?: { scenario: string; documentType: string; documentIdField: string; waitForIt?: boolean };
  /** Manual mapping items the legacy importer could not translate. */
  needsMapping?: string[];
}

export interface WorkflowDefinition {
  start?: Condition;
  /** First step; defaults to the first in the list. */
  entry?: string;
  steps: Step[];
}

export interface ScenarioDef {
  code: string;
  module: string;
  name: Bilingual;
  version?: number;
  documentType: string;
  conditionFields: string[];
  recipientRules: readonly RecipientRule['rule'][];
  editableFields: string[];
  actions: string[];
  events: string[];
  predelivered: {
    key: string;
    name: Bilingual;
    order: number;
    fallback?: boolean;
    definition: WorkflowDefinition;
    validFrom?: string;
    validTo?: string;
  }[];
}
