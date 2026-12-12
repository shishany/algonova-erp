# Organisation — الهيكل التنظيمي

| | |
| --- | --- |
| **Group** | Master data (`docs/module-catalogue.csv` #24, with the company details of #2 and the dimension catalogue of #26) |
| **Schema** | `org`; companies and branches stay in `core` (phase 02) |
| **Phase** | 04 (Master data and Algonova operations); company and branch basics in 02 |
| **Status** | Reviewed by the owner; decisions taken (see the last section, ADR-0007 and ADR-0008) |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0007). Changed 9 Dec 2026: departments are created by HR and drive cost centres (§3.4, ADR-0008) |

## 1. Purpose and scope

This module describes how each company is organised and gives every other module the units it analyses by: branches, departments, cost centres, business lines, sites and warehouses, and projects. Each of these is a **dimension**: a value that a document line can carry so that costs and revenue can be reported by it.

**In scope**
- Company details beyond the phase 02 basics: identifiers, national address, dated legal names, fiscal calendar, working calendar.
- Branches: address, location, attendance radius.
- Departments: a tree with a manager, created by HR. Each department drives its cost centre (§3.4).
- Cost centres: created automatically from departments or added by finance; dated, with a responsible person, a finance confirmation and budget roll-up groups.
- The cost centre of each person's costs: the department's by default, with optional splits.
- Business lines: the lines of business a company reports by.
- Sites and warehouses (the record only; storage locations and bins are inventory's).
- Projects as a dimension: a light project record that later modules extend.
- The dimension catalogue: which dimension types exist, where their values come from, and their default derivation.

**Out of scope**
- Positions, grades, job descriptions and headcount: HR (phase 07).
- Dimension sets on journal lines, required-dimension rules per account and allocations: finance (phase 05).
- Ledger periods (opening and closing): finance (phase 05). This module holds the fiscal calendar they are cut from.
- Project plans, tasks, budgets and billing: the project module (phase 08).
- Storage locations, bins and stock: inventory (phase 06).

**Depends on:** the core (`core.company`, `core.branch`, memberships and row scopes), `parties.md` (managers and responsible people are employee parties; project customers are parties).

**Used by:** every module that records documents (dimensions on lines), security (row scopes by branch and department), notifications and the workflow engine (working calendar, managers for approval steps), finance (05), inventory (06), HR (07), projects (08).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Company | شركة | The legal entity (phase 02). It owns its data and has one base currency |
| Group | مجموعة | Companies that share a parent company. Its reporting settings live in consolidation (`consol.group_setting`) |
| Branch | فرع | A place where a company operates. A row scope and a dimension |
| Department | إدارة | A unit of the company's structure, in a tree, with a manager. Created by HR |
| Cost centre | مركز تكلفة | A unit that collects costs and is responsible for them. Dated. Usually created from a department; finance may add others |
| Cost centre mode | طريقة ربط مراكز التكلفة | Company setting: *one cost centre per department, automatic* (default) or *map to existing cost centres* |
| Finance confirmation | اعتماد المالية | Finance's check of a cost centre's finance side: category, budget roll-up, ready for postings |
| Business line | خط أعمال | A line of business the company reports revenue and margin by |
| Site / warehouse | موقع / مستودع | A physical place that holds goods. A warehouse belongs to a site |
| Project (dimension) | مشروع | A unit of work for a customer or for the company, with a code, dates and status |
| Dimension | بُعد تحليلي | A type of analysis value carried on document lines: branch, department, cost centre, business line, project, warehouse, employee, product, party, asset |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/organisation.md`).

## 3. Business processes

### 3.1 Setting up a company

Phase 02 creates the company with its names, base currency, time zone and parent. This module completes it:
1. Identifiers: CR number, VAT number, unified number, with their certificates as attachments. Locked once filled; changes by change request (as for parties).
2. National address (same structure as `parties.md` §4.4), phone, email and website.
3. **Dated legal names**: a new legal name gets a valid-from date; documents print the name valid on their date.
4. Fiscal calendar (§3.6) and working calendar (§3.7).
5. Logo and letterhead references for print templates (reporting service).
6. The company's own party: each company is also an organisation party in its own data, so that intercompany documents (one group company selling to another) use the normal party commands. The link is created automatically.

**The group (ADR-0010).** The parent link on the company is all this module holds. What the group reports in (the reporting currency, rate types and tolerance, dated) is `consol.group_setting`, and which companies are consolidated is the consolidation perimeter (`consolidation.md` §5); neither is repeated here. The **company switcher** lists the person's companies and, when they hold the group permission (`security-and-roles.md` §3), one more choice: *Group — all companies*. Changing a company's parent changes who is in the group, so it is a structure change that needs approval and is audited.

### 3.2 Branches

A company administrator adds a branch: names, national address, location on the map, attendance radius in metres (used by the attendance app in phase 07), phone, time zone (Riyadh by default) and whether it is the main branch. One main branch per company. A branch is deactivated, never deleted; it stays on old documents.

### 3.3 Departments

1. Departments are created and changed by **HR** (the HR user role; in phase 04, before the HR module, the company administrator holds it). The structure is a tree: each department has a parent (none for the top), a manager (an employee party), its cost centre (§3.4) and a default branch.
2. Moving a department to another parent, renaming, merging or closing it, or changing its manager takes effect from a **valid-from date**; the history is kept, so approvals and reports on a past date use the structure of that date.
3. A department with active members (employee parties in it) or open documents cannot be deactivated until they move.
4. The workflow engine's "manager of the requester" and "manager of the department" step resolvers read this tree on the date of the step.

### 3.4 Departments drive cost centres

Owner change, 9 Dec 2026 (ADR-0008). HR owns the structure; finance owns the finance side of the cost centres.

```mermaid
flowchart LR
  HR[HR creates or changes<br/>a department] --> M{Company cost centre mode}
  M -- automatic, default --> A[Cost centre created or changed<br/>same name, manager, date]
  M -- map to existing --> P[Finance maps the department<br/>to one or more cost centres]
  A --> U[Unconfirmed:<br/>accepts costs, flagged]
  U --> F[Finance confirms: category,<br/>budget roll-up, ready for postings]
  P --> F
```

1. **Cost centre mode.** A company setting chooses how departments and cost centres relate: *one cost centre per department, automatic* (the default) or *map to existing cost centres*. The setting is dated; changing it applies from its date and never rewrites existing cost centres or their history.
2. **Automatic creation.** In automatic mode, creating a department creates its cost centre in the same command: same code and names (both languages), the department's manager as the responsible person, and the department's valid-from date. Its place in the cost centre tree mirrors the department tree (its parent is the parent department's cost centre).
3. **Changes carry over on the same date.** A department's rename, manager change, move to another parent, merge or closure is applied to its cost centre with the same valid-from date, as a new dated period; the history of both is kept.
   - **Rename:** the cost centre's names change from the same date; its code stays.
   - **Move:** the cost centre moves under the new parent department's cost centre from the same date.
   - **Merge** (department A into B): from the merge date A's cost centre is closed (valid-to the day before) and A's people and defaults move to B's cost centre; documents dated before the merge keep A's.
   - **Closure:** the cost centre's valid-to is the day before the department's closure date.
4. **Finance confirms the finance side.** A cost centre created from a department starts **unconfirmed**. Finance confirms its category (operations, sales, administration, support, project), its budget roll-up group and that it is ready for postings. Until then it **accepts costs** so work is never blocked, but every line that uses it is **flagged**, and it appears on finance's *Cost centres to confirm* worklist and in the month-end checks (phase 05). A change carried over from HR (rename, move, merge, closure) needs no new confirmation; a change finance owns (category, roll-up group) is finance's own dated change.
5. **Cost centres that are not departments.** Finance can add cost centres of its own (for example a shared-services pool, a vehicle fleet or a client project pool). They are confirmed when finance creates them and are never changed by HR.
6. **Mapping.** Finance can map several departments to one cost centre (in either mode) and can split one department over several cost centres by percentage, from a date. In *map to existing* mode, a new department has no cost centre until finance maps it; until then its lines carry no cost centre, are flagged, and the department shows on the *Departments without a cost centre* worklist.
7. **People's costs.** A person's costs (expenses, time, and payroll from phase 07) default to their department's cost centre on the date of the cost, or to the department's mapped split. An optional **personal split** (for example 60% to one cost centre and 40% to another, from a date) overrides the default; splits total 100%.
8. A cost centre has a code, names, a category, a responsible person, a budget roll-up group, its origin (department or finance), its confirmation state and a **validity period**. Every change creates a new dated period of the same cost centre rather than overwriting it.
9. A cost centre past its valid-to date cannot be used on new documents; it stays on old ones.

### 3.5 Business lines, sites, warehouses and projects

- **Business line:** code, names, manager, and whether revenue must carry it. Algonova's current lines (managed IT, conformity advisory, technology resale, and so on) are its first values.
- **Site:** a physical place (address, branch). **Warehouse:** belongs to a site; type (main, transit, consignment at a customer, service van), the responsible person and, for consignment, the customer party. Inventory adds storage locations and bins in phase 06.
- **Project (dimension):** code from a numbering series, names, customer (party, optional for internal projects), business line, manager, start and end dates, status (planned, active, on hold, closed), and the department that owns it. Operations modules in phase 04 (jobs and agreements) and the project module in phase 08 extend it through commands; they never create a second project table.

### 3.6 Fiscal calendar

1. Each company has a fiscal calendar: the first month of the fiscal year (January by default) and the period pattern (12 monthly periods by default; 13 periods or quarters as options).
2. Fiscal years are generated from it a year ahead by a job. Finance (phase 05) opens and closes periods; this module never posts.
3. Changing the first month applies only to fiscal years that have not started and have no documents.

### 3.7 Working calendar

1. The working week (Sunday to Thursday by default for Saudi companies) and daily hours per company, with an optional override per branch.
2. Public holidays per country as dated lists (Eid al-Fitr, Eid al-Adha, Founding Day, National Day for Saudi Arabia), with their source. Holidays that follow the Hijri calendar are entered per year when announced; the platform proposes them from the Hijri date and a person confirms.
3. Services that count **working days** (workflow SLAs, notification offsets, payment due dates in "working days", the daily digest) call `org.working_days(company, branch, from, to)`.

### 3.8 Default dimensions

When a document line is created, the platform proposes dimension values in this order, and the user may change them within their rights:
1. values given by the source document (a project's lines carry the project, its business line and customer)
2. the product's defaults (business line of its category)
3. the warehouse's site and branch
4. the person's department and branch, and the person's cost centre (§3.4 rule 7: the department's cost centre, its mapped split, or the person's own split)
5. the document header's values

Which dimensions are required on which lines is finance's rule set (phase 05). In phase 04 the operations modules carry branch, department, business line and project on their documents.

## 4. Data model

All tables in `org` are company data with the standard columns; extendable ones carry `custom`.

### 4.1 Company details (extending `core.company`)

| Object | Key fields | Notes |
| --- | --- | --- |
| **company_identifier** (`core`) | company, type (cr, vat, unified_700, municipal_licence, chamber), number, issued_on, expires_on, attachment | Locked once filled. The certificate, its expiry, renewals and reminders are kept by company legal documents (`company-legal-documents.md`); `issued_on` and `expires_on` show its current term |
| **company_name** (`core`) | company, legal_name_en/ar, trade_name_en/ar, valid_from, valid_to | Dated; never overwritten |
| **company_address** (`core`) | company, national address fields (as `parties.md` §4.4), valid_from | |
| `core.company` columns added | default language, logo, fiscal calendar ref, working calendar ref, own party | |

### 4.2 org schema

| Object | Key fields | Notes |
| --- | --- | --- |
| **branch_detail** | branch (→ `core.branch`), address, location (lat, long), attendance_radius_m, phone, email, working_calendar override | One per branch |
| **department** | code, name_en/ar, parent, manager (→ party, employee role), default_branch | Tree; no loops. Created and changed by HR |
| **department_period** | department, parent, manager, names, valid_from, valid_to, change_kind (create, rename, move, manager, merge, close), merged_into | Dated history of the structure; the current row mirrors the department |
| **cost_centre_setting** | mode (automatic_per_department, map_to_existing), valid_from | Per company; default automatic |
| **cost_centre** | code, name_en/ar, parent, origin (department, finance), department (automatic origin), category, roll_up_group, responsible (→ party), confirmation (unconfirmed, confirmed), confirmed_by, confirmed_at, ready_for_postings, valid_from, valid_to | Periods of one code never overlap; automatic ones follow their department |
| **cost_centre_group** | code, name_en/ar, parent | Budget roll-up and reporting hierarchy, owned by finance |
| **department_cost_centre** | department, cost_centre, share_pct, valid_from, valid_to | Mapping: several departments to one, or one department split over several; shares total 100% per date. In automatic mode one row of 100% is kept by the platform |
| **person_cost_split** | party (employee role), cost_centre, share_pct, valid_from, valid_to | Optional override of the department's cost centre for one person; shares total 100% per date |
| **business_line** | code, name_en/ar, manager, revenue_requires (bool) | |
| **site** | code, name_en/ar, branch, address | |
| **warehouse** | code, name_en/ar, site, kind (main, transit, consignment, van), responsible, customer (consignment) | Inventory references it from phase 06 |
| **project** | code, name_en/ar, customer (→ party), business_line, department, manager, start_date, end_date, status, internal (bool), parent project | Light record; extended by later modules |
| **fiscal_calendar** | first_month, pattern (monthly, thirteen, quarterly) | Per company |
| **fiscal_year** | calendar, year_label, start_date, end_date, periods (generated) | Generated by a job; finance sets period states |
| **working_calendar** | week (json: day → working, hours), valid_from | Per company, optional per branch |
| **holiday** | country, date, name_en/ar, hijri_date, source_ref, confirmed_by | Dated configuration per country; companies may add company days off |
| **dimension_type** | key (branch, department, cost_centre, business_line, project, warehouse, employee, product, party, asset), name_en/ar, source entity, active per company, order | Global list of types; a company switches types on or off |

### 4.3 Links to other modules

| From | To | How |
| --- | --- | --- |
| Document headers and lines | branch, department, cost_centre, business_line, project, warehouse | Same-company keys; validity checked on the document date |
| Membership row scopes (security) | branches, departments (with sub-departments), business lines | Security spec §3.2 (*Business lines* added by ADR-0008) |
| Workflow step resolvers | department.manager on the step date | Through `org.manager_of(department, date)` |
| Expenses (phase 04), time, payroll (phase 07) | cost centre of a person's cost | Through `org.cost_centres_of(person, date)` (department mapping or personal split, with shares) |
| Finance dimension sets (phase 05) | dimension_type and values | Finance owns the set; values come from here |
| HR positions (phase 07) | department | HR owns positions |
| Project module (phase 08), jobs and agreements (phase 04) | project | Extend through `org.project.*` commands |

## 5. Rules and calculations

1. **Dated structure.** Department moves, manager changes, merges, closures and cost-centre changes are dated; every lookup takes a date (`as_of`) and returns the structure valid on it. Reports and approvals for a past date use the past structure.
2. **No loops, limited depth.** Department and cost-centre group trees reject loops; depth up to 10.
3. **Validity on use.** A document cannot use a cost centre, project or department that is not valid and active on its document date.
4. **One main branch** per company; at least one active branch.
5. **Deactivation guards.** A unit with active members, open documents or active children cannot be deactivated.
6. **Fiscal years** never overlap and leave no gap; a fiscal year with documents cannot be regenerated.
7. **Working days** count from the working calendar valid on each day, excluding confirmed holidays of the company's country and the company's own days off. Dates are Riyadh business dates unless the branch has another time zone.
8. **Codes** are unique per company and type; project codes come from a numbering series.
9. **Company identifiers** follow the same lock-once-filled and change-request rule as party identifiers.
10. **Departments drive cost centres** (§3.4): in automatic mode a department command and its cost centre change succeed or fail together, with the same valid-from date. HR cannot change a cost centre's finance side; finance cannot rename, move, merge or close a department's cost centre except through the department.
11. **Unconfirmed cost centres** accept postings and costs, but each line carries the *unconfirmed cost centre* flag until finance confirms; confirming clears the flag on open lines and never changes posted ones.
12. **Shares** in a department mapping or a personal split total exactly 100% for every date, as exact decimals; the amount split on a line is rounded per share and the rounding difference goes to the largest share.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Structure change (department create, move, merge, closure, manager change) | department level, number of members, change kind | HR manager (company administrator until phase 07). The cost centre follows automatically; no second approval |
| Cost centre confirmation and finance change | category, roll-up group, origin | Finance manager |
| Department mapping or person split | number of departments, shares | Finance manager |
| Cost centre mode change | from, to | Company administrator, then finance manager |
| Company identifier change | identifier type | Company administrator, then finance for VAT |
| Project activation | business line, customer, internal | Off by default |

**Events published:** `org.department.changed` (with valid-from and change kind), `org.department.manager_changed`, `org.cost_centre.created` (with origin), `org.cost_centre.changed`, `org.cost_centre.confirmed`, `org.cost_split.changed`, `org.project.created`, `.status_changed`, `org.warehouse.created`, `org.holiday.confirmed`, `org.fiscal_year.generated`, `core.company.identifier_expiring`.

**Listens to:** `masterdata.party.merged` (re-point managers and project customers), `security.membership.*` (to warn when a department manager has no membership).

## 7. Screens, reports and KPIs

**Screens**
- **Company** object page: identifiers, names over time, addresses, calendars, own party, branches.
- **Organisation chart** (department tree with managers, as of a chosen date), with drag-to-move that creates a dated change.
- **Departments**, **cost centres** (with periods, origin and confirmation), **cost centre groups**, **business lines**, **sites and warehouses**, **projects** lists and object pages.
- **Cost centres to confirm** and **Departments without a cost centre** (finance worklists); **department mapping** and **person splits** pages.
- **Calendars**: fiscal calendar and years, working calendar, holidays per country with *confirm* action.
- **Dimension types** (switch types on or off per company).
- **Upload** pages for departments, cost centres, business lines, warehouses and projects.

**Print outputs:** organisation chart (PDF, both languages), list of cost centres with responsible people.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Departments without a manager | Active departments whose manager is empty or inactive on today's date |
| Expiring company identifiers | Company identifiers whose current legal document term expires in the next 60 days (`company-legal-documents.md`) |
| Projects past end date | Active projects with end date before today |
| Unconfirmed cost centres | Active cost centres not confirmed by finance, with the amount of costs already flagged |
| Unconfirmed holidays | Proposed holidays in the next 60 days not yet confirmed |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Company administrator | Company details, branches, calendars, dimension types, structure changes (through approval) |
| Finance user | Confirm cost centres; add finance cost centres; groups, mapping and person splits; fiscal calendar; read everything |
| HR user | Departments and managers (create, rename, move, merge, close); the cost centres follow. Held by the company administrator until phase 07 |
| Operations manager | Business lines, projects in their line, sites and warehouses |
| Any staff user | Read the organisation chart, business lines and projects they may see |
| Auditor | Read everything with history |

**Row scope:** projects follow the *Own* (manager), *Departments* and *Party* scopes; a portal user sees projects of their own party.

## 9. Data migration and import

**Upload templates:** departments (with parent code), cost centres (with periods), business lines, sites, warehouses, projects, holidays.

**Phase 04 migration (Algonova's current operations system):**
1. Companies exist from phase 02; their legal names, registration numbers and the history of changes are imported as company identifiers and dated names.
2. Business lines from the current workstreams, with the same codes where possible so existing references keep their meaning.
3. Projects of each business line → project records with customer, line, dates and status.
4. Departments are entered by the owner as HR (Algonova's structure is small); their cost centres are created automatically and then confirmed by finance. No earlier system holds them for Algonova.
5. Reconciliation: every workstream mapped to one business line; every project found with its customer.

## 10. Acceptance checks

1. Moving a department to another parent from a future date leaves today's chart unchanged and shows the move on that date; an approval step "department manager" resolves the manager valid on the step's date.
2. A cost centre whose period ended cannot be used on a new document dated after the end and still shows on older documents.
3. A department or cost-centre tree refuses a loop.
4. `org.working_days` between two dates excludes Fridays, Saturdays and confirmed holidays for a Saudi company and uses a branch override when one exists.
5. Fiscal years are generated a year ahead without gaps; changing the first month is refused once the year has documents.
6. A company's legal name changed from a date prints the old name on documents dated before it.
7. A new project created by an operations module is the same record the project list shows; there is no second project table.
8. Default dimensions on a line come from the source document before the product, the warehouse and the person.
9. In automatic mode, creating a department creates one unconfirmed cost centre with the same code, names, manager and valid-from; a cost on it is accepted and flagged; confirming it clears the flag on open lines.
10. Renaming, moving, merging and closing a department on a date applies to its cost centre on the same date; a report as of the day before shows the old structure for both.
11. In *map to existing* mode, a new department creates no cost centre and appears on *Departments without a cost centre*; mapping two departments to one cost centre, and splitting one department 70/30, give the expected `org.cost_centres_of` shares.
12. A person split of 60/40 overrides the department default from its date; shares not totalling 100% are refused.
13. RLS: company B cannot read company A's branch details, departments, cost centres, cost centre mappings and person splits, business lines, sites, warehouses, projects, calendars or company identifiers.
14. The switcher offers the Group only to a holder of the group permission; a company added under the parent appears in the group without a code change.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Cost centres separate from departments:** cost centres are their own records with their own dated periods (decided, ADR-0007). **Changed by the owner on 9 Dec 2026 (ADR-0008):** departments are created by HR and drive cost centres. By default each department creates its own cost centre automatically, and every change carries over on the same date; finance confirms the finance side, can add cost centres that are not departments, and can map several departments to one or split one. A company may choose *map to existing cost centres* instead (§3.4).
2. **Business lines as a standard dimension:** Algonova's lines of business become the *business line* dimension on every revenue and cost line (decided, ADR-0007), so margin by line is a report, not a spreadsheet.
3. **One project record from phase 04:** the light project record is created here, and the operations modules (phase 04) and the project module (phase 08) extend it through commands (decided, ADR-0007), rather than each module keeping its own projects.

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied in phase 05: the group definition and the Group choice in the switcher (§Concepts, §3.1) and check 14.
