# <Module name> — <الاسم بالعربية>

| | |
| --- | --- |
| **Group** | (from `docs/module-catalogue.csv`) |
| **Phase** | |
| **Status** | Draft / In review / Approved for build |
| **Owner decisions needed** | (list, each with a recommendation) |

## 1. Purpose and scope
What the module does in two or three sentences. **In scope** and **out of scope** lists. Which modules it depends on and which depend on it.

## 2. Where each part came from
The added value is recorded here. Each row is one capability.

| Capability | Triosuite | SAP S/4HANA | ERP4 | Algonova repos | **Our decision** | **Why, and what we improved** |
| --- | --- | --- | --- | --- | --- | --- |
| | what it has (table or procedure) | what it has (app or object) | pattern | Tracker / EI / … | Adopt · Adapt · Improve · New · Leave | |

Summary line: *N capabilities: x adopted, y adapted, z improved, w new, v left out.*

## 3. Business processes
For each process: trigger, steps, who does each step, statuses, and the outcome. Add a flow diagram (Mermaid) for the main process. Note Saudi specifics.

## 4. Data model
For each object: its purpose, then a table with field (en / ar), type, required, rules and source. Show statuses and their transitions, links to other modules, and which fields are fill-once or editable after approval. Standard columns (id, company, audit, active, source, external id, version) are implied.

## 5. Rules and calculations
Validations, defaults, computations, posting rules (accounts come from posting profiles), dimensions, currency handling, and dated configuration.

## 6. Approvals and events
- The workflow scenarios the module ships: document type, the start-condition fields offered, step templates and pre-delivered workflows.
- The events it publishes and listens to.

## 7. Screens, reports and KPIs
- **Screens by type:** overview, list, object page, worklist, monitor, job, upload. List the main fields and actions for each.
- **Print outputs.**
- **KPIs**, with formulas, for the analytics engine.

## 8. Permissions
The roles that use the module and what each may see and do. Note any field-level restrictions.

## 9. Data migration and import
Upload templates for each master object. The mapping from Triosuite, the Tracker and Zoho where relevant.

## 10. Acceptance checks
The concrete checks a build session must pass, including the RLS cross-company test and the tests of the main process.

## 11. Open questions
