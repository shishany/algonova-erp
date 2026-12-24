import { createHmac, randomBytes, timingSafeEqual } from 'node:crypto';

// API keys (api-and-webhooks.md §4.1): a visible prefix that says what kind of key it is, then a random secret. Only the
// prefix and a keyed hash are stored; the key is shown once.

export type KeyEnvironment = 'live' | 'test';

const KEY = /^algn_(live|test)_([a-z0-9]{8})([A-Za-z0-9_-]{32,64})$/;
const PREFIX_ALPHABET = 'abcdefghijklmnopqrstuvwxyz0123456789';

/** The secret that keys the hash. Read from `API_KEY_PEPPER`; never has a default (CLAUDE.md rule 9). */
export function pepperFromEnv(env: NodeJS.ProcessEnv = process.env): string {
  const p = env.API_KEY_PEPPER;
  if (!p || p.length < 32)
    throw new Error('API_KEY_PEPPER must be set to a random value of at least 32 characters');
  return p;
}

export function hashApiKey(key: string, pepper: string): string {
  return createHmac('sha256', pepper).update(key).digest('hex');
}

export interface GeneratedKey {
  /** Shown to the person once; never stored. */
  key: string;
  prefix: string;
  keyHash: string;
}

export function generateApiKey(environment: KeyEnvironment, pepper: string): GeneratedKey {
  const id = Array.from(randomBytes(8), (b) => PREFIX_ALPHABET[b % PREFIX_ALPHABET.length]).join('');
  const prefix = `algn_${environment}_${id}`;
  const key = `${prefix}${randomBytes(32).toString('base64url')}`;
  return { key, prefix, keyHash: hashApiKey(key, pepper) };
}

export interface ParsedKey {
  environment: KeyEnvironment;
  prefix: string;
}

/** Null when the text is not shaped like a key; the caller answers the same as for a wrong key. */
export function parseApiKey(raw: string): ParsedKey | null {
  const m = KEY.exec(raw);
  return m ? { environment: m[1] as KeyEnvironment, prefix: `algn_${m[1]}_${m[2]}` } : null;
}

export function keyMatches(key: string, pepper: string, expectedHex: string): boolean {
  const a = Buffer.from(hashApiKey(key, pepper), 'hex');
  const b = Buffer.from(expectedHex, 'hex');
  return a.length === b.length && timingSafeEqual(a, b);
}
