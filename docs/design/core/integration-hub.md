# Integration hub — مركز التكامل

| | |
| --- | --- |
| **Layer** | Core service (`core/integration`, `integration` schema); connectors are code in the catalogue; `apps/worker` runs them |
| **Catalogue** | #15 Integration hub |
| **Phase** | 02 (Engine, the gap). The framework and the file-drop connector with the finance parallel run (05); every other connector in the phase of the module that needs it |
| **Status** | Reviewed; owner decisions taken (ADR-0014) |
| **Adds to** | `integration-and-data-exchange.md` §4.4, §4.5, §4.9 and §5. Read it first |
| **Owner decisions** | Accepted in full, each as recommended (§11, ADR-0014) |

## 1. Purpose and scope

The integration specification defines a connector as code with a connection per company, a mapping, a schedule, a test action, a run log and a stale alert, and lists the connectors that will be needed. This specification makes the framework buildable and safe: the **connector contract** in code, the **modes** (simulator, sandbox, live) with the owner's approval before a live connection to a paid or outside provider, **credentials** and their expiry, **two-way sync** (links, direction, conflicts, loop prevention), **pull state**, **outbound calls** with retry and a circuit breaker, **inbound endpoints** and their verification kinds, **health** beyond "stale", the **declaration of what personal data leaves**, and the **catalogue** with each connector's owner and status.

**What it leaves to the integration specification:** the one-door rule, the outbox, signed webhooks the platform sends (see `api-and-webhooks.md`), the job service in principle, retention, the monitor's existence, secrets in principle. **What it shares with data import:** the mapping and transform engine and the command path. A pull connector and an uploaded file produce the same staged rows (`data-import.md`).

**In scope**
- The connector contract, the catalogue and the connection life cycle.
- Modes, provider approval, credentials, tokens and certificates.
- Direction, identity links, conflicts and loop prevention.
- Pull cursors and schedules; inbound endpoints; outbound calls and the circuit breaker.
- Errors and what each kind does; health and the monitor.
- Data categories sent to outside parties.
- The first connector (file-drop) and the order of the rest.

