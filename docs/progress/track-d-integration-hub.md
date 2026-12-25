# Track D, item 3 — Integration hub, first slice (catalogue #15)

Source: `docs/design/core/integration-hub.md`, ADR-0014 decision 5 (first slice: contract, catalogue, connections with modes, credentials with expiry alerts, run log, health and monitor, simulator harness). No outside call is made by anything in this slice.

**Plan (15 lines).**

1. Migration `20261229120000_integration_hub.sql`: `integration.provider_approval`, `connection`, `credential` (reference and expiry only), `connection_run`; permissions; existing roles are given them.
2. `@algonova/hub` (`core/hub`): the connector contract with a build check, the catalogue (declared in code), the mode and health rules, the commands, the monitor query.
3. A stand-in `sample.echo` connector (simulator only) proves the harness. The bank statement file connector is the next slice.
4. Tests: unit (contract refusals, no network in the simulator, source marks, expiry stages, staleness) and database tests (modes, approval, second administrator, credentials, isolation).

**What was built**

- **Contract.** `describe`, `test`, `pull`, `simulate`, `errors` as a typed interface; `contractProblems` (run when the catalogue is built) refuses a connector without a simulator, test, error map, declared data categories or domains, a money connector that does not need approval, and a data connector that cannot pull. A connector returns records; it never writes to a table.
- **Modes.** Every connection is created in `simulator` mode and runs only the simulator (no network; a test fails any attempt). `sandbox` and real runs are refused in this slice. Records of simulator or sandbox connections get a `-sim` / `-sandbox` source (`sourceFor`).
- **Provider approval as data.** `integration.provider_approval.record` stores the approver's name, date, decision reference, budget line and expiry. `integration.connection.go_live` (human-only) refuses a connector that `needs_approval` without an approval still in force, a connector with no live version, a credential kind without an unexpired credential, and — for money or authority connectors — a missing, identical or unqualified second administrator (`integration.connection.approve_live`).
- **Credentials.** Only a reference (a short lower-case name) and the expiry are stored; the command refuses anything that looks like a secret (spaces, capitals, long values). The stage is computed at 30, 14 and 3 days and expired.
- **Run log and overlap.** One row per run; a second run while one is running is logged as skipped (a unique index also guards it).
- **Health.** `listConnectionHealth` returns mode, status (failing, stale, expiring, needs sign-in, paused), lag in minutes, the next credential expiry and a test-data flag, reading references only.

**Decisions needing Moneer** (each implemented as recommended)

1. **⚠ Going live.** No connection can reach `live` here for a connector that needs approval unless you have recorded the approval; money or authority connectors need a second administrator. Nothing actually calls a provider yet, so `live` only records the decision.
2. **⚠ Secrets.** The secrets store is not built, so a credential holds a reference name only; the value must be put in the store by whoever sets it up. The master-key variable named by the specification is not added yet because nothing reads it.
3. **Package placement.** `core/hub`; the catalogue is code (`sample.echo` only), so the first real connector is added by its own PR with its approval question.
4. **The human-only list.** `integration.connection.go_live`, `integration.provider_approval.*` and `integration.credential.*` have no `api` entry, so they are closed to keys already. When the API gateway PR is merged, add these three patterns to `HUMAN_ONLY` in `core/gateway/src/exposure.ts` as a second lock.

**Not built:** the file-drop bank statement connector (next slice, on import staging), `sandbox` and `live` execution, the egress gate, outbound queue and breaker, inbound messages and signatures, mapping with the import service, external links and conflicts, cursors, alerts to the administrator (the expiry stage is computed; sending the notification is not), the monitor screens, a secrets store.

**Handover**

- Check query after applying `20261229120000_integration_hub.sql`:
  `select to_regclass('integration.connection') is not null and to_regclass('integration.provider_approval') is not null and to_regclass('integration.connection_run') is not null as applied;`
- One human-run `pnpm db:reset`, then `pnpm db:finance` and `pnpm db:create-staff`, after all tracks finish.
