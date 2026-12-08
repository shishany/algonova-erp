# Integration and data exchange — التكامل وتبادل البيانات

| | |
| --- | --- |
| **Layer** | Core service (`core/integration`, `integration` schema); `apps/api` is the door, `apps/worker` runs jobs, the outbox, imports and connectors |
| **Phase** | 02: the API door and the event outbox. 03: job service, imports, upload templates, API keys, webhooks, the integration monitor, AI-agent access. 04: migration projects (the first real migration). Connectors: in the phase of the module that needs them |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0006) |
| **Replaces in architecture** | The integration row of §4 and principle 7 ("open by design") point here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0006) |

## 1. Purpose and scope

Data comes into Algonova ERP and goes out of it only through governed doors. Every function the screens use is also available to integrations, portals, mobile apps and AI agents, under the same rules. Data loaded from a file or another system goes through the same commands as data typed by a person.

**In scope**
- **API:** the public API generated from commands and queries, with its documentation and the typed SDK; API clients, keys, rate limits and quotas.
- **Events out:** the outbox, subscriptions and signed webhooks, with retries, dead letters and replay.
- **Messages in:** inbound webhooks per connection.
- **Connectors:** the connector framework (definition, company connection, mapping, schedule) and the connector catalogue.
- **Imports:** upload templates for every master and plan, mapping, dry run, error report, import as commands.
- **Migration projects** for moving a company from earlier systems.
- **Exports:** list and record exports (with the reporting service) and the full company data export.
- **Jobs:** the job catalogue, company schedules and the run log.
- **AI agents** through MCP.
- The integration monitor and data freshness.

**Out of scope**
- What each connector does with the data (bank statements, payroll files, e-invoicing, government portals): the module that owns it specifies it; this service provides the framework.
- Users, roles and the rights of API clients and agents: the security specification. This service applies them.
- Printing and report files: the reporting service.

**Depends on:** the kernel (command and query registry, outbox, idempotency), identity (API clients, agents, rights), the screen engine (entities, fields, value lists, custom fields), notifications (failure alerts), the audit service (access log).

**Used by:** every module, the portal, the mobile app, client integrations and AI agents.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/integration-and-data-exchange.md`).

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Command / query | أمر / استعلام | The kernel's units of writing and reading. Each has a name (`sales.order.create`), a Zod schema and a permission. The API exposes exactly these |
| API client | عميل الواجهة البرمجية | A system identity that calls the API with a key. It has roles like a person |
| Outbox | صندوق الصادر | The table where a command writes its events in the same transaction, so an event is published if and only if the change happened |
| Subscription | اشتراك | A company's choice to send certain events to a webhook address |
| Connector | موصل | Code that knows another system: how to authenticate, read, write and which mappings it needs. Declared in the catalogue |
| Connection | اتصال | A company's use of a connector: its settings, a reference to its secret, its mapping, its schedule and status |
| Mapping | مطابقة الحقول | How the columns of a file or another system become fields of an entity, with transforms |
| Import job | مهمة استيراد | One file or one batch from a connection, validated, dry-run, then applied |
| Migration project | مشروع ترحيل | An ordered set of import jobs that moves a company from an earlier system, with reconciliation and sign-off |
| Job | مهمة مجدولة | A named piece of background work from the job catalogue, scheduled by a company, with a run log |

```mermaid
flowchart LR
  subgraph In
    F[File upload] --> IJ[Import job<br/>map, validate, dry run]
    W[Inbound webhook] --> IM[Inbound message<br/>signature, stored raw]
    P[Connector pull<br/>scheduled job] --> IM
    API[API call<br/>key, rate limit] --> CMD
    AG[AI agent<br/>MCP tools] --> CMD
  end
  IJ --> CMD[Commands<br/>validated, permitted,<br/>idempotent, audited]
  IM --> CMD
  CMD --> DB[(Module tables)]
  CMD --> OB[Outbox]
  subgraph Out
    OB --> SUB[Subscriptions] --> WH[Signed webhooks<br/>retries, dead letters]
    OB --> NT[Notifications, analytics,<br/>other modules]
    EX[Exports] --> FILE[Files]
  end
  WH & IM & IJ --> MON[Integration monitor]
