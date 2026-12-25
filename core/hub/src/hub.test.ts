import { describe, expect, it } from 'vitest';
import { SAMPLE_ECHO, buildCatalogue } from './catalogue';
import { contractProblems, defineConnector, type Connector } from './contract';
import { computeHealth, credentialStage, sourceFor } from './modes';

const good = SAMPLE_ECHO;
const broken = (patch: Record<string, unknown>) => ({ ...good, ...patch }) as unknown as Connector;

describe('the connector contract', () => {
  it('the delivered connector satisfies it', () => {
    expect(contractProblems(good)).toEqual([]);
    expect(buildCatalogue([good]).get('sample.echo')).toBe(good);
  });
  it('a connector without a simulator, a test, an error map or declared categories is refused', () => {
    expect(contractProblems(broken({ simulate: undefined })).join()).toMatch(/simulator/);
    expect(contractProblems(broken({ test: undefined })).join()).toMatch(/no test/);
    expect(contractProblems(broken({ errors: undefined })).join()).toMatch(/error map/);
    expect(
      contractProblems(broken({ describe: { ...good.describe, dataCategories: undefined } })).join(),
    ).toMatch(/categories/);
    expect(() => buildCatalogue([broken({ simulate: undefined })])).toThrow(/refused/);
  });
  it('a money connector must need approval, domains must be plain hostnames, and a data connector must pull', () => {
    expect(
      contractProblems(broken({ describe: { ...good.describe, movesMoneyOrAuthority: true } })).join(),
    ).toMatch(/needs approval/);
    expect(
      contractProblems(broken({ describe: { ...good.describe, allowedDomains: ['http://x.com/a'] } })).join(),
    ).toMatch(/hostname/);
    expect(contractProblems(defineConnector({ ...good, pull: undefined })).join()).toMatch(/pull/);
  });
  it('the simulator makes no outside call', async () => {
    const real = globalThis.fetch;
    globalThis.fetch = (() => {
      throw new Error('network is not allowed in simulator mode');
    }) as typeof fetch;
    try {
      expect(good.simulate.test().ok).toBe(true);
      expect(good.simulate.pull?.(null).records).toHaveLength(1);
    } finally {
      globalThis.fetch = real;
    }
  });
});

describe('modes and health', () => {
  it('marks the source of test data', () => {
    expect(sourceFor('bank.file', 'simulator')).toBe('bank.file-sim');
    expect(sourceFor('bank.file', 'sandbox')).toBe('bank.file-sandbox');
    expect(sourceFor('bank.file', 'live')).toBe('bank.file');
  });
  it('credential alerts fire at 30, 14 and 3 days', () => {
    const t = '2027-01-01';
    expect(credentialStage(null, t)).toBe('none');
    expect(credentialStage('2027-03-01', t)).toBe('ok');
    expect(credentialStage('2027-01-31', t)).toBe('due_30');
    expect(credentialStage('2027-01-15', t)).toBe('due_14');
    expect(credentialStage('2027-01-04', t)).toBe('due_3');
    expect(credentialStage('2026-12-31', t)).toBe('expired');
  });
  it('a connection that stops delivering becomes stale; failing and expiring show; a simulator is test data', () => {
    const now = Date.parse('2027-01-01T12:00:00Z');
    const base = {
      status: 'active',
      mode: 'live' as const,
      expectedIntervalMinutes: 60,
      lastSuccessAt: '2027-01-01T11:30:00Z',
      lastFailureAt: null,
      credentialStages: [],
    };
    expect(computeHealth(base, now)).toMatchObject({ status: 'active', stale: false, testData: false });
    expect(computeHealth({ ...base, lastSuccessAt: '2027-01-01T09:00:00Z' }, now)).toMatchObject({
      status: 'stale',
      stale: true,
    });
    expect(computeHealth({ ...base, lastFailureAt: '2027-01-01T11:45:00Z' }, now).status).toBe('failing');
    expect(computeHealth({ ...base, credentialStages: ['due_14'] }, now).status).toBe('expiring');
    expect(computeHealth({ ...base, mode: 'simulator' }, now).testData).toBe(true);
    expect(computeHealth({ ...base, status: 'needs_sign_in', lastSuccessAt: null }, now).status).toBe(
      'needs_sign_in',
    );
  });
});
