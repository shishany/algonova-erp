# Workflow engine — محرك سير العمل

| | |
| --- | --- |
| **Layer** | Core service (`core/workflow`) |
| **Phase** | 03 (Engine) |
| **Status** | Draft for owner review (pilot specification of the design book) |
| **Replaces in architecture** | §6 "The workflow engine" becomes a summary pointing here |

## 1. Purpose and scope

One engine runs every approval and routed task in Algonova ERP: purchase requests, invoices, leave, payments, journal entries, contract changes, and the workflows themselves. People change workflows without a developer, but only within their authority. No module builds its own approvals.

**In scope**
- Defining workflows per document type: start conditions, steps, recipients, branches, editable fields, deadlines and exception handling.
- Running workflows, and the actions people take on them.
- The inbox: web, mobile, email and WhatsApp.
- Delegation and substitution.
- The visual designer and simulation.
- Governance of workflow changes.
- Monitoring and analytics.
- The 202-workflow parity test.

**Out of scope:** long-running business processes that are not approvals (project plans and the like); these use their modules' own statuses. Robotic automation without a person in the loop beyond the "Action" step.

**Depends on:**
- identity (users, roles, positions, manager chain)
- metadata (screens, fields and the document types that offer a scenario)
- notify
- the kernel (commands, events, audit)
- numbering (workflow IDs)

**Used by:** every module that has documents.

## 2. Where each part came from

The full rows are in `../harvest-matrix.csv` (WF-01 to WF-25). In short:

| Capability | Triosuite | SAP S/4HANA | ERP4 | Algonova repos | **Decision** | **What we improved** |
| --- | --- | --- | --- | --- | --- | --- |
| Workflow per document type and start conditions | Per screen; start condition written in SQL | Scenario per document type; OR-of-AND conditions | Approval rules per document kind with a minimum amount | Tracker: fixed change-request flow | **Improve** | The scenario offers only safe condition fields; a visual builder; no SQL |
| Several workflows, ordered, with fallback | One per screen and company | Order list plus automatic-release fallback | Rules ordered by step | — | **Adopt (SAP)** | — |
| Versions and validity | Edited in place, which affects running approvals | Validity dates; scenario versions and upgrade | Approval bound to the plan hash | — | **Improve** | Immutable versions; running instances stay pinned to their version |
| Step types | Approval 369, Condition 63, Run procedure 81, Notification 4 | Typed steps | Sequential steps | — | **Adapt** | Adds Wait, Parallel group and Sub-workflow; "Action" runs a typed command, not SQL |
| Recipients | User 219, user query 240, general 57; manager; position | User, role, team and responsibility rules | Approver or owner | Tracker roles | **Improve** | Typed resolvers, previewed before publishing |
| Branching | Yes/no next step (322 steps) | Step skip conditions | — | — | **Adopt both** | — |
| Amount thresholds | Inside SQL | Per currency on the same step | Converted at the latest rate; a missing rate takes the strictest path | Native-currency rule | **Improve** | Threshold per currency as data, plus ERP4's strictest-path safety |
| Editable fields per step | 107 steps | Field control by status | — | Fill-once fields | **Adopt** | — |
| Actions | Approve, reject, return, pass, recall, swap, delegate, revoke, reverse | Claim, release, forward, decide with reasons, resubmit, substitute | Approve, reject | — | **Adopt + extend** | Triosuite's nine plus SAP's inbox actions plus "request information" |
| Outcome handling and events | Event procedures | Result per outcome | Posting only after approval | Event outbox | **Improve** | Configurable result per outcome; typed events |
| SLA and escalation | 8 SLAs | Deadline actions | Approval expiry | Reminders | **Adopt + extend** | Business-day calendar; computed deadlines |
| Cross workflows | 17; waits | Sub-scenarios | — | — | **Adopt** | — |
| Ad-hoc workflow on one document | — | Yes | — | — | **Adopt (SAP)** | — |
| Simulation | — | Simulate on a document | Dry run before apply | — | **Improve** | Path, recipients and deadlines for any chosen record |
| Pre-delivered templates | — | Read-only, copyable | — | — | **Adopt (SAP)** | — |
| Who may change workflows | Admin only | One configuration role | Changeset approval bound to hash, with expiry | Change requests | **Improve** | Authority by role and process; the change itself is approved |
| Segregation of duties | Lock on 9 screens | Exclude restricted agents | Nobody approves their own document | — | **Improve** | On by default everywhere; exceptions logged |
| AI agents | — | — | Never auto-approved | — | **Adopt (ERP4)** | — |
| Inbox, delegation, designer, monitoring | Inbox, delegation, designer | Inbox, substitution, admin monitor | Queue | Executive Intelligence KPIs | **Improve** | One inbox across channels; analytics in dashboards |
| Parity test | 202 workflows | — | — | — | **New** | — |

