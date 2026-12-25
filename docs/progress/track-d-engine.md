# Track D — engine gaps built (data import, API gateway, …)

One section per item, each its own pull request against `main`. Owner: Moneer Shishani. Unattended night run of 25–26 Dec 2026.

## Item 1 — Data import and migration, first slice (catalogue #12)

**Plan (15 lines).** Source: `docs/design/core/data-import.md`, ADR-0014.

1. One migration (`20261229100001_data_import.sql`): schema `integration`, dated configuration with a source (retention 90 days, row limit 20,000), the staging tables (job, file, row, error, link), the opening-entry record and the purge function. Forward-only, RLS on every table, standard columns.
2. Package `modules/migration` (`@algonova/migration`): CSV reader and writer, import definitions for parties and products, the engine (create job, validate, dry run, apply, cancel, report, purge) and the opening-balance loader.
3. Kernel: a `dryRun` option on `executeCommand` (everything runs, then the transaction rolls back, nothing is written).
4. Permissions: `integration.import_job.*`, `masterdata.party.import`, `masterdata.product.import`, `integration.opening.load`; the migration also gives existing companies' roles the new permissions.
5. Tests: unit tests for the reader and definitions; database tests for the §10 checks that belong to this slice.

**What was built**

- **Staging with 90-day retention.** The uploaded file and every row are stored (raw and normalised) so a job can stop and resume. When a job completes it gets a purge date (completion date + the dated configuration value). `integration.purge_expired(date)` (service role only; the worker runs it daily) empties the raw file, the staged values and the original values in the error rows. Counts, links and report totals stay.
- **Skip unchanged by hash.** Each clean row is hashed; the import link remembers the hash. The same file again creates nothing and writes no history; one changed cell updates that record only. Rows missing from a later file are not touched.
- **Parties and products first.** Load order is a number on each definition (parties 10, products 20). Product rows resolve their category by code; a missing code is an error and nothing is created on the side.
- **Modes.** Create only refuses an existing key, update only refuses a missing one, create or update does either.
- **Validate, dry run, apply.** Validation writes only staging and the report. The dry run calls each row's own command with the new `dryRun` flag and rolls it back. Apply calls the commands as the person who started the job, channel `import`, one idempotency key per job and row.
- **Bilingual report.** Errors, warnings and assumptions with English and Arabic messages, in row order; a cell starting with `=`, `+`, `-` or `@` is written as text. Assumptions are counted by category (for example "language not in the file, Arabic assumed").
- **Opening balances.** `integration.opening.load`: one balanced entry per company, cut-over date and currency, through the finance posting service. The whole file is checked before anything is posted; a currency that does not balance refuses everything. A foreign currency needs the amount and the rate on each line (none is guessed). A repeat for the same date and currency is refused.

**Decisions needing Moneer** (each already implemented as recommended)

1. **⚠ Opening balances touch money.** Loading them needs _two_ rights: `integration.opening.load` (company administrator only) and `ledger.entry.post_manual`. Control accounts (receivables, payables) are refused by the posting service; they come with open documents (not built). Recommendation applied: nothing posts to a control account from this loader.
2. **⚠ Who may import.** Import needs the right on the entity (`masterdata.party.import`, `masterdata.product.import`), and also the right to create it by hand. Delivered to the company administrator and the master data steward only. Staged rows are visible to anyone with `integration.import_job.view` (not only the uploader).
3. **CSV only for now.** `.xlsx` is refused with the reason ("save the sheet as CSV"). Reading Excel needs a new outside library; adding one is a supply-chain decision for you. The template is a CSV: English keys, Arabic labels, one example row marked `(example)`.
4. **The key is the external id column.** The natural keys of the specification (VAT number, code) are not used to match in this slice; the party command's own duplicate check still blocks a party that matches by VAT, register number or name, and the import does not confirm a "similar party" warning on anyone's behalf (the row is rejected with the reason).
5. **Package location.** The engine lives in `modules/migration`, not `core/integration`: it calls the party, product and finance commands, and a core package must not depend on modules.
6. **The raw file is held in a database table** until the storage adapter exists; the purge empties it.
7. **A changed row updates through the entity's command.** Today the party command updates only the names of an existing external id and the product command changes nothing; widening that is each module's decision. The import reports such a row as "updated" when the command accepted it.
8. **The dry run is row by row**: each row's command is rolled back on its own, so a row cannot see an earlier row of the same file. Parties and products have no references inside one file, so nothing is lost yet; the single-transaction dry run belongs with the first entity that does.

**Not built (deferred as in ADR-0014 or the next slices):** `.xlsx`, saved mappings and `set_mapping`, parts for very large files, the Upload screen and jobs list, migration projects with measures and sign-off, subledger open documents and the tie-out, counter moves, undo, source profiles, share-safe reports, Hijri-declared columns, the Arabic Windows encoding fallback, the daily scheduling of the purge in the worker (the function exists and is tested).

**Handover**

- The shared local database got this migration applied directly (no reset). One human-run `pnpm db:reset`, then `pnpm db:finance` and `pnpm db:create-staff`, is needed once every track finishes. Until then `core.permission` also holds other tracks' permissions, so the catalogue guard test shows a difference that is not from this item.
- Check query for the owner after applying `20261229100001_data_import.sql`:
  `select to_regclass('integration.import_job') is not null and to_regclass('integration.opening_entry') is not null and exists (select 1 from integration.config_value where key = 'import.retention_days' and value_int = 90) as applied;`
