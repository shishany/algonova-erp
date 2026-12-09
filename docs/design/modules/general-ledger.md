# General ledger — الأستاذ العام

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #25 General ledger, #26 Dimensions and cost centres, #37 Multi-currency and revaluation, #40 Revenue recognition and deferrals) |
| **Schema** | `ledger` |
| **Phase** | 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0010) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0010) |

## 1. Purpose and scope

The ledger is the one set of books of each company. Every invoice, receipt, bill, payment, depreciation and payroll run ends here as a posted entry that is never edited, only reversed. The statements, the tax return and the dashboards read from it. This specification covers the chart of accounts, journals, the posting service that every other module calls, periods and close, foreign currency, and deferrals.

**In scope**
- Chart of accounts per company, built from an Algonova template and mapped to a group chart.
- Journal types, manual journals, recurring and allocation journals.
- The **posting service**: events from other modules become balanced entries through posting profiles.
- Dimensions on every line (branch, cost centre, business line, project, party, product, employee, asset).
- Periods per module, soft close and close, year-end close, opening balances.
- Foreign currency lines, realised differences, period-end revaluation.
- Deferral schedules for revenue and prepaid expenses.

**Out of scope**
- Statements and the close checklist: `financial-statements.md`.
- Consolidation and intercompany: `consolidation.md`.
- Sub-ledgers (receivables, payables, assets, banks) keep their own records and post through this service.

**Depends on:** the core (commands, numbering, workflow, audit, dated configuration), `organisation.md` (dimensions, fiscal calendar), `currencies-and-rates.md`, `tax-codes.md`.
**Used by:** every finance module, supply chain and people (later), reporting.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Account | حساب | A line of the chart that holds a balance |
| Journal entry | قيد يومية | A balanced set of lines posted together |
| Posting profile | ملف الترحيل | The rules that choose accounts for a business event |
| Dimension | بُعد | A tag on a line used for analysis: cost centre, business line and so on |
| Period | فترة | A month of the company's fiscal calendar |
| Reversal | عكس القيد | A new entry that mirrors a posted one; the original stays |
| Deferral | تأجيل | An amount spread over later periods |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/general-ledger.md`).

## 3. Business processes

```mermaid
flowchart LR
  E[Event from a module<br/>invoice, receipt, bill, run] --> P[Posting profile<br/>chooses accounts]
  P --> J[Balanced entry]
  J --> C{Period open?}
  C -- yes --> POST[Posted]
  C -- no --> X[Source command refused<br/>with the reason]
  POST -. mistake .-> R[Reversal entry]
  M[Manual journal] --> A{Approval}
  A --> J
