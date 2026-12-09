import { describe, expect, it } from 'vitest';
import { advance, selectDefinition, simulatePath, validateDefinition } from './interpreter';
import type { WorkflowDefinition } from './types';

const nm = (s: string) => ({ en: s, ar: s });
const def: WorkflowDefinition = {
  steps: [
    {
      key: 's1',
      type: 'approval',
      name: nm('Manager'),
      recipients: [{ rule: 'managerOf', of: 'requester' }],
    },
    {
      key: 'c1',
      type: 'condition',
      name: nm('Big?'),
      condition: { any: [{ all: [{ field: 'netAmount', currency: 'SAR', op: '>', value: '100000' }] }] },
      yes: 's2',
      no: 'a1',
    },
    { key: 's2', type: 'approval', name: nm('CEO'), recipients: [{ rule: 'role', role: 'ceo' }], next: 'a1' },
    { key: 'a1', type: 'action', name: nm('Release'), action: { command: 'sample.release' } },
    {
      key: 's3',
      type: 'approval',
      name: nm('Finance'),
      recipients: [{ rule: 'role', role: 'finance' }],
      when: { any: [{ all: [{ field: 'dept', op: '=', value: 'fin' }] }] },
      final: true,
    },
  ],
};
const scenario = { conditionFields: ['netAmount', 'dept'], recipientRules: ['managerOf', 'role'] as const };

describe('interpreter', () => {
  it('walks to the first approval and stops', () => {
    const a = advance(def, undefined, { fields: { netAmount: '10' }, currency: 'SAR' });
    expect(a.blocking).toEqual(['s1']);
  });
  it('branches on a condition and skips a step whose condition is false', () => {
    expect(simulatePath(def, { fields: { netAmount: '150000', dept: 'ops' }, currency: 'SAR' })).toEqual([
      's1',
      's2',
      'a1',
    ]);
    expect(simulatePath(def, { fields: { netAmount: '10', dept: 'ops' }, currency: 'SAR' })).toEqual([
      's1',
      'a1',
    ]);
    expect(simulatePath(def, { fields: { netAmount: '10', dept: 'fin' }, currency: 'SAR' })).toEqual([
      's1',
      'a1',
      's3',
    ]);
  });
  it('takes the stricter path when no rate exists for the currency', () => {
    expect(simulatePath(def, { fields: { netAmount: '5', dept: 'ops' }, currency: 'OMR' })).toEqual([
      's1',
      's2',
      'a1',
    ]);
  });
  it('validates: dangling steps, cycles, missing recipients, fields outside the scenario', () => {
    expect(validateDefinition(def, scenario)).toEqual([]);
    const bad: WorkflowDefinition = {
      steps: [
        { key: 'a', type: 'approval', name: nm('a'), next: 'zz', recipients: [] },
        {
          key: 'b',
          type: 'approval',
          name: nm('b'),
          next: 'a',
          recipients: [{ rule: 'role', role: 'x' }],
          when: { any: [{ all: [{ field: 'secret', op: '=', value: '1' }] }] },
        },
      ],
    };
    const rules = validateDefinition(bad, scenario).map((i) => i.rule);
    expect(rules).toEqual(expect.arrayContaining(['dangling', 'no_recipients', 'unknown_field']));
    const loop: WorkflowDefinition = {
      steps: [
        { key: 'a', type: 'approval', name: nm('a'), next: 'b', recipients: [{ rule: 'role', role: 'x' }] },
        { key: 'b', type: 'approval', name: nm('b'), next: 'a', recipients: [{ rule: 'role', role: 'x' }] },
      ],
    };
    expect(validateDefinition(loop, scenario).map((i) => i.rule)).toContain('cycle');
  });
});

describe('choosing the workflow (check 1)', () => {
  const a = {
    order: 1,
    start: { any: [{ all: [{ field: 'g', op: 'in' as const, value: ['202'] }] }] },
    validFrom: '2026-01-01',
    validTo: '2026-12-31',
    name: 'A',
  };
  const b = {
    order: 2,
    start: { any: [{ all: [{ field: 'g', op: 'in' as const, value: ['202', '204'] }] }] },
    validFrom: '2026-01-01',
    name: 'B',
  };
  const fb = { order: 999, fallback: true, name: 'fallback' };
  const all = [fb, b, a];
  it('picks the first matching in order, then the fallback', () => {
    expect(selectDefinition(all, '2026-06-01', { fields: { g: '202' } })?.name).toBe('A');
    expect(selectDefinition(all, '2026-06-01', { fields: { g: '204' } })?.name).toBe('B');
    expect(selectDefinition(all, '2026-06-01', { fields: { g: '300' } })?.name).toBe('fallback');
  });
  it('respects validity dates', () => {
    expect(selectDefinition(all, '2027-01-15', { fields: { g: '202' } })?.name).toBe('B');
    expect(selectDefinition(all, '2025-06-01', { fields: { g: '202' } })?.name).toBe('fallback');
  });
});
