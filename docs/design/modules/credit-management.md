# Credit management — إدارة الائتمان

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #162 Credit management) |
| **Schema** | `credit` (the dated limit stays in `masterdata.credit_limit`, `parties.md` §4.9) |
| **Phase** | 05 (after payables and statements; before multi-currency revaluation, `docs/BUILD-PLAN.md`) |
| **Status** | Draft — awaiting the owner's decisions (§11) |
| **Owner decisions needed** | Eight, each with a recommendation filled in (§11) |

## 1. Purpose and scope

Algonova sells on credit. This module decides how much each customer may owe, checks every new document against that, and acts when a customer pays late. It adds to the basic limit check that receivables already describes (`invoicing-and-receivables.md` §3.6): a clear **exposure** figure that shows its parts, a **risk class** from an internal score, **limit requests** and **reviews** through the workflow engine, **exceptions** for documents over the limit, and **credit blocks** proposed from overdue evidence.

**In scope**
- Exposure per customer and company: a dated formula of named components, computed as a read model.
- The credit check on documents (invoices now; sales orders and jobs when they exist), with the result shown on the document.
- Limit requests (new, increase, decrease, temporary), their approval and the effect on the dated limit.
- Credit exceptions: approved room above the limit for one document or one customer, with an expiry.
- The risk class and the internal score; payment behaviour measures per customer.
- Credit blocks proposed by rules, confirmed and released by a person.
- Annual review of limits; optional cover (guarantee, deposit, insurance) as a dated record.
- Credit KPIs, worklists and the credit position page.

