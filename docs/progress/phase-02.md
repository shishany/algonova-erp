# Phase 02 — Kernel, identity and shell

## Plan

1. Local Supabase (CLI pinned as a dev dependency) with TOTP two-factor and the sign-in hooks; scripts `db:*`.
2. Migration 1 (`core`): currencies, companies, branches, standard-columns helper, dated configuration, business date.
3. Migration 2 (`core` identity): users, memberships, roles, templates, permission catalogue, scopes, security functions, lockout.
4. Migration 3 (`audit`): command log, change, access log (monthly partitions, append-only), audit trigger, sign-in hooks.
5. Seed: three Algonova companies (SAR, JOD, OMR), main branches, company roles from templates.
6. `@algonova/kernel`: command bus (Zod, permission, idempotency, audit, version check) on `pg` as the signed-in user.
7. `@algonova/identity`: permission catalogue in code, branch and membership commands.
8. `@algonova/testing`: database helpers, TOTP, guard tests, cross-company tests (database and API).
9. `apps/web`: sign-in, two-factor, signed-in shell, company switcher, home and branches pages (en/ar).
10. Admin script to create staff users; `.env.example`; CI job for the database tests.
11. Run typecheck, lint, test, test:db, build; screenshots; report; PR.

## Report

**Status:** built and checked on the local stack. The gate was walked through in a browser: sign-in, two-factor enrolment, the branded shell in English and Arabic (right-to-left), the company switcher across Algonova Jordan, Oman and Saudi Arabia (each company shows only its own branches), and a branch added through a command.

### What was built

- **Local Supabase (ADR-0001):** CLI pinned as a dev dependency; `pnpm db:start | db:stop | db:reset | db:status | db:env`. Sign-up is off, passwords need 12 characters, TOTP two-factor is on, and two sign-in hooks write the access log and count failures.
- **Migrations** (`supabase/migrations/`): `core_foundation` (schemas, currencies, company, standard columns, `core.add_standard_columns`), `audit_trail` (command log, change, access log, idempotency; monthly partitions; append-only), `core_identity` (users, memberships, roles, role templates, permission catalogue, scopes, branches, dated configuration, security functions, command plumbing, hooks). `supabase/seed.sql` seeds the three companies (SAR, JOD, OMR), a main branch each and their roles.
- **`@algonova/kernel`** (`core/kernel`): `defineCommand` and `executeCommand`. One transaction as the signed-in user (role `authenticated`, token claims set, so row-level security applies); Zod validation; permission check; idempotency key stored with the result; command log; version check for concurrent edits; a rejected command is logged with its reason after the rollback.
- **`@algonova/identity`** (`core/identity`): the permission catalogue in code, company and profile queries, and the branch commands (create, edit, deactivate or reactivate).
- **`@algonova/testing`** (`packages/testing`): database helpers, a TOTP generator for real two-factor sign-in, and `pnpm test:db` (26 tests).
- **`apps/web`:** sign-in, two-factor (enrol and challenge), the signed-in shell from `packages/ui` with the company switcher, home page, branches page (list, add, deactivate), all in Arabic and English. The Fastify API does not exist yet; the kernel runs inside the web server.
- **Staff accounts:** `pnpm db:create-staff -- --email … --password … --name-en … --name-ar …` creates a user with the company administrator role in the three companies (local stack only; uses the secret key, server-side).
- **CI:** a second job starts the local stack and runs `pnpm test:db`.

### Acceptance

| Check | Result |
| --- | --- |
| Security §10 check 1 (company A cannot read or write company B, through the database and through the API with real tokens) | `rls.db.test.ts` |
| Check 2 (two memberships: each company only while current; writes go to the current company) | `rls.db.test.ts`, database and API |
| Check 3 (Company, Branches, Own scopes) | `rls.db.test.ts` |
| Check 4 (staff session without two-factor refused) | `rls.db.test.ts`, database and a real password-only token |
| Check 10 (five failed sign-ins lock and are logged) | `commands.db.test.ts` |
| Audit §10 checks 1–5 | `commands.db.test.ts` |
| Guard tests 1–6 (rule 7 waits for posting tables) | `guard.db.test.ts` |
| `pnpm typecheck`, `lint`, `test` (88), `build`, `format:check` | pass |
| `pnpm test:db` after `pnpm db:reset` (run twice) | 26 of 26 pass |

### Decisions and notes

