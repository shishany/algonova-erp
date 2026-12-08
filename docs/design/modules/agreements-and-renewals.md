# Agreements and renewals — الاتفاقيات والتجديدات

| | |
| --- | --- |
| **Group** | Sales (`docs/module-catalogue.csv` #54 subscriptions and renewals, with the service-agreement part of #53) |
| **Schema** | `agreements` |
| **Phase** | 04 (agreements, terms, client prices, renewals, reminders, expected income); scheduled invoices 05; memberships and B2C subscriptions 09 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0008) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0008) |

## 1. Purpose and scope

An agreement records what a client agreed to buy from an Algonova company, at what prices, and for how long. Its approved prices become the client's prices for every request in its period. Every agreement that runs for a period ends in a **renewal decision**, prepared by a reminder ahead of time, so no renewal is missed. One model serves every business line: annual rate agreements (a price list for work requested during the year), subscriptions and managed services billed monthly or yearly, and one-time fees.

**In scope**
- Agreements with a contracting company, client party, business line, currency, owner and signatory.
- **Terms:** the periods of an agreement (first term, then each renewal), each with its own lines and dates.
- Lines: service, quantity, agreed price, billing pattern (once, monthly, quarterly, half-yearly, yearly, per use), start and end within the term.
- Required documents before activation (checklist), terms text from templates, signed copy.
- Approval, activation, future start dates, early end, cancellation of drafts.
- Amendments to a term in force, through approval, effective from a date.
- Client prices from approved terms through `products-and-services.md`.
- The renewal register: terms ending, notice dates, outcomes (renewed, not renewing, snoozed, reopened) and their history.
- Reminders to the business line's sales mailbox and the agreement owner.
- Expected income from agreements, for finance and dashboards.