*25 capabilities:*
- *Adopted (as is or extended): 10*
- *Adapted: 2*
- *Improved: 11*
- *New: 1*
- *Left out: 1 (raw SQL in conditions, recipients and actions)*

## 3. Concepts

```mermaid
flowchart LR
  S[Scenario<br/>per document type] --> V[Scenario version<br/>fields, step templates, events]
  S --> W1[Workflow A v3<br/>valid 2026]
  S --> W2[Workflow B v1]
  S --> F[Fallback workflow]
  W1 --> I1[Instance<br/>pinned to A v3]
  I1 --> T[Tasks in inboxes]
```

- **Scenario:** one per document type, declared by the module that owns it, for example "Purchase order", "Leave request" or "Journal entry". The module declares:
  - the **condition fields** a workflow may test, such as amount, company, department, purchasing group, cost centre, document type and requester
  - the **recipient rules** it supports
  - the **editable fields**, the **actions** (commands) a step may run, and the **events** it emits
  - its **pre-delivered workflows**

  Scenarios are versioned with the module's code.
- **Workflow definition:** a company's workflow for a scenario. It holds an order number, start conditions, steps, validity from and to, and a status (draft, in review, active, inactive). It is stored as JSON in the company layer, and every published change creates a new immutable version.
- **Workflow instance:** one running approval for one document, pinned to the definition version it started with. It holds the current step(s), tasks, a history and the outcome.
- **Task:** one inbox item: a step × a recipient (or a candidate group).

## 4. Business processes

### 4.1 A document goes through approval

```mermaid
flowchart TD
  A[User submits document] --> B{Find first active workflow<br/>in order whose start<br/>conditions match}
  B -- none --> FB[Fallback workflow<br/>auto-approve or default chain]
  B -- found --> C[Create instance pinned to version]
  C --> D[Next step]
  D --> E{Step type}
  E -- Condition --> D
  E -- Approval --> G[Resolve recipients → tasks in inbox]
  G --> H{Decision}
  H -- Approve --> D
  H -- Reject --> R[Outcome: rejected → configured result]
  H -- Return --> RT[Back to beginning / previous / chosen step]
  E -- Action --> X[Run module command] --> D
  E -- Notification --> N[Send] --> D
  D -- no more steps --> Z[Final approval → events, e.g. post document]
```

1. **Submit.** The module calls `workflow.submit(scenario, documentId)` as part of its own submit command.
2. **Choose the workflow.** Active workflows for the company and scenario are checked in their order, within their validity dates. The first one whose start conditions match is used. If none matches, the fallback is used.
3. **Run the steps.**
   - A step whose step condition is false is skipped.
   - **Condition** steps branch yes or no.
   - **Approval** steps create tasks.
   - **Action** steps call a command the scenario offers (create a document, set a field, post).
   - **Notification** steps send a message.
   - **Wait** steps hold until another document's workflow ends or a date arrives.
   - A **parallel group** runs several approval steps at once. It finishes when all of them complete, when any one does, or when a set number (N) do.
   - A **sub-workflow** starts another scenario's workflow and can wait for it.
4. **Finish.** The final step completes the instance, and the outcome event fires (`approved`, `rejected`, `cancelled`). The module reacts with its own commands, for example posting the journal or releasing the purchase order.
5. **Document lock.** While an instance runs, the document is locked except for the fields the current step makes editable.

### 4.2 Actions people take

| Action | Who | Effect |
| --- | --- | --- |
| Approve | Task recipient | Step done; move on. Bulk approve from the inbox |
| Reject | Recipient, if the step allows | Outcome rejected; a reason is required |
| Return | Recipient, if the step allows | Back to the beginning, previous step or a chosen step, per the step's return rule; note required |
| Request information | Recipient | Task pauses; the requester answers in a thread; the task resumes |
| Pass (forward) | Recipient, if the step allows | Task goes to another person; the history records who passed it |
| Claim / release | Member of a candidate group | Takes the task off or back to the group |
| Resubmit (snooze) | Recipient | Hides the task until a date |
| Recall | Requester, before the first decision | Instance cancelled; document back to draft |
| Swap | User allowed on the scenario | Reassigns a pending task to someone else |
| Delegate | Any user (their own) or an admin | Tasks go to a deputy for a period ("on behalf of") |
| Revoke | User allowed on the scenario | Cancels an approval already given; the step returns to pending |
| Reverse | User allowed on the scenario | Undoes a completed approval and its effects by reversing commands, never by deleting |
| Add ad-hoc step | Recipient or requester, within authority | Adds an approver or step to this document only |

