# Security and roles — الأمان والأدوار

| | |
| --- | --- |
| **Layer** | Core service (`core/identity`) |
| **Phase** | 02 (Kernel, identity and shell); field rights and segregation-of-duties checks complete in 03 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005); *Business lines* row scope added by ADR-0008 |
| **Replaces in architecture** | The identity row of §4 and principle 6 point here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0005) |

## 1. Purpose and scope

Identity decides who someone is, which companies they work in, and what they may see and do, down to the row and the field. Every check happens twice: in the command that performs the action, and again in the database through row-level security. A screen that hides a button is a convenience, never the protection.

**In scope**
- Sign-in, two-factor authentication, sessions and sign-in rules.
- Kinds of user: staff, portal, API client, AI agent.
- Memberships in companies and the current company.
- The permission catalogue, roles and delivered role templates.
- Row scope and field rights.
- Segregation of duties.
- Support access, API keys, and logging of security events.

**Out of scope**
- Approval authority and substitution for tasks: see `workflow-engine.md`.
- Screen layout: see `screen-engine.md`. Layouts never widen access.
- Audit storage: see `audit-and-history.md`.

**Depends on:** the kernel; `data-model-conventions.md` (companies, branches).

**Used by:** every command, query, screen and API call.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/security-and-roles.md`).

## 3. Concepts

```mermaid
flowchart LR
  U[User] --> M1[Membership<br/>company A]
  U --> M2[Membership<br/>company B]
  M1 --> R1[Role: Accountant]
  M1 --> R2[Role: Purchasing clerk]
  M1 --> S[Row scope<br/>branches: Riyadh]
  R1 --> P[Permissions<br/>from the catalogue]
  R1 --> F[Field rights<br/>hidden / read-only]
