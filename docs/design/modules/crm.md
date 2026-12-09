# CRM — إدارة علاقات العملاء

| | |
| --- | --- |
| **Group** | Sales (`docs/module-catalogue.csv` #48) |
| **Schema** | `crm` |
| **Phase** | 04 (Master data and Algonova operations); targets 08; campaigns 09 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0008) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0008) |

## 1. Purpose and scope

CRM follows every client relationship from first interest to a won deal and keeps the history of every conversation. It works on the parties of `parties.md`: an account is the organisation party, a contact is its person party, and CRM adds leads, deals, activities and quotations around them. Every record carries the **business line** it belongs to (`organisation.md`), so each team runs its own pipeline and management sees all of them.

**In scope**
- Leads: interest from a person or company that is not yet a party; qualification into a party.
- Accounts: the CRM view of an organisation party, with a lifecycle per business line computed from its deals, agreements and requests.
- Contacts: the contact persons of `parties.md`, with the roles CRM needs.
- Deals: pipeline per business line, stages and probabilities, services with an estimated value, buying roles, lost reasons, *on hold* with a review date, stage history.
- Activities and follow-ups: calls, meetings, emails, notes, site visits, and dated follow-ups.
- Quotations: versions, prices from price determination, tax summary, discount approval, bilingual print.
- Winning a deal: hand-off to an agreement, a request or a project through one command.
- Alerts: stale deals, on-hold reviews, follow-ups due.

**Out of scope**
- The party record itself (names, identifiers, addresses, channels): `parties.md`. CRM never stores a second copy.
- Agreements and renewals: `agreements-and-renewals.md`. A renewal coming due can open a renewal deal here.
- Requests and jobs: `requests-and-jobs.md`.
- Commission on referred clients: `commission.md`.
- Sales targets, team quotas and the KPI engine: phase 08.
- Campaigns, newsletters, segments and marketing automation: phase 09. Until then the wider lead base stays in the external CRM Algonova uses today; phase 04 imports leads from it as files and does not sync.
- Sales orders and deliveries of goods: phase 06.

**Depends on:** the core (commands, events, numbering, workflow, collaboration timeline, notifications, record sharing, document flow), `parties.md`, `products-and-services.md` (services and price determination), `organisation.md` (business lines, branches), `tax-codes.md` (tax on quotations), `currencies-and-rates.md`.

**Used by:** agreements and requests (won deals), commission (referral at qualification), dashboards (phase 08), the contact centre (phase 08).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Lead | عميل محتمل | Interest from a person or company not yet recorded as a party |
| Account | حساب | An organisation party seen from CRM: its contacts, deals, activities and lifecycle |
| Lifecycle | مرحلة العلاقة | Per business line: *lead*, *prospect*, *active client*, *inactive*. Computed, never typed |
| Deal | صفقة | A possible sale to an account in one business line, with a value, a stage and an owner |
| Stage | مرحلة الصفقة | A step of the pipeline. Each stage belongs to one outcome: open, won, lost or on hold |
| Probability | احتمال الفوز | The chance a deal is won, from its stage or set on the deal |
| Weighted value | القيمة المرجّحة | Deal value × probability ÷ 100 |
| Buying role | دور في قرار الشراء | What a contact is in a deal: decision maker, influencer, user, signatory |
| Activity | نشاط | A logged call, meeting, email, note or visit |
| Follow-up | متابعة | An activity planned for a date, with an assignee; it becomes due |
| Stale deal | صفقة راكدة | An open deal with no activity for the configured number of days |
| Quotation | عرض سعر | A priced offer to an account, with versions |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/crm.md`).

## 3. Business processes

```mermaid
flowchart LR
  L[Lead] -->|qualify| P[Party: draft<br/>account]
  P --> D[Deal: New]
  D --> Q[Qualified] --> R[Proposal sent<br/>quotation] --> N[Negotiation]
  N -->|won| W[Won]
  N -->|lost, reason| X[Lost]
  D -.-> H[On hold<br/>review date]
  H -.-> D
  W --> A[Agreement draft]
  W --> J[Request]
  W --> K[Project]
