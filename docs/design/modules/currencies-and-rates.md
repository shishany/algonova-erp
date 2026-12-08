# Currencies and rates — العملات وأسعار الصرف

| | |
| --- | --- |
| **Group** | Master data and finance (`docs/module-catalogue.csv` #2 currencies and the rate part of #37) |
| **Schema** | `core` (currencies are a global table; rates are company data) |
| **Phase** | 04 (catalogue, company currencies, dated rates, conversion); revaluation and gains / losses with finance in 05 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0007) |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0007) |

## 1. Purpose and scope

Every amount in Algonova ERP keeps its currency, and no total crosses currencies without a dated rate (`data-model-conventions.md` §9). This specification gives the currencies, the rates and the one conversion function every module uses, so that a converted amount can always be explained: which rate, of which type, from which date and source.

**In scope**
- The global currency catalogue (ISO 4217) with decimals and Arabic names.
- Company currencies: the base currency (fill-once, phase 02) and the other currencies a company may use.
- Rate types: daily, month-end, budget, agreed.
- Dated exchange rates with their source; pegs as dated configuration.
- The rate lookup rule, cross rates through a peg or the base currency, the maximum age of a rate.
- The conversion function and what a document stores when it converts.
- Rate entry, upload and (later) a rate connector.

**Out of scope**
- Revaluation of open items and balances, realised and unrealised gains and losses, and their accounts: finance (phase 05), which uses the month-end rates from here.
- Group consolidation (translation of statements): finance (later).
- Formatting amounts on screen: `@algonova/i18n` (phase 01).
- Payment in a currency other than the invoice's: cash and banks (phase 05).

**Depends on:** the core (commands, audit, dated configuration, record sharing, jobs), `organisation.md` (group of companies).

