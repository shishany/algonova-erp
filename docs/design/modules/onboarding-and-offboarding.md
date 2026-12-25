# Onboarding and offboarding — التعيين وإنهاء الخدمة

| | |
| --- | --- |
| **Group** | Human resources (`docs/module-catalogue.csv` #86 Onboarding and offboarding) |
| **Schema** | `hr` (the same schema as employees and contracts; tables prefixed `case_`, `checklist_`) |
| **Phase** | 07 in the roadmap (catalogue phase 6 People); second of the People specifications |
| **Status** | Decisions taken on the recommendations (ADR-0015), pending the owner's confirmation |
| **Owner decisions** | Six in §11, recommendations applied (ADR-0015) |

## 1. Purpose and scope

Every hire needs the same follow-through (papers, equipment, accounts, a welcome) and every leaver needs the same close-down (handover, equipment back, accounts closed, final pay). This module turns both into **checklists that run as cases**: one case per employment period and direction, items with an owner and a due date, and a clear state — *open*, *done*, *skipped with a reason*. It adds the **clearance** that end of service (#90) reads before the final settlement is approved.

It calls the commands of `employees-and-contracts.md`; it never writes that module's tables.

**In scope**
- **Checklist templates** per company: onboarding and offboarding, dated and versioned, with optional conditions (leaving kind, department).
- **Cases** opened automatically when an employee is activated (onboarding) and when employment is ended or goes on notice (offboarding).
- **Case items**: a task for a person or a role, due relative to the start date or last working day, required or optional.
- **Issued items** (equipment and cards): what was given, when, and what came back.
- **Clearance**: each area signs that the leaver owes nothing; the case shows *cleared* or *pending* and publishes the event end of service waits for.
- **Exit interview** notes, optional and restricted.

**Out of scope**
- Contracts, assignments, documents (employees-and-contracts #84); final settlement amounts (end of service #90, payroll #89); asset values and custody records (assets, when built); the self-service screens where the employee ticks their own items (#94); recruitment and offers (#85); disciplinary records (ADR-0013 decision 6).

### Concepts

| Concept | Arabic | Meaning |
| --- | --- | --- |
| Case | حالة | The checklist for one person and one direction (onboarding or offboarding), tied to one employment period |
| Checklist template | قالب القائمة | The company's standard list of items, with their owners and timing |
| Clearance | إخلاء الطرف | Each area's confirmation that the leaver owes nothing |
| Issued item | عهدة | Equipment or a card given to an employee, with its return |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/onboarding-and-offboarding.md`, to be added by the owner's research session; nothing from a studied system is copied here).

## 3. Business processes

### 3.1 Onboarding

1. When `hr.employee.activated` is published, the module opens an **onboarding case** from the company's current template (the version valid on the start date, with the conditions that match the assignment). The case shows on the employee card (a *Joining* tab) and in the HR worklist.
2. Each template item becomes a **case item** with a due date (start date plus or minus the offset), an owner (a named user, a role queue, or *the employee's manager*, resolved from the assignment on that date), and a flag *required*. Each item also creates a personal task (`personal-tasks.md`) for its owner.
3. Typical items: collect missing documents; contract signed copy attached; bank account confirmed; workstation and equipment issued (an *issued item* is recorded); accounts and access requested; welcome meeting with the manager; safety briefing; probation review date set.
4. The owner marks an item **done** (with an optional note) or **skipped** with a reason; HR may reassign it. A required item cannot be skipped by its own owner, only by the HR officer.
5. When every required item is done or skipped, the case is **completed** and `hr.onboarding.completed` is published. An onboarding case left open after the probation end date shows red on the HR worklist.

### 3.2 Offboarding

1. `hr.employee.end_employment` (resignation, termination, contract end, retirement, death, other) or the start of notice opens the **offboarding case**, anchored on the last working day. The leaving kind selects the template variant (decision 3).
2. Items usually include: handover of work and open tasks to a named person; equipment and cards returned (each issued item must be returned or marked *lost* with a note); accounts and access closed on the last working day (the identity module suspends the membership at the end date); custody and petty cash settled (finance); outstanding advances and claims listed (finance); exit interview offered; reference or experience letter requested (#95).
3. **Clearance.** The areas named by the template (for example *Manager*, *IT*, *Assets*, *Finance*, *HR*) each sign once their items are done. A signature records who and when; a signature is withdrawn only by a new entry with a reason.
4. When every required clearance area has signed, the case is **cleared** and `hr.offboarding.cleared` is published with the date. End of service (#90) reads it (decision 1).
5. The case **closes** after the last working day when it is cleared, or when the HR manager closes it with a reason and the open items are listed in the record.

### 3.3 Equipment and cards (issued items)

Until the assets module holds custody (`hr` writes only its own tables), HR records **issued items**: a description, an optional serial or asset reference, the date issued, the date returned and the condition on return. An employee cannot be cleared while an item is neither returned nor marked lost. When assets is built, issued items are replaced by links to custody records (decision 2). HR never records a value.

### 3.4 Exit interview

An optional item in the offboarding template. The interviewer records notes and a short list of reasons for leaving. The notes are visible to the HR manager role only, never to the employee's manager, excluded from exports and search, and never an input to any rating or score (ADR-0008, #92). Reasons for leaving (not the notes) can be reported in groups of five or more.

## 4. Data model (`hr` schema)

All tables carry the standard columns (CLAUDE.md rule 3), RLS on `company_id`, and the employee-scope policies of `employees-and-contracts.md` §8.

| Object | Key fields | Notes |
| --- | --- | --- |
| **checklist_template** | company, direction (onboarding, offboarding), name_en/ar, leaving_kind (optional condition), department (optional condition), valid_from, valid_to, source_ref | Dated; the version valid on the anchor date is used |
| **checklist_template_item** | template, sort order, title_en/ar, owner_kind (user, role, manager, hr), owner (user or role), anchor (start, last_working_day), offset_days, required (bool), clearance_area (optional), action (task, issue_item, collect_document, exit_interview) | |
| **case** | employee, employment_period, direction, status (open, completed, cleared, closed), anchor_date, template, opened_at, closed_at, closed_reason | One per period and direction |
| **case_item** | case, template_item, title (copied), owner (→ user), due_on, required, clearance_area, status (open, done, skipped), done_by, done_at, skip_reason, note, task (→ `tasks.task`) | Copied from the template, so a later template change does not rewrite a running case |
| **clearance_signature** | case, area, signed_by, signed_at, withdrawn_by, withdrawn_at, reason | One current signature per area |
| **issued_item** | employee, description, reference, issued_on, returned_on, condition (good, damaged, lost), note, case_item | No value; link to assets custody when available |
| **exit_interview** (*S*) | case, interviewer, held_on, reasons (list), notes | Visible to the HR manager role only |
| **hr_setting** | additional keys: `onboarding_overdue_after_probation` (bool), `clearance_gate` (block, warn) | Dated, with a source |

## 5. Rules and calculations

1. **Cases are copies.** A case's items are copied from the template when the case opens; editing the template changes only later cases.
2. **One case per period and direction.** A rehire opens a new onboarding case for the new period; a left employee has one closed offboarding case per period.
3. **Dates.** Due date = anchor date + offset days (negative for before), Riyadh business dates.
4. **Required items** must be done or skipped by the HR officer before the case completes; skipping needs a reason of at least three characters.
5. **Clearance** needs every required item of its area done and every issued item returned or marked lost. A *lost* item is recorded for finance; deduction decisions are payroll's.
6. **The gate.** With `clearance_gate = block` (default, decision 1), end of service's settlement approval is refused while the case is not *cleared*; the HR manager can override with a reason, and the override is logged and shown on the settlement. With *warn* the settlement shows a warning only.
7. **Segregation.** The person who signs clearance for finance cannot be the person whose items they are clearing (the leaver), and nobody signs a clearance on their own record.
8. **No deletion.** Cases, items and signatures are never deleted; a mistake is corrected by a new entry with a reason.
9. **Rights.** Items follow the sensitivity of what they touch: exit interview notes are restricted (§3.4); a manager sees the items they own and the case status, not the notes or the pay data of the employee.

## 6. Approvals and events

No approval scenario is needed: items are completed by their owners. The clearance override and the closing of an uncleared case need the HR manager (a reason is required).

**Events published:** `hr.case.opened`, `hr.case_item.done`, `hr.onboarding.completed`, `hr.offboarding.cleared`, `hr.case.closed`.
**Listens to:** `hr.employee.activated`, `hr.employee.on_notice`, `hr.employee.left`, `hr.employee.rehired`, `tasks.task.completed` (marks the linked item done).
**Commands:** `hr.checklist.save`, `hr.case.open`, `hr.case_item.complete`, `.skip`, `.assign`, `hr.clearance.sign`, `.withdraw`, `hr.issued_item.issue`, `.return`, `hr.exit_interview.record`, `hr.case.close`, `hr.clearance.override`.

## 7. Screens, reports and KPIs

- **Overview tile row** on the People overview: open onboarding cases, offboarding cases not cleared, overdue items.
- **Cases** (worklist): chips *Onboarding*, *Offboarding*, *Overdue*, *Cleared*; one card per case with progress (done of required) and next item.
- **Case page** (also a tab on the employee card): items grouped by area with owner and due date, issued items, clearance signatures, exit interview (with the right).
- **My items**: the items assigned to the signed-in person, also in personal tasks.
- **Checklist templates** (list and editor): items, owners, offsets, conditions.
- **Print:** clearance certificate (both languages), listing what was returned and who signed.
- **KPIs:** days to complete onboarding (start to completed), share of onboarding completed within 30 days, days from last working day to cleared, open items overdue.

## 8. Permissions

New permissions: `hr.case.view`, `hr.case.create`, `hr.case.edit`, `hr.checklist.create`, `.edit`, `hr.clearance.sign`, `hr.clearance.override`, `hr.exit_interview.view`. Role templates: **HR officer** all except override and exit interview; **HR manager** all; **Department manager** and every item owner complete their own items (no template right needed); **Employee** sees their own onboarding items. The company administrator holds none by default (ADR-0013 decision 1).

## 9. Data migration and import

No import. Algonova starts with two seeded templates (a short onboarding and a short offboarding with the areas Manager, IT, Assets, Finance and HR), marked *to confirm* by the owner. Employees already active when the module goes live get no onboarding case; those on notice get an offboarding case on the first day.

## 10. Acceptance checks

1. Activating an employee opens one onboarding case with items due relative to the start date and a personal task for each owner.
2. A template change after the case opened does not change the case.
3. A required item cannot be skipped by its owner; the HR officer can skip it with a reason.
4. Completing every required item completes the case and publishes `hr.onboarding.completed`.
5. Ending employment opens one offboarding case anchored on the last working day; a second call opens nothing new.
6. A leaver with an unreturned issued item cannot be cleared; marking it lost with a note allows it.
7. All required areas signed gives *cleared* and publishes `hr.offboarding.cleared`; withdrawing a signature needs a reason.
8. With the gate on *block*, the settlement is refused until cleared; the HR manager's override needs a reason and is logged.
9. The signer of an area cannot be the leaver; nobody signs on their own record.
10. Exit interview notes are invisible to the manager, the employee and the administrator, and absent from exports.
11. A manager sees their own items and case status only.
12. Another company's cases are invisible.
13. Rehire opens a new onboarding case for the new period and leaves the old cases as history.

## 11. Decisions taken (recommendations applied, ADR-0015)

The six recommendations are applied as the working decisions and are built into the rules above. They stand until the owner confirms or changes them; a change needs a new record that supersedes ADR-0015.

1. **Is clearance a gate for the final settlement?** *Recommended:* **block**, with an HR manager override that needs a reason and is logged (`clearance_gate`, §5 rule 6). The alternative only warns, which lets final pay go out while equipment or advances are still open. ⚠️ Touches money.
2. **Where do equipment records live?** *Recommended:* HR keeps a plain **issued item** list now (§3.3), without values, and replaces it with links to assets custody when that module exists. The alternative waits for assets, which leaves onboarding without equipment tracking meanwhile.
3. **One template or variants?** *Recommended:* one template per direction with optional conditions on leaving kind and department, so a termination and a resignation can differ. The alternative is a single list for everyone, which asks irrelevant questions.
4. **Who owns an item?** *Recommended:* a named user, a role queue, or *the employee's manager* (resolved from the assignment on the due date); each item is also a personal task. The alternative assigns everything to HR, which turns HR into the bottleneck.
5. **Exit interview.** *Recommended:* optional, notes visible to the HR manager role only, never an input to a rating or score, reasons reportable in groups of five or more. The alternative shares the notes with the manager, which discourages honesty.
6. **Preboarding and the employee's own items.** *Recommended:* the case opens at activation, before the start date, and HR ticks the employee's items on their behalf until self service (#94) lets the employee do it. The alternative opens the case on the start date, which is too late for documents and accounts.
