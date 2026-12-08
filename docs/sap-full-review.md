# SAP S/4HANA — full structural review

Run on 8 Dec 2026 with the owner's authorisation, read-only. A script in the signed-in launchpad went through **every app assigned to the user (3,352 app entries, about 2,960 distinct apps)**. For each app it recorded the type, the transaction or component behind it, and, for Fiori apps, the full service definition: objects, fields with their labels, keys, links and actions. It also recorded the 82 business-role spaces. It read no business records and no personal data, and copied no SAP code.

- **Detail per process:** `sap-process-models.md`. **Gaps and engine changes:** `sap-fiori-findings.md`.
- **Full reference by area:** `reference/sap/<area>.md` (read-only, like the Triosuite reference). Each file has every app in the area with its type and transaction, then every object behind its Fiori apps with all labelled fields and actions. Grep these files when building a module; never copy SAP names or texts into Algonova.

## 1. Coverage

| App type | Count | What we captured |
| --- | --- | --- |
| Fiori (SAPUI5) | 1,040 | App, component and the full service definition: 967 services, 838 readable |
| Classic GUI transaction in the browser | 1,479 | App and transaction code (1,406 distinct transactions); screens not readable from outside |
| Web Dynpro / business client (NWBC) | 503 | App and target; mostly transportation, master data governance and projects |
| CRM web client (WCF) | 61 | App only (service and CRM screens) |
| URL | 15 | App only |
| Failed to resolve | 254 | Assigned in a catalogue but not configured for this user; listed in the reference |

**By area (apps):**
- **Finance:** 767
- **Contract accounting:** 347
- **Transportation:** 290
- **Procurement:** 257
- **Master data:** 196
- **Treasury:** 196
- **Technology and extensibility:** 184
- **Alsoliman custom:** 179
- **Sales and billing:** 172
- **Planning and manufacturing:** 142
- **Logistics execution:** 119
- **Quality:** 86
- **Service:** 82
- **Projects:** 78
- **Inventory:** 70
- **Smaller areas:** retail, international trade, oil and gas, commodities, trading, insurance, EHS and change, HR, maintenance, settlement and product lifecycle.

**Still not covered:**
1. The screen layout inside the 1,479 GUI transactions. Real-estate master data is the one worth doing by hand.
2. Back-end configuration (SPRO).
3. Whether a configured app is actually used.

## 2. What the full pass adds beyond the earlier documents

### Workflow engine: SAP's own technical model

The flexible-workflow definition service (found under maintenance) shows how SAP stores workflows. This is the strongest single input for our engine:

| Object | What it holds | Algonova equivalent |
| --- | --- | --- |
| **Scenario** | One per document type: subject, description, application area, whether customers may add content | Workflow scenario per screen or document type |
| **Scenario version** | Versioned definition of the scenario (the conditions, steps and recipients it offers) | Scenario catalogue version; workflows upgrade when it changes |
| **Workflow** | Process definition stored as a document (XML) with validity start and end, status, "pre-delivered" and "read-only" flags, language, and an order number | Workflow definition as versioned data (JSON), with validity, status, system or company layer, order |
| **Workflow order** | Precedence of workflows per scenario | Order list with fallback |
| **Workflow template** | Template a company copies to start a workflow | Starter templates shipped with each module |
| **Ad-hoc workflow** | A workflow created on a single document by a user, started there | **New for us:** "add an approver to this one document", within authority |
| **Workflow instance** | The running instance with the scenario version it started on | Instance pinned to the definition version |
| **Extension workflow definition** | A customer-built workflow on top of a scenario | Company-layer workflow |

**Actions:**
- create, copy, activate and deactivate a workflow
- create a workflow template, and upgrade a workflow or template to a new scenario version
- create and start an ad-hoc workflow
- **resolve a team function** (find the recipient from teams and responsibilities)
- **simulate which workflow and steps would apply to a given document**

**Add to the engine plan:**
1. Ad-hoc workflows on a single document.
2. Scenario versions with an upgrade path for existing workflows.
3. A "simulate on a real record" tool in the designer.
4. Pre-delivered workflows that can be copied but not edited.

### Areas not described before

- **Contract accounting** is the engine for high-volume billing such as utilities, telecoms and rentals:
  - a contract account per partner, with business locks, installment plans, clarification cases and dunning exceptions
  - correspondence, doubtful entries and collection strategies with steps
  - every business transaction listed in one place

  For Algonova: installment plans and clarification cases (unmatched payments) belong in receivables. Business locks (posting, dunning, payment, clearing) become a generic "lock with reason and validity" on a party or account.
