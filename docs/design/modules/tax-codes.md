# Tax codes — رموز الضرائب

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #30, the configuration part) |
| **Schema** | `tax` |
| **Phase** | 04 (tax codes, dated rates, determination, calculation on documents); 05 (tax register, VAT return, withholding on payments, posting); ZATCA Phase 2 deferred (ADR-0002) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0007) |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0007) |

## 1. Purpose and scope

Tax codes say what tax applies to a document line and at what rate. Rates, codes and the rules that choose them are **dated configuration with a source** (CLAUDE.md rule 6): they are never constants in code, a change is approved before it applies, and every document keeps the code, rate and amounts it used. Phase 04 needs this for quotations, agreements and price lists; finance adds the register and the return in phase 05.

**In scope**
- Tax authorities per country.
- Tax codes (VAT or sales tax, withholding tax) with dated rates, each mapped to its e-invoice category and exemption reason.
- Party tax status and product tax category (the values that `parties.md` and `products-and-services.md` store).
- Tax determination: from the company's country, the place of supply, the party's tax status and the product's tax category to a code.
- Exemption certificates on parties.
- The calculation on a document line, tax-inclusive prices, rounding, and what a document stores.
- Filing frequency per company (dated configuration).
- Seeds for Saudi Arabia (active) and for Jordan and Oman (inactive until those companies trade).

**Out of scope**
- The tax register, the VAT return, settlement and payment to the authority: phase 05.
- Tax accounts: finance posting profiles (phase 05) map each code to its accounts. Codes never hold accounts.
- Applying withholding tax on supplier payments: cash and banks (phase 05). The codes and rates are defined here.
- E-invoice clearance and reporting with ZATCA (Phase 2): deferred (ADR-0002); the fields it needs are kept from the first document.
- Customs duty: later, as its own code, when a client needs it.
- Applying the real estate transaction tax to a property sale: the property module (on demand), when a client sells real estate. The code, its dated rate and the VAT exemption of real estate supplies are seeded here (§5.1), inactive until the tax adviser confirms them.

**Depends on:** the core (dated configuration `core.config_value`, workflow, audit), `parties.md`, `products-and-services.md`, `organisation.md` (company country), `currencies-and-rates.md` (tax in a foreign-currency document).

