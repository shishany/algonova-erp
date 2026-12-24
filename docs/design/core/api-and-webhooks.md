# API, webhooks and SDK — واجهات البرمجة وخطافات الويب

| | |
| --- | --- |
| **Layer** | Core service (`core/integration`, `integration` schema); `apps/api` is the door, `apps/worker` delivers events; `packages/sdk` is the typed client |
| **Catalogue** | #14 API, webhooks and SDK |
| **Phase** | 02 (Engine, the gap). First slice after the owner's review; the sandbox, batch calls and OAuth client credentials later (§11) |
| **Status** | Reviewed; owner decisions taken (ADR-0014) |
| **Adds to** | `integration-and-data-exchange.md` §4.1 to §4.3, §4.10, §5 and §6. Read it first |
| **Owner decisions** | Accepted in full, each as recommended (§11, ADR-0014) |

## 1. Purpose and scope

The integration specification decides that the API is generated from the command and query registry (one source of truth, no second style), that keys are hashed, that webhooks are signed and delivered at least once, and that AI agents use MCP. This specification fixes the **contract** an outside developer meets: how a call is authenticated and limited, what a request and a response look like, how a write stays safe to repeat, how errors read, how versions change, which commands an outside system may never run, how webhooks are signed, protected and replayed, and what the **SDK** is and how it is released.

**What it leaves to the integration specification:** the registry as the only door, the access log, the outbox and its transaction rule, retries and dead letters in principle, MCP in principle, retention, the secrets rule. Nothing here changes them.

**In scope**
- Authentication: API keys for systems, sessions for first-party apps, delegated access for agents.
- Scopes, rate limits, quotas and key hygiene.
- The wire contract: methods, headers, envelopes, values, pagination, errors, concurrency.
- Long operations and batch calls.
- Versions, deprecation and the breaking-change check.
- Webhook subscriptions: event catalogue, payload, signature, secret rotation, address safety, delivery log, pause and replay.
- The SDK and the per-company API description.
- Sandbox access for integrators; the coverage table against the earlier API.

**Out of scope**
- Connectors that call outside systems: `integration-hub.md`.
- Imports: `data-import.md` (an import is also reachable through this API as a long operation).
- Who may do what inside a company: security and roles. This service applies it.
- Portal and mobile user interfaces: they are clients of this API like any other.

**Depends on:** the kernel (registry, idempotency claim, command log, payload hash), identity (clients, roles, field rights, row scopes), the outbox, the job service, the secrets store, the audit service (access log), the screen engine (metadata for custom fields).

**Used by:** every integration, the portal, the mobile app, client systems and AI agents.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/api-and-webhooks.md`, harvest-matrix rows AW-01 to AW-20). The earlier API list (435 exposed procedures) is a requirement list: §4.13.

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Registry | سجل الأوامر | The kernel's list of commands and queries, each with a name, schema, permission and flags |
| Exposure | درجة العرض | A command's flag: `internal`, `api`, or `api_agent` (also given to agents as a tool) |
| Human only | للأشخاص فقط | A flag on a command that keys and agents can never run |
| API client | عميل الواجهة | A system identity with roles and a key (integration spec) |
| Scope | نطاق | An allow-list of command and query names a client may call, narrower than its roles |
| Operation | عملية | A long-running piece of work started by a call and followed by its id |
| Event type | نوع حدث | A public event with a name, a versioned payload schema and a sequence per record |
| Subscription | اشتراك | A company's webhook address with its events and secrets |
| Delivery | تسليم | One attempt to send one event to one subscription |

```mermaid
flowchart LR
  C[Caller<br/>key or session] --> G[Gate<br/>auth, rate limit, scope,<br/>exposure, human-only]
  G --> R[Registry<br/>schema, permission, idempotency]
  R --> DB[(Module tables)]
  R --> OB[Outbox]
  R --> LG[Access log]
  OB --> P[Publisher] --> W[Webhook delivery<br/>signed, retried, replayable]
  R -. long call .-> OP[Operation<br/>poll or webhook]
  REG[Registry] --> OA[API description<br/>per company] --> SDK[Typed SDK]
