# Algonova Platform Architecture

2026-12-08 · Moneer Shishani

## 1. Purpose and principles

Algonova Platform is one backbone for every Algonova solution: a shared core, a shared data model and a shared design, with each business area built once as a module and each client solution assembled as an app on top. It is built fresh in an organised structure, harvesting the best of what already exists: Triosuite's engine and data model, the Tracker's production rules, Executive Intelligence's modern core and dashboards, and ERP4's engineering patterns. Over time it grows into a full suite across the nine business groups (finance, sales, inventory and manufacturing, HR, marketing, services, productivity, customisation, website).

**Principles every part follows**

1.  **Build once, reuse everywhere.** Anything two apps need lives in the core or a shared module, never copied.

2.  **Configuration before code.** Screens, fields, rules, approvals, numbering and notifications are defined as data, as in Triosuite; code is written only for real business logic.

3.  **One record of truth.** One company, party, product, employee and account record, owned by one module and read by all.

4.  **Nothing is lost.** Records are deactivated, never deleted; every change is audited field by field; posted financial records are reversed, never edited.

5.  **Saudi-ready and bilingual by default.** Arabic and English with right-to-left layout, Hijri and Gregorian dates, multi-company and multi-currency (SAR, JOD, OMR), ZATCA, VAT, GOSI and the national address built in.

6.  **Security in the database.** Permissions by role, screen, row and field are enforced in PostgreSQL, not only hidden in the interface.

7.  **Open by design.** Every function is reachable through the API and events, so portals, mobile apps, integrations and AI agents use the same rules.

8.  **Algonova branded.** One design system for every screen, app and document.

## 2. The layers

The platform has six layers. Everything above the core is built from what is below it, and nothing below knows about what is above, so a new solution never changes the core.

_Diagram: the platform layers (database → core → master data → modules → solutions → apps). See the live document for the drawing._

Read it bottom up: one database, one core of eleven services, one set of shared master records, business modules across the nine groups plus analytics and the Saudi pack, then solutions assembled for each client or industry, reached through the web back office, portals, the mobile app and the API.

## 3. Repository and folder structure

One repository, `algonova-platform`, holds everything: the core, the business modules, the solutions built for clients, and the apps people use. Each folder has one job, so a build agent always knows where a piece of code belongs.

    algonova-platform/
      apps/                  what people and systems open
        web/                 back office (Next.js): every module's screens, rendered from metadata
        portal/              external users: client, vendor, employee, member, sales partner
        mobile/              Expo app: employees, technicians, members
        api/                 the one door for writes and reads (Fastify): REST, events, webhooks, MCP for AI agents
        worker/              scheduled jobs, notifications, integration outbox, imports
      core/                  the platform engine, used by everything
        kernel/              commands, audit, idempotency, events (outbox), session and company context
        identity/            users, roles, permissions, row and field security
        metadata/            screens, fields, field actions, rules, buttons, views (Triosuite engine)
        workflow/            approvals: steps, conditions, return, pass, recall, revoke, reverse, swap, SLA
        numbering/           document series by company, year and month, gapless where the law needs it
        collaboration/       attachments, notes and reminders, comments, activity
        notify/              in-app, email, SMS, WhatsApp and push, on events or schedules
        i18n/                Arabic and English labels, right-to-left, Hijri and Gregorian dates, number formats
        reporting/           print templates, exports, report definitions
        analytics/           KPI engine, dashboards, alerts (from Executive Intelligence)
        integration/         connector framework and mappings
      modules/               business modules, each owning its own database schema
        masterdata/  finance/  sales/  crm/  purchasing/  inventory/  manufacturing/
        hr/  payroll/  projects/  services/  helpdesk/  field-service/  contact-center/
        assets/  subscriptions/  pos/  marketing/  website/  documents/ ...
      localization/
        sa/                  ZATCA e-invoicing, VAT, GOSI, Mudad/WPS, Qiwa, national address, Saudi HR rules
        jo/  om/             Jordan and Oman when needed
      solutions/             industry and client editions assembled from modules
        conformity-advisory/  managed-it/  gym/  rsm/  distribution-aftersales/ ...
      packages/
        ui/                  Algonova design system: tokens, components, screen patterns, brand assets
        sdk/                 typed client for apps, portals, integrations and agents
        testing/             test database, fixtures, factories
      db/                    migration runner; each module keeps its own migrations
      docs/                  architecture, decisions (ADRs), module specs, harvest map
      prompts/               build prompts, one per phase or module
      reference/             read-only sources: Triosuite catalogue, ERP4 notes, legacy repo notes

