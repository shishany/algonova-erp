# Report and print designer — مصمم التقارير والطباعة

| | |
| --- | --- |
| **Layer** | Core service (`core/reporting`, `reporting` schema); the render service runs in `apps/worker`, the designer is a screen-engine page type |
| **Catalogue** | #13 Report and print designer |
| **Phase** | 02 (Engine, the gap). First slice before the first finance document must print (phase 05 screens); the report designer layer in phase 08 with the KPI engine |
| **Status** | Reviewed; owner decisions taken (ADR-0014) |
| **Adds to** | `reporting-and-kpis.md` §4.1 to §4.4 and §5.1. Read it first |
| **Owner decisions** | Accepted in full, each as recommended (§11, ADR-0014) |

## 1. Purpose and scope

The reporting specification decides that documents print from HTML templates rendered to PDF, that a template is chosen by output rules, that a legal document's first print is the original, and that reports are built on reporting views without free SQL. It names a template editor and a report builder but does not say how either works. This specification does: the **template model** and the **designer**, the **data contract** a document type publishes, the **rendering pipeline** with its Arabic rules, **originals and copies** kept as stored files, **letters** and **batches** (payslips), the **brand profile**, and the **report layer** (parameters, variants, layout, cross-tabs, charts, Excel and CSV output).

**What it leaves to the reporting specification:** output rules, the print log, exports and their limits, KPIs, dashboards, alerts, subscriptions as a concept, and the rule that everything runs as the reader. Nothing here changes them.

**In scope**
- The template document model, the block designer, versions, change control and the delivered library.
- The data contract per document type and the required-field check.
- Rendering to PDF in Arabic, English and both; fonts, direction, digits, amount in words, Hijri display.
- Stored originals; copy and draft marking.
- Letters (issued, numbered and kept) and render batches.
- The brand profile.
- Report parameters, variants, layout, cross-tab and chart, conditional colours, and the Excel, CSV and PDF forms of a report.
- Template and report testing.

**Out of scope**
- The layouts of financial statements, tax returns and government files: their modules (they use this service to print).
- E-invoice QR content and hash chain: deferred (ADR-0002). This service reserves a QR block.
- Email, SMS and WhatsApp message text: notifications.
- KPIs, dashboards and alerts: the reporting specification (phase 08).
- Label and barcode printing hardware: later, with the first module that needs labels (assets, stock, retail).

**Depends on:** the screen engine (page types, change sets, filter builder), identity (rights, field rights), the expression service (safe formulas), the dated configuration of currencies (units and decimals), numbering (letters), notifications and the portal (delivery), storage, the job service, the design tokens.

**Used by:** every module that prints or reports; finance first.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/report-designer.md`, harvest-matrix rows RD-01 to RD-18). The earlier system has 601 printed layouts; they are a requirement list sized per module, not layouts to convert.

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Template model | نموذج القالب | The stored description of a layout: page set-up and blocks. Compiled to HTML at publish |
| Block | عنصر | A unit of layout: text, field, table, image, barcode or QR, group, condition, page break |
| Data contract | عقد البيانات | The typed, bilingual tree of fields a document type offers to templates, with its version and its required legal fields |
| Snapshot | لقطة البيانات | The data contract filled for one document, stored at the first print of a legal document |
| Original / copy | أصل / نسخة | The first print of a posted legal document, and every later print, marked with its number |
| Issued letter | خطاب صادر | A letter produced from a letter template, numbered, kept as a PDF and linked to its record |
| Render batch | دفعة طباعة | One job that renders a document per record (for example the month's payslips) |
| Brand profile | الهوية البصرية | The logo variants, legal block, stamp, signature, footer and token names a company's printed output uses |
| Report layout | تخطيط التقرير | How a report's rows are grouped, totalled, cross-tabulated, coloured and charted |
| Variant | متغير | A saved set of parameter values for a report |

```mermaid
flowchart LR
  DOC[Document or record] --> DC[Data contract<br/>fields the reader may see]
  DC --> SN[Snapshot<br/>first print of a legal document]
  TM[Template version<br/>blocks + brand profile] --> HT[HTML]
  DC --> HT
  HT --> BR[Headless browser<br/>bundled fonts]
  BR --> PDF[PDF]
  PDF --> OUT[Print, email, portal,<br/>attachment]
  PDF --> LOG[Print log + stored original]
  RV[Reporting view] --> RL[Report layout<br/>parameters, groups, cross-tab]
  RL --> XL[PDF, Excel, CSV, screen]
