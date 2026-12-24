# 0014 — Decisions in the Phase 2 engine-gap specifications (#12–#15)

- **Status:** decided, 24 Dec 2026. The owner accepted all 20 decisions in full, each as recommended (reported to the documentation session through a relay from the session that started it).
- **Context:** One documentation session specified the four remaining engine gaps together: data import and migration (#12), report and print designer (#13), API, webhooks and SDK (#14) and integration hub (#15), in `docs/design/core/` ([pull request #41](https://github.com/shishany/algonova-erp/pull/41)). Each extends the D2 specifications and ends with five decisions with a recommendation written in. Every section 11 now reads "Decisions taken" and each status row in `docs/design/README.md` reads "Reviewed; owner decisions taken (ADR-0014)".
- **Decision:** The following are taken.
  - **Data import and migration (`data-import.md` §11):**
    1. Uploaded rows are staged in the database (raw and normalised) until 90 days after completion, so a job can resume and the report can quote the file.
    2. Unchanged rows are skipped by a row hash; records missing from a later full file are listed, never deactivated silently.
    3. Opening balances load as one entry per company, currency and date, with subledgers as open documents against a control account; the tie-out must be zero or explained before sign-off.
    4. Raw files and staged values are purged after 90 days (dated configuration); counts, lineage and reports stay.
    5. First slice: definition, staging, template, validate, dry run, apply and bilingual report for parties and products, with unchanged-row skip and import links; then migration projects for the finance parallel run; then undo and source profiles. **Deferred:** parts for very large files, delta-run scheduling, share-safe reports, Hijri-declared columns, encoding detection beyond UTF-8 and the Arabic Windows encoding.
  - **Report and print designer (`report-designer.md` §11):**
    1. Companies edit templates with blocks and token names only, not free HTML.
    2. The data snapshot and original PDF of every legal document are stored at the first print after posting.
    3. Letters are numbered, stored as issued-letter records and optionally approved.
    4. Payslips and other confidential documents are delivered through the portal or a sign-in link, never as email attachments.
    5. First slice: render service with bundled fonts and Arabic rules, data contract for finance documents, template model with a minimal block set, golden pages, print log, snapshot and original storage, four delivered templates (customer invoice, credit note, receipt, statement of account); then the designer with checks, versions, visual difference and brand profiles; then letters and batches with People; then the report layer in phase 08. **Deferred:** labels and barcodes, the e-invoice QR content, chart types beyond bar, line and pie, per-template font choice, password-protected PDFs.
  - **API, webhooks and SDK (`api-and-webhooks.md` §11):**
    1. Closed by default: a command is reachable from outside only when its module marks it, and a human-only list can never be run by a key or an agent.
    2. Long-lived scoped keys first; OAuth client credentials later, only if a partner needs them.
    3. The SDK is built inside the monorepo and distributed as a file or private feed; no public registry and no paid service without the owner's approval (ADR-0001).
    4. A *training company* flag is added to the organisation module so test keys reach only such companies.
    5. First slice: the gate in `apps/api` (authentication, scope, exposure and human-only flags, rate limit by cost, error mapping, access log, idempotency, version check) with the generated description and SDK for masters and the Phase 04 objects; then the outbox publisher and signed subscriptions with rotation, address safety, retries, dead letters and replay; then operations, batch calls, the per-company description and the in-app reference; then the training company and, if asked, client credentials. **Deferred:** other-language clients, a developer portal, inbound request signing for the API itself, usage-based billing.
  - **Integration hub (`integration-hub.md` §11):**
    1. Every connector ships a simulator, every connection starts in simulator mode, and a connector that costs money or needs an outside contract cannot go live until the owner's approval is recorded.
    2. Two-way sync is opt-in per entity, with a match step and a system of record per field group; money and tax fields are never *newest wins*.
    3. Calls that cannot be repeated (payments, orders) are held for a person when they time out, never retried automatically.
    4. Connectors are named in the catalogue when built, not in the specification; the owner's approval names the provider.
    5. First slice: contract, catalogue, connections with modes, credentials with expiry alerts, run log, health and monitor, simulator harness; then the file-drop connector for bank statements as a one-way pull on the import staging; then the outbound queue with egress gate, retry and breaker, and two-way sync when a module needs it; then channel connectors with notifications. **Deferred:** government platforms, e-invoicing (ADR-0002), a connector marketplace, a visual flow builder.
- **Consequences:**
  - The four specifications are the build source for the Phase 2 gaps. `docs/BUILD-PLAN.md` points to them; their build is scheduled when a build needs one (payables documents for the print service, the finance parallel run for import and the bank file connector).
  - New permission actions: `design`, `issue_letter`, `print_batch` (report designer), and the `human only` and exposure flags on commands (API). The organisation specification gains a training-company flag when the API sandbox is built.
  - The first real use of the integration hub requires no provider approval (the file-drop connector has no paid provider); any later paid connector needs a recorded approval first.
  - Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each decision: re-reading files at each stage, updating every row on every run or deactivating missing records automatically; subledger documents posted against income and expense; free HTML templates; re-rendering reprints from live data; letters without a record; password-protected PDFs by email; every command exposed with roles only; OAuth from the start; a public SDK registry now; real-company sandbox testing; any connector enabled by an administrator; last-write-wins sync; retrying every call; naming providers in the specification.
