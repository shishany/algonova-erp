# Triosuite Reference Map

Dec 8, 2026 · @Moneer Shishani

## 1. Summary

Triosuite is a complete metadata-driven business platform: one engine that runs 34 apps across 3,273 tables, defined almost entirely as data. For the Algonova platform it is the richest source we have. It gives us the engine design, a proven data model for every major ERP area, the posting logic, and an Arabic/English vocabulary of about 20,000 labels.

| What was exported (from the TrioERP Demo database, 8 Dec 2026)    | Count             |
|-------------------------------------------------------------------|-------------------|
| Tables (1,052 holding demo data)                                  | 3,273             |
| Columns                                                           | 58,804            |
| Relationships between tables                                      | 3,074             |
| Stored procedures / views / functions                             | 4,743 / 237 / 259 |
| Screens (objects) / printed reports                               | 3,523 / 601       |
| Fields defined on screens                                         | 66,357            |
| Field actions / validation rules                                  | 10,277 / 4,748    |
| Approval workflows / workflow steps                               | 202 / 519         |
| Numbering series / APIs / dashboards                              | 417 / 435 / 84    |
| Labels / translations (11 languages, Arabic and English complete) | 19,977 / 128,121  |

Only structure, code and engine configuration were exported. No customer, employee or financial records left the database.

**What it means for the platform:** the core we planned (screens as data, approvals, audit, numbering, notifications) already exists in Triosuite as a working design, so we rebuild it rather than invent it. The business modules we lack most (accounting, cash and banks, procurement, inventory, fixed assets, HR and payroll) exist here in depth and become the data-model starting point for each Algonova module. The technology (Windows desktop, SQL Server stored procedures) does not move; the design and rules do.

## 2. The 34 apps

Triosuite ran 34 apps on one engine, from accounting and HR to gym, property, fleet, education and hospital management. HR is by far the deepest (533 screens, 1,006 validation rules), followed by sales, subscriptions, projects, accounting and inventory. Counts below come from Triosuite's own menu tree; "workflows" are configured approval chains and "rules" are configured validations.