1. **Migrations folder (accepted):** the Supabase CLI reads one folder, so migrations live in `supabase/migrations/` with the module key in the file name (`YYYYMMDDHHMMSS_<module>_<change>.sql`), not in one folder per module under `db/`. `data-model-conventions.md` §12 still says the second; it should be corrected when the design book is next edited (not done here to keep this branch clear of the documentation sessions).
2. **Permission catalogue:** phase 02 holds the list in the migration and in code (`@algonova/identity`); a test fails if they differ. A sync command arrives with the screen engine in phase 03.
3. **Unlock by an administrator** (security §4.1 step 5) is not built: the account unlocks itself after the lockout period (15 minutes, dated configuration `sign_in.lockout_minutes`). The screen and command come with the security screens in phase 03.
4. **`apps/web/.env.local`** is written by `pnpm db:env` and is git-ignored. The `/styleguide` page stays open without sign-in as a design preview.
5. Row-level scopes Own and Branches use the table's `created_by` and a per-table branch column; the branch table uses its own id.

### What the owner must do

1. `pnpm db:start`, then `pnpm db:reset`, then `pnpm db:env`.
2. Create the account: `pnpm db:create-staff -- --email you@algo-nova.com --password "<12+ characters with upper, lower and a digit>" --name-en "Your Name" --name-ar "اسمك"`.
3. `pnpm dev`, open http://localhost:3000, sign in, scan the code with an authenticator app, enter the 6-digit code.

### What to test

Sign in in both languages, switch companies from the top bar, add and deactivate a branch, and sign out. After five wrong passwords the account refuses sign-in for 15 minutes.

---

# Part 2 — report and print service, first slice (branch `phase-02-print-service`)

Source: `docs/design/core/report-designer.md` §11 decision 5a, recorded in ADR-0014. Built on `main` after PR #41 (the specification) and PR #46; no stacking needed.

## Plan

1. Core package `@algonova/reporting`: template model (Zod), data-contract types, compiler to HTML with a print stylesheet, amount in words, exact formatting, render service (headless Chrome or Edge, bundled fonts, no network), publish-time checks.
2. Migration `20261230100000_reporting_print.sql`: `reporting.stored_file`, `document_snapshot`, `print_log` (RLS, immutable), dated configuration (digits, Hijri, currency words for SAR, JOD, OMR), permissions and role templates.
3. The `reporting.document.print` command: reads the document as the reader, decides original, copy or draft, renders, stores, logs, emits `reporting.document.printed`.
4. Finance: data contracts, loaders and four delivered templates (customer invoice, credit note, receipt, statement of account).
5. Print button and route on the invoice page. 6. Golden pages, database tests, gates, report, PR.

## Report

**Status:** built and checked. An issued invoice (and credit note) can be printed from its page in Arabic, English or both; the first print is the original, with its snapshot and PDF stored. Samples: `docs/progress/phase-02/sample-invoice-copy-both.pdf` (a copy 1, bilingual, with Hijri dates) and the golden page images in `modules/finance/src/print/__golden__/`.

### What was built

- **Render service** (`core/reporting`): a template model with the minimal block set (text, field, table, image, group, condition, page break) and token names for every colour and size (colours resolve from `packages/ui` tokens; a template that carries a raw colour, a script or an outside address fails the check). It compiles to one HTML page with a print stylesheet; Chrome or Edge turns it into PDF. The page has a content-security policy of nothing but embedded data, every network request is refused, a render has a 30-second limit, and two pages render at a time on one reused browser. Footer on every page: document footer text, the marking and "page x / y" (CSS margin boxes, so the bundled font and the digit setting apply).
- **Fonts and Arabic rules:** IBM Plex Sans (Latin) and IBM Plex Sans Arabic, already bundled in `packages/ui/fonts`, are embedded into each page as data (no other font can load). The bundle hash is recorded with every render (`print_log.font_bundle`). Shaping and joining are the browser's. Direction is per page (English left to right, Arabic right to left, bilingual follows the company's default language) and per label; numbers, dates and Latin names are isolated so they keep their reading order inside Arabic text; alignment uses physical sides decided by the page direction. Digits follow the company's dated setting (`reporting.digit_setting`, Western by default, Arabic-Indic available); the Hijri date (Umm al-Qura) is shown beside the Gregorian one when `reporting.show_hijri` is true, for display only. Times are Riyadh.
- **Amount in words** (`words.ts`): exact (decimal strings and BigInt), English and Arabic, with the Arabic one, two, three-to-ten and eleven-and-above forms, feminine subunits, and the construct forms (مائتا, ألفا). Names and decimals come from dated configuration (`reporting.currency_words.SAR|JOD|OMR`, 2 and 3 decimals); a currency without configuration refuses, and the invoice then prints without the words block.
- **Migration and tables:** `stored_file` (the PDF, in the database), `document_snapshot` (the contract data as printed, its hash, the template key and version, the font bundle; one per document), `print_log` (append-only; copy 0 is the original; a draft has no copy number; a unique index stops two originals). RLS on `company_id` with the standard policies, update and delete refused by trigger and by grants, and 15 new permissions: `reporting.stored_file|snapshot|print_log.*` and `ar.invoice.print`, `ar.receipt.print`, `ar.statement.print`; role templates: administrator all, accountant and finance manager view, create and print, auditor view.
- **The print command** (`reporting.document.print`): validated, permission-checked by document type, idempotent, audited. It takes a lock per document, so two people printing at once get one original and one copy. A posted legal document's first print stores the snapshot and the original; every later print renders from the snapshot and the template version recorded then, marked "Copy n" with date and person, so a later change to a party does not change a reprint. A draft prints with a draft watermark, no number and no snapshot; a cancelled document prints with a "cancelled" watermark. Marking is added by the engine and no template can remove it. A field the reader may not see prints as a dash (the loaders read as the reader through row-level security).
- **Finance documents** (`modules/finance/src/print`): the contracts (versioned, bilingual labels, required-by-law flags), the loaders (invoice and credit note share one; receipt with its allocations; statement of account per customer, currency and period with opening, running and closing balances computed in the database) and four delivered templates. All four pass the publish checks (every required field placed, no unknown field, both languages everywhere).
- **Invoice page:** a **Print** button next to the page's own buttons opens `/invoices/{id}/print` in a new tab. The route runs the command (a new print every time, so pressing Print twice makes copy 1) and returns the stored PDF. Credit notes print from the same page. English and Arabic label added.

