# Tax management — إدارة الضرائب

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #30 Tax management (VAT, withholding)) |
| **Schema** | `tax` (extends `tax-codes.md`) |
| **Phase** | 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

`tax-codes.md` decides which code and rate apply to a line. This module collects the tax from every posted document, prepares the VAT return, settles the tax account, and handles withholding tax. It is a working paper and register; filing on the authority's portal stays manual in phase 05.

**In scope**
- The tax register built from posted lines.
- Filing periods from the dated filing profile; the VAT return working paper; adjustments.
- Settlement of the tax account and payment through payables.
- Input tax recovery factor, reverse charge, imports.
- Withholding tax on payments: rule, certificate, monthly report.

**Out of scope**
- Filing through the authority's interface and e-invoice clearance: later (ADR-0002).
- Real estate transaction tax and the real estate VAT exemption: seeded inactive in `tax-codes.md` until the tax adviser confirms.
- Zakat and income tax computation: not in this phase.

**Depends on:** `tax-codes.md`, `general-ledger.md`, `invoicing-and-receivables.md`, `payables.md`, `parties.md`.
**Used by:** `financial-statements.md`, dashboards.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Tax register | سجل الضريبة | Every taxed line with code, base, tax and date |
| Return | الإقرار | The periodic declaration to the authority |
| Output tax | ضريبة المخرجات | Tax charged on sales |
| Input tax | ضريبة المدخلات | Tax paid on purchases |
| Recovery factor | نسبة الاسترداد | The share of input tax that can be deducted |
| Withholding | الاستقطاع | Tax deducted from a payment |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/tax-management.md`).

## 3. Business processes

```mermaid
flowchart LR
  L[Posted lines] --> R[Tax register]
  R --> P[Return period<br/>open]
  P --> W[Working paper<br/>boxes with drill]
  W --> F[Prepared, filed<br/>on the portal]
  F --> S[Settlement entry]
  S --> PAY[Payment through payables]