**Inside every module** the layout is the same: `schema/` (migrations), `commands/` (writes), `queries/` (reads), `metadata/` (screens, fields, rules, workflows as data), `posting/` (ledger rules, if any), `events/` (what it publishes and listens to), `seed/` (setup data and labels) and `tests/`.

## 4. Platform core services

The core is eleven services that every module and solution uses; no module may rebuild any of them. Each one combines the strongest existing design rather than starting blank.

| Core service      | Responsibility                                                                                                                                                                             | Built from                                                                                              |
|-------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------|
| **Kernel**        | Every write is a command: validated, permission-checked, idempotent, audited with who and on whose behalf, before and after values; publishes events through an outbox                     | ERP4 command bus and audit; Tracker's never-delete and fill-once rules                                  |
| **Identity**      | Users, roles, companies a user may see, rights per screen (view, insert, edit, delete), row filters and field rights; single sign-on later                                                 | Triosuite user groups and field security; EI roles and permission catalogue; Tracker row-level security |
| **Metadata**      | Screens, fields, field actions, validation rules, buttons, drill-downs, list, tree, calendar, Gantt and board views, all as data                                                           | Triosuite engine; EI module registry; ERP4 metadata language                                            |
| **Workflow**      | Approval chains per screen: steps by user, role or query, conditions, return, pass, recall, revoke, reverse, swap, editable fields per step, SLA escalation, one approval starting another | Triosuite workflow engine; Tracker change requests                                                      |
| **Numbering**     | Document series with company, year and month parts; gapless series for invoices and vouchers; gap detection                                                                                | Triosuite sequences; ERP4 gapless series                                                                |
| **Collaboration** | Attachments, notes with reminders, threaded comments and an activity timeline on any record                                                                                                | Triosuite attachments, notes and comments; EI collaboration                                             |
| **Notify**        | In-app, email, SMS, WhatsApp and push messages on events or on schedules, with templates in both languages                                                                                 | Triosuite notifications and batches; Tracker morning email and reminders; NextComply WhatsApp design    |
| **i18n**          | Arabic and English labels, right-to-left layout, Hijri and Gregorian dates, number and currency formats                                                                                    | Triosuite's 20,000 labels; EI and NextComply i18n                                                       |
| **Reporting**     | Print templates for invoices, payslips and letters; exports; report definitions                                                                                                            | Triosuite report catalogue (601 layouts) as the requirement list; new engine                            |
| **Analytics**     | KPI definitions, dashboards per role, alerts, drill-down to records, manager inquiries                                                                                                     | Executive Intelligence (most complete part we have)                                                     |
| **Integration**   | Connector framework, field mapping, import templates, outbound webhooks, API keys, MCP access for AI agents                                                                                | EI import and integration hub; Triosuite APIs and data transfer; ERP4 MCP and SDK                       |

The finance posting services (journal, tax, stock, employee ledger, dimensions) are not in the core: they live in the finance and inventory modules and are called by every other module through commands.

## 5. The metadata engine

Screens are described, not hand-coded: a module declares its entities, fields, screens, rules and approvals as typed definitions, and the web, portal and mobile apps render them. This is Triosuite's strongest idea (4,871 screens from one engine), rebuilt with modern safeguards. Custom code is reserved for real business logic and for the few screens that need a bespoke design, such as the point-of-sale or a call console.

**Two layers, like Triosuite's `LayerID`**

- **System layer:** definitions shipped by a module, kept in the repository and reviewed like code.

- **Company layer:** each company's adjustments (extra fields, hidden fields, renamed labels, extra rules, its own approval chains), stored in the database and applied over the system layer. A customisation can never delete a system field; removals archive first.

**What a definition holds**

