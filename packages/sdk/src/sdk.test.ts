import { describe, expect, it } from 'vitest';
import { AlgonovaApiError, createClient, money } from './index';

const res = (status: number, body: unknown, headers: Record<string, string> = {}) =>
  new Response(JSON.stringify(body), { status, headers });

describe('the client', () => {
  it('reuses one idempotency key for its own retries and waits for Retry-After', async () => {
    const seen: string[] = [];
    const waits: number[] = [];
    const answers = [
      res(429, { error: { code: 'rate_limited', status: 429 } }, { 'retry-after': '3' }),
      res(200, { data: { id: 'x' } }),
    ];
    const client = createClient({
      baseUrl: 'http://local',
      key: 'algn_test_k',
      sleep: async (ms) => void waits.push(ms),
      fetch: (async (_url: unknown, init: RequestInit) => {
        seen.push((init.headers as Record<string, string>)['idempotency-key'] ?? '');
        return answers.shift() as Response;
      }) as typeof fetch,
    });
    expect(await client.call('masterdata.party.create', {})).toEqual({ id: 'x' });
    expect(seen).toHaveLength(2);
    expect(seen[0]).toBe(seen[1]);
    expect(waits).toEqual([3000]);
  });
  it('throws a typed error and never retries a refusal', async () => {
    let n = 0;
    const client = createClient({
      baseUrl: 'http://local',
      key: 'k',
      fetch: (async () => {
        n += 1;
        return res(422, {
          error: { code: 'validation.failed', status: 422, message: { en: 'bad', ar: 'سيء' } },
        });
      }) as typeof fetch,
    });
    await expect(client.call('a.b.c', {})).rejects.toMatchObject({ status: 422, code: 'validation.failed' });
    await expect(client.call('a.b.c', {})).rejects.toBeInstanceOf(AlgonovaApiError);
    expect(n).toBe(2);
  });
  it('money is a decimal string and a currency, never a number', () => {
    expect(money('1250.50', 'SAR')).toEqual({ amount: '1250.50', currency: 'SAR' });
    expect(() => money('12e3', 'SAR')).toThrow();
  });
});
