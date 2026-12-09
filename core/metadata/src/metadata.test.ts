import { describe, expect, it } from 'vitest';
import { applyChanges, hashChanges, validateChangeSet } from './changeset';
import { defineEntity } from './define';
import { resolveScreen, stripHidden, zodFromResolved } from './resolve';
import type { Change, EntityDef, ScreenDef } from './types';

const entity: EntityDef = defineEntity({
  key: 'sample.thing',
  module: 'sample',
  table: 'sample.thing',
  label: { en: 'Thing', ar: 'شيء' },
  plural: { en: 'Things', ar: 'أشياء' },
  extendable: true,
  commands: ['sample.thing.confirm'],
  fields: {
    title: { type: 'text', label: { en: 'Title', ar: 'العنوان' }, required: true },
    note: { type: 'text', label: { en: 'Note', ar: 'ملاحظة' } },
    amount: { type: 'money', label: { en: 'Amount', ar: 'المبلغ' }, currencyField: 'currency' },
    currency: { type: 'currency', label: { en: 'Currency', ar: 'العملة' }, required: true },
    cost_rate: {
      type: 'decimal',
      label: { en: 'Cost rate', ar: 'سعر التكلفة' },
      classification: 'sensitive',
    },
  },
  rules: [
    {
      key: 'amount_positive',
      on: 'save',
      when: 'amount < 0',
      severity: 'error',
      message: { en: 'No', ar: 'لا' },
    },
  ],
});
const screen: ScreenDef = {
  key: 'sample.thing.object',
  entity: entity.key,
  pageType: 'object',
  sections: [
    {
      key: 'main',
      label: { en: 'Main', ar: 'الرئيسي' },
      fields: ['title', 'note', 'amount', 'currency', 'cost_rate'],
    },
  ],
};
const base = {
  entity,
  screen,
  layerVersion: 1,
  can: () => true,
  language: 'en' as const,
  scope: 'company' as const,
  companyId: 'c1',
};
const none = { hidden: new Set<string>(), readOnly: new Set<string>() };

const field = { type: 'text' as const, label: { en: 'Site', ar: 'الموقع' } };
const fails = (changes: Change[]) => validateChangeSet(entity, undefined, changes);

describe('change-set validation (screen engine §6, check 4)', () => {
  it('accepts adding a custom field and a rule that uses it', () => {
    const changes: Change[] = [
      { kind: 'addCustomField', code: 'x_site', field },
      {
        kind: 'addRule',
        rule: {
          key: 'site_needed',
          on: 'submit',
          when: 'x_site is empty',
          severity: 'warning',
          message: { en: 'Site?', ar: 'الموقع؟' },
        },
      },
    ];
    expect(fails(changes)).toEqual([]);
  });
  it('rejects deleting a system field, changing a type, loosening a required field and removing a system rule', () => {
    const rules = fails([
      { kind: 'removeField', field: 'title' },
      { kind: 'changeFieldType', field: 'note', type: 'integer' },
      { kind: 'makeOptional', field: 'title' },
      { kind: 'removeRule', key: 'amount_positive' },
    ]).map((i) => i.rule);
    expect(rules).toEqual(['no_removal', 'no_type_change', 'no_loosening', 'no_removal']);
  });
  it('rejects a label in one language only', () => {
    expect(
      fails([
        { kind: 'addCustomField', code: 'x_site', field: { ...field, label: { en: 'Site', ar: '' } } },
      ]).map((i) => i.rule),
    ).toContain('both_languages');
    expect(
      fails([{ kind: 'relabelField', field: 'note', label: { en: 'Remark', ar: ' ' } }]).map((i) => i.rule),
    ).toContain('both_languages');
  });
  it('refuses a bad expression, a clash, a missing x_ prefix and a command the module did not declare', () => {
    expect(
      fails([
        {
          kind: 'addRule',
          rule: { key: 'r', on: 'save', when: 'nope > 1', severity: 'error', message: { en: 'a', ar: 'ب' } },
        },
      ]).map((i) => i.rule),
    ).toContain('expression');
    expect(fails([{ kind: 'addCustomField', code: 'title', field }]).map((i) => i.rule)).toEqual(
      expect.arrayContaining(['name', 'collision']),
    );
    expect(
      fails([
        {
          kind: 'addButton',
          button: { key: 'b', label: { en: 'Go', ar: 'اذهب' }, command: 'sample.thing.delete' },
        },
      ]).map((i) => i.rule),
    ).toContain('undeclared_command');
  });
  it('hides only a field that is neither required nor used', () => {
    expect(fails([{ kind: 'hideField', field: 'title' }]).map((i) => i.rule)).toContain('hide_required');
    expect(fails([{ kind: 'hideField', field: 'amount' }]).map((i) => i.rule)).toContain('hide_used');
    expect(fails([{ kind: 'hideField', field: 'note' }])).toEqual([]);
    expect(
      validateChangeSet(entity, undefined, [{ kind: 'hideField', field: 'note' }], {
        usedByWorkflow: new Set(['note']),
      }).map((i) => i.rule),
    ).toContain('hide_used');
  });
  it('binds an approval to a hash that changes with any edit', () => {
    const a: Change[] = [{ kind: 'hideField', field: 'note' }];
    expect(hashChanges(entity.key, a)).toBe(hashChanges(entity.key, [...a]));
    expect(hashChanges(entity.key, a)).not.toBe(
      hashChanges(entity.key, [...a, { kind: 'requireField', field: 'note' }]),
    );
  });
});

