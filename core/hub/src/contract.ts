// The connector contract (integration-hub.md §4.1). A connector is code in the catalogue; it never writes to the database:
// it returns records and the platform maps them to commands (rule 1). Every connector ships a simulator (rule 2).

export type ErrorKind =
  | 'transient'
  | 'rate_limited'
  | 'auth_expired'
  | 'permanent'
  | 'mapping'
  | 'conflict'
  | 'not_repeatable_unknown';

export type CredentialKind =
  | 'key'
  | 'token_pair'
  | 'username_password'
  | 'client_certificate'
  | 'signing_key'
  | 'file_transfer_key';

export type ConnectorStatus = 'planned' | 'simulator' | 'beta' | 'live';

export interface ConnectorDescription {
  /** `family.name`, lower case: the key that connections point to. */
  key: string;
  nameEn: string;
  nameAr: string;
  /** The module that owns it, and so its process owner. */
  module: string;
  kind: 'data' | 'file' | 'channel';
  reads: readonly string[];
  writes: readonly string[];
  credentialKind: CredentialKind | null;
  /** What it sends outside (§4.9): declared, never empty by accident; an empty list says it sends nothing. */
  dataCategories: readonly string[];
  /** Hostnames the egress gate lets it reach (https only). */
  allowedDomains: readonly string[];
  /** The provider costs money or needs a contract: `live` needs the owner's recorded approval. */
  needsApproval: boolean;
  /** Moves money or sends documents to an authority: `live` also needs a second administrator. */
  movesMoneyOrAuthority: boolean;
  status: ConnectorStatus;
}

export interface TestResult {
  ok: boolean;
  messageEn: string;
  messageAr: string;
}

export interface PullResult {
  records: Record<string, unknown>[];
  cursor: string | null;
}

/** The stand-in for the outside system: believable data and failures, no network. */
export interface Simulator {
  test(): TestResult;
  pull?(cursor: string | null): PullResult;
}

export interface Connector {
  describe: ConnectorDescription;
  /** A check that changes nothing: can it authenticate and reach the system. Real calls only in sandbox or live mode. */
  test(): Promise<TestResult>;
  pull?(cursor: string | null): Promise<PullResult>;
  simulate: Simulator;
  /** Maps the outside system's failure to the platform's error kinds (§4.7). */
  errors(failure: unknown): ErrorKind;
}

export const defineConnector = (c: Connector): Connector => c;

const KEY = /^[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*$/;
const HOST = /^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$/;

/** What the build's contract check says about a connector. Empty means it satisfies the contract. */
export function contractProblems(c: Connector): string[] {
  const d = c.describe as Partial<ConnectorDescription> | undefined;
  const out: string[] = [];
  const name = d?.key ?? '(no key)';
  if (!d?.key || !KEY.test(d.key)) out.push(`${name}: the key must be family.name in lower case`);
  if (!d?.nameEn?.trim() || !d?.nameAr?.trim()) out.push(`${name}: needs a name in both languages`);
  if (!Array.isArray(d?.dataCategories)) out.push(`${name}: must declare the data categories it sends`);
  if (!Array.isArray(d?.allowedDomains)) out.push(`${name}: must declare its allowed domains`);
  else if (d.allowedDomains.some((h) => !HOST.test(h)))
    out.push(`${name}: an allowed domain is not a plain hostname`);
  if (typeof d?.needsApproval !== 'boolean')
    out.push(`${name}: must say whether the provider needs the owner's approval`);
  if (typeof d?.movesMoneyOrAuthority !== 'boolean')
    out.push(`${name}: must say whether it moves money or sends to an authority`);
  if (d?.movesMoneyOrAuthority && d.needsApproval === false)
    out.push(`${name}: a money or authority connector needs approval`);
  if (typeof c.test !== 'function') out.push(`${name}: has no test`);
  if (typeof c.errors !== 'function') out.push(`${name}: has no error map`);
  if (!c.simulate || typeof c.simulate.test !== 'function') out.push(`${name}: has no simulator`);
  if (d?.kind === 'data' && !c.pull) out.push(`${name}: a data connector needs a pull in this version`);
  if (d?.kind === 'data' && c.pull && !c.simulate?.pull) out.push(`${name}: its simulator must also pull`);
  return out;
}
