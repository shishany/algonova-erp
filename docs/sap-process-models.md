# SAP S/4HANA process models — detail for Algonova ERP

This is the detailed companion to `sap-fiori-findings.md`. For each business process it records the objects and their key fields, the lifecycle, the actions and the approvals. The data comes from the service definitions (metadata) behind 37 Fiori apps on the reviewed system, which describe structure only, plus a read-only look at the flexible workflow setup. It contains no business records, personal data or SAP code.

**How to use it:** when building an Algonova module, read its section here together with the Triosuite module in `reference/triosuite/modules/`. Take the **process and fields we need**; never copy SAP names or texts. Field lists are trimmed to what matters for our design.

**Not covered here:** 20 of the apps reviewed run as classic SAP GUI transactions inside the browser, so they have no service definition to read. They include real-estate master data (business entity, building, rental object), contract conditions, periodic posting, rent adjustment, the notice and renewal transactions, and business partner maintenance. The Fiori contract apps in §1 cover the contract side of real estate well; the master-data hierarchy is described from SAP's standard model.

---

## 1. Real estate and leasing (contract management)

**Objects**
- **Business entity → property/land → building → rental object (unit).** This is the master-data hierarchy. Units carry **measurements**: area types with valid-from and valid-to dates, units and amounts, such as rentable or usable area.
- **Real estate contract** (header): company code, contract type, name, status, start and end dates, person responsible, created and changed by.
- **Object assignment:** which units or objects the contract covers, each with a validity period. **Occupancy groups** group objects for occupancy and link them to cost objects: cost centre, internal order or project.
- **Conditions:** time-sliced price lines.
  - Each line has a condition type (rent, service charge and so on), a purpose, valid-from and valid-to dates, an amount, tax, a calculation factor and a currency.
  - A **calculation part** holds the calculation object and factor (e.g. area × rate).
  - A **distribution part** spreads the amount across objects by distribution factor.
- **Terms:** time slices for posting terms (payment method, partner), rhythm terms (frequency) and organisational assignment.
- **Notice rules:** term category, notice type and procedure, party giving notice, rule type, term in years, months or days, and notice period in months, weeks or days.
  - Grace period, calendar or business days, and the calendar used.
  - Simulation shows the calculated notice date for a given receipt date.
- **Notices:** subject, reason, given by, extraordinary reason, notice per (date), entry, objection, approval or rejection dates, and a legal-department flag. A notice can be deactivated.
- **Renewals:** option or automatic, previous and next contract end, notification by, decision (approved or rejected) and decided on. Renewal can be simulated, performed and reversed.
- **Valuation (IFRS 16 / leasing):** valuation rules, cash flow, posting of valuation, and reversal.

**Lifecycle and actions:** create → check → activate. The contract can be deactivated. Time slices are added for each term change. A reminder date is set and later cleared. A timeline view shows every dated event (start, notice deadlines, renewals, adjustments, end). Periodic posting of contracts and rent adjustments run as scheduled jobs.

**Take into Algonova (property management module):**
- The unit hierarchy with dated measurements.
- Contracts with time-sliced conditions, each with a calculation part (basis × rate) and a distribution part (split across units).
- Notice and renewal rules as data, with a simulated deadline.
- A contract timeline.
- A periodic rent-posting job.
- IFRS 16 valuation, later.

## 2. Procure to pay

**Purchase requisition.** Header: number, type, description, automatic source determination, number of items, total value, currency, status, origin, workflow scenario and rework flag. Items carry:
- an account assignment (cost centre, asset, network, G/L, sales order, WBS, fund, budget), with distribution percentages when costs are split
- an assigned source of supply (contract, info record or fixed supplier)
- a delivery address
- a commitment (budget consumption)

Actions: copy, resubmit, assign a source of supply, and convert to an RFQ or PO.

**RFQ → supplier quotations → award.**
- **RFQ:** type, company, purchasing organisation and group, currency, incoterms, quotation deadline, publishing date and awarding type.
- **Bidders:** proposed automatically from past orders, showing the number of covered items, the latest PO date and days since the last order.
- **Supplier quotation:** quotation type, submission date, total net value, items with requested, scheduled and awarded quantities, a performance period, and pricing elements. Every change is recorded in a change log.

Actions: create an RFQ from a requisition, copy, complete, cancel, and compare quotations.

**Purchase order:**
- Items can be limit items for services or unplanned costs, or created from a reference document (contract, info record or earlier PO).
- Items can be deleted and restored, and subcontracting components are supported.
- The system suggests an alternate supplier based on delivery time and last price.

**Purchase contract:**
- Quantity or value contract with a target value, validity period and supplier.
- Items track consumed against target quantity.
- Contracts can be created from a template, and a contract template can itself be created.
- A contract can be renewed in advance and copied, and a PO can be created from it.
- Linked to legal transactions (legal content and signature queue).

