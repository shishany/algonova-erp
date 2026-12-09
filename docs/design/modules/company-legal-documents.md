# Company legal documents — الوثائق النظامية للشركة

| | |
| --- | --- |
| **Group** | Governance and compliance (`docs/module-catalogue.csv` #132) |
| **Schema** | `legaldocs` |
| **Phase** | 04 (register, terms, reminders, renewals, expected and actual costs); posting of renewal costs 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0009) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0009) |

## 1. Purpose and scope

A company must keep its registrations, certificates and licences valid: the commercial registration, the VAT and zakat certificates, the chamber membership, the social insurance certificate, municipal and civil defence licences for each branch, and others. This module keeps one register of these documents per company and branch, with each document's terms (issue date, expiry, certificate file, cost), reminders before expiry, the renewal process, and the renewal costs that flow to company expenses.

**In scope**
- Document types: a catalogue per country, seeded by Algonova as dated configuration with a source, that companies can extend.
- Documents of the company or of one of its branches: type, number, issuing authority, responsible person.
- Terms: each validity period of a document, with its certificate file, issue and expiry dates and cost. Renewing adds a term.
- Reminders before expiry, per document type, to the responsible person and the company's documents mailbox.
- The renewal process: due, in progress, renewed, not renewing, lapsed.
- Expected renewal costs (for the expected expenses list) and actual costs (recorded as company expenses).
- The link to company identifiers (`organisation.md` §4.1): the identifier keeps the number; this module keeps the certificate, the expiry and the renewals.