Every action is a command: validated, permission-checked, idempotent and audited, with comment and attachments.

### 4.3 Changing a workflow (governance)

1. A user with authority over the scenario (see §8) creates a draft, either by copying a pre-delivered template or an existing version.
2. The designer validates it: every path ends, recipients resolve, conditions use only scenario fields, and no step is left with nobody to act.
3. **Simulation:** the user chooses real records. The designer shows which workflow would run, every step, the people who would receive tasks, and the deadlines.
4. **Submit for approval.** A workflow change is itself a document of the scenario "Workflow change". The approval is bound to the definition's hash and expires after a set time; any later edit needs a new approval (from ERP4).
5. **Publish.** The new version applies to new instances only. Running instances finish on their version. An optional **upgrade** moves running instances that are at compatible steps.
6. Guard rails set by the platform owner (for example "payments above 100,000 SAR must have a finance-director step") cannot be removed by anyone below.

## 5. Data model (`workflow` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **scenario** | code, module, name_en/ar, version, condition_fields (json), recipient_rules (json), editable_fields (json), actions (json), events (json) | Declared by modules in code and synced at deploy; read-only to companies |
| **workflow_definition** | scenario, name_en/ar, order_no, status, valid_from/to, is_predelivered, is_read_only, current_version | One per company workflow |
| **workflow_version** | definition, version_no, definition_json, hash, published_at/by, approved_by, approval_expires_at | Immutable after publishing |
| **workflow_instance** | scenario, document_type, document_id, version, status (running, approved, rejected, cancelled, reversed), started_at/by, ended_at | Pinned to its version |
| **workflow_step_run** | instance, step_key, status, started_at, due_at, completed_at, outcome | One row per step entered |
| **workflow_task** | step_run, assignee_user, candidate_group, status (open, claimed, done, cancelled), due_at, snoozed_until, on_behalf_of | Inbox item |
| **workflow_action_log** | instance, task, action, by, on_behalf_of, comment, attachments, from_step, to_step, at | Permanent audit |
| **substitution** | user, deputy, from/to, scenarios (all or list), kind (planned, unplanned) | Delegation |
| **team** / **team_member** / **responsibility_rule** | team type, members with function, rule: attribute → team (e.g. purchasing group 202 → team X) | SAP-style team-based recipients |
| **sla_policy** | per step: deadline (fixed or formula), calendar, actions (remind, escalate to, reassign, auto-action) | |
| **guard_rail** | scenario, rule, set by the platform owner | Cannot be removed by companies |

All tables carry the standard columns and RLS on `company_id`. Scenarios are global, while definitions and instances belong to a company.

**Definition JSON (shape):**
```json
{
  "start": { "any": [ { "all": [ { "field": "purchasingGroup", "op": "in", "value": ["202","204"] } ] } ] },
  "steps": [
    { "key": "s1", "type": "approval", "name": {"en":"Manager release","ar":"اعتماد المدير"},
      "recipients": [ { "rule": "managerOf", "of": "requester" } ],
      "completion": "single", "optional": false, "excludeRequester": true,
      "editableFields": ["deliveryDate"], "return": "previous",
      "allow": ["reject","return","pass","requestInfo"],
      "sla": { "hours": 24, "calendar": "SA", "then": [ { "remind": true }, { "after": 48, "escalate": "managerOf(assignee)" } ] },
      "onReject": "cancel" },
    { "key": "s2", "type": "approval", "when": { "any": [ { "field": "netAmount", "currency": "SAR", "op": ">", "value": "100000" },
                                                          { "field": "netAmount", "currency": "USD", "op": ">", "value": "27000" } ] },
      "recipients": [ { "rule": "role", "role": "ceo" } ], "final": true }
  ]
}
```
Amounts are strings (exact decimals). Each condition names its own currency. If a document's currency matches no threshold and no dated rate exists, the step **applies**, the stricter path.

## 6. Rules

