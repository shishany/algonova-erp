# Audit and change history — التدقيق وسجل التغييرات

| | |
| --- | --- |
| **Layer** | Core service (`core/kernel` writes, `audit` schema stores) |
| **Phase** | 02 (command log, change history, access log); 03 (history timeline, change requests, seal) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005) |
| **Replaces in architecture** | The kernel row of §4 and principle 4 ("every change is audited field by field") point here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0005) |

## 1. Purpose and scope

Nothing in Algonova ERP happens without a trace. For any record, anyone with the right can see:
- who created it
- every change, field by field, with the old and new value
- the command that caused each change, and on whose behalf
- the approval behind a change to a locked field

Separately, the platform keeps who signed in, exported, printed or viewed sensitive data. The trail is append-only and tamper-evident.

**In scope**
- **Command log:** every write.
- **Change history:** every field change of every record.
- **Change requests** for locked fields.
- **Access log:** sign-in, export, print, sensitive view, support access, API calls.
- **Configuration history:** screens, workflows, roles, series. These are versioned in their own services; this service links them into one view.
- The history timeline on every record, the audit explorer, retention, and the daily seal.

**Out of scope**
- Workflow action history: kept by the workflow engine (`workflow_action_log`) and shown in the same timeline.
- Ledger postings: finance. This service records who caused them.
- Comments and notes: collaboration. Shown in the timeline, stored there.

**Depends on:** the kernel (commands), identity.

**Used by:** every module, automatically, through the standard-columns helper.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/audit-and-history.md`).

## 3. Concepts

```mermaid
flowchart LR
  C[Command<br/>e.g. sales.order.update] --> CL[Command log<br/>who, for whom, channel, result]
  C --> W[Write to module table]
  W -- trigger --> CH[Change history<br/>changed fields old → new]
  CH --> CL
  CR[Change request<br/>for a locked field] --> C
  A[Sign-in, export, print,<br/>sensitive view] --> AL[Access log]
  CL & CH & AL --> S[Daily seal<br/>hash per company]
