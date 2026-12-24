# Collections and disputes — التحصيل والنزاعات

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #163 Collections and disputes) |
| **Schema** | `collections` |
| **Phase** | 05 (after credit management, `docs/BUILD-PLAN.md`) |
| **Status** | Draft — awaiting the owner's decisions (§11) |
| **Owner decisions needed** | Nine, each with a recommendation filled in (§11) |

## 1. Purpose and scope

Money that is late has to be chased in a way that is orderly, polite and recorded. This module gives collectors a **worklist** ordered by what matters, a **strategy** that says what to do at each age by customer class, a **log** of every contact, **promises to pay** that are checked against receipts, and **dispute cases** that connect an objection to the invoice and end in a credit note, a rejection or a payment. It replaces the basic reminder steps, contact log, promise and dispute records that `invoicing-and-receivables.md` §3.4 and §3.5 describe, and moves them into their own schema (§11 decision 1).

**In scope**
- Collection accounts per customer and company, assignment of collectors, priority and the worklist.
- Collection strategies by risk class: ordered steps by days past due (reminder, call task, letter, escalation, block proposal, referral).
- Reminders and letters through notifications and print outputs, logged on each invoice.
- Contact log, "do not chase before" dates, and customer collection contacts.
- Promises to pay (single or in instalments) and their check against receipts.
- Dispute cases: reasons, owners, deadlines, lines per invoice, outcomes, root causes.
- Write-off proposals handed to receivables.
- Collections KPIs and manager views.

**Out of scope**
- Issuing invoices, credit notes, receipts, allocation, aging and write-off posting: `invoicing-and-receivables.md` (this module calls its commands).
- Limits, exposure, risk class and blocks: `credit-management.md`.
- Legal action and court filing: only a *referred* status and a hand-off note; no legal case module (§11 decision 7).
- Late-payment fees or interest: not charged by default (§11 decision 9).
- SMS and WhatsApp: when the owner approves a provider (`core/notifications.md`).

**Depends on:** `invoicing-and-receivables.md`, `credit-management.md`, `parties.md` (contacts), `core/notifications.md`, `core/collaboration.md`, `core/workflow-engine.md`, `core/numbering.md`, `organisation.md`.
**Used by:** `credit-management.md` (broken promises, disputed value, block proposals), `finance-workspace.md` (collector workspace), `invoicing-and-receivables.md` (allowance by disputed and overdue status), the commission module (receipts only; no change).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Collection account | حساب تحصيل | One customer in one company, with its strategy, collector and next action |
| Worklist | قائمة التحصيل | The collector's ordered list of customers to act on |
| Strategy | استراتيجية التحصيل | The ordered steps taken by days past due for a class of customers |
| Reminder | تذكير | A message about overdue invoices, logged on each invoice |
| Contact | تواصل | A recorded call, email, visit or note |
| Promise to pay | وعد بالسداد | A customer's dated commitment to pay an amount |
| Dispute case | حالة نزاع | A customer's objection to one or more invoices or lines |
| Root cause | السبب الجذري | Why the dispute arose, for reporting and prevention |
| Do not chase before | لا تتابع قبل | A date on a collection account until which no step runs |
| Referral | إحالة | Handing a customer to the owner or a lawyer outside the system |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/collections-and-disputes.md`).

## 3. Business processes

```mermaid
flowchart LR
  OD[Invoice overdue] --> CA[Collection account]
  CA --> ST{Strategy step due}
  ST --> RM[Reminder]
  ST --> CT[Call task]
  ST --> LT[Letter]
  ST --> ES[Escalation or block proposal]
  CT --> LG[Contact log]
  LG --> PR[Promise to pay]
  LG --> DS[Dispute case]
  PR -- kept --> OK[Cleared by receipt]
  PR -- broken --> CA
  DS --> RS{Outcome}
  RS -- accepted --> CN[Credit note by receivables]
  RS -- rejected --> CA
  RS -- paid --> OK
  ES --> RF[Write-off proposal or referral]
