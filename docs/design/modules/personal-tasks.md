# Personal tasks — مهامي

| | |
| --- | --- |
| **Group** | Productivity (`docs/module-catalogue.csv` #125, the tasks part; the daily overview is `daily-overview.md`) |
| **Schema** | `tasks` |
| **Phase** | 04 (tasks for oneself and others, links to any record, repeats, reminders, shared tasks); project tasks extend it in 08 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0009) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0009) |

## 1. Purpose and scope

Everyone keeps a list of things to do: a call to make, a document to renew, a report to send every Thursday. Some are private, some are about a record (a client, a job, an agreement), some are given to a colleague. This module gives every staff user one task list with due dates, priorities, repeats and reminders, linked to any record they can open, and is the one task record that other modules use when they create a task for a person (a renewal task, a job task, a certificate to renew).

**In scope**
- Tasks: title, notes, due date and optional time, priority, status, owner (assignee), creator.
- Private tasks (only the owner) and shared tasks (everyone who can open the linked record, or a named team).
- Links to any record through the core's record reference (party, deal, agreement, request, job, project, legal document, expense, and any later entity), and to a business line.
- Tasks given to someone else, with acceptance, and the creator following them.
- Repeats: daily, working days, weekly on chosen days, monthly on a day or the last day, every N days.
- Reminders at a date and time; due and overdue notices; the tasks part of the 07:00 digest.
- Tasks created by modules through a command (renewal, job, certificate, follow-up), shown on the record and in the owner's list.
- Quick add from the daily overview and the mobile app.

**Out of scope**
- Approval tasks of the workflow engine: they live in the approvals inbox (`workflow-engine.md`); the daily overview shows both side by side.
- Project plans, milestones, boards and timelines: the project module (phase 08) extends tasks with a project, milestone and dependencies.
- Notes with reminders on a record: collaboration (`collaboration.md` §4.3). A note is text about the record; a task is something a person must do.
- CRM activities (calls, meetings): `crm.md`. A CRM follow-up is an activity; it shows on the daily overview through its own items.
- Time recording: requests and jobs (phase 04) and timesheets (phase 08).

**Depends on:** the core (commands, record references, security and row scopes, notifications, collaboration, the job service), `organisation.md` (working calendar, business lines, managers), `parties.md`.

**Used by:** the daily overview, requests and jobs (job tasks), company legal documents (renewal tasks), Conformity Advisory (certificate renewal tasks), agreements (renewal follow-up), the project module (08), the mobile app.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Task | مهمة | One thing a person must do, with a due date |
| Owner | المسؤول عن المهمة | The person who must do it (the assignee) |
| Creator | منشئ المهمة | The person or module that created it |
| Private task | مهمة خاصة | Readable only by its owner |
| Shared task | مهمة مشتركة | Readable by everyone who can open its linked record, or by a named team |
| Linked record | السجل المرتبط | The client, job, agreement or other record the task is about |
| Repeat | التكرار | The rule that creates the next task when one is done or its date passes |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/personal-tasks.md`).

## 3. Business processes

```mermaid
flowchart LR
  Q[Quick add<br/>or form] --> T[Task: to do]
  M[Module command<br/>renewal, job, certificate] --> T
  G[Given to a colleague] --> AC{Accept?}
  AC -- accept --> T
  AC -- decline with reason --> BK[Back to creator]
  T --> IP[In progress]
  T --> DN[Done]
  IP --> DN
  T --> CN[Cancelled]
  DN -- repeat --> NX[Next task<br/>created once]
