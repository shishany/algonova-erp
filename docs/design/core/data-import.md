# Data import and migration — استيراد البيانات والترحيل

| | |
| --- | --- |
| **Layer** | Core service (`core/integration`, `integration` schema); `apps/worker` runs the jobs, `apps/web` shows the Upload page |
| **Catalogue** | #12 Data import and migration |
| **Phase** | 02 (Engine, the gap). First slice in the phase that follows the owner's review; opening balances with the finance parallel run (05); every later migration (06 onward) |
| **Status** | Reviewed; owner decisions taken (ADR-0014) |
| **Adds to** | `integration-and-data-exchange.md` §4.6 (importing data) and §4.7 (migration projects). Read it first |
| **Owner decisions** | Accepted in full, each as recommended (§11, ADR-0014) |

## 1. Purpose and scope

The integration specification fixes the idea: a file or an earlier system is loaded through the same commands as a person typing, with a template, a mapping, a dry run, an error report and a reconciliation. This specification makes that buildable. It adds what a build session needs and the earlier text leaves open: the shape of an **import definition**, **staging**, the rules for **reading files** (Arabic, digits, dates), the meaning of **modes** and **empty cells**, **reference resolution**, **re-runs**, **opening balances and open documents**, **undoing** an import, **source profiles**, and the **reconciliation report** that closes a migration step.

**What it leaves to the integration specification:** the one-door rule, idempotency on `(company_id, source, external_id)`, secrets, retention classes, the integration monitor, the `import` permission action, and the job service. Nothing here changes them.

**In scope**
- The import definition each entity declares, and the upload template generated from it.
- Staged rows, validation, dry run, apply, undo.
- Mapping and transforms, and the source profile of an earlier system.
- Migration projects: steps, measures, delta runs, cut-over, sign-off.
- Opening balances and open documents (through the finance commands).
- The import report in both languages.

