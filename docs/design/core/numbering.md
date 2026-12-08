# Numbering — الترقيم

| | |
| --- | --- |
| **Layer** | Core service (`core/numbering`) |
| **Phase** | 03 (Engine) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005) |
| **Replaces in architecture** | The numbering row of §4 points here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0005) |

## 1. Purpose and scope

Every document and master record gets a readable number from a **series**, such as `INV-2026-000123` or `PO-RUH-2612-0042`. Series are configured as data per company. Series for legal documents are **gapless**: every number is used exactly once, in order, and any gap has a recorded reason.

**In scope**
- Series definitions: pattern, counter scope, reset, kind.
- Choosing the series for a document.
- Issuing numbers safely under concurrency.
- The number log, date control and gap detection.
- External (typed) numbers.
- Setting the next number after migration.
- The never-reset invoice counter needed for e-invoicing later (ADR-0002).

**Out of scope**
- The e-invoicing hash chain and QR payload (finance, phase 05). This service only gives the counter.
- Record ids. Every row also has a `uuid` `id` (`data-model-conventions.md`); the number is for people.

**Depends on:** the kernel; the screen engine (each entity names its series); `data-model-conventions.md` (business dates).

**Used by:** every module with documents or coded masters; workflow (instance ids).

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/numbering.md`).

## 3. Concepts

- **Series:** a named numbering rule, for example "Sales invoice" or "Purchase order". It belongs to a document type and a company. It holds:
  - a pattern
  - a counter scope
  - a reset rule
  - a kind
  - when the number is assigned
- **Pattern:** tokens joined with literal text.

| Token | Gives | Example |
| --- | --- | --- |
| `{prefix}` | The series prefix | `INV` |
| `{company}` | The company's short code | `ANS` |
| `{branch}` | The branch's short code | `RUH` |
| `{yyyy}` / `{yy}` | Gregorian year of the document date | `2026` / `26` |
| `{hyyyy}` | Hijri year of the document date | `1448` |
| `{mm}` | Month of the document date | `12` |
| `{seq:n}` | The counter, padded to n digits | `000123` |

  Example: `{prefix}-{yyyy}-{seq:6}` → `INV-2026-000123`.
- **Counter scope:** one counter per company (default), per branch, or one for the whole group.
- **Reset:** never, yearly or monthly, on the Riyadh calendar of the **document date**, not the clock. Hijri-yearly reset is available for series that use `{hyyyy}`.
- **Kind**
  - *Gapless (متسلسل بلا فجوات):* for tax invoices, credit and debit notes, receipts, payment vouchers and journal vouchers. The number is assigned in the same database transaction that makes the document final, so a failure rolls back the number too.
  - *Standard (عادي):* for everything else. Fast; a number may be skipped if a transaction fails, and that is acceptable.
  - *External (خارجي):* the number is typed by the user or comes from an integration. It is checked for format and uniqueness only.
- **Assign at:** *create* (the draft gets its number at once; normal for requests and masters) or *final* (the document gets its number when it is issued, approved or posted; required for gapless series). Until then the document shows a draft reference such as `Draft-7F3A`.

## 4. Business processes

### 4.1 A document gets its number

```mermaid
flowchart TD
  A[Module command<br/>create / issue / post] --> B[numbering.next series, context]
  B --> C{Which series?}
  C -->|selection rules| D[Series chosen]
  D --> E[Lock the counter row<br/>for company, branch, period]
  E --> F{Gapless and date earlier<br/>than the last numbered?}
  F -- yes --> X[Reject: date control]
  F -- no --> G[Counter + 1 → format the pattern]
  G --> H[Write the number log]
  H --> I[Return the number to the command]
  I --> J[Command commits:<br/>document + counter + log together]