```

### 3.1 Creating a task

1. Any staff user creates a task for themselves: title (required), notes, due date and optional time (Riyadh time unless the branch has another time zone), priority (high, normal, low), linked record (optional), business line (optional, taken from the linked record when it has one), visibility (private by default), repeat and reminder.
2. **Quick add** takes a title and an optional priority and creates a task due today.
3. A link is checked against the creator's rights: a person can only link a record they can open.
4. A module creates a task through `tasks.task.create` with the record as link, the owner, the due date and a **source** (for example `legaldocs.renewal`); a module task is shared on its record and cannot be made private.

### 3.2 Giving a task to someone else

1. A user may give a task to a person they manage (team, `organisation.md` tree), to a member of a business line they administer, or to anyone who can open the linked record.
2. The new owner is notified and accepts or declines with a reason; until accepted it shows as *offered* in their list. A declined task returns to its creator.
3. The creator follows the task (collaboration) and is told when it is done, declined or overdue. Only the owner changes the status; the creator can change the due date and the owner, and can cancel it.
4. A task given to someone else is never private: it is visible to its owner and creator, plus the readers of its linked record if shared.

### 3.3 Working on tasks

1. Statuses: **to do**, **in progress**, **done**, **cancelled**. Done records the done date (Riyadh). A done task can be reopened by its owner within 30 days (dated configuration); later, a new task is created.
2. The owner can postpone (change the due date); each postponement is counted, and the daily overview shows tasks postponed three times or more.
3. Tasks are never deleted: *remove* cancels the task and hides it from lists.

### 3.4 Repeats

1. Rules: daily; working days (from the company's working calendar, `organisation.md` §3.7, holidays excluded); weekly on chosen days; monthly on a day (clamped to the month's end) or on the last working day; every N days.
2. When a repeating task is done, the next one is created at once with the next due date from the rule. When its due date passes undone, the next one is still created on its own date, so a routine is not lost; the missed task stays overdue.
3. Each task of a series knows its series and its number; the next task is created once (unique series + number). An end date or count ends the series. Editing *this and future tasks* changes the series' rule from that task on.

### 3.5 Reminders and notices

1. A reminder at a chosen date and time goes to the owner through the notifications service (in-app and push; email by preference).
2. Due tomorrow and overdue notices are sent once per task and due date.
3. The 07:00 digest (`notifications.md` §4.3) lists the owner's tasks due today and overdue through the day items of `daily-overview.md`.

## 4. Data model (`tasks` schema)

All tables are company data with the standard columns.

| Object | Key fields | Notes |
| --- | --- | --- |
| **task** | title, notes, owner (→ app user), creator (→ app user or module), source (module key or empty), due_on, due_time, priority, status (offered, to_do, in_progress, done, cancelled), done_on, decline_reason, visibility (private, record, team), team (→ department or business line, when visibility is team), linked_entity, linked_record_id, business_line, series (→ series), series_no, postponed_count | Private tasks have no link to a team; module tasks are never private |
| **series** | owner, rule (daily, working_days, weekly, monthly_day, monthly_last_working_day, every_n_days), days (weekly), day_of_month, every_n, starts_on, ends_on, max_count, template (title, notes, priority, link, visibility) | One per repeating task |
| **reminder** | task, remind_at, state (pending, sent, cancelled) | |

## 5. Rules and calculations

1. **Private means private.** A private task is readable only by its owner: no company administrator, auditor, support access or business-line admin can read it, through the API, exports, search or the audit trail. Its audit history is readable by the owner only. When the owner's membership ends, their private tasks are deactivated with it.
2. **Shared on a record** means readable by everyone who can open the linked record, at the time of reading; losing access to the record hides the task.
3. **Only the owner** changes status; the creator may change the due date and the owner, or cancel. Module tasks can be closed by their module (for example when a renewal is recorded).
4. **Next due date** follows the repeat rule from the task's due date (or today when it had none); working days come from `org.working_days`.
5. **Overdue** = not done or cancelled, and due date before today (Riyadh); or due today with a due time already past.
6. **Dates** between 1 Jan 2000 and 31 Dec 2100, as the platform's date rule.
7. **A link must stay readable** for its creator when created; a later loss of access does not change the task's owner.

## 6. Approvals and events

No workflow scenario is delivered: tasks are personal work, not documents. A company may add one for tasks given across departments.

**Events published:** `tasks.task.created` (with source), `.offered`, `.accepted`, `.declined`, `.status_changed`, `.done`, `.overdue`, `.postponed`, `tasks.series.ended`.

**Listens to:** `security.membership.ended` (deactivate private tasks; reassign shared ones to the manager), record deactivation events (cancel module tasks of a closed record), `masterdata.party.merged` (re-point links).

## 7. Screens, reports and KPIs

**Screens**
- **My tasks** worklist: groups overdue, today, this week, later, no date; filters by priority, link type, business line, source; quick add; bulk *done* and *postpone*.
- **Given by me**: tasks I gave to others, with status.
- **Task** panel (side panel, no full page): all fields, link, series, reminders, comments.
- **Tasks** tab on every object page that can be linked: the record's shared tasks and module tasks, with *add task*.
- **Team tasks** for managers: overdue and offered tasks of their team, shared and module tasks only.

**KPIs**

| KPI | Formula |
| --- | --- |
| Overdue tasks | Open tasks past due, per owner (shared and module tasks only for team views) |
| Done on time | Tasks done on or before their due date ÷ tasks done, in the period |
| Often postponed | Open tasks postponed three times or more |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Any staff user | Own tasks: create, change, give to others within §3.2; read shared tasks of records they can open |
| Manager | Read and give tasks within their team; never private tasks |
| Business line admin | Give tasks to members of their line; read shared tasks of their line |
| Portal user | No tasks in phase 04 |

**Row scope:** *Own* for private tasks (cannot be widened), the linked record's scope for shared tasks, *Team* for managers on shared and module tasks.

## 9. Data migration and import

**Upload template:** tasks (owner, title, due, priority, link type and number, visibility).

**Phase 04 migration (Algonova's current operations system):**
1. Personal tasks → `task` with their owner, visibility (private, or shared on the business line), links (job, client, project), status and done date; repeating ones → a series with the open task as its current one.
2. Tasks of jobs in each line → module tasks of the job (source `work.job`), shared on the job.
3. Certificate renewal assignments → module tasks of the certificate.
4. Private tasks are moved as they are and stay readable only by their owner; the migration report counts them but does not list their content.
5. Reconciliation: same count of open tasks per owner; same next due date for each repeating series.

## 10. Acceptance checks

1. A private task is not returned to its owner's manager, a company administrator, an auditor or a support grant, through the API, export, search or audit trail.
2. A task shared on a job is readable by a user who can open the job and disappears when that user loses access.
3. A task given to a colleague is *offered* until accepted; declining returns it with the reason to the creator.
4. A weekly task on Sunday and Wednesday, done on Sunday, creates the next on Wednesday once; left undone past Wednesday, the following Sunday task is still created.
5. A working-days task skips Friday, Saturday and a confirmed holiday from the company's calendar.
6. A monthly task on day 31 falls on 30 April and 28 or 29 February.
7. A renewal task created by company legal documents is closed when the renewal is recorded.
8. RLS: company B cannot read company A's tasks, series or reminders.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **One task record for every module:** personal tasks, job tasks, renewal tasks and certificate tasks are all `tasks.task`, linked to their record and created by command (recommended). This replaces the separate job task table in `requests-and-jobs.md` §4 (`job_task`), which a later record would amend; everyone then has one list and one set of reminders. The alternative keeps a task table per module and merges them only on the daily overview.
2. **Private tasks without any bypass:** a private task is readable only by its owner, with no administrator, auditor or support access; module tasks and tasks given to others can never be private (recommended). This keeps today's rule; if accepted, the next decision record adds it to support access in `security-and-roles.md` §4.5 as a stated exception.
3. **Repeats follow the company's working calendar and do not wait for completion:** working days come from the working calendar (holidays excluded), and the next task is created when one is done or when its date passes undone (recommended). Today working days are fixed to Sunday–Thursday and a missed task stops the series.