**Out of scope**
- Connectors that deliver data on a schedule: the integration hub (`integration-hub.md`), which shares this service's mapping and command path.
- What a record means in each module (its fields and rules): the module's specification. This service only loads it.
- The Phase 04 Tracker importer: it stays as built (a one-off, commands only, reconciled); later migrations use this service.
- Cleaning and merging duplicate records over time: master data governance (catalogue #165).

**Depends on:** the kernel (commands, idempotency), the screen engine (entities, fields, value lists, custom fields), identity (the `import` action, field rights), numbering (counters moved forward), the finance commands for opening entries, the job service, storage through its adapter.

**Used by:** every module (its **Upload** page and its section 9), the migration of each company, and the integration hub (a pull connector produces the same staged rows).

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/data-import.md`, harvest-matrix rows DI-01 to DI-18).

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Import definition | تعريف الاستيراد | What an entity declares so it can be loaded: natural key, fields, order, modes, measures. Generated into the template and the mapping screen |
| Template | قالب الرفع | The Excel file generated from the definition, with a version |
| Staged row | صف مرحلي | One uploaded row kept with its raw and normalised values and its status, so the job can stop and resume |
| Mode | نمط الاستيراد | Create only, update only, or create or update |
| Assumption | افتراض | A default the import applied because the file had no value (for example *country assumed Saudi Arabia*). Counted and reported by category |
| Import link | رابط الاستيراد | The record of which job and row made a record, with a hash of the row |
| Source profile | ملف النظام المصدر | A named, versioned set of mappings and file layouts for one earlier system |
| Measure | مقياس التطابق | A figure compared between the source and the platform: a count, or a sum per currency |
| Delta run | تشغيل الفروقات | A repeat of a step shortly before go-live that loads only what changed |
| Opening entry | قيد الافتتاح | The one balanced entry per company, currency and cut-over date that carries ledger balances in |

```mermaid
flowchart LR
  F[File<br/>or connector pull] --> S[Stage rows<br/>raw + normalised]
  S --> M[Map and transform<br/>profile or saved mapping]
  M --> V[Validate<br/>schema, rules, references]
  V --> D[Dry run<br/>commands, rolled back]
  D --> A[Apply<br/>commands, savepoint per row]
  A --> L[Import links<br/>job, row, hash]
  A --> R[Reconciliation<br/>measures vs source]
  V & D & A --> E[Report<br/>error, warning, assumption]
  R --> SO[Step sign-off]
```

## 4. Business processes

### 4.1 What an entity declares (the import definition)

1. An entity that allows import declares, next to its screen definition: the **natural key** (the fields that identify a record when there is no external id, for example VAT number, or code), the **importable fields** (a field that a rule or a workflow computes is not importable), the **load order** among entities (parties before agreements before jobs), the **modes** it allows, the **measures** its reconciliation uses, and whether a loaded record enters **draft or its approval workflow**.
2. A guard test checks that every field in the definition is a real column or a custom field, that every required field is either importable or defaulted, and that every entity named in a reference exists (the same kind of test the object-page definitions already have).
3. The **template** is generated from the definition and carries a **version** (a hash of the definition). A file made from an older template version is accepted if every column it has still exists; otherwise the page says which columns changed.

### 4.2 The template

One Excel file, with:
- **Data** sheet: bilingual column headers (English above Arabic), required columns marked, one example row marked as an example, the company's custom fields, the type and an accepted-format hint under each header.
- **Instructions** sheet in both languages: the key, the mode choices, how empty cells are read, and the date and number formats accepted.
- **Lists** sheet: one column per value list with its codes and both names.
- **Control totals** sheet: the figures the sender says the file holds (row count, and a total per currency for money columns). They feed the reconciliation (§4.9).

Rules: no macros; the file is `.xlsx` or `.csv` only; formulas are read as their stored values and never evaluated.

### 4.3 Reading a file

1. **Encoding.** CSV is read as UTF-8 (with or without a byte-order mark). A file that is not valid UTF-8 is tried as the common Arabic Windows encoding, and the page shows a sample of the result for the user to confirm. Nothing is guessed silently.
2. **Digits.** Arabic-Indic and Western digits are both read as numbers. Arabic decimal and thousands separators are understood.
3. **Dates.** A date is read in the format chosen on the mapping (day-month-year by default). A date with no time zone is a Riyadh business date. A Hijri date is accepted only when the column is declared Hijri, and is converted for storage as Gregorian; the original is kept in the staged row.
4. **Text.** Leading and trailing spaces, non-breaking spaces and invisible direction marks are removed. For matching only (never for storing), Arabic text is normalised: letter variants of alef, ya and ta marbuta are folded and diacritics and elongation are dropped.
5. **Money and quantities** are read as exact decimals with their currency. A value with more decimals than its currency allows is an error, never rounded (integration spec rule 6).
6. **Size.** A job has a row limit (dated configuration, default 20,000). A larger file is split by the tool into **parts** of one step, applied in order.

### 4.4 Staging

1. On upload the file is stored through the storage adapter and its rows are written to **staged rows** with the raw cells and, after mapping, the normalised values. Validation, dry run and apply all work on the staged rows, so a job can be stopped, fixed and resumed without uploading again.
2. Each staged row has a status: `staged`, `valid`, `rejected`, `dry_run_ok`, `applied`, `skipped_unchanged`.
3. Who may see staged rows: the person who uploaded, and people with `import` on the entity who may also read the entity's fields. Field rights apply to the staged and error views as they do to the entity.

### 4.5 Mapping, modes and empty cells

1. **Mapping.** Source column → field, with a transform: the five of the integration specification (`trim`, `date_format`, `lookup_by_code`, `lookup_by_external_id`, `map_value`) and these additions: `number`, `digits`, `normalise_text`, `split`, `join`, `default` (applies a value when empty and records an **assumption**), `when` (use a value only if another column has a given value), and `currency_check` (the currency column must agree with the amount's decimals).
2. A mapping is saved per entity and source profile, with a version. A new version never changes jobs that have already run.
3. **Mode.** *Create only* refuses a row whose key exists. *Update only* refuses a row whose key does not exist. *Create or update* (the default) does either.
4. **Empty cells.** An empty cell **leaves the stored value unchanged** when updating. A column marked *clear when empty* sets the field to empty. A required field cannot be cleared.
5. **What may be updated.** A mode of update never changes a posted document, a closed period or a field that is fill-once after approval; those rows are rejected with the reason (the entity's own rule), never forced.

### 4.6 References

A cell that names another record (a party on an agreement, an account on an opening line) is resolved in this order, as the mapping chooses:
1. by **code** in the target entity, within the company;
2. by **external id** for the same source;
3. by **name**, an exact match after normalisation, in the language of the column.

More than one match is an **ambiguity error** that lists the candidates' codes. No match is an error: the import never creates a missing reference on the side. A reference to a record created earlier in the same file or job is found (dry run included), so entities are loaded in definition order.

### 4.7 Validate, dry run, apply

1. **Validate** checks every staged row against the entity's Zod schema, the screen engine's rules, the mode and the references. It writes nothing outside the staging tables and the report.
2. **Dry run** calls each row's command inside **one transaction that is rolled back** at the end, a savepoint per row, so rows see the rows before them. It proves rules, numbering, permissions and approvals will behave, and shows the counts to create, update, skip and reject. It does not move counters (numbering draws are rolled back).
3. **Apply** calls the commands in the worker, a savepoint per row, as the person who started the job, with the channel `import` and the job id in the audit. A rejected row writes nothing. Records whose type needs approval enter their workflow like any other (integration spec §4.6).
4. **Unchanged rows.** For an upsert the row is hashed after mapping. If the hash equals the one stored in the record's import link, the row is `skipped_unchanged` and no command runs, so a re-run of the same file changes nothing and the history stays clean.
5. **Rows missing from a later file.** After a re-run of a full file, records created earlier from that source and that entity but absent now are **listed** ("in the platform, not in the file"). Nothing is deactivated unless the user selects them and confirms; then each is deactivated by its own command.
6. A job can be **cancelled** before apply, and **stopped** during apply (rows already applied stay applied; the rest stay staged).

### 4.8 The report

One file per job, bilingual, in the order of the original rows:
- **Errors**: row, field, code, message in English and Arabic. The row is not loaded.
- **Warnings**: the row is loaded and marked *needs review* (a duplicate suspected, a name that is a shared label).
- **Assumptions**: the row is loaded with a default; counted **by category** (for example *country not in the file, Saudi Arabia assumed: 100*), as the Phase 04 reconciliation did by hand.

The summary page shows the counts (read, created, updated, skipped, rejected) and the categories. A **share-safe** version contains counts and record ids but no names or contact details, for sending to people who do not have the right to see the data.

### 4.9 Reconciliation and migration projects

1. A migration project (integration spec §4.7) is an ordered list of steps; each step is an import job of one entity (or its parts).
2. Each step lists its **measures** from the entity's definition. Examples: active parties by role; open receivables per currency; open payables per currency and supplier; stock quantity per item and store; agreements by status. The **source value** comes from the file's control totals or is typed by the process owner from the earlier system; the **platform value** is computed by a reporting view; the difference and an explanation are recorded.
3. A step is **done** when every measure matches or each difference has an explanation accepted by the process owner.
4. **Delta runs.** After the first complete load, the same files are re-exported and run again. Only changed rows apply (§4.7 rule 4). The last delta is run after the earlier system is frozen.
5. **Cut-over.** The project records the freeze time (Riyadh), the final delta, the counter moves (§4.11), and the sign-off of each process owner. Only then is the project closed and the earlier system set to read-only.

### 4.10 Opening balances and open documents

Money enters through the finance commands, never by a side door.
1. **Ledger balances** are loaded as one **opening entry** per company, cut-over date and currency, from the trial balance by account, with dimensions where the account requires them. The entry must balance per currency; a file that does not balance is refused whole.
2. **Subledgers** (open receivables, open payables, bank balances, fixed assets, stock) are loaded as **open documents** flagged *opening* with their original number, date, due date, tax, currency and balance. They post against an **opening balance control account** from the company's posting profile, not against income or expense.
3. **The tie-out is a measure:** for each control account, the subledger total equals the opening-entry balance, per currency. A step cannot be signed off while the difference is not zero or not explained.
4. Opening documents are never re-edited. A correction is a **reversal and a new load**. The parallel run (finance) compares the platform's figures with the earlier system's for the same dates.
5. Bank details of suppliers and employees load as *proposed* and are approved by a second person (payables specification).

### 4.11 Numbers and counters

A loaded document keeps its original number in its legacy-number field and in `external_id`. Documents loaded as *opening* use the original number as their number only where the series allows imported numbers; otherwise they take the next number and keep the original as a reference. After a step that loads numbered documents, the counters of their series move forward past the highest imported number (numbering specification §4.4). This is part of the step's sign-off.

### 4.12 Undo

**Undo import** is a command on a completed job. For each record the job created: if nothing depends on it, a master is **deactivated** and an unposted document is cancelled; a posted document is **reversed** through its own reversal command. Records that other records point to are listed with who depends on them and are left. An update made by the job is not rolled back (history shows the earlier values and a person can correct); undo is only for creations. Undo needs the same permission as the import and is itself audited.

### 4.13 Source profiles

A profile is a named, versioned bundle for one earlier system: the file layouts it exports, the column mappings to each entity, the value maps (its status codes to ours), and the measures to compare. Profiles ship for the systems Algonova meets (the Tracker's registers; the accounting system in use today for the parallel run) and companies add their own. A project starts from a profile, and the profile's version is recorded on the project.

## 5. Data model (`integration` schema)

Objects already in the integration specification are **extended** (marked *ext*); the rest are **new**.

| Object | Key fields | Notes |
| --- | --- | --- |
| **import_definition** | entity, natural_key, fields (json), load_order, modes, measures (json), enters (draft, workflow), version_hash | Declared in code with the entity; global |
| **import_job** *(ext)* | adds: profile, mode, template_version, part_of, parts_total, row_limit_hit, assumptions (json counts by category), warnings, skipped_unchanged, undone_at/by | Statuses extend: uploaded, mapped, validated, dry_run_done, importing, completed, partly_applied, failed, cancelled, undone |
| **import_row** | job, row_no, raw (json), normalised (json), status, row_hash, record_id, command_log | Purged after the retention period (rule 8); counts stay |
| **import_error** *(ext)* | adds: severity (error, warning, assumption), category | Report data, not audited |
| **import_link** | company, entity, source, external_id, record_id, last_job, last_row_no, row_hash | Unique `(company, entity, source, external_id)` |
| **mapping** *(ext)* | adds: profile, version, mode, clear_when_empty columns | Immutable per version |
| **source_profile** | company (null if delivered), key, name_en/ar, version, layouts (json), mappings, value_maps, measures | Delivered or company-made |
| **migration_project** *(ext)* | adds: profile, freeze_at, cutover_at, closed_at | |
| **migration_step** *(ext)* | adds: measures (json: key, source_value, platform_value, currency, difference, explanation, accepted_by) | |

Standard columns are implied. Every table above is row-level secured on `company_id`.

## 6. Rules

1. **Commands only.** Every row is applied by calling its entity command. The importer holds no business rules of its own and no write path of its own.
2. **Re-runnable.** Running the same file again creates nothing new; unchanged rows are skipped; changed rows update through the command, with history.
3. **Nothing partial.** A rejected row writes nothing (savepoint per row); a file that cannot be read at all fails before staging.
4. **Exact.** Decimals and currencies per integration rule 6; dates per §4.3.
5. **No silent creation.** A missing reference is an error. A default is an *assumption* and is counted.
6. **Rights.** The importer needs `import` on the entity and may not load what it could not create by hand; a field the importer may not write is rejected, not skipped.
7. **Safe files.** Only `.xlsx` and `.csv`; macros and external links are refused; a cell that begins with `=`, `+`, `-` or `@` is prefixed with an apostrophe in every report or export file this service produces.
8. **Retention.** The raw file and staged values are purged **90 days** after the job completes (dated configuration), because they hold personal data; counts, lineage, the report totals and migration projects stay (integration rule 9). The error report keeps the row number, field, code and message, and the original value only for the same 90 days.
9. **Limits.** Row limit per job (default 20,000), and a limit of one running apply per company and entity.
10. **Dated configuration.** The Arabic normalisation table, accepted date formats and the row limit are configuration with a source and a start date, never constants.
11. **Both languages.** Template, instructions, messages and report in Arabic and English; the Upload page tested in both directions.

## 7. Events and commands

**Commands** (names are the registry's; each is validated, permission-checked, idempotent and audited):
`integration.import.create_job`, `.set_mapping`, `.validate`, `.dry_run`, `.apply`, `.cancel`, `.undo`; `integration.profile.publish`; `integration.migration.create_project`, `.add_step`, `.record_measure`, `.accept_difference`, `.sign_off_step`, `.set_freeze`, `.close`.

**Publishes:** `integration.import.completed`, `.failed`, `.undone`; `integration.migration.step_signed_off`, `.closed`.
**Listens to:** `metadata.field.*` and `metadata.entity.*` (templates and definitions refresh).

## 8. Screens and authority

**Screens**
- **Upload** page on each importable entity (page type already in the screen engine): template download, upload, mapping, validate, dry run, report, apply, undo.
- **Import jobs** list and object page, with the counts and categories.
- **Migration project** page: steps in order, measures with source and platform values, differences, sign-off, freeze and cut-over.
- **Source profiles** (list and page, with versions).

| Role | May |
| --- | --- |
| User with `import` on an entity | Download its template; stage, validate, dry run and apply their own jobs; undo them |
| Process owner | Mappings and profiles for their area; measures, accepting differences, sign-off of their steps |
| Integration administrator | Profiles, projects, the whole job list |
| Company administrator | Close a project. A load into a closed period needs the finance reopening approval first |
| Auditor | Read jobs, reports and projects |

## 9. Migration

This service is the way migrations happen, so its own section is about the first uses:
- **Phase 04's Tracker import** stays as built. Its source and external ids stay valid; if the same registers are loaded again through this service, the import links are created from the existing records without changing them.
- **The finance parallel run** (phase 05) is the first real use: the chart of accounts, the opening entry, open receivables and payables, banks, suppliers' banks (second approval), fixed assets, and budgets, with the measures of each finance specification's section 9.
- **People and supply chain** (later phases) add their definitions with their modules; each module's section 9 lists its templates and measures and must be satisfied by a definition here.

## 10. Acceptance checks

1. A template for an entity has bilingual headers, the company's custom fields, a lists sheet with codes and both names, a control-totals sheet, and a version; a file from an older version is accepted when its columns still exist.
2. A file of good and bad rows: validate and dry run write nothing outside staging and the report; apply creates only the good rows, each with a "created by import" history entry naming the job; the report lists each bad row in both languages.
3. Running the same file again: nothing is created, unchanged rows are `skipped_unchanged`, and no history entry is added; changing one cell updates that record only.
4. An empty cell on an update leaves the value; a *clear when empty* column clears it; a required field cannot be cleared.
5. A reference with two matches is an ambiguity error that lists the codes; a missing reference creates nothing.
6. An Arabic file with Arabic-Indic digits and a Hijri-declared date column loads with the right numbers and Gregorian dates; a value with too many decimals for its currency is rejected, not rounded.
7. An update row that targets a posted document or a closed period is rejected with the entity's rule, and nothing changes.
8. A file with a formula or macro is refused or read as values; a report cell that starts with `=` opens as text.
9. An opening entry that does not balance per currency is refused whole; after loading open receivables the control-account tie-out shows zero difference; a deliberate difference blocks sign-off until it is explained and accepted.
10. After a numbered load the counters of the series move past the highest imported number; the next new document takes the next number.
11. A completed job can be undone: an unused master is deactivated, a posted document is reversed, a record another record depends on is listed and left.
12. Raw files and staged values are gone after the retention period while counts and lineage remain (test with a short configured period).
13. Applying as a user without `import` is refused; a user without the right to read a field does not see it in the report.
14. RLS: company B cannot read company A's definitions-in-use, jobs, staged rows, errors, links, mappings, profiles, projects or steps.

## 11. Decisions taken (owner, accepted in full, ADR-0014)

1. **Accepted.** **Staging rows in the database.** *Recommended:* keep every uploaded row in a staging table (raw and normalised) until 90 days after completion, so a job can resume and the report can quote the original. The alternative is to read the file again at each stage, which is simpler but cannot resume after a failure and cannot show what the file said once it is purged.
2. **Accepted.** **Skip unchanged rows by a row hash, and report what is missing, never deactivate silently.** *Recommended:* as in §4.7. The alternative is to update every row on every run, which keeps the history noisy, or to deactivate records missing from a full file automatically, which can hide a bad export.
3. **Accepted.** **Opening balances as one entry per company, currency and date, with subledgers as open documents against a control account.** *Recommended:* the tie-out measure must be zero or explained before sign-off. The alternative is to load subledger documents with their own postings against income and expense accounts, which makes the first period's figures wrong.
4. **Accepted.** **Purge raw files and staged values after 90 days.** *Recommended:* personal data in migration files should not outlive the migration; counts, lineage and reports stay. The alternative is to keep them for two years with the jobs, which is easier to audit and keeps names and phone numbers longer than needed.
5. **Accepted.** **First build slice.** *Recommended:* build in this order. (a) the import definition, staging, template generation, validate, dry run, apply and the bilingual report, for the two entities Phase 04 already has (parties and products), with the unchanged-row skip and import links; (b) migration projects with measures and sign-off, used for the finance parallel run with opening entries and open documents; (c) undo and source profiles. **Deferred:** parts for very large files, delta-run scheduling, share-safe reports, Hijri-declared columns and encoding detection beyond UTF-8 and the Arabic Windows encoding. The alternative is to build projects first, which cannot be tested before there is an import to reconcile.