```

### 3.1 Leads and qualification

1. A lead comes from a web form, an import from the external CRM, a referral, a call or an event. It holds the company and person names, email, mobile, source, business line, owner and notes.
2. On save, the platform looks for existing parties and leads with the same email, mobile, VAT or CR number, and for similar folded names (the party duplicate rule, `parties.md` §5 rule 4). A match is shown; the user links the lead to the existing party or confirms it is new (recorded).
3. The lead owner works it with activities. Statuses: *new*, *working*, *qualified*, *disqualified* (with a reason). Every change is kept in the lead's status history.
4. **Qualify** calls `party.create` (or links the matched party): the company becomes an organisation party with the customer role in *draft*, the person becomes a person party linked by *contact of*. The lead keeps the party link and can no longer be edited. When the lead came from a salesperson's referral, qualifying offers to record the referral (`commission.md`).
5. Optionally the same step opens the first deal.

### 3.2 Account lifecycle

For each account and business line the platform computes:

| Lifecycle | When |
| --- | --- |
| Active client | An agreement in force, or a request in the last 12 months |
| Prospect | Otherwise, an open deal (any open stage or on hold) |
| Inactive | Otherwise, an agreement, request, job or won deal in the past |
| Lead | None of these yet |

Inside a business line the lifecycle of that line is shown; across lines, the best of them (active client > prospect > inactive > lead) with a badge per line. The 12-month window is dated configuration. The lifecycle is never typed and never stored as a status; the party's own status (draft, active, blocked) stays separate.

End clients (parties with an *end client of* relationship, billed through their parent) are shown under their parent and never get deals of their own.

### 3.3 Contacts

1. Contacts are person parties linked to the account by *contact of* (`parties.md` §3.3). CRM adds, edits and ends them through the party commands, so the same person serves every business line once.
2. The relationship carries the business lines that work with this person. A business line sees its own contacts and the account's primary contact; it links an existing person instead of creating another one.
3. CRM adds the contact's **CRM roles** (decision maker, operations, finance and billing, logistics, technical, other) and preferred language; the primary contact per purpose follows `parties.md`.
4. On a deal, a contact gets a **buying role** (decision maker, influencer, user, signatory). Removing it switches the link off; it is never deleted.

### 3.4 The deal pipeline

1. A user with `crm.deal.create` opens a deal for an active or draft customer party: title, business line, owner (default: the creator), company (the contracting Algonova company), currency (default: the company's base currency), expected close date, source, and services.
2. **Deal lines** list services with an optional quantity. The platform shows an **estimated value** from price determination (`products-and-services.md` §3.5) for the account, on the day, in the deal currency, before tax. Lines without a price are named. The user keeps or replaces the deal value; both are shown.
3. **Stages** are configuration per company and business line. The delivered set: *new* (10%), *qualified* (25%), *proposal sent* (50%), *negotiation* (75%), *won* (100%), *lost* (0%), *on hold*. Each stage belongs to one outcome (open, won, lost, on hold); a business line may rename, add or reorder open stages, but the outcomes are fixed.
4. **Moving a deal** is one command, `crm.deal.move`: it records the old and new stage, who and when, in the stage history, writes a *stage change* entry on the timeline, stamps `stage_since`, and resets the deal's own probability to the new stage's default.
   - **Lost** needs a lost reason from the company's list; *other* needs a note.
   - **On hold** needs a review date (today or later). On that date the owner is notified. On-hold deals stay visible as the last column, and are left out of the weighted forecast and of the stale check.
   - **Won** needs the deal value and at least one deal line or a note, and offers the hand-off (§3.7).
   - A deal may be reopened from lost or on hold to an open stage, with a note.
5. A deal's probability may be set by the owner (shown as *custom*) until the next stage change.

### 3.5 Activities and follow-ups

1. An activity has a type (call, meeting, email, note, site visit, stage change, system), subject, date and time, duration, outcome, and links: account (required), deal, contact, lead. It appears on the timeline of each linked record (collaboration).
2. A **follow-up** is an activity with a due date and an assignee, state *open* or *done* (with outcome). Open follow-ups appear in the assignee's daily digest and in-app on the due day and when overdue (notifications).
3. Logging an activity on a deal or its account refreshes the deal's *last activity* date. An open deal with no activity for 14 days (dated configuration per business line) is **stale**; its owner is notified once per stale period.
4. Activities are kept; a wrong one is corrected by a new note or switched off with a reason.

### 3.6 Quotations

1. From a deal (or directly for an account), a user creates a **quotation**: company, account, contact, currency, validity date (default 30 days, configuration), payment terms (from the party role), lines (service, description in both languages, quantity, unit, price from price determination, line discount), and terms text from a template.
2. Tax is computed per line by `tax-codes.md` (determination and per-line rounding); the quotation shows the tax summary per code.
3. **Discount approval:** a line discount or a total discount above the user's limit, or a price below the price list without a discount reason, sends the quotation to the *Quotation approval* scenario before it can be issued.
4. **Issue** gives the quotation its number (numbering service), freezes the version and produces the bilingual print (Arabic and English side by side, or in the party's language). Changes after issue create a **new version**; earlier versions stay readable.
5. States: *draft*, *in approval*, *issued*, *accepted*, *rejected*, *expired* (computed after validity), *superseded*. Accepting a quotation moves its deal to won (with confirmation) and passes the accepted lines and prices to the hand-off.

### 3.7 Winning and hand-off

`crm.deal.win` offers, in one dialog, what to create next, each through the owning module's command and linked by document flow:
- an **agreement draft** with the deal's services and agreed prices (`agreements-and-renewals.md`);
- a **request** with the deal's services and quantities (whole numbers, at least 1), for one-off work (`requests-and-jobs.md`);
- a **project** on the light project record (`organisation.md`), for project work.

A request or agreement made without a deal can be recorded afterwards as a won deal (`crm.deal.record_won`), valued at its total, so the pipeline and win rate stay complete.

## 4. Data model (`crm` schema)

All tables are company data with the standard columns (`data-model-conventions.md` §4). Every table except configuration carries `business_line` (required). Extendable tables (lead, deal, quotation) carry `custom`.

### 4.1 lead, lead_status_history

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| code / الرمز | text | yes | Numbering series per company |
| company_name, person_name (en / ar) | text | one of them | |
| email, mobile | text | no | Mobile in international format |
| vat_number, cr_number | text | no | Used by the duplicate check |
| source / المصدر | value list (web, referral, call, event, import, partner, other) | yes | |
| referred_by | → party (salesperson) | no | Offered to commission on qualification |
| business_line, owner | → business line, → user | yes | |
| status | enum: new, working, qualified, disqualified | yes | History in `lead_status_history` (from, to, by, at, reason) |
| disqualify_reason | value list + note | when disqualified | |
| party, contact_party | → party | when qualified | Fill-once |

### 4.2 stage, lost_reason

| Object | Key fields | Notes |
| --- | --- | --- |
| **stage** | business_line, key, name_en/ar, outcome (open, won, lost, on_hold), order, default_probability (numeric(5,2)), valid_from, valid_to | Dated configuration per company and business line; seeded with the delivered set |
| **lost_reason** | key, name_en/ar, note_required | Company value list; delivered: price, timing, competitor, no response, not a fit, other (note required) |

### 4.3 deal

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| code / الرمز | text | yes | Numbering series |
| title / العنوان | text | yes | |
| account / الحساب | → party (organisation, customer role) | yes | Not an end client |
| contracting_company | → company | yes | The RLS company |
| business_line / خط الأعمال | → business line | yes | |
| owner / المسؤول | → user | yes | |
| stage, stage_since | → stage, timestamp | yes | Changed only by `crm.deal.move` |
| probability | numeric(5,2) | no | Override; null means the stage default |
| value / القيمة | money (numeric(19,4) + currency) | yes from *proposal sent* | |
| estimated_value | money | — | Computed from deal lines |
| expected_close / الإغلاق المتوقع | date | yes | Riyadh business date |
| source | value list (as lead) | no | |
| next_step | text | no | |
| review_on | date | on hold | ≥ today when set |
| lost_reason, lost_note | → lost_reason, text | when lost | |
| last_activity_at | timestamp | — | Maintained by activities |
| lead | → lead | no | |
| won_at, lost_at | timestamp | — | |

### 4.4 deal_line, deal_contact, deal_stage_history

| Object | Key fields | Notes |
| --- | --- | --- |
| **deal_line** | deal, product (service), quantity (numeric, optional), estimate_price, price_list_line used | Switched off, never deleted |
| **deal_contact** | deal, contact party, buying_role (decision_maker, influencer, user, signatory) | Contact must be a *contact of* the account |
| **deal_stage_history** | deal, from_stage, to_stage, probability, by, at, note | Written only by the move command |

### 4.5 activity

| Field | Type | Rules |
| --- | --- | --- |
| kind | enum: call, meeting, email, note, site_visit, follow_up, stage_change, system | |
| subject, body | text | |
| at, duration_minutes | timestamp, integer | |
| account, deal, contact, lead | links | Account or lead required |
| assignee, due_on, state, outcome | user, date, enum (open, done), text | Follow-ups only |
| direction | enum: inbound, outbound | Calls and emails |

### 4.6 quotation, quotation_line

| Object | Key fields | Notes |
| --- | --- | --- |
| **quotation** | number, version, deal, account, contact, contracting company, business line, currency, rate snapshot (when not base currency), valid_until, payment_terms snapshot, terms text (en/ar), status, totals (net, tax, gross) | One row per version; earlier versions *superseded* |
| **quotation_line** | quotation, product, description en/ar, quantity, unit, unit_price, price_list_line, discount_pct, discount_reason, net, tax fields (`tax-codes.md` §4) | Exact decimals |

### 4.7 Links to other modules

| From | To | How |
| --- | --- | --- |
| lead, deal, activity, quotation | party | Same-company key or through the share |
| deal | agreement, request, project | Document flow links created by the hand-off |
| quotation lines | price list lines, tax codes | Stored references and snapshots |

## 5. Rules and calculations

1. **No copies of party data.** Names, identifiers, addresses and channels are read from the party. CRM stores only references.
2. **Lifecycle is computed** (§3.2) per company, account and business line; never stored as a status.
3. **One way to move a deal:** `crm.deal.move`. Direct updates of `stage` are refused by the database.
4. **Weighted value** = value × (deal probability, else the stage default) ÷ 100. On-hold and closed deals are left out of the forecast.
5. **Currencies:** values keep their currency. Pipeline totals are shown per currency; a converted total uses the dated rate of the report date and says so (`currencies-and-rates.md` §5).
6. **Estimates** use price determination on the day of the estimate and never include tax.
7. **Stale and review alerts:** days are dated configuration per business line (default 14). One notification per deal and stale period; a new activity ends the period.
8. **End clients** get no deals; deals go to their parent.
9. **Quotation numbers** are given at issue, never on draft. An issued version is never edited.
10. **Dates** are Riyadh business dates; expected close and review dates in the past are flagged on the board.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Quotation approval | business line, discount %, total discount amount in base currency, price below list | Business line manager; finance manager above a threshold |
| Lead disqualification (optional, off) | source, business line | Sales manager |
| Deal reopen after lost (optional, off) | business line, value | Sales manager |

**Events published:** `crm.lead.created`, `.qualified`, `.disqualified`; `crm.deal.created`, `.stage_changed`, `.won`, `.lost`, `.on_hold`, `.reopened`, `.stale`, `.review_due`; `crm.quotation.issued`, `.accepted`, `.rejected`, `.expired`; `crm.activity.logged`; `crm.follow_up.due`.

**Listens to:** `masterdata.party.merged` (moves leads, deals, activities to the kept party); `agreements.agreement.activated`, `work.request.created` (lifecycle and *record as won* suggestions); `agreements.term.renewal_due` (offers a renewal deal).

## 7. Screens, reports and KPIs

**Screens**
- **CRM overview** per business line (and across lines for management): pipeline by stage and currency, weighted forecast by expected close month, won and lost in the period, stale deals, follow-ups due.
- **Pipeline** board per business line: one column per stage, on hold last; drag to move (calls the move command with its dialogs); filters owner, stage, expected close, value.
- **Deals** list and **deal** page: header (stage, value, probability, owner, expected close), services with estimate, buying roles, quotations, activities timeline, stage history, linked agreement, request or project.
- **Accounts** list: lifecycle per business line, owner, open deals, last activity; invoiced and paid in the last 12 months for managers only (from finance in phase 05; from the interim billing of `requests-and-jobs.md` before).
- **Contacts** list across the accounts the user may see: search by name, company, email, mobile; filters by CRM role, business line, primary; export.
- **Leads** list and lead page with the duplicate candidates.
- **Activities** list and **My follow-ups** worklist.
- **Quotation** page with versions, tax summary and approval state.
- **Configuration:** stages and probabilities per business line, lost reasons, stale days, quotation validity and terms templates.
- **Upload** pages: leads, contacts, deals, activities.

**Print outputs:** quotation (bilingual, with tax summary and terms).

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Win rate | Deals won ÷ deals closed (won + lost) in the period, by business line |
| Weighted pipeline | Σ weighted value of open deals, per currency |
| Average days to win | Mean of won_at − created_at for deals won in the period |
| Stale deals | Open deals with no activity for the configured days |
| Lead conversion | Leads qualified ÷ leads closed (qualified + disqualified) in the period |
| Quotation acceptance | Quotations accepted ÷ quotations issued (last version) in the period |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Sales user | Leads, deals, activities and quotations they own (*Own* scope) in their business lines; contacts of accounts they may see |
| Sales manager | All CRM records of their business lines; stages, probabilities and lost reasons of those lines; approve quotations |
| Business line staff (operations) | Read accounts, contacts and deals of their lines; log activities |
| Management | All business lines; the cross-line overview |
| Finance user | Read deals and quotations; the invoiced and paid columns |
| Auditor | Read everything including history |

**Field restrictions:** the invoiced and paid figures on accounts are visible to managers and finance only. Quotation cost and margin fields (when products have a cost, phase 06) to managers only.

**Row scope:** CRM records are limited to the user's business lines (`security-and-roles.md` §3.2, ADR-0008) and, within them, by *Own* for sales users.

## 9. Data migration and import

**Upload templates:** leads, deals (with stage and history date), deal lines, activities, contacts (through the party templates).

**Phase 04 migration (Algonova's current operations system)**, after parties are migrated:
1. Workstreams → business lines (`organisation.md`).
2. Stage probabilities per workstream → `stage` rows per business line.
3. Deals → `deal` with stage, value, currency, owner, expected close, lost reason, review date; stage history imported with its original timestamps.
4. Deal services and deal contacts → `deal_line`, `deal_contact`.
5. Activities and open follow-ups → `activity`.
6. Archived quotations → `quotation` with status *superseded* (read-only).
7. Links from won deals to requests and projects → document-flow links.
8. Reconciliation: deals per stage and currency, open follow-ups per assignee, every account found as a party.

The field mapping is in the provenance note. External CRM identifiers on accounts and contacts are kept as party identifiers with `source` set.

## 10. Acceptance checks

1. Qualifying a lead with the same VAT number as an existing party links that party instead of creating a second one.
2. A deal's stage cannot be changed by a direct update; `crm.deal.move` records history, a timeline entry and resets a custom probability.
3. Moving to *lost* without a reason, or to *on hold* without a review date, is refused; *other* without a note is refused.
4. An on-hold deal is excluded from the weighted forecast and the stale check, and its owner is notified on the review date.
5. An open deal with no activity for 14 days produces one stale notification; logging an activity ends the stale period.
6. The estimate of a deal uses the client's agreement price when one is valid that day, else the standard price list, and names services without a price.
7. An account with an agreement in force in business line A and only an open deal in line B shows *active client* in A and *prospect* in B.
8. A quotation with a discount above the user's limit cannot be issued until approved; after issue, a change creates version 2 and version 1 stays readable.
9. Winning a deal and choosing *request* creates a linked request with the deal's services and quantities; the deal page shows the link.
10. A sales user of business line A sees no deal, lead, activity or quotation of business line B, and only their own deals in A.
11. RLS: company B cannot read company A's leads, deals, activities, quotations or stage configuration.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **Business-line row scope:** a typed row scope *Business lines* is added to `security-and-roles.md` §3.2 (rows whose business line is in the membership's list), used by CRM, agreements, requests and jobs, and Conformity Advisory (decided, ADR-0008). Each team then sees only its own line's clients' deals, agreements and work, as today. The alternative models each line as a department, which mixes reporting lines with lines of business. ADR-0008 adds the scope to the security specification.
2. **Leads in phase 04:** a light lead record with import from files, and qualification into parties; campaigns and segments come with marketing in phase 09; no live sync with the external CRM (decided, ADR-0008). The alternative builds the full lead base and campaigns now, which delays retiring Algonova's current operations system.
3. **Quotations in phase 04:** quotations with versions, discount approval and bilingual print are built in phase 04 (decided, ADR-0008), because tax and price determination already exist and won deals need a priced offer; the alternative keeps quotations out until sales orders in phase 06.
