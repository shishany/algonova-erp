# SAP S/4HANA Fiori review — findings for Algonova ERP

Reviewed 8 Dec 2026 on a live S/4HANA launchpad, with the owner's authorisation and read-only. The review looked at structure only: which apps and business roles exist, how the launchpad is organised, and how flexible workflows are configured. No business records, personal data, SAP code or texts were copied. People named in workflow recipients are left out. SAP's own public sources (the Fiori Apps Reference Library, the Fiori Design Guidelines and SAP Best Practices) can confirm any point below.

Detail per process (objects, fields, lifecycles, actions): `sap-process-models.md`.

## 1. What the system holds

- **About 3,400 app assignments (2,960 distinct apps) across 82 business-role spaces.** The largest areas are finance (682 apps), contract accounting (337), transportation (290), procurement (327), sales and billing (295), treasury (181), planning (129), logistics (110) and real estate and leasing (about 110).
- **Assigned is not configured.** Many assigned apps fail to open ("incorrect launchpad configuration or missing role assignment"). The catalogue shows what SAP offers, not what the business uses.
- **What the business actually uses is visible in its custom pages:** master data for real estate (business entity, building, rental object), service master data, correspondence, tendering, bank statements, forms, plus uploaders for materials, budgets and activities, document management and billing plans.

The area-by-area comparison with Algonova modules is in the module catalogue sheet (tab "SAP comparison") and summarised in §4.

## 2. Workflow engine: what SAP's flexible workflow adds

Each document type (purchase requisition, purchase order, supplier invoice, contract, and so on) has its own list of workflows. One real example from purchase orders:

| Element | How SAP does it | Algonova engine today (architecture §6) | Change |
| --- | --- | --- | --- |
| Several workflows per document | Ordered list; the first workflow whose start conditions match is used; a delivered "automatic release" workflow catches the rest | One workflow per screen with a start condition | **Add** precedence order and a fallback workflow |
| Validity | Each workflow has valid-from and valid-to dates; workflows are versioned by year ("… 2025") | Versioning of running requests | **Add** validity periods per workflow |
| Start conditions | OR between groups, AND inside a group (e.g. purchasing group is X, or Y, or Z) | Safe expression | **Keep the expression, add a visual OR-of-AND condition builder** |
| Steps | Typed steps, each with recipients, step conditions, an "optional step" flag and "completion by single recipient" or by all | Same step types; parallel approval planned | Same |
| Step conditions | Amount thresholds in several currencies on the same step (e.g. above 100,000 SAR or above 27,000 USD) | Amount matrices planned | **Add** multi-currency thresholds as data, with no conversion |
| Recipients | User, role, or teams and responsibilities (recipient found from team rules by purchasing group, cost centre or plant) | User, role, manager, position, or from the record | **Add** a "teams and responsibilities" resolver |
| Restricted agents | "Exclude restricted agents" stops the creator approving their own document | Not explicit | **Add** a no-self-approval switch per step, on by default |
| Deadlines | Time constraints per step with an action (notify, escalate) | SLA per step | Same |
| Exception handling | Per outcome (e.g. rejected → cancel workflow; or restart, or go to a step) | Reject, return | **Add** a configurable result per outcome |
| Lifecycle | Copy, deactivate, define order; no delete | Draft → test → publish | Same; never delete |
| Administration | One "Flexible Workflow Administration" monitor across documents | Inbox and team view | **Add** an admin monitor for stuck and failed workflows |

The same pattern separates each group company's approval chain by company and purchasing group, which confirms our design: one shared engine with company-level workflows.

## 3. Screen and navigation patterns worth adopting

1. **Spaces by business role, with pages.** For example, Accounts Receivable has the pages Overview, Customers, Customer Invoices, Payments and Clearing, and Periodic Activities. Our app shell should be organised the same way: role workspaces with pages, not one long module menu.
2. **The same app types in every area:**
   - *Overview page:* cards with KPIs and lists per role.
   - *List report → object page:* the standard record list and detail.
   - *Worklist ("My …"):* my items needing action.
   - *Monitor (… items):* exceptions across documents.
   - *Schedule … jobs:* every periodic run (dunning, depreciation, accruals, settlement) gets one screen to schedule and see logs.
   - *Mass changes with a monitor.*
   - *Upload app* for bulk data.
   - *Analytical KPI apps:* days sales outstanding, days payable outstanding, overdue items, supplier evaluation.
3. **Situation handling:** an alert carries a suggested action and a link to the record. This matches our KPI alerts and should reuse the same engine.
4. **One "My Inbox"** for approvals from every module.

These map onto our metadata engine as view types: overview, list, object, worklist, monitor, job and upload. That keeps every module consistent.

## 4. Gaps added to the module catalogue

| New module | Phase | Why |
| --- | --- | --- |
| Credit management | 4 Finance | Credit limits, scoring and limit requests through the workflow engine; blocks on overdue customers |
| Collections and disputes | 4 Finance | Collections worklist, promises to pay, dispute cases linked to invoices |
| Rebates and condition contracts | 9 Advanced | Supplier and customer rebates with periodic settlement |
| Master data governance | 3 Algonova operations | Change requests for party and product records, duplicate check, data quality score |
| Trade compliance and customs | On demand | Licences, restricted countries, HS codes, customs documents; links to Conformity Advisory |
| Data retention and destruction | 9 Advanced | Retention and destruction rules per record type, needed for PDPL |

**Strengthened, not new:**
- **Real estate and leasing:** the business entity → building → rental object model, contract conditions, rent adjustment rules, renewal and notice dates, periodic rent posting and IFRS 16 valuation. This is a strong argument to move property management up from "on demand" once a real-estate client appears.
- **Contract accounting ideas** (installment plans, security deposits) for subscriptions, gyms and rentals.
- **Supplier evaluation scores** (price, quality, time and questionnaire) in purchasing.
- **Billing plans** (milestone and periodic) in invoicing.

The catalogue now holds 167 modules.

## 5. What we deliberately do not copy

SAP's code, texts, field names, configuration values and any customer data. Transportation, treasury trading, oil and gas, insurance, retail POS and commodity apps stay out of scope until a client needs them.