```

- **Command log entry:** one per command:
  - the command name and company
  - the user, the principal (when an agent or a substitute acts) and the channel (web, mobile, API, email link, WhatsApp, import, job)
  - the idempotency key and a hash of the payload
  - the result (done, rejected with reason, failed) and the duration
  - the request id
- **Change:** one per record per command. It holds:
  - the table and the record id
  - the operation (created, changed, deactivated, reactivated, status changed)
  - the changed fields as `{field: [old, new]}`, including custom fields
  - the command log entry, and the change request if there is one

  A creation stores the initial values.
- **Change request:** a request to change a locked-once-filled field. It holds the record, the field, the old and new value and a reason, and it runs through the workflow scenario "Change request". When it is approved, the platform applies the change through a command, and the history row points to the request.
- **Access log entry:** an event that changes nothing but matters: sign-in and sign-out, failed sign-in, two-factor challenge, export (entity, filter, row count), print (document, template), sensitive view (record, fields), support-access actions, API calls.

## 4. Business processes

### 4.1 Every write is recorded

1. The kernel opens the command log entry when a command starts and closes it with the result.
2. The command sets the entry's id in the transaction (`set_config('audit.command_id', …, true)`). The audit trigger on every table reads it.
3. The trigger compares old and new rows and writes one change row with only the fields that changed. If nothing changed, nothing is written. Technical columns (`updated_at`, `version`) are not listed as changes.
4. A write that does not come through a command (a migration, or a server-side administration script) is still captured, with the session's role and `command = null`. These rows are flagged in the explorer.
5. A rejected command writes its log entry with the reason, and no change rows.

### 4.2 Changing a locked field

1. The user opens "Request change" on the locked field, enters the new value and a reason, and can attach evidence.
2. The request goes through the "Change request" workflow (by default, the process owner approves).
3. On approval, the platform applies the change as a command that carries the request id. The history shows old → new, "approved through change request CR-…", and who approved it.
4. On rejection, the record is unchanged and the request stays in history.

### 4.3 Reading the history

- **History tab** on every object page shows one timeline:
  - creation and field changes (old → new, in the reader's language, with labels from the screen definition)
  - status changes
  - workflow actions
  - comments and attachments
  - prints and exports of this record

  It can be filtered by field, person or period, and two moments can be compared.
- **Field rights apply to history.** A reader who may not see a field does not see its old or new values in history either. The entry shows "a restricted field changed".
- **Audit explorer** (for auditors and administrators): search across the company by user, entity, command, period or channel, with export. Exporting from the explorer is itself logged.

### 4.4 Daily seal

1. Each night, for each company, a job computes a hash over the day's command log, change and access rows, chained to the previous day's seal.
2. The seal is stored, and it can be exported for an auditor.
3. A verification run recomputes the chain and reports any day whose rows no longer match. This would show tampering, even by someone with database access.

## 5. Data model (`audit` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **command_log** | id, company, command, user, principal, agent, channel, request_id, idempotency_key, payload_hash, result, reason, started_at, duration_ms | Partitioned by month |
| **change** | id, company, command_log, table_name, record_id, operation, changed (jsonb), change_request, at, db_role | Partitioned by month; indexed on (company, table, record, at) |
| **change_request** | company, entity, record, field, old_value, new_value, reason, status, workflow_instance, applied_change | Company data with standard columns |
| **access_log** | id, company, user, kind (sign_in, sign_in_failed, two_factor, sign_out, export, print, sensitive_view, support_action, api_call), target entity and record, detail (jsonb), ip, user_agent, at | Partitioned by month |
| **daily_seal** | company, day, row_counts, hash, previous_hash, computed_at | One per company per day |
| **retention_rule** | record class, keep_years, source_ref | Dated configuration |

**Append-only:**
- Application roles may only insert, through security-definer functions. No role has update or delete grants on `command_log`, `change`, `access_log` or `daily_seal`.
- RLS on `company_id` limits reading to users with the audit permission. The history tab reads through a function that applies the reader's field rights.

## 6. Rules

1. Every table created with the standard-columns helper has the audit trigger. A guard test fails the build if one does not.
2. Audit rows are never updated or deleted by the application. Retention (rule 5) is the only removal, and only by a logged, approved job.
3. Old and new values of fields classified *sensitive* are stored, but only readers with that field right can see them.
4. Personal data in audit rows follows the Personal Data Protection Law. When a person's data must be erased, their personal fields in history are **pseudonymised** (replaced by a reference) by a logged command. Financial and legal records are kept.
5. **Retention** is dated configuration per record class:
   - financial and tax records: at least 10 years
   - other business records: 5 years
   - access logs: 2 years

   These are defaults to confirm with Algonova's legal adviser. Partitions older than their retention are archived to cold storage before removal.
6. Clocks: audit times are `timestamptz` (UTC in storage, Riyadh in display).

## 7. Events

- `audit.change_request.submitted`, `.approved`, `.rejected`
- `audit.seal.verified`, `audit.seal.mismatch` (alerts the platform owner and the company administrator)
- `audit.export.done`

## 8. Screens and authority

**Screens**
- History tab on every object page.
- Change requests (worklist and per record).
- Audit explorer.
- Access log.
- Seal status and verification.
- Retention rules.

**Who may see what**

| Role | May see |
| --- | --- |
| Any user | History of records they can open, within their field rights |
| Auditor (read-only role) | The audit explorer and access log of their company |
| Company administrator | As auditor, plus retention rules and seal status |
| Platform owner | Seal verification across companies; no business data without a support grant |

## 9. Migration

- Imported records get one "created by import" change, with the source and the import batch.
- History from earlier systems is not replayed into the change table. Where it matters, it is attached to the record as a read-only file.

## 10. Acceptance checks

**Phase 02**
1. A create, an update and a deactivation through a command each leave one command log entry and one change row with exactly the changed fields.
2. A rejected command leaves a log entry with the reason and no change rows.
3. No application role can update or delete audit rows. The test tries it and fails.
4. Sign-in, failed sign-in and export appear in the access log.
5. RLS: company B cannot read company A's audit rows.

**Phase 03**
6. A locked field changes only through an approved change request, and the history shows the request.
7. A reader without the right to a sensitive field sees "a restricted field changed" and no values.
8. Altering one audit row directly in the database makes the seal verification report a mismatch for that day.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Retention defaults:** 10 years for financial and tax records, 5 for other business records, 2 for access logs (recommended; confirm with the legal adviser).
2. **Sensitive views:** log the view of every field classified *sensitive*, not of every record (recommended; it keeps the log useful and small).
3. **Daily seal:** included from phase 03 (recommended). It is cheap and gives tamper evidence without a paid service.
