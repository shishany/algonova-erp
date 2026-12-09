# Requests and jobs — الطلبات والأعمال

| | |
| --- | --- |
| **Group** | Projects and services (`docs/module-catalogue.csv` #102) |
| **Schema** | `work` |
| **Phase** | 04 (requests, review, jobs, dependencies, time, interim billing and receipts, re-charged fees, alerts, portal); invoices and posting 05; project management 08 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0008) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0008) |

## 1. Purpose and scope

This module runs the work Algonova sells. A client (or staff on the client's behalf) raises a **request** with one line per service. The business line reviews each line, confirms its price and accepts or declines it. Accepted lines become **jobs**, each with an owner, a due date, a status, a next action and an outcome. The module tracks the time spent, the amount to bill and, until invoicing arrives in phase 05, what was billed and received. The same model serves every business line; an edition such as Conformity Advisory adds its own details to requests and jobs without a second request or job table.

**In scope**
- Requests from staff (email, phone, message, meeting) and from the client portal, with service lines.
- Review: price per line from price determination, decisions (accept, decline, pending), owners, due dates, prerequisites, number of jobs per line.
- Request scope: which services a client may request (§5 rule 2).
- Conversion of accepted lines into jobs, with exact fee allocation when a line is split.
- Jobs: status, business-line sub-stages, waiting reasons, next action, due date, progress, outcome, dependencies, tasks, notes and attachments.
- Time on jobs: timer and manual entries.
- **Interim billing** (until phase 05): the amount billed per job, with the external invoice reference, and receipts against it, with reversals.
- Fees paid on a client's behalf and re-charged with a markup.
- Alerts and digests: overdue jobs, waiting too long; saved views.
- The client portal's requests, work and payments pages.
- Bulk creation of jobs from an uploaded job sheet (the pattern; each edition supplies its sheet).

**Out of scope**
- Issuing tax invoices, credit notes and posting: invoicing and finance (phase 05). From then, jobs are billed by invoices and the interim records become read-only.
- Projects with milestones, health, boards and budgets: projects (phase 08). Phase 04 links requests and jobs to the light project record (`organisation.md`).
- Purchase of materials and subcontracting: phase 06.
- Personal tasks and the "my day" page: core (tasks on any record) and dashboards (phase 08).
- What a business line's job means technically (for example a certificate): the edition (`conformity-advisory.md`).

**Depends on:** the core (commands, numbering, workflow, collaboration, notifications, document flow, scheduler, integration uploads), `parties.md`, `products-and-services.md`, `organisation.md`, `currencies-and-rates.md`, `tax-codes.md` (tax shown on the request total), `agreements-and-renewals.md`.

**Used by:** CRM (won deals create requests; lifecycle reads requests), commission (receipts earn commission), Conformity Advisory (requests and jobs with conformity details), finance (billing in phase 05), HR timesheets (phase 07), dashboards (phase 08).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Request | طلب | What a client asks for at one time, with one line per service |
| Request line | بند الطلب | A service, quantity and agreed unit price, with a decision |
| Decision | القرار | Per line: pending, accepted or declined (with a reason) |
| Job | عمل | One unit of work created from an accepted line: owner, due date, status, outcome |
| Split | تقسيم | Creating several jobs from one line; the line's fee is divided between them |
| Prerequisite | متطلب سابق | A line whose jobs must finish before another line's jobs start |
| Status | الحالة | Not started, in progress, waiting, completed, cancelled |
| Sub-stage | المرحلة الفرعية | A business line's own step inside a status (for example *with the conformity body* inside *waiting*) |
| Outcome | النتيجة | What the work produced (for example done, approved, rejected, withdrawn), separate from the status |
| Interim billing | الفوترة المؤقتة | The amount billed per job and its receipts, recorded until invoicing exists |
| Re-charged fee | رسوم مستردة | A fee Algonova pays for a client (government, lab, conformity body) and bills back with a markup |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/requests-and-jobs.md`).

## 3. Business processes

```mermaid
flowchart LR
  R[Request submitted<br/>staff or portal] --> V[Review<br/>price, owner, due,<br/>prerequisite, jobs]
  V --> D{Line decision}
  D -- declined --> X[Declined line]
  D -- pending --> V
  D -- accepted --> C[Create jobs<br/>idempotent]
  C --> J[Job: not started]
  J --> P[In progress] --> W[Waiting<br/>sub-stage] --> P
  P --> F[Completed<br/>outcome]
  J -.-> Z[Cancelled]
  F --> B[Billed<br/>interim, then invoice]
  B --> $[Receipts]
```

### 3.1 Raising a request

1. Staff choose the client (a customer party; an end client may be named, and billing stays with its parent), the business line, the contracting company and the channel (email, phone, message, meeting, portal), a subject, and the contact who asked (*requested by*, a contact of the client or the end client).
2. Each **line** is a service and a billable quantity, with an optional description and, for editions, a reference to what the work is about (for example a client product).
3. The service list is limited by the request scope (§5 rule 2). Each line's unit price is proposed by price determination for the client on the request date: an agreement per-use price first, then the client's other price lists, then the standard list (`products-and-services.md` §3.5). A line with no price shows "price to be confirmed".
4. Clients submit the same form from the portal, created as the client, status *submitted*. A client may cancel a request while no line is decided.
5. The request gets its number on submission. A request can come from a won deal (`crm.md` §3.7) or a renewal (for example a certificate renewal in `conformity-advisory.md`); the link is kept in document flow.

### 3.2 Review

1. A **coordinator** (business line admin) reviews each line: subject, quantity, unit price (the agreed price; any change from the proposed price needs a reason), owner (or "use default at conversion"), due date, prerequisite (another line of the same request; loops are refused) and number of jobs (default 1).
2. The coordinator records the **decision** per line: accepted, declined (reason) or left pending. The request's status is computed: *submitted* (nothing reviewed), *in review*, *partially accepted*, *accepted*, *declined* (all lines declined), *cancelled*, *completed* (every accepted line's jobs completed or cancelled).
3. The request total counts each non-declined line once, with accepted and pending totals shown apart, per currency, before tax; tax is shown by `tax-codes.md` determination as information.

### 3.3 Creating jobs

1. **Create jobs** converts every accepted line without jobs. It is idempotent: running it twice creates nothing new.
2. A line with *n* jobs creates *n* jobs and divides the line's fee: each job gets round-down(fee ÷ n) to the currency's decimals, and the last job gets the remainder, so the jobs sum exactly to the line. Splitting never multiplies the quantity or the fee.
3. Each job takes the line's owner, or the default owner chosen at conversion; due date; and the business line's first sub-stage.
4. Once a line has jobs, its service, quantity, price and the jobs' fees are locked. Owners, due dates, next actions and progress stay editable. More scope is a new line, reviewed the same way.

### 3.4 Working a job

1. The owner moves the job through the generic statuses: *not started* → *in progress* ⇄ *waiting* → *completed*, or *cancelled* (with a reason) from any open status. A business line adds **sub-stages** mapped to these statuses (for example *preparing* → in progress; *waiting for client*, *with the conformity body* → waiting; *issued* → completed). The job shows the sub-stage; reports group by status.
2. *Waiting* records what the job waits on: client, third party, another job, internal.
3. **Prerequisites:** a job cannot start while a job of its prerequisite line is open; if the prerequisite was split, all its jobs must be completed. A rejected or withdrawn outcome does not unblock dependants.
4. **Outcome** is recorded on completion from the service's outcome list (for example done, approved, rejected, withdrawn, issued). *Completed* means our work is finished, not that an authority approved it; the outcome says that.
5. **Tasks** on a job have their own assignee, due date and state (open, done, cancelled). Notes, comments, attachments and the required-document checklist of the service come from collaboration.
6. **Time:** the job timer starts and stops a running entry (one running entry per person); manual entries need a date and minutes. Entries are kept per person, job and date.
7. A **cancelled job** leaves the totals: the line counts its fee minus the fees of its cancelled jobs, so a line whose jobs are all cancelled counts zero (kept, never deleted). Reopening a job counts it again.
8. **Reopening** a completed job needs the reopen right and a reason.

### 3.5 Interim billing and receipts (phase 04 only)

1. When a completed (or billable in-progress) job is invoiced in the external accounting system, a user with `work.billing.record` records the **billing**: company, invoice reference, invoice date, amount before tax (default: the job's fee), currency (the request's). A job may have several billings (for example milestones), never more in total than its fee unless an increase is approved.
2. **Receipts** record money received against a job's billing: date, amount, reference. A receipt never takes the total above the amount billed. Receipts are never edited or deleted; a mistake is **reversed** with a reason, which publishes an event that commission follows (`commission.md`).
3. The job's **pay state** is computed: *free* (fee zero), *not billed*, *billed, unpaid*, *partly paid*, *paid*.
4. From phase 05, finance invoices and receipts replace these records; existing interim records stay read-only and are matched to the imported invoices.

### 3.6 Fees re-charged to the client

1. When Algonova pays a fee on a client's behalf (government, lab, conformity body), the user records a **re-charge** on the job: payee, amount, currency, paid on, reference, and the markup percentage valid on that date (dated configuration, default 10%, snapshotted).
2. The re-charge is billed and received like a job billing (§3.5) for fee × (1 + markup ÷ 100), rounded to the currency's decimals. Re-charges and markups never earn commission.
3. Until phase 05 the fee paid is kept as a re-charge record; finance turns it into an expense and a receivable from phase 05.

### 3.7 Alerts, digests and saved views

- **Overdue jobs:** the owner gets the job in the daily digest from its due date; after 3 days overdue a reminder, after 7 days an escalation to the business line's managers (days are dated configuration per business line).
- **Waiting too long:** a business line may set a maximum number of days per waiting sub-stage (for example 5 days *with the conformity body*); the owner and the business line's operations mailbox are notified once per waiting period. A period restarts each time the job returns to that sub-stage.
- **Saved views:** my open jobs, waiting on the client, waiting on a third party, due this week, overdue, done not billed; on requests: requests I coordinate or where I own a line.

### 3.8 Bulk jobs from a job sheet

An edition can deliver a **job sheet**: an upload template (integration service) whose rows create request lines, jobs and the edition's details for one open request. The upload previews every row (new, matched, errors), applies in groups (each group all-or-nothing), keeps an import log on the request, and can be uploaded again without duplicating jobs (keys per group and row). The conformity edition's sheet is in `conformity-advisory.md` §3.4.

## 4. Data model (`work` schema)

All tables are company data with the standard columns. Extendable tables (request, request_line, job) carry `custom`; editions attach their own detail tables one-to-one.

### 4.1 request

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| number / الرقم | text | at submit | Numbering series per company and business line |
| client / العميل | → party (customer role) | yes | Not an end client |
| end_client / العميل النهائي | → party | no | Must be an *end client of* the client |
| business_line | → business line | yes | |
| currency | code | yes | Default: company base currency |
| channel | enum: portal, email, phone, message, meeting, other | yes | |
| subject / الموضوع | text | yes | |
| requested_by | → contact party | no | Contact of the client or the end client |
| coordinator | → user | no | |
| status | enum (computed, §3.2) | — | Stored for search; recomputed by commands |
| project, deal | → project, → crm deal | no | |
| cancelled_reason | text | when cancelled | |

### 4.2 request_line

| Field | Type | Rules |
| --- | --- | --- |
| request, line_no | → request, integer | |
| product | → product (service) | Within the request scope (§5 rule 2) |
| description_en / description_ar | text | |
| quantity | numeric(19,4) | > 0 |
| unit_price | numeric(19,4) | ≥ 0; null while "to be confirmed" |
| price_source | enum: agreement, client_price, standard, manual | With the price list line or agreement line used |
| price_change_reason | text | When the price differs from the proposal |
| decision | enum: pending, accepted, declined | Changed by the decision command |
| decline_reason | text | |
| owner, due_on | → user, date | |
| prerequisite | → request_line (same request) | No loops |
| job_count | integer ≥ 1 | Locked once jobs exist |
| line_amount | numeric(19,4) | Computed: quantity × unit price, minus cancelled jobs' fees |

### 4.3 job

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| number / الرقم | text | yes | Numbering series |
| request_line | → request_line | yes | Jobs created directly get a one-line request, so every job has a line |
| client, end_client, business_line, company, currency | copied from the request | yes | Fill-once |
| product | → product (service) | yes | |
| subject / الموضوع | text | yes | |
| owner / المسؤول | → user | yes | |
| status | enum: not_started, in_progress, waiting, completed, cancelled | yes | |
| sub_stage | → job_sub_stage of the business line | no | Its status must match |
| waiting_on | enum: client, third_party, other_job, internal | when waiting | |
| next_action, next_action_on | text, date | no | |
| due_on / تاريخ الاستحقاق | date | yes | |
| progress_pct | numeric(5,2) | no | 0–100 |
| outcome | → outcome value of the service | at completion | |
| fee / الأتعاب | numeric(19,4) | yes | Allocated at conversion; locked |
| status_changed_at | timestamp | — | Set on every status or sub-stage change |
| completed_on, cancelled_reason | date, text | | |
| project | → project | no | |
| group_key | text | no | Import key from a job sheet; unique per request |

### 4.4 Supporting objects

| Object | Key fields | Notes |
| --- | --- | --- |
| **job_dependency** | job, depends_on_job | Same request; no loops (database rule) |
| **job_task** | job, title, assignee, due_on, state (open, done, cancelled) | Replaced by `tasks.task` linked to the job (ADR-0009, `personal-tasks.md`); phase 04 builds no separate job task table |
| **time_entry** | job, person (user), on (date), minutes, started_at, stopped_at, billable, note | One running entry per person |
| **job_sub_stage** | business_line, key, name_en/ar, status, order, max_wait_days (dated) | Configuration |
| **service_outcome** | product or product category, key, name_en/ar, ends_dependants (bool) | Configuration |
| **job_billing** | job, company, invoice_ref, invoiced_on, amount, currency, note | Interim; read-only from phase 05 |
| **job_receipt** | job_billing, received_on, amount, reference, reversal_of, reversal_reason | Append-only; reversals are new rows |
| **job_recharge** | job, payee (party, optional), fee, currency, paid_on, reference, markup_pct (snapshot), recharge_amount | Billed and received like job billing |
| **request_scope_setting** | business_line, agreement_only (bool), valid_from, valid_to | Dated configuration (§5 rule 2) |
| **alert_setting** | business_line, overdue_reminder_days, overdue_escalation_days, operations_mailbox, valid_from, valid_to | Dated configuration |

### 4.5 Links to other modules

| From | To | How |
| --- | --- | --- |
| request_line | agreement line or price list line | Stored price source |
| request | deal, project, renewal source (for example a certificate) | Document flow |
| job | edition detail (`conformity.job_detail`) | One-to-one, owned by the edition |
| job_receipt | commission | Events `work.job_receipt.recorded` / `.reversed` |
| time_entry | HR timesheets (phase 07) | Read |

## 5. Rules and calculations

1. **Exact money.** Fees, prices, billings and receipts are `numeric(19,4)` with their currency, rounded to the currency's decimals at each stored step. The split rule (§3.3) gives the remainder to the last job.
2. **Request scope** (per business line, dated configuration; decision 2): when *agreement only* is on, a client may request only the services on a per-use or other line of an agreement in force for that business line on the request date, plus **free services** (standard price zero and no client price). When it is off, any active service of the business line may be requested; lines without an agreement or client price show "price to be confirmed" until reviewed. The database checks the scope on every new or changed line, so a direct API call cannot bypass it. Existing lines stay reviewable after an agreement ends.
3. **Locks.** A line with jobs is locked (§3.3). A job's client, business line, company and fee are fill-once.
4. **Dependencies** are checked in the database: same request, no loops, start blocked while a prerequisite job is open.
5. **Totals.** Request total = Σ non-declined line amounts; *requested* = Σ accepted line amounts; *work done not billed* = Σ fees of completed jobs not fully billed; *billed not paid* = Σ billed − Σ receipts. Per currency, before tax, never converted unless a report asks with a dated rate.
6. **Receipts ≤ billed ≤ fee** (per job), unless an approved fee increase raises the fee.
7. **Dates** are Riyadh business dates; overdue counts calendar days; the business week is Sunday to Thursday for digests.
8. **Days and percentages** (overdue, waiting, markup) are dated configuration with a source, never constants.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Price change on review | business line, change % against the proposed price, line amount | Business line manager above a threshold |
| Fee increase after jobs exist | business line, increase amount | Business line manager |
| Receipt reversal | amount, in a commission statement already | Finance user other than the one who recorded it |
| Job reopen | business line, outcome | Business line admin |

**Events published:** `work.request.submitted`, `.line_decided`, `.cancelled`, `.completed`; `work.job.created`, `.status_changed` (with sub-stage), `.completed`, `.cancelled`, `.reopened`, `.overdue`, `.waiting_too_long`; `work.job_billing.recorded`; `work.job_receipt.recorded`, `.reversed`; `work.job_recharge.recorded`.

**Listens to:** `crm.deal.won` (offers the request); `agreements.agreement.ended` (warns coordinators of open requests with pending lines priced from it); `masterdata.party.merged` (moves requests and jobs).

## 7. Screens, reports and KPIs

**Screens**
- **Requests** list (filters: business line, client, end client, status, coordinator, has pending lines) and **request** page: header, lines with decisions and prices, review dialog, *create jobs*, linked jobs with status and progress, money (requested, billed, received per currency), import log, history.
- **Jobs** list (saved views §3.7, filters by status, sub-stage, owner, due, pay state) and **job** page: header (status, sub-stage, owner, due, next action, outcome), dependencies, tasks, timer and time entries, checklist and attachments, billing and receipts (finance-visible), re-charges, edition panel, history.
- **Board** per business line by sub-stage.
- **Money by stage** card per business line: in progress → done not billed → billed not paid, and paid in the period.
- **Time report:** time per service, per person, fee per hour.
- **Portal:** requests (new, list, detail with decisions), work in progress (status and progress only), payments (billed, paid, unpaid per currency).
- **Configuration:** sub-stages, outcomes, request scope, alert settings, markup.
- **Upload:** job sheet (per edition), requests with lines.

**Print outputs:** request acknowledgement to the client (bilingual), job sheet export of a request.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| On-time completion | Jobs completed on or before due ÷ jobs completed, in the period |
| Overdue jobs | Open jobs past due |
| Average cycle time | Mean completed_on − created date, per service |
| Work done not billed | Σ fees of completed jobs not fully billed |
| Collection | Σ receipts ÷ Σ billed, in the period, per currency |
| Fee per hour | Σ fees of completed jobs ÷ Σ hours logged on them |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Business line member | Create requests; update jobs they own (status, next action, due, outcome, tasks, time); read jobs of their lines |
| Business line admin | Review, decide lines, set prices, create jobs, assign owners, record billing and receipts, re-charges |
| Business line manager | Approvals; configuration of their lines |
| Finance user | Billing, receipts, reversals, re-charges in all lines |
| Portal user | Their own party's requests, work status, payments; never owners, notes, costs, standard prices or other clients |
| Auditor | Read everything |

**Field restrictions:** money on jobs (fee, billing, receipts, re-charges) is visible to business line admins, managers and finance, and to members only for jobs they own. Request line prices are visible to the business line, like agreement prices.

**Row scope:** business lines (`security-and-roles.md` §3.2, ADR-0008); *Assigned* for members on jobs; *Party* for portal users.

## 9. Data migration and import

**Upload templates:** requests with lines, jobs, time entries, billings and receipts (interim), re-charges.

**Phase 04 migration (Algonova's current operations system):**
1. Requests and lines of every business line → `request` and `request_line` with decisions, prices and their sources.
2. Jobs → `job` with status and sub-stage mapped per business line, fees, outcomes, due dates, `status_changed_at` from the history; conformity details go to the edition (`conformity-advisory.md` §9).
3. Dependencies, tasks, time runs and entries.
4. Billed amounts and payments → `job_billing` and `job_receipt` (reversals kept); paid marks without a date use the last update date and are flagged.
5. Re-charged fees → `job_recharge` with their snapshot markup.
6. Reconciliation per business line and currency: requested, billed, received and outstanding totals equal the earlier system's; job counts per status.

## 10. Acceptance checks

1. Lines of 75 SAR × 2, 150 SAR × 2 and 250 SAR × 1 give a request total of 700 SAR; splitting the 150 SAR line into two jobs gives 75 + 75 and the total stays 700 SAR; a 100.01 SAR line split in three gives 33.33, 33.33, 33.35.
2. Running *create jobs* twice creates the jobs once.
3. A prerequisite loop is refused; a job whose prerequisite line was split cannot start until every split job is completed; a *rejected* prerequisite does not unblock it.
4. After jobs exist, changing a line's price or quantity is refused; owners and due dates can change.
5. Cancelling one of two split jobs reduces the line amount by its fee; cancelling both shows the line as cancelled with amount 0; reopening counts it again.
6. With *agreement only* on, a portal request for a service not on the client's agreement in force is refused by the database; a free service is accepted; with it off, the line shows "price to be confirmed".
7. A receipt larger than the amount billed is refused; a reversal needs a reason, adds a reversal row and publishes `work.job_receipt.reversed`.
8. A re-charge of 1,000 SAR at 10% shows 1,100 SAR to bill; a later markup change does not alter it.
9. A job 7 days overdue escalates once to the business line's managers.
10. A member of business line A sees no request or job of business line B; a member sees money only on jobs they own.
11. A portal user sees their requests, job statuses and payments, and nothing of another client.
12. RLS: company B cannot read company A's requests, lines, jobs, time, billing, receipts or re-charges.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Interim billing in phase 04:** jobs record what was billed in the external accounting system and the receipts against it until invoicing is built in phase 05; then invoices replace them and the interim records become read-only (decided, ADR-0008). Algonova's current operations system can be retired in phase 04 without losing billed, paid and commission tracking; the alternative waits for phase 05 to move the work data.
2. **Request scope per business line:** conformity advisory keeps *agreement only* (plus free services); the other business lines allow any active service with the price confirmed at review (decided, ADR-0008), as each line works today.
3. **One job model:** every business line uses the same request and job tables with its own sub-stages, outcomes and edition details (decided, ADR-0008), rather than a separate job table for conformity advisory. Reports, alerts, time and billing then work the same for every line.