| App                    | Arabic                                         | Screens | Reports | Workflows | Rules | Feature groups                                                               |
|------------------------|------------------------------------------------|---------|---------|-----------|-------|------------------------------------------------------------------------------|
| Human Resources        | <span dir="rtl">الموارد البشرية</span>         | 533     | 89      | 25        | 1006  | Triotracer                                                                   |
| Sales                  | <span dir="rtl">المبيعات</span>                | 252     | 73      | 15        | 305   | Consignments                                                                 |
| Subscriptions          | <span dir="rtl">الاشتراكات</span>              | 239     | 19      | 16        | 522   | Training, Configurations                                                     |
| Projects               | <span dir="rtl">ادارة المشاريع</span>          | 231     | 21      | 7         | 208   | Journals, Change Orders, ERMS                                                |
| University Management  | <span dir="rtl">إدارة الجامعات</span>          | 230     | 55      | 8         | 250   | —                                                                            |
| Accounting             | <span dir="rtl">الحسابات</span>                | 229     | 59      | 10        | 271   | Budget, Customers, Vendors                                                   |
| Materials              | <span dir="rtl">المخزون</span>                 | 201     | 38      | 8         | 218   | —                                                                            |
| Settings / Development | <span dir="rtl">إعدادات / تطوير</span>         | 179     | 0       | 1         | 1     | TrioBase, Implementation, Setting, Public, Development, Inquiries & Auditing |
| Cash & Banks           | <span dir="rtl">النقد والبنوك</span>           | 152     | 47      | 23        | 334   | Customers, Vendors, Banks, E-Payment, Cashier, Custody, Guarantee Documents  |
| Fleet Management       | <span dir="rtl">إدارة النقل</span>             | 127     | 8       | 8         | 78    | —                                                                            |
| Property Management    | <span dir="rtl">إدارة العقارات</span>          | 123     | 7       | 2         | 190   | Owner Contracts                                                              |
| Procurements           | <span dir="rtl">المشتريات</span>               | 116     | 39      | 25        | 196   | —                                                                            |
| Services               | <span dir="rtl">الخدمات</span>                 | 116     | 14      | 4         | 170   | Journals                                                                     |
| Gym                    | <span dir="rtl">النادي الرياضي</span>          | 116     | 14      | 1         | 143   | —                                                                            |
| Administrative Matters | <span dir="rtl">الشؤون الادارية</span>         | 86      | 11      | 6         | 59    | SIM Cards Management, Leasing                                                |
| Fixed Assets           | <span dir="rtl">الأصول الثابتة</span>          | 66      | 19      | 5         | 138   | —                                                                            |
| Manufacturing          | <span dir="rtl">التصنيع</span>                 | 58      | 10      | 0         | 53    | Journals                                                                     |
| Retail                 | <span dir="rtl">مبيعات التجزئه</span>          | 56      | 14      | 2         | 49    | E-Commerce                                                                   |
| Marketing              | <span dir="rtl">ادارة التسويق</span>           | 50      | 7       | 1         | 9     | —                                                                            |
| Investment             | <span dir="rtl">الإستثمار</span>               | 44      | 8       | 0         | 94    | —                                                                            |
| Company Portal         | <span dir="rtl">بوابة الشركة</span>            | 42      | 3       | 8         | 15    | Audit, Developer Test, Management                                            |
| School Management      | <span dir="rtl">ادارة المدارس</span>           | 40      | 2       | 0         | 0     | Instructor Portal, Student Portal, Parent Portal                             |
| Balanced Scorecard     | <span dir="rtl">سجل الأداء</span>              | 35      | 2       | 0         | 5     | Dashboard                                                                    |
| HMIS                   | <span dir="rtl">نظام الادارة الصحية</span>     | 33      | 6       | 0         | 24    | —                                                                            |
| Logistics              | <span dir="rtl">الخدمات اللوجيستيه</span>      | 27      | 0       | 0         | 0     | My Profile, TrioLogistics App                                                |
| Self Service           | <span dir="rtl">الخدمه الذاتيه</span>          | 22      | 4       | 10        | 87    | TMS And Vacations, Loans                                                     |
| Website CMS            | —                                              | 21      | 0       | 0         | 2     | Portal                                                                       |
| Vendor Portal          | <span dir="rtl">بوابة المورد</span>            | 17      | 0       | 7         | 83    | TransMenu                                                                    |
| Instructor Portal      | <span dir="rtl">بوابة المدرس</span>            | 16      | 5       | 3         | 53    | —                                                                            |
| Customer Portal        | <span dir="rtl">بوابة العميل</span>            | 16      | 0       | 4         | 110   | —                                                                            |
| Diwan                  | <span dir="rtl">نظام الاتصالات الادارية</span> | 15      | 4       | 1         | 34    | —                                                                            |
| LMS                    | <span dir="rtl">نظام التعليم الالكتروني</span> | 15      | 2       | 0         | 0     | Quizzes                                                                      |
| Student Portal         | <span dir="rtl">بوابة الطالب</span>            | 13      | 21      | 2         | 41    | —                                                                            |
| IT                     | <span dir="rtl">تكنولوجيا المعلومات</span>     | 7       | 0       | 0         | 0     | —                                                                            |

Portals (company, customer, vendor, student, instructor, self service) are apps in their own right, built on the same screens and workflows.

## 3. The engine: everything is defined as data

Triosuite's real product was its engine (TrioBase). A screen is a row in Sys_Menus pointing at a table; its fields, actions, rules, approvals, notifications and numbering are rows in other Sys\_ tables. The desktop app and the web portal (Trio365) are two renderers of the same definitions. This is the design the Algonova platform core should rebuild.