describe('resolver (screen engine §4.1, checks 2, 6)', () => {
  const layer = applyChanges(entity, undefined, [
    { kind: 'addCustomField', code: 'x_site', field: { ...field, required: true } },
    { kind: 'relabelField', field: 'note', label: { en: 'Remark', ar: 'ملاحظات' } },
    { kind: 'readOnlyField', field: 'note' },
  ]);
  it('merges the company layer: custom field, relabel, read-only', () => {
    const r = resolveScreen({ ...base, layer, rights: none });
    expect(r.fields.find((f) => f.code === 'x_site')).toMatchObject({ isCustom: true, required: true });
    expect(r.fields.find((f) => f.code === 'note')).toMatchObject({ label: 'Remark', readOnly: true });
    expect(r.sections.at(-1)?.fields).toContain('x_site');
    expect(
      resolveScreen({ ...base, layer, rights: none, language: 'ar' }).fields.find((f) => f.code === 'note')
        ?.label,
    ).toBe('ملاحظات');
  });
  it('removes a hidden sensitive field from the definition and from the data', () => {
    const rights = { hidden: new Set(['cost_rate']), readOnly: new Set<string>() };
    const r = resolveScreen({ ...base, rights });
    expect(r.fields.map((f) => f.code)).not.toContain('cost_rate');
    expect(stripHidden({ id: '1', title: 'T', cost_rate: '9.5', custom: { x_site: 'a' } }, r)).toEqual({
      id: '1',
      title: 'T',
      custom: {},
    });
  });
  it('keys the cache by company, version, permissions, language and scope', () => {
    const a = resolveScreen({ ...base, rights: none });
    expect(resolveScreen({ ...base, rights: none }).cacheKey).toBe(a.cacheKey);
    expect(resolveScreen({ ...base, rights: none, layerVersion: 2 }).cacheKey).not.toBe(a.cacheKey);
    expect(resolveScreen({ ...base, rights: none, language: 'ar' }).cacheKey).not.toBe(a.cacheKey);
    expect(
      resolveScreen({ ...base, rights: { hidden: new Set(['note']), readOnly: new Set() } }).cacheKey,
    ).not.toBe(a.cacheKey);
  });
  it('asks for a company when the Group is chosen on a page that is not group capable, and shows no documents on one that is', () => {
    expect(resolveScreen({ ...base, rights: none, scope: 'group' }).needsCompany).toBe(true);
    const g = resolveScreen({
      ...base,
      screen: { ...screen, groupCapable: true },
      rights: none,
      scope: 'group',
    });
    expect(g.needsCompany).toBe(false);
    expect(g.fields).toEqual([]);
    expect(g.buttons).toEqual([]);
  });
});

describe('generated Zod schema (check 3: the server never trusts the client)', () => {
  const layer = applyChanges(entity, undefined, [
    { kind: 'addCustomField', code: 'x_site', field: { ...field, required: true } },
  ]);
  const schema = zodFromResolved(resolveScreen({ ...base, layer, rights: none }));
  it('validates system and custom fields, required fields and exact decimals', () => {
    expect(
      schema.safeParse({ title: 'T', currency: 'SAR', amount: '10.50', custom: { x_site: 'Jeddah' } })
        .success,
    ).toBe(true);
    expect(schema.safeParse({ title: 'T', currency: 'SAR', custom: {} }).success).toBe(false);
    expect(schema.safeParse({ currency: 'SAR', custom: { x_site: 'a' } }).success).toBe(false);
    expect(
      schema.safeParse({ title: 'T', currency: 'SAR', amount: 10.5, custom: { x_site: 'a' } }).success,
    ).toBe(false);
    expect(
      schema.safeParse({ title: 'T', currency: 'SAR', custom: { x_site: 'a', x_other: 1 } }).success,
    ).toBe(false);
  });
});
