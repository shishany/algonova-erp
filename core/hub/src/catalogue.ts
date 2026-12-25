import { contractProblems, defineConnector, type Connector } from './contract';

// The connector catalogue (§4.10): declared in code, global, read-only to companies. Connectors are named here when they are
// built, not in the specification; the owner's approval names the provider (ADR-0014). Today it holds one stand-in used to
// prove the harness; the bank statement file connector is the next slice and needs no paid provider.

export const SAMPLE_ECHO = defineConnector({
  describe: {
    key: 'sample.echo',
    nameEn: 'Sample echo (simulator only)',
    nameAr: 'موصل تجريبي (محاكاة فقط)',
    module: 'integration',
    kind: 'data',
    reads: ['sample.message'],
    writes: [],
    credentialKind: null,
    dataCategories: [],
    allowedDomains: [],
    needsApproval: false,
    movesMoneyOrAuthority: false,
    status: 'simulator',
  },
  async test() {
    return {
      ok: false,
      messageEn: 'This connector has no outside system',
      messageAr: 'لا يوجد نظام خارجي لهذا الموصل',
    };
  },
  async pull() {
    return { records: [], cursor: null };
  },
  simulate: {
    test: () => ({ ok: true, messageEn: 'The simulator answers', messageAr: 'المحاكي يعمل' }),
    pull: (cursor) => {
      const next = Number(cursor ?? '0') + 1;
      return { records: [{ id: `m-${next}`, text: `message ${next}` }], cursor: String(next) };
    },
  },
  errors: () => 'permanent',
});

export type Catalogue = ReadonlyMap<string, Connector>;

/** Builds a catalogue and refuses a connector that breaks the contract (acceptance 1). */
export function buildCatalogue(connectors: readonly Connector[]): Catalogue {
  const map = new Map<string, Connector>();
  for (const c of connectors) {
    const problems = contractProblems(c);
    if (problems.length) throw new Error(`Connector refused: ${problems.join('; ')}`);
    if (map.has(c.describe.key)) throw new Error(`Connector ${c.describe.key} is declared twice`);
    map.set(c.describe.key, c);
  }
  return map;
}

export const CATALOGUE: Catalogue = buildCatalogue([SAMPLE_ECHO]);