| Element      | Defines                                                                                                      | Triosuite equivalent                          |
|--------------|--------------------------------------------------------------------------------------------------------------|-----------------------------------------------|
| Entity       | Table, fields and types, required, defaults, links to other entities, labels in Arabic and English           | `Sys_AppModuleTables`, `Sys_Fields`           |
| Screen       | List, form, tree, calendar, Gantt or board view of an entity; filters, sort, allowed actions, export formats | `Sys_Menus`, `Sys_TableViews`                 |
| Field action | When a field changes: set, clear, compute, or reject with a message                                          | `Sys_FieldActions`                            |
| Rule         | A condition checked on save, with a bilingual message; may require an attachment or note                     | `Sys_MenuRules`                               |
| Button       | Runs a command, opens a screen, prints, or calls an integration                                              | `Sys_Actions`                                 |
| Approval     | The workflow attached to the screen (see the workflow service)                                               | `Sys_MenuWorkflows`, `Sys_MenuWorkflowSteps`  |
| Drill-down   | Related records reachable from a record                                                                      | `Sys_MenuDrillDown`, `Sys_MenuCrossDocuments` |
| Numbering    | The series the document draws its number from                                                                | `SysSequences`                                |

A short example of how a module declares a screen:

``` ts
defineScreen({
  key: 'purchase_order',
  entity: 'purchase.order',
  label: { en: 'Purchase orders', ar: 'أوامر الشراء' },
  numbering: 'PO',
  views: ['list', 'form', 'board'],
  rules: [{ when: 'total > vendor.credit_limit', message: { en: 'Over the vendor limit', ar: 'تجاوز حد المورد' } }],
  approval: 'purchase_order_by_amount',
  onFinalApprove: 'purchase.order.confirm',
});
```

**Safeguards Triosuite lacked**

1.  Rules and field actions use a safe expression language, never raw SQL typed into a screen.

2.  Every definition is validated before it is applied, and every change is versioned so it can be compared and rolled back.

3.  Logic triggered by events (on save, on approve) calls named commands in code, so it is tested, typed and audited.

4.  AI agents may propose new fields or screens only as a definition change for a person to approve, never as direct database changes.

## 6. The workflow engine

> **The full specification is now `docs/design/core/workflow-engine.md`**: it merges Triosuite, SAP S/4HANA and ERP4. Where the two differ, that specification wins.

The workflow engine is the core's most important service and is rebuilt to full parity with Triosuite's, then extended. Triosuite ran 202 approval workflows with 519 steps on one engine: 322 of those steps branch on a condition, 234 find their approver from the record itself, and 107 open specific fields for editing at that step. Every module and solution uses this one engine; none builds its own approvals.

**Parity guarantee:** all 202 Triosuite workflows are imported as a test set. The engine is not finished until every one of them can be expressed and runs the same way.

**What a workflow is made of**

| Building block      | What it does                                                                                                                                                                          | In Triosuite                            |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------|
| Workflow            | Attached to a screen, per company, with a start condition (for example, only orders above an amount); can be activated, deactivated, copied                                           | `Sys_MenuWorkflows`                     |
| Approval step       | Waits for a person to act                                                                                                                                                             | 369 steps                               |
| Condition step      | Checks the record and sends it down a yes or no path                                                                                                                                  | 63 steps                                |
| Action step         | Runs a command automatically (create a document, post, update a field)                                                                                                                | 81 "run procedure" steps                |
| Notification step   | Informs people without waiting for them                                                                                                                                               | 4 steps                                 |
| Assignee            | A named user; a role; the requester's direct manager; whoever holds a position in the organisation chart; or a person found from the record (the project manager, the branch manager) | user (219), query (240), general (57)   |
| Branching           | Next step on yes and on no                                                                                                                                                            | 322 steps                               |
| Final step          | Marks the step whose approval completes the workflow and triggers posting                                                                                                             | 191 steps                               |
| Editable fields     | Fields the approver may change at that step, everything else locked                                                                                                                   | 107 steps                               |
| Return rule         | Return to the beginning, to the previous step, or to a step the approver chooses                                                                                                      | beginning 185, optional 45, last step 5 |
| Waiting and linking | Wait for another workflow to finish; start a new workflow from a step or when a field changes                                                                                         | wait steps, `Sys_CrossWorkflows`        |

**Actions people can take**

| Action           | Meaning                                                                                 |
|------------------|-----------------------------------------------------------------------------------------|
| Approve          | Move to the next step; on the final step, run the final-approval events                 |
| Approve selected | Approve many pending items at once from the inbox                                       |
| Reject           | Stop the workflow, with a required reason                                               |
| Return           | Send back to the beginning, the previous step or a chosen step, with a note             |
| Pass             | Forward the step to another person while keeping the record of who passed it            |
| Recall           | The requester pulls a request back before it is acted on                                |
| Swap             | An authorised user reassigns a pending step to someone else                             |
| Delegate         | A person's pending steps go to a deputy while they are away                             |
| Revoke           | Cancel an approval already given, by users allowed on that screen                       |
| Reverse          | Undo a completed approval and its effects, through reversing entries, never by deleting |

