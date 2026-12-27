# Phase 06 — People

## Plan (part 1)

1. Read `docs/design/modules/employees-and-contracts.md` and ADR-0013 (the roadmap numbers People phase 07 in the specification; the build plan calls it Phase 6 — the first People code is called phase 06 here, the catalogue's own number).
2. Migration `20261230100000_hr_employees_contracts.sql`: schema `hr`, 17 company tables with the standard columns, RLS and guards; permissions and role templates.
3. `@algonova/hr`: commands for settings, grades with bands, positions, employees, assignments, contracts, documents, activation, contract changes, ending and rehire; `provisionHr`.
4. Database tests from the acceptance list (§10): 1–7, 9, 10, 11, 15, 16, 17, 19 (part).
5. Report, roadmap, build plan, gates, PR "Phase 06 part 1".

## Report — part 1: employees and contracts, database and commands

**Status:** the data layer and commands of #84 are built and tested; there are **no screens** and several sub-areas are not built (list below). `pnpm db:reset` then `pnpm test:db` passes with the 12 new tests.

### What was built
- **Database:** `hr.setting`, `grade`, `grade_band` (pay), `position`, `position_headcount`, `employee`, `employment_period`, `assignment`, `contract`, `contract_term`, `contract_change`, `pay_element_type`, `pay_line` (pay), `document_type`, `employee_document`, `document_number` (identity), `document_term`, `access_log`. Held by the database whatever the caller does: no overlapping assignments, employment periods, terms, pay lines, bands or planned headcounts (exclusion constraints); a dated row is never edited, only closed (trigger); one live contract per period; a document number is fill-once and an identity number cannot be active twice in a company; pay and bands readable only with `hr.salary.view` (or by the employee about themself); identity numbers only with `hr.employee.view_identity` or about oneself; a manager reads the employment card of their team (direct and indirect reports by today's assignments) and nothing of pay or identity; a left employee stays.
- **Permissions and roles:** `hr.*` object permissions plus `hr.employee.view_identity`, `.view_own`, `.view_team`, `.approve`, `hr.contract.approve`, `hr.salary.view`, `hr.health.view`, `hr.access_log.view`. Role templates *HR officer*, *HR manager*, *Department manager*, *Employee*; the company administrator gets none (ADR-0013 decision 1). Finance manager gets `hr.salary.view`; auditor reads without pay.
- **Commands:** `hr.setting.save`, `hr.grade.save`, `hr.position.save`, `hr.position.close`, `hr.employee.create`, `hr.assignment.change`, `hr.contract.create`, `hr.document.add`, `hr.document.renew`, `hr.employee.activate`, `hr.contract_change.create`, `.approve`, `.reject`, `hr.employee.end_employment`, `hr.employee.rehire`. `provisionHr` seeds dated settings, pay element types, document types (all marked "to confirm by the legal adviser") and the numbering series `EMP-{000000}`, `CTR-{yyyy}-{0000}`, `HCH-{yyyy}-{0000}`.
- **Functions:** `hr.read_document_number` (returns a number and logs the read), `hr.log_access`, `hr.position_occupancy`, view `hr.document_status` (valid, expiring, lapsed, no number).

### Acceptance (§10)
Covered by tests: 1 (hire, number from series, package 10,800.00, probation end 9 Apr 2027, no password), 2 (missing identity, bank account), 3 (increment keeps history; `hr.pay.changed` published), 4 (band), 5, 6, 7 (renewal term, one current term; reminders and the renewal task are **not built**), 9, 10 (manager, employee, administrator, other company), 11 (read is logged, refused to those without the right), 15 (ends once, rehire keeps the number), 16 (immutability), 17, 19.
**Not built:** 8 (renewal expense; needs company expenses), 12 (no health column exists; the health-restricted attachment is not built), 13 (small groups; no reports yet), 14 partly (preparer cannot approve, nobody approves their own record: tested for activation and changes), 18 (second-user identity change), 20 (upload).

### Not built (honest list)
Benefits, dependents, emergency contacts, qualifications, social insurance enrolment, secondment host record, bulk assignment change, reversal of a contract change, the approval scenarios of the workflow engine (the approving rights stand in, as in Finance), the reminder and renewal-task jobs, expenses for renewal costs, the user invitation, prints (contract, amendment), the directory and card views, organisation chart, uploads, KPIs and every screen.

### Decisions needing Moneer (recommendation already implemented)
1. **Back-dating limit.** Payroll does not exist, so "the open payroll period" is read as the current Riyadh month: a change cannot take effect before the first day of this month (a constant `BACKDATE_RULE`, setting `change_backdate_limit`). *Recommendation implemented:* refuse; the HR manager plus finance route is added with payroll (#89).
2. **Segregation of duties is a block, not a warning** (`SEGREGATION_MODE`): the preparer cannot approve a hire, a contract or a change, and nobody approves a change on their own record. The specification says "warn" by default; blocking is the conservative reading. *Recommendation:* keep block.
3. **Seeded legal values are placeholders marked "to confirm"** (probation maximum 180 days, notice 60 default and 90 maximum, document types and reminder days). They are dated settings with that source and are never constants in code. ⚠️ They affect contracts shown to staff: the legal adviser must confirm them before any real employee is entered.
4. **Approval scenarios are stand-ins:** one approver with `hr.employee.approve` or `hr.contract.approve`; the finance step for a pay rise and the owner threshold are not enforced yet. ⚠️ Money-related: until the workflow scenarios are built, a pay rise needs only the HR manager. *Recommendation:* build the scenarios in the next part; until then keep `hr.contract.approve` with the HR manager role only.
5. **Own pay is readable by the employee** through `hr.employee.view_own`, and a department manager is also an employee, so they read their own pay and number only.
6. **Role names:** the specification speaks of an HR officer, HR manager, department manager and employee; their template codes are `hr_officer`, `hr_manager`, `department_manager`, `employee`.

### Handover
Next in this module: contract-change reversal, the workflow scenarios, dependents/contacts/qualifications, the screens (employee list and card, documents worklist, positions) in the Finance look (ADR-0010), then the document reminder job and the renewal expense.

### Run handover (unattended orchestration run, 24 Dec 2026)

Merging was blocked by the permission check, so the run stopped after this part instead of stacking unmerged pull requests.

- **#49 (print service):** CI failed only on a cold-browser time limit (24 s in CI against 15 s); fixed on the branch (60 s limit, 120 s test timeout, commit "allow a cold browser start on CI" pushed after 4ded6d0). A fresh `pnpm db:reset`, `pnpm db:finance`, `pnpm test:db` passed locally: 21 files, 220 tests. **Not merged**: `gh pr merge 49 --merge` was denied.
- **#50 (this part):** a fresh `pnpm db:reset` and `pnpm test:db` passed locally (216 tests). **Not merged**: `gh pr merge 50 --merge` was denied.
- **#48 (credit and collections data layer)** is still **open** (CI green, mergeable), although the brief said it was merged. It is not mine to merge.
- Merged: #35–#47. Open: #48, #49, #50.
- **Not started, waiting on merges:** Phase 05 part 17 credit screens (needs #48), report-designer slice (b) (needs #49), and everything after in `docs/BUILD-PLAN.md`.
- **Order for the owner:** merge #49, then #48, then #50 (the three touch different files; the migration stamps differ: print has none, credit is `20261229100000` and `20261229100100`, People is `20261230100000`).

## Part 2 — employees and contracts: the screens (branch `track-b-people`, built on PR #50)

**Plan.** (1) Read-only loaders that run with the caller's rights (`apps/web/src/lib/people.ts`). (2) One action file that can call only the People commands (`app/(app)/hr/actions.ts`). (3) Six screens in the Finance look (ADR-0010): KPI tiles, chips that filter, one card per item, reason dialogs, pill and next-best-action buttons. (4) A People module in the navigation shell. (5) English and Arabic text for every label (`people` in both catalogues). (6) A small invented demo dataset (`pnpm db:demo-hr`). (7) Walk every screen through in both directions with screenshots `docs/progress/p06-*`. No migration, no new command.

### What was built
- **People overview** (`/people`): headcount, joiners and leavers this month, changes waiting, contracts ending in 90 days, documents expiring in 30 days (with the lapsed count), open vacancies, and package cost per currency (only for people with the pay right); cards for what waits for a decision, papers needing attention, positions with vacancies.
- **Employees** (`/employees`): chips (Active, On notice, Left, Draft, Contract ending in 90 days, Without documents) that filter, search by name or number, one card per person. **Hire** (`/employees/new`): the person (existing, or a new one created through the party command with the similar-name check), the first assignment and the contract with pay lines, then the draft card.
- **Employee card** (`/employees/[id]`): tabs Summary, Assignments, Contract and pay, Documents, History. A tab the reader may not see is absent (no pay right, no pay tab and no pay in the loader). A draft shows what it still lacks before activation. Actions, each present only with its right: activate (reasons for headcount, band and bank), add contract, change assignment, request a contract change (increment, promotion, transfer, renewal, terms change, conversion, pay structure), add a document, record a renewal, end employment, rehire. Document numbers are hidden until "Show number" (identity right), which goes through `hr.read_document_number` and so is logged; reading pay is logged through `hr.log_access`.
- **Contract changes** (`/contract-changes`): waiting, approved, rejected; old and new pay side by side (with the pay right); approve, or reject with a reason.
- **Employee documents** (`/employee-documents`): by days left; chips Lapsed, Expiring, Valid, Renewal in progress; record a renewal from the row.
- **Positions and grades** (`/positions`): planned headcount against who is in the post, vacancy chips, the grade ladder with bands only for the pay right.
- **Demo data** (`pnpm db:demo-hr`, also in `db:fresh`): 7 invented people, 2 departments, 2 grades, 4 positions, two waiting changes, a lapsed passport, an expiring permit, one person on notice, two drafts. The local dev account is given the HR manager role (local only) and a second local account prepares the records, because nobody approves what they prepared.
- **One fix in part 1:** the contract numbering series now starts in 2000, not 2026, so a person hired before 2026 can be activated (the number follows the contract's own start year). Existing local databases keep the old version until the next reset.

### Decisions needing Moneer (recommendation already implemented)
1. ⚠️ **Pay rise approval (money).** Until the approval workflow exists, a pay rise needs only one HR manager who did not prepare it (the screen says so under the request form). *Recommendation implemented:* keep; build the finance step and owner threshold with the workflow scenarios.
2. ⚠️ **Placeholder legal values stay flagged.** Probation 180 days, notice 60/90 days and the document types are the seeded values "to confirm by the legal adviser". The screens read them through the commands and never show them as final. Confirm before any real employee is entered.
3. ⚠️ **Who sees what.** The employee card hides pay, identity numbers and the pay tab by right; numbers need a click and are logged. A department manager has no party-view right, so a manager's team list would show no names yet (see handover). *Recommendation:* add a names-only view for the team (next part), not a wider right.
4. **Screen routes** are top level (`/employees`, `/contract-changes`, `/employee-documents`, `/positions`, `/people`), like the Finance screens; the module sits under its own switcher entry *People*.
5. **New person at hire** is created as an `employee`-role party with country Saudi Arabia (the company's country); changing it is an edit on the party page.

### Not built
Dependents, contacts, qualifications, benefits, organisation chart and headcount-by-department views, bulk change and upload pages, prints (contract, amendment, card summary), KPIs beyond the overview tiles (turnover, tenure), the reminder job and renewal task, reversal of a change, workflow-engine approvals, and a manager's team list with names (needs the names-only view above).

### Verification
`pnpm format:check && pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass. `pnpm test:db` on the shared database in its current (not reset) state: the 12 HR tests pass; the other failures are in parties, currencies, products, isolation, notifications, fixed assets and tax tests and show stale-state causes (duplicate keys, "similar parties exist", closed periods) from earlier runs by other tracks; none is in `hr`. One `pnpm db:reset` (then `pnpm db:finance`, `pnpm db:create-staff`) is needed once every track has finished. Every screen was checked in English and Arabic (left-to-right and right-to-left); screenshots `docs/progress/p06-*-en.png` and `-ar.png`. The activate and approve flows were run through the browser against the local database.

### Handover
Next ready People item: see `docs/BUILD-PLAN.md` (Phase 6). Open in this module: names-only team view for managers, organisation chart, prints, reminder job, reversal of a change, workflow scenarios.

### Handover (Track B, night of 25 Dec 2026)
Part 2 is done (PR for `track-b-people`). The next item, onboarding and offboarding (#86), had no specification, so two documentation PRs were opened instead of code: `docs/design/modules/onboarding-and-offboarding.md` (D9) and ADR-0015 (recommendations applied, pending the owner; the clearance gate and exit-interview privacy are flagged). **Not built:** the #86 migration, commands (`hr.checklist.save`, `hr.case.*`, `hr.clearance.*`, `hr.issued_item.*`) and screens; build it after the owner confirms ADR-0015 (§10 of the specification is the acceptance list). Also open: names-only team view for managers, organisation chart, prints, reminder job.

## Part 3 — onboarding and offboarding (#86, branch `phase-06-onboarding-offboarding`)

**Plan.** (1) One migration: dated checklist templates and their items, the case, its items, clearance signatures, a plain issued-item list and the exit interview, all with RLS and the standard columns. (2) Commands `hr.checklist.save`, `hr.case.open`, `hr.case_item.complete/.skip/.assign`, `hr.clearance.sign/.withdraw/.override`, `hr.issued_item.issue/.return`, `hr.exit_interview.record`, `hr.case.close`. (3) Activation opens the onboarding case and an employment end opens the offboarding case, in the same transaction. (4) The settlement gate as a function end of service (#90) will read. (5) Two seeded templates and two settings, marked "to confirm". (6) Database tests for every acceptance check in §10. (7) Screens in the Finance look (ADR-0010): cases worklist, case page, My items, checklists, overview tiles, a tab on the employee card. (8) English and Arabic text, demo data, screenshots in both directions.

### What was built
- **Migration** `supabase/migrations/20261231130000_hr_onboarding_offboarding.sql`. Tables: `hr.checklist_template` and `hr.checklist_template_item` (dated versions, no overlap per code); `hr.employee_case` (one per employment period and direction); `hr.case_item` (copied from the template, so a later template change never rewrites a running case); `hr.clearance_signature` (one current signature per area, withdrawal only); `hr.issued_item`; and `hr.exit_interview`. A closed case refuses every change. Functions: `hr.case_progress`, `hr.area_open_items`, `hr.settlement_gate(employee)` (block by default; *allowed* once cleared or overridden), `hr.leaving_reasons(from, to)` (groups of five or more only), and `hr.case_person` (an item owner sees the employee's number and name only).
- **Commands** in `modules/hr/src/cases.ts`, all Zod-checked, permission-checked, idempotent and audited, publishing `hr.case.opened`, `hr.case_item.done`, `hr.onboarding.completed`, `hr.offboarding.cleared`, `hr.case.closed`, `hr.clearance.overridden` and `hr.issued_item.lost`.
- **Rules carried:**
  - A required item is skipped only by HR.
  - Manager items go to the manager on the due date, or to HR when there is none.
  - An area signs only when its required items are done. Issued items also need everything returned.
  - The leaver never signs their own clearance.
  - A withdrawn signature reopens the case.
  - Closing with items still open needs the override right and a reason; the open items are kept as they stood.
- **Screens:**
  - `/cases`: chips for onboarding, offboarding, overdue and cleared; one card per case with progress and the next item.
  - `/cases/[id]`: items by area with owner and due date; clearance with sign and withdraw; the settlement gate with override; issued items with issue and return; the exit interview, shown only to whoever holds its right; close.
  - `/my-items`: what is given to me or to a queue I hold.
  - `/checklists`: every version, and "Save as a new version" from a date.
  - Elsewhere: three tiles on the People overview, and a *Joining and leaving* tab on the employee card.
  - Text: 157 new labels in each language.
- **Demo data** (`pnpm db:demo-hr`): the long-serving people's onboarding is finished and closed, each with a laptop. Khalid's onboarding stays open with three items done. Noura's offboarding is open, with her laptop still to come back.

### Owner decisions used (ADR-0015)
- **1, 4, 5, 6: confirmed.** The gate blocks by default, as the dated setting `clearance_gate = block`. Item owners are a named person, a role queue or the manager. The exit interview is optional; its notes need `hr.exit_interview.view`, which only the HR manager role holds, and reasons are reported in groups of five or more. The case opens at activation, and HR ticks the employee's own items.
- **3: applied by default, awaiting your explicit yes.** One template per direction, with optional conditions on leaving kind and department; the most specific match wins. The two seeded templates and the setting "onboarding overdue after probation" are marked *to confirm*.
- **2: changed, as you asked.** The issued-item step is the original plain stand-in: description, serial or reference, issue and return dates, and condition. It holds no value, no custody record and no link to fixed assets. The full asset module gets its own specification; this PR does not cover it.

### Acceptance (§10)
Checks 1–13 are covered by `modules/hr/src/cases.db.test.ts` (15 tests, including a termination variant and closing with open items). Another company's rows are invisible. The new rights match the code catalogue (`guard.db.test`).

### Known gaps (not built here)
- **Recruitment (#85) is not built.** A case opens from an employee created by hand, as hiring does today; there is no live link to a vacancy or an offer.
- **Personal tasks are not built.** `case_item.task_id` stays empty, nothing listens for a task being done, and My items stands in for the task list.
- **Events:** cases open inside the activate and end commands, not through an event listener, because the module has no listener runner yet. Moving them is a small change when one exists.
- **Not built either:** the clearance certificate print, KPIs (time to clear, overdue rate), reminders, and end of service (#90), which will read `hr.settlement_gate`.
- The employee's own self-service ticking waits for #94.

### Decisions needing Moneer (recommendation already implemented)
1. ⚠️ **Decision 3, templates:** one per direction with optional conditions. *Recommendation:* confirm as built.
2. **Table name:** `hr.employee_case`, because `case` is a reserved word in SQL. The commands keep the names in the specification (`hr.case.*`).
3. **New right `hr.case_item.complete`:** given to every role template except the company administrator, so a finance or IT person can tick the items given to them and nothing else. *Recommendation:* keep.
4. ⚠️ **Exit interview:** reading and recording both use the one sensitive right, held by the HR manager role only. An HR officer sees that the item exists, not the notes. *Recommendation:* keep.

### For the owner: the migration
Apply `supabase/migrations/20261231130000_hr_onboarding_offboarding.sql` to the hosted database yourself; nothing was run against it. Read-only check (true when applied):

```sql
select to_regclass('hr.employee_case') is not null
   and to_regprocedure('hr.settlement_gate(uuid)') is not null
   and exists (select 1 from core.permission where key = 'hr.clearance.override');
```

### Verification
- `pnpm format:check && pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass.
- On a fresh database (`pnpm db:fresh`): the HR database tests (27) and `guard.db.test` pass.
- The full `pnpm test:db` run after the demo and browser steps: 301 pass and 3 finance tax tests fail ("tax postings without a register line"). The same tax file passes 8 of 8 alone on a fresh database, so the failures come from state the other tests leave behind, as part 2 also noted. They are not in `hr`.
- Every new screen was checked in English and Arabic (`dir` correct, no sideways scroll, no page errors); screenshots `docs/progress/p06-{overview-cases,cases,case-off,case-on,my-items,checklists}-{en,ar}.png`.
- Through the browser against the local database: mark done, sign an area, record a damaged return, and save a new checklist version (the old version closed the day before).

### Handover
#86 is built apart from the gaps above. Next People items: attendance and timesheets (#87) or end of service (#90), which reads `hr.settlement_gate`. The asset-management specification is a separate documentation task (ADR-0015, follow-on).