### Acceptance (report-designer.md §10)

| Check | Result |
| --- | --- |
| 1 One document in Arabic, English and bilingual, right to left where it should be, amounts with currency and decimals, digit setting | golden pages (12 HTML, 12 images), `templates.test.ts`, `format.test.ts` |
| 2 Amount in words, SAR 2 decimals, JOD and OMR 3, dual and plural, no configuration refuses | `words.test.ts` |
| 3 A template missing a required field, using an unknown one, or with a missing Arabic block cannot pass | `templates.test.ts` (the checks exist as functions; the publish workflow is slice b) |
| 4 First print stores snapshot and PDF as copy 0, the second is copy 1 from the snapshot, a changed party does not change it | `print.db.test.ts` |
| 5 A reader without the right sees a dash | `print.db.test.ts` (row-level security; per-field rights beyond it are not wired) |
| 11 A script, outside address or raw colour is refused; the PDF has no active content | `templates.test.ts`, `render.print.test.ts` (PDF has no JavaScript, links, forms or attachments; only Plex fonts embedded; a hostile value cannot reach the network) |
| 12 A template change that alters a page fails until the golden pages are updated | the compiled HTML of each template and language is a golden file in `pnpm test`; page images in `pnpm test:print` |
| 13 Company B cannot read A's snapshots, stored files or print log | `print.db.test.ts` for each of the three tables |
| 6, 7, 8, 9, 10 (batches, letters, report layer, Excel and CSV) | not in this slice |

Gates run in the worktree: `typecheck` (17 tasks), `lint`, `test` (172 pass, 2 skipped), `build` pass; `pnpm test:print` (15) passes on this machine with Edge. `format:check` flags about 300 files that this machine's CRLF checkout changes and that I did not touch; every file of this part passes Prettier. `print.db.test.ts` (16 tests) passes on a private copy of the local database (see decision 7); the whole `pnpm test:db` suite was **not** run (the shared local database already carries another session's migrations, so it was not reset).

### Not built (later slices, as ADR-0014 orders them)

- Designer UI, template versions with effective dates, change sets and the visual difference, brand profiles (slice b). Delivered templates are code with a key and a version; the tables `print_template`, `print_template_version`, `brand_profile` do not exist yet. The logo is Algonova's for every company.
- Letters, issued-letter numbering, render batches, jobs (slice c); the report layer, Excel and CSV (slice d).
- Payment voucher (needs a payables document print; the same pattern applies). Receipt and statement have the command and template but no screen button yet (no receipt page exists; the statement needs a customer page action).
- A repeated page **header** (Chromium cannot repeat an arbitrary block; the table header and the footer do repeat). QR block for e-invoicing (ADR-0002), barcodes and labels, per-field rights, the 30-day purge of copies and drafts, retention settings, notification and portal delivery, the `document.posted` offer, monospaced font (no code field yet).

### Decisions I took (tell me if you disagree)

