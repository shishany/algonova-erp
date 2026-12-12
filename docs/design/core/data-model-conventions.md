# Data model conventions — قواعد نموذج البيانات

| | |
| --- | --- |
| **Layer** | Core convention, applied by every module (helpers in `core/kernel` and `db/`) |
| **Phase** | 02 (Kernel); binding on every later phase |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005) |
| **Replaces in architecture** | §7 "Shared data model and conventions" (columns, documents, numbers and dates) becomes a summary pointing here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §13 accepted (ADR-0005) |

## 1. Purpose and scope

These rules make every table in Algonova ERP look and behave the same, whichever module owns it. A build session that follows them gets company separation, audit, import and safe concurrent editing without designing them again.

**In scope:**
- schemas and naming
- standard columns and global tables
- references between tables
- record lifecycle (never delete) and locked fields
- the shape of every document
- data types for money, quantities, dates and text
- dated configuration, import keys and concurrency
- migrations and the guard tests that enforce all of this

**Out of scope** (each has its own specification):
- security policies: `security-and-roles.md`
- numbering: `numbering.md`
- audit: `audit-and-history.md`
- document links: `document-flow.md`
- ledger posting and dimensions (finance, phase 05)

**Used by:** every module.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/data-model-conventions.md`).

## 3. Schemas and naming

- **One schema per module**, named by the module key: `core`, `meta`, `workflow`, `numbering`, `audit`, `masterdata`, `finance`, `sales`, `purchasing`, `inventory`, `hr`, and so on. A module never writes to another module's schema. It calls that module's commands and listens to its events.
- **Names:** `snake_case`, English, singular nouns: `sales.order`, `sales.order_line`, `masterdata.party`. Link columns are `<entity>_id`. Yes/no columns read as a statement: `is_active`, `has_attachment`. The single exception is `active`, kept short because every table has it.
- **Bilingual names** are column pairs: `name_en`, `name_ar`. Long descriptions follow the same pattern. A list's other labels live in i18n catalogues, not in tables.
- **Codes:** each master has a human `code`, unique per company, beside its `id`.
- **Reads** go through views in the module's schema with `security_invoker = true`, so RLS applies to the person reading.

## 4. Standard columns

Every table has these columns, added by one helper, `core.add_standard_columns(table)`:

| Column | Type | Rule |
| --- | --- | --- |
| `id` | `uuid` | Primary key, `gen_random_uuid()` |
| `company_id` | `uuid` | Not null; references `core.company`; leading column of every index on the table |
| `created_at`, `created_by` | `timestamptz`, `uuid` | Set by trigger from the session; never changed |
| `updated_at`, `updated_by` | `timestamptz`, `uuid` | Set by trigger on every change |
| `active` | `boolean` | Default true. Records are deactivated, never deleted |
| `source` | `text` | Where the row came from: `manual`, `import`, `api`, `agent`, or an integration key. Default `manual` |
| `external_id` | `text` | The row's id in the source system, if any |
| `version` | `integer` | Starts at 1; +1 on every change; used for safe concurrent edits (§9) |
| `custom` | `jsonb` | Only on extendable tables; holds company custom fields (`screen-engine.md` §5.3) |

The helper also creates:
- the update trigger
- the audit trigger (`audit-and-history.md`)
- the unique import key `(company_id, source, external_id) where external_id is not null`
- RLS with the company policies (`security-and-roles.md`)

### 4.1 Global tables

A table without `company_id` is allowed only for reference data that is the same for everyone and changed only by Algonova:
- currencies, countries, cities, units of measure
- the permission catalogue
- workflow scenarios
- system screen definitions
- document types

Each global table is marked with the comment `global: <reason>`, has RLS on with read-only access for signed-in users, and is listed in the guard test. Everything else is company data.

## 5. Companies, branches and groups

- **Company** (`core.company`) is the legal entity:
  - legal names in both languages
  - commercial registration and VAT number
  - national address
  - base currency (SAR, JOD or OMR)
  - fiscal calendar
  - time zone (Riyadh by default)
  - parent company
- **Branch** (`core.branch`) belongs to one company: address, time zone, and whether it is the main branch. Branch is an optional column on documents and a row-scope option.
- **Group:** companies can share a parent. A user sees several companies only through memberships. A report or figure that spans companies (ADR-0010) follows one mechanism:
  - It needs the **group permission** (`security-and-roles.md` §3 and §4.4). Table policies are never loosened for it.
  - Every module that offers group figures publishes a **group read model**: a security-definer function or view in its own schema that returns amounts per company, account or KPI, and period, gated by `core.my_group_ids()`. It never returns documents, line texts or party details.
  - Amounts are never added across currencies without a dated rate. A read model returns the company amount, its currency, the rate, the rate date and the converted amount; a missing rate leaves the converted amount empty and says so.
  - It carries a *provisional* flag until intercompany is removed, and each use is logged.
  - The guard tests prove that a group user gets no row of a company they do not belong to.
- **Shared masters:** a party or product belongs to one company. It can be **shared** with other companies of the same group through `core.record_share` (record, to company). The owning company edits it; sharing companies read it and keep their own company-specific settings (credit limit, posting group) in their own rows. Documents are never shared.

## 6. References between tables

- A link to a company-owned row uses a **composite foreign key** `(company_id, x_id) → (company_id, id)`, so a row can never point at another company's row. Every company table therefore has a unique key `(company_id, id)`.
- A link to a shared master goes through the share (§5). The link check accepts the owning company or a company the row is shared with.
- A link to a global table is a plain foreign key on the code.
- Every foreign key has an index.
- `on delete` is always `restrict`. Nothing is deleted (§7).

## 7. Record lifecycle

- **Never delete.** `DELETE` is revoked from every application role on every table. A record is deactivated (`active = false`). Lists hide inactive records by default and show them with a filter. A deactivated master cannot be chosen on new documents but stays on old ones.
- **Master records** move `draft → active → blocked`, with `active` beside it:
  - *draft* can be used only on draft documents
  - *blocked* keeps history but stops new use, with a reason
  - moving to *active* can require an approval (workflow scenario per master)
- **Locked once filled:** fields that identify a record (a party's VAT number, a certificate's number, an employee's ID number) can be filled once. Changing them afterwards needs a change request approved through the workflow engine. The change and its approval are kept in the history. The screen definition declares these fields (`lockOnceFilled`); a database trigger enforces them.

## 8. The shape of every document

Orders, invoices, requests, payslips, tickets, journals and so on all follow one shape.

| Part | Rule |
| --- | --- |
| Header and lines | `x` and `x_line`; lines carry `line_no` and the header id with a same-company key |
| Number | `doc_no` from a numbering series (`numbering.md`); unique per company and series |
| Dates | `doc_date` (business date, Riyadh time); other dates as the module needs |
| Party, branch | Where relevant |
| Currency and amounts | `currency`; amounts are exact decimals in that currency; the rate to the company currency is stored with its date when one is used |
| Status | See below |
| Source | Links to the documents it came from, through `document-flow.md` |
| Dimensions | Lines that carry a cost or revenue hold a dimension set (defined by finance) |
| Approval | The workflow instance, if the scenario has one (`workflow-engine.md`) |

**Statuses**

```mermaid
stateDiagram-v2
  [*] --> draft
  draft --> in_approval: submit
  in_approval --> draft: returned / recalled
  in_approval --> approved: final approval
  in_approval --> rejected
  approved --> posted: post (documents that post)
  approved --> cancelled
  draft --> cancelled
  posted --> reversed: reversal document posted
