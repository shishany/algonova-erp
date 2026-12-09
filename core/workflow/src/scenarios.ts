import type { ScenarioDef } from './types';

const registry = new Map<string, ScenarioDef>();

/** A module declares its scenario in code (workflow-engine.md §3): condition fields, recipient rules, actions, events, templates. */
export function defineScenario(def: ScenarioDef): ScenarioDef {
  registry.set(def.code, def);
  return def;
}
export const getScenario = (code: string): ScenarioDef | undefined => registry.get(code);
export const allScenarios = (): ScenarioDef[] => [...registry.values()];

/** The scenario every workflow change goes through (§4.3): one approval by the company administrator. */
export const workflowChangeScenario = defineScenario({
  code: 'workflow.change',
  module: 'workflow',
  name: { en: 'Workflow change', ar: 'تغيير مسار عمل' },
  documentType: 'workflow.definition',
  conditionFields: ['scenario', 'hash'],
  recipientRules: ['role', 'user', 'group'],
  editableFields: [],
  actions: [],
  events: ['workflow.approved', 'workflow.rejected'],
  predelivered: [
    {
      key: 'workflow_change_default',
      name: { en: 'Workflow change: administrator approval', ar: 'تغيير مسار عمل: اعتماد مدير الشركة' },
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
