// Rate limits and sign-in lockout (api-and-webhooks.md §4.3). The counters sit behind these small interfaces: in memory
// today (one local process), a shared store later (rule 11, ADR-0001).

export interface RateDecision {
  ok: boolean;
  remaining: number;
  retryAfterSeconds: number;
}

export interface RateLimiter {
  /** Spends `cost` from the bucket `key` that refills at `perMinute`. */
  take(key: string, cost: number, perMinute: number, nowMs: number): RateDecision;
}

/** A token bucket whose capacity is one minute of the rate. */
export class MemoryRateLimiter implements RateLimiter {
  private readonly buckets = new Map<string, { tokens: number; at: number }>();

  take(key: string, cost: number, perMinute: number, nowMs: number): RateDecision {
    const b = this.buckets.get(key) ?? { tokens: perMinute, at: nowMs };
    b.tokens = Math.min(perMinute, b.tokens + ((nowMs - b.at) / 60_000) * perMinute);
    b.at = nowMs;
    this.buckets.set(key, b);
    if (b.tokens >= cost) {
      b.tokens -= cost;
      return { ok: true, remaining: Math.floor(b.tokens), retryAfterSeconds: 0 };
    }
    const wait = ((cost - b.tokens) / perMinute) * 60;
    return { ok: false, remaining: Math.floor(b.tokens), retryAfterSeconds: Math.max(1, Math.ceil(wait)) };
  }
}

export interface FailureLock {
  fail(key: string, nowMs: number): void;
  locked(key: string, nowMs: number): boolean;
  clear(key: string): void;
}

/** After `limit` failures inside `windowMs` the key is locked for `lockMs`. */
export class MemoryFailureLock implements FailureLock {
  private readonly failures = new Map<string, number[]>();
  private readonly until = new Map<string, number>();

  constructor(
    private readonly limit = 10,
    private readonly windowMs = 15 * 60_000,
    private readonly lockMs = 15 * 60_000,
  ) {}

  fail(key: string, nowMs: number): void {
    const recent = (this.failures.get(key) ?? []).filter((t) => nowMs - t < this.windowMs);
    recent.push(nowMs);
    this.failures.set(key, recent);
    if (recent.length >= this.limit) this.until.set(key, nowMs + this.lockMs);
  }

  locked(key: string, nowMs: number): boolean {
    return (this.until.get(key) ?? 0) > nowMs;
  }

  clear(key: string): void {
    this.failures.delete(key);
    this.until.delete(key);
  }
}