| Engine part                     | Triosuite table                                               | Rows                  | What it does                                                                                                                                                                                                         |
|---------------------------------|---------------------------------------------------------------|-----------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Apps and modules                | Sys_Apps, Sys_AppModules, Sys_AppModuleTables                 | 10 / 33 / 3,270       | Groups every table, procedure and view into a module; drives install, data transfer and reset per module                                                                                                             |
| Screens                         | Sys_Menus                                                     | 4,871                 | Menu tree and screen definition: main table, view, filters, sort, allowed insert/update/delete, export formats, tree, calendar, Gantt and tile views, procedures run on open, save, delete and each approval event   |
| Fields                          | Sys_Fields, Sys_FieldDataTypes                                | 66,357 / 1,111        | Every field on every screen: type, control, label, group, default, min/max, mandatory, visible, lookup query, linked screen                                                                                          |
| Field actions                   | Sys_FieldActions                                              | 10,277                | "When this field changes, set that field / clear it / show an error / run a procedure", with a condition                                                                                                             |
| Validation rules                | Sys_MenuRules                                                 | 4,748                 | Conditions checked on save, with bilingual error messages and options to require an attachment or note                                                                                                               |
| Buttons and actions             | Sys_Actions, Sys_ActionParameters                             | 1,905 / 132           | Buttons that run a procedure, call an API, open another screen, print, or show a message                                                                                                                             |
| Approval workflows              | Sys_MenuWorkflows, Sys_MenuWorkflowSteps                      | 202 / 519             | Per-screen approval chains: step assignee by user or query, condition branches (true/false next step), approve, reject, return, pass, recall, editable fields per step, final-action step, wait for another workflow |
| Running approvals               | SysWorkflows, SysWorkflowTrans                                | runtime               | Each record's approval history, including revoke, reverse and swap actions                                                                                                                                           |
| Cross-workflows and SLA         | Sys_CrossWorkflows, Sys_MenuSLA                               | 17 / 8                | One approval starting another; escalation after a period                                                                                                                                                             |
| Notifications                   | Sys_MenuNotifications, Sys_Batches                            | 90 / 16               | In-app, email and SMS on events or on a schedule, with a report attached                                                                                                                                             |
| Drill-down and linked documents | Sys_MenuDrillDown, Sys_MenuCrossDocuments, Sys_FieldDrillDown | 1,749 / 34 / 124      | From any record, open related records and their attachments, notes and comments                                                                                                                                      |
| Numbering                       | SysSequences (+ per year, per month, per company)             | 417                   | Prefix, length, company, year and month parts; logs every number and detects gaps                                                                                                                                    |
| Labels and languages            | Sys_Labels, Sys_LabelDetails, Sys_Languages                   | 19,977 / 128,121 / 11 | Every caption, tooltip and message in each language; right-to-left flag per language                                                                                                                                 |
| Lists of values                 | SysLookUps, SysLookUpDetails                                  | 32 / 3,060            | Bilingual pick-lists                                                                                                                                                                                                 |
| Dashboards and indicators       | SysDashboards, SysDashboardTemplates, SysIndicators           | 84 / 29 / 27          | Chart definitions from a query, assigned to roles, with traffic-light indicators                                                                                                                                     |
| APIs                            | SysAPIs                                                       | 435                   | Each API is a stored procedure exposed by name, with users, IP limits and logs                                                                                                                                       |
| Security                        | SysUserGroups, SysUserGroupMenus, SysUserGroupMenuFields      | 18 / 4,871 / —        | Rights per role per screen (view, edit, insert, delete, row filter) and per field                                                                                                                                    |
| Collaboration                   | SysAttachments, SysNotes, SysMenuComments                     | runtime               | Attachments, notes with reminders, and threaded comments on any record                                                                                                                                               |
| Audit                           | SysLogTable, SysUsedRecords                                   | runtime               | Old and new value per field change; who has a record open                                                                                                                                                            |
| Saved searches and layouts      | Sys_ObjectSearch, Sys_TableViews, SysUserMenuLayouts          | 2,210 / 257 / 162     | Personal and shared filters, grid, pivot and chart layouts                                                                                                                                                           |
| Data exchange                   | Sys_TableIntegrations, Dev\* import tables                    | —                     | Branch-to-branch sync and Excel import templates                                                                                                                                                                     |