```

## 4. Business processes

### 4.1 The data contract

1. Each document type publishes a **data contract** from the module that owns it: the header, the party and company legal details, the lines, totals by tax rate, payment terms, custom fields, and the dated values used at posting. Each field has a key, a bilingual label, a type (text, bilingual text, amount with currency, quantity, date, percent, list, image) and a flag for *required by law*.
2. A template can reference only fields of the contract. The contract is **versioned**. Adding a field is compatible; removing or renaming one is breaking: the designer lists every template that uses it and the module's release cannot ship until each is migrated.
3. At render time every field is filled **as the reader**: a field the reader may not see prints as a dash, never as an empty gap that hints at the value.
4. The contract is the same one the notifications service uses for attached documents and the portal uses for download.

### 4.2 The template model

A template has: **page set-up** (A4 or A5 portrait or landscape, margins, whether a letterhead is pre-printed, which hides header and footer), a **header and footer** repeated on every page (with page *x* of *y*), and **blocks**:

| Block | What it does |
| --- | --- |
| Text | Rich text in English and Arabic, each with its own direction; merge fields inside |
| Field | One contract field with a format: money (amount, currency, the currency's decimals), date (Gregorian, with Hijri if chosen), quantity, percent, **amount in words** |
| Table | Repeats over a list (the lines): columns, widths, header repeated on each page, subtotals per group, page-break rules, a footer row |
| Image | Logo, stamp, signature from the brand profile, or a company attachment |
| Barcode / QR | A code from a field; the QR block for e-invoicing is reserved and empty until ADR-0002 is lifted |
| Group | A box with a border or fill from token names; a two-column or bilingual side-by-side layout |
| Condition | Shows a block only when a rule on contract fields is true, or only in one language variant |
| Page break | Forced or avoided around a group |

Rules: no scripts, no external addresses, no free HTML in a published template; styles use token names (colour, type scale, spacing) and nothing else (platform rule 8). The model compiles to HTML and a print stylesheet. Direction is set per block, with the document language as the default; numbers and Latin names inside Arabic text keep their own direction.

### 4.3 The designer

1. Delivered templates cannot be edited. A company administrator (or the process owner of the document) **copies** one and opens the copy in the designer, in the browser.
2. The designer shows the page with blocks placed on it and the contract's fields in a side list. Left-to-right and right-to-left previews are both on the screen; the preview can use **sample data** or **a real record the designer may read**, and can show the English, the Arabic and the bilingual variant.
3. **Checks before publishing:** every *required by law* field of the document type is placed (a tax invoice needs the seller's and the buyer's VAT numbers, the totals by rate, the date and the number); no field is used that the contract no longer has; every text block exists in both languages when the template is bilingual; a test render succeeds in each language; no page overflows a table cell. A failing check blocks publishing and names the block.
4. **Publish** goes through a change set like a screen change; the approver sees a **visual difference** (old and new page images) and the list of changed blocks. Each publish is a new immutable version with an effective-from date (Riyadh). A document posted before that date reprints with the version it used.
5. A company may keep several templates per document type (for example a short and a long invoice); output rules choose between them (reporting specification §4.1).

### 4.4 Rendering

1. A render request names the template version, the record, the language variant and the reader. The service builds the data contract as that reader, compiles the HTML, and renders it to PDF with the **headless browser** in the worker.
2. **Fonts** are bundled with the worker (an open-licence Arabic and Latin family and a monospaced one for codes); a template cannot load another font. The bundle has a version that is recorded with the render, so a reprint uses the same shaping.
3. **Arabic:** the browser's text engine does shaping and joining; line breaking and justification are tested; numbers inside Arabic text follow the company's **digit setting** (Western digits by default for business documents, Arabic-Indic available).
4. **Amount in words** follows the currency's dated configuration: unit and subunit names in both languages, the number of decimals (2 for SAR, 3 for JOD and OMR), singular, dual and plural forms for Arabic. A currency without that configuration cannot print in words.
5. **Dates** are Gregorian business dates in Riyadh time; a Hijri date (Umm al-Qura) may be shown beside it and is computed for display only.
6. **Speed:** a single document renders in the request when it takes under 3 seconds; anything slower, and every batch, runs as a background render job and is delivered by notification. A pool of browser pages is reused, and a render has a time limit.
7. **Safety:** the browser runs without network access and without script execution in the template; field values are escaped; the PDF has no active content.

### 4.5 Originals, copies and drafts

1. For a **legal document type** (invoice, credit note, receipt, payment voucher, and those a module marks) the **first print after posting** stores two things with the document: the **snapshot** (the data contract as printed) and the **original PDF**. The print log row is copy number 0.
2. Every later print renders from the **stored snapshot** and the template version recorded at the first print, marked **copy n** with the date and the person. Because the snapshot is stored, a reprint is exact even if the party's address or the product's name has since changed.
3. An **unposted** document prints with a **draft** watermark and no number it does not yet have. A **cancelled or reversed** document prints with its status.
4. The marking cannot be removed from a template of a legal type.

### 4.6 Letters

1. A **letter template** is a template whose data contract is a record (an employee, a party, an agreement) plus free merge fields. It has the same blocks, a brand profile, and a signatory block.
2. A user with the right opens *Issue letter* on the record, picks the template and fills the free fields. The preview is exact.
3. **Issue** is a command: it takes a number from the letter series (numbering), renders and stores the PDF, writes an **issued letter** record linked to the record, and adds it to the record's attachments. A letter type can require **approval** by the workflow engine before it is issued (for example a salary certificate).
4. An issued letter never changes; a correction is a new letter that references the old one, which is marked *replaced*.
5. Letters can be sent through notifications or the portal like any document.

### 4.7 Batches (for example payslips)

1. A **render batch** names a template, a list of records (for example the month's approved payslips), and a delivery: to each record's owner through the portal, or a link by notification. The batch runs in the background, one render per record, each **as a render for its owner**, never as the person who started it.
2. **Confidential types** (payslips, appraisals, contracts) are never attached to an email by default: delivery is a portal entry or a link that needs sign-in. The module marks a type confidential in its data contract.
3. Failures are per record and listed with a retry; the batch is done when every record is delivered or its failure is accepted. Every render is in the print log with the batch id.
4. A combined file of all documents is produced only on request, needs `print` on every record, and is logged as an export.

### 4.8 The brand profile

1. A **brand profile** belongs to a company, or to a business line within it. It holds logo variants (colour, white, mark), the legal block (names, registration, VAT, address, in both languages), bank details to print, stamp and signature images, a footer text, and the **names of the tokens** it uses for accent and text colours.
2. Algonova's own profile uses the Algonova tokens. A solution built for a client may carry that client's profile; its colours are **dated configuration with a source** and are stored as token values in the profile, never as raw colours inside a template (platform rule 8).
3. Images are stored in the company's files and checked for size and type; a profile cannot point to an outside address.

### 4.9 Reports: parameters, variants and layout

This extends the report builder (reporting specification §4.4); it does not add free SQL.
1. **Parameters** are typed definitions on the report: type (date, period, amount, list, multi-list, entity reference, yes or no), a default, whether required, and dependencies (a branch list that depends on the company). Date defaults are named and computed in Riyadh time: *today, this month, last month, quarter to date, financial year to date, last financial year*. Banding such as receivables aging comes from dated configuration chosen by a parameter, not typed into the report.
2. **Variants:** a person saves a set of parameter values under a name, personal or shared with a role. A subscription runs a variant.
3. **Layout:** grouping to several levels, subtotals and grand totals, a **cross-tab** (one dimension across the top, with totals), a chart (bar, line, pie) over the grouped result, **calculated columns** with the expression service (arithmetic, comparisons and totals; no SQL, no scripts), **conditional colours** from thresholds, and a link from a cell to the records behind it (drill-down).
4. **Currency:** a report column shows amounts per currency; a total is shown per currency unless the report converts at a dated rate and shows the rate date (platform rule 5).
5. **Large results:** a screen shows the first page and the total count; PDF output has a row limit set by the company (default 5,000 rows); beyond it the report runs as a background job or is exported to a file.

### 4.10 Output forms of a report

- **PDF:** the report's print layout (landscape for wide tables, header with company, title, parameters and Riyadh date and time, repeated column headers, page numbers). Rendered by the same service as documents.
- **Excel:** real numbers with number formats, a currency column next to amounts, frozen headers, the sheet set right-to-left for Arabic, parameters on a second sheet.
- **CSV:** UTF-8 with a byte-order mark so Arabic opens correctly; one header row in the chosen language; amounts as plain decimals; formula-looking text is neutralised.
- **Screen:** the same layout in the page, with the same drill-down.

### 4.11 The delivered library and its order

1. Each module's specification lists its print outputs (section 7); this service owns none of them. The engine delivers the **document families** every module reuses: *business document* (header, party, lines, totals), *statement* (opening, movements, closing), *register or list*, *form or certificate*, *letter*, and *label*.
2. The earlier system's 601 layouts are sized per module in the provenance note: Human Resources 89, Sales 73, Accounting 59, Cash and Banks 47 and Procurements 39 are the largest groups. Each is **requirement-checked** by its module (does the new output carry the same information?), not converted.
3. Order: the first templates are those finance needs for the parallel run (customer invoice, credit note, receipt, payment voucher, statement of account), then payslip and letters with People, then the rest in roadmap order.

### 4.12 Testing templates

Each delivered template has **golden pages** (page images from fixed sample data) for English, Arabic and bilingual, compared in CI with a tolerance. A template change that alters a page fails the check until the golden pages are updated in the same change set, which makes the difference visible to the reviewer.

## 5. Data model (`reporting` schema)

Objects already in the reporting specification are **extended** (*ext*); the rest are **new**.

| Object | Key fields | Notes |
| --- | --- | --- |
| **print_data_contract** | document_type, version, fields (json: key, label_en/ar, type, required_by_law, confidential), compatible_from | Declared in code; global |
| **print_template** *(ext)* | adds: kind (document, statement, list, form, letter, label), brand_profile, digit_setting, signatory_roles | |
| **print_template_version** *(ext)* | adds: model (json blocks, page set-up), contract_version, effective_from, golden_pages, font_bundle | Body is compiled from the model; immutable once published |
| **brand_profile** | company, business_line, name_en/ar, logos, legal_block (json), bank_block, stamp_ref, signature_ref, footer, token_names | Colours are token names |
| **document_snapshot** | company, document_type, record_id, contract_version, data (json), data_hash, pdf_ref, template_version, created_at | Created at the first print of a legal document; immutable |
| **print_log** *(ext)* | adds: batch, snapshot, render_ms, language | Append-only |
| **issued_letter** | company, template_version, record_ref, number, merge_data (json), pdf_ref, status (issued, replaced), replaces, issued_by/at, workflow_instance | Numbered by the numbering service |
| **render_job** | company, kind (single, batch), template_version, requested_by, records (count), status, delivered, failed, started_at, finished_at | |
| **render_item** | render_job, record_ref, owner, status, pdf_ref, error | |
| **report_parameter** | report, key, label_en/ar, type, default_expr, required, depends_on, list_source | |
| **report_variant** | report, owner or shared_role, name, values (json) | |
| **report** *(ext)* | adds: layout (json: groups, subtotals, cross-tab, chart, calculated columns, colour rules), print_layout (json), pdf_row_limit | |
| **report_snapshot** | company, report, variant, run_by, run_at, rows, file_ref | Only for heavy reports run in the background |

Standard columns are implied. Every table is row-level secured on `company_id`; templates and contracts delivered by Algonova have `company_id` null and are read-only to companies.

## 6. Rules

1. **As the reader.** Every document and report is rendered with the reader's rights; batches render as each record's owner.
2. **One path.** Print, email attachment, portal download and notification attachment all call the same render service; no module renders on its own.
3. **Legal fields.** A template of a legal type cannot be published without its required fields; copy marking cannot be removed.
4. **Faithful reprint.** A posted legal document reprints from its stored snapshot and template version, and the original PDF is kept.
5. **Exact numbers and currency.** Amounts print with their currency and decimals; totals never add across currencies without a dated rate and the rate date.
6. **Both languages, both directions.** Every label, text block and message exists in Arabic and English; templates are previewed and golden-tested in both.
7. **Tokens only.** Colours, spacing and type come from design tokens by name; a template that needs a colour the tokens lack is refused.
8. **No active content.** No scripts, no outside addresses, no embedded fonts from outside the bundle in templates or output files.
9. **Dates.** Business dates in Riyadh time; Hijri for display only.
10. **Retention.** Snapshots and original PDFs are kept as long as the document (accounting retention, dated configuration); renders of drafts and report snapshots for 30 days; the print log follows the audit service's retention for the access log.
11. **Secrets and keys.** No key or credential appears in a template or its output; signature and stamp images are company files with access control.

## 7. Events

- Publishes: `reporting.template.published`, `reporting.letter.issued`, `.replaced`, `reporting.render.batch_done`, `.failed`, `reporting.document.printed` (reporting specification).
- Listens to: `document.posted` (offers the original print), `metadata.field.*` (the contract and templates that use a custom field), `workflow.instance.approved` (to issue an approved letter).

## 8. Screens and authority

**Screens**
- **Template library** (by document family and module) and **template designer** (page, blocks, side list of fields, the checks panel, the language previews, the visual difference).
- **Brand profiles.**
- **Print and Send** panel on every document (existing), now showing original or copy.
- **Issue letter** page on a record; **Issued letters** list and page.
- **Render batches** monitor.
- **Report designer** (parameters, layout, cross-tab, chart, calculated columns) over the existing report builder; **variants**; **report run** page.

| Role | May |
| --- | --- |
| Any user | Print and export what they have `print` and `export` on; run reports and variants they may read; issue a letter type they are allowed |
| Process owner | Copy and edit templates of their document types, through change sets; shared reports and variants; letter types and their approval |
| Company administrator | Brand profiles; output rules; any template of the company; render batches |
| Auditor | Read the print log, snapshots, issued letters and render jobs |

New permission actions on the catalogue: `design` (on a template or report), `issue_letter`, and `print_batch`.

## 9. Migration

- Layouts are rebuilt, never converted. Each module checks its outputs against the earlier list for the same information.
- **Documents already issued** in an earlier system are not re-rendered. Their PDFs, if available, are attached to the migrated record as files marked *issued before go-live*; the print log starts at go-live.
- Brand assets are loaded into brand profiles from the existing logo files.

## 10. Acceptance checks

1. A sample document prints from one template in Arabic, English and bilingual, laid out right to left where it should be, with amounts in their currency and decimals, and digits as the company setting says.
2. Amount in words is correct in both languages for SAR (2 decimals) and for JOD and OMR (3 decimals), including dual and plural Arabic forms, and a currency with no configuration refuses to print in words.
3. A template missing a required legal field, using a removed field, or missing an Arabic text block in a bilingual template cannot be published, and the check names the block.
4. The first print of a posted legal document stores a snapshot and the PDF and is copy 0; the second is marked copy 1 and renders from the snapshot; changing the party's address afterwards does not change a reprint.
5. A reader without the right to a field sees a dash for it in the PDF and in the preview.
6. A batch of 200 payslips renders in the background, each as its owner; one failure is listed with a retry; no payslip is attached to an email; a user cannot open another employee's.
7. An issued letter takes the next number from its series, is stored as a PDF on the record, needs approval where the type says so, and a correction is a new letter marking the old one *replaced*.
8. A report with typed parameters, a default of *financial year to date* in Riyadh time, a saved variant, two grouping levels, a cross-tab and a coloured threshold column gives the same totals as a manual count; a drill-down lists exactly the records behind a cell.
9. A report over two currencies shows a total per currency, or a converted total with the rate date; a missing rate shows a warning and no guessed value.
10. The Excel file has real numbers, a currency column and a right-to-left sheet for an Arabic report; the CSV opens in a spreadsheet with Arabic text intact; a cell starting with `=` opens as text.
11. A template with a script, an outside image address or a raw colour is refused; the rendered PDF contains no active content.
12. A change to a delivered template that alters a page fails the golden-page check until the pages are updated in the same change set.
13. RLS: company B cannot read company A's templates, brand profiles, snapshots, original PDFs, issued letters, render jobs, reports or variants.

## 11. Decisions taken (owner, accepted in full, ADR-0014)

1. **Accepted.** **Block designer, not free HTML.** *Recommended:* companies edit templates with blocks and token names only; Algonova builds the delivered templates in the same model. The alternative is to let administrators write HTML, which is more flexible but lets a template load outside content, break Arabic layout, and bypass the legal-field check.
2. **Accepted.** **Store the original PDF and the data snapshot of every legal document.** *Recommended:* yes, at the first print after posting (around 100 KB each). The alternative is to re-render from live data with the old template, which is cheaper but cannot show the document exactly as issued once a party or product changes.
3. **Accepted.** **Letters are numbered, stored and optionally approved.** *Recommended:* an issued-letter record with its own number series and an approval where the type requires it (salary certificates, experience letters). The alternative is to print letters like any document with no record, which leaves no proof of what was issued.
4. **Accepted.** **Payslips and other confidential documents are delivered through the portal or a sign-in link, never as email attachments.** *Recommended:* as in §4.7. The alternative is a password-protected PDF by email, which is familiar but depends on every employee keeping a shared password secret.
5. **Accepted.** **First build slice.** *Recommended:* (a) the render service with bundled fonts and the Arabic rules, the data contract for the finance documents, the template model with a minimal block set, golden-page tests, the print log, snapshot and original storage, and four delivered templates (customer invoice, credit note, receipt, statement of account); (b) the designer with checks, versions and the visual difference, and brand profiles; (c) letters and batches with People; (d) the report layer in phase 08 with the KPI engine. **Deferred:** labels and barcodes, the e-invoice QR content, chart types beyond bar, line and pie, per-template font choice, and password-protected PDFs. The alternative is to build the report layer first, which gives more reports sooner but leaves the legal invoice unprintable at the finance parallel run.