```

- **User:** one person or system identity. The kinds are:
  - *staff*: Algonova or client employees using the back office
  - *portal user*: a customer, vendor, employee or member, tied to one party or employee record
  - *API client*: an integration
  - *AI agent*: always acting on behalf of a named user
- **Membership:** a user's access to one company. It holds the user's roles there, a row scope, a status (active, suspended) and dates. A user with memberships in several companies chooses the **current company** in the shell. Writes always go to the current company.
- **Permission:** an entry in the global catalogue, named `module.object.action`, for example `sales.order.create`, `finance.journal.post` or `hr.salary.view`. Each has bilingual names and a *sensitive* flag. Code checks permissions, never role names.
- **Role:** a named set of permissions and field rights within a company. Algonova delivers **role templates** (Accountant, Sales representative, HR officer, Company administrator, and so on). Templates are read-only. A company copies a template and adjusts its copy.
- **Row scope:** which rows of an entity a membership may see and act on.
- **Field right:** for a role and a field, *hidden* or *read-only*. With no field right, the field is visible and editable as the screen allows.
- **Group permission (ADR-0010):** `consol.group.view` opens the Group context (all companies of a group together, `consolidation.md` §3.1); `consol.group.drill` adds drill to entries by account and period. It is held through a membership of the **parent** company, gives no membership in any other company, and is a *security-sensitive* grant: only the owner grants it, never a company administrator, and its grant, each use of the Group context and every export from it are logged.

### 3.1 Actions per entity

Every entity has the same set of actions in the catalogue, and modules add their own (approve, post, reverse, send):

| Action | Arabic | Meaning |
| --- | --- | --- |
| view | عرض | Open the list and the record |
| create | إنشاء | Create a record |
| edit | تعديل | Change a record that is not locked |
| deactivate | إيقاف | Deactivate or reactivate |
| export | تصدير | Export lists to a file |
| print | طباعة | Print or download the record's documents |

### 3.2 Row scopes

| Scope | Arabic | Rows visible |
| --- | --- | --- |
| Company | الشركة | All rows of the company |
| Branches | الفروع | Rows of the listed branches |
| Departments | الإدارات | Rows owned by the listed departments (and their sub-departments, if chosen) |
| Business lines | خطوط الأعمال | Rows whose business line is in the membership's list (`organisation.md` §3.5). Rows without a business line are not visible through this scope. Added by ADR-0008 |
| Team | الفريق | Rows owned by the user or by people who report to them |
| Own | الخاصة | Rows the user created or is named owner of |
| Assigned | المسندة | Rows where the user is the assignee (tickets, jobs, tasks) |
| Party | الطرف | Portal users: rows of their own party only |

A membership has one default scope, and it can be set per entity (for example, *Company* for products but *Own* for opportunities). Scopes are typed. There is no free-form query.

Scopes combine: *Business lines* narrows by line of business and can be joined with *Own*, *Team* or *Assigned* (for example, a sales user sees only their own deals within their business lines). CRM, agreements and renewals, requests and jobs, and Conformity Advisory use it (ADR-0008).

## 4. Business processes

### 4.1 Sign-in

1. The user signs in with email and password, or later through single sign-on.
2. **Two-factor authentication** is required for staff and administrators. Every policy on company data also requires a two-factor session for staff. Portal users may turn it on, and each company can make it required for them.
3. Optional sign-in rules per user: valid from and to dates, allowed hours (Riyadh time), and mobile access on or off.
4. Every sign-in, failure, two-factor challenge and sign-out is written to the access log (`audit-and-history.md`).
5. Five failed attempts lock the account for a period set in dated configuration. A company administrator can unlock it.

### 4.2 Giving someone access

1. A company administrator invites the user, or adds a membership for an existing user.
2. They choose roles, the row scope and dates.
3. **Segregation-of-duties check:** if the roles together hold a conflicting pair from the conflict rules, the screen shows the conflict.
   - Examples: *create vendor* with *approve vendor payment*; *post journal* with *approve journal*.
   - Each rule is *warn* or *block*, as the company sets it. A warning needs a reason, which is logged.
4. The membership is created by a command, audited, and takes effect at the user's next request.

### 4.3 Checking an action

For every command:
1. The user (or the agent's principal) has an active membership in the current company.
2. Their roles hold the permission for the action.
3. The target row is within their row scope.
4. No field they changed is read-only or hidden for them.
5. Workflow rules apply on top (for example, no self-approval).

Then the database checks again: RLS policies call `core.my_company_ids()`, `core.has_permission(company, permission)` and `core.in_row_scope(company, entity, row)`. These are stable, security-definer functions. Policies never repeat their logic inline.

Figures that span companies use two more functions of the same kind: `core.my_group_ids()` returns the parent companies whose group the person may see, and `core.in_group_scope(company)` answers whether a company belongs to one of those groups. Only **group read models** (`data-model-conventions.md` §5) may use them. They return aggregates by company, account or KPI, and period, never a company's rows, and they never widen `core.my_company_ids()`: a person with the group permission still cannot open a document or a party of a company they are not a member of.

### 4.4 Reading data

- Lists and records come through views with `security_invoker`, so RLS filters rows for the reader.
- **Hidden fields** are removed by the API before the response leaves the server, and the screen engine never offers them. Sensitive columns (salaries, cost rates, national ID numbers, bank accounts) can also be kept in a separate table that only the permitted role can read.
- **Sensitive reads are logged:** opening a record that shows a field classified *sensitive* writes an access-log entry (who, which record, which fields, when). This supports the Personal Data Protection Law.
- Exports and prints check their own permissions and are logged.

### 4.5 Support access

Algonova staff have no standing access to a client company's data.
1. When support is needed, the client's administrator grants **support access**: who, which permissions (read-only by default), for how long (at most 72 hours) and why.
2. Every action during the grant is logged with the grant reference.
3. The grant expires on its own, and the client can revoke it at any time.

**Exception: private tasks (ADR-0009).** A private personal task (`personal-tasks.md`) is readable only by its owner. Support access, the company administrator, auditors and the platform owner cannot read it, whatever the grant says. Private tasks are excluded from support grants, exports and audit reads; changes to them are still logged without their content. Module tasks and tasks given to others can never be private.

The platform owner can still apply migrations and run server-side administration scripts; those are separate, logged and never part of the application.

### 4.6 AI agents and API clients

- **AI agent:** its own identity, always linked to a principal user, and always acting with the **lesser** of the agent's ceiling and the principal's rights.
  - Its actions are logged as "agent X for user Y".
  - Agents may prepare, submit and propose. They never approve (`workflow-engine.md`) and never change permissions.
- **API client:** created by a company administrator, with:
  - its own permissions and row scope
  - an expiry date and an optional IP allow-list
  - a key shown only once, stored as a hash, and rotatable

  Every call is logged with the client, the endpoint, the result and the time taken.

## 5. Data model (`core` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **app_user** | auth user id, kind (staff, portal, api, agent), display names (en/ar), email, mobile, language, principal_user (agents), party or employee link (portal), status, valid from/to, allowed hours, mobile_access | One row per identity; not company-owned |
| **membership** | user, company, status, valid from/to, default_scope, is_default_company | One per user and company |
| **membership_role** | membership, role | |
| **membership_scope** | membership, entity (or all), scope kind, values (branch, department, business line or team ids) | Typed scopes from §3.2 |
| **permission** | key, module, object, action, name_en/ar, description_en/ar, sensitive | Global catalogue, declared by modules in code |
| **role** | company, code, name_en/ar, template (the delivered role it was copied from), is_template, workspace | Templates are global and read-only |
| **role_permission** | role, permission | |
| **field_right** | role, entity, field, right (hidden, read_only) | |
| **sod_rule** | company, permission A, permission B, action (warn, block), reason_en/ar | Delivered defaults; companies may add |
| **sod_exception** | membership, rule, reason, approved_by, valid to | Logged |
| **support_grant** | company, support user, permissions, from/to, reason, granted_by, revoked_at | |
| **api_client** | company, name, key hash, permissions (through a role), scope, IP allow-list, expires_at, last_used_at | |
| **group read model** | Functions of the owning module (for example the group overview) | Aggregates only; gated by `core.my_group_ids()`; every use logged |
| **sign_in_rule** | company, failed-attempt limit, lockout minutes, two-factor required for portal (yes/no) | Dated configuration |

All company tables carry the standard columns and RLS on `company_id`. The catalogue and role templates are global.

## 6. Rules

1. **Deny by default.** No permission means no access. There are no "full admin" flags that skip checks. The company administrator role is a role like any other, with a broad set of permissions.
2. **Two checks, always:** command and RLS. A guard test fails the build if any non-global table lacks company RLS.
3. **Authority comes from permissions, not names.** Renaming a role changes nothing about what it may do.
4. **Delivered templates are read-only.** Updates to a template are offered to companies as a change they can accept for their copy.
5. **Hidden means absent.** A hidden field is never in an API response, an export, a print or a search result for that role.
6. **Portal users** see only rows linked to their party (or their employee record), through the *Party* scope, which cannot be widened.
7. **Changes to access are audited:** memberships, roles, permissions, field rights, scopes, exceptions, grants and API clients.
8. **Secrets** never sit in the database in clear text, and never in code. API keys are stored as hashes.

## 7. Events

- `identity.membership.created`, `.changed`, `.suspended`
- `identity.role.changed`
- `identity.sod.exception_granted`
- `identity.support_grant.opened`, `.closed`
- `identity.api_client.created`, `.rotated`, `.revoked`
- `identity.sign_in.locked`

Notify subscribes to these to tell company administrators.

## 8. Screens and authority

**Screens**
- Users and memberships.
- Roles: a permission matrix by module with sensitive permissions highlighted, field rights, and the copy-from-template action.
- Row scopes per membership.
- Segregation-of-duties rules and the conflict report (who holds conflicting permissions today).
- Support grants.
- API clients.
- Access review: a list per role of who holds it, for a periodic review with sign-off.

**Who may change what**

| Role | May change |
| --- | --- |
| Platform owner (Algonova) | The permission catalogue, role templates, delivered conflict rules |
| Company administrator | Users, memberships, company roles, scopes, field rights, conflict rules, API clients, support grants for their company. Not the group permission |
| Owner of the group | Grant and revoke the group permission, per person |
| Process owner | May propose role changes for their area; the administrator applies them |
| Any user | Their own password, two-factor methods and language |

## 9. Migration

- Staff accounts and their roles are created in phase 02 for the three Algonova companies.
- The roles of the current operations app (admin, manager, staff, client) are mapped onto delivered templates, and client portal users onto portal users with the *Party* scope.
- The mapping is recorded in the provenance note.

## 10. Acceptance checks for phase 02 (and 03 where marked)

1. RLS: a user of company A cannot read or write any row of company B, through the API or directly through the database with their own token.
2. A user with two memberships sees each company's data only while it is the current company. Writes go to the current company.
3. Row scopes: *Own*, *Branches*, *Business lines* and *Party* each return exactly the expected rows; *Business lines* joined with *Own* returns only the user's own rows of their lines.
4. A staff session without two-factor authentication is refused by the data policies.
5. (03) A hidden field is absent from the record, the list, the export and the search for that role.
6. (03) A conflicting role assignment shows the conflict. A *block* rule stops it.
7. An agent acting for a user cannot exceed that user's rights and cannot approve.
8. A support grant gives read-only access, logs every action and expires on time.
9. An API key works only within its permissions, scope, IP list and expiry, and every call is logged.
10. Five failed sign-ins lock the account, and the lock is logged.
11. (05) A person without the group permission sees no Group choice and is refused by every group read model; a person with it sees aggregates of a company they are not a member of and none of its rows.
12. (05) A company administrator cannot grant the group permission, through a command or directly in the database.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Two-factor authentication:** required for staff and administrators from phase 02, optional for portal users unless a company requires it (recommended).
2. **Support access:** no standing Algonova access to client data; time-limited grants approved by the client (recommended). This matters as soon as a client other than Algonova runs on the shared environment.
3. **Segregation of duties:** deliver a starter set of conflict rules as *warn*. Each company decides which become *block* (recommended).

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied in phase 05: the group permission and its grant rule (§3), `core.my_group_ids()` and `core.in_group_scope` (§4.4), group read models (§5), authority (§8) and checks 11 and 12.