1. Conditions, recipient rules and actions use only what the scenario declares. There is no SQL anywhere.
2. **Self-approval is blocked by default.** The requester and the document's creator never receive their own task. Exceptions are a company setting per scenario, logged on every use.
3. **AI agents may submit and prepare, never approve.** An approval step always needs a person unless the company explicitly allows a named agent on a named scenario.
4. **Recipient resolution:**
   - If a rule resolves to nobody, the task goes to the scenario's fallback group and the admin is alerted. A step is never left with nobody to act.
   - If a rule resolves to the requester, the next rule applies.
5. **Business days:** SLA deadlines count working days on the company calendar (Saudi weekend, public holidays).
6. **Instance–document link:** an instance can only end by an action, a recall, a cancellation from the module, or reversal. The document cannot be deleted while it runs (and documents are never deleted anyway).
7. **History:** history is permanent. Every task view (first seen), action, note, attachment and reassignment is kept.

## 7. Events, inbox and channels

- **Events published:**
  - `workflow.started`
  - `workflow.step.entered`
  - `workflow.task.created`
  - `workflow.approved` (final), `workflow.rejected`, `workflow.returned`, `workflow.recalled`, `workflow.revoked`, `workflow.reversed`
  - `workflow.sla.breached`

  Modules subscribe to these to post, release or reopen documents.
- **Inbox:**
  - "My tasks" with counts by scenario, plus team tasks for managers and substitution status.
  - Filters, bulk approve, and decision reasons (lists set per scenario).
  - A preview of the document with its editable fields.
- **Channels:** web, mobile (push), email with one-tap approve or reject links, and WhatsApp messages with buttons. Every channel goes through the same command with the same checks. One-tap links are single-use, expire, and require a signed-in session for amounts above a company threshold.

## 8. Screens and authority

**Screens**
- Inbox.
- Document approval panel: timeline, current step, actions.
- Manage workflows: list per scenario with order, validity and status; copy; deactivate.
- Designer: a canvas, a form view and a simulation tab.
- Teams and responsibilities.
- Substitutions.
- Admin monitor: stuck, failed, overdue and orphaned instances, with retry and reassign.
- Analytics: average time per step and approver, bottlenecks, SLA breaches, approval rate. Feeds the Executive Intelligence KPI engine.

**Who may change what**

| Role | May change |
| --- | --- |
| Platform owner (Algonova) | Everything, including scenarios, pre-delivered templates and guard rails |
| Company administrator | All workflows of their company within the guard rails |
| Process owner (e.g. finance or HR manager) | Workflows of the scenarios their role owns: approvers, limits, steps, SLAs, notifications |
| Department manager | Their own delegations; approvers inside their department where the process owner allows it |
| Any user | Their own substitution; ad-hoc steps on documents they act on, if the scenario allows |

## 9. Migration and parity

- **Import tool for Triosuite workflows** (`reference/triosuite/workflows.json`):
  - steps map to the new step types
  - SQL user queries map to typed recipient rules, or are flagged for manual mapping
  - event procedures map to scenario events
  - settings (allow revoke, reverse, swap; created-user lock) map to step and scenario options
- **Parity test:** all 202 workflows (519 steps, 17 cross workflows, 8 SLAs, 68 notifications) are loaded as fixtures. Each must be expressible, and must run along the same path on generated sample documents. The report lists any workflow needing a manual mapping, with the reason.
- **Tracker change requests** move onto the "Change request" scenario.

## 10. Acceptance checks for phase 03

1. A sample scenario ("Purchase request") with two company workflows plus the fallback:
   - the start conditions choose correctly
   - validity dates are respected
   - a running instance stays on its old version after a new version is published
2. Every action in §4.2 works through the API and is audited. Self-approval is blocked, and AI-agent approval is blocked.
3. Thresholds in several currencies, including the "missing rate takes the stricter path" case.
4. An SLA reminder and an escalation fire on business days.
5. Simulation on a real record matches the real run.
6. A workflow change needs approval. Editing after approval invalidates it.
7. The RLS test passes: company B cannot see company A's definitions, instances or tasks.
8. The Triosuite parity report runs. Target: 100% expressible, with a list of the workflows that need manual mapping.

## 11. Open questions for the owner

1. **One-tap approval by email or WhatsApp.**
   → Recommended: allow it up to a company-set amount; above that, open the app.
2. **Who gives a workflow change its approval by default.**
   → Recommended: the company administrator, plus the process owner for their own scenarios.
3. **Upgrading running instances when a workflow changes.**
   → Recommended: off by default. Allow it per change, only for instances at a compatible step.
