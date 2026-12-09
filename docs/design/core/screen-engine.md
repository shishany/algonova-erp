# Screen engine — محرك الشاشات

| | |
| --- | --- |
| **Layer** | Core service (`core/metadata`) |
| **Phase** | 03 (Engine); the definition types and the renderer for the shell start in 02 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005) |
| **Replaces in architecture** | §5 "The metadata engine" becomes a summary pointing here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0005) |

## 1. Purpose and scope

Screens in Algonova ERP are described, not hand-coded. A module declares its entities, fields, screens, rules, buttons and value lists as typed definitions. The web back office, the portals and the mobile app render those definitions. Each company can then adjust them within limits (extra fields, labels, rules, views and workspaces) without a developer and without changing the system definitions.

**In scope**
- Entities and fields: types, labels, defaults, value lists, links to other entities.
- Screens: page types and view types, sections, columns, filters, related lists.
- Field actions and save rules, written in one safe expression language.
- Buttons that run commands, open screens, print or call integrations.
- Role workspaces with pages (navigation).
- Saved views (personal and shared).
- The company layer: custom fields and other adjustments, governed as versioned change sets.
- The resolver that merges system layer, company layer, user preferences and permissions into what a person sees.

**Out of scope**
- Approvals: see `workflow-engine.md`. A screen only names its scenario.
- Numbering, audit and document flow: see their own specifications.
- Print templates and report definitions (reporting service, later specification).
- KPI dashboards (analytics service).
- Bespoke screens such as the point of sale or a call console. They are custom React, but they still use the same entities, commands and permissions.

**Depends on:**
- the kernel (commands, events, audit)
- identity (`security-and-roles.md`)
- i18n (labels in Arabic and English)
- `data-model-conventions.md`

**Used by:** every module with screens, and the web, portal and mobile apps.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/screen-engine.md`).

## 3. Concepts

```mermaid
flowchart LR
  SYS[System layer<br/>definitions in code, per module] --> R[Resolver]
  CO[Company layer<br/>published change sets] --> R
  USR[User layer<br/>saved views, column layout] --> R
  PERM[Permissions<br/>role, row scope, field rights] --> R
  R --> D[Resolved screen<br/>for this person, company, language]
  D --> WEB[Web]
  D --> POR[Portal]
  D --> MOB[Mobile]
  D --> API[API: same rules on save]
