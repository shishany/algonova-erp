# 0005 — Decisions in the D1 core specifications

- **Status:** decided, 8 Dec 2026, by the owner.
- **Context:** Documentation session D1 wrote six core specifications (`docs/design/core/`). Each ended with decisions for the owner, with a recommendation already written in. The owner accepted every recommendation.
- **Decision:** The following are taken. Each specification's last section now reads "Decisions taken".
  - **Screen engine:**
    1. Custom fields are stored in one `custom jsonb` column per extendable table.
    2. Screen changes are approved by the company administrator, or by the process owner for their own entities.
    3. The page and view types of §3.1 are the catalogue for phase 03; map and pivot views come in phase 08.
  - **Data model conventions:**
    1. A party or product belongs to one company and can be shared with group companies through `core.record_share`.
    2. Money is stored as `numeric(19,4)` and rounded to the currency's decimals on display and posting.
    3. Table names are singular.
  - **Security and roles:**
    1. Two-factor authentication is required for staff and administrators from phase 02; optional for portal users unless a company requires it.
    2. Algonova has no standing access to client data; support uses time-limited grants approved by the client.
    3. A starter set of segregation-of-duties rules is delivered as *warn*; each company decides which become *block*.
  - **Numbering:**
    1. Legal documents get their number at final (issue or post), not at draft.
    2. Counters are per company by default; per-branch series are available by selection rule.
    3. Hijri year tokens are an option; the Gregorian year is the default.
  - **Audit and change history:**
    1. Retention defaults: 10 years for financial and tax records, 5 for other business records, 2 for access logs, to be confirmed with the legal adviser.
    2. Views of fields classified *sensitive* are logged, not views of every record.
    3. The daily seal is included from phase 03.
  - **Document flow:**
    1. A thin core registry of every document serves search and flow.
    2. The default over-follow tolerance is 0% for every document type; companies set it per type as dated configuration.
    3. A draft target holds its quantity against the source until it is cancelled.
- **Consequences:** Phases 02 and 03 build these specifications as written. Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each specification's decision section.
