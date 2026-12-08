# Parties — الأطراف

| | |
| --- | --- |
| **Group** | Master data (`docs/module-catalogue.csv` #21, with the master data governance part of #165) |
| **Schema** | `masterdata` |
| **Phase** | 04 (Master data and Algonova operations) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0007) |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0007) |

## 1. Purpose and scope

Every organisation and every person Algonova ERP deals with is recorded once, as a **party**. What the party is to the company (customer, supplier, contact, employee, partner) is a **role** on that one record. Addresses, identifiers, contact channels, bank accounts and relationships hang off the party, so a change made once is seen by every module.

**In scope**
- Parties of two kinds: **organisation** and **person**.
- Roles: customer, supplier, contact, employee, partner. Later modules add their own roles (member, patient, tenant, student) without new party tables.
- Per-company role settings: payment terms, currency, credit, groups, blocks.
- Relationships: parent, invoice-to, deliver-to, end client, contact of, employee of.
- Addresses (with the Saudi national address), identifiers (CR, VAT, national ID, iqama, passport), contact channels and bank accounts.
- Party groups and payment terms.
- Duplicate check, merge, completeness score, activation approval, change requests for locked fields.
- Import and the phase 04 migration of Algonova's current clients and contacts.

**Out of scope**
- Leads before qualification, opportunities and activities: the CRM module (phase 04). A qualified lead becomes a party through the party commands.
- Employment (contract, position, grade, pay): HR (phase 07). HR refers to the employee's person party.
- Credit exposure, statements, dunning and posting: finance (phase 05). This module stores the limit and the blocks; sales and finance run the checks.
- Tax codes and how they are chosen: `tax-codes.md`. This module stores the party's tax status and exemption certificates.
- Users and portal access: the security specification. A portal user is linked to one party.

**Depends on:** the core (commands, events, numbering, workflow, audit, collaboration, record sharing), geography reference data (countries, cities, districts), `currencies-and-rates.md`, `tax-codes.md` (tax status values).

**Used by:** CRM, agreements, jobs, commission (phase 04); finance (05); purchasing and inventory (06); HR (07); service and projects (08); every portal.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Party | طرف | One organisation or one person. One record, whatever roles it plays |
| Kind | نوع الطرف | *Organisation* or *person*. Fill-once |
| Role | دور | What the party is to a company: customer, supplier, contact, employee, partner. A party may hold several |
| Role settings | إعدادات الدور | The company-specific settings of a role: group, payment terms, currency, credit, blocks |
| Relationship | علاقة | A typed, dated link between two parties, for example "contact of" or "invoice to" |
| Identifier | معرّف | A registered number: CR, VAT, national ID, iqama, passport, 700 number, GLN. Typed and dated |
| Party group | مجموعة الأطراف | A group per role (for example "Government customers") that gives defaults and drives posting in finance |
| Payment terms | شروط الدفع | When an invoice is due: days, end of month, instalments, early-payment discount |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/parties.md`).

## 3. Business processes

```mermaid
flowchart LR
  A[Create party<br/>draft] --> B{Duplicate check}
  B -- same VAT or CR --> X[Blocked: open the existing party]
  B -- similar --> W[Warning: confirm or merge]
  B -- none --> C[Add roles, addresses,<br/>identifiers, contacts]
  W --> C
  C --> D{Completeness ≥ role minimum}
  D -- no --> C
  D -- yes --> E[Submit for activation]
  E --> F{Workflow: approval<br/>when the role requires it}
  F -- approved --> G[Active]
  F -- returned --> C
  G --> H[Blocked with reason]
  H --> G
