import { createHash } from 'node:crypto';
import { canonicalJson } from '@algonova/kernel';
import { checkExpression, type SchemaInfo } from '@algonova/expression';
import {
  FIELD_TYPES,
  emptyEntityLayer,
  type Change,
  type CompanyLayer,
  type EntityDef,
  type EntityLayer,
  type FieldDef,
} from './types';

export interface Issue {
  index: number;
  rule: string;
  message: string;
}

const both = (b?: { en: string; ar: string }) => !!b && b.en.trim() !== '' && b.ar.trim() !== '';

export function schemaOf(entity: EntityDef, layer: EntityLayer): SchemaInfo {
  const fields: SchemaInfo['fields'] = {};
  for (const [code, f] of Object.entries({ ...entity.fields, ...layer.customFields }))
    fields[code] = { type: f.type, currencyField: f.currencyField };
  return { fields, context: ['user.department', 'company.currency'] };
}

/** Fields a hidden field must not be: required, or used by a rule, a default, a field action or a workflow condition (§6). */
function usedBy(entity: EntityDef, layer: EntityLayer, usedByWorkflow: ReadonlySet<string>): Set<string> {
  const used = new Set<string>(usedByWorkflow);
  const rules = [...(entity.rules ?? []), ...layer.rules];
  const actions = [...(entity.fieldActions ?? []), ...layer.fieldActions];
  const exprs = [
    ...rules.map((r) => r.when),
    ...actions.flatMap((a) => [a.when, a.value].filter((x): x is string => !!x)),
    ...Object.values(entity.fields).flatMap((f) => (f.compute ? [f.compute] : [])),
  ];
  const codes = [...Object.keys(entity.fields), ...Object.keys(layer.customFields)];
  for (const e of exprs) for (const c of codes) if (new RegExp(`\\b${c}\\b`).test(e)) used.add(c);
  for (const a of actions) {
    used.add(a.field);
    if (a.target) used.add(a.target);
  }
  return used;
}

/**
 * Validates a change set against the system definition and the current company layer (§4.3 step 2, §6). The company layer can
 * add and narrow, never remove or loosen. Returns every problem; an empty list means the set may go to approval.
 */
export function validateChangeSet(
  entity: EntityDef,
  current: EntityLayer | undefined,
  changes: Change[],
  options: { usedByWorkflow?: ReadonlySet<string>; valueLists?: ReadonlySet<string> } = {},
): Issue[] {
  const issues: Issue[] = [];
  const add = (index: number, rule: string, message: string) => issues.push({ index, rule, message });
  // Validate against the layer as it would be after the whole set, so a rule may use a field added in the same set.
  const after = applyChanges(
    entity,
    current,
    changes.filter((c) => !isForbidden(c)),
  );
  const schema = schemaOf(entity, after);
  const allFields = { ...entity.fields, ...after.customFields };
  const used = usedBy(entity, after, options.usedByWorkflow ?? new Set());

  changes.forEach((c, i) => {
    switch (c.kind) {
      case 'removeField':
        add(i, 'no_removal', `A system field cannot be removed (${c.field}); hide it if it is not required`);
        break;
      case 'changeFieldType':
        add(i, 'no_type_change', `The type of ${c.field} cannot change`);
        break;
      case 'makeOptional':
        add(i, 'no_loosening', `A required field cannot be made optional (${c.field})`);
        break;
      case 'removeRule':
        add(i, 'no_removal', `A system rule cannot be removed or weakened (${c.key})`);
        break;
      case 'addCustomField': {
        if (!/^x_[a-z0-9_]+$/.test(c.code)) add(i, 'name', `Custom field codes start with x_ (${c.code})`);
        if (!entity.extendable) add(i, 'not_extendable', `${entity.key} does not allow custom fields`);
        if (entity.fields[c.code]) add(i, 'collision', `${c.code} clashes with a system field`);
        if (!FIELD_TYPES.includes(c.field.type)) add(i, 'type', `Unknown field type ${c.field.type}`);
        if (!both(c.field.label)) add(i, 'both_languages', `${c.code}: the label needs Arabic and English`);
        if (c.field.help && !both(c.field.help))
          add(i, 'both_languages', `${c.code}: the help text needs Arabic and English`);
        if (c.field.type === 'money' && !(c.field.currencyField && allFields[c.field.currencyField]))
          add(i, 'currency', `${c.code}: a money field names an existing currency field`);
        if (c.field.type === 'link' && !c.field.to) add(i, 'link', `${c.code}: a link names its entity`);
        break;
      }
      case 'archiveCustomField':
        if (!current?.customFields[c.code])
          add(i, 'unknown', `${c.code} is not a custom field of this company`);
        break;
      case 'relabelField':
        if (!allFields[c.field]) add(i, 'unknown', `Unknown field ${c.field}`);
        if (!c.label && !c.help) add(i, 'empty', `Relabel ${c.field}: nothing to change`);
        if (c.label && !both(c.label))
          add(i, 'both_languages', `${c.field}: the label needs Arabic and English`);
        if (c.help && !both(c.help))
          add(i, 'both_languages', `${c.field}: the help needs Arabic and English`);
        break;
      case 'hideField':
        if (!allFields[c.field]) add(i, 'unknown', `Unknown field ${c.field}`);
        else if (allFields[c.field]!.required || after.require.includes(c.field))
          add(i, 'hide_required', `${c.field} is required and cannot be hidden`);
        else if (used.has(c.field))
          add(
            i,
            'hide_used',
            `${c.field} is used by a rule, action, computation or workflow and cannot be hidden`,
          );
        break;
      case 'requireField':
      case 'readOnlyField':
        if (!allFields[c.field]) add(i, 'unknown', `Unknown field ${c.field}`);
        break;
      case 'setDefault':
        if (!allFields[c.field]) add(i, 'unknown', `Unknown field ${c.field}`);
        else
          for (const m of checkExpression(c.value, schema))
            add(i, 'expression', `Default of ${c.field}: ${m}`);
        break;
      case 'addRule': {
        if (!both(c.rule.message))
          add(i, 'both_languages', `Rule ${c.rule.key}: the message needs Arabic and English`);
        for (const m of checkExpression(c.rule.when, schema))
          add(i, 'expression', `Rule ${c.rule.key}: ${m}`);
        if ([...(entity.rules ?? []), ...(current?.rules ?? [])].some((r) => r.key === c.rule.key))
          add(i, 'collision', `A rule named ${c.rule.key} exists`);
        break;
      }
      case 'addFieldAction': {
        if (!allFields[c.action.field]) add(i, 'unknown', `Unknown field ${c.action.field}`);
        for (const e of [c.action.when, c.action.value])
          if (e)
            for (const m of checkExpression(e, schema)) add(i, 'expression', `Action ${c.action.key}: ${m}`);
        if (['warn', 'reject'].includes(c.action.action) && !both(c.action.message))
          add(i, 'both_languages', `Action ${c.action.key}: the message needs Arabic and English`);
        break;
      }
      case 'addButton': {
        if (!(entity.commands ?? []).includes(c.button.command))
          add(i, 'undeclared_command', `${c.button.command} is not a command ${entity.key} declares`);
        if (!both(c.button.label))
          add(i, 'both_languages', `Button ${c.button.key}: the label needs Arabic and English`);
        break;
      }
      case 'addValue':
        if (!options.valueLists?.has(c.list))
          add(i, 'unknown', `Unknown or non-extendable value list ${c.list}`);
        if (!both(c.label)) add(i, 'both_languages', `Value ${c.code}: the label needs Arabic and English`);
        break;
      case 'reorderSections':
        break;
    }
  });
  return issues;
}