**Out of scope**
- Employees' documents (iqama, passport, work permit, professional licences): HR (#84, phase 07), on the same pattern.
- Supplier and client documents: parties and vendor management (#63, phase 06).
- Vehicle and equipment documents (registration, insurance, inspection): fleet (#81) and assets.
- Conformity certificates issued for clients: Conformity Advisory (`conformity-advisory.md`).
- Contracts with clients: agreements and renewals (`agreements-and-renewals.md`).
- A general document store with folders and versions: documents management (#44, phase 09).
- Filing with government portals. The platform records what was done; it does not file.

**Depends on:** the core (commands, numbering, collaboration attachments, notifications, workflow, dated configuration, the job service), `organisation.md` (company, branches, company identifiers, working calendar), `parties.md` (issuing authorities as organisation parties; responsible people as employee parties), `company-expenses.md` (renewal costs), `personal-tasks.md` (the renewal task), `currencies-and-rates.md`.

**Used by:** the daily overview (documents expiring), company expenses (expected renewal costs), finance (phase 05: posting of the costs), tenders and client onboarding (copies of valid certificates), the client portal (shared certificates, on request).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Document type | نوع الوثيقة | A kind of registration, certificate or licence in a country, with its issuing authority, typical validity and reminder days |
| Document | الوثيقة | One registration, certificate or licence held by a company or one of its branches |
| Term | مدة السريان | One validity period of a document: issue date, expiry, certificate file, cost |
| Responsible person | المسؤول | The person who renews the document |
| Renewal | التجديد | The process that ends one term and starts the next |
| Lapsed | منتهية دون تجديد | A document whose expiry passed with no renewal and no decision not to renew |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/company-legal-documents.md`).

## 3. Business processes

```mermaid
flowchart LR
  T[Document type<br/>country catalogue] --> D[Document<br/>company or branch]
  D --> TR[Current term<br/>issue, expiry, file, cost]
  TR -- reminder days --> R[Reminders<br/>responsible + mailbox]
  R --> RT[Renewal task<br/>for the responsible person]
  RT --> N{Outcome}
  N -- renewed --> NT[New term<br/>file required]
  N -- not renewing --> C[Closed with reason]
  N -- expiry passes --> L[Lapsed: red on<br/>the daily overview]
  NT --> E[Actual cost →<br/>company expense]
  TR -. expected cost .-> X[Expected expenses]
```

### 3.1 Registering a document

1. A user with `legaldocs.document.create` (company administrator or finance user) adds a document: company, branch (optional; required for types marked *per branch*, such as a municipal licence), type, number, issuing authority (an organisation party; a government authority from the global list), responsible person, and notes.
2. The first term: issue date, expiry date (empty for types that do not expire, such as the unified number), the certificate file (required unless the type says otherwise), the cost paid for it and its currency, and the reference on the authority's portal (an HTTPS link, optional).
3. If the type is linked to a company identifier type (CR, VAT, unified number, municipal licence, chamber), the document's number must equal the company identifier's number. A different number is refused with a link to the identifier's change request (`organisation.md` §3.1). The identifier's issue and expiry dates show the document's current term.
4. Several documents of one type may exist when the type allows it (for example one municipal licence per branch, or several professional licences). Otherwise one active document per company or branch and type.

### 3.2 Reminders

1. Each type has reminder days before expiry (default 60, 30 and 7, as dated configuration). A company may change them for its own use.
2. When the first reminder day is reached, the platform notifies the responsible person and the company's **documents mailbox** (a company setting; in phase 04 an address in the company's own domain), and creates a **renewal task** for the responsible person (`personal-tasks.md`), linked to the document and due on the expiry date minus the type's lead time (default 14 days).
3. Later reminders go to the same people. Only the latest reminder that is due is sent: a document added close to its expiry gets one reminder, not all of them.
4. Reminders stop when the document is renewed, closed or deactivated. Reminders already sent stay in the notifications log.
5. Reminder emails use the notifications service: one message per document, term and reminder day, with retries and the delivery monitor.

### 3.3 Renewal

1. The responsible person starts the renewal (status *in progress*) and may note the steps on the task. Any cost paid during the renewal is recorded as a company expense linked to the document (`company-expenses.md`).
2. **Renewed:** the person records the new term: new issue and expiry dates (the expiry must be after the current one), the new certificate file, the total cost and its currency, and the paid date. The new term becomes current; the old one is kept as *superseded*. If the cost is above zero and was not already recorded, the platform records it as a **paid company expense** (category *government and legal renewals*) through the expenses command, linked to the document and term. The renewal task closes.
3. **Not renewing:** the person records the reason and the end date (for example a branch that closed). The document is closed from that date; its terms and history stay.
4. **Lapsed:** when the expiry passes with no new term and no decision, the document shows as lapsed (red) on the register and the daily overview, and the reminder to the documents mailbox repeats weekly (dated configuration) until it is renewed or closed.
5. A renewal that changes the number (a new licence number) creates a new document that replaces the old one (`replaces` link), because the number is the document's identity. For a type linked to a company identifier, the identifier's change request must be approved first.

### 3.4 Expected costs

Each active document with an expected renewal cost (the last term's cost by default, or a cost entered by the responsible person) appears in the **expected expenses** of `company-expenses.md` on its expiry date, in its currency, until it is renewed or closed. Expected costs are never converted between currencies.

### 3.5 Sharing a certificate

A user with `legaldocs.document.share` can produce a share package of current certificates (for a tender or a client's supplier registration): a PDF bundle with a cover page, and an expiring link through collaboration (`collaboration.md`). Every share is logged with recipient, purpose and expiry.

## 4. Data model (`legaldocs` schema)

All tables are company data with the standard columns (CLAUDE.md rule 3); the type catalogue is global with company additions.

| Object | Key fields | Notes |
| --- | --- | --- |
| **document_type** | code, name_en/ar, country, authority (→ party, optional), per_branch (bool), expires (bool), typical_validity_months, reminder_days (list), renewal_lead_days, file_required (bool), identifier_type (cr, vat, unified_700, municipal_licence, chamber, or empty), multiple_allowed (bool), valid_from, valid_to, source_ref, company (empty for the global catalogue) | Global rows are seeded by Algonova as dated configuration with a source; companies add their own rows and override reminder days |
| **document** | company, branch (optional), type, number, authority (→ party), responsible (→ party, employee role), status (active, renewal_in_progress, closed), closed_on, close_reason, replaces (→ document), share_allowed (bool), notes | Number fill-once; a new number is a new document |
| **term** | document, issued_on, expires_on (empty when the type does not expire), cost, currency, paid_on, portal_ref (HTTPS), state (current, superseded, ended), expense (→ expense, optional) | Never edited after it becomes current, except by reversal through a correction term |
| **expected_cost** | document, amount, currency, basis (last_term, entered) | One per active document; read by company expenses |
| **reminder_schedule** | document, term, reminder_on, days_before, state (pending, sent, cancelled) | Built from the type's reminder days on the term's expiry; the notifications queue sends them |
| **share_log** | documents, recipient, purpose, link_expires_at, shared_by | |

**Statuses**

| Document status | Meaning | Next |
| --- | --- | --- |
| active | Has a current term that has not expired | renewal_in_progress, closed |
| renewal_in_progress | Renewal started | active (new term), closed |
| closed | Not renewing, replaced or deactivated | — |

*Lapsed* is not a stored status: it is computed (active or in progress, with the current term's expiry before today).

### 4.1 Links to other modules

| From | To | How |
| --- | --- | --- |
| document | `core.company_identifier` | Same number; the identifier's dates show the current term |
| term.expense | `expenses.expense` | Created through `expenses.expense.record`, never written directly |
| expected_cost | company expenses' expected list | Read through the reporting view `legaldocs.expected_costs` |
| renewal task | `tasks.task` | Created through `tasks.task.create` with the document as linked record |
| document files | collaboration attachments | Certificate files are attachments of the term, with the type *certificate* |

## 5. Rules and calculations

1. **Dates.** `expires_on` ≥ `issued_on`; a renewed term's expiry is after the current term's expiry; dates are Riyadh business dates.
2. **Days left** = `expires_on` − today (Riyadh). A document is *expiring* when days left ≤ the type's first reminder day, *lapsed* when days left < 0.
3. **One reminder at a time.** For a term, the reminder sent is the smallest `days_before` already reached; a later-reached reminder cancels earlier pending ones. A term's reminders are cancelled when it stops being current.
4. **Money** is an exact decimal with its currency; the currency is the one paid (normally the company's base currency). No conversion.
5. **Never deleted.** Documents are closed or deactivated; terms are superseded. A wrong term is corrected by a correction term that supersedes it, with a reason, and the change is audited.
6. **Seeded types are configuration.** The Saudi catalogue is seeded active (with its source). Jordan and Oman are seeded inactive until an adviser confirms them (as `tax-codes.md`). Validity months and reminder days are data, never constants in code (CLAUDE.md rule 6).
7. **Identifier match.** For a type linked to an identifier type, the document number equals the company identifier's number on the term's issue date.
8. **Confidential types.** A type may be marked confidential (for example a zakat assessment). Its files are hidden from roles without `legaldocs.document.view_confidential` (field right on the term's file).

### 5.1 Saudi seed (illustrative; each row carries its source and valid-from)

| Type | Authority | Per branch | Expires | Identifier |
| --- | --- | --- | --- | --- |
| Commercial registration | Ministry of Commerce | No | Yes | cr |
| VAT registration certificate | Zakat, Tax and Customs Authority | No | No | vat |
| Zakat certificate | Zakat, Tax and Customs Authority | No | Yes | — |
| Social insurance certificate | General Organisation for Social Insurance | No | Yes | — |
| Chamber of commerce membership | Chamber of commerce of the city | No | Yes | chamber |
| Municipal licence | Municipality (Balady) | Yes | Yes | municipal_licence |
| Civil defence licence | Civil defence | Yes | Yes | — |
| Saudization certificate | Ministry of Human Resources | No | Yes | — |
| Unified number (700) | Ministry of Commerce | No | No | unified_700 |
| National address proof | National address service | No | Yes | — |
| Foreign investment licence | Ministry of Investment | No | Yes | — |
| Other | — | Optional | Optional | — |

Typical validity months are seeded per type as configuration and only propose the next expiry; the person always enters the expiry printed on the certificate.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Renewal cost above threshold | type, cost, currency | Off by default; when on, finance manager |
| Document closure (not renewing) | type, per branch | Company administrator |
| Type catalogue change (company additions) | country | Off by default |
| Share package to an outside party | types, recipient kind | Off by default |

**Events published:** `legaldocs.document.registered`, `.renewal_started`, `.renewed` (with term and cost), `.closed`, `.expiring` (with days left), `.lapsed`, `legaldocs.share.created`.

**Listens to:** `core.company.identifier_changed` (warn when a linked document's number differs), `org.branch.deactivated` (propose closing per-branch documents), `masterdata.party.merged` (re-point authorities and responsible people), `tasks.task.completed` (for renewal tasks: offer to record the new term).

## 7. Screens, reports and KPIs

**Screens**
- **Register** (list): company, branch, type, number, responsible, expiry, days left (coloured: lapsed red, inside reminders amber), status; filters by company, branch, type, status and expiring within N days; saved views.
- **Document** object page: header (type, number, authority, responsible, status, days left), terms timeline with files, reminders sent, expenses linked, renewal task, history and comments.
- **Renew** action (dialog): new dates, file, cost and paid date; **Not renewing** action (reason, end date).
- **Types** (company additions and reminder days).
- **Upload** page for documents with their current term.

**Print outputs:** register of documents per company (PDF, both languages); share package (cover page and certificates).

**KPIs**

| KPI | Formula |
| --- | --- |
| Documents expiring in 60 days | Active documents whose current term expires within 60 days |
| Lapsed documents | Active or in-progress documents whose current term expired |
| Renewal cost next 12 months | Sum of expected costs due in the next 12 months, per currency |
| Renewals done on time | Renewals recorded before expiry ÷ all renewals in the period |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Company administrator | Everything in the module for the company, including closure and types |
| Finance user | Register and renew documents, record costs, read everything except confidential files |
| Responsible person (any staff user named on a document) | Read their documents, start and record renewals |
| Any staff user | Read the register of non-confidential types if granted `legaldocs.document.view` (not in the default template) |
| Auditor | Read everything with history |

**Row scope:** *Company* for administrators and finance; *Branches* for branch managers; *Own* (responsible) for responsible people. **Field rights:** files of confidential types need `legaldocs.document.view_confidential`; costs need `legaldocs.document.view_cost`.

## 9. Data migration and import

**Upload template:** documents with their current term (company, branch, type code, number, authority, responsible, issued, expires, cost, currency, portal link), and past terms (optional).

**Phase 04 migration (Algonova's current operations system):**
1. Document types → company additions where they do not match a seeded type; matching ones map to the seeded type.
2. Each document → `document` with its current term; the earlier renewals → superseded terms with their costs.
3. Renewal expenses already recorded → links from terms to the migrated company expenses (`company-expenses.md` §9).
4. The reminder mailbox → the company's documents mailbox setting.
5. Reminders already sent are not migrated; the schedule is rebuilt from the current terms, sending only the latest due reminder.
6. Reconciliation: same count of active documents per company and type; same expiry dates; same total of renewal costs per currency.

## 10. Acceptance checks

1. A municipal licence cannot be saved without a branch; a CR whose number differs from the company identifier is refused with a link to the change request.
2. A document added 20 days before expiry, with reminders 60/30/7, sends one reminder (30) and creates one renewal task; the 7-day reminder follows; renewing cancels it.
3. Renewing with a cost of 2,300 SAR creates one paid company expense linked to the document and term; renewing with zero creates none; the old term stays, superseded.
4. A new expiry not after the current one is refused.
5. A document past expiry with no decision shows as lapsed on the register and the daily overview, and the weekly mailbox reminder repeats.
6. An expected renewal cost appears in expected expenses on the expiry date and leaves them when the document is renewed or closed.
7. A user without `view_confidential` sees the zakat certificate's dates but not its file, in the list, the page, the export and the search.
8. A not-renewing closure keeps every term and stops reminders.
9. RLS: company B cannot read company A's documents, terms, expected costs, reminder schedules or share logs; company additions to the type catalogue are invisible to other companies.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **One register for company and branch documents, with a seeded type catalogue per country:** Algonova seeds the Saudi types as dated configuration with a source (Jordan and Oman inactive until confirmed), and companies add their own types (recommended). The alternative is a free list per company, as today, which loses per-branch licences and the link to company identifiers.
2. **Renewal adds a term:** renewing records a new term with its certificate file and keeps the old one, under the same document; a new number is a new document that replaces the old one (recommended). Today the expiry date on the record is moved, which loses the old certificate and dates.
3. **Reminders reach the responsible person, not only a mailbox:** each document names a responsible person, who gets the reminders and a renewal task, together with the company's documents mailbox (recommended). Today reminders go only to the owner's mailbox; a named person and a task make sure someone acts, and the overview shows what is late.