```

### 3.1 Creating a party

1. A user with `masterdata.party.create` chooses the kind and enters the name in both languages (Arabic required for organisations registered in Saudi Arabia, English required for others; the other language is optional), the country and at least one role.
2. The duplicate check runs on save (§5 rule 4). An exact match on VAT number or CR within the company stops the save and opens the existing party. A similar name, email or mobile shows the candidates; the user confirms "this is a new party" (recorded) or opens the existing one.
3. The party is saved as **draft** with a code from the party numbering series (`numbering.md`). A draft party can be used only on draft documents.
4. The user adds role settings, addresses, identifiers, channels and contacts. The **completeness score** (§5 rule 5) shows what each role still needs.
5. The user submits for activation. If the role's workflow scenario requires approval (by default: supplier, and customer with a credit limit), the party goes to its approver; otherwise it becomes **active** at once.

**Created from elsewhere.** CRM qualifies a lead, the portal registers a new customer or supplier, or an import brings parties in. Each calls the same `party.create` command with `source` set, and the same duplicate check and activation apply. A portal registration always arrives as draft.

### 3.2 Adding a role to an existing party

A supplier that starts buying from us gets the customer role on the same party, never a second party. Adding a role creates its role settings for the current company from the role's party group defaults, and runs the activation rule of that role. The roles are independent: blocking the supplier role leaves the customer role untouched.

### 3.3 Contacts

1. A contact is a **person party** with the *contact* role, linked to an organisation by a *contact of* relationship that carries the job title, department, contact purposes (sales, finance, technical, legal) and a primary flag.
2. Adding a contact by email or mobile first looks for an existing person with the same value in the company. If one exists, the user links that person instead of creating another. One person can be the contact of several organisations.
3. Ending a contact's role sets the relationship's valid-to date. The person stays, with history.
4. Each organisation has at most one primary contact per purpose.

### 3.4 Employees as parties

1. Every staff member is a person party with the *employee* role. It holds the name (four parts in both languages), contact channels, address, identity documents and bank account.
2. In phase 04 the employee role holds only what operations need: the user link, department, manager and whether the person is a salesperson. HR (phase 07) adds the employment record (contract, position, grade, pay), which refers to the party and never copies its fields.
3. National ID, iqama, passport and bank account fields of employees are classified *sensitive* (security spec): visible only to roles with the sensitive right, and every view is logged.

### 3.5 Changing locked fields (change request)

The kind, the VAT number, the CR number, the national ID and the legal name are **locked once filled** (`lockOnceFilled`, conventions §7). To change one, a user raises a **change request** on the party: field, new value, reason and an attachment (for example the new CR certificate). The workflow scenario *Party change request* routes it; on approval the change is applied by the command and both values stay in the history. A changed legal name is also kept as a dated name, so documents printed before the change keep the old name.

### 3.6 Bank account changes

1. Adding or changing a bank account of a supplier, an employee or a partner creates the account in state **pending confirmation**.
2. A second person (not the requester) confirms it after checking the bank letter (attachment required) and, for suppliers, a call to a known number of the supplier. The confirmation is a workflow step.
3. Until then, payments cannot use the account; the previous confirmed account stays usable.
4. Every change notifies the supplier's primary finance contact (notifications service) and is written to the audit history.

### 3.7 Blocking and deactivating

- **Block** a role, with a reason, for one or more purposes: orders, deliveries, invoicing, payments, posting. Sales, purchasing and finance commands check these blocks.
- **Block the party** (status *blocked*): every role stops for new documents. Existing documents can finish only through their own cancellation or reversal.
- **Deactivate** (`active = false`) only when the party has no open documents. A deactivated party stays on every old document.

### 3.8 Merging duplicates

1. A user with `masterdata.party.merge` chooses the party to keep and the one to merge.
2. The platform shows what moves: roles, addresses, channels, relationships, documents' party links (through each owning module's merge listener), attachments, comments and followers.
3. On confirmation, the merged party is marked *merged into* the kept one, blocked and deactivated; it is never deleted. Lookups by its code or external id lead to the kept party.
4. Merging two parties that both hold confirmed bank accounts or posted documents in finance requires approval (scenario *Party merge*).

### 3.9 Sharing a party with group companies

A party belongs to one company. The owning company can **share** it with other companies of the same group (`core.record_share`, ADR-0005). The receiving company reads the party's common data and adds its **own** role settings (payment terms, credit, group). Only the owning company edits the common data. A change request from a sharing company is routed to the owning company.

## 4. Data model (`masterdata` schema)

All tables are company data with the standard columns (`data-model-conventions.md` §4). Extendable tables (party, party_role) carry `custom`.

### 4.1 party

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| code / الرمز | text | yes | From the numbering series; unique per company |
| kind / النوع | enum: organisation, person | yes | Fill-once |
| name_en / الاسم بالإنجليزية | text | one of the two | Display name; for persons derived from the four parts when they are filled |
| name_ar / الاسم بالعربية | text | one of the two | Required for organisations whose country is Saudi Arabia |
| legal_name_en / legal_name_ar | text | no | Organisations; locked once filled; dated history in `party_name_history` |
| first, second, third, family name (en / ar) | text | no | Persons only |
| country / الدولة | code → country | yes | Country of registration or nationality |
| language / لغة المراسلة | enum: ar, en | yes | Default for printouts and notifications to this party |
| status / الحالة | enum: draft, active, blocked | yes | Conventions §7 |
| block_reason / سبب الإيقاف | text | when blocked | |
| industry / القطاع | value list | no | |
| website, logo | text, attachment | no | |
| merged_into / مدمج في | → party | no | Set by merge only |
| completeness / اكتمال البيانات | numeric(5,2) | — | Computed (§5.5) |
| data_quality / جودة البيانات | enum: valid, incomplete, needs_review | — | Computed; *needs_review* after an unresolved similar-match warning |
| search_fold | text | — | Normalised and folded names, identifiers, channels for matching (§5 rule 4); not shown |

### 4.2 party_role

One row per party, role and company (the owning company or a company the party is shared with).

| Field | Type | Req. | Rules |
| --- | --- | --- | --- |
| party | → party | yes | |
| role | enum: customer, supplier, contact, employee, partner (+ roles added by modules) | yes | Unique per party and company |
| party_group | → party_group of this role | customer, supplier | Defaults below come from it |
| status | enum: draft, active, blocked | yes | Independent per role |
| blocks | set of: order, delivery, invoicing, payment, posting | no | Each with reason, by and at, in `party_role_block` |
| currency | code → currency | customer, supplier | Default document currency; the company's base currency by default |
| payment_terms | → payment_terms | customer, supplier | |
| payment_method | value list (bank transfer, cash, cheque, card, direct debit) | no | |
| tax_status | value list from `tax-codes.md` (registered, not registered, exempt, outside scope, non-resident) | customer, supplier | Feeds tax determination |
| price_list | → price list (`products-and-services.md`) | no | Customer only; overrides the group's list |
| salesperson / المسؤول | → person party with employee or partner role | no | Customer only |
| credit_limit | money (numeric(19,4) + currency) | no | Customer only; dated in `credit_limit` (§4.9) |
| include_parent_credit | bool | no | The parent's exposure counts |
| employee fields | user, department, manager, is_salesperson | employee | Phase 04 minimum; HR extends in phase 07 |

### 4.3 party_relationship

| Field | Type | Rules |
| --- | --- | --- |
| from_party, to_party | → party | Not the same party |
| kind | enum: parent_of, invoice_to, deliver_to, end_client_of, contact_of, employee_of, partner_of | Delivered list; modules may add kinds |
| job_title (en / ar), department, purposes (sales, finance, technical, legal, management) | text, set | For *contact of* |
| is_primary | bool | At most one primary per organisation, purpose and date |
| valid_from, valid_to | date | Riyadh business dates; periods of the same pair and kind never overlap |

A parent chain may not loop; depth is limited to 5.

### 4.4 party_address

| Field | Type | Rules |
| --- | --- | --- |
| purpose | set of: registered, billing, delivery, mailing | At least one *registered* address for an active organisation |
| country, region, city, district | codes → geography | City and district from the reference lists for Saudi Arabia, Jordan and Oman; free text elsewhere |
| street, building_no, additional_no, unit_no, postal_code, short_address | text | Saudi national address: building number 4 digits, additional number 4 digits, postal code 5 digits, short address 4 letters + 4 digits (formats as dated configuration) |
| line1, line2 | text | For countries without a structured format |
| location | latitude, longitude | Optional; from the map picker |
| is_default (per purpose), valid_from, valid_to | bool, date | |

### 4.5 party_identifier

| Field | Type | Rules |
| --- | --- | --- |
| type | value list: cr, vat, national_id, iqama, passport, unified_700, gln, other | Each type has a format check per country (dated configuration) |
| number | text | Locked once filled; unique per company and type for cr and vat among active and draft parties |
| issuing_country, issuing_city | codes | |
| issued_on, expires_on | date | Expiry warns 60 days ahead through notifications (dated configuration) |
| attachment | → collaboration attachment | Required for cr and vat on organisations before activation of a supplier |

Classification: national_id, iqama and passport are *sensitive*.

### 4.6 party_channel

| Field | Type | Rules |
| --- | --- | --- |
| kind | enum: email, mobile, phone, fax, whatsapp | |
| value | text | Email checked; phone numbers stored in international format (`+9665…`) |
| purposes | set of: general, orders, invoices, statements, notifications | Notifications use the purpose to pick the address |
| is_default (per kind and purpose), do_not_contact | bool | *Do not contact* is honoured by the notifications service for marketing messages |

### 4.7 party_bank_account

| Field | Type | Rules |
| --- | --- | --- |
| bank | → bank (reference list per country) | Derived from the IBAN for Saudi IBANs |
| iban | text | ISO 13616 check digits; Saudi IBAN is 24 characters starting with `SA` |
| account_name, swift, currency | text, text, code | |
| state | enum: pending_confirmation, confirmed, rejected, closed | §3.6 |
| requested_by, confirmed_by, confirmed_at, evidence | user, user, timestamp, attachment | Confirmer differs from requester |
| is_default | bool | One confirmed default per currency |

Classification: *sensitive*.

### 4.8 party_group, payment_terms

| Object | Key fields | Notes |
| --- | --- | --- |
| **party_group** | role, code, name_en/ar, numbering series, default payment terms, default tax status, default price list, activation requires approval (bool), posting group key (used by finance in phase 05), credit defaults | Per company |
| **payment_terms** | code, name_en/ar, basis (document date, end of month, delivery date), days, instalments (json: percentage, days), early_discount_pct, early_discount_days, grace_days | Per company; dated (`valid_from`, `valid_to`); a document stores the terms it used |

### 4.9 credit_limit, party_name_history, party_change_request

| Object | Key fields | Notes |
| --- | --- | --- |
| **credit_limit** | party_role, amount, currency, tolerance_pct, valid_from, valid_to, approved_by, reason | Dated; a new limit closes the previous one; approval by scenario |
| **party_name_history** | party, legal_name_en/ar, valid_from, valid_to | Written by the change request on legal names |
| **party_change_request** | party, field, old_value, new_value, reason, attachment, status, workflow instance | Generic change request of the workflow engine, typed for parties |
| **party_merge** | kept_party, merged_party, moved (json counts per module), approved_by | Record of each merge |

### 4.10 Links to other modules

| From | To | How |
| --- | --- | --- |
| Every document header (quote, order, invoice, purchase order, job, agreement, ticket) | party (+ party_role for the company) | Composite same-company key, or through the share |
| `core.app_user` (portal) | party | Security spec: *Party* row scope |
| HR employment (phase 07) | party with employee role | One employment record per hire |
| Finance (phase 05) | party_group.posting group key | Posting profiles resolve accounts from it |

## 5. Rules and calculations

1. **One party per real-world entity.** Within a company, an active or draft organisation is unique by VAT number and by CR number. A person is unique by national ID or iqama. These are database unique indexes (partial, on active and draft rows).
2. **Roles never duplicate parties.** A party may hold any combination of roles; each role has its own status and blocks.
3. **Locked fields** (§3.5) are enforced by the database trigger of the conventions; the only way to change them is the change request command.
4. **Duplicate check.** On create and on change of names, identifiers or channels, the platform compares against the company's parties (and parties shared with it):
   - *Block:* same VAT or CR (organisations), same national ID or iqama (persons).
   - *Warn:* folded name similarity above 0.6 (trigram on the normalised and folded name: Arabic letter forms unified, diacritics and tatweel removed, Arabic digits mapped, common legal suffixes such as "Co.", "Ltd", "شركة", "مؤسسة" ignored), or the same email or mobile.
   - The threshold and the ignored words are dated configuration.
5. **Completeness score.** Each role declares its required and recommended items (for example customer: registered address, VAT number when registered, invoice email, payment terms; supplier: also a confirmed bank account and the CR attachment). The score is required items present ÷ required items. A role cannot be activated below 100% of its required items.
6. **Activation.** Moving a role to *active* runs its workflow scenario when the group says so. Delivered default: supplier always; customer when a credit limit is set or the payment terms are longer than 30 days.
7. **Credit.** Credit limits are dated and approved. The check itself (open orders + unpaid invoices + parent exposure ≤ limit × (1 + tolerance)) belongs to sales and finance; this module offers the query `party.credit_position(party, company, date)` once finance exists (phase 05). In phase 04, a limit is stored and shown.
8. **Blocks are checked by the owning modules** through `party.can_use(party, company, purpose)`, which returns allowed or the block with its reason.
9. **Money and currency.** Credit limits are exact decimals with their currency; a limit in a currency other than the company's base currency is compared at a dated rate (`currencies-and-rates.md`).
10. **Dates.** Validity dates are Riyadh business dates.
11. **Personal data.** Person parties are personal data under the Personal Data Protection Law. A person can be erased only by pseudonymisation (collaboration §6 rule 6), and only when no record under retention needs the name; identifiers of employees and bank accounts are *sensitive*.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Party activation (per role) | role, party group, country, credit limit, payment term days, tax status | Supplier: finance reviewer. Customer with credit: sales manager, then finance above a limit |
| Party change request | field, role, party group | Owner of the area (sales for customers, purchasing for suppliers, HR for employees), then finance for VAT and bank fields |
| Bank account confirmation | role, country, currency | A finance user other than the requester |
| Credit limit | amount in base currency, party group | Sales manager; finance manager above a threshold |
| Party merge | either party has posted documents or confirmed bank accounts | Finance manager |

**Events published:** `masterdata.party.created`, `.activated`, `.blocked`, `.unblocked`, `.changed` (with the changed fields), `.merged` (kept and merged ids), `masterdata.party_role.added`, `.blocked`; `masterdata.party_bank_account.requested`, `.confirmed`; `masterdata.party_identifier.expiring`; `masterdata.credit_limit.changed`.

**Listens to:** `crm.lead.qualified` (creates the party through the command when CRM asks); `security.user.created` (offers to link the employee party); `collab.attachment.added` (a checklist line for identifiers).

## 7. Screens, reports and KPIs

**Screens**
- **Parties** list (filters: role, status, group, country, city, salesperson, completeness, duplicates to review), with saved views *Customers*, *Suppliers*, *Contacts*, *Employees*.
- **Party** object page: header (name in both languages, code, kind, status, roles as chips, completeness), tabs: *Overview*, *Roles* (settings per company), *Addresses*, *Identifiers*, *Contacts* (relationships), *Bank accounts*, *Related parties*, *Documents* (from the document registry), *Attachments*, *History*. Actions: add role, block / unblock, raise change request, share with a group company, merge.
- **Quick create** dialog with live duplicate candidates.
- **Duplicates to review** worklist (similar-match warnings that were confirmed as new, and import warnings).
- **Bank accounts to confirm** worklist.
- **Expiring identifiers** worklist (CR and certificates in the next 60 days).
- **Party groups** and **payment terms** (configuration).
- **Upload** pages for parties, contacts, addresses and bank accounts.

**Print outputs:** party data sheet (for supplier onboarding files), supplier registration form for the portal.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Active customers | Customers with an active role and at least one document in the last 12 months |
| Master data completeness | Average completeness of active parties, by role |
| Duplicate rate | Parties merged in the period ÷ parties created in the period |
| Time to activate a supplier | Median days from draft to active, supplier role |
| Expired identifiers | Active parties with an expired CR or VAT certificate |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Sales user | Create parties with customer and contact roles; edit their customers' non-locked fields; raise change requests |
| Purchasing user | The same for suppliers |
| Finance user | Read all roles; payment terms, tax status, credit limits (through approval); confirm bank accounts requested by others |
| HR user | Employee role and its sensitive fields |
| Master data steward | All party data; merges; duplicates worklist; groups and payment terms |
| Portal user | Their own party only: view, and propose changes to addresses, channels and contacts (always as a change request) |
| Auditor | Read everything including history, merges and bank changes |

**Field restrictions:** bank accounts and person identifiers are *sensitive*; salesperson and credit limit are visible to sales and finance only; employee fields to HR and the employee's manager (name and department only).

**Row scope:** the *Own* scope for sales users means parties where they are the salesperson; *Branches* uses the party role's branch when set.

## 9. Data migration and import

**Upload templates** (generated by the integration service, with custom fields and value-list sheets): parties (one sheet, roles as columns), contacts, addresses, identifiers, bank accounts (always imported as *pending confirmation*), credit limits.

**Phase 04 migration (Algonova's current operations system)**, as a migration project with reconciliation per step:
1. Companies are already present (phase 02).
2. Clients → organisation parties with the customer role, status mapped (prospect → draft, active → active, inactive → blocked with reason "imported inactive").
3. End-client links → *end client of* relationships.
4. Contacts (already merged per person) → person parties + *contact of* relationships; merged contacts are imported with *merged into*.
5. Salespeople → person parties with the employee or partner role and `is_salesperson`.
6. Bank details → bank accounts in *pending confirmation*; finance confirms them before the first payment.
7. Reconciliation: counts per status and role, every client code found, no duplicate VAT or CR, every contact linked.

The field mapping is in the provenance note.

## 10. Acceptance checks

1. A party with the customer and supplier roles exists once; blocking the supplier role does not block sales documents.
2. Creating an organisation with an existing VAT or CR in the same company is refused and points to the existing party; a similar Arabic name with different letter forms (أ / ا, ة / ه) produces a warning.
3. A draft party is accepted on a draft document and refused on submit.
4. Changing a VAT number directly is refused; a change request, once approved, changes it and keeps both values in the history.
5. A new supplier bank account cannot be used for payment until a different user confirms it; the requester cannot confirm their own request.
6. A person linked as the contact of two organisations appears once, with two relationships; ending one relationship keeps the other.
7. Merging two parties moves their roles, addresses and channels, marks the merged party *merged into*, and lookups by the old code return the kept party.
8. A party shared with a group company is readable there, takes that company's own payment terms and credit, and cannot be edited there.
9. Employee identity and bank fields are absent from API responses for a role without the sensitive right; a permitted view writes an access-log entry.
10. A portal user sees only their own party and can only propose changes.
11. Import of the same file twice updates instead of duplicating (`source`, `external_id`).
12. RLS: company B cannot read company A's parties, roles, addresses, identifiers, channels, bank accounts, relationships, groups or payment terms, except a party A shared with B (common data only, never A's role settings).

## 11. Decisions taken (owner, 8 Dec 2026)

1. **One party record with roles:** customers, suppliers, contacts and employees are roles on one party, not separate tables (decided, ADR-0007). It removes double entry and keeps one address and one bank account per real entity; the alternative is a table per role linked by cross-references.
2. **Bank account changes:** every new or changed bank account of a supplier, employee or partner needs a second person's confirmation, with the bank letter, before any payment uses it (decided, ADR-0007). This is the main protection against payment fraud.
3. **Duplicate rule:** block on the same VAT, CR, national ID or iqama within a company; warn on similar names, email or mobile (decided, ADR-0007), rather than blocking on names, which would stop legitimate branches with similar names.
