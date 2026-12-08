# 0006 — Decisions in the D2 core specifications

- **Status:** decided, 8 Dec 2026, by the owner.
- **Context:** Documentation session D2 wrote four core specifications (`docs/design/core/`): collaboration, notifications, reporting and KPIs, and integration and data exchange. Each ended with three decisions for the owner, with a recommendation already written in. The owner accepted every recommendation, with one correction: the draft placed file storage on a hosted database plan, which contradicts ADR-0001.
- **Decision:** The following are taken. Each specification's last section now reads "Decisions taken".
  - **Collaboration:**
    1. **File storage (corrected):** files and background jobs run on the local Supabase stack (CLI on Docker) on the owner's laptop, as ADR-0001 requires, not on a hosted plan. Storage is reached through the storage adapter, so moving later to Algonova's own host changes only the adapter's configuration.
    2. A mention never widens access. Mentioning someone who cannot open the record offers a share request.
    3. Email into a record is deferred to phase 08. It needs an inbound mail domain and a provider, which is a paid-service decision.
  - **Notifications:**
    1. Phase 03 delivers in-app, push and email. In development, email goes to the local mail catcher of the database tools. Real email, SMS and WhatsApp each need a provider that the owner approves; their adapters are built when one is chosen.
    2. The daily digest is on by default at 07:00 Riyadh on working days (Sunday–Thursday), and each person can turn it off.
    3. Approvals assigned to me, security alerts and system notices cannot be switched off in-app; everything else can.
  - **Reporting and KPIs:**
    1. Print engine: HTML templates rendered to PDF by a headless browser in the worker.
    2. KPI definitions live in code with the module that owns them; companies change only targets, thresholds and alert rules.
    3. Phase 03 delivers printing, output rules and exports; each module publishes its reporting views as it is built; the report builder, KPI engine, dashboards and alerts come in phase 08.
  - **Integration and data exchange:**
    1. One API style: REST generated from the command and query registry, with OpenAPI, the typed SDK and MCP for agents.
    2. Webhooks are delivered at least once, signed, with the event id, retried over 24 hours, then moved to dead letters with replay.
    3. Phase 03 delivers imports, upload templates, jobs, API keys and webhooks; connectors are built in the phase of the module that needs them.
- **Consequences:**
  - Collaboration §6 rule 1 and §11 decision 1, and integration §6 rule 8 ("Portable"), now state the local stack and the later move to Algonova's own host. No specification may assume a hosted plan, a Saudi cloud or any other cloud service until the owner decides the host in a new record.
  - The worker (jobs, the outbox, imports, printing) runs as a local process next to the local database stack.
  - Phases 02, 03 and 08 build these specifications as written. Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each specification's decision section; for storage, the hosted plan's storage (rejected: contradicts ADR-0001).