**Used by:** every sales and purchase document (CRM quotations, agreements and job billing in phase 04; invoices and bills in 05), price lists (tax-inclusive), finance (05), POS (09).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Tax authority | الجهة الضريبية | The body a tax is paid to, per country (for example ZATCA in Saudi Arabia) |
| Tax code | رمز الضريبة | A named treatment, for example "VAT standard 15%", "VAT zero-rated export", "VAT exempt", "Withholding 5% services". Stable over time |
| Tax rate | نسبة الضريبة | The percentage of a code on a date. A code has dated rates |
| E-invoice category | فئة الفاتورة الإلكترونية | The category the code reports as on an electronic invoice: standard, zero-rated, exempt, outside scope |
| Exemption reason | سبب الإعفاء | The official reason code and text for zero-rated, exempt and outside-scope lines |
| Party tax status | الوضع الضريبي للطرف | Registered, not registered, exempt, outside scope, non-resident |
| Product tax category | الفئة الضريبية للمنتج | Standard, zero-rated (with its reason), exempt (with its reason), outside scope |
| Place of supply | مكان التوريد | Domestic, another GCC state, or outside the GCC, as the law defines it for the line |
| Reverse charge | الاحتساب العكسي | The buyer accounts for the tax instead of the seller (for example imported services) |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/tax-codes.md`).

## 3. Business processes

### 3.1 Maintaining codes and rates

1. Algonova delivers the codes, rates, categories, exemption reasons and determination rules for each supported country as **seed configuration** with its legal source (`source_ref`). Each company activates the countries it trades in.
2. A rate change (for example a new VAT rate from a date) is entered as a new dated rate row with its source, submitted, and approved by the *Tax configuration change* scenario. It applies to documents dated on or after its valid-from date, without touching earlier documents.
3. A company may add its own codes (for example a separate code to track a particular zero-rated activity) by copying a delivered code; it cannot change a delivered code's rate.
4. Codes are deactivated, never deleted.

### 3.2 Determining the tax code of a line

When a sales or purchase line is created or its party, product, quantity or place of supply changes, the platform proposes a code:
1. **Inputs:** company country; direction (sale or purchase); place of supply (computed from the parties' countries and addresses, editable with the right); party tax status for the company (`parties.md` role settings), and an active exemption certificate if any; product tax category.
2. **Rules:** an ordered list of determination rules, each matching some of the inputs and giving a code. The most specific matching rule wins (more inputs matched beats fewer; on a tie, the lower order number).
3. **Result:** the code, its e-invoice category and exemption reason, and whether reverse charge applies.
4. A user with `<document>.tax.override` may choose another code of the same direction, with a reason; the override is recorded and can require approval in the document's workflow.

### 3.3 Exemption certificates

1. A party may hold an exemption certificate: tax kind, certificate number, issuing authority, valid from / to, the product categories it covers, and the certificate file (required).
2. While valid, determination treats the party as exempt for the covered categories.
3. Expiry warns the party's owner 30 days ahead (notifications, dated configuration). An expired certificate stops applying on its expiry date.

### 3.4 Calculating tax on a document

1. Each line: `base = net line amount after line discounts` in the document currency; `tax = round(base × rate ÷ 100, currency decimals)` with round-half-up (the rounding mode is dated configuration per country).
2. **Tax-inclusive prices** (price lists with the inclusive flag, POS): `base = round(gross ÷ (1 + rate ÷ 100), currency decimals)`, `tax = gross − base`, so the gross the customer saw is exact.
3. **Header discounts** are spread over the lines in proportion to their net amounts before tax is calculated, so the line base always matches the taxable amount.
4. **Totals** are sums of the rounded line amounts, grouped by code; the document shows a tax summary per code (base, rate, tax) in the document currency and, when it differs, in the base currency at the document's stored rate.
5. **Reverse charge:** the line carries the code with zero tax payable to the supplier; the self-assessed tax is computed on the same base for the register (phase 05).
6. **Withholding tax** is not part of the invoice total; it is computed on payment (phase 05) from the code and rate valid on the payment date.

## 4. Data model (`tax` schema)

Delivered seeds are global rows (`company_id` null, `global: tax seed`); company copies and company data carry the standard columns.

| Object | Key fields | Notes |
| --- | --- | --- |
| **authority** | country, code, name_en/ar, party (→ the authority as a supplier party, per company, for payments in phase 05) | |
| **tax_code** | key, authority, kind (vat, sales_tax, withholding, real_estate_transaction), direction (sale, purchase, both), name_en/ar, einvoice_category (standard, zero_rated, exempt, outside_scope), exemption_reason_code, exemption_reason_en/ar, reverse_charge (bool), recoverable_pct (purchase VAT: 100, partial, 0), active | Global seed or company copy; stable key |
| **tax_rate** | tax_code, rate (numeric(7,4) percent), valid_from, valid_to, source_ref, approved_by, approved_at | Periods for one code never overlap; follows the dated-configuration pattern |
| **party_tax_status** | key (registered, not_registered, exempt, outside_scope, non_resident), name_en/ar, country | Value list used by party roles |
| **product_tax_category** | key, country, name_en/ar, default einvoice_category, exemption_reason_code | Value list used by products and categories |
| **determination_rule** | country, direction, place_of_supply (domestic, gcc, outside_gcc, any), party_tax_status (or any), product_tax_category (or any), tax_code, order, valid_from, valid_to | Global seed, company additions; dated |
| **exemption_certificate** | party, tax kind, number, authority, valid_from, valid_to, categories covered, attachment | Company data; sensitive attachment classification |
| **withholding_rate_rule** | tax_code, payment_type (royalty, technical services, management fee, rent, other), recipient_residence, rate ref, treaty_reference | Used in phase 05 |
| **filing_profile** | company, kind (vat), frequency (monthly, quarterly), valid_from, source_ref | Dated configuration; phase 05 builds periods from it |

**Fields a taxed document line stores**

| Field | Meaning |
| --- | --- |
| `tax_code`, `tax_rate` | The code and the rate valid on the document's tax date |
| `tax_base`, `tax_amount` | Exact amounts in the document currency |
| `einvoice_category`, `exemption_reason_code`, `exemption_reason_text` | As the code gave them on that date |
| `reverse_charge` | As determined |
| `tax_overridden`, `override_reason` | When a user changed the proposed code |

These are the line-level fields ZATCA Phase 2 needs (ADR-0002), together with the invoice fields that ADR lists; they are stored from the first document.

## 5. Rules and calculations

1. **Dated and sourced.** Rates and determination rules follow `data-model-conventions.md` §10: valid from / to, source reference, approval before use. `tax.rate(code, date)` returns the rate valid on the date; the document's tax date is its document date unless a module states otherwise (for example the supply date).
2. **Documents keep what they used.** Reprinting or reopening a document never re-reads rates or rules.
3. **No rate in code, no rate on the company.** The only place a percentage lives is `tax_rate`.
4. **Exactness.** Rates are `numeric(7,4)`; amounts `numeric(19,4)`, rounded once per line to the document currency's decimals (§3.4).
5. **Foreign-currency documents:** tax is computed in the document currency; base-currency tax is the line's tax converted at the document's stored rate and rounded to the base currency's decimals (`currencies-and-rates.md` §5).
6. **Consistency checks** on submit: every line of a taxable document has a code; a zero-rated, exempt or outside-scope code has an exemption reason; a reverse-charge line has a supplier whose status is non-resident or a code that allows it; a sale to a registered customer in Saudi Arabia has the customer's VAT number (warning on quotations, error on invoices in phase 05).
7. **Country seeds.** The seed for each country is versioned; updating a seed creates new dated rows and never changes rows already used.

### 5.1 Saudi Arabia seed (active; to confirm with the tax adviser before phase 05)

| Code | Category | Rate history | Source |
| --- | --- | --- | --- |
| VAT standard | standard | 5% from 1 Jan 2018 to 30 Jun 2020; 15% from 1 Jul 2020 | VAT Law and Implementing Regulations; Royal Decree raising the rate |
| VAT zero-rated (export of goods, international transport, qualifying medicines and medical equipment, investment metals, supplies to GCC customers as the law allows) | zero_rated | 0% | Implementing Regulations, zero-rating articles; reason codes from the e-invoicing data dictionary |
| VAT exempt (margin-based financial services, life insurance, residential rent) | exempt | 0% | Implementing Regulations, exemption articles |
| Outside scope | outside_scope | — | |
| VAT reverse charge on imported services (purchase) | standard, reverse charge | 15% | Implementing Regulations, self-assessment |
| Withholding tax on payments to non-residents (by payment type) | withholding | per payment type, dated | Income Tax Law and its regulations |
| VAT exempt: supply of real estate (sale or other disposal of land and buildings) | exempt, with its exemption reason | 0% from 4 Oct 2020 (dated row) | VAT Implementing Regulations as amended when the real estate transaction tax was introduced; **to confirm with the tax adviser** (start date, exceptions and the reason code) |
| Real estate transaction tax (its own code, kind `real_estate_transaction`, not VAT) | — (not on the VAT summary or the e-invoice VAT lines) | 5% from 4 Oct 2020 (dated row) | Real Estate Transaction Tax Implementing Regulations; **to confirm with the tax adviser** (rate, start date, who pays, the base and the reliefs such as the first-home relief) |

**Real estate (seeded inactive, to confirm with the tax adviser).** Both real estate rows are dated configuration with their `source_ref`, never constants: the 5% lives only in a `tax_rate` row of the real estate transaction tax code, and the exemption only in the exempt code and its determination rule. They are seeded **inactive and unapproved**, marked *to confirm with the tax adviser*, and are used by no document until the adviser confirms them and the *Tax configuration change* scenario approves them. Once active:
- a sale of real estate carries the product tax category *exempt: real estate* (its own value in `product_tax_category`), and determination gives the VAT exempt code with its exemption reason;
- the real estate transaction tax is calculated on the disposal value at the rate valid on the disposal date, shown on the property document apart from VAT and its total, and settled with the authority separately from the VAT return (phase 05 tax register);
- any exception the adviser confirms (for example a supply that stays subject to VAT) is added as its own dated determination rule with its source, never as a condition in code.

Determination seed (sales): domestic + any registered or not-registered status + standard category → VAT standard; any + zero-rated category → the matching zero-rated code; any + exempt category → the matching exempt code (including *exempt: real estate* → VAT exempt real estate, inactive until confirmed); outside GCC + service consumed outside the Kingdom → zero-rated export of services (rule needs the place-of-supply flag on the line).

### 5.2 Jordan and Oman seeds (inactive until those companies trade)

- **Jordan:** general sales tax 16% standard, with the zero-rated and exempt categories of the General Sales Tax Law; source references to be confirmed with the Jordan adviser before activation.
- **Oman:** VAT 5% standard from 16 April 2021, with zero-rated and exempt categories of the VAT Law; to be confirmed with the Oman adviser before activation.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Tax configuration change (new rate, new or changed determination rule, company code) | country, kind, change type | Finance manager, then company administrator |
| Exemption certificate | party group, tax kind | Finance user other than the requester |
| Tax override on a document | document type, from category, to category, amount | A step template offered to every taxed document type |

**Events published:** `tax.rate.approved` (code, valid from), `tax.rule.changed`, `tax.exemption_certificate.added`, `.expiring`, `.expired`, `tax.override.recorded`.

**Listens to:** `masterdata.party.changed` (tax status or VAT number changes re-check open drafts and warn), `masterdata.product.changed` (tax category).

## 7. Screens, reports and KPIs

**Screens**
- **Tax codes** list and object page: kind, category, reason, rates over time (timeline), where used.
- **Determination rules** grid per country and direction, with a **tax check** tool: company, party, product, place of supply, date → the code, the rule that matched and the rules that did not.
- **Exemption certificates** list (filter: expiring) and the certificate on the party page.
- **Filing profile** per company.
- **Tax summary** block on every taxed document (per code: base, rate, tax; base currency when different).

**Print outputs:** tax code table with rates and sources (for auditors and advisers).

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Tax overrides | Lines with an overridden code ÷ taxed lines, per period |
| Registered customers without VAT number | Active customers with status *registered* and no VAT identifier |
| Expiring exemption certificates | Certificates expiring in the next 30 days |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Finance user | Read codes and rules; add exemption certificates; propose configuration changes |
| Finance manager | Approve configuration changes and certificates |
| Company administrator | Activate a country's seed for the company; second approval of configuration changes |
| Document users | See the proposed code; override only with `<document>.tax.override` |
| Auditor | Read everything including overrides and their reasons |

## 9. Data migration and import

**Upload templates:** exemption certificates; company tax codes; determination rules (company additions).

**Phase 04 migration:** Algonova's current operations data stores fees without tax codes. Migrated services get the product tax category *standard* unless the owner marks them otherwise in the mapping sheet; migrated customers get the tax status *registered* when a VAT number is present, otherwise *not registered*. Historic invoices stay in the earlier accounting system (the phase 05 parallel run starts fresh).

## 10. Acceptance checks

1. A sale dated 30 June 2020 uses 5% and one dated 1 July 2020 uses 15% with no code change; both documents keep their rate when reopened after a later rate change.
2. Determination returns *VAT standard* for a domestic registered customer and a standard product; *zero-rated export* for a customer outside the GCC buying goods exported; *exempt* for an exempt product; the tax check tool names the matching rule.
3. A valid exemption certificate makes the covered category exempt for that party until its expiry date, and not after.
4. Per-line rounding: three lines of 0.10 SAR at 15% give 0.02 tax each (0.06 total), and the document shows the per-code summary from the rounded lines.
5. A tax-inclusive line of 99.99 SAR at 15% gives base 86.95 and tax 13.04.
6. A zero-rated or exempt line without an exemption reason cannot be submitted.
7. Changing a delivered code's rate directly is refused; a new dated rate goes through approval and applies only from its valid-from date.
8. A foreign-currency document shows tax in its currency and in SAR at the stored rate.
9. No rate is found in code or on the company record (guard test: the only source of a VAT or real estate transaction tax percentage is `tax.rate`).
10. The real estate rows are seeded inactive and unapproved: before approval, determination never returns them and no document can use the real estate transaction tax code; after a test approval, a real estate sale line dated on or after the valid-from date gets the VAT exempt code with its reason and a 5% real estate transaction tax shown apart from VAT, both read from dated rows.
11. RLS: company B cannot read company A's tax codes, rules, certificates or filing profile; both read the global seeds.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Determination by rules, not tax groups on every record:** the code is chosen from the party's tax status, the product's tax category and the place of supply by dated rules (decided, ADR-0007), rather than typing a tax group on each party and product, which multiplies errors when a law changes.
2. **Country seeds:** Saudi Arabia active from phase 04; Jordan and Oman seeded inactive and activated only after their advisers confirm the sources (decided, ADR-0007).
3. **Rounding per line:** tax is calculated and rounded on each line and totals are sums of lines (decided, ADR-0007), which matches what electronic invoices report per line; the alternative rounds once on the document total.