```

1. The module's command calls `numbering.next(seriesKey, context)` inside its own transaction. The context holds the company, branch, document date and any fields the selection rules use.
2. **Choose the series.** If the document type has several series, selection rules (the same start-condition builder as the workflow engine) pick the first that matches. Examples: by branch, by document subtype (export or local invoice), or by sales channel. One series is the fallback.
3. **Lock and increment.** The counter row for (series, company, branch if scoped, period key) is locked with `select … for update`, incremented and formatted. Gapless and standard series both use the counter row; PostgreSQL sequences are not used, because they cannot reset by period or guarantee no gaps.
4. **Date control** (gapless series): the document date may not be earlier than the date of the last number issued in the same counter. A back-dated invoice therefore needs either the correct order or an approved exception.
5. **Log:** the number, the series, the document type and id, the user and the time are written to the number log in the same transaction.
6. The command commits. If anything fails, the document, the counter and the log all roll back.

### 4.2 A numbered document is cancelled

A number, once issued, is never reused and never removed:
- A gapless document that must be undone is **reversed or credited** by a new document with its own number. The original keeps its number and moves to *reversed* or *cancelled*.
- A standard-series draft that is cancelled keeps its number with the status *cancelled*.

### 4.3 Gap check

- A nightly job, and an on-demand screen, compare the number log with the counters for every series.
- Any gap in a **gapless** series is an incident. It appears in the monitor and alerts the finance lead. Someone with authority must record a reason. The job never fills a gap by itself.
- Gaps in standard series are listed for information only.

### 4.4 Changing a series

- The pattern, reset rule and scope of a series that has issued numbers can only change **from a future date**, as a new series version (valid from). Numbers already issued never change.
- **After migration**, the next number can be set **forward only**, by a governed command that records the old value, the new value and the reason. It cannot move a counter backwards.

## 5. Data model (`numbering` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **series** | company, key, document_type, name_en/ar, kind (gapless, standard, external), assign_at (create, final), scope (company, branch, group), selection_rule (json), is_fallback, order_no | Delivered defaults per module; companies adjust |
| **series_version** | series, valid_from, pattern, prefix, reset (never, yearly, monthly, hijri_yearly), external_format (regex for external) | Immutable once a number is issued under it |
| **counter** | series, company, branch (nullable), period_key (e.g. `2026`, `2026-12`, `-`), last_value, last_doc_date, last_issued_at | One row per counter; locked on issue |
| **number_log** | series, counter, value, formatted_number, document_type, document_id, doc_date, issued_by, issued_at | Append-only |
| **gap** | series, counter, from_value, to_value, detected_at, reason, reason_by, reason_at | Every gapless gap needs a reason |
| **counter_adjustment** | counter, old_value, new_value, reason, approved_by | Forward only |
| **invoice_counter** | company, last_value | Never reset; one per company; reserved for e-invoicing (ADR-0002) |

All tables carry the standard columns and RLS on `company_id`. A unique index on `(company_id, series, formatted_number)` in the number log, and one on the document table's `doc_no` per series, make a duplicate impossible.

## 6. Rules

1. Legal documents (tax invoices, credit and debit notes, receipts, payment vouchers, journal vouchers) use **gapless** series assigned at **final**. The list is dated configuration, so it can follow regulation.
2. A number is issued only inside a command's transaction, never from the client.
3. A number is never reused, edited or removed.
4. Dates and periods come from the **document date** in Riyadh time, so a document dated 31 December gets the old year even when it is posted after midnight.
5. Every series pattern must contain `{seq}`. A series whose pattern could repeat a number after a reset must include the period in the pattern (for example `{yyyy}` with a yearly reset). The designer checks this.
6. The **invoice counter** increments by one for every invoice, credit note and debit note of the company, whatever the visible series, and is never reset.

## 7. Events

- `numbering.number.issued` (for analytics; modules do not need it)
- `numbering.gap.detected`, `numbering.gap.explained`
- `numbering.counter.adjusted`

## 8. Screens and authority

**Screens**
- Series per document type: pattern preview with a sample number, selection rules, versions.
- Counters: current value per company, branch and period.
- Number log search.
- Gap monitor with "explain gap".
- Counter adjustment, through approval.

**Who may change what**

| Role | May change |
| --- | --- |
| Platform owner | Delivered series and the list of legal document types |
| Company administrator | Series, selection rules and future versions for their company |
| Finance lead | Gap explanations; counter adjustments (with approval) |

## 9. Migration

- Each migrated document keeps its original number as `doc_no`, with `source` and `external_id`.
- After the import, each counter is set forward to the last imported value through §4.4, so new numbers continue the old sequence without a clash.

## 10. Acceptance checks for phase 03

1. 1,000 parallel issues on one series give 1,000 distinct numbers, in order, with no gaps.
2. A gapless issue inside a command that then fails leaves no gap and no log row.
3. Yearly reset follows the document date in Riyadh time: a document dated 31 Dec 2026 at 23:30 Riyadh gets a 2026 number.
4. Date control rejects a gapless document dated before the last numbered one.
5. Selection rules pick the branch series for a Riyadh-branch invoice and the fallback otherwise.
6. The gap check finds a gap made on purpose in a test, raises it, and accepts a reason.
7. A counter cannot be moved backwards.
8. An external number with the wrong format, or one already used, is rejected.
9. RLS: company B cannot see or draw from company A's series, counters or log.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **When legal documents get their number:** at final (issue or post), not at draft (recommended), so cancelled drafts never leave gaps in tax series.
2. **Default counter scope:** per company, with per-branch series available by selection rule (recommended).
3. **Hijri tokens:** offered as an option, not the default; Gregorian year by default (recommended).
