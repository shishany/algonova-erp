# Phase 04 — Tracker import and reconciliation

Counts, match rates and categories of problems only. The export is real client data and stays in `C:\dev\tracker-export\`
(outside this repository). Row-level detail (record ids and reasons, never names or contact details) is written by each run to
`C:\dev\tracker-export\reconciliation\`. Nothing from the export is copied into the repository, a pull request or a report.

**How it runs:** `pnpm db:import-tracker` (after `pnpm db:reset`, `pnpm db:engine`, `pnpm db:operations`). It reads the six registers of
the Conformity Advisory workstream and calls only the Phase 04 commands (`masterdata.party.create`, `…set_imported_status`,
`…add_relationship`, `masterdata.product.create`, `agreements.agreement.import`, `…approve`, `work.job.import`), as the local
staff user *tracker-import*. Every record carries `source = tracker` and the old key as `external_id`. It targets the local Supabase
only (ADR-0001). Companies: all records go to Algonova — Saudi Arabia, currency SAR, business line Conformity Advisory.

## Result of the first run on a clean database

| Register | Rows in | Imported | Rejected | Notes |
| --- | ---: | ---: | ---: | --- |
| Clients (Conformity) joined to the directory | 100 | 100 | 0 | every client code found after the import; 0 duplicate VAT, 0 duplicate CR |
| End-client links | 4 | 4 | 0 | the four importers are *end client of* their broker |
| Contacts | 100 | 98 | 1 | 1 contact names a client that is not in the register (kept in the detail file); 99 contacts linked, of which 1 flagged as a possible duplicate |
| Agreements | 3 | 3 | 0 | 2 approved through the normal approval command (price notice dates, client prices), 1 stays draft as in the old system; 19 priced lines |
| Requests | 9 | 9 | 0 | every one has its job |
| Jobs | 20 | 20 | 0 | 13 completed, 5 cancelled, 2 waiting; 13 invoiced (13 invoice rows); 11 jobs had no request, so each got a request of its own, marked as a wrapper |
| Directory records without a Conformity client | 3 | 0 | — | not imported: a party needs a role, and these records belong to no workstream that has data |

**Status mapping (parties.md §9 step 2):** prospect → draft (94), active → active (6), inactive → blocked "imported inactive" (0 in this export).

**Run again:** the second run created 0 and found 100 clients, 99 contacts, 3 agreements, 9 requests and 20 jobs again; the database
totals did not change. Salespeople, bank details, deals and the other workstreams' tables are empty in the export, so steps 5 and 6 of
§9 had nothing to import.

## Categories of problems (counts of records)

Clients: country not in the export, so Saudi Arabia was assumed (100); the English or the Arabic name missing (96); no Arabic name at
all, so the old system's copy of the English name is kept in the Arabic field, as it did (8); phone numbers written several ways
(31 usable after normalising, 6 clients with several numbers, only the first is the contact channel and the rest are kept in the import
record, 3 with a number that cannot be made international); no directory record (3).

Contacts: name is a shared label, not a person (90, made unique with the client code and marked *needs review*); phone or email
equal to the client's own, so not repeated (65); unusable phone (8).

Agreements: a rate of zero is a free service and carries no price line (1 agreement).

Jobs: owner is a Tracker user who has no ERP user, so the importing user is the owner and the old id is kept in the record (20); no
due date in the export, so the opened date is used (20); completed without an issue date, so the invoice or opened date is used (13);
no request (11).

## What the import deliberately does not do

- It does not invent: nothing is activated, completed or translated beyond what the export said. Imported active clients stay
  incomplete (no address, payment terms or invoice email) until finance completes them; the party list shows their completeness.
- Bank details were empty in the export; the command for them (pending confirmation) is unchanged.
- The end client of a request is not read from its subject text; the request keeps the broker as the client.
- `phase-04` acceptance for the import: the numbers above are the proof; finance reviews the *needs review* parties (90) and the
  Saudi-defaulted country before the Tracker is switched off.