```

- **Entity:** a business object stored in one table of one module, for example `sales.order` or `masterdata.party`. It declares its fields, its label (singular and plural, in both languages), its status field, its numbering series and its workflow scenario.
- **Field:** one attribute of an entity. It has a type (§5.2), labels, help text, a default, whether it is required, read-only or locked once filled, a value list or a link to another entity, and a classification (normal, personal, sensitive).
- **Screen:** a page that shows an entity. It has a **page type** (§3.1) and offers one or more **view types**, with sections, columns, filters, sort order, related lists and buttons.
- **Field action:** what happens when a field changes: set, clear or compute another field, show or hide, require, make read-only, warn, or reject.
- **Rule:** a condition checked when a record is saved, submitted or moved to a status. It has a bilingual message and a severity (error or warning). It may require an attachment or a note.
- **Button:** an action on a screen. It runs a command the module declares, opens another screen with values filled in, prints a template, starts an integration, or submits for approval.
- **Value list:** a bilingual list of codes, either system-owned (statuses) or company-owned (industries, reasons). Companies may add values to the lists the module marks as extendable.
- **Workspace and page:** the navigation. A role has a workspace; a workspace has pages (for example, *Receivables*: Overview, Customers, Invoices, Receipts, Periodic tasks); a page holds screens, cards and links.
- **Saved view:** a named set of filters, columns, sort and grouping, personal or shared with a role.

### 3.1 Page types and view types

| Page type | Arabic | Use |
| --- | --- | --- |
| Overview | نظرة عامة | Cards with KPIs and short lists for a role |
| List | قائمة | Find and work with many records; filters, saved views, bulk actions, export |
| Object | صفحة السجل | One record: header, sections, lines, related lists, history, flow, approvals |
| Worklist | قائمة عملي | "My …": items waiting for me, with quick actions |
| Monitor | مراقبة | Exceptions across documents (overdue, failed, blocked) |
| Job | مهمة مجدولة | Schedule a periodic run and read its run log |
| Upload | رفع البيانات | Bulk import from a template, with a dry run and an error report |

**Group context (ADR-0010).** Every page declares `group_capable` (default false). The top bar offers the companies **and** the Group (`consolidation.md` §7.1). A page that is `group_capable` renders for the Group from group read models only (aggregates per company, account or KPI, and period, never documents; `security-and-roles.md` group permissions). A page that is not capable asks the person to choose a company. The resolver (§4.1) takes `scope: company | group` as part of its cache key, and removes every document-level screen, button and link from a Group render.

**Overview pages and the design language (ADR-0010, `finance-workspace.md` §7.1).**
- The *Overview* page type is a **workspace grid** of four card kinds (KPI, list, chart, action) on the card shell of `packages/ui`. A card definition declares at most one action and a peek (the top rows behind it, opened in place).
- A KPI card shows its value, a trend line and a signed **delta** against the stated comparison. Whether up is good is a property of the KPI; the colour follows good or bad, never up or down, and an arrow and a sign accompany the colour.
- A **status** column renders as an inline chip that is also a one-click filter on the table.
- Buttons use the Algonova variants: pill primary (one per area), soft, next best action (gold, at most one per page), quiet, split create, and danger (solid only in the confirmation step). Labels are verb-first.
- Every card and page has loading, empty, stale and error states. Labels are plain and warm; terms sit in tooltips.
- A **click budget** is part of a page's definition (any KPI's records in two clicks, common tasks in three) and is checked by a test.

A list page can show its records in any view type the entity allows: **table**, **tree**, **board** (by status or another field), **calendar**, **timeline (Gantt)**, **map** or **pivot**.

## 4. Business processes

### 4.1 A person opens a screen

1. The shell asks the resolver for the screen, for the current company, role set and language.
2. The resolver starts from the system definition, applies the company's published change set, then applies the person's saved view.
3. Permissions are applied last. Screens the person may not open are not offered. Fields the person may not see are removed from the definition **and** from the data the API returns. Read-only fields are marked read-only.
4. The resolved definition is cached by company, change-set version, permission profile and language.

### 4.2 A person saves a record

1. Field actions run in the client as the person types, for speed. They run again on the server.
2. On save, the client calls the entity's command. The command validates with the Zod schema generated from the resolved definition (types, required fields, custom fields), then runs the rules for the "save" moment.
3. Errors stop the save and return every failing rule with its message in the person's language. Warnings return with the saved record. A warning that the screen marks "must acknowledge" needs a tick before saving.
4. The command writes, audits and publishes its event (kernel).

The server never trusts the client: a save that skips the client still meets every rule.

### 4.3 A company changes its screens

```mermaid
flowchart LR
  A[Draft change set] --> B[Validate]
  B --> C[Preview on real records]
  C --> D[Submit for approval<br/>scenario 'Screen change']
  D --> E[Publish → new version]
  E --> F[Roll back = publish an earlier version]
