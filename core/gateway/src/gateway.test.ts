import { defineCommand } from '@algonova/kernel';
import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { describeApi } from './describe';
import { HUMAN_ONLY, buildRegistry, exposureProblems, isHumanOnly, matchesAny } from './exposure';
import { generateApiKey, hashApiKey, keyMatches, parseApiKey, pepperFromEnv } from './keys';
import { MemoryFailureLock, MemoryRateLimiter } from './limits';

const PEPPER = 'p'.repeat(40);
type AnyCommand = Parameters<typeof exposureProblems>[0];
const cmd = (name: string, api?: Parameters<typeof defineCommand>[0]['api']) =>
  defineCommand({
    name,
    permission: 'x.y.view',
    schema: z.object({ a: z.string() }),
    handler: async () => 1,
    api,
  }) as unknown as AnyCommand;
const api = { exposure: 'api' as const, summaryEn: 'Do a thing', summaryAr: 'افعل شيئا' };

describe('keys', () => {
  it('a key has a visible prefix of its kind, is stored only as a keyed hash and verifies', () => {
    const k = generateApiKey('live', PEPPER);
    expect(k.prefix).toMatch(/^algn_live_[a-z0-9]{8}$/);
    expect(k.key.startsWith(k.prefix)).toBe(true);
    expect(k.keyHash).toBe(hashApiKey(k.key, PEPPER));
    expect(k.keyHash).not.toContain(k.key);
    expect(parseApiKey(k.key)).toEqual({ environment: 'live', prefix: k.prefix });
    expect(keyMatches(k.key, PEPPER, k.keyHash)).toBe(true);
    expect(keyMatches(`${k.key}x`, PEPPER, k.keyHash)).toBe(false);
    expect(keyMatches(k.key, 'q'.repeat(40), k.keyHash)).toBe(false);
    expect(parseApiKey('algn_live_short')).toBeNull();
    expect(parseApiKey(generateApiKey('test', PEPPER).key)?.environment).toBe('test');
  });
  it('the pepper has no default and must be long', () => {
    expect(() => pepperFromEnv({})).toThrow();
    expect(() => pepperFromEnv({ API_KEY_PEPPER: 'short' })).toThrow();
    expect(pepperFromEnv({ API_KEY_PEPPER: PEPPER })).toBe(PEPPER);
  });
});

describe('closed by default', () => {
  it('only a command that carries an api entry is reachable; a human-only one never is, even if marked', () => {
    const reg = buildRegistry([
      cmd('masterdata.party.create', api),
      cmd('masterdata.party.merge'),
      cmd('workflow.task.act', api),
      cmd('integration.api_key.issue', api),
      cmd('ap.payment.release', api),
    ]);
    expect([...reg.exposed.keys()]).toEqual(['masterdata.party.create']);
  });
  it('a guard flags an exposed command without both summaries or on the human-only list', () => {
    expect(exposureProblems(cmd('a.b.c', { exposure: 'api', summaryEn: 'x', summaryAr: ' ' }))).toHaveLength(
      1,
    );
    expect(exposureProblems(cmd('workflow.task.act', api))[0]).toMatch(/human-only/);
    expect(exposureProblems(cmd('a.b.c', api))).toEqual([]);
  });
  it('patterns match whole names only; an empty scope matches nothing', () => {
    expect(matchesAny(['masterdata.party.*'], 'masterdata.party.create')).toBe(true);
    expect(matchesAny(['masterdata.party.*'], 'masterdata.product.create')).toBe(false);
    expect(matchesAny(['masterdata.party.create'], 'masterdata.party.create_x')).toBe(false);
    expect(matchesAny([], 'masterdata.party.create')).toBe(false);
  });
  it('the human-only list covers the specification: approvals, payments, sign-offs, roles, keys, differences', () => {
    for (const n of [
      'workflow.task.act',
      'ap.payment.release',
      'statements.signoff.sign_ap',
      'integration.migration.sign_off_step',
      'core.role.change',
      'integration.api_key.rotate',
      'bank.reconciliation.accept_difference',
    ])
      expect(isHumanOnly(n), n).toBe(true);
    expect(HUMAN_ONLY.length).toBeGreaterThan(10);
  });
  it('the description lists exposed commands in both languages with their input shape', () => {
    const d = describeApi(buildRegistry([cmd('masterdata.party.create', api)]));
    expect(d.commands[0]).toMatchObject({
      path: '/v1/masterdata/party/create',
      summary: { ar: 'افعل شيئا' },
      cost: 2,
    });
    expect(JSON.stringify(d.commands[0]?.input)).toContain('"a"');
  });
});

describe('limits', () => {
  it('spends a bucket by cost and says when to come back', () => {
    const l = new MemoryRateLimiter();
    expect(l.take('k', 2, 4, 0).ok).toBe(true);
    expect(l.take('k', 2, 4, 0).ok).toBe(true);
    const third = l.take('k', 2, 4, 0);
    expect(third).toMatchObject({ ok: false });
    expect(third.retryAfterSeconds).toBeGreaterThan(0);
    expect(l.take('k', 2, 4, 60_000).ok).toBe(true);
  });
  it('locks after repeated failures and unlocks after the lock time', () => {
    const lock = new MemoryFailureLock(3, 60_000, 60_000);
    for (let i = 0; i < 3; i++) lock.fail('p', i);
    expect(lock.locked('p', 10)).toBe(true);
    expect(lock.locked('p', 70_000)).toBe(false);
  });
});
