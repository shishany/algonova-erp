# Reporting and KPIs — التقارير ومؤشرات الأداء

| | |
| --- | --- |
| **Layer** | Core services: `core/reporting` (`reporting` schema) and `core/analytics` (`analytics` schema) |
| **Phase** | 03: print templates, output rules, print log, exports. 04–07: each module publishes its reporting views and saved reports. 08: KPI engine, dashboards, alerts, report builder |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0006) |
| **Replaces in architecture** | The reporting and analytics rows of §4 point here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0006) |

## 1. Purpose and scope

Every figure in Algonova ERP can be printed, exported, explained and traced back to its records. This service does three jobs:
- **Documents:** it turns a record into a printed document (an invoice, a payslip, a letter) in Arabic, English or both, in Algonova's or the client's brand.
- **Reports:** it lets people ask for lists and totals over the data they may see, save them and receive them on a schedule.
- **KPIs:** it measures the business against targets, on dashboards per role, with alerts that come with a next step.

**In scope**
- Print templates, output rules (which template, for whom, by which channel), the print log and copy marking.
- Exports of lists and reports (Excel, CSV, PDF).
- Reporting views published by each module, report definitions, report subscriptions.
- The KPI registry, the filter context, comparisons, drill-down, overview pages per role, alerts, watches, questions on a figure, chart notes, period sign-off and data freshness.

**Out of scope**
- Financial statement layouts and the ledger's own reports: the finance specification (phase 05), which uses this service to print and export.
- Tax returns and government files: their modules.
- Planning and forecasting models: later modules.
- Delivering messages: the notifications service. Comment threads: the collaboration service.

**Depends on:** the screen engine (entities, overview pages, saved views), identity (rights, row scopes, field rights), the job service (schedules), notifications (delivery), collaboration (threads), the dated-rate service of finance (currency conversion).