```

1. A user with authority over the entity (§8) opens the screen designer and creates a draft **change set**. It is a list of changes: add a custom field, relabel a field, hide a field that is not required, reorder sections, add a rule, a field action, a value or a saved view for a role, or rearrange a workspace.
2. **Validate:**
   - every expression parses and uses only fields that exist
   - every new label exists in Arabic and in English
   - no system element is removed or weakened (§6)
   - names do not collide
3. **Preview:** the designer shows the changed screen on real records the user chooses, in both languages and both directions, and lists which existing records would now fail a new rule.
4. **Approve:** the change set is a document of the workflow scenario "Screen change". The approval is bound to the change set's hash. Any later edit needs a new approval.
5. **Publish:** a new immutable version of the company layer goes live for new requests. Records already saved are not re-validated, but they meet the new rules the next time they are saved.
6. **Roll back** by publishing an earlier version. Custom fields are never dropped: a removed custom field is archived, and its values stay readable in history and export.

AI agents may draft a change set. Only a person may submit it.

## 5. Definitions and data model

### 5.1 Where definitions live

| Layer | Stored in | Changed by |
| --- | --- | --- |
| System | Each module's `metadata/` folder in the repository, as typed TypeScript, synced into the `meta` schema at deploy | Pull requests, reviewed like code |
| Company | `meta` schema rows per company, as versioned change sets | The company, through §4.3 |
| User | `meta.saved_view`, `meta.user_layout` | The person (or shared by someone with authority) |

A module declares a screen like this (shape, not final syntax):

```ts
defineEntity({
  key: 'sales.order',
  label: { en: 'Sales order', ar: 'أمر بيع' },
  plural: { en: 'Sales orders', ar: 'أوامر البيع' },
  numbering: 'sales.order',
  scenario: 'sales.order.approval',
  statusField: 'status',
  extendable: true,               // companies may add custom fields
  fields: {
    party_id:      { type: 'link', to: 'masterdata.party', required: true, lockOnceFilled: true },
    order_date:    { type: 'date', default: 'today()' },
    currency:      { type: 'currency', default: 'party.currency' },
    net_amount:    { type: 'money', currencyField: 'currency', readOnly: true, compute: 'sum(lines.net_amount)' },
    delivery_date: { type: 'date' },
  },
  rules: [
    { on: 'submit', when: 'delivery_date < order_date', severity: 'error',
      message: { en: 'Delivery cannot be before the order date', ar: 'لا يمكن أن يسبق التسليم تاريخ الأمر' } },
  ],
  buttons: [{ key: 'confirm', command: 'sales.order.confirm', when: "status = 'approved'" }],
});
```

### 5.2 Field types

| Type | Stored as | Notes |
| --- | --- | --- |
| text, long text, rich text | `text` | Max length; rich text sanitised |
| bilingual text | two columns `_en`, `_ar` | Both required where the field is required |
| integer | `integer` / `bigint` | |
| decimal, quantity | `numeric` | Quantity names its unit field |
| money | `numeric` + currency field | Never a float; precision from the currency |
| percent | `numeric` | Shown with %, stored as the percentage (15 = 15%) |
| date, date-time, time | `date`, `timestamptz`, `time` | Dates are business dates in Riyadh time; Hijri shown alongside where the screen asks |
| yes/no | `boolean` | |
| choice | `text` code + value list | Labels come from the value list |
| multi-choice | `text[]` | |
| link | `uuid` with a same-company key | Opens the linked record; search on the linked entity's search fields |
| currency, country, unit | code | Global reference lists |
| email, phone, URL | `text` | Validated; phone in international format |
| national address | structured fields | Building number, street, district, city, postal code, additional number, short address |
| attachment, image | reference to collaboration storage | |
| lines | child entity | Lines are an entity with their own fields |

### 5.3 Custom fields

- A company may add custom fields to any entity the module marks `extendable`.
- Custom fields are stored in one `custom jsonb` column on the table, keyed by the field's code. There is no schema change at run time, so RLS and migrations are unaffected.
- The Zod schema for the command is generated from the resolved definition, so custom fields are typed and validated on the server like system fields.
- A custom field marked "searchable" or "used in filters" gets an index created by a governed background job.
- Custom fields appear everywhere a system field does: list columns, forms, filters, saved views, import templates, the API (under `custom`), print templates and the audit history.
- Codes start with `x_` so they can never clash with a future system field.

### 5.4 The expression language

Conditions, computed values and defaults are written in one small expression language. It is parsed into a tree, type-checked against the entity, and evaluated the same way in the browser (preview) and on the server (authoritative). There is no SQL and no access to other companies or other modules' tables.

- **Values:** fields of the record, fields of its lines (`lines.qty`), fields of a linked record one step away (`party.credit_limit`), the current user and company (`user.department`, `company.currency`), and `today()` in Riyadh time.
- **Operators:** `= != < <= > >=`, `and`, `or`, `not`, `in`, `between`, `is empty`, `+ - * /` on exact decimals.
- **Functions:** `sum`, `count`, `min`, `max` over lines; `round(x, n)`; `if(c, a, b)`; `days_between`, `add_days`, `business_days_between` (company calendar); `year`, `month`; `concat`; `config('vat.standard_rate', order_date)` (dated configuration).
- **Money:** amounts in different currencies cannot be added. A comparison against a fixed amount names its currency, as in the workflow engine.
- **Empty values:** any comparison with an empty value is false, except `is empty`.

### 5.5 `meta` schema

| Object | Key fields | Notes |
| --- | --- | --- |
| **entity** | key, module, table, label (en/ar, singular and plural), status_field, numbering_series, scenario, extendable, search_fields | System layer; global |
| **field** | entity, code, type, labels and help (en/ar), required, read_only, lock_once_filled, default_expr, value_list, link_to, classification (normal, personal, sensitive), is_custom, archived | System rows are global; custom rows belong to a company |
| **value_list** / **value** | key, extendable; code, label_en, label_ar, order, active | System values global; company values per company |
| **screen** | key, entity, page_type, view_types, sections (json), columns (json), filters (json), related (json), buttons (json) | |
| **field_action** | entity, field, when_expr, action (set, clear, compute, show, hide, require, read_only, warn, reject), target, value_expr, message (en/ar), order | |
| **rule** | entity, moment (save, submit, status change to X), when_expr, severity, message (en/ar), require_attachment, require_note, order | |
| **workspace** / **page** | role, pages, page content (screens, cards, links), order, group_capable, click_budget | Delivered per role; rearranged per company. Cards carry kind, action, peek and comparison |
| **change_set** | company, status (draft, in approval, published, superseded), changes (json), hash, submitted_by, approved_by | One draft at a time per company and entity |
| **layer_version** | company, version_no, change_set, published_at/by | Immutable; the resolver reads the latest |
| **saved_view** | entity, owner (user) or shared role, name (en/ar), filters, columns, sort, grouping, view type, is_default | Never changes what a person may see |

All company rows carry the standard columns and RLS on `company_id` (`data-model-conventions.md`). System definitions are global and read-only to companies.

## 6. Rules

1. **The company layer can add and narrow, never remove or loosen.** It may:
   - add custom fields, rules, field actions, buttons (calling declared commands only), values, views and pages
   - relabel any field and change help text
   - hide a field that is neither required nor used by a rule, a workflow condition or a print template
   - make an optional field required, or a field read-only
   - set or change a default

   It may **not** delete a system field, change a field's type, make a required field optional, remove or weaken a system rule, or call a command the module did not declare.
2. **Labels:** every label, message and value exists in both Arabic and English before publishing.
3. **Server authority:** rules and field actions always run in the command. The client copy is a convenience.
4. **Security first:** layouts and saved views only arrange what the permissions already allow (`security-and-roles.md`).
5. **Locked once filled:** a field marked `lockOnceFilled` can be filled once. After that, a change needs a change request approved through the workflow engine. The history shows the request (`audit-and-history.md`).
6. **Workflow-managed fields:** the status field and any field the current workflow step does not make editable are read-only while an approval runs.
7. **Performance budget:** a resolved screen is served from cache. A field action may read at most one linked record. Aggregates run over the record's own lines only.

## 7. Events

- `meta.change_set.submitted`, `meta.change_set.published`, `meta.change_set.rolled_back`
- `meta.custom_field.added`, `meta.custom_field.archived`

The import service and the API documentation listen to these so that templates and the typed SDK show custom fields.

## 8. Screens and authority

**Screens**
- Screen designer: form view of the change set, a live preview in both directions, the validation report and the "records that would fail" list.
- Custom fields manager per entity.
- Value lists.
- Workspaces and pages per role.
- Change-set history per company, with compare and roll back.

**Who may change what**

| Role | May change |
| --- | --- |
| Platform owner (Algonova) | System definitions, through the repository |
| Company administrator | The company layer of every entity, within §6 |
| Process owner | The company layer of the entities their role owns |
| Any user | Their own saved views and column layout |
| AI agent | Drafts only |

## 9. Migration and parity

- System definitions are written module by module as each module is built.
- **Coverage test (phase 03):** the legacy screen library kept in the research repository is loaded as fixtures. The test checks that:
  - every field type and control maps to a type in §5.2
  - every field action and rule written as a simple comparison is expressible in §5.4
  
  The report lists the ones that were free-form queries and need a manual rewrite.
- The legacy label dictionary is a source for Arabic and English labels after review, not a copy.

## 10. Acceptance checks for phase 03

1. One sample screen ("Purchase request") runs entirely from definitions: list, object page and board view, with a rule, a field action, a button and numbering.
2. A custom field is added through an approved change set. It then appears in the form, list, filter, import template, API and history, and it is validated on the server.
3. A save that bypasses the client still fails every server rule.
4. A change set that tries to delete a system field, loosen a required field or add a label in one language only is rejected by validation.
5. Rolling back to an earlier version restores the earlier screen. The archived custom field's values are still in history.
6. A hidden sensitive field is absent from the API response for a role without the field right.
7. Every screen of the sample is checked in Arabic (right to left) and English (left to right).
8. RLS: company B cannot see company A's change sets, custom fields, values or saved views.
9. A page that is not `group_capable` asks for a company when the Group is chosen; a `group_capable` page renders from group read models only and offers no document-level action.
10. An overview page of the sample renders as a workspace grid with a KPI card (value, trend, signed delta whose colour follows good or bad), a status chip that filters the table, and one action per card.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Custom field storage:** one `custom jsonb` column per extendable table (recommended: no run-time schema change, RLS untouched), rather than real columns added by a migration job.
2. **Who approves a screen change:** the company administrator, or the process owner for their own entities, like workflow changes (recommended, for consistency).
3. **Page types and view types** in §3.1 as the fixed catalogue for phase 03, with map and pivot views delivered in phase 08 (recommended).

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied at the start of phase 03: the Group context (`group_capable`, the Group choice in the top bar, `scope` in the resolver cache key) and the design-language reach (workspace grid, card kinds, KPI delta, status chip, button variants, click budget) in §3.1, §5.5 and §10. The `packages/ui` components themselves are built in the phase 05 session; phase 03 builds the definition fields and the resolver rules, and renders overview pages with the components that exist.