```

- Documents without accounting effect stop at *approved* (or a module status such as *closed*).
- **Posted documents are never edited.** A trigger rejects any change to a posted row except the status move to *reversed*. A correction is a new document (reversal, credit note, adjustment) linked to the original.
- Modules may add their own statuses between these (for example *partly delivered*), declared in their value list. The meaning of draft, approved, posted and reversed is the same everywhere.

## 9. Data types

| Kind | Type | Rule |
| --- | --- | --- |
| Money | `numeric(19,4)` + `currency char(3)` | Rounded to the currency's decimals when shown and posted (SAR 2, JOD 3, OMR 3). Never a float, in the database or in code (`@algonova/i18n` money). |
| Exchange rate | `numeric(19,9)` | Stored with its date and source |
| Quantity | `numeric(19,6)` + unit | Unit conversion through the product's units |
| Percent | `numeric(9,4)` | Stored as the percentage: 15 means 15% |
| Business date | `date` | The calendar date in Riyadh time. "Today" is computed with `core.business_date()` |
| Moment | `timestamptz` | Events, audit, deadlines |
| Hijri date | — | Never stored. Computed for display and print from the Gregorian date |
| Text | `text` | Length limits in the Zod schema, not in `varchar` |
| Status, type | `text` + check constraint | Codes in English; labels from i18n or a value list |
| Phone | `text` | International format (`+9665…`) |
| National address | Structured columns | Building number, street, district, city, postal code, additional number, short address |

**No total crosses currencies** without a dated rate. A report that needs one total shows each currency separately, or converts at a named, dated rate and says so.

## 10. Dated configuration

Rates, thresholds and government codes are never constants in code. They live in dated configuration tables with one pattern:

| Column | Rule |
| --- | --- |
| `key` | For example `vat.standard_rate`, `gosi.employer_rate.saudi` |
| `value` | Typed by the key's definition (decimal, code, json) |
| `valid_from`, `valid_to` | Business dates; periods for one key and company never overlap |
| `source_ref` | The law, circular or decision it comes from, with a link |
| `approved_by`, `approved_at` | A change is approved before it applies |

`core.config_value(key, company, date)` returns the value valid on a date. Documents store the value they used, so reprinting an old document never changes it.

## 11. Concurrency, idempotency and import

- **Concurrency:** every update command carries the `version` it read. If the row has moved on, the command fails with a "changed by someone else" error that shows who changed it. There are no long-held locks.
- **Idempotency:** every command carries an idempotency key. The kernel stores it with the result, so a retried request returns the first result and writes nothing twice.
- **Import:** imports upsert on `(company_id, source, external_id)`. They run as commands, with a dry run and an error report, and they never bypass rules.

## 12. Migrations and guard tests

- One folder per module under `db/`. Files are named `YYYYMMDDHHMMSS_<module>_<change>.sql`, wrapped in `begin; … commit;`, and forward-only. A mistake is fixed by a new migration.
- Every migration runs from a clean machine with `supabase db reset` (ADR-0001).
- Build sessions never apply migrations to a hosted database. The owner applies them with a read-only check query that returns true or false.
- **Guard tests in CI**, run against the real migrated database:
  1. Every non-global table has the standard columns with the right types.
  2. Every non-global table has RLS on, with company policies, and the cross-company test proves another company's rows are invisible.
  3. `DELETE` is not granted to any application role on any table.
  4. Every link column has a same-company composite key and an index.
  5. Every global table carries the `global:` comment.
  6. No `real`, `double precision` or `money` column exists.
  7. Every posted-document table has the "no edit after posting" trigger.

## 13. Decisions taken (owner, 8 Dec 2026)

1. **Shared masters across companies:** a party or product belongs to one company and can be shared with group companies through `core.record_share`, with company-specific settings kept per company (recommended). The alternative is one copy per company, linked by a group key.
2. **Money precision:** store `numeric(19,4)` and round to the currency's decimals on display and posting (recommended), rather than storing at the currency's own precision.
3. **Table names:** singular (`sales.order`) (recommended, matching the existing typed registry), rather than plural.

## 14. Changes recorded after ADR-0010 (9 Dec 2026)

Applied in phase 05: the rule for figures that span companies and group read models (§5).