The engine treats a stored procedure as the unit of business logic: screens call one on open, save, delete and each approval event, and APIs and scheduled jobs call them by name. That is the one part we change: in the platform, logic lives in typed services in the codebase, called through the same event hooks.

## 4. Shared master data

A handful of master tables hold the whole system together: the employee table alone is referenced by 167 other tables, products by 77 and customers by 63. Every table also carries CompanyID, so all data is separated per company from the ground up. These masters are the starting point for the platform's shared data model.

| Master            | Triosuite table                                                                                       | Columns | Referenced by           | Notable design                                                                                                                                                                                                    |
|-------------------|-------------------------------------------------------------------------------------------------------|---------|-------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Company           | Sys_CompanyInfo                                                                                       | 40      | every table (CompanyID) | Virtual companies and parent companies; full Saudi national address (building, additional and unit numbers, short address); tax number; currency, date format, time zone, decimals                                |
| Employee          | HrEmpTable                                                                                            | 126     | 167                     | Names in four parts in Arabic and English, organisation and position, grade and rank, contract type, dates and probation, calendar and timesheet manager, payroll suspension                                      |
| Product           | InvProducts                                                                                           | 104     | 77                      | Templates and variants (size, colour, style); primary and secondary units; serial and batch control separately at purchase and sale; stock tracked down to site, store, location, rack, shelf and bin; lead times |
| Customer          | CustTable                                                                                             | 65      | 63                      | Parent and invoice-to customer, group and type, posting profile, payment terms, credit limit with block and overdue rules, CR number, full national address, separate emails for orders and invoices              |
| Vendor            | VendTable                                                                                             | 55      | 16                      | Mirrors the customer design: posting profile, payment terms, credit control, CR and address                                                                                                                       |
| Currency          | Currencies                                                                                            | 9       | 46                      | Decimals per currency, and the ledger accounts for exchange gains and losses                                                                                                                                      |
| Chart of accounts | LedgerTable                                                                                           | 18      | 19                      | Tree with levels and a complex code, account type and category, cash-flow category, transaction and balance controls, budget control, lock flag, shared across companies                                          |
| Dimensions        | Dimensions                                                                                            | 44      | —                       | One generic analysis record per journal line: organisation, employee, project and task, asset, product, site, store, vehicle, property, budget line, with allocation percentage or amount in both currencies      |
| Posting profiles  | CustPostingProfiles, VendPostingProfiles, InvPostingProfiles, FAPostingProfiles, HrGenPostingProfiles | —       | 26 / 18 / —             | Map each customer group, vendor group, product group, asset class or pay element to its ledger accounts, so documents never name accounts directly                                                                |
| Ledger periods    | LedgerPeriods                                                                                         | 9       | 1                       | Periods within fiscal years, open or closed, with named exceptions for journals allowed in closed periods                                                                                                         |
| Lookups           | GenCountries, GenCities, Gen\*                                                                        | —       | —                       | Countries, cities, districts, contact roles, aging templates, period ranges                                                                                                                                       |

Two patterns to carry over unchanged: **posting profiles** (accounts are resolved from the party, product or asset group, never typed on a document), and **one dimensions table** that any journal line can be split across.

## 5. Posting architecture

Every financial document follows the same path: it passes its approval workflow, and its final approval runs one procedure that calls a small set of shared posting services. Documents never write to the ledger directly; accounts come from posting profiles.

<img src="media/image1.png" style="width:6in;height:3.625in" alt="Triosuite posting flow · from the FinalApprove procedures" />

Triosuite posting flow · from the FinalApprove procedures

The shared services are the pieces most worth rebuilding first: across the final-approval procedures, journal creation and posting are called 167 times each, tax posting 47 times, employee transactions 50 times and stock quantity updates 21 times. In the platform these become core finance services that every module calls, instead of copies of SQL in each document.

## 6. What we take into the Algonova platform

We take Triosuite's design and rules, not its technology: the engine becomes the platform core, the master tables become the shared data model, and the modules become the data-model starting point for each Algonova module. Desktop forms, Crystal Reports, stored-procedure logic and the dated verticals stay behind.

