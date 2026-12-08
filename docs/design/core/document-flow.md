# Document flow — تسلسل المستندات

| | |
| --- | --- |
| **Layer** | Core service (`core/docflow`) |
| **Phase** | 03 (Engine): registry, links and flow view; copy rules are used from phase 04 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0005) |
| **Replaces in architecture** | §7 "Documents" point 4 ("a link to the document it came from") points here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0005) |

## 1. Purpose and scope

Business documents come in chains: a quotation becomes an order, the order is delivered, the delivery is invoiced, and the invoice is paid. Document flow records every link in those chains, at header and line level. It shows the whole chain on any document, and it tells a module how much of a document is still open to follow up.

**In scope**
- The **document type** catalogue and the **document registry** (a thin index of every document).
- **Links** between documents and lines, with their kind, quantity and amount.
- **Copy rules** ("create from"): which document can be created from which, with what fields.
- **Follow-up status:** open, partly followed or fully followed, with tolerances.
- Cancellation and reversal in the chain.
- Links across companies.
- The flow view on every document, and the process map.

**Out of scope**
- Each module's own business logic: pricing, stock, posting.
- Workflow: approvals stay with each document.
- Related lists of masters (a party's documents): these are screen-engine related lists.

**Depends on:**
- the kernel
- identity (to hide documents a person may not see)
- the screen engine (the flow panel)
- numbering (document numbers shown in the flow)

**Used by:** sales, purchasing, inventory, finance, HR, projects, service — every module with documents.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/document-flow.md`).

## 3. Concepts

```mermaid
flowchart LR
  Q[Quotation<br/>QT-2026-0101] -->|becomes| O[Sales order<br/>SO-2026-0088]
  O -->|delivered by| D1[Delivery<br/>DN-2026-0140]
  O -->|delivered by| D2[Delivery<br/>DN-2026-0152]
  D1 -->|invoiced by| I[Invoice<br/>INV-2026-000231]
  D2 -->|invoiced by| I
  I -->|paid by| R[Receipt<br/>RC-2026-0310]
  I -->|reversed by| CN[Credit note<br/>CN-2026-000012]
```

- **Document type:** declared by the module that owns it, for example `sales.quotation`, `sales.order`, `inventory.delivery`, `finance.invoice` or `finance.receipt`. It holds labels in both languages, the owning module, whether it has lines, and the screen that opens it. Document types are global.
- **Document registry entry:** one row per document. It holds:
  - the type, the record id and the number
  - the date and the status
  - the party, the branch
  - the currency and the total
  - the follow-up status

  The owning module keeps it current in the same transaction as its own change. Search across all documents and the flow view read the registry, so they never query each module's tables.
- **Link:** from a source document (and optionally a source line) to a target document (and optionally a target line). It has a **kind**, and for line links the **quantity** and/or **amount** carried.

| Kind | Arabic | Meaning | Example |
| --- | --- | --- | --- |
| becomes | يتحول إلى | The target replaces the source as the next stage | Quotation → order |
| fulfils | ينفذ | The target carries out part or all of the source | Order → delivery; PO → goods receipt |
| invoices | يفوتر | The target bills the source | Delivery → invoice; timesheet → invoice |
| settles | يسدد | The target pays or clears the source | Invoice → receipt |
| returns | يرجع | The target returns goods or service of the source | Delivery → return |
| reverses | يعكس | The target undoes the source | Invoice → credit note; journal → reversal |
| references | يشير إلى | Information only; no quantity | Ticket → job |
| mirrors | يقابل | Intercompany pair (§4.5) | Sales invoice of A ↔ purchase invoice of B |

- **Copy rule:** declared by the **target** module. It says:
  - which source types it can be created from, and with which link kind
  - which header and line fields are copied
  - how the open quantity or amount is computed
  - whether one target may take several sources (several deliveries on one invoice)
  - the allowed over-follow tolerance
- **Follow-up status** of a source line: *open*, *partly followed* or *fully followed*. It is computed from its links of the kinds that consume it, net of returns and reversals. The document's status is the summary of its lines.

## 4. Business processes

### 4.1 Create a document from another

```mermaid
flowchart TD
  A[User on source document:<br/>Create invoice from delivery] --> B[Copy rule for target type]
  B --> C[Show source lines with<br/>open quantity / amount]
  C --> D[User picks lines and quantities]
  D --> E[Target module command creates the draft]
  E --> F[docflow.link in the same transaction<br/>header + line links]
  F --> G[Registry: source follow-up status updated]
```

1. From a source document, or from a target's "Add from …" button, the user picks the source documents and lines. Only lines with an open quantity or amount above zero are offered.
2. The target module's command creates the target, copying fields as its copy rule says.
3. In the same transaction, it calls `docflow.link(...)` for the header and each line. The links are checked:
   - same company (or a mirror pair)
   - the source is in a status that allows following (normally *approved* or *posted*)
   - the quantity does not exceed the open quantity plus tolerance
4. The source's follow-up status is recomputed in the registry.

A target that is still a draft already holds its quantity, so two drafts cannot together over-follow one source. Cancelling the draft releases it.

### 4.2 Cancel or reverse

- A **draft** target that is cancelled marks its links inactive. The source's open quantity is restored.
- A **posted** target is never edited. It is undone by a **reversing** document (credit note, return, reversal journal) linked with `reverses` or `returns`. The original stays in the flow, marked reversed. The source's open quantity is restored only as far as the reversal goes.
- A **source** with active followers cannot be cancelled. The followers are cancelled or reversed first. The message lists them.

### 4.3 See the flow

Every object page of a document has a **Flow** panel:
- **Upstream** (where it came from) and **downstream** (what came after), as a tree or a graph.
- Each node shows the type, number, date, status, total and follow-up status. It opens the document.
- **Documents the person may not see** appear as "Restricted document (Delivery)", with no number or amount.
- Optionally, per link kind, the attachments and notes of linked documents can be shown in the panel (for example, the purchase order's attachments on the goods receipt).
- A line view shows, for one line, every quantity that followed it.

### 4.4 Process map

From the declared copy rules, the platform draws the **process map** of each module (which document can follow which). It is shown in the module's overview and kept in step with the code automatically.

### 4.5 Across companies

When company A invoices company B of the same group, A's sales invoice and B's purchase invoice are linked with `mirrors`. Each company sees only its own document in the flow, and a node "Intercompany document in company B". Neither can open the other's document without a membership there.

## 5. Data model (`core` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **document_type** | key, module, label_en/ar, has_lines, screen, consuming_kinds | Global; declared in code |
| **document** | company, document_type, record_id, doc_no, doc_date, status, party, branch, currency, total, follow_status, updated_at | Registry; one row per document; unique (company, type, record_id) |
| **document_line** | company, document, line_record_id, line_no, product or item, quantity, unit, amount, open_quantity, open_amount, follow_status | Only for types with lines that can be followed |
| **document_link** | company, kind, source_document, source_line, target_document, target_line, quantity, unit, amount, currency, active, mirror_company | Links are never edited; a cancelled draft sets `active = false` |
| **copy_rule** | target_type, source_type, kind, field_map (json), multi_source, tolerance_key | Declared in code; companies may switch a rule off but not add one |
| **follow_tolerance** | company, document_type, percent, valid_from/to | Dated configuration (for example, 10% over-delivery) |

All company tables carry the standard columns and RLS on `company_id`. A link and both of its ends belong to the same company, except `mirrors` links, which are stored once per company, each pointing to its own side.

## 6. Rules

1. Links are written only by `docflow.link`, called inside the target module's command. A module never writes another module's tables. The link register is core-owned, so this is allowed.
2. A link never changes. Correction is by cancelling the draft or reversing the posted document.
3. The open quantity of a line is never negative. Over-following beyond the tolerance is rejected with the numbers shown.
4. Quantities are carried in the source line's unit. Amounts are carried in the source currency. A target in another currency records the rate used.
5. The registry is updated in the same transaction as the document. A nightly check compares it with each module's tables and reports any difference.
6. The flow respects permissions per node (§4.3). The person's row scope applies to each node.

## 7. Events

- `docflow.linked`, `docflow.unlinked`
- `docflow.followed` (a source line became partly or fully followed)
- `document.status_changed` (from the registry, for notify and analytics)

## 8. Screens and authority

**Screens**
- The Flow panel on every document.
- "Create from" and "Add from" dialogs.
- Document search across all types.
- The process map per module.
- Open items monitor: approved sources not yet followed, by age, for example orders not delivered or deliveries not invoiced.
- Follow tolerances.

**Who may change what**

| Role | May change |
| --- | --- |
| Platform owner | Document types and copy rules, in code |
| Company administrator | Switch copy rules off; set tolerances |
| Any user | Create from and link, within their permissions on both documents |

## 9. Migration

- Imported open documents are registered. Their links are rebuilt from the source columns of the earlier system where they exist.
- Documents imported only as history (closed) are registered without lines.

## 10. Acceptance checks for phase 03

1. A sample chain (request → order → receipt) created with copy rules shows the same flow upstream and downstream from every node.
2. Partial following: two deliveries of 60 and 40 against an order line of 100 make the line *fully followed*. A third delivery is refused.
3. Two drafts cannot together exceed the open quantity. Cancelling one releases its quantity.
4. A reversal restores the open quantity, and the flow shows the reversed node.
5. A source with an active follower cannot be cancelled. The message lists the follower.
6. A user without access to the invoice sees "Restricted document" in the flow, with no number or amount.
7. A mirror link between two companies shows each company only its own side.
8. RLS: company B cannot see company A's registry entries or links.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Registry in core:** keep a thin core registry of every document for search and flow (recommended), rather than each module answering flow queries itself.
2. **Default over-follow tolerance:** 0% for every document type; companies set it per type (for example, deliveries) as dated configuration (recommended).
3. **Drafts hold quantity:** a draft target holds its quantity against the source until it is cancelled (recommended), so parallel drafts cannot over-follow.