const isForbidden = (c: Change) =>
  ['removeField', 'changeFieldType', 'makeOptional', 'removeRule'].includes(c.kind);

/** The layer an entity gets after applying (already validated) changes. Pure; never mutates its input. */
export function applyChanges(
  entity: EntityDef,
  current: EntityLayer | undefined,
  changes: Change[],
): EntityLayer {
  const l: EntityLayer = structuredClone(current ?? emptyEntityLayer());
  const uniq = (xs: string[], x: string) => (xs.includes(x) ? xs : [...xs, x]);
  for (const c of changes) {
    switch (c.kind) {
      case 'addCustomField':
        l.customFields[c.code] = { ...c.field, isCustom: true };
        break;
      case 'archiveCustomField':
        if (l.customFields[c.code]) l.customFields[c.code] = { ...l.customFields[c.code]!, archived: true };
        break;
      case 'relabelField':
        l.relabel[c.field] = {
          ...l.relabel[c.field],
          ...(c.label ? { label: c.label } : {}),
          ...(c.help ? { help: c.help } : {}),
        };
        break;
      case 'hideField':
        l.hide = uniq(l.hide, c.field);
        break;
      case 'requireField':
        l.require = uniq(l.require, c.field);
        break;
      case 'readOnlyField':
        l.readOnly = uniq(l.readOnly, c.field);
        break;
      case 'setDefault':
        l.defaults[c.field] = c.value;
        break;
      case 'addRule':
        l.rules.push(c.rule);
        break;
      case 'addFieldAction':
        l.fieldActions.push(c.action);
        break;
      case 'addButton':
        l.buttons.push(c.button);
        break;
      case 'addValue':
        (l.values[c.list] ??= []).push({ code: c.code, label: c.label });
        break;
      case 'reorderSections':
        l.sectionOrder = c.order;
        break;
      default:
        break;
    }
  }
  void entity;
  return l;
}

/** The hash an approval is bound to (screen-engine.md §4.3 step 4): any later edit changes it. */
export function hashChanges(entityKey: string, changes: Change[]): string {
  return createHash('sha256').update(canonicalJson({ entityKey, changes })).digest('hex');
}

export type { FieldDef, CompanyLayer };