**Events each screen can hook into:** on first approval, on each approval, on final approval (usually posting), on rejection, on return, on return to the beginning, on revoke, on swap and on reverse. Screen settings also control whether the record closes on approval, whether only its creator may edit it, and whether an action date or value is recorded at each step.

**Around the engine**

- **Inbox and team view:** "My tasks" with counts by screen, the team's pending items, the full history of each record, and when each task was first seen.

- **Notifications per step:** in-app, email (with a report attached) and SMS, extended to WhatsApp and push.

- **SLA per step:** after a fixed or calculated period, escalate, notify, reassign or run an action.

- **Visual designer:** drag approval, condition, action and notification steps onto a canvas, connect them, and export the diagram, as Triosuite's designer did.

- **Audit:** every action, note, attachment and reassignment kept permanently.

**Built for the business to change, within its authority**

Workflows are dynamic: the people who run a process change it themselves in the visual designer, without a developer, and only as far as their role allows. A strong, easy engine is what makes the whole ERP adaptable.

| Who                                                   | What they can change                                                                                                   |
|-------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------|
| Platform owner (Algonova)                             | Everything, including the system workflows shipped with each module                                                    |
| Company administrator                                 | All workflows of their company: add or remove steps, change approvers, conditions, return rules, SLA and notifications |
| Process owner (for example the finance or HR manager) | Workflows of the screens their role owns: approvers, amount limits, steps and notifications within their area          |
| Department manager                                    | Their own delegations, and the approvers inside their department where the process owner allows it                     |
| Any user                                              | Their own out-of-office delegation; nothing in the workflow itself                                                     |

Every change is safe by design:

1.  **Draft, test, publish.** A change is made as a draft, tried on a sample record, then published; it is never live while being edited.

2.  **Approval for the change itself.** Publishing a workflow can require its own approval, for example by the company administrator.

3.  **Versions.** Requests already in progress finish on the version they started with; new requests use the new one. Any version can be compared or restored.

4.  **Guard rails.** Settings that protect money and compliance (for example, a final approver for payments above a limit) can be locked by the platform owner so no one below can remove them.

5.  **Full trail.** Who changed which workflow, when, and what changed is kept permanently.

**What we add beyond Triosuite**

1.  Conditions and assignee rules written in a safe expression language instead of raw SQL.

2.  Versioning: a running approval keeps the version it started on when the workflow is changed.

3.  Parallel approval: several approvers at once, finishing when all of them, or any one, approve.

4.  Ready-made approval matrices by amount, department and document type.

5.  One-tap approve or reject from the mobile app, email or WhatsApp, with the same rules.

6.  Workflow analytics: time spent at each step and where approvals get stuck, shown in the dashboards.

7.  AI agents can prepare and route a request, but an approval step is always taken by a person unless a company explicitly allows otherwise.

## 7. Shared data model and conventions

All modules share one PostgreSQL database, each module in its own schema, and all of them read the same master records. Modules never write into another module's tables; they ask through commands and listen to events.

**Shared master records**

| Master                                            | Owner module    | Design notes (sources)                                                                                                                                                                                                                                                                 |
|---------------------------------------------------|-----------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Company, branch                                   | core (identity) | Several legal entities (KSA, Jordan, Oman); virtual and parent companies; tax number, CR, national address, base currency, fiscal calendar (Triosuite, Tracker)                                                                                                                        |
| Party                                             | masterdata      | One record for any organisation or person the business deals with, with roles (customer, vendor, partner, lead), parent and invoice-to party, contacts, addresses, credit control, payment terms (Triosuite customer and vendor tables merged; Tracker shared clients and end clients) |
| Product and service                               | masterdata      | Products with variants, units, serial and batch control, storage down to bin; services with recurrence and price lists (Triosuite products, Tracker services catalogue)                                                                                                                |
| Employee                                          | hr              | Four-part bilingual names, organisation, position, grade, contract, nationality and permits (Triosuite employee table)                                                                                                                                                                 |
| Chart of accounts, tax codes, currencies, periods | finance         | Account tree with categories, cash-flow class and locks; posting profiles; open and closed periods (Triosuite ledger)                                                                                                                                                                  |
| Dimensions                                        | finance         | Generic analysis across company, branch, department, project, employee, asset, product, vehicle, property, workstream (Triosuite dimensions; Tracker workstreams)                                                                                                                      |
| Asset                                             | assets          | Fixed assets, installed equipment at clients, vehicles, devices (Triosuite fixed assets and fleet; EI service assets)                                                                                                                                                                  |