```

### 3.1 Chart of accounts
1. A new company gets the Algonova template chart (assets, liabilities, equity, income, expenses) with account types and a cash flow category per account (`financial-statements.md`).
2. The company adds accounts under group accounts. An account has a type, a normal side, whether it is a control account (only its sub-ledger may post to it), allowed dimensions (required, optional, not allowed), and currency rule (base only, any, or one named currency).
3. Every account is mapped to one **group account** (needed by `consolidation.md`). An unmapped account cannot be used after the cut-over date.
4. Accounts are deactivated, never deleted. An account with postings cannot change type.

### 3.2 Posting
1. A module command (for example `ar.invoice.post`) calls `ledger.post` with the event, the source (type, id, version), the lines' business data and the business date.
2. The **posting profile** resolves each account from: the event, the party group, the product category, the business line and the tax code. The first matching rule wins; a missing rule fails the source with a message naming the missing rule.
3. The service builds the entry, checks it balances in the transaction currency and in the base currency, checks the period and the dimension rules, and writes it **in the same database transaction as the source**. There is no unposted state between a source and its entry.
4. Posting is idempotent: the same (source type, id, version) never posts twice.
5. A posting **preview** is available on every document before it is submitted.

### 3.3 Manual, recurring and allocation journals
- A manual journal needs a journal type, a reason, an attachment when above the dated threshold, and goes through approval by amount and account class.
- A **recurring journal** template creates entries on a schedule (rent accrual, for example).
- An **allocation journal** spreads an amount over dimensions by percentage from a date, for example head office cost over business lines.

### 3.4 Reversal and correction
Posted entries are never edited. A reversal creates a mirror entry dated in an open period (the original date if open, else the first open day), linked both ways. A correction is a reversal plus a new entry.

### 3.5 Periods and close
- Each fiscal month has a state per module group (ledger, receivables, payables, assets, banks): **open**, **soft-closed** (finance users only) or **closed** (nobody; reopening is itself approved and audited).
- The year-end run creates the closing entry of income and expense accounts to retained earnings and opens the next year with carried balances. Rerunning is by reversal.
- The close checklist is in `financial-statements.md` §3.6.

### 3.6 Foreign currency
1. Each line keeps the transaction amount, currency, rate, rate date and source, and the base amount (`currencies-and-rates.md` §4).
2. **Realised difference** is posted when a settlement clears an open item at a different rate than the item.
3. **Revaluation** runs per company at period end for open monetary items and foreign-currency bank balances, at the period-end rate. The difference posts to the unrealised difference account and is reversed on the first day of the next period. Pegged pairs (SAR, JOD, OMR to the dollar) revalue at the peg.
4. Totals across currencies are never added without a dated rate (CLAUDE.md rule 5).

### 3.7 Deferrals (revenue and prepaid expense)
1. A document line can carry a **deferral schedule**: start, end, method (daily, monthly, milestone), balance sheet account.
2. A monthly job posts each period's release (revenue or expense) and marks the row done. Amending the document reverses the unreleased part and creates a new schedule.
3. Schedules by subscription and agreements come from `agreements-and-renewals.md`.

## 4. Data model (`ledger` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **account** | code, name_en/ar, type (asset, liability, equity, income, expense), normal_side, parent, group_account, is_control, control_source, currency_rule, dimension_rules, cash_flow_category, valid_from, valid_to | Unique code per company |
| **group_account** | code, name_en/ar, type, parent | Group chart; owned by the parent company, shared (`consolidation.md`) |
| **journal_type** | key, name_en/ar, series (numbering), allowed sources, approval scenario | Value rows |
| **entry** | number, company, journal_type, entry_date, period, source_type, source_id, source_version, memo, status (posted, reversed), reverses_entry, reversed_by | Fill-once after posting |
| **line** | entry, line_no, account, debit, credit (exact decimals), currency, amount_tx, rate_to_base, rate_date, rate_source, branch, cost_centre, business_line, project, party, product, employee, asset, tax_code, description | Dimension columns are plain columns, not separate rows |
| **posting_rule** | company or global, event, party_group, product_category, business_line, tax_code, debit_account, credit_account, role, order, valid_from, valid_to | Dated configuration |
| **period** | company, fiscal_year, no, starts_on, ends_on, state per module group | |
| **recurring_template**, **allocation_template** | lines, schedule, percentages by dimension, valid_from/to | |
| **deferral_schedule** and **deferral_row** | source line, start, end, method, amount, balance_account, row period, state | |
| **balance** (read model) | company, account, period, dimensions, debit, credit | Refreshed on post |

## 5. Rules and calculations

1. **Exactness.** Amounts `numeric(19,4)`, rounded to the currency's decimals once per line; no floats.
2. **Balanced.** Each entry balances in the transaction currency per currency group and in the base currency. A rounding difference up to the dated tolerance goes to the rounding account.
3. **Control accounts** accept postings only from their sub-ledger source.
4. **Dimensions** required by the account must be present and valid on the entry date (`organisation.md` §5 rule 3).
5. **Business dates** are Riyadh dates (CLAUDE.md rule 6). The posting date is never in a closed period.
6. **Reversal only.** No update or delete on `entry` or `line` after posting; database guard tests enforce this.
7. **Group mapping** is checked when the company's first entry is posted after cut-over.
8. **Tolerances, thresholds and account roles** (rounding, unrealised difference, retained earnings) are dated configuration with a source.

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Manual journal | company, journal type, total (base), account class, period state | Finance manager above the dated threshold |
| Reopen a period | company, module group, period age | Finance manager, then owner |
| Year-end close | company, year | Finance manager |

**Segregation of duties (starter rules, *warn*):** the person who posts a manual journal does not approve it.

**Events published:** `ledger.entry.posted`, `.reversed`, `ledger.period.softclosed`, `.closed`, `.reopened`, `ledger.revaluation.posted`, `ledger.deferral.released`.
**Listens to:** every finance module's posting request; `org.cost_centre.confirmed`.

## 7. Screens, reports and KPIs

**Screens:** chart of accounts (tree and list), account page with its balance by period, journal entries list and entry page (lines, dimensions, source link, reversal link), manual journal form with posting preview and balance bar, recurring and allocation templates, posting rules with a test box (event in, accounts out), periods monitor, revaluation and deferral jobs, general ledger report by account, party and dimension, upload pages (opening balances, accounts, entries).
**Print outputs:** journal voucher (both languages).
**KPIs:** postings blocked by a missing rule (count), unmapped accounts (count), entries posted this period, open periods older than 40 days, revaluation difference.

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Accountant | Post manual journals, templates, read all |
| Finance manager | Approve journals, soft close, posting rules, accounts |
| Owner | Reopen periods (approval), read all companies |
| Auditor | Read everything with history |
| Business line admin | Read entries tagged to their business line (net balances only) |

Row scope: *Company*; *Business lines* for business line admins. Bank and payroll accounts are field-restricted to finance.

## 9. Data migration and import

Upload templates: chart of accounts, group mapping, opening balances (per account, party and dimension), journal entries. Cut-over: one opening entry per company at the cut-over date, from the trial balance and open items of the current books; history stays there. Reconciliation: opening trial balance equals the source trial balance per company and currency.

## 10. Acceptance checks

1. An unbalanced entry is rejected by the database as well as the command; a 0.01 difference within tolerance posts with a rounding line.
2. A posted entry cannot be updated or deleted by any role, including the service role in tests.
3. The same posting request sent twice creates one entry.
4. A source whose posting fails (missing rule) is not saved.
5. Posting into a closed period is refused, and a soft-closed period accepts only finance users.
6. A reversal in a later month links both entries and nets the balance to zero.
7. Revaluation at a non-peg rate posts a difference that is reversed on the first day of the next period.
8. A deferral over 3 months of 1,000.00 releases 333.33, 333.33, 333.34.
9. RLS: company B cannot read company A's accounts, entries, lines, rules or periods.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **One chart template and a group chart.** Each company starts from one Algonova template, every account maps to a group account, and local statutory presentation (Saudi Arabia, Jordan, Oman) is dated mapping data. *Recommended:* it makes consolidation exact and lets a new country add a mapping, not a chart. The alternative lets each company design its own chart and map later, which delays consolidation.
2. **Posting is part of the source, with a preview.** A document and its entry are saved together, and a missing rule stops the document with a clear message. *Recommended:* the books can never lag the documents. The alternative posts in batches, which leaves documents without entries.
3. **Soft close by module group.** Finance can keep posting adjustments in a soft-closed month while operations are locked out. *Recommended:* it matches how the month is really closed. The alternative is a single closed or open flag per month.
