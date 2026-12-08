# 0007 — Decisions in the D3 master data specifications

- **Status:** decided, 8 Dec 2026, by the owner.
- **Context:** Documentation session D3 wrote five master data specifications for phase 04 (`docs/design/modules/`): parties, products and services, organisation, currencies and rates, and tax codes. Each ended with three decisions for the owner, with a recommendation already written in. The owner accepted every recommendation and asked for one addition to the tax codes: real estate.
- **Decision:** The following are taken. Each specification's last section now reads "Decisions taken".
  - **Parties:**
    1. One party record with roles: customers, suppliers, contacts, employees and partners are roles on one party, not separate tables.
    2. Every new or changed bank account of a supplier, employee or partner needs a second person's confirmation, with the bank letter, before any payment uses it.
    3. Duplicates: block on the same VAT, CR, national ID or iqama within a company; warn on similar names, email or mobile.
  - **Products and services:**
    1. Prices live only in dated price lists; there is no price field on the product.
    2. One global unit catalogue maintained by Algonova, with conversions per product.
    3. Phase 04 delivers simple products and services; variants and supplier items come in phase 06.
  - **Organisation:**
    1. Cost centres are separate from departments; a department names a default cost centre, and cost centres have their own dated periods.
    2. Algonova's lines of business are the standard *business line* dimension on every revenue and cost line.
    3. One light project record is created from phase 04; the operations modules and the project module (phase 08) extend it through commands.
  - **Currencies and rates:**
    1. Until the owner approves a rate source, daily rates come from the pegs for USD-pegged currencies and are entered or uploaded by finance for the others. No rate feed is connected.
    2. Rates are entered once in the parent company and shared with the group, with a company override.
    3. A foreign-currency document cannot be submitted without a rate no older than its type's maximum age (7 days for daily rates).
  - **Tax codes:**
    1. The tax code is chosen by dated determination rules from the party's tax status, the product's tax category and the place of supply, not by a tax group typed on every record.
    2. Saudi Arabia is active from phase 04; Jordan and Oman are seeded inactive until their advisers confirm the sources.
    3. Tax is calculated and rounded per line; totals are sums of lines.
    4. **Addition (owner):** real estate. The Saudi seed (`tax-codes.md` §5.1) adds the VAT exemption of real estate supplies and the real estate transaction tax (5%) as its own code, kind `real_estate_transaction`. Both are dated configuration with a source (CLAUDE.md rule 6), never constants. They are seeded inactive and unapproved, marked *to confirm with the tax adviser*, and no document uses them until the adviser confirms them and the tax configuration change approval runs.
- **Consequences:**
  - Phase 04 builds the five specifications as written. Phase 02 builds the company basics of `organisation.md`.
  - The real estate rows cost nothing until a client sells real estate. The property module (on demand) applies the real estate transaction tax; the tax register settles it in phase 05.
  - The phase 04 operations specifications (CRM, agreements and renewals, requests and jobs, commission, Conformity Advisory) build on these records: one party per client, the business line on every document, prices only from price lists, and the tax code from determination.
  - Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each specification's decision section. For real estate: leaving both rows out until a client needs them. This was rejected because the owner wants the exemption and the rate recorded now, with their sources, so they cannot be typed as constants later.
