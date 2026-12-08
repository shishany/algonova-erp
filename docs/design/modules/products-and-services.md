# Products and services — المنتجات والخدمات

| | |
| --- | --- |
| **Group** | Master data (`docs/module-catalogue.csv` #22, with the price-list part of #51) |
| **Schema** | `masterdata` |
| **Phase** | 04 (Master data and Algonova operations); stock-specific settings used from 06 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0007) |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0007) |

## 1. Purpose and scope

One catalogue holds everything the company sells or buys: goods, services and recurring services. Each product has one base unit and any number of other units with exact conversion factors. Prices live in dated **price lists**, never on the product, so every price a customer was ever given can be traced.

**In scope**
- Products of four kinds: **stock item**, **non-stock item**, **service**, **recurring service**.
- Category tree with inherited defaults.
- Units of measure: the global unit catalogue and the units of each product.
- Barcodes.
- Service settings: billing pattern, validity period, required documents.
- Tracking setting (none, batch, serial), declared now and used by inventory from phase 06.
- Tax category of each product (the code itself comes from `tax-codes.md`).
- Price lists: standard, customer group and customer lists, with dated lines, minimum quantities and line discounts; price determination.
- Dated standard cost for services and non-stock items.
- Import and the phase 04 migration of Algonova's services and client prices.

**Out of scope**
- Stock quantities, valuation, warehouses' storage locations, lots and serial numbers: inventory (phase 06).
- Variants (templates with attributes such as size and colour) and supplier items: phase 06 (decision 3).
- Promotions, bundles, loyalty and coupons: the sales module (phase 06 and later).
- Bills of materials and routings: manufacturing (later).
- Agreements and their rates: the agreements module (phase 04) writes customer price lines through this module's commands.

**Depends on:** the core, `parties.md` (customers and groups on price lists), `organisation.md` (companies), `currencies-and-rates.md`, `tax-codes.md`, collaboration (required-document checklist, images).