```

### 3.1 The register
Each posted line with a tax code writes a register row: company, document, line, code, rate on the tax date, base, tax, direction (output or input), tax date, party tax number, currency and base amounts. Reversals and credit notes write negative rows. The register is a read model from ledger events and cannot be edited.

### 3.2 Periods
The filing profile (monthly or quarterly, dated) creates return periods. Status: **open**, **prepared**, **filed**, **paid**. Opening the next period is automatic.

### 3.3 The return working paper
1. Boxes are dated configuration (a box has a number, name in both languages, a formula over code and direction, and the source reference of the authority's form).
2. The working paper totals each box for the period in the company's base currency and shows each box's rows (drill to the register and from there to the documents).
3. **Adjustments** (for example input tax not recoverable, bad debt relief) are entered with a reason and attachment, and appear on a separate line.
4. A checklist before *prepare*: no draft documents in the period, tax account reconciled to the register, unmapped tax codes none.
5. **Filed** records the filing date and reference typed from the portal, locks the period's rows, and prints the working paper.

### 3.4 Settlement
Settlement posts output and input tax to the tax payable or refundable account for the period. Payment of a payable amount is a bill to the authority party paid through `payables.md`; a refund is a receipt from the authority.

### 3.5 Withholding tax
On a payment to a supplier covered by a rule (payment type, recipient residence, treaty reference), the amount is deducted at the dated rate and posted to the authority payable; the supplier gets a **withholding certificate** with base, rate and amount; a monthly report lists the deductions for filing.

### 3.6 Reverse charge and imports
For purchases from non-residents the code's reverse charge flag creates both the output and input sides in the register; both appear in the return.

### 3.7 Corrections after filing
A filed period is never reopened. A correction found later is entered in the **next open period** as an adjustment linked to the original period, with the reason.

## 4. Data model (`tax` schema, additions)

| Object | Key fields | Notes |
| --- | --- | --- |
| **register_row** | company, period, document, line, tax_code, rate, base, tax, direction, tax_date, party, currency, base_amount_company | Read model; append-only |
| **return_period** | company, kind, starts_on, ends_on, status, prepared_by/at, filed_on, filing_ref, paid | |
| **return_box_definition** | country, number, name_en/ar, formula, form_ref, valid_from, valid_to | Dated configuration |
| **return_box_value** | period, box, amount, rows count | Snapshot at *prepare* |
| **adjustment** | period, box, amount, reason, attachment, linked_period | |
| **recovery_factor** | company, period, factor, basis, source_ref, approved_by | Dated |
| **withholding_deduction** | payment, supplier, base, rate, amount, certificate_no, month | |

## 5. Rules and calculations

1. **Exact decimals;** tax per line from the rate valid on the tax date; rounding per line.
2. **Tax date:** the supply date, else the invoice date, stored on the line.
3. Output tax on credit notes reduces the period in which the credit note is dated.
4. **Recovery:** recoverable input tax = input tax × the period's recovery factor (1.0 unless partly exempt supplies exist); not-recoverable part posts to cost.
5. **Return boxes** and recovery factor are dated configuration with a source; none is a constant in code (CLAUDE.md rule 6).
6. Amounts per company in its base currency; no consolidation of tax across companies.
7. A filed period's rows and values are immutable.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Return preparation sign-off | company, period, net payable | Finance manager |
| Tax adjustment | amount, box | Finance manager |
| Recovery factor change | company, period | Finance manager, then owner |

**Events published:** `tax.period.opened`, `.prepared`, `.filed`, `.paid`, `tax.adjustment.recorded`, `tax.withholding.deducted`.
**Listens to:** `ledger.entry.posted`, `ar.invoice.issued`, `ap.bill.posted`, `ap.payment.recorded`.

## 7. Screens, reports and KPIs

**Screens:** tax register (filters by code, direction, party, period), return periods list, **return working paper** (boxes, drill, adjustments, checklist, prepare and file), settlement page, withholding deductions and certificates, recovery factors, upload (opening tax figures if cut-over is mid-period).
**Print outputs:** VAT return working paper (both languages), withholding certificate, monthly withholding report, tax register extract.
**KPIs:**

| KPI | Formula |
| --- | --- |
| VAT payable (or refundable) this period | Output tax − recoverable input tax ± adjustments |
| Return due in days | Due date − today for the open period |
| Unrecovered input tax | Input tax × (1 − factor) |
| Tax lines without a code | Count of lines posted without a valid code |
| Withholding deducted this month | Total per currency |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Tax accountant | Read register, prepare working paper, adjustments, certificates |
| Finance manager | Sign off, recovery factor, file record |
| Auditor | Read with history |
| Tax adviser (external, support access) | Read register and working paper through a time-boxed grant |

## 9. Data migration and import

If cut-over is mid-period, the opening tax position for the open period is uploaded by box. Filing history stays in the current books. Reconciliation: the register total for the first period equals the ledger tax accounts.

## 10. Acceptance checks

1. A sales invoice of 1,000.00 at 15% and a purchase bill of 400.00 at 15% give output 150.00, input 60.00 and payable 90.00 in the working paper, each box drilling to its rows.
2. A credit note dated in the next period reduces that period's output.
3. A filed period cannot change; a correction goes to the next period as an adjustment with reason.
4. A recovery factor of 0.8 books 20% of input tax to cost.
5. A reverse charge purchase shows output and input in the same period.
6. A withholding deduction produces a certificate and appears in the monthly report.
7. A line posted without a valid tax code appears in the *without a code* KPI and blocks *prepare*.
8. RLS: company B cannot read company A's register, periods, adjustments or deductions.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **The return is prepared here and filed by hand on the authority's portal in phase 05.** *Recommended:* build the working paper, lock and print it, record the filing reference; connect filing when e-invoicing is built (ADR-0002). The alternative waits for the filing connection before phase 05 can replace the current books for tax, which delays the parallel run.
2. **Input tax recovery as a dated factor.** *Recommended:* a factor per company and period, default 1.0, changed only with the finance manager and owner; the tax adviser confirms any real estate or exempt-supply case before the factor changes. The alternative computes it automatically from exempt sales, which cannot be done safely until the adviser confirms the rules.
3. **Tax date is the supply date, falling back to the invoice date.** *Recommended:* store both and use the supply date for the period. The alternative uses the invoice date only, which misplaces tax for services supplied in a different month.