```

## 4. Business processes

### 4.1 Who may call

1. **Systems** call with an **API key** belonging to one **API client** of one company. The key is sent as a bearer token. It has a visible prefix that identifies the kind of key (for example `algn_live_` or `algn_test_`), so secret scanners and people can recognise a leaked key; the remainder is random and stored only as a hash (security specification, rule 8). A key is shown once.
2. **First-party apps** (web, portal, mobile) call with the **person's session**, not a key. They are subject to the same gate, with the person's rights.
3. **Agents** call through MCP with a **delegated token** that names the person they act for (integration §4.10). The token has that person's rights or fewer, a short life, and is refused for human-only commands.
4. A key reaches **one company**. A client that needs several companies has one key per company. A read-only **group client** may be created for the Group context, limited to group queries (the group read models), never to commands.
5. Keys are **server-to-server only**. A browser origin is never allowed to use a key; the API sends no permissive cross-origin headers for key calls. Session calls accept an allow-list of origins.
6. Every call, accepted or refused, is written to the access log with client, key prefix, address, command or query, result, duration and request id (integration §4.2).

### 4.2 Scopes, exposure and human-only commands

1. A client's rights are its **roles** (identity) intersected with its **scope**: an allow-list of names or name patterns (for example `finance.invoice.*`, `masterdata.party.get`). An empty scope means *no calls*, not all.
2. Every registered command carries an **exposure**. The default is `internal`: nothing becomes reachable from outside until its module marks it `api`. A guard test fails the build if a command is exposed without a Zod schema, a permission, a bilingual summary and an idempotent behaviour.
3. A command may be marked **human only**. Keys and agents cannot run it, whatever their roles. The list starts with: approving or rejecting a workflow task, confirming or releasing a payment, signing off a period or a migration step, changing roles or permissions, creating, rotating or revoking keys and subscriptions, changing security settings, and accepting a reconciliation difference. A module adds to the list when it specifies a decision that must be a person's.
4. A refused call returns the same error whether the command does not exist, is internal, or is outside the scope, so the API does not reveal what exists.

### 4.3 Limits and quotas

1. Each key has a **rate** (calls per minute) and a **daily quota**; each company has a ceiling over all its keys; each address has a pre-authentication limit against guessing.
2. A call has a **cost**: a query 1, a command 2, a list with a large page 5, a request to start an export or render 20. The bucket is spent by cost.
3. A refused call returns the rate-limit answer with a `Retry-After`; successful calls carry headers that say what is left. The SDK waits and retries.
4. Repeated failed authentication from one address or against one prefix locks it for a period and alerts the integration administrator.
5. Limits are **dated configuration** with defaults per client kind (small integration, bulk loader, partner). The counters live behind an adapter: in memory with a persisted snapshot today (one local process), a shared store later.

### 4.4 The wire contract

**URLs and methods**
- Commands: `POST /v1/<module>/<object>/<action>`. Queries: `GET /v1/<module>/<object>/<id>` and `GET /v1/<module>/<object>` for lists; a query too large for a query string uses `POST /v1/<module>/<object>/query` with the same body schema.
- The company comes from the key, never from the URL or the body.

**Request headers**
- `Authorization` (bearer), `Idempotency-Key` (required on commands, 16–64 characters), `If-Match` (the version a write read, §4.6), `Accept-Language` (`en` or `ar`, chooses the language of messages and labels).

**Values**
- **Money** is `{ "amount": "1250.50", "currency": "SAR" }`: a decimal string and a currency code, never a number. **Quantities** are decimal strings with their unit. A value with more decimals than its currency allows is refused.
- **Business dates** are `YYYY-MM-DD` in Riyadh time; **instants** are ISO 8601 with offset. Ids are UUIDs.
- **Bilingual text** is `{ "en": "…", "ar": "…" }`. A value-list field returns its stable **code** and a label in both languages.
- Custom fields are under `custom`.

**Responses**
- A single record, or a list `{ items, next_cursor }`; lists page by **cursor**, filter with the screen engine's filter grammar, sort by named fields, and return only fields the caller may see. `fields=` selects fields and `expand=` includes named references up to one level and a stated cost.
- Every response carries `request_id` and, for commands, the **events** it wrote (names and ids) so the caller can follow them.

### 4.5 Idempotency

1. A command call is **claimed** by `(company, Idempotency-Key)` before it runs (the kernel's claim). If the same key arrives again with the **same payload** (compared by the kernel's canonical hash), the original **result** is returned and nothing runs twice, even when the first call is still running (the second waits or answers *in progress*).
2. The same key with a **different payload** is refused as a conflict, naming the original request id.
3. Keys are kept for at least 24 hours (dated configuration). After that a repeat is treated as new; the SDK generates a key per logical call and reuses it for its own retries.
4. Commands that are naturally idempotent by business key (an upsert by `source` and `external_id`) stay safe beyond that window.

### 4.6 Concurrency

Every record has a `version`. A call that **updates** a record sends `If-Match: <version>` (or `expected_version` in the body). If the stored version is newer the call is refused with a conflict that includes the current version; the caller re-reads and decides. Commands that create records need no version.

### 4.7 Errors

An error is a standard problem document with: an HTTP status, a stable `code` (for example `validation.failed`, `permission.denied`, `not_found`, `conflict.version`, `conflict.idempotency`, `rate_limited`, `unavailable`), `message` in both languages, the `request_id`, whether it is **retryable**, and for validation a list of field errors with the path of each field. Mapping from the kernel's errors is fixed: validation 422, permission 403, not found 404, version or idempotency conflict 409, rate limit 429, unavailable 503. A record of another company is **not found**, never forbidden.

### 4.8 Long operations and batches

1. A call that starts work that may take long (an import job, a render batch, a full export, a connector run) returns **202** and an **operation** `{ id, status, progress, result_ref }`. The caller polls `GET /v1/operations/<id>` or subscribes to `operation.completed`. Operations are company-scoped and visible to the client that started them and to administrators.
2. A **batch call** (`POST /v1/batch`) takes up to 100 commands, each with its own idempotency key. They run **one after another**, each in its own transaction, and the answer lists each result. One failing item does not undo the others. A batch is not a transaction: where several writes must be all or nothing, there is a command for it.

### 4.9 Versions and change

1. The path carries the **major version**. Additive changes (a new optional field, a new command, a new enum value announced in advance) are not breaking and stay in the version. Removing or renaming a field, making an optional field required, narrowing a value, or changing a meaning are **breaking** and create a new version of that command.
2. A superseded version answers with `Deprecation` and `Sunset` headers and works for at least **12 months** (integration §4.1). The administrator of every client still calling it is told 90, 30 and 7 days before the end.
3. The build **generates the API description** from the registry and compares it with the last published one. A breaking difference without a new version fails the build; a change log is generated from the difference and published with the release.
4. A client that is **new to a command** gets the latest version; no call is ever moved to a new version without the caller's own change.

### 4.10 Webhook subscriptions

1. A company administrator creates a **subscription**: an address, a client whose rights decide what the payload may contain, and a list of **event types**. Only events marked **public** in the event catalogue can be chosen; internal events (a workflow step, a notification sent) never leave.
2. An optional **filter** (the screen engine's filter grammar over the event's record) limits events, for example one business line or one branch.
3. The **test** action sends a signed ping and shows the receiver's answer.
4. A subscription can be **paused** and **resumed**; while paused, events are kept for the retry period and sent on resume in order.

### 4.11 The event and its payload

1. **Envelope:** `{ id, type, version, company, occurred_at, sequence, data }`. `id` is unique per event and is the receiver's key for ignoring repeats. `sequence` increases per record, so a receiver can drop an older event that arrives after a newer one (deliveries are at least once and may be out of order after a retry).
2. **Data** is the record's reference (entity, id, number) and the fields the client may see **at the time of delivery**, with the same value format as the API (§4.4). A record the client can no longer see is delivered as a reference with `redacted: true`.
3. A payload larger than 256 KB is sent as a reference only; the receiver reads the record through the API.
4. The **event catalogue** (generated like the API description) lists each public event with its schema and version. A schema change follows §4.9.

### 4.12 Signing, rotation and address safety

1. **Signature:** a header carries a timestamp and `HMAC-SHA256` over `timestamp + "." + body` with the subscription's secret. A receiver rejects a timestamp more than 5 minutes old (the SDK's verifier does this).
2. **Secrets** have **two active slots** so that rotation has an overlap: while both are active the signature carries two values. A secret is shown once, kept encrypted through the secrets store (the subscription holds a reference), and never appears in logs, errors or exports.
3. **Address safety:** `https` only (plain `http` only to the local machine in development); a name is resolved at delivery and the address pinned for the connection; private, loopback, link-local and metadata ranges are refused; redirects are not followed; there is a connect and a total timeout (10 seconds) and a response-size limit; a company may restrict addresses to an allow-list.
4. **Headers** on every delivery: the event id, a delivery id, the attempt number, the event type and the API version.
5. A **2xx** answer within the timeout is success. Anything else is retried (integration §4.3: 1, 5, 30 minutes, 2, 6, 24 hours); a `410` answer pauses the subscription at once.

### 4.13 Delivery log, replay and automatic pause

1. Every attempt writes a **delivery** row with status, response code, response time and a hash of the payload (the payload itself is rebuilt on replay, not stored beyond the retry period).
2. **Replay** re-sends one event, or every event of chosen types in a time range, creating new deliveries with the original event ids. The receiver's repeat protection treats them as repeats.
3. A subscription that has had no success for **3 days** (dated configuration) is **paused** and the integration administrator is notified. Dead letters stay for the retention period and can be replayed.

### 4.14 The SDK and the API description

1. `packages/sdk` is **generated** from the registry: one typed function per exposed command and query with its Zod-derived input and output types, error classes by code, and an iterator for lists. It adds: automatic `Idempotency-Key` per logical call and safe retries, honouring `Retry-After`, **decimal and date types that cannot become floats** (money is an object with a decimal string), cursor paging, and the **webhook verifier**.
2. The SDK has the API's **major version** in its package version; it is released with the build, with the generated change log.
3. A **company's own API description** (the standard one plus its custom fields under `custom`, with its value-list codes) is generated on request from its metadata, with a typed client for it, and regenerated when a custom field changes (screen-engine events).
4. The **in-app API reference** is the same description, in both languages, with an example for each call and the exposure, scope and permission it needs.
5. Distribution follows ADR-0001: nothing is published to an outside registry yet (§11, decision 3).

### 4.15 Sandbox access for integrators

A **training company** (a company marked as not real) can be given **test keys**; a test key (`algn_test_`) reaches only training companies and a live key never reaches one. A training company can be reset to its starting data. This depends on the organisation specification adding the *training company* flag (§11, open for the owner).

### 4.16 Coverage against the earlier API

For each of the 435 earlier exposed procedures, the owning module marks a **command or query that covers it**, or *not needed* with the reason. The table lives in the research repository's provenance note and a short status in `docs/progress/` during each phase; this service owns the check that every covered procedure is registered and exposed.

## 5. Data model (`integration` schema)

Objects already in the integration specification are **extended** (*ext*); the rest are **new**.

| Object | Key fields | Notes |
| --- | --- | --- |
| **api_client** *(ext)* | adds: kind (integration, bulk, partner, group_read), scope (json allow-list), environment (live, test) | |
| **api_key** *(ext)* | adds: prefix_kind, last_used_at, last_used_ip, previous_ips (hash set) | Hash only; throttled `last_used` writes |
| **command_exposure** | command, exposure, human_only, summary_en/ar, cost | Declared in code with the command; global |
| **rate_bucket** | key, window, tokens, updated_at | In memory with a persisted snapshot; behind an adapter |
| **operation** | company, client, kind, status, progress, result_ref, error, created_at, finished_at | Retained 30 days |
| **event_type** | key, version, public, schema (json), summary_en/ar, deprecated_at | Declared in code; global |
| **subscription** *(ext)* | adds: filter (json), api_version, paused_reason, secret_slot_1_ref, secret_slot_2_ref, last_failure_at | |
| **delivery** *(ext)* | adds: attempt, event_id, payload_hash, replay_of | Partitioned by month |
| **api_change** | version, date, kind (added, deprecated, breaking), command_or_event, description_en/ar | Generated at release |

Standard columns are implied. Company-owned tables are row-level secured on `company_id`; the global registries are read-only to companies.

## 6. Rules

1. **One door** and **same rules** (integration §6 rules 2 and 3): no route that is not a registered, exposed command or query; the screen, the API and an agent produce the same validation, permission, audit and events.
2. **Closed by default.** Nothing is `api` until its module says so; nothing human-only can be reached by a key or an agent.
3. **Idempotent and safe to repeat.** Every command call needs an idempotency key; a different payload under the same key is a conflict.
4. **Exact values.** Money and quantities are decimal strings with currency or unit; dates are Riyadh business dates.
5. **Company isolation.** A key reaches one company; another company's data is *not found*.
6. **Rights in every payload** (integration rule 7), evaluated at delivery time for webhooks.
7. **Secrets.** Keys are hashed; subscription secrets are encrypted through the secrets store; neither appears in logs, errors, exports or the repository. Each new secret variable is added to `.env.example` (for example the key-hashing pepper and the secrets-store master key), with no value.
8. **Address safety** for every outbound call the platform makes (§4.12); the same rules apply to connectors (`integration-hub.md`).
9. **Compatible by default.** A change is additive unless the build says otherwise; breaking changes need a new version and 12 months.
10. **Both languages.** Messages, summaries, event descriptions and the reference exist in Arabic and English.
11. **Portable.** Rate counters, the queue, storage and the secrets store are reached through adapters; nothing assumes a cloud service (ADR-0001).
12. **Retention.** Operations 30 days; deliveries and the access log per integration rule 9; the API description and the change log for good.

## 7. Events

- Publishes: `integration.api_key.created`, `.rotated`, `.revoked`, `.locked`; `integration.subscription.created`, `.paused`, `.resumed`, `.failing`; `integration.operation.completed`, `.failed`; `integration.api.deprecated_call` (a client used a superseded version).
- Listens to: every outbox event whose type is public (to deliver it); `metadata.field.*` and `metadata.entity.*` (the per-company description and the typed client).

## 8. Screens and authority

**Screens**
- **API clients and keys** (create, scope, issue, rotate with overlap, revoke, last used, locked).
- **Webhook subscriptions** with events, filter, secrets (two slots), test, pause, delivery log and replay.
- **Operations** list for the integration administrator.
- **API reference** (generated, per company) and the **change log**.
- Part of the **integration monitor**: failing subscriptions, locked keys, deprecated-version callers.

| Role | May |
| --- | --- |
| Integration administrator | Clients, scopes, keys, subscriptions, the delivery log and replay, operations |
| Company administrator | Everything above |
| Process owner | Choose which of their module's commands are exposed (through the module's release); read their module's usage |
| Developer (internal) | The generated reference and the SDK; the sandbox |
| Auditor | The access log, key and subscription history, deliveries |

Creating, rotating and revoking keys and subscriptions are **human-only** commands.

## 9. Migration

- **Earlier API users** (444) are listed in the coverage work (§4.16): each real consumer becomes an API client with a scope that matches what it called, issued a key in the new format; the earlier security codes are not carried over.
- **No data** is migrated by this service. Its configuration (clients, scopes, subscriptions) is created by the administrator.

## 10. Acceptance checks

1. A command called by key, by session and by an agent produces the same validation errors, permission result, audit entry and events (`channel` differs).
2. A command not marked `api`, a human-only command, and a call outside the scope all return the same *not found or not allowed* answer; a guard test fails a build that exposes a command without a schema, permission, summary or idempotent behaviour.
3. The same `Idempotency-Key` and payload returns the first result and writes one change; the same key with another payload is refused with the first request id; a call that is still running makes the repeat wait or answer *in progress*.
4. An update with a stale `If-Match` is refused with the current version; a create needs none.
5. Money is returned as an amount string and currency, never a number; an amount with too many decimals for its currency is refused; dates are Riyadh business dates.
6. A list pages by cursor, filters with the grammar, and returns only fields the caller may see; another company's record is *not found*.
7. The rate limit refuses with `Retry-After` and spends a bucket by cost; repeated bad keys lock the prefix and alert the administrator; a revoked key stops at once; a rotated key works in both slots for the overlap.
8. A key cannot be used from a browser origin; a session call accepts only allow-listed origins.
9. An export request returns 202 and an operation that completes and notifies; a batch of 3 commands with one failure applies two and reports the third.
10. Changing a field's type in a command without a new version fails the build's description comparison; a superseded version answers with the deprecation headers.
11. A webhook carries a timestamped signature that the SDK's verifier accepts and that fails after 5 minutes or with a changed body; during rotation both secrets verify; an address in a private range, an `http` address, or a redirect is refused.
12. A failed delivery is retried on the schedule, goes to dead letters after the last attempt, can be replayed with the original event ids, and a subscription with no success for 3 days is paused with a notification.
13. A payload contains only fields the subscription's client may see at delivery time; a record it can no longer see arrives as a redacted reference.
14. The company's own API description includes its custom fields and value-list codes and changes when a custom field is added.
15. No key, secret or hash appears in any table other than its own, log, error, export or file in the repository (scan test).
16. RLS: company B cannot read company A's clients, keys, subscriptions, deliveries, operations or access-log rows.

## 11. Decisions taken (owner, accepted in full, ADR-0014)

1. **Accepted.** **Closed by default, with a human-only list.** *Recommended:* a command is reachable from outside only when its module marks it, and the commands in §4.2 can never be run by a key or an agent. The alternative is to expose every command and rely on roles, which is quicker to build and lets a stolen key approve a payment.
2. **Accepted.** **Keys first; OAuth client credentials later.** *Recommended:* long-lived keys with scope, expiry, address list and rotation now; short-lived tokens from a client id and secret only if a partner needs them. The alternative is OAuth from the start, which most large partners expect but adds a token service before any client exists.
3. **Accepted.** **Distribute the SDK from this repository, not from a public registry.** *Recommended:* build the typed client as a package inside the monorepo and hand it to partners as a file or a private feed when one exists, with no public registry and no paid service until the owner approves one (ADR-0001). The alternative is to publish to a public registry now, which is easier for partners and is a publication the owner has not approved.
4. **Accepted.** **Training company for integrators.** *Recommended:* add a *training company* flag to the organisation module so that test keys can only reach such companies and they can be reset. The alternative is to ask integrators to test against a real company, which risks real postings.
5. **Accepted.** **First build slice.** *Recommended:* (a) the gate in `apps/api`: key and session authentication, scope, exposure and human-only flags, rate limit by cost, the error mapping, the access log, idempotency header and the version check, and the generated description with the SDK, for the commands and queries of masters and the Phase 04 objects; (b) the outbox publisher, one public event set, subscriptions with the signature, rotation, address safety, retries, dead letters and replay; (c) operations and batch calls, the per-company description and the in-app reference; (d) the training company and, if a partner asks, client credentials. **Deferred:** other-language clients, a developer portal, inbound request signing for the API itself, and usage-based billing. The alternative is to build webhooks before the gate, which delivers events but leaves nothing to call back into safely.