**Columns every table carries**

`id` (UUID) · `company_id` · `created_at`, `created_by`, `updated_at`, `updated_by` · `active` (records are deactivated, never deleted) · `source`, `external_id` (where an import or integration brought it from) · `version` (for safe concurrent edits). Names come in pairs: `name_en`, `name_ar`.

**Documents** (orders, invoices, requests, payslips, tickets) all follow one shape:

1.  A header and lines.

2.  A number from a numbering series.

3.  A status that moves draft → in approval → approved → posted, then reversed or cancelled. Posted documents are never edited.

4.  A link to the document it came from (quote → order → delivery → invoice).

5.  Dimensions on every line that can carry a cost or revenue.

**Number and date rules**

- Money is stored as exact decimals (never floating point) with its currency; totals are never added across currencies without a dated exchange rate.

- Business dates are calendar dates in Riyadh time; events are timestamps with time zone.

- Rates, thresholds and government codes (VAT rate, GOSI percentages, ZATCA endpoints) are dated configuration with a source, never fixed in code.

## 8. Module map

Your nine business groups map to about 40 modules. Just over half (21) start from a strong existing design, mostly Triosuite for the back office and the Tracker and Executive Intelligence for client-facing work; the rest are new. "Starting point" says how much exists: **Strong** (a complete design or working code), **Partial** (part of the process exists), **New** (nothing to harvest).

| Group                           | Module                                                       | Best existing sources                                                            | Starting point |
|---------------------------------|--------------------------------------------------------------|----------------------------------------------------------------------------------|----------------|
| 1\. Finance                     | Accounting (ledger, periods, posting profiles, dimensions)   | Triosuite accounting; ERP4 ledger rules; EI finance model                        | Strong         |
|                                 | Invoicing and ZATCA e-invoicing                              | Triosuite sales invoices and tax transactions; ZATCA Phase 2 is new              | Partial        |
|                                 | Expenses and recharges                                       | Tracker expenses (10% recharge); Triosuite cash expenses                         | Partial        |
|                                 | Cash, banks, custody, cheques, guarantees                    | Triosuite cash and banks                                                         | Strong         |
|                                 | Fixed assets                                                 | Triosuite fixed assets                                                           | Strong         |
|                                 | Budgets                                                      | Triosuite budgets; EI budgets                                                    | Strong         |
|                                 | Documents, spreadsheets, e-signature, ESG                    | Triosuite attachments only                                                       | New            |
| 2\. Sales                       | CRM                                                          | Tracker CRM; Triosuite CRM; EI leads and pipeline                                | Strong         |
|                                 | Sales (quotes, orders, deliveries, returns, commission)      | Triosuite sales; Tracker commission rules                                        | Strong         |
|                                 | Point of sale                                                | Triosuite retail and POS                                                         | Partial        |
|                                 | Subscriptions and renewals                                   | Tracker agreements and 45-day renewals; Triosuite subscriptions; gym memberships | Strong         |
|                                 | Rental                                                       | Triosuite property contracts and leasing                                         | Partial        |
| 3\. Inventory and manufacturing | Inventory and warehouses                                     | Triosuite materials (sites, stores, bins, serials, batches, costing)             | Strong         |
|                                 | Purchasing (requests, RFQ, tenders, orders, receipts, bills) | Triosuite procurement                                                            | Strong         |
|                                 | Manufacturing and MRP                                        | Triosuite manufacturing and MRP                                                  | Partial        |
|                                 | Maintenance                                                  | Triosuite service and work orders; EI field service                              | Strong         |
|                                 | Quality, PLM                                                 | —                                                                                | New            |
| 4\. Human resources             | Employees, organisation, contracts, documents                | Triosuite HR (533 screens)                                                       | Strong         |
|                                 | Time off, attendance, timesheets, self service               | Triosuite HR and self service; Tracker timer                                     | Strong         |
|                                 | Payroll (with Saudi end of service, loans)                   | Triosuite payroll; GOSI and Mudad are new                                        | Strong         |
|                                 | Recruitment, appraisals, referral                            | Triosuite HR and Balanced Scorecard; EI reviews                                  | Partial        |
|                                 | Fleet                                                        | Triosuite fleet                                                                  | Strong         |
| 5\. Marketing                   | Email, SMS, social accounts, campaigns                       | Triosuite marketing and external accounts; Tracker mail                          | Partial        |
|                                 | Marketing automation, events, surveys                        | —                                                                                | New            |
| 6\. Services                    | Projects, tasks, boards, milestones                          | Tracker projects and jobs; Triosuite projects; ERP4 boards                       | Strong         |
|                                 | Timesheets                                                   | Triosuite; Tracker job timer                                                     | Strong         |
|                                 | Helpdesk                                                     | EI service desk; Triosuite tickets                                               | Partial        |
|                                 | Field service and dispatch                                   | EI field service and technician app                                              | Strong         |
|                                 | Contact centre                                               | EI contact centre                                                                | Strong         |
|                                 | Planning, appointments                                       | EI dispatch; gym bookings                                                        | Partial        |
| 7\. Productivity                | Approvals                                                    | Core workflow (Triosuite)                                                        | Strong         |
|                                 | Discuss (chat), knowledge base                               | Triosuite chat; EI knowledge base                                                | Partial        |
|                                 | Phone, IoT                                                   | EI call events; gym door devices                                                 | Partial        |
|                                 | AI assistant and agents                                      | ERP4 MCP pattern                                                                 | New            |
| 8\. Customisation               | Studio (company-layer screens, fields, rules, workflows)     | Triosuite engine                                                                 | Strong         |
| 9\. Website                     | Website, blog, e-commerce, e-learning                        | Triosuite CMS, retail e-commerce and LMS                                         | Partial        |
|                                 | Forum, live chat                                             | —                                                                                | New            |
| Analytics                       | Dashboards, KPIs, executive workspaces                       | Executive Intelligence                                                           | Strong         |
| Localisation                    | Saudi pack (ZATCA, VAT, GOSI, Mudad, Qiwa, national address) | Triosuite tax and HR; national address in Triosuite                              | Partial        |