- **Commercial projects** (master project) cover the project-based selling that suits Algonova's services:
  - project type and stage, customer, organisation, confidential flag, industry, type of work
  - three risk ratings (project, financial, technical) and inspection dates
  - a financial plan with a scenario
  - a billing plan per project linked to sales order items
  - key dates (last reviewed, next milestone, last invoiced, billing due)
  - aged debt and the purchase requisitions and orders tied to the project

  Add this to the Projects module design: risks, key dates and the project billing plan.
- **Project network and versions:** activities with relationships, milestones with versions, and project versions for comparing plans.
- **In-house repair:** repair order (status New → In process → Completed) → items with pre-check, plan, repair and billing stages → billing request, with service teams. It fits the after-sales and managed IT solutions.
- **Service contracts analytics:** expiring and expired contracts by week, contract value and life-cycle status. Our renewals view should show the same "expiring this week, next week, in two weeks" buckets.
- **Quality:** inspection lots, inspection plans with operations and characteristics, results recording (single and multiple results), defects with codes, code groups and categories, a problem-solving process and quality tasks. It's useful for Conformity Advisory and any testing work.
- **Change management (EHS):** change requests with type, status, up to five user statuses, digital signature status, emergency flag, impact, approval, execution and reversal dates, and a related-objects list, plus activities with due dates and responsible people. This is a generic **management of change** pattern for the controls and audit module.
- **International trade compliance:**
  - Licences: regulation, type, number, validity, amount and quantity limits with depreciation, product, commodity code and country.
  - Compliance documents: blocking status, embargo, legal-control and watch-list screening, licence assignment.
  - Embargoed countries.

  This shapes the trade compliance module added earlier.
- **Planning:**
  - MRP change requests, alerts, capacity evaluation by work centre, planned-order conversion.
  - Demand-driven replenishment: buffer levels, below-reorder and below-safety-stock indicators.

  It's reference for the manufacturing phase.
- **Logistics:** process-flow objects that link delivery ↔ sales document ↔ billing ↔ freight order ↔ returns; barcode parsing rules and scanning settings; JIT calls. Two ideas to take: a **document flow** view on every document, and barcode settings as configuration.
- **Inventory analytics:** dead stock, inventory turnover (with supplier view), overdue goods receipt blocked or in transit, cycle-counting KPIs, and stock subscriptions that alert on stock levels.
- **Master data:**
  - The business partner has many sub-objects: contact persons with their own address, phone, mobile, email and website; relationships with time dependency; customer and supplier extensions by company code, sales area or purchasing organisation; dunning and withholding tax.
  - Governance: change requests, data quality rules and scores, consolidation and mass processing.
- **Technology and extensibility:**
  - Custom CDS views (data sources, joins, filters, elements) and custom business objects.
  - Business event logs, data migration with validation messages and audit, the application job catalogue, templates and run logs.
  - Read-access logging and attachment configuration.

  These are the equivalents of our Studio, event outbox, data import, scheduler and audit. Two to copy: **read-access logging** for sensitive fields (useful for PDPL) and **job templates with run history**.
- **HR (on S/4):** HCM processes and steps, the org chart, and course bookings. The rest of HR runs in SuccessFactors.

### Alsoliman's custom developments (what standard SAP did not cover)

| Custom transaction | Purpose (from the app name) | Lesson for Algonova |
| --- | --- | --- |
| Material, budget and activity uploaders | Bulk upload of materials, budgets and activities | Every master and plan needs a template upload with validation; build it into the import framework |
| Rental object upload, release and change | Bulk creation and release of real-estate units | Real estate needs bulk unit onboarding with a release (approval) step |
| Bank statement | Local bank statement handling | Bank formats of Saudi banks must be configurable |
| MM form | Procurement print form | Print templates per document, editable by the company |
| Create correspondence (custom page), tendering, document management, billing plans | Pages added to the launchpad | Correspondence, tendering and document links are everyday needs and belong in the core and modules |
| Copies of standard sales transactions in a custom catalogue | Sales screens arranged for their users | Role menus must be easy to rearrange per company |

## 3. Changes to make in our plan (recorded, not built)

1. **Workflow engine (phase 03):**
   - ad-hoc workflows
   - scenario versions with upgrade
   - simulation on a real record
   - pre-delivered read-only workflows
   - resolving team functions
   - the inbox task model (claim, release, forward, decide with reasons, substitution, resubmit)
2. **Core:**
   - a document-flow view for every document
   - read-access logging for sensitive fields
   - job templates with run history
   - generic locks with reason and validity
   - an upload template with validation for every master and plan
3. **Projects module:** commercial project fields (stage, three risks, key dates, billing plan per project, aged debt), project versions and milestone versions.
4. **Receivables:** installment plans and clarification cases.
5. **Renewals and service contracts:** expiry buckets by week.
6. **Property management:** bulk unit onboarding with a release step.
7. **Controls and audit:** a generic management-of-change request with user statuses, signature and dates.

These items are not yet in the module catalogue or the architecture. They will go into the phase prompts when each phase is written.
