import { createParty, createProduct, addRelationship, setImportedStatus } from '@algonova/masterdata';
import { executeCommand, getPool } from '@algonova/kernel';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser } from '@algonova/testing';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { afterAll, it } from 'vitest';
import { approveTerm, importAgreement, importWork } from './index';
import {
  GENERIC_NAME_MIN_REPEATS,
  mapClient,
  mapContact,
  mapJobStatus,
  parseCsv,
  tally,
  toMoney,
  type ClientIn,
  type Issue,
  type Row,
} from './tracker';

// `pnpm db:import-tracker`: imports the Conformity Advisory registers of the old system (the Tracker) into the LOCAL
// database, only through the Phase 04 commands, and writes the reconciliation. Safe to run again: every record is
// found again by `source` + `external_id` and nothing is created twice.
//
// The export is real client data. It is read from TRACKER_EXPORT_DIR (default C:\dev\tracker-export), outside the
// repository. This script prints counts and categories only; row-level detail (ids, reasons, never contact data) goes
// to a file in the export folder, which is also outside the repository.
const EXPORT_DIR = process.env.TRACKER_EXPORT_DIR ?? 'C:/dev/tracker-export';
const SOURCE = 'tracker';
const COMPANY_ID = COMPANY.sa;
const CURRENCY = 'SAR';
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');

const SERVICES: Record<string, string> = {
  SC: 'SC request application',
  PCoC: 'PCoC request application',
  HS: 'HS code classification',
  REG: 'Product registration (regulated and non-regulated)',
  EXEMPT: 'Certificate Exemption (Non-Commercial)',
  MIMR: 'MIMR declaration application',
  CB: 'Assistance with the CB',
  CONSULTATION: 'Consultation',
};

type Outcome = 'created' | 'existing' | 'possible_duplicate' | 'rejected';
interface LogRow {
  entity: string;
  ref: string;
  outcome: Outcome;
  reason?: string;
}
const log: LogRow[] = [];
const inputs: Record<string, number> = {};
const issuesBy: Record<string, Issue[][]> = {};

const read = (f: string): Row[] => parseCsv(readFileSync(join(EXPORT_DIR, f), 'utf8'));
const count = (entity: string, outcome?: Outcome) =>
  log.filter((l) => l.entity === entity && (!outcome || l.outcome === outcome)).length;
const reasons = (entity: string) => {
  const m: Record<string, number> = {};
  for (const l of log.filter((x) => x.entity === entity && x.outcome === 'rejected'))
    m[l.reason ?? 'unknown'] = (m[l.reason ?? 'unknown'] ?? 0) + 1;
  return m;
};

afterAll(closeAdminPool);