**Solutions (editions assembled from modules)**

| Solution                           | Built from                                                     | Source                                          |
|------------------------------------|----------------------------------------------------------------|-------------------------------------------------|
| Conformity Advisory                | CRM, subscriptions, projects, documents, portals               | Tracker (in production)                         |
| Managed IT and technology services | Subscriptions, helpdesk, field service, inventory, purchasing  | Tracker technology workstream; EI field service |
| Gym and booking                    | Subscriptions, POS, appointments, IoT, HR, finance, member app | gym-platform; Triosuite gym                     |
| Distribution and after-sales       | Sales, inventory, contact centre, field service                | EI (Al Ajlan)                                   |
| RSM (radiation safety)             | HR, assets, maintenance, documents, compliance                 | AN.RSM                                          |
| Property, education, healthcare    | Matching modules                                               | Triosuite reference, when a client needs them   |

NextComply stays a standalone product; it connects to the platform through the API rather than living inside it.

## 9. Harvest map

Every capability has one chosen source and one decision. **Adopt** means take the code or design as it is; **Adapt** means keep the design but fit it to the platform's structure and conventions; **Rewrite** means use the source only as a requirement list. Build prompts point to this table, so agents copy proven work instead of inventing.

| Capability                                       | Chosen source                                                            | Decision        | What is taken                                                                                       |
|--------------------------------------------------|--------------------------------------------------------------------------|-----------------|-----------------------------------------------------------------------------------------------------|
| Monorepo, build, test and CI setup               | Executive Intelligence                                                   | Adopt           | Turborepo and pnpm layout, TypeScript settings, test runners, CI workflow                           |
| Design system and brand                          | EI `packages/ui`; Tracker and NextComply brand files                     | Adapt           | Logo files, colour tokens, typography, components; merged into one `packages/ui`                    |
| Arabic and English, right-to-left                | EI `packages/i18n`; NextComply rules                                     | Adopt           | Message files, formatters, logical CSS rules, Hijri option                                          |
| Labels dictionary                                | Triosuite (19,977 labels)                                                | Adopt (content) | Seeded into the label tables after review                                                           |
| Commands, audit, idempotency, events             | ERP4 kernel (pattern)                                                    | Rewrite         | Same design written in our code: every write a command, audited, with an outbox                     |
| Never delete, fill-once fields, change requests  | Tracker                                                                  | Adopt           | Database rules and their tests                                                                      |
| Row-level security and permissions               | Tracker policies; EI role catalogue; Triosuite field rights              | Adapt           | One permission model: role → screen → row filter → field                                            |
| Metadata engine                                  | Triosuite engine; EI module registry; ERP4 metadata language             | Adapt           | Triosuite's model, EI's typed definitions, ERP4's validation and versioning                         |
| Approval engine                                  | Triosuite workflows (202 chains, 519 steps)                              | Adapt           | Step types, conditions, the nine actions, editable fields per step, SLA                             |
| Numbering                                        | Triosuite sequences; ERP4 gapless series                                 | Adapt           | Company, year and month parts; gapless where legally required                                       |
| Notifications and schedules                      | Triosuite notifications and batches; Tracker morning email and reminders | Adapt           | Event and schedule triggers, templates in both languages                                            |
| Dashboards and KPIs                              | Executive Intelligence                                                   | Adopt           | KPI engine, workspaces per role, alerts, inquiries                                                  |
| Imports and integrations                         | EI integration hub; Triosuite import templates                           | Adapt           | Mapping, dry run, error report, templates per master                                                |
| Ledger and posting                               | Triosuite posting flow; ERP4 ledger rules                                | Adapt           | Posting profiles and dimensions (Triosuite) plus immutable, balanced, period-checked entries (ERP4) |
| Tax and ZATCA                                    | Triosuite tax transactions                                               | Adapt + new     | Tax register design; ZATCA Phase 2 built new                                                        |
| Accounting, cash, banks, assets, budgets         | Triosuite                                                                | Adapt           | Data model and rules from `reference/modules/*`                                                     |
| Procurement and inventory                        | Triosuite                                                                | Adapt           | Data model and rules; costing from `InvCostReCalculation_Calculate`                                 |
| HR and payroll                                   | Triosuite                                                                | Adapt           | Data model; payroll and end-of-service rules checked against current Saudi Labour Law               |
| CRM, agreements, renewals, jobs, commission      | Tracker                                                                  | Adopt           | Working rules and screens, moved onto the platform model                                            |
| Conformity Advisory operation                    | Tracker                                                                  | Adopt           | Whole solution: SABER, HS codes, certificates, job sheets                                           |
| Contact centre, field service, technician app    | Executive Intelligence                                                   | Adapt           | Screens and flows, with Al Ajlan specifics turned into settings                                     |
| Memberships, bookings, door access, member app   | gym-platform; Triosuite gym                                              | Adapt           | Membership rules, device integration, Expo app                                                      |
| Compliance patterns (controls, evidence, chains) | NextComply                                                               | Adapt           | Evidence chain and control library design for the GRC module                                        |
| Report catalogue                                 | Triosuite (601 printed reports)                                          | Rewrite         | List of required reports per module                                                                 |
| Desktop UI, Crystal Reports, SQL procedures      | Triosuite                                                                | Leave           | Replaced by the platform's own                                                                      |