**Used by:** every module with money in more than one currency: price lists, CRM quotations and agreements (phase 04), finance (05), purchasing (06), payroll for non-SAR components (07), reporting (group totals).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Currency | عملة | An ISO 4217 currency, for example SAR, JOD, OMR, USD, EUR |
| Base currency | العملة الأساسية | The company's own currency (SAR for Algonova Saudi Arabia, JOD for Jordan, OMR for Oman). Its books are kept in it |
| Document currency | عملة المستند | The currency a document is issued in |
| Rate | سعر الصرف | How many units of the *to* currency equal one unit of the *from* currency on a date |
| Rate type | نوع السعر | *Daily* (for documents), *month-end* (for revaluation), *budget* (for plans), *agreed* (fixed in a contract) |
| Peg | ربط ثابت | A rate fixed by a central bank (for example 3.75 SAR per USD), held as dated configuration with its source |
| Cross rate | سعر متقاطع | A rate derived from two other rates through a common currency |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/currencies-and-rates.md`).

## 3. Business processes

### 3.1 Choosing a company's currencies

1. The base currency is set when the company is created (phase 02) and is **fill-once**.
2. A finance user activates the other currencies the company trades in (for example USD and EUR for Algonova Saudi Arabia). Only active company currencies can be chosen on documents and price lists.
3. A currency is deactivated only when no open document or active price list uses it.

### 3.2 Entering rates

1. A finance user enters rates per type, from-currency, to-currency and date: daily rates on working days, the month-end rate on the last day of each month, budget rates once per budget version.
2. A rate is entered in the direction the source publishes it (for example 1 USD = 3.75 SAR) and stored as entered; the inverse is derived when needed (§5 rule 3).
3. Each rate records its **source** (central bank bulletin, bank quotation, agreement, peg, upload) and an optional reference or link.
4. A rate, once used by a document, is never changed. A correction is a new rate for the same date with a higher sequence and a reason; documents that used the old one keep it, and finance decides whether to reverse and re-issue them.
5. **Upload:** a file with date, type, from, to, rate and source, through the integration service's import (dry run, error report).
6. **Connector:** a scheduled rate feed is built only when the owner approves a source (no paid service without approval). Until then, daily rates for the pegged currencies come from the peg (§3.3) and others are entered or uploaded.

### 3.3 Pegs

1. A peg is dated configuration: from-currency, to-currency, rate, valid from / to, source reference (the central bank's statement) and approval. Delivered pegs: USD → SAR 3.75 (Saudi Central Bank), USD → JOD 0.709 (Central Bank of Jordan), USD → OMR 0.3845 (Central Bank of Oman), each with its source reference to be confirmed by finance.
2. When no rate of the requested type exists for a pegged pair, the peg answers, and the document records "peg" as the source.
3. Pegs are also the preferred path for cross rates between the three base currencies (for example JOD → SAR through USD).

### 3.4 Converting an amount

1. A module calls `core.convert(amount, from, to, date, rate_type, company)` (or `core.rate(...)` for the rate alone).
2. The function finds the rate by the lookup rule (§5 rule 2). If none is found, it fails with a message naming the pair, type and date; the document cannot be submitted until a rate is entered.
3. The document stores what was used (§4). Every later screen, print and report reads the stored rate, never a fresh lookup.
4. A user with the right may type a rate on a document (for example the rate actually applied by the bank). It is recorded as source *manual* with the user, and a deviation from the looked-up rate above a tolerance (default 2%, dated configuration) needs approval through the document's workflow.

### 3.5 Group rates

Rates are entered once in the group's parent company and are **shared** with every company of the group (record sharing, ADR-0005). A group company may enter its own rate for a pair, type and date; its own rate wins over the shared one for that company only.

## 4. Data model (`core` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **currency** | code (ISO 4217, char(3)), numeric_code, name_en/ar, symbol_en/ar, decimals (0–4), active | Global table (`global: currency catalogue`). Decimals: SAR 2, USD 2, EUR 2, JOD 3, OMR 3, KWD 3, BHD 3 |
| **company_currency** | company, currency, is_base, active, rounding_override (optional, for cash rounding) | One base per company; base is fill-once |
| **rate_type** | key (daily, month_end, budget, agreed), name_en/ar, max_age_days, requires_exact_date | Global list; max age and exactness are dated configuration per company |
| **exchange_rate** | company (owner: the parent for group rates), rate_type, from_currency, to_currency, rate_date, sequence, rate (numeric(19,9)), source (bulletin, bank, agreement, peg, upload, manual, connector), source_ref, reason (for corrections), entered_by | Unique per company, type, pair, date and sequence; never updated after first use |
| **peg** | from_currency, to_currency, rate, valid_from, valid_to, source_ref, approved_by | Dated configuration (`core.config_value` pattern), global with company override |
| **rate_budget_version** | company, budget version key, from, to, rate | Budget rates per budget version (used by budgets in phase 05) |

**Fields a converting document stores** (header, or line when lines may differ):

| Field | Meaning |
| --- | --- |
| `currency` | The document currency |
| `rate_to_base` | Rate used (numeric(19,9)), one unit of document currency in base currency |
| `rate_date`, `rate_type`, `rate_source`, `rate_ref` | Where the rate came from (`rate_ref` points to the exchange_rate row, the peg, or says *manual*) |
| `amount_base` columns | Base-currency amounts next to the document-currency amounts, rounded to the base currency's decimals |

## 5. Rules and calculations

1. **Exactness.** Rates are `numeric(19,9)`; amounts are `numeric(19,4)` (ADR-0005) and rounded to the currency's decimals once, when a document line or total is computed in that currency. No float anywhere.
2. **Lookup rule.** For a type, pair and date: the company's own rate with the greatest sequence on the latest date **on or before** the requested date; else the group's shared rate by the same rule; else the peg valid on the date; else a cross rate (rule 4); else failure. A rate older than the type's **maximum age** is not used (daily: 7 days; month-end: must be the last day of the requested month; budget and agreed: no age limit). Maximum ages are dated configuration.
3. **Inverse.** If only B→A exists, A→B = 1 ÷ rate(B→A), computed at 9 decimals with round-half-even, and recorded as *derived (inverse)*.
4. **Cross rate.** If neither direction exists, the rate is derived through the company's base currency, then through USD when both currencies are pegged to it: rate(A→C) = rate(A→X) × rate(X→C). The document records *derived (cross)* with both legs' references.
5. **Same currency** converts at exactly 1, with no rate stored.
6. **Converting a total:** convert each line, round each to the base currency's decimals, then sum. A header total in base currency is the sum of the rounded lines; a rounding difference against converting the total directly is kept on the document as *conversion rounding* (finance posts it in phase 05).
7. **No cross-currency totals** in lists and reports: amounts are grouped by currency, or converted at a rate the report names with its date and type (reporting service).
8. **Agreed rates:** an agreement or a contract may fix a rate for its life (type *agreed*, source *agreement*); documents created from it use that rate.
9. **Corrections never rewrite history** (§3.2 step 4).
10. **Dates** are Riyadh business dates. The rate date of a document is its document date unless a module states otherwise (for example the posting date in finance).

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Peg change | pair | Finance manager, then company administrator |
| Rate correction (a rate already used by documents) | pair, type, number of documents affected | Finance manager |
| Manual rate on a document beyond tolerance | deviation %, amount in base currency | Part of the document's own scenario (a step template offered to every document type) |

**Events published:** `core.exchange_rate.entered`, `.corrected`; `core.rate.missing` (pair, type, date, requesting module, so the notifications service can tell finance); `core.peg.changed`; `core.company_currency.activated`, `.deactivated`.

**Listens to:** none in phase 04. From phase 05, finance's period close asks for month-end rates (`core.rate.missing` if absent).

**Jobs:** *Missing rates check* every working day at 09:00 Riyadh: for each active company currency and the daily type, warn finance if today's rate is missing and no peg covers it.

## 7. Screens, reports and KPIs

**Screens**
- **Currencies** (global catalogue, read-only for companies) and **company currencies** (activate, base shown locked).
- **Exchange rates** list (filters: type, pair, date range, source), with a grid entry for a day's rates and an upload page.
- **Rate history** chart and table per pair and type.
- **Pegs** (configuration, through approval).
- **Rate check** tool: pair, type, date → the rate the lookup returns and how (own, group, peg, inverse, cross).
- **Missing rates** worklist.

**Print outputs:** rate table for a date (for auditors), in both languages.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Missing daily rates | Working days in the period without a daily rate for an active non-pegged currency |
| Manual rate overrides | Documents with a manual rate ÷ documents in foreign currency |
| Average override deviation | Mean of absolute (manual ÷ looked-up − 1) |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Finance user | Enter and upload rates; activate company currencies; correct a rate (through approval when used) |
| Finance manager | Pegs; approve corrections and overrides |
| Any user | Read rates and use conversions on documents they may create |
| Document user with `<document>.rate.override` | Type a manual rate on that document type |
| Auditor | Read all rates, corrections and overrides |

## 9. Data migration and import

**Upload template:** exchange rates (date, type, from, to, rate, source, reference).

**Phase 04 migration:** Algonova's current operations data holds no rate history; prices and fees are in each company's own currency. Only the pegs and the month-end rates of the current year for USD and EUR are entered, from the central bank bulletins, so that the phase 05 parallel run has its rates.

## 10. Acceptance checks

1. A company's base currency cannot be changed once set; a non-active currency cannot be chosen on a document.
2. A SAR company converting 1,000.00 USD on a date with a daily rate of 3.7505 gets 3,750.50 SAR and stores the rate, its date, type, source and reference.
3. With no daily USD → SAR rate in the last 7 days, the peg 3.75 is used and recorded as *peg*.
4. JOD → SAR with no direct rate is derived through USD from the two pegs (3.75 ÷ 0.709 = 5.289139633) and recorded as *derived (cross)* with both legs.
5. A daily rate older than the maximum age is not used; the lookup fails with a message naming the pair, type and date, and `core.rate.missing` is published.
6. Correcting a rate already used creates a new sequence; the documents keep the old rate.
7. A total of three converted lines equals the sum of the rounded lines; the difference from converting the total is stored as conversion rounding.
8. A manual rate deviating more than 2% from the lookup requires approval.
9. A group company reads the parent's shared rates and its own rate wins for that company only.
10. RLS: company B outside the group cannot read company A's rates or company currencies; a group company reads only the rates shared with it.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Rate source until a feed is approved:** daily rates come from the pegs for USD-pegged currencies and are entered or uploaded by finance for the others; no rate feed is connected until the owner approves a source (decided, ADR-0007). The alternative is a paid rate service now.
2. **Group rates:** rates are entered once in the parent company and shared with the group, with a company override (decided, ADR-0007), rather than each company entering the same rates.
3. **Missing or old rates stop the document:** a foreign-currency document cannot be submitted without a rate no older than the type's maximum age (7 days for daily rates) (decided, ADR-0007), rather than silently using the last rate whatever its age.