**Service entry sheet:**
- Created against a PO item or contract, with service performer, person responsible, approval status and pricing elements.
- Account assignments can be split by percentage.

Actions: add items from a PO or contract, submit for approval, cancel approval, and post.

**Supplier invoice:**
- Header: document type, invoice and posting dates, payment terms (discount days and percentages), approval status and approver, business place and section code.
- Lines: PO-reference items, G/L and account-assignment lines, withholding tax and blocking reasons.

Actions: simulate posting, calculate tax, save as draft or preliminary, post, cancel, release blocked invoices, and mass-change account assignments. A list app shows status, origin and payment block.

**Supplier evaluation:**
- Questionnaire responses per purchasing category, with appraiser, deadline and status.
- Scores by price, quality, time and questionnaire, combined with configurable weighting.

**Take into Algonova:** the chain requisition → RFQ → quotation comparison → PO or contract → goods or service receipt → invoice with three-way match. Account-assignment splits by percentage. Limit items. Templates for contracts. Bidder proposals from history. Supplier scores feeding vendor evaluation. Service entry sheets as the services equivalent of goods receipt.

## 3. Order to cash

**Sales order:**
- Items carry item category, product, requested and confirmed delivery dates and quantities, pricing date and billing date.
- Pricing elements come from a pricing procedure.
- Approval status (sales document workflow), a billing plan per item, and rejection reasons.
- Delivery and billing blocks, the availability check, and creation with reference to a sales contract.

**Billing document:**
- Billing type, status, payer, sold-to party, billing date, net and tax amounts.
- Reference to the sales document, a cancellation flag and the journal entry created.

Actions: cancel, post to accounting, compare (snapshot), and output (print or email).

**Billing plans:**
- Plan → items (recurring or one-off, billing cycle, term, amount, tax) → billable items → billing requests.

Actions: simulate, request, release, reverse a request, complete and reopen.