**Out of scope**
- The limit table and the block fields themselves: `parties.md` keeps them and `party.can_use`.
- Chasing overdue money, promises and disputes: `collections-and-disputes.md` (#163).
- Sales orders and quotations: phase 06 (the check has the hook).
- External credit bureau feeds: a paid service needs the owner's approval (ADR-0001, §11 decision 6).
- A limit shared across companies of the group: each company sets its own limit; the Group context reads exposure across companies without enforcing a shared limit (§11 decision 8).

**Depends on:** `parties.md`, `invoicing-and-receivables.md`, `currencies-and-rates.md`, `organisation.md` (business lines), `core/workflow-engine.md`, `core/notifications.md`, `core/reporting-and-kpis.md`.
**Used by:** `invoicing-and-receivables.md` (check at issue), `agreements-and-renewals.md` and `requests-and-jobs.md` (check at the billable step), `collections-and-disputes.md` (risk class, block proposals, broken promises), `finance-workspace.md` (credit cards and worklists), later the sales orders module.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Credit limit | الحد الائتماني | The most a customer may owe the company, dated, with a currency |
| Exposure | الانكشاف الائتماني | What the customer owes or will owe: the sum of the formula's components |
| Remaining credit | الائتمان المتاح | Limit plus tolerance minus exposure |
| Risk class | فئة المخاطر | A to D, from the score; groups customers for strategies and terms |
| Score | درجة الائتمان | An internal number 0 to 100 from payment behaviour and an analyst rating |
| Credit check | الفحص الائتماني | The test of a new document against the remaining credit |
| Credit exception | استثناء ائتماني | Approved room above the limit for a document, with an expiry |
| Credit block | إيقاف ائتماني | A block on orders or invoicing for a customer because of credit |
| Cover | ضمان ائتماني | A guarantee, deposit or insurance that supports a customer's credit |
| Review | مراجعة ائتمانية | The yearly look at a customer's limit, class and behaviour |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/credit-management.md`).

## 3. Business processes

```mermaid
flowchart LR
  D[New document<br/>invoice, job, order] --> CK{Credit check}
  CK -- ok --> GO[Proceeds]
  CK -- within tolerance --> W[Proceeds with warning]
  CK -- over limit --> EX[Exception request]
  EX --> AP{Workflow approval}
  AP -- approved --> GO
  AP -- rejected --> STOP[Document held]
  CK -- blocked --> BL[Blocked: approval to proceed]
  O[Overdue and score rules] --> PB[Block proposal]
  PB --> CF{Person confirms}
  CF --> BL
  RQ[Limit request] --> RA{Workflow approval}
  RA --> LM[Dated limit]
```

### 3.1 Exposure
Exposure is computed per customer role, company and currency from the **exposure formula**, a dated configuration of named components. Each component has a sign, a switch and a source. The delivered formula is:

| Component | Sign | Delivered setting |
| --- | --- | --- |
| Open invoices and debit notes (balance after allocations and credit notes) | + | on |
| Approved work not yet invoiced: jobs at billable and agreement invoices due within a dated number of days | + | on |
| Approved sales orders not yet invoiced (when the orders module exists) | + | on from phase 06 |
| Unallocated receipts (advances) | − | on |
| Post-dated cheques held, not yet deposited | − | **off** until deposit (cash and banks keeps them off the ledger) |
| Disputed amounts | + | on (they are still receivable; shown as a separate line, §11 decision 3) |
| Cover (guarantee, deposit, insurance) valid on the date | − | **off** |
| Parent company exposure | + | on when the role says *include parent credit* (`parties.md` §4), depth at most five |

Each figure keeps its currency. The components are converted to the limit's currency at the dated rate of the check date (`currencies-and-rates.md`); the check shows the rate used. The read model is refreshed at every event that changes a component and fully rebuilt by a nightly job; a rebuild never deletes history (a snapshot is kept per day for trend).

### 3.2 The credit check
1. A command that creates or advances a customer document calls `credit.check(customer, company, document, amount, currency, date)`. The call is part of the command, so it cannot be skipped from a screen.
2. If the role has a credit block for the document's purpose (`party.can_use`), the result is **blocked** with the block's reason.
3. Otherwise `exposure_after = exposure + this document's amount` (never counting the document twice if it already sits in a component). The result is:
   - **ok** if `exposure_after ≤ limit`;
   - **within tolerance** if `exposure_after ≤ limit × (1 + tolerance)` (the tolerance is on the limit record); the document proceeds and the warning shows the remaining credit;
   - **over limit** otherwise; and **no limit** if the customer has none and the group says a limit is required (a dated rule by risk class and payment terms, delivered as "payment terms longer than 30 days", matching `parties.md` §5 rule 6).
4. A document that is **over limit** or **blocked** goes to *Credit exception* (§3.4) unless a valid exception already covers it. Per D6 decision 3 only a customer on a block is stopped; an over-limit document waits for its exception decision and is held (not rejected) until then.
5. The result, its components and the rate are stored on the document's check record (`credit.check_log`), so later questions "why was this allowed" are answered by the log.
6. Checks are idempotent by document and version; a re-check after an edit replaces the open result and keeps the earlier in the log.

### 3.3 Limit requests
1. Anyone with the right (salesperson for their customers, collector, finance) opens a **limit request** from the credit position page: type (new, increase, decrease, temporary, review), requested amount and currency, valid from and to, reason, and attachments (financial statements, signed order, guarantee).
2. The request stores a **snapshot**: current limit, exposure, risk class, score, days late, oldest open item, and the suggestion from the score (§3.6). The approver sees the snapshot, not live figures that may change while it waits.
3. The *Credit limit request* workflow scenario decides it (§6). Approval calls the party command that closes the previous dated limit and opens the new one (modules never write another module's tables); a temporary limit has a `valid_to` and the previous limit resumes after it.
4. Rejection records the reason and notifies the requester. A decrease below the current exposure is allowed; it means every new document needs an exception until the exposure falls.

### 3.4 Credit exceptions
1. When a check is over limit or blocked, the system creates a **credit exception request** linked to the document: amount over, customer, segment, reason text from the requester.
2. The *Credit exception* scenario decides it (finance manager, then the owner above a dated amount). Approval creates a **credit exception** with an approved amount, an expiry (dated configuration, delivered at 14 days) and the document it covers. It can also be *standing* for one customer, with a reviewer and a maximum validity of 90 days; the old practice of ignoring the limit forever is not allowed.
3. The held document proceeds only if its check, repeated, finds a valid exception covering the excess. Using it reduces what is left on a standing exception. An expired or exhausted exception is shown on the position page.
4. A blocked customer's exception is a **block release for one document**, decided by the same scenario with the block's reason shown.
5. Segregation (starter rule, *warn*): the person who issues the invoice does not approve its exception.

### 3.5 Credit blocks
1. **Block rules** are dated configuration with a source. A rule is a condition on payment behaviour and an action: for example *overdue balance over an amount for more than a number of business days with no open promise or dispute covering it*, *exposure over the limit by more than a percentage*, *two broken promises in 90 days*.
2. A rule that fires creates a **block proposal** with its evidence (the invoices, the days, the amounts). It appears in the credit controller's worklist and in the daily digest. The rules never place a block by themselves (§11 decision 4).
3. A person **confirms** the proposal (choosing purposes: order, invoicing) or **dismisses** it with a reason. Confirmation calls the party command that blocks the role with reason "credit" and keeps the proposal as the evidence. The block publishes `credit.block.applied`, and the customer's owner and collector are notified.
4. A block lifts only when a person releases it, with a note, after the evidence is cleared (the position page shows whether the rule still fires). A release publishes `credit.block.released`.
5. A block placed here is marked as a credit block, so other blocks (an administrative block on the party) are not lifted by a credit release.

### 3.6 Score and risk class
1. The **scorecard** is dated configuration: factors, weights and bands, each with a source. Delivered factors: weighted average days beyond terms over 12 months; share of the balance more than 30 days overdue; broken promises in 12 months; share of invoiced value disputed in 12 months; relationship age; the **analyst rating** (0 to 100, typed with a note).
2. The score is computed monthly for each customer with at least one invoice, and on demand. It maps to a **risk class** A to D by dated bands, and to a **suggested limit** (a multiple of the average monthly invoiced value, by class, capped by a dated ceiling).
3. The score and class are **advice**. They never set a limit, a block or payment terms; they appear on the request snapshot, in the review and as the segment collections uses for its strategy (§11 decision 2). A person may override the class with a reason; the override is dated and logged.
4. The first score for a new customer has no behaviour data: the class is *unrated* until the analyst rates it or three invoices have been due.

### 3.7 Review
1. A **review** is due on a dated cycle (delivered: every 12 months from the limit's start date; shorter for class C and D).
2. The review worklist lists customers due in the next 30 days, with the snapshot and a suggested action (keep, change, close). The credit controller records the outcome; changing the limit opens a limit request of type *review*.
3. A customer with a limit that has not been reviewed within the cycle plus a grace period appears in the *reviews overdue* KPI.

### 3.8 Cover
A **cover** record (guarantee, cash deposit, credit insurance, other) holds the customer, amount, currency, valid from and to, issuer, reference and attachment. By default cover does not reduce exposure; the switch in the formula turns it on, and the owner decides whether any cover counts (§11 decision 3 sets the default). An expiring cover raises a notification 30 days before.

### 3.9 Cut-over
Opening limits come from the earlier books and are loaded through the parties import and approved by a second person. The first exposure rebuild runs after the opening invoices and receipts are loaded, and its totals are reconciled to the aging (§9).

## 4. Data model (`credit` schema)

Standard columns (id, company, audit, active, source, external id, version) are implied. Amounts are exact decimals with a currency.

### 4.1 Configuration (dated, with a source)

| Object | Key fields | Notes |
| --- | --- | --- |
| **exposure_formula** | company, valid_from, valid_to, source, components (code, sign, enabled, parameters) | Components are a delivered list; the setting is data |
| **scorecard** | company, valid_from, valid_to, source, factors (code, weight, band table), class bands, suggestion multiples, ceiling | Weights sum to 100 |
| **block_rule** | company, code, name_en/ar, condition (condition-builder JSON), purposes, valid_from, valid_to, source | A rule only proposes |
| **credit_requirement** | company, valid_from, source, rule: when a limit is required (payment terms days over, risk class, party group) | |
| **review_cycle** | company, risk class, months, grace days, valid_from, source | |

### 4.2 Records

| Object | Key fields | Notes |
| --- | --- | --- |
| **exposure** (read model) | company, party_role, currency, date, components (json of amounts), total, limit, remaining | One row per customer per day; rebuilt by job |
| **check_log** | document type and id, version, customer, amount, currency, rate used, exposure components, limit, tolerance, result (ok, within_tolerance, over_limit, blocked, no_limit), checked_at, checked_by | Append-only |
| **limit_request** | number, company, customer, type (new, increase, decrease, temporary, review), requested_amount, currency, valid_from, valid_to, reason, snapshot (json), status (draft, submitted, approved, rejected, withdrawn), decided_by, decided_at, workflow instance | Snapshot is fill-once after submit |
| **exception** | number, company, customer, kind (document, standing), document link, approved_amount, used_amount, expires_at, status (requested, approved, rejected, used, expired, cancelled), requested_by, decided_by, reason | Standing exceptions have a reviewer and at most 90 days |
| **score** | company, party_role, computed_on, factors (json), score, class, suggested_limit, currency, analyst_rating, analyst_note, class_override, override_reason | One row per computation; the latest is current |
| **block_proposal** | company, party_role, rule, evidence (json), proposed_on, status (open, confirmed, dismissed, expired), decided_by, decided_at, reason | Confirming calls the parties command |
| **review** | company, party_role, due_on, status (due, done, skipped), outcome (keep, change, close), decided_by, note, resulting limit_request | |
| **cover** | company, party_role, kind (guarantee, deposit, insurance, other), amount, currency, valid_from, valid_to, issuer, reference, attachment | Dated; counted only if the formula says so |
| **behaviour_month** | company, party_role, month, invoiced, collected, average_days_late, oldest_open_days, overdue_balance, broken_promises, disputed_value | Feeds score and KPIs |

### 4.3 Status transitions
- **limit_request:** draft → submitted → approved | rejected; submitted → withdrawn. Approved requests cannot be reopened; a new request supersedes.
- **exception:** requested → approved | rejected; approved → used | expired | cancelled.
- **block_proposal:** open → confirmed | dismissed | expired (an open proposal expires when its rule stops firing).
- **review:** due → done | skipped (skip needs a reason).

## 5. Rules and calculations

1. **Exact decimals;** every amount keeps its currency; exposure is per currency of the limit; no total mixes currencies unless a dated rate converts it and the rate is shown (CLAUDE.md rule 5).
2. **Business dates are Riyadh dates.** "Days overdue" counts calendar days from the due date; "business days" for waits use the company's working calendar (Sunday to Thursday, public holidays as dated configuration).
3. **Rates, thresholds and weights are dated configuration with a source:** exposure formula, tolerance default, exception validity, scorecard, bands, block rules, review cycles. Nothing is a constant in code (CLAUDE.md rule 6).
4. **Every write is a command** (Zod-validated, permission-checked, idempotent, audited): `credit.request.submit`, `.withdraw`, `credit.exception.request`, `.cancel`, `credit.block.confirm`, `.dismiss`, `credit.block.release`, `credit.score.rate`, `.override`, `credit.review.record`, `credit.cover.record`. The decisions of a workflow call the same commands.
5. **Modules never write each other's tables.** Setting a limit calls `party.set_credit_limit`; blocking calls `party.block_role`; releasing calls `party.unblock_role`. The check reads receivables through the read model `ar.invoice_open` and receipts through `ar.receipt_open`.
6. A check never changes a document's amounts, only its credit result and whether it may proceed.
7. A document's check is repeated at the steps that matter (submit, issue); a document already issued is never re-blocked retroactively.
8. A limit decrease or a block never reverses or edits issued documents (CLAUDE.md rule 3).
9. **Multi-company:** a customer with roles in several companies has a position per company; the Group context shows them side by side in the reporting currency with the dated rate and the label "not a shared limit".
10. Personal data: the analyst note and the score are visible to finance and the credit controller only; a salesperson sees class, limit, remaining credit and the block, not the factors.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Credit limit request | customer, requested limit (base), increase amount, request type, risk class | Finance manager; the owner above a dated amount or for class D |
| Credit exception | customer, over-limit amount, segment (risk class), document kind, kind (document, standing) | Finance manager, then owner above a dated amount; standing exceptions always need the owner |
| Credit block release | customer, evidence cleared (yes/no), block age | Finance manager |
| Review override of class | customer, class change | Finance manager |

The delivered amounts start at zero for the owner (as for bill approval) and are set by the owner in dated configuration.

**Segregation of duties (starter rules, *warn*):** the requester of a limit does not approve it; the person who issues an invoice does not approve its exception; the person who confirms a block proposal does not release it.

**Events published:** `credit.check.over_limit`, `credit.check.blocked`, `credit.limit.requested`, `credit.limit.approved`, `credit.limit.changed`, `credit.exception.approved`, `.expired`, `credit.block.proposed`, `.applied`, `.released`, `credit.review.due`, `credit.score.changed` (class change only), `credit.cover.expiring`.
**Listens to:** `ar.invoice.issued`, `.credited`, `.paid`, `.overdue`, `ar.receipt.allocated`, `.reversed`, `work.job.billable`, `agreements.invoice.due`, `collections.promise.broken`, `collections.dispute.opened`, `.closed`, `masterdata.party.merged`, `masterdata.party_role.blocked`, `bank.cheque.deposited`.

## 7. Screens, reports and KPIs

**Screens (by type):**
- **Credit overview** (finance workspace card): customers over limit, blocks active, exceptions waiting, reviews due.
- **Credit position** (object page for a customer role in a company): limit and validity, exposure with its components and the rate used, remaining credit, risk class and score with factors (for finance), payment behaviour, aging, open exceptions, blocks, covers, requests, reviews, history. Simple view shows limit, exposure, remaining and class; full view shows the rest.
- **Limit requests** (list and object page): snapshot, workflow progress, decision.
- **Exceptions** worklist: waiting, with the document, the excess and age; approve in place for those with the right.
- **Block proposals** worklist: evidence, confirm or dismiss.
- **Reviews** worklist.
- **Exposure monitor** (monitor): customers by utilisation, with filter by class, business line and salesperson; chips for *ok / within tolerance / over / blocked*.
- **Scorecard and rules setup** (configuration pages, dated, with the source field).
- **Upload pages:** opening limits (via parties), covers, analyst ratings.
- **On a document:** a credit result chip (*ok, warn, held for exception, blocked*) with the remaining credit and a link to the check log.

**Print outputs:** credit limit approval record, credit review sheet, credit application summary (both languages).

**KPIs** (analytics engine, per company, Group aware):

| KPI | Formula | Good direction |
| --- | --- | --- |
| Credit utilisation | Exposure ÷ limit, top customers and in total (customers with a limit) | Down |
| Customers over limit | Count and exposure over the limit | Down |
| Exposure by risk class | Exposure grouped by class, per currency | — |
| Active credit blocks | Count and exposure | Down |
| Exceptions pending | Count and age in business days | Down |
| Limit coverage | Customers with credit terms and a valid limit ÷ customers with credit terms | Up |
| Reviews overdue | Count of limits past cycle plus grace | Down |
| Average days late | Value-weighted average days beyond terms, trailing 90 days | Down |
| Score drift | Customers whose class worsened this month | Down |
| Cover expiring | Covers expiring in 30 days | Down |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Credit controller | Position, requests (submit), exceptions (request), block proposals (confirm, dismiss), reviews, analyst rating, covers |
| Finance manager | Approve limit requests, exceptions and releases; set scorecard and rule setup |
| Owner | Approve above the dated amount; standing exceptions |
| Salesperson | Read position of own customers (limit, remaining, class, block); open a limit request or an exception for them |
| Collector | Read position and behaviour; propose a block; no limit changes |
| Business line admin | Read exposure of customers tagged to their business line (net) |
| Auditor | Read with history |

Field-level: score factors, analyst note and class override reason are finance-only.

## 9. Data migration and import

Upload templates: opening limits (with currency, validity, tolerance and approval note; approved on load by a second person), covers, analyst ratings. Mapping from earlier systems is recorded in the provenance note. Reconciliation: after the first rebuild, each customer's exposure equals open receivables from the aging plus the loaded advances and approved unbilled work; the count of customers with limits equals the source; every customer blocked in the source is blocked here with a reason.

## 10. Acceptance checks

1. A document that takes exposure above the limit but within tolerance proceeds with a warning that shows the remaining credit.
2. A document over the limit is held and creates an exception request; after approval the repeated check lets it proceed, and the log shows the exception used.
3. A customer on a credit block cannot get a new invoice or order without a release for that document; an administrative party block is not lifted by a credit release.
4. Every check stores its components and the rate used, and re-running the same check returns the same result without a duplicate record.
5. An approved limit request closes the previous dated limit and opens the new one with no overlap; a temporary limit ends on its date and the previous one resumes.
6. A decrease below the current exposure is accepted and the next document needs an exception; issued documents are untouched.
7. A block rule creates a proposal with evidence and never blocks by itself; confirming blocks the role through the parties command; the proposal expires when the rule stops firing.
8. The score changes a class and publishes the event, but never changes a limit or a block.
9. Unallocated receipts reduce exposure; post-dated cheques held do not until deposit; disputed amounts stay in exposure and show on their own line.
10. Parent exposure counts only when the role says so; a loop in the parent chain is refused.
11. A standing exception cannot last more than 90 days and is exhausted when its amount is used.
12. The requester cannot approve their own limit request; the issuer cannot approve their own exception (warn).
13. Every figure on the position page is reachable to its documents in two clicks; every page works in both languages and both directions.
14. RLS: company B cannot read company A's exposure, checks, requests, exceptions, scores, proposals, reviews or covers.

## 11. Decisions taken (owner, accepted in full, ADR-0012)

1. **Accepted.** **A separate `credit` schema; the dated limit stays in parties.** *Taken as recommended:* build this module in its own schema with the limit table left in `masterdata.credit_limit` (already built, with tolerance and approval) and the limit changed only through the parties command. The alternative is moving the limit into the credit schema, which would mean a second migration of data that is already working and a second place to look for a customer's limit.
2. **Accepted.** **The score advises and never decides.** *Taken as recommended:* the score gives a risk class and a suggested limit; a person sets limits and blocks. The class is the segment collections uses. The alternative is automatic limits from the score, which is faster but is wrong for a customer whose history is thin, which is most new clients.
3. **Accepted.** **What counts as exposure.** *Taken as recommended:* open invoices, approved unbilled work and disputed amounts count; unallocated receipts reduce it; post-dated cheques and cover do not reduce it until deposit or until the owner switches cover on. The alternatives are to count cheques at once (risky when they bounce) or to exclude disputed amounts (understates what is at risk).
4. **Accepted.** **Rules propose blocks; a person confirms and releases.** *Taken as recommended:* the rules create proposals with evidence and a finance user confirms within the day; release is also a person. The alternative is blocking automatically after a number of days overdue, which stops sales on a bank delay or an invoice dispute that was not yet logged.
5. **Accepted.** **Exceptions expire.** *Taken as recommended:* an exception covers one document, expires after 14 days and may be standing for a customer only for up to 90 days with the owner's approval. The alternative is an open-ended "ignore the limit" flag per customer, which is how limits stop meaning anything.
6. **Accepted.** **No external rating feed now.** *Taken as recommended:* the analyst types a rating with a note; scoring uses Algonova's own history. A bureau subscription is a paid service and needs your approval later (ADR-0001). The alternative is buying a feed now, which adds cost before there is enough data to compare it with.
7. **Accepted.** **Annual review, shorter for weaker classes.** *Taken as recommended:* every limit is reviewed every 12 months (6 for class C and D); an overdue review is a KPI, not a block. The alternative is no cycle, which lets old limits stand for years.
8. **Accepted.** **Limits are per company; the Group view reads across them.** *Taken as recommended:* each company sets its own limit and the Group context shows the same customer's exposure across companies, without enforcing a shared limit. The alternative is a group limit that every company checks, which needs rules for who owns the room and is better added when a customer actually trades with several companies.