**Out of scope**
- Creating invoices from billing patterns, proration, deferred revenue: invoicing and finance (phase 05). Phase 04 shows what is due; billing is tracked on jobs (`requests-and-jobs.md`).
- Memberships with freezes, transfers and add-ons (B2C): subscriptions and POS, phase 09.
- SLA terms, covered assets and response times: service contracts, phase 08 (they will attach to the same agreement).
- E-signature: phase 08 (#45). Phase 04 stores the signed copy as an attachment.
- Purchase agreements with suppliers: phase 06.

**Depends on:** the core (commands, numbering, workflow, collaboration checklist and attachments, notifications, document flow, scheduler), `parties.md`, `products-and-services.md` (services, billing patterns, `price.set_customer_prices`), `organisation.md` (companies, business lines), `currencies-and-rates.md`, `tax-codes.md` (tax shown on the agreement print).

**Used by:** CRM (won deals create drafts; renewals open renewal deals), requests and jobs (scope and prices), commission (none directly; payments of work under agreements earn commission), Conformity Advisory (renewal services), finance (expected income in phase 04, schedules in 05).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Agreement | اتفاقية | The commercial promise between an Algonova company and a client, with one number for its whole life |
| Term | مدة الاتفاقية | One period of an agreement, from a start date to an end date, with its own lines. A renewal adds a term |
| Agreement line | بند الاتفاقية | A service with its agreed price, quantity and billing pattern in a term |
| Per-use line | بند حسب الطلب | A line that sets the client's price for a service requested during the term, without a committed quantity |
| In force | سارية | Approved, and today is within a term |
| Amendment | تعديل | A change to the lines or terms of a term in force, approved, effective from a date |
| Notice date | تاريخ الإشعار | The date the renewal reminder is due: term end minus the notice days |
| Price notice deadline | آخر موعد لإشعار الأسعار | The date by which a price change for the next term must be told to the client |
| Renewal outcome | نتيجة التجديد | Renewed, not renewing (with a reason), snoozed (until a date), or reopened |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/agreements-and-renewals.md`).

## 3. Business processes

```mermaid
flowchart LR
  D[Draft<br/>lines, terms text,<br/>checklist] --> S[Submit]
  S --> A{Approval}
  A -- returned --> D
  A -- approved --> P[Approved:<br/>client prices written]
  P -->|start date reached| F[In force]
  F --> M[Amendment<br/>approved, effective date]
  M --> F
  F -->|notice date| R{Renewal decision}
  R -- renewed --> T[Next term<br/>own lines] --> F
  R -- not renewing --> E[Ends on term end]
  R -- snoozed --> R
  F -->|ended early| E
  E --> X[Expired / ended]
```

### 3.1 Creating an agreement

1. A user with `agreements.agreement.create` starts an agreement from a won deal (lines and prices filled in), from a renewal, or from scratch: client (customer party, not an end client), contracting company, business line, currency (default: the company's base currency; the standard price is proposed only in the same currency), agreement type, owner, signatory contact, reference text.
2. The first term: start date (may be in the future), signed date (today or earlier), end date (default start + 12 months − 1 day; one-time agreements may have no end), and the term's **lines**. The service gives the billing pattern; the price is proposed by price determination and edited to the agreed price (zero allowed for free services).
3. The terms text comes from the agreement type's template (Arabic and English), editable on the draft.
4. The **checklist** of the agreement type lists the documents needed before activation, for example NDA, CR, VAT certificate, national address and bank details. Each line is *required*, *received* (with the attachment) or *not needed* (with a reason) (collaboration checklist).
5. While draft, everything can be changed. The agreement gets its number at submission.

### 3.2 Approval and activation

1. **Submit** checks: at least one line, all required checklist lines received or marked not needed, dates consistent, no overlapping term of another agreement of the same client, business line and company that has the same service on a per-use line. It then runs the *Agreement approval* scenario.
2. **Approved:** the term's lines become read-only; the approved prices are written as customer price lines for the term's dates through `price.set_customer_prices` (source: this agreement). They cannot be changed outside the agreement.
3. **In force** from the start date. Before it, the agreement shows "Approved, starts on <date>" and gives no prices or request scope yet.
4. **Early end:** an agreement in force can be ended on a date with a reason (scenario *Early end*). Its client prices end on that date; work already priced keeps its price.
5. **Cancel:** a draft or an approved agreement not yet started can be cancelled with a reason. Nothing is deleted.

### 3.3 Amendments

1. A change of price, quantity or service during a term in force is an **amendment**: the user proposes the changed lines and an effective date (not before today, unless the backdating right and a reason are given).
2. On approval (scenario *Amendment*), the changed lines end the day before the effective date and the new lines start on it, as a new version of the term; client prices follow through the same command. Earlier versions stay readable.
3. A typing error found on an approved agreement is corrected by an amendment, never by editing.

### 3.4 Renewal register and reminders

1. Every term with an end date has a **notice date** = end − notice days, and a **price notice deadline** = end − price notice days. The days are dated configuration per business line (defaults: 45 and 30). Monthly and quarterly lines are reminded only before the term's end.
2. The scheduler queues one reminder per term and notice date. On the notice date the notifications service sends it to the business line's **sales mailbox** (a company address configured per business line) and in-app to the agreement owner, in the company's language pair. The message names the client, agreement, term end, price notice deadline, annual value per currency and a link; it never carries documents, bank details or prices beyond the total.
3. A term entered late, already inside its notice window, is reminded at once. Retries follow the notifications service; one term and date is never reminded twice.
4. The **renewal register** shows terms by group: *overdue* (end passed, no decision), *due* (inside the notice window), *next 90 days*, *snoozed*, *decided in the last 90 days*; filters by business line, company, owner, client.
5. **Outcomes** (the business line's managers and the agreement owner may record them; every action is kept with who, when and note):
   - **Renewed** creates the **next term**: starts the day after the current end, same length by default, lines copied with their prices, editable before approval. Unchanged prices need no approval by default; a price change, a new service or a removed line runs the *Renewal* scenario. On approval the new term's prices are written as in §3.2.
   - **Not renewing** needs a reason (value list: price, moved to competitor, no longer needed, client closed, other with a note) and cancels pending reminders. The agreement ends with the term.
   - **Snoozed** hides the term until a date no later than the term end.
   - **Reopen** undoes *not renewing* or *snoozed* while the term has not ended, or after it with the reopen right.
6. When the notice date comes, the platform also offers the owner a **renewal deal** in CRM (CRM listens to `agreements.term.renewal_due`), so the renewal is visible in the pipeline.
7. A term that ends with no decision becomes **expired** the next day. Its prices have ended. A renewal can still be recorded afterwards; a gap between terms needs a reason, and a backdated start needs the backdating right.

### 3.5 Expected income

The query `agreements.expected_income(company, business line, from, to)` returns, per month and currency:
- yearly, half-yearly and quarterly lines: their amount in the months they fall due, for terms in force and for terms due for renewal (marked *if renewed*);
- monthly lines: one amount per month until the term end, and after it *if renewed*;
- one-time lines not yet billed: on the term start;
- per-use lines: no contract value; a separate **reference** (billed under the agreement in the last 12 months, from the interim billing, phase 05 invoices later), never added to contract values.

Not-renewing terms are excluded after their end. Finance (phase 05) and dashboards (phase 08) read this query.

## 4. Data model (`agreements` schema)

All tables are company data with the standard columns. Extendable tables (agreement, agreement_line) carry `custom`.

### 4.1 agreement

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| number / الرقم | text | at submit | Numbering series per company and agreement type |
| agreement_type / نوع الاتفاقية | → agreement_type | yes | Gives the template, checklist and approval defaults |
| client / العميل | → party (customer role) | yes | Not an end client |
| business_line | → business line | yes | |
| currency | code | yes | Fill-once after approval |
| owner, signatory | → user, → contact party | yes, no | Signatory must be a *contact of* the client |
| reference / المرجع | text | yes | The client's or our reference |
| status | enum: draft, in_approval, approved, ended, expired, cancelled | yes | *In force* is computed: approved and today within a term |
| end_reason | value list + note | when ended or not renewing | |
| deal | → crm deal | no | Document flow |

### 4.2 term

| Field | Type | Rules |
| --- | --- | --- |
| agreement, sequence | → agreement, integer | 1 for the first term |
| starts_on, ends_on, signed_on | date | ends_on ≥ starts_on; signed_on ≤ today; ends_on null only for agreements of one-time lines only |
| version | integer | Amendments add versions (§3.3); one version current per date |
| previous_term | → term | For renewals |
| notice_on, price_notice_on | date | Computed from the business line's dated configuration on the day the term is approved |
| renewal_state | enum: open, renewed, not_renewing, snoozed | |
| snoozed_until | date | ≤ ends_on |
| status | enum: draft, in_approval, approved, superseded | |

### 4.3 agreement_line

| Field | Type | Rules |
| --- | --- | --- |
| term, term_version | → term | |
| product | → product (service or recurring service) | Of the agreement's business line |
| description_en / description_ar | text | Defaults from the product |
| quantity | numeric(19,4) | > 0; 1 for per-use lines |
| unit | → unit | Product's sales unit |
| unit_price | numeric(19,4) | ≥ 0, in the agreement currency |
| billing_pattern | enum: once, monthly, quarterly, half_yearly, yearly, per_use | From the product, changeable on the line |
| starts_on, ends_on | date | Within the term |
| price_list_line | → price list line written at approval | |

### 4.4 Configuration and history

| Object | Key fields | Notes |
| --- | --- | --- |
| **agreement_type** | key, name_en/ar, numbering series, terms template (en/ar, versioned), checklist definition, default term months, approval scenario | Per company |
| **renewal_setting** | business_line, notice_days, price_notice_days, sales_mailbox, valid_from, valid_to, source_ref | Dated configuration; mailbox must be a company domain address |
| **renewal_action** | term, action (renewed, not_renewing, snoozed, reopened), reason, note, until, by, at, new_term | Append-only |
| **renewal_reminder** | term, notice_on, notification id, state | One per term and date (unique) |

### 4.5 Links to other modules

| From | To | How |
| --- | --- | --- |
| agreement_line (approved) | price list lines | `price.set_customer_prices`, source *agreement* |
| agreement | party, contact, deal | Same-company keys, document flow |
| request lines (`requests-and-jobs.md`) | agreement_line | The line whose price was used |
| collaboration | agreement | Checklist, signed copy, notes |

## 5. Rules and calculations

1. **Approved terms are never edited.** Changes are amendments or new terms; drafts are freely editable.
2. **Prices** are exact decimals in the agreement currency. A line's price is stored on every request line priced from it; ending or amending a line never changes priced work.
3. **No overlapping per-use lines** for the same client, company, business line and service on the same dates, so price determination finds one agreement price.
4. **In force** = status approved and today (Riyadh) within a term version's dates.
5. **Notice dates** use the configuration valid on the day the term is approved; a later change of notice days applies to terms approved after it.
6. **Totals** are per currency. Annual value = Σ (yearly lines) + 12 × Σ (monthly lines) + 4 × Σ (quarterly lines) + 2 × Σ (half-yearly lines) + Σ (one-time lines). A cross-currency total uses a dated rate and says so.
7. **Free services:** a line at zero price is allowed and recorded; a service whose standard price is zero and that has no client price is available to every client without an agreement line (`requests-and-jobs.md` §5).
8. **Dates** are Riyadh business dates; the default term end is start + 12 months − 1 day, with 29 February clamped to 28 February.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Agreement approval | agreement type, business line, company, annual value in base currency, discount against the standard price list | Business line manager; management above a threshold |
| Amendment | business line, change in annual value, backdated | Business line manager |
| Renewal (with changes) | price change %, lines added or removed, backdated, gap | Business line manager |
| Early end | business line, remaining value | Business line manager, then management |

**Events published:** `agreements.agreement.submitted`, `.approved`, `.activated` (start reached), `.ended`, `.expired`, `.cancelled`; `agreements.amendment.approved`; `agreements.term.renewal_due`, `.renewed`, `.not_renewing`, `.snoozed`, `.reopened`.

**Listens to:** `crm.deal.won` (offers the draft); `masterdata.party.merged` (moves agreements to the kept party); `masterdata.party.blocked` (warns the owner of agreements in force).

## 7. Screens, reports and KPIs

**Screens**
- **Agreements** list (filters: business line, company, client, status, in force, ending within 30 / 60 / 90 days) and **agreement** page: header (number, client, company, business line, currency, status, in force from / to), terms as a timeline, lines of the current version, checklist, signed copy, amendments, renewal actions, linked deal and requests, history.
- **New agreement** and **renewal** forms with price proposals and the difference from the standard price.
- **Renewals** register (§3.4) with actions; per business line and across lines.
- **Expected income** view per month and currency, contract values and references apart.
- **Configuration:** agreement types, templates, checklists, renewal settings per business line.
- **Upload** pages: agreements with terms and lines.

**Print outputs:** agreement (bilingual, with lines, prices, tax note and terms text), renewal offer (next term's lines and prices), price notice letter.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Renewal rate | Terms renewed ÷ terms decided (renewed + not renewing) that ended in the period |
| Overdue renewals | Terms past their end with no decision |
| Recurring revenue (annual) | Σ annual value of terms in force, per currency |
| Churned value | Σ annual value of terms not renewed, ending in the period |
| Days to decide | Mean of decision date − notice date |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Business line staff | Read agreements and prices of their business lines; see the renewal register |
| Business line admin | Create, edit drafts, submit, amend, record renewal outcomes in their lines |
| Business line manager | Approve within the scenarios; renewal settings of their lines |
| Management | All lines; approvals above thresholds |
| Finance user | Read all; expected income |
| Portal user | Their own agreements in force: lines, prices, term dates (never internal notes or the standard price) |
| Auditor | Read everything including history |

**Row scope:** business lines (`security-and-roles.md` §3.2, ADR-0008) and *Party* for portal users.

## 9. Data migration and import

**Upload templates:** agreements (header), terms, lines, renewal actions.

**Phase 04 migration (Algonova's current operations system):**
1. Annual rate agreements of conformity advisory → agreement (business line conformity advisory, company Algonova Saudi Arabia, SAR), one term (approved on → signed on, starts on, expires on), per-use lines from the agreed rates.
2. Received-document flags → checklist lines *received* with the note "received before migration" (no file).
3. Agreements and lines of the other business lines → agreements with one term per distinct period; billing types map to billing patterns; ended lines keep their end dates.
4. Renewal actions → `renewal_action` with original dates; open reminders are recomputed, sent ones kept in notification history.
5. Client prices sourced from agreements are linked to the migrated agreements (`products-and-services.md` §9).
6. Reconciliation: agreements in force per business line and currency, annual value per currency, terms in the 90-day window, every client found.

## 10. Acceptance checks

1. Approving an agreement writes customer price lines for exactly the term's dates; a request on the next day uses the agreed price; a request dated before the start does not.
2. An approved agreement's lines cannot be edited; an amendment effective on the 15th ends the old line on the 14th and starts the new one on the 15th; work priced before keeps its price.
3. Submitting without a required checklist line received (or marked not needed with a reason) is refused.
4. A term ending on 31 Dec with 45 notice days produces one reminder on 16 Nov to the business line's mailbox and the owner; running the scheduler twice sends it once.
5. *Renewed* creates term 2 from 1 Jan with the same lines and prices without approval; changing a price runs the Renewal scenario.
6. *Not renewing* without a reason is refused; with a reason, pending reminders are cancelled and the agreement ends with the term.
7. A term with no decision shows *overdue* after its end and *expired* status; its prices have ended.
8. Expected income shows yearly lines in their due month, monthly lines per month, and per-use references apart from contract values.
9. Two per-use lines for the same service, client and business line on overlapping dates are refused.
10. A portal user sees their agreements' lines and prices and nothing of another client.
11. RLS: company B cannot read company A's agreements, terms, lines, renewal actions or settings.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **One agreement model for every business line:** annual rate agreements, subscriptions and one-time fees are one agreement with typed lines (decided, ADR-0008), replacing the two separate models in use today; the alternative keeps a separate model for conformity advisory.
2. **Renewal adds a term:** renewing creates the next term with its own lines and prices, under the same agreement number (decided, ADR-0008), instead of moving the end date of the approved record. History stays complete and approved records are never edited (CLAUDE.md rule 3).
3. **No automatic renewal:** every renewal is recorded by a person after the reminder (45 days, to the business line's sales mailbox and the owner), even when the contract text renews automatically (decided, ADR-0008). Automatic renewal would create terms nobody checked; the reminder and the overdue list make sure nothing is missed.