**Take into Algonova:** pricing procedure as data. Billing plans for milestones and periodic billing (the Tracker's agreements and renewals fit here). Delivery and billing blocks. Billing-document snapshots and comparison. The output (print or email) record kept on every document.

## 4. Receivables, credit, collections and disputes

**Customer line items:** open and cleared items with dunning (area, level, block, key, last dunned), payment block, payment method, discount terms and notes. Mass changes run as a background job.

**Credit management:**
- **Credit account:** business partner and credit segment, analyst, collateral and credit insurance (amount, validity), payment behaviour (DSO, oldest open item, days in arrears, dunned amount, average days late and to payment), aging grid and trend.
- **Credit decision documents:** release, reject, recheck, approve credit limit requests.

**Collections:**
- Collection accounts per customer and segment, with collection strategy and amount to be collected, contacts and notes.
- Actions on an invoice: create a promise to pay, create a dispute case, set a resubmission date, email the item.
- A promise to pay has a promised amount, date, paid amount, installments and state.

**Dispute cases:** coordinator, root cause, processing deadline, original and current disputed amount, paid, credited and written-off amounts, and invoices assigned or removed.

**Correspondence:** generate a statement or letter as PDF or XML and send it by print, fax or email with a template.

**Take into Algonova:** the two new modules (credit management, collections and disputes) should follow this shape. Payment-behaviour KPIs (DSO, average days late) belong in the Executive Intelligence KPI engine.

## 5. Payables and payments

**Payment requisitions** are a good fit for Saudi practice:
- Requisition: company, supplier, priority, requested amount, type, preferred payment method, planned payment date, payment reason and remark.
- It covers open items and bills of exchange.
- The strategy history logs each approval step.

Actions: submit, approve, reject, withdraw, void and reverse.

**Automatic payments:**
- Each run has a date and ID and goes proposal → revise → payment.
- Revising the proposal lets the user block or unblock invoices, reallocate them to a new payment, change the discount, change the house bank or payment method, and recalculate withholding tax.
- Exceptions and an error log are kept, and outputs are payment media, payment orders and pre-notifications.

**Payment approval rules:**
- Rule → items per approval category with default limit, limit per currency, and approver groups.
- Actions: submit, approve, reject, revoke. A rule change needs approval itself, which matches our "approval for the change itself" principle.

**Bank statements:**
- Statement header (bank, house bank account, number, date, status) → items (value date, posting rule, interpretation algorithm, partner, G/L, memo line, note to payee).
- Statements can be uploaded from a spreadsheet, then posted, reversed or copied, and they update the cash position.

**Take into Algonova:**
- Payment requisition → approval → payment run with proposal review.
- Payment approval rules with per-currency limits and approver groups.
- Bank statement import with posting rules and interpretation, matching to open items.

## 6. General ledger and controlling

**Journal entry:**
- Header with entry type, journal entry date, posting date, company and approval status.
- Items carry an account-assignment segment (cost centre, profit centre, functional area, business area, WBS, fund, segment), a profitability segment (product, customer group, sales organisation and so on), tax lines (code, rate, base) and withholding tax.
- Item notes and attachments.
- Postings are recorded in up to eight currency types (local, group and others).

Actions: simulate, post, reverse (single and mass), T-account view and related documents.

**Recurring entries:** a recurrence pattern (calendar day or day of fiscal period, every N periods, start and end, number of occurrences) with a posting worklist and status per occurrence.

**Journal entry verification:** a "General Journal Entry Verification" workflow, so entries can need approval before posting.

**G/L account master:** chart of accounts, balance sheet or P&L type, account group, sample account, functional area, posting, planning and creation blocks, financial statement version assignment, and a full change history. The master can be mass-copied to another company or chart.

**Cost centres:** validity periods (a new period is created rather than the record being changed), category, responsible person and department, standard hierarchy node, and a change document. Labels are kept in several languages.

**Internal orders:** order type and category, statistical flag, responsible cost centre, profit centre, status.

**Budget documents (cost centre budgets):** a budget document with sender and receiver items for transfers. Each has a budget type and process (original, supplement, return, transfer), a status and reversal.

**Take into Algonova:**
- Journal-entry approval as an optional workflow.
- Recurring entries with an occurrence worklist.
- Dated validity on cost centres and other master data.
- Budget transfer documents with sender and receiver.
- The profitability segment equals our generic dimensions (Triosuite pattern, confirmed).

## 7. Fixed assets, inventory, master data

**Fixed assets:**
- Asset and sub-number, asset class with its screen layout, and validity per depreciation area and ledger.
- Several assets can be created at once, and usage objects support unit-of-production depreciation.

**Physical inventory:**
- Document: plant, storage location, planned and actual count date, posting block, count and adjustment status.
- Items: material, bin, batch and stock type.
- Serial-number counting.

Actions: post differences per document or item, start a recount, print.

**Business partner:**
- One partner with customer and supplier extensions: account group, blocks (posting, delivery, billing, order, purchasing, payment), VAT liability, alternative payer or payee.
- Roles and relationships; checks and duplicate detection run before saving.

**Product master:** a large set of views (sales, plant, MRP, valuation, storage and so on), maintained through drafts.

**Take into Algonova:** a party with role extensions and blocks per role, which matches our party design. Asset creation of several assets at once. Count and recount in physical inventory.

## 8. Projects and portfolio

Portfolio → portfolio items and initiatives → projects with phases, checklists, phase approvals, reviews, staffing and resource pools. My Projects shows the project manager, start date, main milestone and priority. Tendering at the reviewed company is a custom project type.

**Take into Algonova:** portfolio → project → phase gates with approval, as listed in the findings.

## 9. Approvals inbox and workflow configuration

**My Inbox task:**
- Title, priority, status, created by and date, processor, substituted user.
- Start and completion deadlines, expiry, escalation flag.
- Support for comments, attachments, claim and release.

Actions: claim, release, forward, decide (with decision options and reason options), set priority, comment, confirm, resubmit, and substitution rules.

**Flexible workflow scenarios** on the system include:
- **Procurement:** purchase requisition, purchase order (10 workflows), RFQ, supplier quotation, purchase contract, scheduling agreement, service entry sheet (6 workflows), supplier invoice, supplier confirmation, sourcing project and awarding.
- **Finance:** general journal entry verification, PO accrual review.
- **Other:** maintenance order, condition contract, settlement documents, quality tasks.

Most documents in use have one workflow per company or department plus an automatic-release fallback. The structure is in `sap-fiori-findings.md` §2.

**Take into Algonova:**
- The inbox task model: claim, release, forward, decision with reason codes, substitution, resubmit (snooze) and escalation flag. Add it to the workflow engine's inbox.
- One workflow catalogue per document type, ordered, with a fallback.

## 10. Patterns that apply to every module

- **Draft handling:** every editable object has a draft (has draft, created and changed on) so users can leave and return.
- **Dynamic field, action and method control:** each record says which fields are editable and which actions are allowed in its current state. In our metadata engine, this is the field rules and the allowed actions per status.
- **Change documents** on master data (old and new value, by whom, when). We already plan this as an audit per field.
- **Output records** on documents (type, channel, recipient, form, status, resend).
- **Mass change through a background job with a result**, never a blocking screen.
- **Simulation before posting**: journal entries, invoices, notices, renewals, billing plans.
- **Validity periods** on master data and conditions instead of overwriting.
