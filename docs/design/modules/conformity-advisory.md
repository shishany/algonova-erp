# Conformity Advisory — الاستشارات والمطابقة

| | |
| --- | --- |
| **Group** | Industry solutions (`docs/module-catalogue.csv` #145) |
| **Schema** | `conformity` |
| **Phase** | 04 (the whole edition: it moves across with Algonova's operations) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0008) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0008) |

## 1. Purpose and scope

Conformity Advisory is Algonova's edition for product conformity in Saudi Arabia. Algonova helps importers, local factories and logistics companies classify their products under the customs tariff, register them and obtain certificates through the national product safety platform (SABER) and the conformity bodies, keep those certificates renewed, and act on regulation changes. The edition adds its own records (tariff knowledge, the product library, certificates, notices, evidence) to the core platform. It never keeps its own clients, requests, jobs or prices: those are `parties.md`, `requests-and-jobs.md`, `agreements-and-renewals.md` and `products-and-services.md`, with the business line *conformity advisory*.

**In scope**
- Client profile for conformity work (client type, platform account reference) and end clients of logistics companies.
- The customs tariff: versions, uploads with preview, what Algonova knows per code (regulation, platform category, base certificate, add-ons), remembered mappings from foreign codes.
- HS classification assessments prepared outside and checked inside, with questions to the client.
- The product library: trademarks and the clients' spellings, manufacturers, client products, models, and **product sheets** in the platform's field order with copy buttons.
- Client registrations on the platform.
- Conformity details on requests (end client, supplier, bill of lading) and jobs (conformity body office, scheme, test report, models); the job sheet upload.
- Certificates: types, register, validity, reminders, renewal steps, renewal requests, portal view; shipment certificates.
- Regulation notices: affected codes, affected products and clients, tracking, held client messages.
- Evidence from published conformity data: a local reference copy, searches, evidence decisions per model, the compliance pre-check service.

**Out of scope**
- Clients, contacts, deals, agreements, requests, jobs, prices, billing and commission: the core modules named above.
- Customs declarations, import licences and restricted-country checks: trade compliance (#166, on demand), which will link to this edition's codes.
- Submitting to the national platform or to conformity bodies automatically: no programmatic interface is available; staff submit by hand with the copy buttons.
- A direct call to an AI service for assessments: the AI assistant (phase 09), decision 3.

**Depends on:** the core (commands, numbering, workflow, collaboration, notifications, scheduler and worker, integration uploads, portal), `parties.md` (clients, end clients, conformity bodies as parties), `products-and-services.md` (the conformity services Algonova sells), `requests-and-jobs.md`, `agreements-and-renewals.md`, `organisation.md` (business line), reference data (countries).

**Used by:** CRM (accounts show certificates and products), dashboards (phase 08), trade compliance (on demand).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Tariff line | بند التعريفة | A 12-digit code of the Saudi customs tariff in one tariff version |
| Code knowledge | معلومات البند | What Algonova knows about a tariff line: technical regulation (or not regulated), platform category, base certificate, add-ons, verification |
| Foreign code mapping | ربط رمز أجنبي | A manufacturer's code of another country remembered against the Saudi line chosen for it |
| Assessment | تقييم التصنيف | A structured classification proposal for a product and model, checked and decided by staff |
| Client product | منتج العميل | A product a client imports or makes (not a product Algonova sells) |
| Model | الطراز | A model or part number of a client product |
| Trademark spelling | تهجئة العلامة | How a client's trademark is spelled on the platform for that client |
| Product sheet | بطاقة المنتج | Product + model + trademark + manufacturer + country of origin, in the platform's order, ready to copy |
| Registration | تسجيل المنتج | A client's product registration on the platform |
| Conformity body | جهة تقويم المطابقة | A body that issues certificates; a party with that role, with offices |
| Certificate | شهادة | A product certificate issued to the client (for example a product conformity certificate or a self declaration) |
| Shipment certificate | شهادة إرسالية | A certificate for one shipment; it closes the job and never renews |
| Regulation notice | إشعار لائحة | A recorded change of regulation for some tariff codes, with an effective date |
| Evidence | دليل | A recorded check of a model against published conformity data, with a final decision |
| Pre-check | الفحص المسبق | The client-visible service of checking models against published data before submission |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/conformity-advisory.md`).

## 3. Business processes

```mermaid
flowchart LR
  C[Client party<br/>+ conformity profile] --> R[Request<br/>end client, supplier,<br/>bill of lading]
  R --> S[Job sheet upload<br/>one row per model]
  S --> L[Library: product, model,<br/>trademark, manufacturer,<br/>sheet drafts]
  S --> J[Jobs: certificate groups,<br/>HS, registration, pre-check]
  J --> H[HS code decided]
  J --> E[Evidence checked]
  J --> I[Issued → certificate]
  I --> Z[Register: reminders]
  Z --> N[Renewal request] --> R
  T[Regulation notice] --> P[Affected products<br/>and clients]
```

### 3.1 Client profile and end clients

1. Every conformity client is a customer party. The edition adds a **client profile**: client type (importer, local factory, logistics or broker, other), platform account reference (a username or account number, **never a password**), the client's operations contact, and notes.
2. A **logistics or broker** client may have **end clients**: parties linked by *end client of* (`parties.md` §4.3). End clients have their own profile, trademark spellings, products and registrations, but no requests, jobs, agreements, prices or portal users of their own; billing stays with the logistics company. Once a party has end clients its type stays logistics, and an end client can never become a logistics company.

### 3.2 Tariff and code knowledge

1. A conformity admin uploads a new **tariff version** (spreadsheet from the customs authority). The upload is read in the browser or worker, never stored as a file (name and checksum kept), and previewed: new, changed, missing and unchanged lines, and which of Algonova's records use changed or missing lines. Applying runs in steps so that no single call is long (integration service upload pattern). Lines missing from the new version stay, marked *not in latest*.
2. The tariff is the only code list: nobody types a code. Every code field picks a 12-digit line of the latest version; search accepts 6 to 12 digits with dots and spaces, falling back to the longest existing prefix, or Arabic and English words.
3. **Code knowledge** is kept per line, dated, with history: technical regulation (or *not regulated*), platform category and link, base certificate, add-ons, notes, verified by and on, replaced by and on. Any conformity staff may record a code's regulation once; changing recorded or verified knowledge needs a conformity admin.
4. **Foreign code helper:** for a manufacturer's code and country, the helper ranks a remembered mapping first, then the longest shared prefix, then similarity to the product name. A choice is remembered for every client.
5. A client product's saved code is **locked once filled**. After a tariff change, a conformity admin may replace the code on the products that use the old one from *Review codes*, with a reason; each product keeps old code, new code, reason, who and when. Any staff may confirm that the old code is still valid.

### 3.3 Classification assessments

1. From a product, a model, a request line or the codes page, staff choose the product, models and optionally client and request. The platform builds the **assessment prompt** from a versioned template: what is known, the general interpretative rules in order, Saudi 12-digit lines only, never invent a code, ask when information is missing, and the exact answer format.
2. The answer is prepared outside the platform and **pasted or uploaded as structured data** (at most 200 KB), stored with the model and the format version. One assessment per product and model is current; a new one supersedes the old (kept).
3. The assessment page checks every candidate code (in the latest tariff or loudly not, wording, replaced, regulation, base certificate, where used) and shows the heading's lines, the reasoning, assumptions, evidence, earlier decisions on similar products, and missing information as questions.
4. **Decide:** any conformity staff choose a candidate or any tariff line, with a reason. The product gets the code with its history. Changing a decision needs a conformity admin.
5. **Ask the client:** chosen questions (and staff's own) go to the client's portal on the request. When all are answered, the assessment reopens and its owner is notified.

### 3.4 Requests, job sheets and conformity jobs

1. A conformity request carries a **request file** on its edition detail: end client, supplier and bill of lading. The subject is built as *end client | supplier | bill of lading* unless typed. Staff and the client's portal users can add a new end client from the form.
2. The **job sheet** (one row per product model; `requests-and-jobs.md` §3.8) is uploaded for one open request whose number every row carries. On upload:
   - text is normalised to the platform's English (umlauts and accents spelled out, dashes and quotes made plain) and every change is shown;
   - products, trademarks, models, manufacturers and countries are matched; missing ones are created as **drafts**, with the product sheet when all five parts are known;
   - each **certificate group** becomes one job with one job-model line per row; a *self declaration* group becomes one registration job, whose outcome *issued with a number* creates the self-declaration certificate, and *issued without a number* is registration only;
   - per model, *classification needed* creates one classification job and *registration needed* one registration job (never a second for the same model on the request); they take the group's owner and due date, are not prerequisites, and complete when the group is issued or completed;
   - each row of a *compliance pre-check* group is its own pre-check job (§3.8);
   - each group is applied whole or not at all; uploading again updates rather than duplicating.
3. **Conformity jobs** use the business line's sub-stages: *preparing* (in progress), *waiting for client* (waiting), *submitted on the platform* (in progress), *with the conformity body* (waiting), *issued* (completed), *rejected* (completed, outcome rejected). A job records the conformity body office, scheme, test report date, platform request number and its models.
4. A job *with the conformity body* longer than the dated maximum (default 5 days) notifies its owner and the operations mailbox once per waiting period.
5. The job page shows a **copy panel** with the job's product sheets in the client's spelling. Internal **case notes** stay on the job and are never shown to another client.

### 3.5 Certificates

1. **Types** (configuration, conformity admins): name, whether it renews, its renewal service, default validity, whether it is a shipment certificate. Types are deactivated, never deleted; an *other* type always exists.
2. Setting a job to *issued* with a certificate number creates its certificate: number, type (the type whose service is the job's), issue and expiry dates (an empty expiry is computed from the validity), the certificate file or a secure link, linked to the job, request, client, end client, product, models and sheet. A service without a certificate (classification, registration only) is issued without one.
3. A certificate may also be added on the register without a job, or imported from a conformity partner's spreadsheet (preview, skip rows already in the register or repeated, list unknown clients and unreadable dates; dates read day / month / year unless the second number is above 12).
4. Numbers are compared without spaces, dashes or case: a duplicate warns and links the existing certificate; *save anyway* is recorded. Number and dates are locked once filled; corrections go through a change request.
5. **Reminders** for renewable certificates are computed from the validity: 1 year or more → 60, 30 and 7 days before expiry; 3 to 6 months → 30, 14 and 3; 2 months or less → 14, 7 and 2 (dated configuration). Each is sent once to the operations mailbox and in-app to the certificate's owner (the job owner, else the client's owner). A certificate added late gets only the latest reminder already due.
6. **Renewal steps**, each kept as an event with date and note: *contacted*, *renewal requested*, *renewed* (with the new certificate, which must be in the register for the same client, issued no earlier), *not renewing* (reason), *expired* (only after the expiry date), *reopen*. *Due* and *overdue* are computed from the dates; the stored state changes only when someone records a step.
7. **Renewal requested** creates, once per certificate (unless that request is cancelled or declined), a request for the same client with the type's renewal service, the certificate's sheet, product, models and code on the line, linked to the certificate. The usual review, prices and agreement rules apply.
8. **Assign** creates one task for a person, due 30 days before expiry (not before today); renewed, not renewing or expired closes it.
9. Open renewable certificates expiring in the next 12 months appear in **expected income** at the client's price for the renewal service on the day.
10. **Portal:** the client sees its own certificates (number, type, product, models, issued, expires, days left, a client-facing state, the file) and can **request renewal**, which creates the same request as step 7 as the client, and notifies the owner and the operations mailbox.

### 3.6 Shipment certificates

A shipment certificate is recorded on its job when the job is set *issued*, closes the job, shows on the job, the request file and the client portal, is searchable, and never enters the register or the renewals.

### 3.7 Regulation notices

1. Conformity staff record a **notice**: affected codes (12-digit lines or prefixes, pasted or picked), announcement date, effective date (default + 30 days), from and to regulation, required certificate, source link and notes.
2. Saving lists every affected client product with its clients and end clients, notifies each product's owner, and sends one message to the operations mailbox.
3. Tracking per product: *notified* → *client decided* (certify or stop importing) → *certified* (a certificate of the client or its logistics company) or *closed*. A countdown shows on the client, product and request pages.
4. On the effective date the scheduler switches the codes' knowledge (regulation, base certificate, note) with history.
5. Messages to clients (portal and email) are prepared but **held** while the company setting *send regulation notices to clients* is off (default off); held messages are released when it is switched on.

### 3.8 Published conformity data, evidence and the pre-check

1. The conformity authority publishes datasets (for example recognised test certificates, quality mark licences, energy and water labels, tyre and vehicle labels, the standards list). The edition keeps a **reference copy** of each dataset: the records as published plus normalised search keys, the dataset date and a refresh log (who, started, finished, records expected and received, errors).
2. **Refresh** runs as a job in the local worker (ADR-0001), which reaches the source from Saudi Arabia; the source refuses servers abroad. At most 5 calls per second, page by page; only list names and page numbers are sent, never client data. A new copy is built beside the live one and **switched per source** when complete. Because the copy is public reference data that can be downloaded again, the previous copy of a source is removed after the switch; the refresh log keeps its counts. This is the only removal in the edition: company records are never deleted.
3. The pre-check page warns when a copy is older than 14 days; conformity admins are reminded when a source has no copy or the oldest copy is older than 7 days (dated configuration).
4. **Searches** (single model, all models of a request, a client's unchecked models, and every row of a job sheet preview) query the copy with each source's matching rules. Every result says "Source: <dataset> (<dataset date>), copy of <date>". Results are **leads**, worded "found in the published <dataset>: get the certificate before deciding"; never "no certificate exists".
5. **Evidence** per model: *use this record* creates a candidate match (source, record fields, dataset date, how it matched); *not in the published data* is saved in one click. A **decision** is *covers this model* (certificate link required), *does not cover this model* or *needs more information* (reason required). A decision is **final**: a new check is a new record; records are deactivated by conformity admins, never deleted.
6. *Needs more information* adds "evidence for <model>" to the job's missing details until a newer decision. *Covers* evidence with an expiry reminds the job owner 45 days before (dated configuration).
7. Evidence is saved against a library model only when model number and trademark (or product, when the source has no trademark) match exactly one library model; in doubt nothing is attached automatically.
8. The **compliance pre-check** is a service sold per model (price set by the owner; no price until set, and the request line says so). A pre-check job completes on its own when every model on it has a decision from a check on that job, and cannot be completed before. The client portal shows only "checked on <date>: covers / does not cover / more information needed" per model.

## 4. Data model (`conformity` schema)

Tariff versions, tariff lines, code knowledge, foreign code mappings, regulations, the published-data copy and the countries list are **reference data** shared by all companies (`company_id` null, written only by their commands, readable by conformity staff of any company that has the edition). Everything else is company data with the standard columns.

### 4.1 Reference data

| Object | Key fields | Notes |
| --- | --- | --- |
| **tariff_version** | issued_on, file name, checksum, loaded by / at, line count | |
| **tariff_line** | code (12 digits), version, description_en/ar, heading, duty, in_latest, replaced_by | |
| **code_knowledge** | code, regulation (→ regulation or *not regulated*), platform_category, platform_link, base_certificate_type, add_ons, notes, verified_by / on, valid_from, valid_to | Dated; history kept |
| **regulation** | code, name_en/ar, authority, link | |
| **foreign_code_mapping** | foreign_code, country, chosen code, chosen by / at, uses | |
| **published_source**, **published_record**, **refresh_log** | source key, dataset date, record (json), search keys; refresh counts and errors | §3.8; replaced per source |

### 4.2 Library and client records

| Object | Key fields | Notes |
| --- | --- | --- |
| **client_profile** | client party, client_type (importer, local_factory, logistics, other), platform_account_ref, operations contact | One per party; end clients included |
| **manufacturer** | name (platform English), country, status (draft, verified) | |
| **trademark** | name, manufacturers, status | |
| **trademark_spelling** | trademark, client party, spelling (kept exactly, end spaces trimmed) | Per client |
| **client_product** | name_en/ar, code (→ tariff line, locked once filled), status (draft, verified) | Shared across the company's clients |
| **client_product_link** | client party, client product, first seen (request or registration) | |
| **model** | client product, model number, description, status | |
| **product_sheet** | product, model, trademark, manufacturer, country of origin, status (draft, verified), verified by / at | Platform English checked in the browser and the database; a verified sheet is edited only by conformity admins |
| **code_history** | client product, old code, new code, reason, by, at | |
| **registration** | client party, product, models, platform reference, registered on, status | |

### 4.3 Work details

| Object | Key fields | Notes |
| --- | --- | --- |
| **request_detail** | request (1–1), supplier, bill_of_lading | End client is on the core request |
| **job_detail** | job (1–1), conformity body office (→ party), scheme, test_report_date, platform_request_no, certificate group label | |
| **job_model** | job, model, product sheet | |
| **assessment** | product, model, client, request, prompt template version, answer (json), status (open, waiting for client, decided, superseded), decided code, reason, decided by / at | |
| **assessment_question** | assessment, text en/ar, answer, answered by / at, shown to client | |

### 4.4 Certificates and notices

| Object | Key fields | Notes |
| --- | --- | --- |
| **certificate_type** | key, name_en/ar, renews, renewal_service (→ product), default_validity, is_shipment | Configuration |
| **certificate** | number (locked once filled), normalised number, type, client, end client, job, product, models, sheet, conformity body office, scheme, issued_on, expires_on, validity, file, state (active, contacted, renewal_requested, renewed, not_renewing, expired, used), owner, partner text fields (when the library has no match) | Due and overdue computed |
| **certificate_event** | certificate, step, date, note, new certificate, request, by | Append-only |
| **reminder_band** | validity from / to, days before (set), valid_from, valid_to | Dated configuration |
| **shipment_certificate** | job, number, issued_on, file | |
| **regulation_notice**, **notice_code**, **notice_item** | announced_on, effective_on, from / to regulation, required certificate, source; codes or prefixes; per product: client, end client, state, decided_on, certificate | |
| **evidence** | model, client, job, source, dataset date, copy date, record (json), match kind, decision (candidate, covers, does_not_cover, needs_more_info, not_in_data), reason, certificate link, expires_on, active | Final once decided |

## 5. Rules and calculations

1. **Edition rule:** no client, request, job, agreement or price table in this schema; the edition writes core records only through their commands and listens to their events.
2. **Codes** are 12-digit lines of the latest tariff version; a product's code is locked once filled (§3.2 rule 5).
3. **Platform English:** sheet fields are checked against the allowed character set in the browser and in the database; spellings are kept exactly, end spaces trimmed.
4. **Certificate numbers** are unique per client and type after normalisation (spaces, dashes, case), with a recorded *save anyway* exception.
5. **Reminder days**, waiting days, freshness days and evidence expiry days are dated configuration.
6. **Evidence decisions** are final; a new check is a new record.
7. **Client-facing text** never shows internal notes, case notes, owners, costs or evidence records beyond the summary line.
8. **Dates** are Riyadh business dates; validity from the issue date adds months as calendar months.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Product sheet verification | client type, new manufacturer or trademark | Conformity admin |
| Code replacement after tariff change | products affected | Conformity admin |
| Certificate change request (number, dates) | type, has renewal events | Conformity admin |
| Release held regulation messages | notice, clients affected | Business line manager |

**Events published:** `conformity.tariff.applied`; `conformity.code.knowledge_changed`; `conformity.assessment.decided`, `.question_answered`; `conformity.certificate.issued`, `.reminder_due`, `.renewal_requested`, `.renewed`, `.expired`; `conformity.notice.recorded`, `.effective`; `conformity.evidence.decided`, `.expiring`; `conformity.published_copy.switched`.

**Listens to:** `work.job.status_changed` (issued → certificate; waiting periods); `work.request.created` (request detail); `masterdata.party.merged` (moves profiles, products, certificates).

## 7. Screens, reports and KPIs

**Screens**
- **Conformity overview:** money by stage, jobs by sub-stage, certificates expiring (30 / 60 / 90 days), notices counting down, evidence needing information.
- **Codes:** tariff search with knowledge chips and filters (has regulation, used by our products, not yet reviewed, replaced), code page (customs details, what we know, products and jobs using it), tariff updates (upload, preview, apply, review codes), foreign code helper.
- **Assessments** list and page.
- **Library:** products, models, trademarks and spellings, manufacturers, sheets (with copy buttons and *copy all*), registrations; the pre-check search over the library and the published copy.
- **Certificates:** the organised view (tiles: overdue, expiring in 30, 31–60, 61–90 days, renewal requested, file missing; client → product → certificates with days-left bars), the table view, certificate page (renewal timeline, reminders sent and coming, steps, assignee), partner import and export.
- **Regulation notices** list and page with affected products.
- **Published data** page: sources, copy dates, refresh and log.
- Client page tabs (in the party page): profile, end clients, products, certificates, registrations.
- **Portal:** my products (final code and certificate state), my certificates with *request renewal*, questions to answer, pre-check results.

**Print outputs:** product sheet, certificate list for a client, notice letter to a client.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Certificates renewed on time | Renewed before expiry ÷ renewable certificates that expired or were renewed in the period |
| Days with the conformity body | Mean days in that sub-stage per job, per conformity body |
| Assessments decided | Decided in the period; median days from open to decided |
| Pre-check coverage | Models with a final evidence decision ÷ models on requests in the period |
| Notices acted on | Affected products certified or closed by the effective date ÷ affected products |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Conformity staff (business line member) | Library drafts, assessments and decisions, evidence, code knowledge (first entry), certificates and renewal steps, notices |
| Conformity admin | Verify sheets and knowledge, replace codes, tariff uploads, certificate types, reminder settings, deactivate evidence, refresh published data |
| Business line manager | Approvals; release held client messages |
| Portal user | Their own (and their end clients') products, certificates, questions and pre-check results |
| Auditor | Read everything |

**Row scope:** business lines (`security-and-roles.md` §3.2, ADR-0008) for company data; reference data is readable by conformity staff of every company with the edition.

## 9. Data migration and import

**Upload templates:** tariff version, certificates (partner layout and own layout), library (products, models, trademarks, manufacturers, sheets), registrations, job sheet.

**Phase 04 migration (Algonova's current operations system),** after parties, products and services, agreements and requests and jobs:
1. Tariff versions and lines, code knowledge, regulations, mappings and code history (as reference data).
2. Client profiles and end clients (relationships by `parties.md`); platform account references only.
3. Library: manufacturers, trademarks and spellings, products, models, sheets, registrations, with their statuses.
4. Job details and job models for migrated conformity jobs.
5. Assessments and questions; evidence; case notes as internal job notes.
6. Certificate types, certificates (with partner text fields), renewal events; sent reminders to notification history, future reminders recomputed; shipment certificates.
7. Regulation notices with their items and held messages.
8. The published-data copy is not migrated: the first refresh builds it.
9. Reconciliation: counts per table, certificates per state and expiry month, every product code in the tariff, every job model found.

## 10. Acceptance checks

1. A tariff upload previews new, changed and missing lines and the products using them; applying keeps missing lines as *not in latest*; no step exceeds the call time limit at full size.
2. A product's saved code cannot be changed directly; replacement after a tariff change records old, new, reason, who and when.
3. A job sheet with a row whose request number differs from the others is refused whole; uploading the same sheet twice creates no duplicate jobs; a self-declaration group creates one registration job.
4. Setting a job *issued* with a number creates the certificate of the service's type; a shipment certificate closes the job and never appears in the register.
5. A one-year certificate expiring on 31 Dec gets reminders on 1 Nov, 1 Dec and 24 Dec, each sent once; a certificate added on 20 Dec gets one reminder at once (the 30-day one, not the 60-day one), then the 7-day reminder on 24 Dec.
6. *Renewal requested* creates one request with the renewal service and the certificate's sheet; doing it again is refused while that request is open.
7. A regulation notice lists every client product under the affected codes with its clients; client messages stay held until the setting is on; on the effective date the codes' knowledge changes with history.
8. An evidence decision *covers* without a certificate link is refused; a decided evidence record cannot be edited; *needs more information* shows in the job's missing details.
9. A pre-check job cannot be completed until every model has a decision from that job.
10. A published-data refresh switches one source only when complete and leaves the others untouched; results show the dataset and copy dates.
11. A portal user sees their products, certificates and pre-check summaries, never case notes, evidence records or another client's data; an end client's certificates show to its logistics company.
12. RLS: company B cannot read company A's profiles, library, assessments, certificates, notices or evidence; both read the reference data.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **An edition on the core:** Conformity Advisory keeps only its own records (tariff knowledge, library, certificates, notices, evidence) and uses the core parties, agreements, requests, jobs and prices (decided, ADR-0008). Today this area keeps its own clients, requests and jobs; the alternative moves them as they are and leaves the platform with two models of the same work.
2. **Published conformity data as a local reference copy:** refreshed by a job in the local worker in Saudi Arabia, switched per source, with the previous copy removed as public reference data (decided, ADR-0008). Live calls fail from servers abroad, and a paid hosting region in Saudi Arabia is not approved.
3. **Assessments by pasted structured answers until the AI assistant:** the platform builds the prompt and checks the pasted answer, as today; a direct call to an AI service comes with the AI assistant in phase 09, when its provider is approved (decided, ADR-0008). No paid service is added in phase 04.