## 10. Engineering conventions

One stack and one set of rules for every module, so any agent or developer can work anywhere in the repository.

| Area                 | Convention                                                                                                                                                                                                                         |
|----------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Language and build   | TypeScript everywhere, strict mode; pnpm workspaces and Turborepo                                                                                                                                                                  |
| Database             | PostgreSQL 16 or later; one schema per module; forward-only migrations; row-level security on `company_id` always on; local Supabase (CLI on Docker) while building, kept portable to Algonova's own host (ADR-0001)                             |
| API                  | `apps/api` (Fastify) is the only place writes happen: commands in, events out; REST with an OpenAPI description; the typed SDK is generated from it                                                                                |
| Web                  | Next.js for `web` and `portal`; screens rendered from metadata; custom React only where a screen needs it                                                                                                                          |
| Mobile               | Expo (React Native), sharing the SDK and design tokens                                                                                                                                                                             |
| Validation           | Zod schemas on every command and every metadata definition                                                                                                                                                                         |
| Money and quantities | Exact decimals in the database and in code; never floating point                                                                                                                                                                   |
| Events               | Published through a transactional outbox; modules listen, never reach into each other's tables                                                                                                                                     |
| Security             | Authorisation checked inside every command and again by row-level security; secrets never in the database or code; every sign-in, export and sensitive view logged                                                                 |
| Language             | No hard-coded text: every label exists in Arabic and English, checked in CI; logical CSS (start and end, never left and right); every screen tested in both directions                                                             |
| Testing              | Unit tests for rules; database tests that run the real migrations; a cross-company leak test for every table; end-to-end tests for the main flows                                                                                  |
| Documentation        | One decision record (ADR) per architectural choice; one spec per module in `docs/modules/`; the harvest map kept current                                                                                                           |
| AI agents            | Agents work through the same commands as people, under their own identity and on behalf of a named user; they propose metadata changes for approval, never run raw SQL; build sessions follow `CLAUDE.md` and one prompt per phase |