```

## 4. Business processes

### 4.1 The API

1. Every command and query in the registry is reachable at `/v1/<module>/<object>/<action>`, with the same Zod schema, permission check, idempotency key and audit as from the screens. There is no endpoint that is not a registered command or query.
2. An **OpenAPI document** and the **typed SDK** are generated from the registry on every build, including the company's custom fields under `custom` (screen-engine events).
3. **Versions:** the path carries the major version. A breaking change to a command creates a new version; the old one stays at least 12 months and answers with a deprecation header.
4. **Lists** page by cursor, filter with the screen engine's filter grammar and return only fields the caller may see.
5. **Errors** have a stable code and a message in both languages.

### 4.2 API clients and keys

1. A company administrator creates an **API client** (a system identity), gives it roles and a row scope, and issues a key. The key is shown once and stored as a hash (security spec rule 8). It has an expiry, an IP allow-list, and a rate limit and daily quota.
2. Every call is written to the access log with the client, the command, the result and the duration.
3. Calls above the rate limit get a "slow down" answer with the wait time. A client that keeps failing authentication is locked and the administrator is told.
4. Keys can be rotated with an overlap period and revoked at once.

### 4.3 Events out and webhooks

1. Every command writes its events to the **outbox** in its own transaction. A publisher in the worker delivers them in order per record to the internal listeners (notifications, analytics, other modules) and to **subscriptions**.
2. A company administrator subscribes a webhook address to chosen events. Each delivery carries the event, the record key, the company, an event id, a time and a signature (HMAC with the subscription's secret).
3. Delivery is **at least once**: receivers use the event id to ignore repeats. Failures are retried with back-off (1, 5, 30 minutes, 2, 6 and 24 hours). After the last try the event goes to **dead letters**, the subscription is marked failing, and the administrator is told.
4. Events can be **replayed** for a subscription from a chosen time, for example after the receiving system was down.
5. Webhook payloads carry only the fields the subscription's API client may see.

### 4.4 Messages in

1. Each connection that receives messages has its own endpoint. The signature or token of the sending system is checked; a message that fails is refused and logged.
2. Accepted messages are **stored raw first**, then processed by the connector into commands. Processing is idempotent on the sender's message id.
3. A message that fails processing stays in the monitor with its error and can be re-processed after the mapping or the data is fixed.

### 4.5 Connectors

1. A connector is code in the catalogue: its key, bilingual name, the entities it reads and writes, its settings, the secret it needs, its default mappings, and its jobs (pull, push).
2. A company creates a **connection** to a connector: fills the settings, stores the secret in the secrets store (the connection keeps only a reference), adjusts the mapping and sets the schedule.
3. A **test** action checks the connection without changing data.
4. Every run is logged: rows read, created, updated, rejected, with the errors. A connection that stops delivering for longer than its expected interval is marked **stale**, the monitor shows it and an alert fires.
5. Codes and formats of banks and government bodies (bank file layouts, government codes) are dated configuration with a source, never constants in the connector.

**Catalogue (planned, built by the module that needs each):** bank statement files of Saudi banks (finance), payroll bank files and wage-protection files (HR), social insurance and labour platforms (HR), e-invoicing (finance, deferred by ADR-0002), email and calendar (collaboration, notifications), WhatsApp and SMS providers (notifications), e-signature (agreements), telephony (contact centre), and imports from the accounting system in use today (finance, for the parallel run).

### 4.6 Importing data

1. A user with `import` on an entity opens its **Upload** page and downloads the **template**: an Excel file generated from the screen definition, with bilingual column headers, required columns marked, one sheet per value list with its codes, the company's custom fields, and an example row.
2. The user uploads the filled file, or a file from another system and chooses or adjusts a **mapping**: source column → field, with a transform (trim, date format, look up by code, look up by external id, map value, split, unit and currency check).
3. **Validate:** every row is checked against the entity's Zod schema, the screen engine's rules and the references. Nothing is written.
4. **Dry run:** every row is run as its command inside a transaction that is rolled back. This proves rules, numbering and approvals will behave; the result shows rows to create, update and reject.
5. The user downloads the **error report**: the original rows with the field and a message in both languages, to fix and upload again.
6. **Import:** rows are applied as commands, one savepoint per row, so a rejected row is never partly written. Upserts use the import key `(company_id, source, external_id)`. Records whose type needs approval enter their workflow like any other.
7. The job records its counts and the change history shows "created by import" with the job.

### 4.7 Migration projects

1. A migration project lists the import jobs to move a company from an earlier system, in dependency order (for example: organisation, parties, products, open documents, balances).
2. Each step has a **reconciliation**: counts and totals in the source against the platform after import (for example the number of active customers, and open receivables by currency). The step is not done until they match or the difference is explained.
3. Counters of number series are moved forward after the import of their documents (numbering spec §4.4).
4. The project closes with a sign-off by the process owner of each area. The earlier system can then be switched to read-only.

### 4.8 Exports

- **List and record exports** run through the reporting service (permission-checked, field rights applied, logged).
- **Full company data export:** a company administrator, with a second administrator's approval, can request one archive of all the company's data: every table as CSV with a data dictionary in both languages, and the attachments. It is used for portability and to answer personal-data requests. It is produced in the background, encrypted, available for 7 days and logged.

### 4.9 Jobs

1. Background work is a **job** from the catalogue in code (examples: outbox publisher, notification digest, numbering gap check, daily audit seal, KPI refresh, connector pulls, import runs, retention).
2. Platform jobs run on their own schedule. Company jobs (connector pulls, report subscriptions) are scheduled by the company within limits the job sets.
3. Each run writes the **run log**: start, end, result, counts, errors. A failed run is retried as the job defines and then shown in the monitor and notified.
4. A job runs as a named system identity of the company, with only the rights it needs. Its writes are commands and are audited with channel `job`.

### 4.10 AI agents

1. Agents reach the platform through an **MCP server** whose tools are generated from the command and query registry, so an agent can do only what a command allows.
2. An agent always acts **on behalf of a named person** (security spec): it has that person's rights or fewer, never more. The audit shows both the agent and the person.
3. An agent may prepare and submit, but it **never approves** a workflow task (workflow engine rule) and never confirms a payment.
4. Agents' tool calls are rate-limited and logged like API calls.

## 5. Data model (`integration` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **api_client** | company, key, name_en/ar, identity (system user), contact, status | Rights through its roles (identity) |
| **api_key** | api_client, key_hash, prefix, expires_at, ip_allow_list, rate_per_minute, daily_quota, rotated_from, revoked_at | Key shown once |
| **outbox** | company, event, entity, record_id, payload, occurred_at, published_at, tries | Written in the command's transaction; partitioned by month |
| **subscription** | company, api_client, events, url, secret_ref, status (active, failing, paused), last_success_at | |
| **delivery** | subscription, outbox_event, try_no, status (sent, failed, dead), response_code, response_ms, next_try_at | Partitioned by month |
| **connector** | key, module, name_en/ar, settings_schema, secret_kind, entities, default_mappings, jobs | Declared in code; global |
| **connection** | company, connector, name, settings, secret_ref, status (draft, active, paused, failing, stale), expected_interval, last_success_at | |
| **inbound_message** | company, connection, message_id, received_at, signature_ok, raw (stored), status (received, processed, failed), error, processed_at | Unique (connection, message_id) |
| **mapping** | company, connection or upload, entity, lines (json: source, field, transform, argument), version | |
| **import_job** | company, entity, connection or upload, file_ref, mapping, status (uploaded, validated, dry_run_done, importing, completed, failed, cancelled), rows_read, created, updated, rejected, started_at, finished_at, migration_step | |
| **import_error** | import_job, phase (validate, dry_run, import), row_no, raw_row, field, code, message_en/ar | A report, not business data: not audited |
| **migration_project** | company, name, source_system, status, signed_off_by/at | |
| **migration_step** | project, order, entity, import_job, reconciliation (json: measure, source_value, platform_value, difference, explanation), status, signed_off_by | |
| **data_export** | company, requested_by, approved_by, status, file_ref, expires_at | |
| **job_schedule** | company, job_key, schedule, parameters, active | Platform jobs have company = null |
| **job_run** | company, job_key, started_at, finished_at, result (ok, failed, partial), counts, error, retried_from | Partitioned by month |

## 6. Rules

1. **Import is an action.** This service adds the `import` action to every entity in the permission catalogue (security spec §3.1), and an *Integration administrator* role template.
2. **One door.** Every write from outside, including imports, connectors and agents, is a registered command. Nothing writes to module tables directly. A guard test lists every API route and checks it maps to a registered command or query.
3. **Same rules for everyone.** Validations, rules, numbering, approvals and audit apply the same way to a screen, an import, an API call, a connector and an agent.
4. **Idempotent.** API writes accept an idempotency key; imports and connectors upsert on `(company_id, source, external_id)`; inbound messages are unique per connection and message id.
5. **Secrets.** Keys are stored as hashes; connection and webhook secrets are in the secrets store, with only a reference in the database. Secrets never appear in logs, errors or exports. Each new secret variable is added to `.env.example`.
6. **Exact data.** Imported money and quantities are parsed as exact decimals with their currency; a value with more decimals than its currency allows is rejected, not rounded. Dates without a time zone are read as Riyadh time.
7. **Rights in every payload.** API responses, webhook payloads and exports contain only fields the caller or subscriber may see.
8. **Portable.** Jobs, the outbox and storage are reached through adapters. Today they run on the local database stack on the owner's laptop (the Supabase CLI on Docker, with the worker as a local process; ADR-0001, ADR-0006); no job, queue or file depends on a cloud service. The platform later moves to Algonova's own host (self-hosted Supabase or plain Postgres with an object store) by changing adapter configuration, without changing modules.
9. **Retention.** Outbox, deliveries, inbound messages and job runs are kept 1 year; import jobs and errors 2 years; migration projects for good. These are dated configuration.

## 7. Events

- Publishes: `integration.import.completed`, `.failed`; `integration.connection.stale`, `.failing`, `.recovered`; `integration.subscription.failing`; `integration.export.ready`; `integration.job.failed`.
- Listens to: every outbox event (for subscriptions); `metadata.field.*` and `metadata.entity.*` (to refresh templates, the OpenAPI document and the SDK).

## 8. Screens and authority

**Screens**
- **Upload** page on every entity that allows import (screen-engine page type): template download, mapping, validate, dry run, error report, import.
- **Import jobs** list and object page.
- **Migration projects** with steps, reconciliation and sign-off.
- **Connections** (catalogue, connection page with test, mapping, schedule, run log).
- **API clients and keys**, **webhook subscriptions** with delivery log and replay.
- **Integration monitor:** failed deliveries, dead letters, failed inbound messages, stale connections, failed jobs; with retry and re-process.
- **Jobs** (job page type): schedules and run log.
- **Data export** requests.
- **API documentation** (generated, per company, including custom fields).

**Who may do what**

| Role | May |
| --- | --- |
| User with `import` on an entity | Download its template; run imports into it (within their own rights) |
| Process owner | Mappings and imports for their area; migration steps and their sign-off |
| Integration administrator | Connections, API clients and keys, subscriptions, the monitor, job schedules |
| Company administrator | Everything above; approve a full data export (a second administrator approves) |
| Auditor | Read the monitor, import jobs, run logs and the API access log |

## 9. Migration and parity

- This service carries the migrations of every later phase. The first is phase 04: moving Algonova's current operations data (clients, agreements, jobs and their documents), with a reconciliation per step.
- The legacy API list (435 exposed procedures) is a requirement check, not a design: for each, the owning module confirms that a command or query covers the need.
- Branch-to-branch synchronisation of earlier systems is not rebuilt: all branches work in the one shared environment.

## 10. Acceptance checks

**Phase 02**
1. A command called from the API and from a screen produces the same validation, permission check, audit and events.
2. An event is in the outbox if and only if its command committed (a failed command leaves no event).
3. RLS: company B cannot read company A's outbox rows.

**Phase 03**
4. The upload template for an entity includes its custom fields, bilingual headers and value-list sheets.
5. A file with good and bad rows: validation and the dry run write nothing; the error report lists each bad row with a message in both languages; the import creates the good rows only, each with a "created by import" history entry; running the same file again updates instead of duplicating.
6. An import of a type that needs approval puts each record into its workflow.
7. An API key works only within its roles, scope, IP list, rate limit and expiry; every call is in the access log.
8. A webhook is signed, retried after a failure, moves to dead letters after the last try, and can be replayed.
9. An inbound message with a bad signature is refused; a repeated message id is processed once.
10. A job failure appears in the monitor and notifies the integration administrator.
11. An AI agent through MCP can create a draft within the person's rights and cannot approve a workflow task.
12. No secret appears in any table, log or export (scan test).
13. RLS: company B cannot read company A's API clients, subscriptions, connections, inbound messages, import jobs, migration projects, exports or job runs.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **API style:** REST generated from the command and query registry, with OpenAPI, the typed SDK and MCP for agents; no second API style. It keeps one source of truth and one set of rules.
2. **Webhook delivery:** at least once, signed, with the event id for receivers to ignore repeats, retries over 24 hours, then dead letters and replay.
3. **Import before connectors:** phase 03 delivers imports, upload templates, jobs, API keys and webhooks; connectors are built in the phase of the module that needs them, starting with what the phase 04 migration and the finance parallel run require.