it('imports the Tracker export and reconciles it', async () => {
  const admin = adminPool();
  const q = async <T extends object>(sql: string, p: unknown[] = []) => (await admin.query<T>(sql, p)).rows;

  // ---- the importing identity (a staff user of the local database) ------------------------------------------------
  const found = await q<{ id: string }>(
    "select id from auth.users where email like 'tracker-import.%' order by created_at limit 1",
  );
  const importer =
    found[0] ??
    (await createUser({
      label: 'tracker-import',
      memberships: [{ company: COMPANY_ID, roles: ['company_administrator'] }],
    }));
  const actor = actorFor(importer);

  type Result =
    | { ok: true; data: Record<string, unknown> }
    | { ok: false; code: string; message: string; details?: unknown };
  const run = async (name: string, key: string, cmd: unknown, input: unknown): Promise<Result> => {
    const r = await executeCommand(pool(), cmd as Parameters<typeof executeCommand>[1], {
      actor,
      companyId: COMPANY_ID,
      idempotencyKey: `tracker-import:${name}:${key}`,
      input,
      channel: 'import',
    });
    // The same key a second time returns the first result: that record already existed before this run.
    if (r.ok && r.replayed)
      return { ok: true, data: { ...(r.data as object), updated: true, existing: true } };
    return r as Result;
  };

  // ---- reference data the import needs (configuration, not client data) ------------------------------------------
  await q(
    `insert into masterdata.product_category (company_id, code, name_en, name_ar, base_unit, tax_category, is_sold)
     values ($1,'SVC','Services','خدمات','E48','standard',true) on conflict (company_id, code) do nothing`,
    [COMPANY_ID],
  );
  await q(
    `insert into masterdata.product_category (company_id, code, name_en, name_ar, parent_id, billing_pattern)
     select $1,'SVC-CONF','Conformity','مطابقة',id,'per_use' from masterdata.product_category where company_id=$1 and code='SVC'
     on conflict (company_id, code) do nothing`,
    [COMPANY_ID],
  );
  const category = (
    await q<{ id: string }>(
      "select id from masterdata.product_category where company_id=$1 and code='SVC-CONF'",
      [COMPANY_ID],
    )
  )[0]!.id;
  const businessLine = (
    await q<{ id: string }>("select id from org.business_line where company_id=$1 and code='CONF'", [
      COMPANY_ID,
    ])
  )[0]?.id;
  if (!businessLine)
    throw new Error('Run pnpm db:operations first: the Conformity Advisory business line is missing');

  const product: Record<string, string> = {};
  for (const [code, name] of Object.entries(SERVICES)) {
    const r = await run('product', code, createProduct, {
      kind: 'service',
      categoryId: category,
      nameEn: name,
      billingPattern: 'per_use',
      code: `CA-${code}`,
      source: SOURCE,
      externalId: code,
    });
    if (!r.ok) throw new Error(`product ${code}: ${r.message}`);
    product[code] = r.data.id as string;
  }

  // ---- read the export --------------------------------------------------------------------------------------------
  const accounts = read('accounts.csv');
  const caClients = read('ca_clients.csv');
  const contacts = read('contacts.csv');
  const agreements = read('agreements.csv');
  const requests = read('requests.csv');
  const jobs = read('jobs.csv');
  Object.assign(inputs, {
    accounts: accounts.length,
    ca_clients: caClients.length,
    contacts: contacts.length,
    agreements: agreements.length,
    requests: requests.length,
    jobs: jobs.length,
  });
  const dirById = new Map(accounts.map((a) => [a.id!, a]));
  const clients = caClients.map((c) => mapClient(c, dirById.get(c.directory_id ?? '')));
  issuesBy.clients = clients.map((c) => c.issues);
  const clientByCode = new Map(clients.map((c) => [c.externalId, c]));
  const codeByDirectory = new Map(caClients.map((c) => [c.directory_id!, c.client_code!]));
  const partyId = new Map<string, string>();

  // ---- 1. clients → organisation parties with the customer role -----------------------------------------------------
  for (const c of clients) {
    const base = {
      kind: 'organisation',
      nameEn: c.nameEn,
      nameAr: c.nameAr,
      country: 'SA',
      language: 'ar',
      roles: ['customer'],
      vat: c.vat,
      cr: c.cr,
      email: c.email,
      mobile: c.mobile,
      source: SOURCE,
      externalId: c.externalId,
    };
    let r = await run('party', `${c.externalId}:1`, createParty, { ...base, confirmNew: false });
    let outcome: Outcome = 'created';
    if (!r.ok && /Similar parties exist/.test(r.message)) {
      // Possible duplicates are imported, marked "needs review", and counted: no client is lost to a warning.
      r = await run('party', `${c.externalId}:2`, createParty, { ...base, confirmNew: true });
      outcome = 'possible_duplicate';
    }
    if (!r.ok) {
      log.push({ entity: 'client', ref: c.externalId, outcome: 'rejected', reason: r.message.slice(0, 80) });
      continue;
    }
    if (r.data.updated) outcome = 'existing';
    partyId.set(c.externalId, r.data.id as string);
    const s = await run('party-status', c.externalId, setImportedStatus, {
      partyId: r.data.id,
      status: c.status,
      blockReason: c.blockReason,
      importInfo: c.importInfo,
    });
    if (!s.ok) {
      log.push({ entity: 'client', ref: c.externalId, outcome: 'rejected', reason: `status: ${s.message}` });
      continue;
    }
    log.push({ entity: 'client', ref: c.externalId, outcome });
  }

  // ---- 2. end-client links ----------------------------------------------------------------------------------------
  for (const c of clients.filter((x) => x.parentExternalId)) {
    const child = partyId.get(c.externalId);
    const parent = partyId.get(c.parentExternalId!);
    if (!child || !parent) {
      log.push({
        entity: 'end_client_link',
        ref: c.externalId,
        outcome: 'rejected',
        reason: 'client or parent not imported',
      });
      continue;
    }
    const r = await run('rel', `end:${c.externalId}`, addRelationship, {
      fromPartyId: child,
      toPartyId: parent,
      kind: 'end_client_of',
    });
    log.push(
      r.ok
        ? { entity: 'end_client_link', ref: c.externalId, outcome: 'created' }
        : {
            entity: 'end_client_link',
            ref: c.externalId,
            outcome: 'rejected',
            reason: r.message.slice(0, 80),
          },
    );
  }

  // ---- 3. contacts → person parties + "contact of" ---------------------------------------------------------------
  const nameRepeats = new Map<string, number>();
  for (const c of contacts) nameRepeats.set(c.name ?? '', (nameRepeats.get(c.name ?? '') ?? 0) + 1);
  const contactIssues: Issue[][] = [];
  for (const row of contacts) {
    const ref = row.id ?? '';
    const code =
      codeByDirectory.get(row.client_id ?? '') ??
      (clientByCode.has(row.client_id ?? '') ? row.client_id! : undefined);
    if (!code) {
      log.push({ entity: 'contact', ref, outcome: 'rejected', reason: 'no matching client' });
      continue;
    }
    const org = partyId.get(code);
    if (!org) {
      log.push({ entity: 'contact', ref, outcome: 'rejected', reason: 'client not imported' });
      continue;
    }
    const c = mapContact(row, code, clientByCode.get(code), nameRepeats.get(row.name ?? '') ?? 0);
    contactIssues.push(c.issues);
    const base = {
      kind: 'person',
      nameEn: c.nameEn,
      country: 'SA',
      language: 'ar',
      roles: ['contact'],
      email: c.email,
      mobile: c.mobile,
      source: SOURCE,
      externalId: c.externalId,
    };
    let outcome: Outcome = 'created';
    let r = c.generic
      ? await run('party', `${c.externalId}:2`, createParty, { ...base, confirmNew: true })
      : await run('party', `${c.externalId}:1`, createParty, { ...base, confirmNew: false });
    if (!r.ok && /Similar parties exist/.test(r.message)) {
      r = await run('party', `${c.externalId}:2`, createParty, { ...base, confirmNew: true });
      outcome = 'possible_duplicate';
    }
    if (!r.ok) {
      log.push({ entity: 'contact', ref, outcome: 'rejected', reason: r.message.slice(0, 80) });
      continue;
    }
    if (r.data.updated) outcome = 'existing';
    const rel = await run('rel', `contact:${c.externalId}`, addRelationship, {
      fromPartyId: r.data.id,
      toPartyId: org,
      kind: 'contact_of',
      jobTitleEn: c.jobTitle,
      isPrimary: false,
    });
    log.push(
      rel.ok
        ? { entity: 'contact', ref, outcome }
        : { entity: 'contact', ref, outcome: 'rejected', reason: `link: ${rel.message.slice(0, 70)}` },
    );
  }
  issuesBy.contacts = contactIssues;

  // ---- 4. agreements (rates become lines; zero rates are free services and carry no price) -----------------------------
  const agIssues: Issue[][] = [];
  for (const a of agreements) {
    const ref = a.id ?? '';
    const code = a.client_id ?? '';
    const client = partyId.get(code);
    if (!client) {
      log.push({ entity: 'agreement', ref, outcome: 'rejected', reason: 'client not imported' });
      continue;
    }
    if (!a.approved_on) {
      log.push({ entity: 'agreement', ref, outcome: 'rejected', reason: 'no start date' });
      continue;
    }
    let rates: Array<{ fee?: number; billing_unit?: string; service_code?: string }> = [];
    try {
      rates = JSON.parse(a.rates ?? '[]');
    } catch {
      log.push({ entity: 'agreement', ref, outcome: 'rejected', reason: 'rates are not readable' });
      continue;
    }
    const issues: Issue[] = [];
    const lines = rates.flatMap((r) => {
      const price = toMoney(r.fee);
      const pid = r.service_code ? product[r.service_code] : undefined;
      if (!pid || price === null) return [];
      if (Number(price) === 0) {
        issues.push('zero_price_line');
        return [];
      }
      return [
        {
          externalId: `${ref}:${r.service_code}`,
          productId: pid,
          unitPrice: price,
          billingPattern: 'per_use',
        },
      ];
    });
    agIssues.push(issues);
    const imported = await run('agreement', ref, importAgreement, {
      source: SOURCE,
      externalId: ref,
      clientPartyId: client,
      businessLineId: businessLine,
      currency: CURRENCY,
      ownerId: importer.id,
      reference: `TRK-${ref.slice(0, 8)}`,
      startsOn: a.approved_on,
      endsOn: a.expires_on ?? undefined,
      signedOn: (a.status ?? '').toLowerCase() === 'active' ? a.approved_on : undefined,
      custom: {
        import: {
          trackerStatus: a.status,
          trackerReference: a.reference,
          termsText: a.terms,
          documentsReceived: {
            nda: a.nda_received === 'true',
            cr: a.cr_received === 'true',
            vat: a.vat_received === 'true',
            address: a.address_received === 'true',
            bank: a.bank_received === 'true',
          },
        },
      },
      lines,
    });
    if (!imported.ok) {
      log.push({ entity: 'agreement', ref, outcome: 'rejected', reason: imported.message.slice(0, 80) });
      continue;
    }
    if ((a.status ?? '').toLowerCase() === 'active' && imported.data.termStatus !== 'approved') {
      const ap = await run('agreement-approve', ref, approveTerm, { termId: imported.data.termId });
      if (!ap.ok) {
        log.push({
          entity: 'agreement',
          ref,
          outcome: 'rejected',
          reason: `approval: ${ap.message.slice(0, 70)}`,
        });
        continue;
      }
    }
    log.push({ entity: 'agreement', ref, outcome: imported.data.existing ? 'existing' : 'created' });
  }
  issuesBy.agreements = agIssues;

  // ---- 5. requests and jobs ---------------------------------------------------------------------------------------
  const requestByJob = new Map(requests.filter((r) => r.job_id).map((r) => [r.job_id!, r]));
  const jobIds = new Set(jobs.map((j) => j.id));
  for (const r of requests)
    if (!r.job_id || !jobIds.has(r.job_id))
      log.push({
        entity: 'request',
        ref: r.id ?? '',
        outcome: 'rejected',
        reason: 'request has no job in the export',
      });
  const jobIssues: Issue[][] = [];
  for (const j of jobs) {
    const ref = j.id ?? '';
    const client = partyId.get(j.client_id ?? '');
    const pid = product[j.service_code ?? ''];
    const fee = toMoney(j.fee ?? null);
    const reasonsOut: string[] = [];
    if (!client) reasonsOut.push('client not imported');
    if (!pid) reasonsOut.push('unknown service code');
    if (fee === null) reasonsOut.push('fee is not a number');
    if (!j.opened_on) reasonsOut.push('no opened date');
    if (reasonsOut.length) {
      log.push({ entity: 'job', ref, outcome: 'rejected', reason: reasonsOut.join('; ') });
      if (requestByJob.has(ref))
        log.push({
          entity: 'request',
          ref: requestByJob.get(ref)!.id ?? '',
          outcome: 'rejected',
          reason: 'its job was rejected',
        });
      continue;
    }
    const st = mapJobStatus(j.status ?? null);
    const issues: Issue[] = ['owner_not_mapped', 'due_date_defaulted'];
    const req = requestByJob.get(ref);
    if (!req) issues.push('job_without_request');
    if (st.status === 'completed' && !j.issued_on) issues.push('completed_date_defaulted');
    const invoiced = j.invoiced === 'true';
    if (invoiced && !j.invoiced_on) issues.push('invoice_date_defaulted');
    jobIssues.push(issues);
    const service = SERVICES[j.service_code!]!;
    const r = await run('work', ref, importWork, {
      source: SOURCE,
      jobExternalId: ref,
      requestExternalId: req?.id ?? undefined,
      clientPartyId: client,
      businessLineId: businessLine,
      currency: CURRENCY,
      productId: pid,
      subject: req?.product_name ?? service,
      ownerId: importer.id,
      openedOn: j.opened_on,
      dueOn: j.opened_on,
      fee,
      status: st.status,
      waitingOn: st.waitingOn,
      completedOn: j.issued_on ?? j.invoiced_on ?? j.opened_on,
      cancelledReason: st.status === 'cancelled' ? 'Cancelled in the old system' : undefined,
      requestCustom: req
        ? {
            import: {
              description: req.description,
              hsCodeHint: req.hs_code_hint,
              models: req.models_text,
              brand: req.brand_text,
              staffNote: req.staff_note,
              trackerStatus: req.status,
              trackerCreatedAt: req.created_at,
            },
          }
        : {},
      jobCustom: {
        import: {
          trackerStatus: j.status,
          trackerOwnerId: j.owner_id,
          trackerCheckedBy: j.checked_by,
          serviceCode: j.service_code,
          hsCode: j.hs_code,
          certificationBodyId: j.cb_id,
          saberNo: j.saber_no,
          certNo: j.cert_no,
          issuedOn: j.issued_on,
          expiresOn: j.expires_on,
          expiryOverride: j.expiry_override,
          paid: j.paid === 'true',
        },
      },
      invoice: invoiced
        ? { ref: `TRK-${ref.slice(0, 8)}`, on: j.invoiced_on ?? j.opened_on, amount: fee }
        : undefined,
    });
    if (!r.ok) {
      log.push({ entity: 'job', ref, outcome: 'rejected', reason: r.message.slice(0, 80) });
      if (req)
        log.push({
          entity: 'request',
          ref: req.id ?? '',
          outcome: 'rejected',
          reason: 'its job was rejected',
        });
      continue;
    }
    log.push({ entity: 'job', ref, outcome: r.data.existing ? 'existing' : 'created' });
    if (req)
      log.push({ entity: 'request', ref: req.id ?? '', outcome: r.data.existing ? 'existing' : 'created' });
  }
  issuesBy.jobs = jobIssues;

  // ---- reconciliation (parties.md §9 step 7) ----------------------------------------------------------------------
  const one = async (sql: string) => Number((await q<{ n: string }>(sql, [COMPANY_ID, SOURCE]))[0]!.n);
  const byStatus = await q<{ status: string; n: string }>(
    "select status, count(*)::text n from masterdata.party where company_id=$1 and source=$2 and external_id like 'CL-%' group by 1 order by 1",
    [COMPANY_ID, SOURCE],
  );
  const inDb = {
    clients: await one(
      "select count(*) n from masterdata.party where company_id=$1 and source=$2 and external_id like 'CL-%'",
    ),
    contacts: await one(
      "select count(*) n from masterdata.party p where company_id=$1 and source=$2 and external_id not like 'CL-%'",
    ),
    customerRoles: await one(
      "select count(*) n from masterdata.party_role r join masterdata.party p on p.company_id=r.company_id and p.id=r.party_id where p.company_id=$1 and p.source=$2 and r.role='customer'",
    ),
    contactsLinked: await one(
      "select count(*) n from masterdata.party p where p.company_id=$1 and p.source=$2 and p.external_id not like 'CL-%' and exists (select 1 from masterdata.party_relationship r where r.company_id=p.company_id and r.from_party_id=p.id and r.kind='contact_of' and r.active)",
    ),
    endClientLinks: await one(
      "select count(*) n from masterdata.party_relationship r join masterdata.party p on p.company_id=r.company_id and p.id=r.from_party_id where r.company_id=$1 and p.source=$2 and r.kind='end_client_of' and r.active",
    ),
    duplicateVat: await one(
      "select count(*) n from (select number from masterdata.party_identifier i join masterdata.party p on p.company_id=i.company_id and p.id=i.party_id where i.company_id=$1 and p.source=$2 and i.type='vat' and i.active group by number having count(*)>1) d",
    ),
    duplicateCr: await one(
      "select count(*) n from (select number from masterdata.party_identifier i join masterdata.party p on p.company_id=i.company_id and p.id=i.party_id where i.company_id=$1 and p.source=$2 and i.type='cr' and i.active group by number having count(*)>1) d",
    ),
    needsReview: await one(
      "select count(*) n from masterdata.party where company_id=$1 and source=$2 and data_quality='needs_review'",
    ),
    agreements: await one('select count(*) n from agreements.agreement where company_id=$1 and source=$2'),
    agreementsApproved: await one(
      "select count(*) n from agreements.agreement where company_id=$1 and source=$2 and status='approved'",
    ),
    agreementLines: await one(
      'select count(*) n from agreements.agreement_line where company_id=$1 and source=$2',
    ),
    requests: await one('select count(*) n from work.request where company_id=$1 and source=$2'),
    jobs: await one('select count(*) n from work.job where company_id=$1 and source=$2'),
    billings: await one('select count(*) n from work.job_billing where company_id=$1 and source=$2'),
  };
  const jobsByStatus = await q<{ status: string; n: string }>(
    'select status, count(*)::text n from work.job where company_id=$1 and source=$2 group by 1 order by 1',
    [COMPANY_ID, SOURCE],
  );
  const missingCodes = clients.filter((c) => !partyId.has(c.externalId)).length;
  const summary = {
    exportRows: inputs,
    unmatchedDirectoryRecords: accounts.filter((a) => !caClients.some((c) => c.directory_id === a.id)).length,
    clients: {
      in: clients.length,
      created: count('client', 'created'),
      existingBeforeThisRun: count('client', 'existing'),
      possibleDuplicates: count('client', 'possible_duplicate'),
      rejected: count('client', 'rejected'),
      rejectionReasons: reasons('client'),
      codesNotFoundAfterImport: missingCodes,
      byStatus: Object.fromEntries(byStatus.map((s) => [s.status, Number(s.n)])),
      issues: tally(issuesBy.clients ?? []),
    },
    endClientLinks: {
      in: clients.filter((c) => c.parentExternalId).length,
      linked: count('end_client_link', 'created'),
      rejected: count('end_client_link', 'rejected'),
    },
    contacts: {
      in: contacts.length,
      created: count('contact', 'created'),
      existingBeforeThisRun: count('contact', 'existing'),
      possibleDuplicates: count('contact', 'possible_duplicate'),
      rejected: count('contact', 'rejected'),
      rejectionReasons: reasons('contact'),
      genericNameRule: `name shared by ${GENERIC_NAME_MIN_REPEATS}+ contacts`,
      issues: tally(issuesBy.contacts ?? []),
    },
    agreements: {
      in: agreements.length,
      created: count('agreement', 'created'),
      existingBeforeThisRun: count('agreement', 'existing'),
      rejected: count('agreement', 'rejected'),
      rejectionReasons: reasons('agreement'),
      issues: tally(issuesBy.agreements ?? []),
    },
    requests: {
      in: requests.length,
      created: count('request', 'created'),
      existingBeforeThisRun: count('request', 'existing'),
      rejected: count('request', 'rejected'),
      rejectionReasons: reasons('request'),
    },
    jobs: {
      in: jobs.length,
      created: count('job', 'created'),
      existingBeforeThisRun: count('job', 'existing'),
      rejected: count('job', 'rejected'),
      rejectionReasons: reasons('job'),
      byStatus: Object.fromEntries(jobsByStatus.map((s) => [s.status, Number(s.n)])),
      issues: tally(issuesBy.jobs ?? []),
    },
    inDatabase: inDb,
  };
  mkdirSync(join(EXPORT_DIR, 'reconciliation'), { recursive: true });
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  writeFileSync(
    join(EXPORT_DIR, 'reconciliation', `summary-${stamp}.json`),
    JSON.stringify(summary, null, 2),
  );
  writeFileSync(join(EXPORT_DIR, 'reconciliation', `detail-${stamp}.json`), JSON.stringify(log, null, 2));
  // Counts and categories only: no client names or contact details reach the console.
  console.log(`RECONCILIATION ${JSON.stringify(summary, null, 2)}`);
  void (null as unknown as ClientIn);
}, 600_000);