## 11. How a new solution is added

A new client request or idea becomes a solution folder that switches on existing modules and adds only what is unique. As the platform grows, each new solution needs less new code.

1.  **Map the request to modules.** List the business processes and mark each as covered by an existing module, configurable through metadata, or truly new.

2.  **Create the solution folder** in `solutions/<name>/`: which modules it enables, its settings, its branding (the client's logo beside Algonova's where needed) and its seed data.

3.  **Configure first.** Extra fields, screens, rules, approvals and numbering go in as company-layer metadata, with no code.

4.  **Extend second.** Anything a configuration cannot express becomes a new command, screen or integration inside the solution, using the core services.

5.  **Promote what repeats.** When a second solution needs the same extension, move it down into a module or the core, once.

6.  **Deliver.** The client gets the web back office, portals and mobile app from the same platform, on a shared or dedicated environment.

Example: the gym client who wanted a complete system would get finance, HR, POS, subscriptions, appointments and IoT from modules, and only the gym-specific pieces (classes, coaches, access rules) from `solutions/gym/`.

## 12. Build sequence and open decisions

The platform is built core first, then Algonova's own operations, then the large back-office modules, then the client-facing growth. Each phase ends at a gate proven on real Algonova data; existing systems keep running until their replacement passes its gate.

1.  **Foundation:** repository, design system, kernel, identity, Arabic and English, CI.

    - Gate: staff sign in to a branded shell with the three Algonova companies.

2.  **Engine:** metadata, workflow, numbering, collaboration, notifications.

    - Gate: one sample screen runs entirely from definitions, with approval and numbering, and all 202 Triosuite workflows pass the parity test (section 6).

3.  **Algonova operations:** master data, then the Tracker's CRM, agreements, renewals, jobs, commission and the Conformity Advisory solution.

    - Gate: the Tracker is retired with all data moved.

4.  **Finance:** ledger and posting, invoicing (ZATCA Phase 2 deferred, ADR-0002), VAT, cash and banks, budgets, fixed assets.

    - Gate: Algonova's books for one month run on the platform in parallel with Zoho Books.

5.  **Supply chain:** purchasing, inventory and warehouses.

    - Gate: a technology resale deal runs from quote to purchase, receipt, invoice and margin.

6.  **People:** HR, time off, payroll, GOSI, Mudad, end of service, self service.

    - Gate: Algonova's payroll runs and posts from the platform.

7.  **Service and insight:** projects, helpdesk, field service, contact centre, dashboards.

    - Gate: managed-IT tickets and the owner's weekly review run on the platform.

8.  **Growth:** subscriptions and POS, marketing, website, the gym solution, Studio for clients, AI assistant.

**Open decisions**

- **Hosting (revised 8 Dec 2026, ADR-0001):** local-first on the owner's laptop (Supabase CLI on Docker); the final host is Algonova's own, decided later.
- **ZATCA Phase 2 (8 Dec 2026, ADR-0002):** deferred; no phase depends on it.

- **Client deployment model (decided):** one shared multi-company environment, separated by company with row-level security.

- **Design system first (decided):** the Algonova Design System is the first deliverable of the Foundation phase.

- **Name (decided):** Algonova ERP for now, with plain module names in both languages (Algonova ERP Finance / المالية); can be renamed later.

- **Order of phases 5 to 7 (decided):** back office first, as listed above: finance with fixed assets, then supply chain, then people, then service and insight.