**Used by:** every module.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/reporting-and-kpis.md`).

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Print template | قالب الطباعة | The layout of a document for one document type, in HTML with placeholders, rendered to PDF. Has an Arabic, an English and a bilingual variant |
| Output rule | قاعدة الإخراج | Which template is used for a document, and how it goes out: print, email, portal, WhatsApp |
| Reporting view | مصدر بيانات التقارير | A read-only view a module publishes, with bilingual column labels, for reports and KPIs. It runs with the reader's rights |
| Report | تقرير | A saved question over one reporting view: columns, filters, parameters, grouping, totals, sort |
| KPI | مؤشر أداء | A defined measure (for example *days sales outstanding*) with a unit, a direction, a formula, the breakdowns it allows, a target and thresholds |
| Filter context | سياق التصفية | The company, period, comparison (previous period, same period last year, target) and dimension filters every card and report shares |
| Overview page | صفحة النظرة العامة | The screen-engine page type made of cards: KPI tiles, charts and short lists, per role |
| Alert | تنبيه | A KPI or rule crossing a threshold. It has a severity, a suggested action and can become an action item |
| Action item | إجراء | A task created from an alert or a KPI, with an owner, a due date and the KPI it should move |

```mermaid
flowchart LR
  M[Module tables] --> RV[Reporting views<br/>reader's RLS + field rights]
  RV --> RP[Reports<br/>saved, scheduled]
  RV --> K[KPI engine<br/>registry + filter context]
  K --> OV[Overview pages<br/>per role]
  K --> AL[Alerts] --> AI[Action items]
  AL --> NT[Notifications]
  OV & RP -- drill-down --> REC[Records]
  D[Document] --> PT[Print template] --> PDF[PDF<br/>print, email, portal]
```

## 4. Business processes

### 4.1 Printing a document

1. A user presses **Print** (or **Send**) on a document. The output rules of the document type choose the template: by company, branch, document subtype and the party's language. The user may pick another template they are allowed to use.
2. The template is rendered with the document's data, the company's brand (logo, colours from the design tokens, legal details) and the reader's field rights. Arabic is laid out right to left; a bilingual template shows both languages side by side.
3. Amounts print with their currency and the currency's decimals; dates print in Gregorian, with Hijri where the template asks for it; the amount in words is printed in the template's language.
4. For legal documents (invoices, credit notes, receipts, payment vouchers), the **first** print after posting is the original. Every later print is marked **copy**, with its number. Each print is written to the print log and the access log.
5. A posted document reprints exactly as it was: the template version and the dated values used at posting are kept with the document (data-model conventions §10).

### 4.2 Changing a template

1. The company administrator (or the process owner for their documents) copies a delivered template and edits the copy in the template editor: text blocks in both languages, placed fields, tables, the logo, the footer.
2. The editor checks that every required legal field of the document type is still on the template (for example the VAT number and the totals by rate on a tax invoice).
3. The change goes into a change set and is approved like a screen change. Each published template is a new version; earlier versions stay for reprints.

### 4.3 Exporting

1. From any list or report, a user with `export` on the entity exports the current view: Excel, CSV or PDF.
2. The export contains only the rows and fields the user may see (hidden fields are absent). Numbers are exported as numbers with their currency in a separate column, never as formatted text.
3. Above a size set by the company (default 10,000 rows), the export runs in the background and the file is delivered through notifications with a link that expires.
4. Every export is logged with the entity, the filter and the row count.

### 4.4 Reports

1. Each module publishes **reporting views** for its main questions (for example *open sales orders with lines*, *payables by due bucket*). A view has bilingual labels, types and the dimensions it can be grouped by. It runs as the reader: RLS, row scopes and field rights apply.
2. A user builds a report on one view: choose columns, filters (the screen engine's filter builder), parameters to ask at run time, grouping, subtotals and totals, and sort. There is no free SQL.
3. A report is saved as personal or shared with a role. Modules deliver standard reports as read-only definitions that companies can copy.
4. A **subscription** sends a report on a schedule (for example every Sunday at 08:00) as an Excel or PDF file. The report runs **as the subscriber**, so each person receives only what they may see.

### 4.5 KPIs

1. Each module declares its KPIs in the registry, in code: key, bilingual name and formula text, unit (amount with currency, percent, count, days, hours, ratio, score), direction (higher is better, lower is better, neutral), inputs, allowed breakdowns, a default target and thresholds, and a value and a drill-down function.
2. A KPI value is always computed for a **filter context**: scope (`company` or `group`), company, period, comparison and dimension filters. Functions run with the reader's rights, so two people can see different values for the same KPI, each correct for what they may see. In **group scope** (ADR-0010) the value comes from the module's group read model (`data-model-conventions.md` §5), is converted to the group's reporting currency at the dated rate, shows the rate date and the provisional flag, and offers a breakdown by company. A KPI without a group read model is not offered in group scope.
3. Companies set their own **targets and thresholds** per KPI, as dated configuration, optionally per branch or department.
4. **Amounts in several currencies** are shown per currency, or converted into the company's reporting currency at the dated rate for the period end. The card shows the rate date. A missing rate shows the amount unconverted with a warning; it is never guessed.
5. Every value can be **drilled** to the records behind it.
6. Every card shows the time its data was computed. When a source stops delivering (for example an integration), the card is marked stale and an alert fires.

### 4.6 Dashboards per role

1. Dashboards are **overview pages** of the screen engine. Algonova delivers one per role template (company administrator, finance manager, sales manager, HR manager, owner's weekly review).
2. A person can rearrange, hide and add cards they have the right to see, and save filter contexts as views. The company can rearrange the delivered pages for a role. The dashboard configuration stores, per person and page, the arrangement and the choice of **simple** or **full** view.
3. A card is a KPI tile (value, comparison, trend with a signed delta, status colour), a chart, a short list from a report, or an action card (`finance-workspace.md` §7.1). A card definition may carry **one action** (a command or a screen, with the right it needs) and a **peek** (the columns and row limit of the records behind it).
4. The owner's overview is **group-capable**: in the Group context its cards show group values.

### 4.7 Alerts and action items

1. An **alert rule** watches a KPI (or a module rule) with a condition, a severity (information, warning, critical), a scope (per company, branch, project, customer) and a suggested action.
2. The alert job evaluates rules after each refresh. A firing creates an **alert** with its value and message in both languages, and notifications deliver it to the people of the rule's roles who can see the scope.
3. A recipient can **acknowledge** the alert, **resolve** it with a note, or **convert it to an action item** with an owner, a due date and the KPI it should move. The action item records the baseline value, and its page shows the KPI since then.
4. A person can **watch** a KPI with a personal threshold (for example "tell me if gross margin moves more than 2 points").

### 4.8 Questions, notes and sign-off

- **Question on a figure:** from any KPI value or chart point, a person can ask a question to a person or a role. The question keeps the filter context and the value, and its thread is a collaboration comment thread.
- **Data request:** a structured question ("explain this variance", "confirm this figure", "update the forecast") with an owner role and a due date. It closes with an answer, or automatically when the record behind the figure changes.
- **Chart note:** a short dated note on a KPI chart ("price increase effective 1 March"), visible to everyone who sees that chart.
- **Period sign-off:** a department head signs off a period's figures for their area. Later changes to that period show a "changed after sign-off" marker.

## 5. Data model

### 5.1 `reporting` schema

| Object | Key fields | Notes |
| --- | --- | --- |
| **print_template** | company (null for delivered), document_type, key, name_en/ar, language (ar, en, bilingual), current_version, is_default | Delivered per module; companies copy |
| **print_template_version** | template, version_no, body (HTML with placeholders), styles, required_fields_ok, change_set, published_at/by | Immutable once published |
| **output_rule** | company, document_type, condition (json), template, channels (print, email, portal, whatsapp), copies, order | First match wins; a fallback per type |
| **print_log** | company, document_type, record_id, template_version, printed_by, printed_at, copy_no (0 = original), channel | Append-only |
| **reporting_view** | key, module, label_en/ar, columns (json: key, label_en/ar, type, dimension), source (database view name) | Declared in code; global |
| **report** | company, owner (person) or shared_role, view, name_en/ar, columns, filters, parameters, grouping, totals, sort, is_delivered | Saved definition |
| **subscription** | company, report, person, schedule, format (xlsx, csv, pdf), parameters, last_run_at, active | Runs as the person |
| **export_job** | company, person, entity or report, filter, format, rows, status, file_ref, expires_at | Large exports in the background |

### 5.2 `analytics` schema

| Object | Key fields | Notes |
| --- | --- | --- |
| **kpi** | key, module, name_en/ar, formula_text_en/ar, unit, currency_mode (per_currency, reporting_currency), direction, inputs, grains, default_target, warn_threshold, critical_threshold, value_function, drill_function | Declared in code; global |
| **card** | key, module, kind (kpi, list, chart, action), kpi, size, primary_action, peek_columns, peek_limit, group_capable, required rights | Declared in code; companies and people arrange cards and never change a formula |
| **dashboard_config** | company, person or role, page, cards in order, hidden cards, view (simple, full) | Personal or per role |
| **kpi_target** | company, kpi, scope (branch, department, project…), target, warn, critical, valid_from/to | Dated configuration |
| **alert_rule** | company, kpi or rule_key, condition (operator, threshold, window), severity, scope, roles, suggested_action_en/ar, active | Delivered per module; companies adjust |
| **alert** | company, rule, scope_key, value, message_en/ar, status (open, acknowledged, resolved, converted), action_item, fired_at | One open alert per rule and scope |
| **action_item** | company, code, title, description, origin (alert, kpi, manual), owner, due_on, priority, status, kpi, baseline_value | Numbered by the numbering service |
| **watch** | person, kpi, scope, threshold, last_value, last_checked_at | Personal |
| **inquiry** | company, anchor (kpi, context, value), to person or role, thread (collaboration), status, due_on | |
| **data_request** | company, kind (explain_variance, confirm_figure, update_forecast, missing_data), anchor, owner_role, assignee, due_on, status, answer, closed_by_change | |
| **chart_note** | company, kpi, on_date, scope, text_en or text_ar | |
| **period_signoff** | company, area (module or department), period, signed_by, signed_at, note | One per area and period |
| **snapshot** | company, kpi, context_hash, period, value, computed_at | Cached values for overview pages; recomputed on refresh |

## 6. Rules

1. **The reader's rights, always.** Reporting views, KPI functions, exports, subscriptions and printed documents run as the person who reads them. No report, KPI or print bypasses RLS, row scopes or field rights. A guard test checks that every reporting view is created as *security invoker*.
2. **No free SQL.** Users build reports from reporting views and the filter builder. Only module code adds views and KPI functions.
3. **Exact numbers.** KPIs and totals use exact decimals. Amounts never add across currencies without a dated rate (rule 5 of the platform).
4. **Legal documents.** A template for a legal document type cannot be published without its required fields. The original-and-copy marking cannot be switched off for those types.
5. **Reprints are faithful.** A posted document always reprints with the template version and the values used when it was posted.
6. **Both languages, both directions.** Every template, report label, KPI name and alert message exists in Arabic and English. Templates are tested in both directions.
7. **Brand.** Templates use the design-system tokens and the company's logo; no raw colours.
8. **Periods and dates** are business dates in Riyadh time; the Hijri date is computed for display only.

## 7. Events

- Publishes: `reporting.document.printed`, `reporting.export.done` (feeds the access log), `analytics.alert.fired`, `.acknowledged`, `.resolved`, `analytics.action_item.created`, `.closed`, `analytics.data.stale`.
- Listens to: `document.status_changed` (refresh affected KPIs), `integration.connection.stale`, period close events from finance.

## 8. Screens and authority

**Screens**
- **Print and Send** on every document; the template picker; the print log on each document's history.
- **Template editor** with preview in Arabic, English and bilingual, and the required-field check.
- **Output rules** per document type.
- **Reports:** list, builder, run, subscriptions.
- **Overview pages** per role; **KPI detail** page (trend, breakdowns, comparison, drill-down, notes, questions).
- **Alerts** worklist and **Action items** worklist.
- **KPI targets and alert rules** (configuration).
- **Period sign-off** monitor.

**Who may do what**

| Role | May |
| --- | --- |
| Any user | Print and export what they have `print` and `export` on; run shared reports on views they may read; their own reports, watches and dashboard arrangement |
| Process owner | Templates, output rules, shared reports, targets and alert rules in their area, through change sets |
| Department head | Period sign-off for their area; data requests to their teams |
| Company administrator | Everything above for the company; delivered overview pages per role |
| Owner (executive) | The owner's overview page across the companies they belong to, in a reporting currency |

## 9. Migration

- The legacy report catalogue (601 printed layouts) is the requirement list: each module specification names the print outputs it needs, and they are rebuilt as templates. No layout is converted automatically.
- Historic KPI values are not imported. KPIs compute from migrated records; where history is not migrated, the KPI starts at the go-live period.
- KPI definitions already running in the existing executive dashboards are moved into the registry with the same keys, formulas and thresholds, so the figures match after the move.

## 10. Acceptance checks

**Phase 03**
1. A sample document prints in Arabic, English and bilingual from one template, with correct right-to-left layout and amounts with their currency.
2. A template missing a required field of its document type cannot be published.
3. The first print of a posted legal document is the original; the second is marked "copy 1"; both are in the print log.
4. A reprint after a template change uses the version that was used at posting.
5. An export contains only the rows and fields the user may see, is logged, and runs in the background above the size limit.
6. RLS: company B cannot read company A's templates, output rules, print log or exports.

**Phase 08**
7. Two users with different row scopes see different values for the same KPI, each matching a manual count of the records they can see, and the drill-down lists exactly those records.
8. A KPI over two currencies shows per-currency values or a converted value with the rate date; with a missing rate it shows a warning, never a guessed value.
9. An alert fires once per rule and scope, reaches only people who can see the scope, and converts into an action item with a baseline.
10. A subscription delivers a report that contains only what the subscriber may see.
11. RLS: company B cannot read company A's reports, KPI targets, alerts, action items, questions or sign-offs.
12. In group scope a KPI shows the converted total, the rate date and a breakdown by company; a company with no dated rate is shown unconverted with a warning and left out of the total, which is marked provisional.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Print engine:** HTML templates rendered to PDF by a headless browser in the worker. It is free, handles Arabic shaping and right-to-left layout, and uses the same design tokens as the screens. The alternative is a paid document-generation service.
2. **KPI registry in code:** KPI definitions live in code with the module that owns them; companies change only targets, thresholds and alert rules. This keeps formulas reviewed and testable.
3. **Order of delivery:** phase 03 delivers printing, output rules and exports; each module publishes its reporting views as it is built; the report builder, KPI engine, dashboards and alerts come in phase 08, moving the existing KPI engine into the platform.

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied in phase 05: `scope: company | group` in the filter context (§4.5), one action and a peek per card and the stored simple or full choice (§4.6, §5.2), and check 12.
