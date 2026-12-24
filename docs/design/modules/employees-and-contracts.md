# Employees and contracts — الموظفون والعقود

| | |
| --- | --- |
| **Group** | Human resources (`docs/module-catalogue.csv` #84 Employees and contracts) |
| **Schema** | `hr` |
| **Phase** | 07 in the roadmap (catalogue phase 6 People); first of the People specifications |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0013) |
| **Owner decisions** | Taken 24 Dec 2026: all six recommendations in §11 accepted (ADR-0013) |

## 1. Purpose and scope

This module keeps the record of every person who works for a company: who they are in employment terms, where they sit in the organisation, what their contract says, what they are paid under it, and which identity and work documents they must keep valid. Nearly every other People module reads it: leave, attendance, payroll and end of service all start from an employee and a contract.

Employee data is sensitive personal data. The module is designed around that: identity numbers and pay sit in separate tables behind their own permissions, every sensitive view is logged, and a manager sees a reduced card of their own team.

**In scope**
- The **employee** (employment facts about a person party), employment periods, status and employee number.
- **Assignments**: department, position, manager, grade, branch and work calendar, each dated.
- **Positions** with planned headcount, and the **grade ladder** with pay bands.
- **Contracts** with dated terms, probation, notice, renewal follow-up, and contract changes (increment, promotion, transfer, renewal, other terms) with approval and a printed amendment.
- **Pay lines** of the contract by element (basic, housing, transport, other) and **benefits** (air tickets, medical insurance class, other), dated.
- **Employee documents** with terms, reminders before expiry, renewal task and costs: national ID, residence permit (iqama), passport, work permit, driving and professional licences, qualification certificates.
- Social insurance enrolment record (number and dates only).
- Dependents, emergency contacts, qualifications and a short skills list.
- The organisation chart as of a date; bulk changes; upload.
- The command that **ends an employment** (called by offboarding and end of service), and the user invitation for a new employee.

**Out of scope** (and where each goes)
- Recruitment, candidates and offers: #85. A hired candidate arrives as a draft employee by upload or command.
- Onboarding and offboarding checklists, equipment and clearance: #86. They call the commands here.
- Attendance, shifts and timesheets: #87 (one timesheet record, two consumers, with #101 in phase 08; no timesheet table here).
- Leave types, balances and requests: #88. The contract only names the leave policy once it exists.
- Payroll runs, allowance and deduction rules, posting accounts, social insurance contributions, wage protection and government filing: #89 and the Saudi pack (#142). This module holds the *contract's* pay lines; payroll computes and posts.
- End-of-service benefit and final settlement: #90. Loans and advances: #91.
- Performance, goals and ratings: #92 (it reads grades and assignments from here; see §5 rule 14 on health data).
- Training: #93. Self service: #94. Letters and certificates such as a salary certificate: #95 (the contract and amendment prints are here). Saudization and workforce planning: #97 (it reads nationality, position and headcount from here). Digital employee ID: #168. Fleet and driver records: #81.
- Custody of company equipment: fixed assets (`fixed-assets.md` §3.7) owns it; offboarding asks assets for the return list.
- Bank accounts of employees: the party's bank accounts, with their second-person confirmation (`parties.md` §3.6). Payment files belong to payroll.
- Disciplinary records (warnings, penalties): not in the module catalogue; see decision 6.