**Used by:** CRM (quotations), agreements, jobs and commission (phase 04); finance (05); purchasing and inventory (06); service, projects, field service (08); subscriptions and POS (09).

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Product | منتج | Anything sold or bought: a stock item, a non-stock item, a service or a recurring service |
| Category | تصنيف | A node in the company's product tree. It gives defaults to the products below it |
| Unit | وحدة | A unit of measure from the global catalogue (piece, box, hour, day, month, kilogram) |
| Base unit | الوحدة الأساسية | The unit in which the product is counted and costed. Fill-once after first use |
| Alternative unit | وحدة بديلة | Another unit of the same product with an exact factor to the base unit (1 box = 12 pieces) |
| Price list | قائمة أسعار | A named, dated set of prices in one currency, tax-inclusive or not |
| Price determination | تحديد السعر | The order in which price lists are searched for a document line |
| Billing pattern | نمط الفوترة | How a service is billed: once, monthly, quarterly, yearly, or per use |
| Validity | مدة الصلاحية | How long what the service delivers stays valid (for example a certificate for 12 months) |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/products-and-services.md`).

## 3. Business processes

### 3.1 Creating a product

1. A user with `masterdata.product.create` chooses the kind and the category. The category fills the defaults: base unit, tax category, tracking, billing pattern, posting group key, numbering series.
2. The user enters the names (both languages; one is required, the other recommended and counted in completeness), the description, the base unit and, for goods, barcodes and alternative units.
3. The product is saved as **draft** with a code from the category's numbering series, or a code the user types when the series allows manual codes. Draft products can be used only on draft documents.
4. Activation follows the conventions (draft → active → blocked). The *Product activation* scenario is off by default and can be switched on per category.

### 3.2 Units

1. The global unit catalogue (§4.3) is delivered by Algonova and the same for every company. A company can ask for a new unit through support; companies do not add units themselves, so that conversions stay correct.
2. Each product has one **base unit**. Alternative units carry an exact factor (`1 alternative = factor × base`); the factor is a decimal with up to six places, never rounded on entry.
3. Each product may name a default **sales unit**, **purchase unit** and, from phase 06, **stock unit**, each one of its units.
4. Converting a quantity uses the product's factor. Units of the same dimension with a fixed physical relation (kilogram and gram, hour and minute) convert through the catalogue even when the product does not list them.
5. The base unit and the factors become **locked once used** on a posted document; changing them needs a new product, because history must convert the same way forever.

### 3.3 Services

1. A service has a billing pattern (once, monthly, quarterly, half-yearly, yearly, per use) and, when relevant, a **validity** (a number of days or months) that later modules use to compute expiry and renewal dates.
2. A service may declare its **required documents** as checklist definitions (collaboration §4.2). A job or a request for the service then shows that checklist.
3. A **recurring service** is billed on its pattern by the agreements and subscriptions modules; this module only describes it.

### 3.4 Price lists

1. A price-list manager creates a **price list**: name, currency, type (standard, customer group, customer, purchase), tax-inclusive flag, validity, and the customers or groups it applies to.
2. Lines are added per product and unit: price, minimum quantity, line discount percentage, valid from / to. A list may hold several lines for one product with different minimum quantities or periods.
3. A list or a batch of line changes is submitted; the *Price change* scenario (on by default for standard lists) approves it. Approved lines apply from their valid-from date.
4. A price is never overwritten. A new price for a period closes the previous line on the day before (or the user enters both dates). Every document line stores the price list line it used.
5. **Mass change:** "raise the selected lines by 5% from 1 January" creates new dated lines through one command, previewed before submit, with a monitor of what was created.
6. **Customer prices from agreements:** when an agreement is activated, the agreements module calls `price.set_customer_prices` with the agreed rates and the agreement's dates. The lines carry the agreement as their source and cannot be edited outside it.

### 3.5 Price determination

For a sales document line (customer, product, unit, quantity, document date, currency), the platform searches active, approved lines valid on the document date, in this order, and takes the first match:

1. the customer's own price lists (including agreement prices)
2. the price list named on the customer's role settings
3. the price lists of the customer's party group
4. the company's standard price list for the document currency

Within one list, the line for the exact unit and the highest minimum quantity not above the line quantity wins. If only a line in another unit of the same product exists, the price converts through the unit factor. If only a line in another currency exists, no price is proposed (the user enters one); prices are never converted across currencies automatically. Purchase documents use purchase price lists of the supplier in the same way (phase 06).

The result returns the price, the discount, the list line used and whether the price is tax-inclusive. A user with `sales.price.override` may change the price on a document; the change is recorded and can start a discount approval in the sales module.

## 4. Data model (`masterdata` schema; units in `core`)

All company tables carry the standard columns. `product` and `product_category` carry `custom`.

### 4.1 product

| Field (en / ar) | Type | Req. | Rules |
| --- | --- | --- | --- |
| code / الرمز | text | yes | Numbering series of the category, or manual where allowed; unique per company |
| kind / النوع | enum: stock_item, non_stock_item, service, recurring_service | yes | Fill-once after first use |
| category / التصنيف | → product_category | yes | |
| name_en / name_ar | text | one of the two | |
| description_en / description_ar | text | no | Long text, plain with light formatting |
| base_unit / الوحدة الأساسية | code → unit | yes | Locked once used on a posted document |
| sales_unit, purchase_unit, stock_unit | code → unit | no | Must be units of this product |
| tax_category / الفئة الضريبية | value list from `tax-codes.md` (standard, zero_rated, exempt, out_of_scope, and country-specific categories) | yes | Default from the category |
| tracking / التتبع | enum: none, batch, serial | yes | Goods only; used from phase 06 |
| brand, model, manufacturer | value list, text, → party | no | |
| billing_pattern | enum: once, monthly, quarterly, half_yearly, yearly, per_use | services | |
| validity_value, validity_unit | integer, enum: day, month, year | no | Services |
| warranty_months | integer | no | Goods |
| is_sold, is_purchased | bool | yes | Which documents may use it |
| status | enum: draft, active, blocked | yes | |
| image | → attachment | no | |
| posting_group_key | text | no | Used by finance posting profiles (phase 05) |
| completeness, search_fold | computed | — | As for parties |

### 4.2 product_category

| Field | Type | Rules |
| --- | --- | --- |
| code, name_en/ar | text | |
| parent | → product_category | Tree of any depth; no loops |
| defaults | base_unit, tax_category, tracking, billing_pattern, posting_group_key, numbering_series, activation_requires_approval, is_sold, is_purchased | Each default may be empty; the nearest filled ancestor applies. The product page shows which category each default came from |

### 4.3 Units (`core` schema, global)

| Object | Key fields | Notes |
| --- | --- | --- |
| **unit** | code (UN/ECE Recommendation 20 code where one exists), name_en/ar, symbol_en/ar, dimension (count, mass, length, area, volume, time, energy, service), decimals_allowed (0–6) | Global table (`global: unit catalogue`), delivered by Algonova |
| **unit_conversion** | from_unit, to_unit, factor | Global; only fixed physical relations within one dimension |
| **product_unit** (company, `masterdata`) | product, unit, factor_to_base, is_default_sales, is_default_purchase | Unique per product and unit; factor > 0, exact decimal (numeric(19,6)) |

### 4.4 product_barcode

| Field | Type | Rules |
| --- | --- | --- |
| product, unit | → product, → unit | The unit the barcode identifies (a box barcode is not a piece barcode) |
| barcode | text | Unique per company among active rows; GTIN-8/12/13/14 check digit validated when the type is GTIN |
| type | enum: gtin, internal, supplier | |
| is_primary | bool | One primary per product and unit |

### 4.5 Price lists

| Object | Key fields | Notes |
| --- | --- | --- |
| **price_list** | code, name_en/ar, kind (standard, customer_group, customer, purchase), currency, tax_inclusive, valid_from, valid_to, status (draft, in_approval, active, closed), applies_to (parties or party groups), priority | Per company; one standard list per currency |
| **price_list_line** | price_list, product, unit, min_qty, price (numeric(19,4)), discount_pct (numeric(7,4)), valid_from, valid_to, source (manual, agreement, mass_change, import), source_ref, status (draft, approved, superseded) | Periods for the same list, product, unit and minimum quantity never overlap |
| **price_change_batch** | price_list, description, rule (json: percentage, rounding, selection), lines created, workflow instance | Record of mass changes |
| **product_cost** | product, cost (money), unit, valid_from, valid_to, source | Standard cost for services and non-stock items; goods valuation is inventory's (phase 06) |

### 4.6 Links to other modules

| From | To | How |
| --- | --- | --- |
| Every document line with a product | product, unit; price_list_line used | Same-company key or through the share |
| Collaboration checklist definitions | product (services) | `entity = masterdata.product`, line per required document |
| Agreements (phase 04) | price_list_line with source *agreement* | Through `price.set_customer_prices` |
| Inventory (phase 06) | product (stock items), tracking, stock unit | Inventory owns quantities and valuation |
| Finance (phase 05) | product.posting_group_key | Posting profiles |

## 5. Rules and calculations

1. **Exact quantities.** Quantities are `numeric(19,6)` with their unit. A quantity entered with more decimals than the unit allows is refused, not rounded.
2. **Conversion.** `qty_base = qty × factor_to_base`. Conversions between two alternative units go through the base unit. The result keeps six decimals; rounding to the unit's decimals happens only on display.
3. **Prices are exact decimals with the list's currency.** A line price is rounded to the currency's decimals only when the document line amount is computed (`price × qty × (1 − discount)`), then rounded once.
4. **Tax-inclusive lists.** When a list is tax-inclusive, the document computes the net price by removing the tax of the line's tax code at its dated rate (`tax-codes.md` §3.4). The net amount is rounded to the currency's decimals and the tax is the difference, so the gross amount the customer saw is kept exactly.
5. **No price on the product.** The product has no price field. The "standard price" is the line of the standard price list valid today.
6. **Never overwritten.** Price list lines and product costs are dated; changing a price creates a new line. A line used by a document cannot be changed or closed retroactively before that document's date.
7. **No automatic currency conversion of prices** (§3.5). Converting a price list to another currency is a deliberate mass change at a named, dated rate, recorded on the batch.
8. **Locked once used.** Kind, base unit and factors cannot change after the product is used on a posted document.
9. **Sharing.** A product belongs to one company and can be shared with group companies (ADR-0005). The receiving company uses the product's common data (names, units, barcodes, category is mapped to its own) and keeps its own price lists and costs.
10. **Dated configuration** used here: GTIN check rule, the default activation rule per category, the price-change approval threshold.

## 6. Approvals and events

**Workflow scenarios delivered**

| Scenario | Start-condition fields offered | Default steps |
| --- | --- | --- |
| Product activation | category, kind, is_sold, is_purchased | Off by default; when on: category owner |
| Price change | price list kind, currency, largest change %, number of lines | Standard lists: sales manager; any line lowered by more than a threshold (default 10%): finance manager |
| Customer price list | customer group, currency | Sales manager |

**Events published:** `masterdata.product.created`, `.activated`, `.blocked`, `.changed`; `masterdata.product_unit.added`; `masterdata.price_list.activated`, `.closed`; `masterdata.price.changed` (list, product, unit, from date); `masterdata.product_cost.changed`.

**Listens to:** `agreements.agreement.activated` and `.ended` (create or close customer price lines through the command); `metadata.entity.*` (refresh upload templates).

## 7. Screens, reports and KPIs

**Screens**
- **Products** list (filters: kind, category, status, tax category, brand, sold / purchased, without price in the standard list), with views *Services* and *Goods*.
- **Product** object page: header (names, code, kind, status, category with inherited defaults), tabs: *Overview*, *Units and barcodes*, *Prices* (every list line for the product, by date), *Costs*, *Required documents* (services), *Attachments*, *History*.
- **Category tree** page with drag-to-move and the defaults per node.
- **Price lists** list and **price list** object page (lines grid with filters, add lines, close a line from a date, mass change with preview, submit).
- **Price check** tool: choose a customer, product, unit, quantity, date and currency; see the price, the list line chosen and the lines that were skipped and why.
- **Upload** pages for products, units, barcodes and price list lines.

**Print outputs:** price list (per customer or group, in the customer's language), product data sheet.

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Products without a current standard price | Active sold products with no standard list line valid today |
| Price changes awaiting approval | Lines in submitted batches not yet approved |
| Price list age | Days since the last approved change, per standard list |
| Catalogue completeness | Average completeness of active products |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Sales user | Read products and the prices they may quote; use the price check |
| Product manager | Create and change products, categories, units of a product, barcodes |
| Price-list manager | Create lists and lines, mass changes, submit for approval |
| Finance user | Read all prices and costs; approve price changes above the threshold; standard costs |
| Purchasing user | Purchase price lists (phase 06) |
| Portal user | Prices of their own customer lists, through the portal catalogue, when the company publishes them |
| Auditor | Read everything including superseded lines and batches |

**Field restrictions:** product costs are visible only to finance, the product manager and roles with the cost right.

## 9. Data migration and import

**Upload templates:** products (with category and base unit), product units, barcodes, price list lines (list code, product code, unit, minimum quantity, price, discount, valid from / to), product costs.

**Phase 04 migration (Algonova's current operations system):**
1. Categories are created from the current service categories and business lines.
2. Services → service or recurring-service products by billing type; validity months or days → validity.
3. Items sold through the services catalogue → non-stock items until inventory exists.
4. The standard price and currency of each service → a line in the company's standard price list in that currency, valid from the migration date.
5. Client prices with their dates → customer price lists, one per client and currency, lines with the same valid from / to; agreement-sourced prices are linked to their agreements when those are migrated.
6. Required documents per service → checklist definitions.
7. Free-text units → catalogue units through a mapping sheet; unmapped values stop the step with an error report.
8. Reconciliation: every service code found; for 20 sampled client and service pairs, the price returned by price determination on a past date equals the price charged then.

## 10. Acceptance checks

1. A product with base unit *piece* and alternative unit *box* (factor 12) converts 2.5 boxes to 30 pieces exactly; a quantity with more decimals than the unit allows is refused.
2. The base unit cannot be changed after the product is used on a posted document.
3. Price determination returns the customer's own price before the group's and the group's before the standard list, and returns the line for the highest minimum quantity not above the line quantity.
4. A price valid from next month is not used today; on its first day it is used without any job running.
5. Raising a price creates a new line and closes the previous one; the old line is still shown for old documents.
6. With only a USD line, a SAR quotation gets no proposed price.
7. A tax-inclusive price of 115.00 SAR at 15% gives a net of 100.00 and tax of 15.00; 99.99 inclusive gives 86.95 net and 13.04 tax, and the gross stays 99.99.
8. An agreement's activation creates customer price lines carrying the agreement as source; they cannot be edited outside the agreement.
9. A price change lowering a standard price by more than 10% goes to the finance approver.
10. Costs are absent from the API for a sales user.
11. Re-importing the same price file updates instead of duplicating.
12. RLS: company B cannot read company A's products, categories, product units, barcodes, price lists, lines, batches or costs, except products A shared with B (common data only, never A's prices or costs).

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Prices only in dated price lists:** no price field on the product; the standard price is the standard list's line valid today (decided, ADR-0007). It gives one place for every price and a full price history; the alternative keeps a "current price" on the product and copies it into history.
2. **Units:** one global unit catalogue maintained by Algonova, with conversions per product (decided, ADR-0007), rather than units each company creates, which breaks conversions and reporting across companies.
3. **Variants and supplier items in phase 06:** phase 04 delivers simple products and services, which is all Algonova's operations need; templates with attributes and supplier items come with inventory and purchasing (decided, ADR-0007).