| Area                                                                                                                                  | Decision              | How it lands in the platform                                                                                                                                                          |
|---------------------------------------------------------------------------------------------------------------------------------------|-----------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Screens, fields, field actions, rules as data                                                                                         | **Adopt the design**  | The core's module registry (started in Executive Intelligence) grows into this model: a screen and its fields, actions and rules are configuration, rendered by one web and mobile UI |
| Approval engine (steps, conditions, return, pass, recall, revoke, reverse, swap, editable fields per step)                            | **Adopt**             | The core approval service, used by every module and app                                                                                                                               |
| Numbering series                                                                                                                      | **Adopt**             | Core numbering with company, year and month parts and gap detection                                                                                                                   |
| Labels in 11 languages                                                                                                                | **Adopt the content** | Seed the platform's Arabic and English dictionary from the 20,000 existing labels                                                                                                     |
| Notifications, scheduled jobs, SLA escalation                                                                                         | **Adopt**             | Core notification and scheduler services                                                                                                                                              |
| Attachments, notes, comments, audit per field                                                                                         | **Adopt**             | Core collaboration and audit (merged with the Tracker's never-delete rule)                                                                                                            |
| Security per role, screen, row and field                                                                                              | **Adopt**             | Core permissions, enforced in the database (row-level security)                                                                                                                       |
| Master data (company, party, product, employee, accounts, currency)                                                                   | **Adapt**             | Shared data model, modernised: one party table for customers and vendors, national address kept, multi-company kept                                                                   |
| Posting profiles and dimensions                                                                                                       | **Adopt**             | Core finance design                                                                                                                                                                   |
| Document → final approval → posting pattern                                                                                           | **Adapt**             | Same flow, but posting runs as services in code, not stored procedures                                                                                                                |
| Accounting, cash and banks, custody, cheques, fixed assets, procurement, inventory, HR and payroll, projects, services, subscriptions | **Adapt**             | Data-model and rule reference for each Algonova module as it is built                                                                                                                 |
| Saudi HR rules (end of service, vacation balances, loans, timesheets)                                                                 | **Adapt**             | Payroll and HR services; confirm against current Saudi Labour Law before use                                                                                                          |
| Tax transactions                                                                                                                      | **Adapt**             | Starting point for VAT; ZATCA Phase 2 e-invoicing is new work                                                                                                                         |
| Gym, property, fleet, investment, diwan, BSC                                                                                          | **Reference**         | Used when the matching Algonova app is built                                                                                                                                          |
| University, school, LMS, hospital                                                                                                     | **Leave**             | Out of scope unless a client need appears                                                                                                                                             |
| Desktop UI, Crystal Reports, logic in stored procedures                                                                               | **Leave**             | Replaced by the platform's web UI, report engine and services                                                                                                                         |

The heaviest rules sit in a few procedures, worth reading in full when their module is built: payroll calculation (HrPayroll_CalculateAutomatic), automatic tax transactions (LedgerTaxTransactions_CreateAutomatic), sales promotions, cost recalculation (InvCostReCalculation_Calculate), and cash payment orders.

## 7. Reference files for the build agents

The full catalogue is saved in Potential Softwares Projects\ERP\reference and will move into the platform repository's reference/ folder, where build agents read it but never run or ship it.

| Path                                                          | What it holds                                                                                                                        |
|---------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------|
| reference/README.md                                           | Index of the 33 Triosuite modules with table and procedure counts                                                                    |
| reference/modules/\<module\>.md                               | Every table of the module: its screens (English / Arabic), columns with types, links to other tables, and the list of its procedures |
| reference/code/\<module\>.sql                                 | The full source of the module's procedures, views and functions (35 MB in all)                                                       |
| ERP\export\trio_structure.txt, trio_code.txt, trio_config.txt | The raw exports: structure, code and engine configuration                                                                            |

The raw configuration export also holds the 20,000 Arabic and English labels, the 202 approval workflows and the 417 numbering series, ready to load into the platform when the core is built.

**Next:** the Algonova Platform architecture document, which combines this map with the Tracker, Executive Intelligence and ERP4 into one harvest map and one structure.
