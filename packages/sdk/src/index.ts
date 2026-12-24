// The typed client core for the Algonova API (api-and-webhooks.md §4.14): an Idempotency-Key per logical call that its own
// retries reuse, waiting for Retry-After, and errors by code. Money and quantities stay decimal strings, never numbers.
// The generated one-function-per-command layer follows with the API description (not in this slice).
import { randomUUID } from 'node:crypto';

export interface ApiErrorBody {
  code: string;
  status: number;
  message?: { en: string; ar: string };
  request_id?: string;
  retryable?: boolean;
  details?: unknown;
}

export class AlgonovaApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    readonly body: ApiErrorBody,
  ) {
    super(body.message?.en ?? code);
    this.name = 'AlgonovaApiError';
  }
  get retryable(): boolean {
    return this.body.retryable === true;
  }
}

export interface ClientOptions {
  baseUrl: string;
  /** `algn_live_…` or `algn_test_…`. Server-side only. */
  key: string;
  maxRetries?: number;
  fetch?: typeof fetch;
  sleep?: (ms: number) => Promise<void>;
}

/** A money value on the wire: a decimal string and a currency, never a number. */
export interface Money {
  amount: string;
  currency: string;
}

export function money(amount: string, currency: string): Money {
  if (!/^-?\d+(\.\d+)?$/.test(amount)) throw new Error('A money amount is a decimal string');
  return { amount, currency };
}

export function createClient(options: ClientOptions) {
  const doFetch = options.fetch ?? fetch;
  const sleep = options.sleep ?? ((ms: number) => new Promise<void>((r) => setTimeout(r, ms)));
  const retries = options.maxRetries ?? 3;

  /** `name` is `module.object.action`; the same idempotency key is used for every retry of this one call. */
  async function call<T = unknown>(
    name: string,
    input: unknown,
    idempotencyKey: string = randomUUID(),
  ): Promise<T> {
    const url = `${options.baseUrl.replace(/\/$/, '')}/v1/${name.split('.').join('/')}`;
    for (let attempt = 0; ; attempt++) {
      const res = await doFetch(url, {
        method: 'POST',
        headers: {
          authorization: `Bearer ${options.key}`,
          'content-type': 'application/json',
          'idempotency-key': idempotencyKey,
        },
        body: JSON.stringify(input ?? {}),
      });
      const json = (await res.json().catch(() => ({}))) as { data?: T; error?: ApiErrorBody };
      if (res.ok) return json.data as T;
      const body: ApiErrorBody = json.error ?? {
        code: 'unavailable',
        status: res.status,
        retryable: res.status >= 500,
      };
      const retryable = res.status === 429 || (body.retryable === true && res.status >= 500);
      if (retryable && attempt < retries) {
        const wait = Number(res.headers.get('retry-after') ?? '') || 2 ** attempt;
        await sleep(wait * 1000);
        continue;
      }
      throw new AlgonovaApiError(res.status, body.code, body);
    }
  }
  return { call };
}
