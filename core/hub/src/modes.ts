export type Mode = 'simulator' | 'sandbox' | 'live';

/** Records made through a simulator or sandbox connection are marked so test data is never taken for real (§4.2 rule 5). */
export function sourceFor(connectorKey: string, mode: Mode): string {
  return mode === 'simulator'
    ? `${connectorKey}-sim`
    : mode === 'sandbox'
      ? `${connectorKey}-sandbox`
      : connectorKey;
}

export type ExpiryStage = 'none' | 'ok' | 'due_30' | 'due_14' | 'due_3' | 'expired';

/** Where a credential stands against its expiry date: the alerts fire at 30, 14 and 3 days (§4.3 rule 2). */
export function credentialStage(expiresOn: string | null, today: string): ExpiryStage {
  if (!expiresOn) return 'none';
  const days = Math.round(
    (Date.parse(`${expiresOn}T00:00:00Z`) - Date.parse(`${today}T00:00:00Z`)) / 86_400_000,
  );
  return days < 0 ? 'expired' : days <= 3 ? 'due_3' : days <= 14 ? 'due_14' : days <= 30 ? 'due_30' : 'ok';
}

export interface HealthInput {
  status: string;
  mode: Mode;
  expectedIntervalMinutes: number | null;
  lastSuccessAt: string | null;
  lastFailureAt: string | null;
  credentialStages: ExpiryStage[];
}

export interface Health {
  status: string;
  /** Minutes since the last success, when there was one. */
  lagMinutes: number | null;
  stale: boolean;
  expiring: boolean;
  /** A connection that is not live feeds the company with test data and the monitor says so. */
  testData: boolean;
}

/** A connection that stops delivering for longer than its expected interval is stale (§4.8 rule 2). */
export function computeHealth(h: HealthInput, nowMs: number): Health {
  const lag = h.lastSuccessAt ? Math.floor((nowMs - Date.parse(h.lastSuccessAt)) / 60_000) : null;
  const stale =
    h.status === 'active' &&
    h.expectedIntervalMinutes !== null &&
    lag !== null &&
    lag > h.expectedIntervalMinutes;
  const expiring = h.credentialStages.some(
    (s) => s === 'due_30' || s === 'due_14' || s === 'due_3' || s === 'expired',
  );
  const failing =
    h.lastFailureAt !== null &&
    (h.lastSuccessAt === null || Date.parse(h.lastFailureAt) > Date.parse(h.lastSuccessAt));
  const status =
    h.status === 'needs_sign_in' || h.status === 'paused' || h.status === 'draft'
      ? h.status
      : failing
        ? 'failing'
        : stale
          ? 'stale'
          : expiring
            ? 'expiring'
            : h.status;
  return { status, lagMinutes: lag, stale, expiring, testData: h.mode !== 'live' };
}