**Depends on:** the core (commands, workflow, numbering, collaboration, notifications, audit, jobs, dated configuration), `parties.md` (the person, their identity documents' issuing authorities, bank account), `organisation.md` (departments, branches, working calendar, cost centres), `security-and-roles.md` (sensitive fields and row scopes), `company-legal-documents.md` (the reminder and renewal pattern), `personal-tasks.md` (renewal tasks), `company-expenses.md` (renewal costs).

**Used by:** every People module, fixed assets (custody), the daily overview (documents and contracts expiring), the workflow engine (manager and department resolvers), company expenses and finance (cost centre of a person's costs), the portal (self service, phase 07 and later).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Employee | الموظف | The employment record of one person in one company. The person is a party |
| Employment period | فترة الخدمة | One continuous stretch of employment, from a start date to a leaving date. A rehire adds a new period to the same employee |
| Assignment | التكليف الوظيفي | The employee's department, position, manager, grade and branch from a date |
| Position | الوظيفة | A post in a department with a planned headcount (for example *Accountant*) |
| Grade | الدرجة | A step on the company's grade ladder, with a pay band |
| Contract | العقد | The employment agreement for a period. Its terms are dated |
| Contract term | بند العقد الزمني | One version of the contract's conditions (kind, hours, probation, notice) from a date |
| Pay line | بند الأجر | One element of the contract's pay (basic, housing, ...) with an amount from a date |
| Contract change | تعديل العقد | A dated, approved change to terms, pay, assignment or grade, with its printed amendment |
| Employee document | وثيقة الموظف | An identity or work document with a number, issue date, expiry and file |
| Employee number | الرقم الوظيفي | The company's number for an employee; it never changes, also after a rehire |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/employees-and-contracts.md`).

## 3. Business processes

```mermaid
flowchart LR
  P[Person party<br/>employee role] --> E[Employee<br/>draft]
  E --> A[Assignment<br/>department, position, grade]
  E --> C[Contract<br/>terms and pay lines]
  E --> D[Documents<br/>iqama, passport, ...]
  A & C & D --> AP{Approval<br/>HR manager}
  AP --> AC[Active<br/>number, user invitation]
  AC --> CH[Contract changes<br/>assignment changes]
  AC --> RM[Reminders<br/>contract and documents]
  AC --> EN[Employment ends<br/>#86 / #90]
```

### 3.1 Hiring: from draft to active

1. An HR officer creates the employee: they pick or create the **person party** (four-part names in both languages, contact channels, address and bank account stay on the party, `parties.md` §3.4). The employee starts as **draft**. The same person may not be an active employee of the same company twice.
2. The officer adds the first **assignment** (department, position, manager, grade, branch, work calendar, start date), the **contract** (kind, start date, probation, hours, notice), the **pay lines** and **benefits**, and the **documents** known at hire (identity, residence permit and passport for a resident, qualification certificates).
3. **Checks on activation:** a person party with an identity document of the primary kind (§4, `document_type.identity_kind`); an assignment on the start date; a contract with at least one basic pay line; a position with room in its headcount (rule 6); grade valid for the position; pay inside the grade's band (rule 7); a bank account on the party in *confirmed* state, or an explicit note that the first payment is by another method.
4. Activation goes through approval (§6). On approval the command gives the **employee number** from the company's series (`numbering.md`, assigned at activation, standard not gapless), sets the status **active**, opens the employment period, and publishes `hr.employee.activated`.
5. The platform then **invites** the person to sign in (an invitation by email or mobile with two-factor set-up; no password is ever created or sent by HR). A user is linked to the employee through `security.user.created` (`parties.md` §3.4); permission to act in the company is a separate membership that the company administrator grants.

### 3.2 Assignments

1. Any change of department, position, manager, grade, branch or work calendar is a **new dated assignment**; the previous one closes the day before. History is kept and reports for a past date use the assignment of that date (as `organisation.md` §3.3 does for departments).
2. A change with an effect on pay (promotion to a higher grade, a transfer that changes the pay) is entered as a **contract change** (§3.4) that carries the assignment change with it, so assignment and pay change on the same date.
3. A **bulk change** (a department merge, a reorganisation) selects employees or uploads a file and creates one assignment per person from one date under one approval.
4. A **secondment** to another company is an assignment of kind *secondment* with the host company and department, dates and no pay (decision 4). The employee stays in the employing company.
5. The employee's costs follow the department's cost centre on the date of the cost, or the person's own split (`organisation.md` §3.4 rule 7); HR sees the result read-only and never edits cost centres.
6. When the department's manager changes, assignments whose manager is "the department's manager" follow it automatically; an individually named manager stays until changed.

### 3.3 Contracts

1. A contract belongs to one employment period. It has a **number** from the company's series, a **kind** (*fixed term*, *open ended*), a start date and, for fixed term, an end date.
2. **Probation:** a probation length in days, within the maximum set in dated configuration (rule 3). Probation counts calendar days from the start date, the start date included. Ending probation early, extending it within the maximum or confirming the employee are contract changes with approval.
3. **Notice period** in days from dated configuration, overridable up to the limits there. The contract states working hours per week; the daily hours and calendar come from the assignment's work calendar.
4. The **contract file** (signed copy, in Arabic and where needed English) is an attachment on the term. The reference on the national labour platform is a field on the term; the platform records it but does not file (`company-legal-documents.md` out of scope).
5. A contract is **active** when its term has begun and its approval is done. A fixed-term contract shows **ending soon** from the reminder day (default 90, 60 and 30 days before the end, dated configuration), **lapsed** when the end passes with no renewal, and does not renew itself (decision pattern of `agreements-and-renewals.md`: a person records every renewal).
6. **Renewing** adds a new term under the same contract number with a new end date, through a contract change of kind *renewal*; old terms stay.
7. **Open-ended** contracts have no end date; a fixed-term contract converted to open ended is a contract change.

### 3.4 Contract changes

```mermaid
flowchart LR
  R[Change requested<br/>HR officer or manager] --> D[Draft<br/>kind, effective date, reason]
  D --> W{Approval}
  W -- approved --> T[New term / pay lines /<br/>assignment from the date]
  W -- rejected --> X[Closed with reason]
  T --> PR[Amendment letter<br/>print, signed file]
  T --> EV[Event to payroll]
```

1. Kinds: *increment*, *promotion*, *transfer*, *renewal*, *terms change* (hours, notice, probation), *conversion* (fixed term to open ended), *pay structure change*.
2. A change names the effective date (it may be in the future, and may be in the past only within the open payroll period, rule 9), the new terms, pay lines, assignment or grade, and the reason. The screen shows old and new side by side.
3. Approval follows §6. On approval the command **writes new dated rows** and closes the previous ones; nothing is edited in place. A mistake is corrected by a new change that reverses it, with a reason.
4. The **amendment letter** prints in both languages from the change, and the signed copy is attached. The change is complete when the signed copy is attached or HR records why not.
5. `hr.pay.changed` goes to payroll with the effective date; payroll never reads half-approved changes.

### 3.5 Employee documents and reminders

The pattern is the one of company legal documents (`company-legal-documents.md` §3.1 to §3.4), applied to a person.

1. A **document type catalogue** per country is seeded by Algonova as dated configuration with a source: for Saudi Arabia, national ID, residence permit, passport, work permit, driving licence, professional licence (for example engineering or accounting registration), health card where a regulator requires it, university degree and certificates. Jordan and Oman types are seeded inactive until an adviser confirms them. Companies add their own types.
2. Each document has a type, a number (fill-once, *sensitive*), an issuing country and authority, and **terms**: issue date, expiry date, the file, optional cost and who paid. For a residence permit the term also names the **sponsor** (an organisation party, the employer of record) and the profession shown on it.
3. Dates are stored as Gregorian. For Saudi documents the Hijri equivalent is shown beside the date, and a Hijri date may be entered and is converted on entry (`packages/i18n` calendar), because the permits print Hijri dates.
4. **Reminders:** each type has reminder days (default 90, 60, 30 and 7 for permits and passports, as dated configuration). The first day reached notifies the employee, HR, and the manager, and creates a **renewal task** for the HR officer responsible (`personal-tasks.md`), due the expiry date minus the type's lead time. Only the latest reminder due is sent. The manager's message states the document type and the date, **never the number**.
5. **Renewal** records a new term with the new file (the old term stays, superseded). A renewal that changes the number (a new passport) is a new document that replaces the old one (`replaces`).
6. **Costs.** Each type has an expected renewal cost and a rule for who pays (*company* or *employee*), as dated configuration with a source. A cost paid by the company is recorded as a company expense in the category *government and legal renewals*, dimensioned with the employee's cost centre (`company-expenses.md`); a cost the employee must bear is recorded as a deduction request that payroll picks up after approval. A fine for a late renewal is recorded the same way, with its own reason.
7. **Lapsed** documents show red on the employee card, the HR worklist and the daily overview. A lapsed residence permit or work permit also raises a *compliance risk* item for the HR manager; the module does not block pay or attendance, and any such block is payroll's own rule.
8. **Expected cost list:** active documents with an expected cost feed company expenses' expected list on the expiry date.

### 3.6 Ending employment

1. Resignation, termination, end of contract and death are started in offboarding (#86) and settled in end of service (#90). Both call one command here, `hr.employee.end_employment`, with the **last working day**, the reason and the leaving kind.
2. From the notice start the employee is **on notice** (shown on cards, no effect on pay). On the last working day the command closes the assignment, the contract, the employment period and the employee's open reminders, sets the status **left**, and publishes `hr.employee.left` (assets asks for the return of custody, personal tasks reassigns the person's tasks, the identity module suspends the membership at the end date).
3. A left employee stays fully visible to HR under the retention rule (rule 11). They are never deleted.

### 3.7 Rehire

A returning person is a new employment period on the **same employee** (same number, same party). The previous contract and documents remain as history. The new period needs its own contract and activation approval.

### 3.8 Positions and the grade ladder

1. HR defines **positions** (name in both languages, department, reports-to position, job description, allowed grade range, planned headcount by date). A department's active headcount is the number of employees assigned to its positions on the date.
2. The **grade ladder** is a short ordered list per company; each grade has a pay band (minimum and maximum basic pay, per currency) as dated configuration. Bands are visible only with the pay permission. Performance (#92) uses the same ladder for its grade steps.
3. Closing a position needs no active assignment on it from that date.

### 3.9 Employee card and chart

1. The **employee page** is one card with tabs: summary, assignments, contract and pay, documents, dependents and contacts, qualifications, history. Tabs follow the reader's rights (§8); a hidden tab is absent.
2. The **organisation chart** is drawn from assignments as of a chosen date, with name, position and photo. Drag-to-move for HR creates a dated assignment change.

## 4. Data model (`hr` schema)

All tables are company data with the standard columns (CLAUDE.md rule 3) and RLS on `company_id`. Columns marked *S* are classified **sensitive**; tables marked *pay* are readable only with `hr.salary.view`.

| Object | Key fields | Notes |
| --- | --- | --- |
| **employee** | company, party (→ person party with the *employee* role), number, status (draft, active, on_notice, left), first_hired_on, user (→ identity, optional), photo (attachment), notes_restricted (bool) | One per party and company. Number assigned at activation and never changes |
| **employment_period** | employee, started_on, ended_on, end_kind (resignation, termination, contract_end, retirement, death, other), last_working_day, end_reason, source_ref | One open period at a time; set by `end_employment` |
| **assignment** | employee, department, position, manager (→ employee), branch, grade, work_calendar, kind (hire, transfer, promotion, manager_change, location_change, secondment, bulk), host_company and host_department (secondment only), valid_from, valid_to, change (→ contract_change) | Dated; periods of one employee never overlap |
| **position** | code, name_en/ar, department, reports_to (→ position), grade_from, grade_to, job_description_en/ar, status (active, closed), valid_from, valid_to | Dated periods of one code |
| **position_headcount** | position, planned, valid_from, valid_to | Planned headcount by date |
| **grade** | code, name_en/ar, order, valid_from, valid_to | The ladder |
| **grade_band** (*pay*) | grade, currency, min_basic, max_basic, valid_from, valid_to, source_ref | Dated; money as exact decimals |
| **contract** | employee, employment_period, number, status (draft, pending_approval, active, ended, cancelled), started_on, ended_on | Number from the series; one active contract per period |
| **contract_term** | contract, kind (fixed_term, open_ended), valid_from, ends_on (fixed term), probation_days, probation_ends_on (computed), notice_days, hours_per_week, labour_platform_ref, file (attachment), change (→ contract_change) | Never edited after approval |
| **pay_element_type** | code, name_en/ar, kind (earning, deduction_standing), is_basic (bool), country, valid_from, valid_to, source_ref | Global seed (basic, housing, transport, other) plus company additions. Payroll (#89) adds accounts and rules |
| **pay_line** (*pay*) | contract, element_type, amount, currency, frequency (monthly), valid_from, valid_to, change | Dated; the package is the sum per currency, never across currencies |
| **benefit** | contract, kind (air_ticket, medical_insurance_class, other), quantity, period (yearly, every_n_years), value, currency, note_en/ar, valid_from, valid_to | Entitlements only; accrual and cost are payroll's |
| **contract_change** | contract, employee, number, kind (increment, promotion, transfer, renewal, terms_change, conversion, pay_structure_change), effective_on, reason, status (draft, pending_approval, approved, rejected, cancelled), requested_by, approved_by, amendment_file | Writes dated rows on approval; reversed by a new change |
| **document_type** | code, name_en/ar, country, authority (→ party, optional), identity_kind (primary_id, secondary_id, none), expires (bool), reminder_days (list), renewal_lead_days, expected_cost, cost_currency, cost_paid_by (company, employee), file_required, multiple_allowed, valid_from, valid_to, source_ref, company (empty for the global catalogue) | Dated configuration with a source |
| **employee_document** | employee, type, number (*S*), authority (→ party), issuing_country, sponsor (→ organisation party, residence permit), profession_on_permit, status (active, renewal_in_progress, closed), replaces (→ document), health_restricted (bool) | Number fill-once |
| **document_term** | document, issued_on, expires_on, file (attachment), cost, currency, paid_by, expense (→ expense), state (current, superseded, ended) | As company document terms |
| **dependent** (*S*) | employee, relationship (spouse, child, parent, other), names en/ar (four parts), born_on, nationality, identity_document_number, covered_by_company_benefit (bool), valid_from, valid_to | |
| **emergency_contact** (*S*) | employee, name_en/ar, relationship, mobile, priority | |
| **qualification** | employee, kind (education, certification, language, skill), title_en/ar, institution, level, obtained_on, expires_on (optional), file | Certifications with expiry get reminders like documents |
| **social_insurance_enrolment** (*S*) | employee, number, joined_on, ended_on, note | Data only; contributions and filing are payroll's |
| **hr_setting** | key (probation_max_days, notice_days_default, notice_days_max, contract_reminder_days, headcount_control, change_backdate_limit), value, valid_from, source_ref | Dated configuration (rule 3) |
| **access views** | `hr.employee_card` (manager's reduced card), `hr.employee_directory` (name, position, department, photo, work contact) | `security_invoker` views; they never expose *S* or *pay* columns |

**Statuses of an employee**

| Status | Meaning | Next |
| --- | --- | --- |
| draft | Being prepared; no number, no pay | active (approval), cancelled |
| active | Employed; has a number and an open period | on_notice, left |
| on_notice | Notice running; last working day set | left, active (notice withdrawn) |
| left | Employment ended; kept for retention | active (rehire starts a new period) |

### 4.1 Links to other modules

| From | To | How |
| --- | --- | --- |
| employee | `masterdata.party` | The person; HR never copies names, contacts, addresses or bank accounts |
| assignment.department | `org.department` | HR owns the department commands; cost centres follow (`organisation.md` §3.4) |
| assignment.branch, work calendar | `core.branch`, `org.working_calendar` | Same-company keys |
| document renewal cost | `expenses.expense` | Created through `expenses.expense.record`, never written directly |
| renewal and contract tasks | `tasks.task` | Created through `tasks.task.create`, linked to the record |
| files | collaboration attachments | Types *contract*, *amendment*, *certificate*, *identity* |
| contract pay lines | payroll (#89) | Read through the view `hr.pay_basis`; payroll never writes here |
| employee | assets (custody), leave, attendance, performance | Referenced by id; each module keeps its own tables |

## 5. Rules and calculations

1. **Sensitive classes.** Three classes of field, each its own permission (§8): *identity* (document numbers, dependents' identity numbers, emergency contacts, social insurance number), *pay* (pay lines, bands, benefit values, anything derived), and *health-restricted* (see rule 14). Everything else is *employment* data.
2. **Dated, never edited.** Assignments, terms, pay lines and benefits are dated rows. A change closes the old row the day before the new one starts and adds the new one; an approved row is never edited, only superseded or reversed. Reports ask for a date (`as_of`).
3. **Dated configuration with a source.** Probation maximum, default and maximum notice days, contract reminder days, document type validity, reminder days and renewal costs, who pays, and grade bands are `hr_setting` or catalogue rows with a valid-from date and a source reference, never constants in code. The values Algonova seeds are marked *to confirm by the legal adviser* until the owner records the confirmation.
4. **Money.** Exact decimals with a currency on every pay line and band. A package is a sum **per currency**; no total crosses currencies without a dated rate from `currencies-and-rates.md`. The hourly cost of an employee is computed (monthly package ÷ the working hours of the month from the work calendar), never typed.
5. **Dates.** All dates are Riyadh business dates. Probation end = start + probation days − 1. Days to expiry = expiry − today (Riyadh).
6. **Headcount.** Activating an employee or assigning to a position counts against the position's planned headcount on the date. Over plan: a **warning** with a reason, or a **block**, as the company's `headcount_control` setting says (decision 3). The position's planned headcount and its occupancy are shown on the position page and in workforce planning (#97).
7. **Pay band.** A basic pay below the grade's minimum or above its maximum needs a reason and an extra approval step (§6). With no band set for the grade, the check is skipped and the position page says so.
8. **One of each.** One open employment period, one active contract, one current assignment and one current term per document at any date. The database checks it (exclusion constraints on date ranges).
9. **Back-dating.** A contract change or assignment change may take effect in the past only within the company's `change_backdate_limit` (default: not before the start of the open payroll period); beyond it, the change needs the HR manager and finance together, and payroll recalculates through its own correction (#89).
10. **No deletion.** Employees, contracts and documents are deactivated or ended, never deleted. A wrong record is corrected by a dated change with a reason.
11. **Retention and personal data.** The employee's data is personal data under the Personal Data Protection Law. Retention of employment records, contracts and documents after employment ends is dated configuration per record class in `audit-and-history.md` (recommended: keep employment and pay records for 10 years after the last working day; confirm with the legal adviser). After that, erasure is by pseudonymisation of the party only when no record under retention needs the name (`parties.md` §3.4 and the data protection rule there).
12. **Sensitive reads are logged.** Opening any *identity*, *pay* or *health-restricted* field writes an access-log entry (who, record, fields, when). Exports and prints of those fields need their own permission and are logged with the row count. The platform shows a "restricted field changed" line, without values, to readers without the right (`audit-and-history.md`).
13. **Small groups.** Reports and KPIs that average or total pay, or that show a rating, hide a group of fewer than five people (the group is merged into *other* or shown as "fewer than five"), so one person's pay cannot be read from a statistic.
14. **Health data is kept out.** The employee record holds no blood type, medical condition, disability, pregnancy, sick-leave reason or fitness result. A medical certificate that law or a regulator requires is a **health-restricted attachment** (visible to the HR officer role and the employee only, excluded from exports, search, the AI assistant and every report), and its status is shown only as *valid* or *expired*. **No rating, score, grade step or ranking (#92) is ever built from health data or from any field of this class**, and a view wider than the employee's own manager shows totals only (ADR-0008, module #92).
15. **Identity changes.** Changing a name part, an identity number or the date of birth needs a second person's approval with the evidence attached, because payroll, social insurance and permits depend on them. The change is logged with old and new values visible only to readers with the identity right.
16. **No initial passwords.** HR never sets, sees or sends a password. The invitation sets up two-factor on first sign-in (`security-and-roles.md` §4.1).
17. **Segregation of duties.** The person who prepares a change cannot approve it, and nobody approves a change to their own record, pay or documents. A starter rule pair is delivered as *warn*: `hr.contract.edit` with `hr.contract.approve`; `hr.employee.create` with `hr.employee.approve`. A company may make them *block*.
18. **Numbers.** Employee numbers use the series `EMP-{000000}` per company and contract numbers `CTR-{yyyy}-{0000}` per company, both standard series (not gapless), assigned at activation (`numbering.md`).
19. **Secondment** is recorded without pay and without a copy of the employee's pay or documents in the host company (decision 4).
20. **Unique identity.** The same identity number cannot be active for two employees of one company; a match across companies warns the HR officer without revealing the other company's record (`parties.md` duplicate rules).

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Employee activation | position, grade, department, total package (per currency), pay outside band | HR manager; then the department manager if the position is not in their department's plan; then the owner above a dated package threshold. Algonova's threshold starts at zero, so the owner approves every hire until raised |
| Contract change | kind, effective date, change of package, pay outside band | HR manager; finance manager if the package rises above a dated percentage or amount (recommended starting value: any rise); the owner above a dated threshold |
| Contract renewal | contract, new end date | The employee's manager confirms; then HR manager |
| Identity change | field (name, number, date of birth) | Second HR user, with evidence |
| Bulk assignment change | number of employees, departments | HR manager |
| Document type or cost change | type | HR manager |
| Back-dated change beyond the limit | change, period | HR manager and finance manager |

**Events published:** `hr.employee.created`, `.activated`, `.changed`, `.on_notice`, `.left`, `.rehired`; `hr.assignment.changed`; `hr.contract.activated`, `.changed`, `.ending_soon`, `.lapsed`, `.ended`; `hr.pay.changed` (with the effective date); `hr.document.expiring`, `.renewed`, `.lapsed`; `hr.position.changed`.
**Listens to:** `org.department.changed` (re-point assignments of merged or closed departments and warn HR), `org.department.manager_changed`, `masterdata.party.merged` (re-point the employee's party), `security.user.created` (offers to link the user to the employee), `collab.attachment.added` (a checklist line for missing files), `ledger.period.closed` (the open payroll period for back-dating limits).

**Commands** (each validated, permission-checked, idempotent and audited): `hr.employee.create`, `.activate`, `.update`, `.end_employment`, `.rehire`, `.invite_user`; `hr.assignment.change`, `.bulk_change`; `hr.position.save`, `.close`; `hr.grade.save`; `hr.contract.create`, `.submit`; `hr.contract_change.create`, `.approve`, `.reject`, `.reverse`; `hr.document.add`, `.renew`, `.close`; `hr.dependent.save`; `hr.setting.save`.

## 7. Screens, reports and KPIs

- **Overview:** headcount today, joiners and leavers this month, contracts ending in 90 days, documents expiring in 30 days, positions with vacancies, changes waiting for approval.
- **Employees** (list): number, name, department, position, manager, status, contract end, nearest document expiry. Saved views *Active*, *On notice*, *Left*, *Ending soon*, *Without documents*. Which columns appear depends on the reader.
- **Employee page:** card with the tabs of §3.9. Create and hire are one flow with the checks of §3.1.
- **Contracts** (list and page): terms, pay lines (with the pay permission), changes, files.
- **Contract changes** (worklist): drafts, waiting, approved this month; side-by-side old and new.
- **Documents** (worklist): by type and days left, with *expiring*, *lapsed*, *renewal in progress*; renewal task from the row.
- **Positions** and **grades** (lists and pages): planned headcount, occupancy, vacancies, bands (with the pay permission).
- **Organisation chart** as of a date; **headcount by department** as of a date.
- **Bulk change** and **Upload** pages.
- **Print outputs** (both languages): employment contract, contract amendment letter, employee card summary (without pay unless permitted), document expiry report, headcount report. Salary certificates and experience letters are #95.
- **KPIs** (formulas for the analytics engine; groups under five hidden):

| KPI | Formula |
| --- | --- |
| Headcount | Employees with status active or on notice on the date |
| Joiners / leavers | Employment periods started / ended in the period |
| Turnover rate | Leavers in the last 12 months ÷ average headcount over the same months |
| Vacancy rate | (Planned headcount − occupied) ÷ planned headcount, over active positions |
| Contracts ending in 90 days | Active fixed-term contracts with days left ≤ 90 |
| Documents expiring in 30 days | Active documents with days left ≤ 30 |
| Lapsed documents | Active documents with days left < 0 |
| Average tenure | Mean of (today − first_hired_on) of active employees, in months |
| Package cost per currency | Sum of the current packages of active employees, per currency |

## 8. Permissions

| Permission | Sensitive | Meaning |
| --- | --- | --- |
| `hr.employee.view` | | The employment card without identity or pay |
| `hr.employee.view_identity` | yes | Document numbers, dependents, emergency contacts, social insurance number |
| `hr.salary.view` | yes | Pay lines, bands, benefit values, package, packages in reports |
| `hr.employee.create`, `.edit`, `.deactivate`, `.approve` | | Hire, change, end, approve activation |
| `hr.contract.view`, `.edit`, `.approve` | | Contract terms (pay lines still need `hr.salary.view`) |
| `hr.document.view`, `.edit` | | Document type, dates and status (numbers need the identity right) |
| `hr.health.view` | yes | Health-restricted attachments |
| `hr.position.edit`, `hr.grade.edit` | | Positions and ladder (bands need `hr.salary.view`) |
| `hr.export`, `hr.print` | yes | Exports and prints that include identity or pay |

| Role (template) | May |
| --- | --- |
| HR officer | Create and prepare employees, contracts, documents; see identity; not approve; pay lines only if the company grants `hr.salary.view` |
| HR manager | Everything above, approve, see pay; hold the department commands (`organisation.md` §3.3) |
| Payroll officer (with #89) | Read pay lines and basis through `hr.pay_basis`; no identity right beyond what payroll needs |
| Department manager | **Reduced card** of their team (row scope *Team*, direct and indirect reports): name, photo, position, department, work contact, start date, contract kind and end date, probation end, document **status** (valid, expiring, expired) without numbers, and open renewal tasks. **No pay, no identity numbers, no dependents, no health items.** Can raise a contract change request and a renewal confirmation |
| Employee | Their own card, contract, pay lines, documents with numbers and dependents (row scope *Own*); can see but not edit; requests an identity change through HR |
| Finance manager | Packages and headcount cost per cost centre and approval of pay changes; identity numbers hidden |
| Auditor | Read with history, including access logs; identity and pay only with the grants |
| Company administrator | Memberships and roles; **no** identity or pay right by default (a change from today's rule that the administrator holds the HR role, decision 1). Grants it only deliberately |
| Owner | Approval steps assigned to the owner; the group permission does not give personal data of any company |

**Row scopes:** *Company* for HR roles; *Team* for managers; *Own* for employees; *Departments* for HR officers who serve some departments only. **Field rights:** *hidden* for identity and pay fields to every role without the matching permission; hidden means absent from the API, export, print and search (`security-and-roles.md` §6 rule 5).

**Support access:** employee data is the first thing a client expects support not to see. Support grants never include `hr.employee.view_identity`, `hr.salary.view` or `hr.health.view`, and exports and audit reads by support omit them.

**AI agents** act with the lesser of their ceiling and the principal's rights; they never receive health-restricted items, and the assistant's retrieval excludes the identity and pay classes unless the principal holds the permission and asks explicitly.

## 9. Data migration and import

**Upload templates** (CSV or Excel, in either language, with a dry-run report): grades and bands; positions with planned headcount; employees (party code or identity number, number, hire date, status); assignments (with department and manager codes); contracts with terms; pay lines (separate file, pay permission); benefits; documents with terms (type, number, issue, expiry, sponsor, file name for the zip); dependents; qualifications. Each upload runs through the commands and is idempotent by employee number and external id.

**Mapping from earlier systems** is in the provenance note. Algonova's own staff are loaded from the earlier HR system by one reviewed upload; no business records were available for this specification, so counts and the real contract and grade lists are confirmed at migration. Employee party records already created in phase 04 (user, department, manager, salesperson flag) are extended, not duplicated: the department and manager of the phase 04 employee role become the first assignment, dated from its creation.

**Reconciliation:** headcount by department equals the source list; sum of current packages per currency equals the source payroll basis for the month before go-live; every active employee has a primary identity document and a contract.

## 10. Acceptance checks

1. **Hire:** a draft employee for a fictional person (*Layla Example*) with an assignment, a contract starting 10 Jan 2027 with 90 probation days (example value) and pay lines basic 8,000.00, housing 2,000.00 and transport 800.00 SAR activates only after approval; the number comes from the series; the package is 10,800.00 SAR; probation ends 9 Apr 2027; the invitation is sent and no password exists.
2. **Missing pieces:** activation is refused without an identity document, a basic pay line, a position with room (when set to block) or a confirmed bank account (or the explicit note).
3. **Pay change keeps history:** a 5% increment on basic from 1 Jul 2027 makes the basic 8,400.00 and the package 11,200.00 from that date; as of 30 Jun 2027 the package is still 10,800.00; the old rows stay; payroll receives `hr.pay.changed` with the date.
4. **Pay band:** a basic below the grade's minimum needs the extra approval step; with no band set the check is skipped with a visible note.
5. **No overlaps:** two assignments or two active contracts for one employee on one date are refused by the database.
6. **Assignment as of a date:** after a transfer from 1 Mar 2027, a report as of 28 Feb 2027 shows the old department and the cost centre of the old department for costs on that date.
7. **Document reminders:** a residence permit expiring 15 Mar 2027 with reminder days 90, 60, 30 and 7 sends one reminder at a time, creates one renewal task, the manager's message carries no number, and renewal with a new term stops further reminders; a lapsed one shows red and raises the compliance item.
8. **Renewal cost:** a renewal with a company-paid cost of 650.00 SAR creates one paid company expense in the category *government and legal renewals* with the employee's cost centre; the same renewal run twice creates one.
9. **Contract end and renewal:** a fixed-term contract ending 31 Dec 2027 shows *ending soon* from 90 days before, does not renew itself, and a renewal change adds a term under the same number.
10. **Privacy by role:** a department manager's API response for a team member contains no identity number, pay, dependents or health item; the same call by an unrelated manager returns nothing; an employee sees only their own card; hidden fields are absent from list, export and search.
11. **Sensitive views are logged:** opening identity, pay or a health-restricted item writes an access-log entry; a support grant cannot read them; exports of them need `hr.export` and are logged.
12. **Health data stays out:** no field in the schema stores a medical condition; a health-restricted attachment is excluded from exports, search and the assistant; a test proves no performance or rating query reads any *health-restricted* or *identity* column.
13. **Small groups:** an average-pay or turnover figure for a department of four people shows "fewer than five".
14. **Segregation:** a user who prepared a change cannot approve it; nobody approves a change to their own pay.
15. **Ending employment:** `end_employment` closes assignment, contract, period and reminders, sets *left*, publishes `hr.employee.left` once (rerun does nothing); assets and tasks react; a rehire reuses the number and starts a new period.
16. **Immutability:** an approved term, pay line or assignment cannot be updated or deleted directly; a reversal change restores the earlier values as new dated rows.
17. **Headcount control:** over-plan assignment warns or blocks as the setting says; a position with active assignments cannot be closed.
18. **Identity change:** changing an identity number needs a second user; the old and new numbers are visible only with the identity right.
19. **RLS:** company B cannot read or write company A's employees, contracts, documents or pay, through the API or directly with its own token; the manager and own scopes return exactly the expected rows.
20. **Upload:** a dry run reports row errors in the user's language; the real run is idempotent.

## 11. Decisions taken (owner, accepted in full, ADR-0013)

The owner accepted all six recommendations in full (24 Dec 2026). Each is built into the rules above.

1. **Who sees identity numbers and pay.** *Accepted:* three separate permissions (`hr.employee.view_identity`, `hr.salary.view`, `hr.health.view`), held by HR officer (identity), HR manager and payroll officer (identity and pay as needed), the employee (their own), and the finance manager (packages only, no identity). The company administrator holds none of them by default, which changes ADR-0008's interim rule that the administrator holds the HR role until this module exists: department structure moves to the HR manager role in phase 07. A department manager sees a reduced card of their team without pay or numbers. The alternative lets the administrator and every manager read pay, which exposes salaries to people who do not need them.
2. **One employee across rehires.** *Accepted:* one employee record per person and company with several employment periods; the number and history stay and each period has its own contract and approval. The alternative creates a new employee on each return, which splits the history and breaks service-length rules that leave and end-of-service depend on.
3. **Headcount control.** *Accepted:* positions carry planned headcount by date and the company chooses *warn* (default) or *block* when an assignment would exceed it. A warning needs a reason and shows in workforce planning (#97). The alternative blocks always, which stops urgent hires; or ignores headcount, which makes the plan decorative.
4. **Staff working for another company in the group (secondment).** *Accepted:* the employee stays in the employing company; the host company sees a limited assignment record (name, position, dates, department, no pay or documents) and the employing company recharges the cost through an intercompany invoice entered by finance. Automatic recharge from payroll can be added with payroll (#89). The alternative employs the person in both companies, which duplicates contracts, documents and pay lines.
5. **Document renewal cost and reminders.** *Accepted:* reminders go to the employee, HR and the manager (type and date only), a renewal task goes to HR, the company pays the permit and passport-related government fees by default, a fine for a late renewal is recorded with its reason and charged as the company decides, and each rule is dated configuration per document type with a source, confirmed by the legal adviser. Algonova's seeded values are marked *to confirm*. The alternative leaves renewal to the employee, which lets permits lapse unseen.
6. **Health data and disciplinary records.** *Accepted:* the employee record holds no health data; required medical certificates are health-restricted attachments with status only, and they never feed ratings or any score (the rule of ADR-0008 for #92). Warning letters and penalties are not in the catalogue; keep them out of this phase and, if wanted, add them as a short module with the same restricted view (HR manager and the employee) after payroll. The alternative stores them now in the employee card, which spreads sensitive data before its permission design is settled.