1. **Templates stay in code in this slice**, one delivered version each, so the command can find the version recorded at the first print. Slice b adds the tables and moves them.
2. **PDFs are stored in the database** (`bytea`), because the local stack runs without the storage service (`db:start` leaves it out); the reference (`pdf_file_id`) can point to Algonova's own store later. Every print stores its PDF; copies and drafts are to be purged after 30 days by a later job.
3. **Rendering runs inside the web server** for now (`apps/worker` does not exist yet). The spec's 3-second in-request rule holds (about 0.7 s here); batches and slow renders move to the worker with slice c.
4. **Golden pages in two layers:** the compiled HTML of every template and language runs in `pnpm test` (it runs everywhere, and any change to a page changes it); page images need Chrome or Edge and differ a little between machines, so they run in `pnpm test:print` with a 0.4% tolerance and are not in CI. Update with `UPDATE_GOLDEN=1 pnpm test:print` and `pnpm vitest run -u`.
5. **Arabic unit names** for SAR, JOD and OMR (and their plural forms) are my wording; a language reviewer should confirm them. They are configuration rows, so a correction needs no code.
6. **A cancelled document** is read from `ar.invoice.status`; a draft is `draft` or `submitted`. Both are marked on the page; the original and copy marking stays.
7. **Tests ran on a private copy of the local database** because other sessions share the stack. For that, `packages/testing` gained `TEST_DB_ONLY_AUTH=1` (creates the test user straight in the database instead of through the auth API); it is off unless set.
8. **Seller address** is the address of the company's oldest branch detail; a company with none prints a dash. The seller VAT and CR come from the company record.

### Run this first (nothing is applied to a hosted database)

Local: `pnpm db:reset`, `pnpm db:create-staff …`, `pnpm db:finance`. Migration to hand over: `supabase/migrations/20261230100000_reporting_print.sql`. Read-only check, returns true when it is applied:

```sql
select (select count(*) = 3 from pg_class c join pg_namespace n on n.oid = c.relnamespace
         where n.nspname = 'reporting' and c.relname in ('stored_file', 'document_snapshot', 'print_log') and c.relrowsecurity)
   and (select count(*) = 15 from core.permission where module = 'reporting' or key in ('ar.invoice.print', 'ar.receipt.print', 'ar.statement.print'))
   and (select count(*) = 5 from core.config_default where key like 'reporting.%') as applied;
```

### Licences and sources

- **IBM Plex Sans** and **IBM Plex Sans Arabic**, 400/600/700, from the IBM Plex project (Google Fonts distribution), SIL Open Font License 1.1; the licence texts are in `packages/ui/fonts/OFL-IBMPlexSans.txt` and `OFL-IBMPlexSansArabic.txt`. No font was added in this part.
- New packages: `puppeteer-core` (Apache-2.0; it drives a browser already installed, nothing is downloaded), and for tests only `pixelmatch` (ISC) and `pngjs` (MIT). Set `PRINT_BROWSER_PATH` to choose the browser (see `.env.example`); on a server it needs Chrome or Chromium 131 or later (page-number margin boxes).

### What you must do and test

1. `pnpm db:reset`, create your staff account, `pnpm db:finance`, `pnpm dev`; open an issued invoice and press **Print**. Check the Arabic and English text, the VAT numbers, the totals, and the amount in words. Open the sample PDF in `docs/progress/phase-02/` first if you want to see the look without the database.
2. Press Print again: the PDF now says Copy 1. Change the customer's name, print again: the copy still shows the old name.
3. Tell me whether the Arabic wording of the amount in words is right (SAR, JOD, OMR).
4. `pnpm test:print` (needs Chrome or Edge) and then `pnpm test:db` after a reset, to run the whole database suite on a clean stack.

---

# Part 3 — report designer, slice b (branch `track-c-reporting`, stacked on PR #49)

Sources: `docs/design/core/report-designer.md` §11 decision 5b, ADR-0014. Merge PR #49 (print service, first slice) first.

## Report

Built: company templates, versions, checks, brand profiles and the visual difference.