**Out of scope**
- What each connector means for its module (bank statement formats, payroll files, government processes, telephony workflows): the owning module's specification. This service gives the frame.
- E-invoicing: deferred (ADR-0002).
- Channel providers for email, SMS and WhatsApp: the notifications service owns their behaviour; they are connectors of kind *channel* here.
- Data quality rules and merging records: master data governance (catalogue #165).

**Depends on:** the kernel (commands), the outbox, the job service, the secrets store, the screen engine (entities and fields for mappings), identity (a named system identity per connection), notifications (alerts), the audit service, `data-import.md` (mapping and staging), `api-and-webhooks.md` (address safety).

**Used by:** every module that talks to an outside system, and the migration of each company.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/integration-hub.md`, harvest-matrix rows IH-01 to IH-20). The catalogue names two outside systems to connect first; they appear only in that note.

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Connector | موصل | Code in the catalogue that knows one outside system or kind of system |
| Mode | وضع التشغيل | `simulator` (no outside call), `sandbox` (the provider's test service), `live` |
| Connection | اتصال | A company's use of a connector: settings, credentials, mappings, schedule, mode, status |
| Credential | بيانات اعتماد | A secret with its kind, owner, expiry and rotation; only a reference is stored |
| External link | رابط خارجي | The pairing of a platform record with its reference in the outside system, with the last synced hash |
| System of record | المصدر المعتمد | For a group of fields, which side wins when both change |
| Cursor | مؤشر المتابعة | The stored position of a pull (a time, a sequence or a page token) per connection and entity |
| Outbound call | نداء صادر | One request the platform sends to an outside system |
| Circuit breaker | قاطع الدارة | A rule that stops calls to a failing system for a while |
| Provider approval | موافقة المزود | The owner's recorded approval to use a provider that costs money or needs an outside contract |

```mermaid
flowchart LR
  subgraph Outside
    X[Outside system]
  end
  X -- pull on schedule --> PL[Pull run<br/>cursor]
  X -- webhook, file --> IN[Inbound endpoint<br/>verify, store raw]
  PL & IN --> ST[Staged records]
  ST --> MP[Mapping + transforms<br/>shared with data import]
  MP --> CMD[Commands<br/>as the connection's identity]
  CMD --> DB[(Module tables)]
  CMD --> OB[Outbox] --> PU[Push queue<br/>per connection]
  PU --> OC[Outbound call<br/>retry, breaker, allow-list] --> X
  CMD --> LK[External links]
  PL & PU & IN --> HL[Health + monitor]
```

## 4. Business processes

### 4.1 The connector contract

A connector is a module in the catalogue with these parts (a typed interface; the build refuses a connector that lacks one):

| Part | What it provides |
| --- | --- |
| `describe` | Key, bilingual name, owning module, entities it reads and writes, settings schema, credential kind, data categories it sends (§4.9), allowed domains, default mappings with a version, rate limits of the provider, status |
| `test` | A check that changes nothing: can it authenticate and reach the system |
| `pull` | Given a cursor, returns the next batch of records and the new cursor |
| `receive` | Given a verified inbound message, returns records and an answer for the sender |
| `push` | Given a batch of platform changes, sends them and returns an outside reference per record |
| `simulate` | A built-in stand-in for the outside system with believable data and failures, used in `simulator` mode |
| `errors` | Maps the outside system's failures to the platform's error kinds (§4.7) |

A connector does **not** write to the database: it returns records, and the platform maps them to commands (one door).

### 4.2 Modes and provider approval

1. Every connector has a **simulator**, and every new connection starts in `simulator` mode. Demos, tests and local development use it; no outside call is made.
2. `sandbox` uses the provider's test service where one exists, with test credentials. `live` uses real credentials and real data.
3. A connector whose provider **costs money, or needs an outside contract or an approval from the provider**, carries `needs_approval`. A connection cannot be set to `live` until the owner's **provider approval** is recorded against that connector, with the date, the decision reference and the budget line. This applies the platform's rule that no paid service is used without the owner's approval; the approval is data, not a code comment.
4. Switching a connection to `live` is a **human-only** command (`api-and-webhooks.md` §4.2), needs the integration administrator and, for connectors that move money or send documents to authorities, a second administrator.
5. A connection in `simulator` or `sandbox` mode is labelled on every screen it feeds, and records created through it carry `source` values that end in `-sim` or `-sandbox`, so test data can be told apart and is never counted in company KPIs by default.

### 4.3 Credentials

1. A credential has a **kind**: key, token pair (with refresh), username and password, client certificate, signing key, or file-transfer key. Its value goes to the secrets store when typed; the connection keeps only a **reference**. The field is **write-only** in the screen: nobody, including administrators, can read a stored secret back.
2. A credential has an **expiry date** where the kind has one (a certificate, a token, a provider contract). **30, 14 and 3 days before** it ends, the integration administrator is notified and the connection shows *expiring*. A refresh token is renewed by a job before it ends; if that fails the connection is *needs sign-in* and the administrator is told.
3. A **rotation** has two slots like webhook secrets: the new value is tested, then promoted, then the old is deleted.
4. For an authorisation that needs a person to approve at the provider (a sign-in page of the outside system), the connection page starts the flow, and the person who approves is recorded. The platform stores only the resulting tokens.
5. Secrets are never in the repository, logs, errors, run logs or exports. Each secret variable the platform itself needs (for example the secrets-store master key) is named in `.env.example` with no value.

### 4.4 Mapping, identity and direction

1. Mappings and transforms are the engine of `data-import.md` §4.5. A connector ships **default mappings** with a version. A connection copies them and may adjust them within the entity's rules.
2. **Direction** is set per entity on the connection: `in` (outside to platform), `out`, or `both`. A field **leaves the platform only if a mapping line allows it** (§4.9).
3. **Identity.** Every record that is paired with an outside record has an **external link**: the connection, the entity, the platform record, the outside reference, the outside version or time if the system has one, and the **hash of the mapped fields at the last sync**. The link, not a name or a code, decides whether a record is new, changed or the same.
4. **Matching on first load.** Before any link exists, the connection runs a **match step**: records are paired by the key the entity declares (VAT number, code, email) and shown for the person to confirm; unmatched records on either side are listed. Nothing is created on the other side until the person accepts the pairing.
5. **Conflicts** (both sides changed since the last sync): each field group has a **system of record** chosen on the connection: *platform wins*, *outside wins*, *newest wins*, or *ask*. *Ask* puts the pair in a **conflict queue** for a person with both values shown. Money, tax and posting fields are never *newest wins*.
6. **Loop prevention.** A change made by a connection is written with the channel `connector` and the connection id; the push step ignores changes that carry its own connection id, so a record is not sent back to where it came from.
7. **Deletes.** A record removed in the outside system is **deactivated** here (never deleted, platform rule 3), and only if the connection says so; otherwise it is listed.

### 4.5 Pull, inbound and schedule

1. **Pull.** A scheduled job asks the connector for records after the stored **cursor**, stages them, maps and applies them as commands, then stores the new cursor **only after the batch is applied**. A failed batch repeats from the same cursor; because commands are idempotent on the outside reference, repeats are safe. A **full re-sync** and a **backfill window** (from a date) are actions on the connection.
2. **Schedule.** A connection has an interval (not shorter than the connector's minimum), a calendar in Riyadh time (for example only on working days), and **jitter**. Only **one run per connection** at a time; a run that finds another running is skipped and logged.
3. **Inbound endpoints.** Each connection that receives messages has its own address. The **verification kind** is set by the connector: a signature, a shared token, a client certificate, or a signed file. A message that fails is refused and logged; an accepted message is **stored raw first**, then processed, idempotent on the sender's message id (integration §4.4). The answer to the sender is fast; processing follows.
4. **File-drop.** A connection may take files by upload, or from a watched folder through the storage adapter. A **format mapping** (dated configuration with a source, per bank or authority) turns a file into rows; the rest follows the pull path. This is the first real connector (§4.12).
5. Every run writes a run log row (job service): read, created, updated, skipped, rejected, conflicts, duration, error.

### 4.6 Outbound calls

1. A platform change that must reach an outside system is picked from the **outbox** and queued per connection and entity. The push step maps it, and sends it as an **outbound call**.
2. Every call goes through one **egress gate**: the connector's declared domains only, `https` only (except the local machine in development), no private or loopback ranges, the address pinned after the name is resolved, no redirects, timeouts, response-size limits (the same rules as webhooks, `api-and-webhooks.md` §4.12).
3. Each call carries an **idempotency reference** (the platform's change id) so that a retry cannot send a second order or a second payment, where the outside system allows it; where it does not, the connector declares that the call is **not repeatable** and a failure is held for a person instead of retried.
4. **Retry with back-off** for retryable errors (§4.7). A **circuit breaker** per connection opens after repeated failures, pauses calls for a growing period, then lets one probe call through. While open, the connection is *failing* and changes wait in the queue in order.
5. A call's request and response are logged with the **secrets and personal values redacted** and kept for 14 days (dated configuration); the run log keeps the counts.

### 4.7 Errors and what each does

| Kind | Meaning | Behaviour |
| --- | --- | --- |
| `transient` | Timeout, outside system down, 5xx | Retry with back-off; breaker counts it |
| `rate_limited` | Provider says slow down | Wait the stated time; lower the connection's rate |
| `auth_expired` | Credentials rejected or token ended | Try refresh once; then *needs sign-in*, alert, stop calls |
| `permanent` | The outside system refuses this record | No retry; the record goes to the monitor with the outside message |
| `mapping` | A value cannot be mapped (unknown code, missing reference) | The record waits in the monitor; fixing the mapping re-processes it |
| `conflict` | Both sides changed (§4.4) | Conflict queue |
| `not_repeatable_unknown` | A non-repeatable call timed out | Held; a person checks the outside system and marks it sent or failed |

### 4.8 Health, the monitor and staleness

1. Each connection shows: mode, status (draft, active, paused, failing, stale, needs sign-in, expiring), last success, **lag** (age of the oldest unprocessed change or message), **queue depth**, error rate over the last day, and the next scheduled run.
2. A connection that stops delivering for longer than its **expected interval** is *stale*; the monitor shows it and `integration.connection.stale` fires (reporting specification: affected cards are marked stale).
3. The **monitor** (integration specification §8) gains: conflicts waiting, held non-repeatable calls, credentials expiring, connections in simulator or sandbox mode that feed a live company, and a per-connection history of status changes.
4. Alerts go to the integration administrator and to the owning module's process owner for their connector.

### 4.9 Personal and company data sent outside

1. A connector **declares the data categories** it can send (for example *employee identity*, *salary*, *bank details*, *customer contact*, *invoice*), and each category is listed on the connection page in both languages.
2. A field is sent only if a **mapping line** includes it; there is no "send everything" option.
3. The connection page records the **purpose and the legal basis** the administrator gives for each category, and the list is part of the company's data-processing record. A change to the sent categories needs the process owner's approval through a change set.
4. A connector for a government body or a bank is also governed by that module's specification (who may send, what approval); the hub applies those rules as extra conditions on `live`.

### 4.10 The catalogue and updates

1. The catalogue lists each connector with: owning module, entities, direction capability, `needs_approval`, **status** (*planned, simulator only, beta, live*), the versions of its default mappings, and a link to its specification section.
2. A new **release** of a connector may carry new default mappings. A company that has changed its mapping sees a **difference** against the new default and chooses to adopt, merge or keep; nothing changes by itself.
3. A connector is withdrawn through deprecation: its connections keep working for the period the connector states and then show *needs migration*.

### 4.11 Channel connectors

Email, SMS and WhatsApp providers are connectors of kind **channel**: they have a connection, credentials, a simulator, a health row and a circuit breaker like any other. What a message says, who receives it, and the rules of delivery stay in the notifications specification, which calls the channel connector through the hub's outbound call path. The local mail catcher of the development stack is the email connector's simulator.

### 4.12 The first connector and the order of the rest

1. **File-drop for bank statements** is the first real connector, because the finance parallel run needs it (cash and banks, section 3.3): upload or watched folder, format mapping as dated configuration per bank, the duplicate line key, and the run log.
2. **A generic external-ledger pull** (read only, used during a parallel run to compare figures) follows, built on `data-import.md` source profiles.
3. In the phase of each module, in the order of the roadmap: payroll and wage-protection files, social-insurance and labour platforms (People, with the Saudi pack), e-signature (agreements), telephony (contact centre), and CRM and accounting systems that clients already run (when a client solution needs one).
4. **Deferred:** e-invoicing (ADR-0002), and any connector whose provider the owner has not approved.

## 5. Data model (`integration` schema)

Objects already in the integration specification are **extended** (*ext*); the rest are **new**.

| Object | Key fields | Notes |
| --- | --- | --- |
| **connector** *(ext)* | adds: kind (data, file, channel), needs_approval, status (planned, simulator, beta, live), data_categories, allowed_domains, min_interval, mapping_version, deprecated_at | Declared in code; global |
| **provider_approval** | connector, approved_by (owner), approved_at, decision_ref, budget_line, expires_at, note | One current row per connector; human-only to create |
| **connection** *(ext)* | adds: mode (simulator, sandbox, live), expected_interval, calendar, jitter, breaker_state, breaker_until, last_failure_at, direction per entity (json), system_of_record (json), purpose_by_category (json) | Statuses extend: needs_sign_in, expiring |
| **credential** | company, connection, kind, secret_ref, expires_at, rotated_at, slot (1, 2), authorised_by | Write-only; reference only |
| **connection_state** | connection, entity, cursor (json), last_batch_at, full_sync_at | Cursor advances after apply |
| **external_link** | company, connection, entity, record_id, external_ref, external_version, synced_hash, last_synced_at | Unique `(connection, entity, external_ref)` |
| **sync_conflict** | company, connection, entity, record_id, platform_values, outside_values, status (open, resolved), resolved_by, resolution | |
| **outbound_call** | company, connection, entity, change_id, status (queued, sent, retry, failed, held), attempts, next_try_at, last_error_kind, request_redacted, response_redacted | Redacted bodies kept 14 days; partitioned by month |
| **inbound_message** *(ext)* | adds: verification_kind | |
| **run** | company, connection, kind (pull, push, receive, full_sync), counts (json), duration_ms, error, started_at | Uses the job run log; one row per run |
| **mapping** *(ext)* | adds: connection, connector_version, direction | Shared with data import |

Standard columns are implied. Company tables are row-level secured on `company_id`; the connector catalogue is global and read-only to companies.

## 6. Rules

1. **One door.** A connector returns records; the platform maps and applies them as commands, as the connection's named system identity, with the channel `connector` and the connection id in the audit. A connector never writes to a table.
2. **Simulator first.** Every connector has a simulator; every connection starts in simulator mode; a test suite runs against the simulator and never against a real provider.
3. **Paid or contracted means approved.** `live` for a connector with `needs_approval` requires a recorded provider approval. No code path enables it otherwise.
4. **No secret readable.** Credentials are write-only, stored through the secrets store, absent from logs, errors, run logs, exports and the repository.
5. **Idempotent both ways.** Pulls and inbound messages are idempotent on the outside reference or message id; pushes carry the change id; a call that cannot be repeated is held, not retried.
6. **Nothing leaves unmapped.** A field is sent only if a mapping line allows it, and the categories are declared.
7. **No echo.** A change made by a connection is not sent back to it.
8. **Safe addresses.** Outbound calls pass the egress gate (domains declared by the connector, `https`, no private ranges, no redirects, limits).
9. **Exact values.** Money and quantities cross as exact decimals with currency; dates and times are Riyadh business dates and instants with offset; a value the outside system rounds is mapped with its rounding stated.
10. **Dated configuration.** Provider formats, codes and limits are configuration with a source and a start date, never constants in the connector (integration §4.5 rule 5).
11. **Test data is marked.** Records from simulator or sandbox mode carry a marked `source` and stay out of company KPIs by default.
12. **Portable.** The queue, storage, secrets and clock are reached through adapters; nothing assumes a cloud service (ADR-0001). The worker runs the connectors as a local process today.
13. **Retention.** Outbound call bodies 14 days; inbound messages, runs and conflicts per integration rule 9; external links for as long as the record.
14. **Both languages.** Connector names, settings labels, error messages and the monitor in Arabic and English, tested in both directions.

## 7. Events

- Publishes: `integration.connection.created`, `.went_live`, `.stale`, `.failing`, `.recovered`, `.needs_sign_in`; `integration.credential.expiring`, `.rotated`; `integration.sync.conflict_opened`, `.resolved`; `integration.circuit.opened`, `.closed`; `integration.call.held`; `integration.provider.approved`.
- Listens to: outbox events of entities that a connection pushes; `metadata.*` (mappings refresh); `integration.import.completed` (a connector pull that used staged rows).

## 8. Screens and authority

**Screens**
- **Catalogue**: connectors with status, owner, categories, approval state.
- **Connection page**: mode with its label, settings, credentials (write-only), mappings with difference on update, direction and system of record, schedule and calendar, categories and purposes, test, run now, run log, links, conflict queue, history of status.
- **Match step** for the first load.
- **Conflict queue** and **held calls**.
- **Integration monitor** (extended as §4.8).
- **Provider approvals** (owner only).

| Role | May |
| --- | --- |
| Integration administrator | Create connections in simulator and sandbox; credentials; mappings; schedules; run, pause, resolve conflicts and held calls |
| Process owner | Approve mappings and sent categories for their connector; resolve conflicts of their area |
| Company administrator | Everything above; set a connection live (a second administrator for money or authority connectors) |
| Owner (executive) | Record, change and withdraw provider approvals |
| Auditor | Read connections, runs, links, conflicts, outbound calls (redacted) and approvals |

## 9. Migration

- This service carries no data of its own to migrate. The **external links** for records loaded from the Tracker and the earlier systems are created by their imports (`data-import.md` §9) when a connection will later keep them in sync.
- The simulated outside-system view used in the earlier executive dashboards is replaced by the monitor and the simulator of each connector.

## 10. Acceptance checks

1. A connector without a simulator, a test, an error map or declared categories fails the build's contract check; a connector that writes to a table directly fails the guard test.
2. A new connection runs in simulator mode and makes no outside call (a network guard in the test fails any attempt); its records carry a `-sim` source and are excluded from company KPIs.
3. A connection to a `needs_approval` connector cannot be set live without a provider approval; with one, only a human-only command does it, and a second administrator is required for money or authority connectors.
4. A credential cannot be read back by any role; no secret appears in a table other than its reference, log, error, run log or export (scan test); the expiry alerts fire at 30, 14 and 3 days.
5. A pull stores its cursor only after the batch is applied; a failure repeats the batch and creates nothing twice; a full re-sync and a backfill window work.
6. Two runs of one connection never overlap; the second is skipped and logged.
7. An inbound message with a bad signature is refused; a repeated message id is processed once; a message that fails mapping waits in the monitor and is processed after the mapping is fixed.
8. The first load shows a match step; no record is created on either side until the pairing is accepted; the same record is not matched twice.
9. With *outside wins* on one field group and *ask* on another, a change on both sides applies the first and queues the second with both values; money and tax fields cannot be set to *newest wins*.
10. A change written by a connection is not pushed back to it.
11. An outbound call to a domain the connector did not declare, an `http` address, a private range or a redirect is refused; a not-repeatable call that times out is held and not retried.
12. After repeated failures the circuit opens, changes queue in order, and one probe call closes it when the system returns.
13. A field not included in any mapping line never appears in an outbound request.
14. A connection that stops delivering becomes *stale*, raises the alert, and marks affected cards as stale.
15. A bank statement file uploaded twice creates its lines once; the format mapping carries a source and a start date.
16. RLS: company B cannot read company A's connections, credentials (references), cursors, links, conflicts, outbound calls, inbound messages or runs.

## 11. Decisions taken (owner, accepted in full, ADR-0014)

1. **Accepted.** **Simulator first, and live needs a recorded approval.** *Recommended:* every connector ships a simulator, every connection starts in simulator mode, and a connector that costs money or needs an outside contract cannot be set live until the owner's approval is recorded. The alternative is to let administrators enable any connector, which is faster for clients and lets a company start a paid service without the owner knowing.
2. **Accepted.** **Two-way sync is opt-in per entity, with a match step and a named system of record per field group.** *Recommended:* default direction is in only; two-way needs the match step and a choice for each field group, and money and tax fields are never *newest wins*. The alternative is a simple last-write-wins sync, which is easy to build and quietly overwrites posted-document data.
3. **Accepted.** **Hold calls that cannot be repeated.** *Recommended:* a payment or order call that times out is held for a person to check, never retried automatically. The alternative is to retry everything with back-off, which is simpler and can pay or order twice.
4. **Accepted.** **Connectors are named in the catalogue when they are built, not in this specification.** *Recommended:* this specification and the catalogue use the kind (bank statement files, payroll files, an outside accounting system, an outside CRM) until a module builds one, and the owner's approval names the provider. The alternative is to list providers now, which fixes choices before the owner has decided any contract.
5. **Accepted.** **First build slice.** *Recommended:* (a) the contract, the catalogue, connection with modes, credentials with the secrets adapter and expiry alerts, run log, health and the monitor, with the simulator harness; (b) the file-drop connector for bank statements and the match-free one-way pull, reusing the data-import staging and mapping; (c) the outbound queue with the egress gate, retry and breaker, then two-way sync with links, the match step and conflicts, when a module needs it; (d) channel connectors with notifications; each other connector in its module's phase. **Deferred:** government platforms, e-invoicing, a connector marketplace, and a visual flow builder. The alternative is to build two-way sync first, which is the hardest part and has no consumer yet.
