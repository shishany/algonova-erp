# Track D, item 2 — API gateway, first slice (catalogue #14)

**Plan (15 lines).** Source: `docs/design/core/api-and-webhooks.md`, ADR-0014 decision 5(a), "gate first".

1. Migration `20261229110000_api_gateway.sql`: `integration.api_client`, `integration.api_key` (prefix and keyed hash only), `integration.api_access_log`, the `core.company.is_training` flag, and two service-role functions (find a key by prefix; note last use).
2. Kernel: an optional `api` entry on a command (`exposure`, bilingual summary, cost). No entry means internal: closed by default.
3. `@algonova/gateway` (`core/gateway`): key format and hashing, exposure registry with the human-only list and its guard, scope matching, the in-memory rate limiter and failure lock (behind small interfaces), the gate itself, the client and key commands, the generated API description.
4. `apps/api`: a Fastify door for `/v1/<module>/<object>/<action>`; no CORS plugin. `packages/sdk`: client core (idempotency key per call, Retry-After, typed errors, money as a decimal string).
5. Masterdata marks two commands as `api`: `masterdata.party.create` and `masterdata.product.create`.
6. Tests: unit (keys, exposure, limits, description, client) and database tests through the real server for the §10 checks that belong to the gate.

**What was built**

- **Keys.** `algn_live_` / `algn_test_` + 8 visible characters + a random secret. Only the prefix and an HMAC-SHA256 hash (keyed by `API_KEY_PEPPER`) are stored. The key is made by the caller and only its hash reaches the command, so the secret is never in the command log or the idempotency store (a test searches every audit and integration table for it). Rotation issues a new key and ends the old one after an overlap (default 24 hours, at most 7 days); revoke stops a key at once.
- **Closed by default and human-only.** A command is reachable only if its module gave it an `api` entry. A command on the human-only list (workflow tasks, payments and cheques, sign-offs and closing, roles and security, keys and clients, reconciliation differences, opening balances) is never reachable even if a module marks it; a unit test fails the build if the registry would contain one. A call to a command that is internal, human-only, outside the client's scope or non-existent gets the identical `404 not_found` answer.
- **Scope.** The client's scope is an allow-list of names or patterns (`masterdata.party.*`); empty means no calls. The user the client runs as and that user's roles still decide what is allowed.
- **Limits.** A token bucket per key and per company, spent by cost (a command costs 2), `429` with `Retry-After`; an address limit before authentication; ten bad keys from an address or against a prefix lock it for 15 minutes.
- **Idempotency and errors.** `Idempotency-Key` (16 to 64 characters) is required; the same key with other data is `409 conflict.idempotency`. Errors are `{ error: { code, status, message: {en, ar}, request_id, retryable } }`; mapping: validation 422, permission 403, not found 404, version conflict 409, rate limit 429, unavailable 503.
- **A key is for servers.** A call carrying an `Origin` header is refused and no cross-origin header is ever sent.
- **Access log.** Every call, accepted or refused, with client, key prefix, address, command, status and duration.
- **Training company.** `core.company.is_training` (default false). A test key reaches only a training company and a live key never reaches one; creating a client of the wrong kind for the company is refused. The flag is set by an administrator in the database for now (no screen or command yet).
- **Description and client.** `pnpm --filter @algonova/api describe` prints the generated description (path, bilingual summary, cost, input shape). `@algonova/sdk` has the client core.

**Decisions needing Moneer** (each already implemented as recommended)

1. **⚠ A key runs as an existing user.** The database decides rights by the signed-in user, so an API client acts as a named, active member of its company (created by a person, ideally a dedicated service user with the fewest roles). The gate presents that user's session as two-factor verified because the key is the second factor; this is the one place the gate asserts that. Recommendation applied: no client without a named user; scope narrows further.
2. **⚠ Human-only list is wide.** It includes whole families (`ap.payment.*`, `bank.cheque.*`, `bank.guarantee.*`, `workflow.*`, `ledger.period.*`, `consol.intercompany.*`, opening balances). Modules can narrow it when they specify which commands in a family a machine may run.
3. **⚠ Defaults.** 60 calls a minute and 10,000 a day per client, 600 a minute per company, 120 a minute per address before sign-in, lock after 10 failures for 15 minutes; rotation overlap 24 hours. These are constants in code for now, to become dated configuration with a source when the settings screen exists. **The key pepper has no default**: without `API_KEY_PEPPER` the API will not start.
4. **Only two commands are exposed** (party and product create). Modules mark more as they are reviewed; the daily quota and the address allow-list on a key are stored or planned but not enforced yet.
5. **Package placement.** `core/gateway` holds the gate; `apps/api` is the door; one registry file in `apps/api` names the modules whose commands may be offered.
6. **New dependencies:** `fastify` (the decided stack) and `tsx` (to run the TypeScript entry points) in `apps/api` only.

**Not built:** queries (`GET`), operations and batch calls, the Idempotency wait for a still-running call (the second call waits on the database claim), `If-Match`, cursor lists, the description comparison that fails the build on a breaking change, the generated one-function-per-command SDK, webhooks (outbox publisher, signatures, delivery, replay), OAuth, the per-company description, the in-app reference and the clients-and-keys screens, the daily quota, the allowed-address list per key, key-expiry and lockout alerts to the administrator, and a setter for the training flag.

**Handover**

- Check query after applying `20261229110000_api_gateway.sql`:
  `select to_regclass('integration.api_key') is not null and exists (select 1 from information_schema.columns where table_schema = 'core' and table_name = 'company' and column_name = 'is_training') as applied;`
- To run it locally: set `API_KEY_PEPPER` (32+ random characters) in your environment, then `pnpm --filter @algonova/api start`. A person with `integration.api_client.create` makes a client and issues a key through `integration.api_client.create` and `integration.api_key.issue` (human-only commands; no screen yet, so today through the kernel or a script).
- One human-run `pnpm db:reset`, then `pnpm db:finance` and `pnpm db:create-staff`, after all tracks finish.