- **Company templates.** A delivered template (in code) is copied into a company template with the key `custom.<code>`. Delivered templates stay in code and cannot be edited. Migration `20261231100000_reporting_designer.sql` adds `brand_asset` (immutable images), `brand_profile`, `print_template` and `print_template_version`, with RLS on `company_id`.
- **Versions.** draft → submitted → published. A published version cannot change (trigger). It has an effective-from date in Riyadh time that cannot be in the past. A new print uses the company template in force today (latest effective date, then latest publish, then highest number). A reprint of a snapshot uses the key and version stored with it, so old copies never change.
- **Second approver.** Publishing needs someone other than the author. When nobody else may publish (SQL function `reporting.other_publishers`), it is waived. Config `reporting.template.second_approver` (default true) switches the rule.
- **Brand profiles.** Token names only (no hex), legal and bank lines, footer, and stamp, signature and logo images (PNG or JPEG, up to 500 KB, checked by magic bytes). The profile footer replaces the template footer.
- **Checks.** Each issue names the failing block path and field; a test render runs in English, Arabic and both before a version can be submitted.
- **Visual difference.** The "What changed" tab shows the old and new page images and a pixelmatch difference.
- **Screens.** Reporting group in the sidebar: print templates (library, copy dialog) and designer (block tree, form per block, preview, versions, what changed), and brand profiles. Bilingual, logical CSS. Screenshots: `docs/progress/phase-02/p02b-*.jpg` (designer English and Arabic, difference, brand profile English).
- **Tests.** 9 new database tests (`modules/finance/src/print/designer.db.test.ts`), unit tests for blocks and checks. typecheck, lint, unit tests and build pass; designer + print database tests pass on a private database copy (25/25).

## Decisions needing Moneer (recommendation already applied)

1. Second approver is the default, waived when only one person may publish. (Security/access: please confirm.)
2. Brand footer replaces the template footer.
3. When several templates are in force, the most recently published wins.
4. No output rules (by document state or customer) yet.
5. Images PNG/JPEG up to 500 KB.
6. The effective date cannot be in the past.
7. Delivered templates stay in code; only copies are editable.
8. Still open from PR #49: an Arabic reviewer must confirm the currency wording on printed documents.

## Not built

Publishing by a second user through the screen was proved in database tests only, not clicked through. The Arabic brand profile screenshot is missing (the language toggle reset on reload). Letters, batches, wider report layer, payment voucher, repeating header and QR are later slices.

## Handover

Run `pnpm db:reset`, then `pnpm db:finance`, then `pnpm db:create-staff` once after every track finishes (I did not reset the shared database; tests ran on a private copy). On the full database suite, failures I saw on that partial copy (assets, budgets, rls, tax) came from other tracks' migrations being absent there, not from this slice; `guard.db` permission-catalogue count (617 in code vs 574) needs the clean reset to confirm.

Migration to hand over: `supabase/migrations/20261231100000_reporting_designer.sql`. Read-only check, true when applied:

```sql
select (select count(*) = 4 from pg_class c join pg_namespace n on n.oid = c.relnamespace
         where n.nspname = 'reporting' and c.relname in ('brand_asset','brand_profile','print_template','print_template_version') and c.relrowsecurity)
   and (select count(*) = 6 from core.permission where key like 'reporting.template.%')
   and exists (select 1 from core.config_default where key = 'reporting.template.second_approver') as applied;
```

---

# Part 4 — payment voucher (branch `track-c-payment-voucher`, on top of part 3)

## Report

- **Delivered template `finance.payment_voucher`** (a legal document): the supplier payment with the bills it paid, amount in words, method and reference, in Arabic, English or both. Golden pages for the three language variants (`__golden__/payment-voucher.*`); the page for both languages is also at `docs/progress/phase-02/p02b-payment-voucher-both.png`.
- **Permission `ap.payment.print`** (migration `20261231110000_reporting_payment_voucher.sql`; granted to company administrator, accountant, finance manager).
- **Print route** `/reporting/print/payment_voucher/<payment id>` (the payment screens belong to the Finance track, so no button was added there; the Finance track can link to this route).
- **Tests.** One database test (original, then Copy 1, amounts), template checks and golden pages. 187 unit tests, typecheck, lint pass; print database tests (17) and page-image tests (18) pass on the private database copy.
- **Print buttons for credit note, receipt, statement.** The credit note already prints from the invoice page. There is no receipt or statement page in the web app yet, so there is nothing to put a button on; the print command works for both and the route pattern above can carry them when their screens exist.

## Decisions needing Moneer (recommendation already applied)

1. The voucher shows the supplier's own invoice number when there is one, otherwise our bill number.
2. No signature lines on the voucher yet (they come with the repeating header and brand stamp slice).
3. The Arabic wording "سند صرف" (payment voucher) is mine; the Arabic reviewer from part 2 should confirm it with the currency wording.

## Not built

A Print button on the payments screen (Finance track's screen). Repeating header and QR block; letters, batches and the report layer (later slices; letters and batches wait for People).

## Handover

Migration to hand over: `supabase/migrations/20261231110000_reporting_payment_voucher.sql`. Read-only check, true when applied:

```sql
select exists (select 1 from core.permission where key = 'ap.payment.print')
   and (select count(*) = 3 from core.role_template_permission where permission_key = 'ap.payment.print') as applied;
```