```

### 3.1 Collection accounts and assignment
1. The nightly job (Riyadh time) finds customers with overdue invoices that no case and no promise fully covers, and opens or updates one **collection account** per customer role and company. An account with nothing overdue for a dated number of days is closed (state *clear*).
2. The account takes its **strategy** from the customer's risk class (`credit-management.md` §3.6); unrated customers use the *standard* strategy.
3. The **collector** comes from the assignment rules, evaluated in order (dated configuration): the customer's existing collector (sticky), then rules by business line, customer group or amount band, then the manager's queue. A manager can reassign a collector at any time with a reason; the previous collector is kept in the history.
4. The account carries: overdue amount per currency, oldest days past due, last contact, next action and date, open promise, open dispute value, *do not chase before* date and the **priority**.

### 3.2 The worklist
1. The collector's worklist shows their accounts with the next action due today or earlier, ordered by priority.
2. **Priority** = overdue value converted to the reporting currency at the dated rate × the age weight of the oldest bucket (dated configuration) − a reduction for open promises not yet due; it is shown as a number with its reason ("SAR 84,000, 61 days, no promise").
3. The row shows customer, class, overdue by currency, oldest days, last contact (date and outcome), next promise, dispute value, collector, and the one action that the strategy asks for next. Actions: call, email, record promise, open dispute, set *do not chase before*, escalate, propose block, propose write-off, reassign.
4. A **manager view** shows the same by collector (load, overdue handled, promises kept) and the accounts nobody has touched for a dated number of business days.

### 3.3 Strategies and steps
1. A **strategy** is dated configuration: a name in both languages, the risk class it applies to and its **steps**. A step has: days past due (calendar), channel and template, who it goes to, and the kind of action:

   | Step kind | What happens |
   | --- | --- |
   | Reminder | A message to the customer's collection contact by email and in-app (SMS and WhatsApp later); logged on each invoice listed |
   | Call task | A task on the collector's worklist with a script note |
   | Letter | A printable reminder letter in both languages, with the statement attached; logged |
   | Escalation | A task for the collections manager and a notification to the customer's owner |
   | Block proposal | A proposal to credit management (`credit-management.md` §3.5), never a block |
   | Write-off proposal | A request to receivables' write-off workflow, after the final step and with the manager's approval |
   | Referral | Moves the account to *referred* with a hand-off note to the owner |

2. Three strategies are delivered and editable: **standard** (class A and B: reminder at 1 day, call at 7, letter at 21, escalation at 45), **firm** (class C: reminder at 1, call at 3, letter at 14, escalation at 30, block proposal at 45), **close watch** (class D: reminder at 0, call at 1, letter at 7, escalation at 14, block proposal at 21, referral review at 60). The days are examples set in dated configuration with a source; the owner sets the real ones.
3. Steps are evaluated per **invoice** (age) but sent per **customer** (one message listing the invoices that reached the step), so a customer never receives five messages in a morning.
4. A step runs on **business days** (Sunday to Thursday, public holidays as dated configuration); a step that falls on a weekend runs on the next working day.
5. A step does not run when: the account has a *do not chase before* date in the future; an open promise covers the invoice and is not past its date plus grace; an open dispute covers that invoice's disputed amount (the undisputed remainder is still chased); the customer has opted out of that channel (§5 rule 10).
6. Every reminder and letter is written to the **reminder log** (invoice, step, channel, template version, sent at, recipient, result) and appears on the invoice's history.

### 3.4 Contacts
1. A contact record states channel (call, email, visit, message, note), date and time (Riyadh), who the person was (a party contact), summary, outcome code and next action. Outcome codes are a dated catalogue with Arabic and English labels: *reached, no answer, promised, disputed, refused, will check, paid already, wrong person*.
2. Recording an outcome can start a promise or a dispute from the same form; *paid already* creates a task to check the bank lines (`cash-and-banks.md`) and sets a short *do not chase* date.
3. Notes are not editable after saving; a correction is a new note that links to the old one (history is kept).
4. The customer's **collection contact** is a party contact with the purpose *collections*; if none, the account's reminder goes to the billing contact and the collector sees a warning.

### 3.5 Promises to pay
1. A **promise** is recorded against a customer (and optionally named invoices): promised-by contact, channel, date recorded, and one or more **promise lines** (date, amount, currency). Instalments are several lines.
2. Limits (dated configuration): the latest promise date is at most 30 days from today for a collector; beyond that needs the collections manager. At most two open promises per customer.
3. The **promise job** runs each business day: for each line due, after the **grace period** (delivered at one business day), it sums receipts allocated to the covered invoices (or, if none are named, to the customer's oldest invoices) since the promise was recorded. The line becomes *kept* (amount reached), *partly kept* (some received) or *broken* (nothing). The promise state follows its lines.
4. A **broken** promise returns the customer to the worklist the next day with the reason, publishes `collections.promise.broken`, counts in credit management's behaviour and the score, and is part of the escalation (a second broken promise in 90 days adds an escalation task).
5. A kept promise releases the *do not chase* effect and publishes `collections.promise.kept`.
6. A promise never changes an invoice, its due date or its aging; it only pauses reminders.

### 3.6 Dispute cases
1. **Opening.** A collector (or any user with the right: salesperson, job owner) opens a case from an invoice or from the customer's account. A case has a customer, a **reason** (from a dated catalogue: price, quantity or service not delivered, tax, duplicate invoice, quality, payment not applied, other), a description, attachments, a **case owner** and a **due date**.
2. **Lines.** The case has one or more lines, each an invoice (optionally an invoice line) and a **disputed amount** (up to the invoice's open balance). The same invoice may be in only one open case for the same amount. Opening a case publishes `collections.dispute.opened`.
3. **Owner and deadline.** The case owner is proposed by the reason (the catalogue maps each reason to a role: price and tax to finance, service not delivered to the job's owner, quality to operations). The due date is the reason's deadline in business days (dated configuration). The collector remains responsible for telling the customer.
4. **Effect on collections.** The disputed amount of each line is excluded from the collectable overdue and from steps; the rest of the invoice and the customer's other invoices continue (§11 decision 2). The disputed amount stays in the aging and in credit exposure, shown on its own line (`credit-management.md` §3.1).
5. **States.** *Open → in review → awaiting customer → resolved → closed.* *Awaiting customer* stops the deadline clock; the case returns to *in review* when the customer answers. A case past its due date is *late* (a flag, not a state), notifies the owner and their manager, and appears in the KPIs.
6. **Outcome per line:**
   - **Accepted:** the amount to credit and the reason; the collector or owner creates the **credit note request**, which calls receivables' credit note command (so approval, tax reversal and posting follow receivables' rules). The line is resolved when the credit note is issued (`ar.invoice.credited`); a case cannot be closed with an accepted line that has no credit note.
   - **Partly accepted:** an accepted amount as above and the remainder rejected or withdrawn.
   - **Rejected:** a reason and a message to the customer; the amount returns to the collectable overdue and the strategy resumes at the step it would have reached.
   - **Withdrawn / paid:** the customer paid or dropped it; allocation shows the receipt.
7. **Closing.** The case closes when every line is resolved and the figures agree with the ledger (disputed amount = credited + rejected + withdrawn). The closer records the **root cause** (a dated catalogue: pricing error, scope not agreed, delivery delay, duplicate billing, customer cash flow, wrong customer details, other) and what to change. Closing publishes `collections.dispute.closed`.
8. **Reporting.** A monthly report lists root causes with count and value by business line, owner and salesperson, delivered to the cause's owners (`core/reporting-and-kpis.md`).

### 3.7 Write-off proposals and referral
1. After the strategy's final step, or when the manager decides, the collector submits a **write-off proposal**: invoices, amounts, history of contacts and promises, and a recommendation.
2. The proposal goes to receivables' *Write-off* scenario (finance manager, then owner, `invoicing-and-receivables.md` §6). This module never posts a write-off; it records the result when receivables publishes it, and closes the account.
3. A **referral** moves the account to *referred*, stops all steps, notifies the owner and records the hand-off note and the person it went to. The account returns to the worklist if the owner marks it *returned*. There is no legal case record here (§11 decision 7).

### 3.8 Statements, letters and confirmation
A **statement of account** (open items, aging, credit notes and receipts since a date) and a **reminder letter** print or send per customer in both languages through print outputs. A **dispute acknowledgement** and a **dispute outcome letter** are generated from a case. The customer's **balance confirmation** remains in receivables.

### 3.9 Cut-over
Open invoices already have aging from receivables. Notes held in earlier systems load as contact-log entries (source `import`); open promises load only if dated in the future. Disputes known at cut-over are entered as cases before the first strategy run, so the first reminders do not chase disputed amounts.

## 4. Data model (`collections` schema)

Standard columns (id, company, audit, active, source, external id, version) are implied. Amounts are exact decimals with a currency.

### 4.1 Configuration (dated, with a source)

| Object | Key fields | Notes |
| --- | --- | --- |
| **strategy** | company, code, name_en/ar, risk_class (set), valid_from, valid_to, source | |
| **strategy_step** | strategy, days_past_due, kind (reminder, call_task, letter, escalation, block_proposal, writeoff_proposal, referral), channel, template, audience, order | Steps are versioned with the strategy |
| **assignment_rule** | company, order, condition (business line, party group, amount band, class), collector (user or team), valid_from, source | Sticky customer assignment is the first rule |
| **priority_weights** | company, age buckets and weights, promise reduction, valid_from, source | |
| **outcome_code** | code, name_en/ar, starts (none, promise, dispute, task), valid_from | |
| **dispute_reason** | code, name_en/ar, owner role, deadline_business_days, valid_from | |
| **root_cause** | code, name_en/ar, valid_from | |
| **promise_rule** | company, max_days_ahead, max_open_promises, grace_business_days, valid_from, source | |

### 4.2 Records

| Object | Key fields | Notes |
| --- | --- | --- |
| **account** | company, party_role, strategy, collector, state (active, clear, referred, on_hold), overdue_by_currency (json), oldest_days, priority, priority_reason, last_contact_at, next_action, next_action_on, do_not_chase_before, referred_to, referred_note | One per customer role and company |
| **assignment_history** | account, collector, from, to, reason, by | Append-only |
| **action** | account, kind (call_task, escalation, proposal, review), due_on, assigned_to, state (open, done, skipped), outcome, source step | Worklist items |
| **contact** | account, channel, happened_at, party_contact, summary, outcome_code, next_action_on, linked contact (correction), by | Fill-once |
| **reminder_log** | account, invoice, step, channel, template, version, sent_at, recipient, result | Append-only |
| **promise** | number, company, customer, invoices (links), promised_by, recorded_on, state (open, kept, partly_kept, broken, cancelled), by | |
| **promise_line** | promise, due_on, amount, currency, received_amount, state (open, kept, partly_kept, broken), checked_on | |
| **dispute_case** | number, company, customer, reason, description, owner, due_on, state (open, in_review, awaiting_customer, resolved, closed), late (flag), awaiting_since, closed_on, root_cause, change_note, opened_by | |
| **dispute_line** | case, invoice, invoice_line, disputed_amount, currency, outcome (pending, accepted, partly_accepted, rejected, withdrawn), accepted_amount, rejected_amount, withdrawn_amount, credit_note (link), resolved_on | Sum of amounts = disputed amount |
| **dispute_message** | case, direction (to customer, from customer, internal), text, attachments, sent_at, by | Uses the collaboration service |
| **writeoff_proposal** | account, invoices and amounts, recommendation, status (draft, submitted, approved, rejected), receivables workflow link | |

### 4.3 Status transitions
- **account:** active → clear (nothing overdue for the dated days) → active; active → on_hold (do not chase) → active; active → referred → active (returned). Clear accounts keep history.
- **promise:** open → kept | partly_kept | broken | cancelled. A cancelled promise needs a reason. Lines are decided by the job, not edited.
- **dispute_case:** open → in_review → awaiting_customer ⇄ in_review → resolved → closed. *Resolved* needs every line with an outcome; *closed* needs the root cause and agreement with the ledger. A closed case is read-only; a new objection is a new case.

## 5. Rules and calculations

1. **Exact decimals and currency:** every amount keeps its currency; overdue and disputed values are per currency; the priority converts to the reporting currency at the dated rate and shows the rate (CLAUDE.md rule 5).
2. **Business dates are Riyadh dates;** steps and deadlines count business days on the company's working calendar (Sunday to Thursday; public holidays as dated configuration).
3. **Dated configuration with a source:** strategies and steps, assignment rules, weights, promise rules, reasons, deadlines, outcome codes, root causes. Nothing is a constant in code (CLAUDE.md rule 6).
4. **Every write is a command** (Zod-validated, permission-checked, idempotent, audited): `collections.contact.record`, `collections.promise.record`, `.cancel`, `collections.dispute.open`, `.line.add`, `.line.resolve`, `.close`, `collections.account.assign`, `.hold`, `.refer`, `collections.writeoff.propose`, `collections.step.run`. The nightly job calls the same commands.
5. **Modules never write each other's tables.** Credit notes are requested through receivables' command; blocks are proposed through credit management; notifications go through the notification service; no step edits an invoice.
6. **Idempotent steps:** a step runs once per invoice, step and day; re-running the job sends nothing twice (`core/notifications.md` §4.2).
7. **Promise lines are decided only by receipts allocated after the promise was recorded;** an allocation reversed later re-opens the line's result at the next job run.
8. **Disputes pause only what is disputed.** `collectable = overdue − disputed amounts on open lines`.
9. **A dispute cannot change money by itself.** Only an issued credit note, an allocation or an approved write-off changes a balance; the case follows the ledger, never the other way.
10. **Contact preferences and consent (PDPL):** each party contact has the channels it accepts and the purposes it consents to (`parties.md`); a step skips a channel the contact has not allowed, and the skip is logged. Reminders are factual and polite by template; templates are versioned and approved by finance.
11. **Escalation text and letters** use both languages; the customer's preferred language is used, with the other attached when the contact asks.
12. **Posted documents are reversed, never edited** (CLAUDE.md rule 3); a collections record is corrected by a new record linked to the old.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Promise beyond the limit | customer, days ahead, amount | Collections manager |
| Dispute credit note | case, amount, reason, customer | Through receivables' credit note approval; the case's owner confirms the amount first |
| Write-off proposal | amount, age, class | Receivables' *Write-off* scenario (finance manager, then owner) |
| Referral | customer, amount, age | Collections manager, then owner |
| Reopen a closed case | case age | Finance manager (rare; creates a linked new case instead when possible) |

**Segregation of duties (starter rules, *warn*):** the collector who proposes a write-off does not approve it; the person who confirms a credit note's amount in a case is not the one who issued the invoice.

**Events published:** `collections.step.sent`, `collections.contact.recorded`, `collections.promise.recorded`, `.kept`, `.broken`, `collections.dispute.opened`, `.late`, `.closed`, `collections.account.referred`, `.returned`, `collections.writeoff.proposed`.
**Listens to:** `ar.invoice.issued`, `.overdue`, `.paid`, `.credited`, `ar.receipt.allocated`, `.reversed`, `credit.block.applied`, `.released`, `credit.score.changed`, `masterdata.party.merged` (accounts, cases and promises move to the kept party), `bank.line.matched`, `bank.cheque.returned` (a returned cheque re-opens the invoice's overdue state and adds a contact note).

Events keep the names already reserved by receivables (`ar.dispute.opened`, `.closed`) as aliases for one release so no listener breaks; the owner module is this one.

## 7. Screens, reports and KPIs

**Screens (by type):**
- **Collections workspace** (finance workspace, collector role): today's actions, promises due, disputes late, overdue by age as KPI tiles; the worklist below.
- **Worklist** (worklist): accounts by priority, with the reason and one next action; chips filter by state, class and collector.
- **Collection account page** (object page): overdue by currency and aging, invoices with step reached, contacts, promises, disputes, reminders sent, block state and risk class, notes, history; one gold next action; simple and full views.
- **Contact form** (quick action): channel, who, summary, outcome; with *record promise* and *open dispute* inline.
- **Promises** (list and object page): lines, received, state, who recorded.
- **Dispute cases** (list and object page): lines, reason, owner, due date and *late* chip, messages, attachments, outcome, credit note link, root cause.
- **Manager view** (monitor): load by collector, untouched accounts, promises kept rate, late disputes.
- **Strategy and rules setup** (configuration, dated, with source field): strategies and steps, assignment, weights, reasons, root causes.
- **Reminder log** (list): by invoice and customer.
- **Upload pages:** contact notes, disputes open at cut-over.

**Print outputs:** statement of account, reminder letter, dispute acknowledgement, dispute outcome letter, write-off proposal sheet (both languages).

**KPIs** (analytics engine, per company, Group aware):

| KPI | Formula | Good direction |
| --- | --- | --- |
| Overdue receivables | Past-due open invoices by currency, by age bucket | Down |
| Collectable overdue | Overdue minus disputed amounts | Down |
| Collection effectiveness | Receipts on invoices due in the period ÷ (opening overdue + due in the period) | Up |
| Average days late | Value-weighted days beyond terms, trailing 90 days | Down |
| Promises kept | Kept promise value ÷ promise value due, trailing 90 days | Up |
| Promise coverage | Overdue value with a live promise ÷ overdue value | Up |
| Disputed value | Disputed amounts on open lines | Down |
| Dispute cycle time | Average business days from opening to closing | Down |
| Late disputes | Open cases past their due date | Down |
| Dispute rate | Disputed invoiced value ÷ invoiced value, trailing 12 months | Down |
| Touch rate | Accounts with a contact in the last 7 business days ÷ active accounts | Up |
| Write-off proposed | Value and share of invoiced value | Down |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Collector | Worklist, contact, promises, open and work dispute cases for assigned accounts; propose block and write-off; read receipts and aging |
| Collections manager | Reassign, set strategies and rules, approve promises beyond limit, referrals, late-case escalation, all collectors' accounts |
| Finance manager | Everything above; approve write-off proposals; reopen cases |
| Dispute case owner (any user named on a case) | See and answer the cases assigned to them; add notes and attachments; propose an outcome |
| Salesperson | Read the collection account and cases of their own customers; add notes; no promises or outcomes |
| Credit controller | Read accounts, promises and cases; receive block-proposal evidence |
| Business line admin | Read overdue and disputed value of customers tagged to their business line (net) |
| Auditor | Read with history |

Field-level: contact notes are visible to collectors, managers, finance and the case owner; internal dispute messages are not shown to the salesperson unless they are the case owner.

## 9. Data migration and import

Upload templates: contact notes, open disputes, open promises (future-dated). The mapping from earlier systems is recorded in the provenance note. Reconciliation: overdue per customer and currency equals the aging in receivables; disputed value per customer equals the source's disputed list; no account has a step due on the first run for a disputed amount.

## 10. Acceptance checks

1. A customer with an invoice overdue gets a collection account the next morning, with a strategy from its class and a reason on the priority.
2. A reminder step sends one message per customer listing all invoices that reached it, writes one log row per invoice, and a second run the same day sends nothing.
3. A step falling on a Friday or a public holiday runs on the next working day.
4. A *do not chase before* date, an open promise within its date plus grace, and a customer's refusal of a channel each stop the matching step, and the skip is logged.
5. A promise of three instalments: with the first received, the first line is kept and the others stay open; with nothing received a business day after the second date, the second line is broken, the customer returns to the worklist the next day, and the event is published.
6. A promise over 30 days ahead needs the manager; a third open promise is refused.
7. A dispute on SAR 4,000 of a SAR 10,000 invoice pauses reminders for the SAR 4,000 only; the other SAR 6,000 is still chased; aging and credit exposure still include the whole invoice, with the disputed part on its own line.
8. An accepted dispute cannot close without an issued credit note; when the credit note is issued, the line resolves and the case can close; the case total agrees with the ledger.
9. A rejected dispute returns its amount to the collectable overdue and the strategy resumes at the step the invoice's age has reached.
10. A case past its due date is flagged *late* and notifies the owner and manager; *awaiting customer* stops the clock.
11. Closing a case needs a root cause; the monthly report lists causes by owner.
12. A write-off proposal goes through receivables' scenario and this module never posts it; the account closes only on the approved result.
13. A customer merged into another moves its account, promises, cases and contacts to the kept party.
14. A reversed receipt after a *kept* promise re-opens the line at the next run.
15. The collector's worklist reaches any KPI's records in two clicks; every page works in both languages and both directions.
16. RLS: company B cannot read company A's accounts, contacts, promises, cases, reminders or proposals; a salesperson sees only their own customers' accounts and cases.

## 11. Decisions taken (owner, accepted in full, ADR-0012)

1. **Accepted.** **A separate `collections` schema that takes over reminders, contacts, promises and disputes from the receivables schema.** *Taken as recommended:* `collections` owns them (none is built yet), receivables keeps the invoice, receipt, aging, credit note and write-off commands, and `invoicing-and-receivables.md` §3.4, §3.5 and §4 are updated to point here. The alternative is keeping them in `ar`, which makes one schema carry two modules and breaks the one-schema-per-module rule.
2. **Accepted.** **A dispute pauses only the disputed amount.** *Taken as recommended:* the disputed part of an invoice and nothing else is excluded from chasing; the rest keeps its steps. The alternative (the receivables spec's wording: a dispute pauses reminders for its invoices) is simpler but lets a small disputed amount stop the chase of a large undisputed balance.
3. **Accepted.** **A promise pauses reminders until its date plus one business day, and a second broken promise in 90 days escalates.** *Taken as recommended:* the latest promise date is 30 days ahead for a collector (more with the manager), at most two open promises per customer, grace of one business day. The alternative is no limits, which lets a promise stall collection for months.
4. **Accepted.** **Strategies follow the risk class, with three delivered.** *Taken as recommended:* standard, firm and close watch, with steps at the days shown in §3.3, all editable as dated configuration; you set the real days. The alternative is a single strategy for everyone, which treats a customer who is two days late like one who is two months late.
5. **Accepted.** **Channels now: email, in-app notification and print.** *Taken as recommended:* build these three; SMS and WhatsApp wait for the provider decision already open in the notifications specification. The alternative is waiting for all channels, which delays the whole module for a provider choice.
6. **Accepted.** **Accepted disputes end in a credit note, never in a direct reduction.** *Taken as recommended:* the case asks receivables for a credit note and closes only when it is issued, so tax reversal, approval and numbering follow the usual rules. The alternative is adjusting the invoice balance from the case, which hides the reason from the tax return and the statements.
7. **Accepted.** **Referral is a status and a hand-off note, not a legal module.** *Taken as recommended:* record who it went to and when; no case file for lawyers yet. The alternative is a legal-case module with court fees and hearing dates, which is a separate catalogue item and has no client asking for it.
8. **Accepted.** **Collectors are assigned by rule, with the customer's current collector kept.** *Taken as recommended:* rules by business line, customer group and amount band, with sticky assignment and a manager override with a reason. The alternative is assigning each customer by hand, which leaves new customers without anyone.
9. **Accepted.** **No late-payment fee or interest by default.** *Taken as recommended:* none is charged; if a contract states a fee, it can be added later as a dated rule that creates a debit note through receivables, with the contract reference. The alternative is charging interest on every overdue invoice, which Algonova's contracts do not say and which strains the customer relationship.
