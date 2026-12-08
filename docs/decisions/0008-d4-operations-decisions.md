# 0008 — Decisions in the D4 operations specifications, departments that drive cost centres, and the people modules

- **Status:** decided, 9 Dec 2026, by the owner.
- **Context:** Documentation session D4 wrote five phase 04 operations specifications (`docs/design/modules/`): CRM, agreements and renewals, requests and jobs, commission, and Conformity Advisory. Each ended with three decisions for the owner, with a recommendation already written in. The owner accepted every recommendation. CRM decision 1 needs a new row scope in the security specification, which only a decision record may add. The owner also changed how departments and cost centres relate, and asked for changes to the module catalogue for the people modules.
- **Decision:** The following are taken. Each D4 specification's last section now reads "Decisions taken".
  - **CRM:**
    1. **Business-line row scope.** A typed row scope *Business lines* (rows whose business line is in the membership's list) is added to `security-and-roles.md` §3.2. It combines with *Own*, *Team* and *Assigned*. CRM, agreements and renewals, requests and jobs, and Conformity Advisory use it, so each team sees only its own line's clients' deals, agreements and work.
    2. Phase 04 has a light lead record, with import from files and qualification into parties. Campaigns and segments come with marketing in phase 09. There is no live sync with the external CRM.
    3. Quotations with versions, discount approval and bilingual print are built in phase 04.
  - **Agreements and renewals:**
    1. One agreement model with typed lines for every business line (annual rate agreements, subscriptions and one-time fees).
    2. Renewing adds the next term under the same agreement number; approved terms are never edited.
    3. There is no automatic renewal. A person records every renewal after the 45-day reminder.
  - **Requests and jobs:**
    1. Interim billing in phase 04: jobs record what was billed in the external accounting system and the receipts against it. Invoices replace them in phase 05, and the interim records become read-only.
    2. Request scope per business line: conformity advisory keeps *agreement only* (plus free services); the other lines allow any active service, with the price confirmed at review.
    3. One job model for every business line, with each line's own sub-stages, outcomes and edition details.
  - **Commission:**
    1. Commission is earned per receipt, on the service amount received before VAT.
    2. The deduction (20%) and the rates (5% / 10%) are dated configuration with a source and approval. A change applies only to receipts after its date.
    3. Reversing a receipt whose commission was already settled creates a clawback line in the next statement.
  - **Conformity Advisory:**
    1. Conformity Advisory is an edition on the core. It keeps only its own records and uses the core parties, agreements, requests, jobs and prices.
    2. Published conformity data is kept as a local reference copy, refreshed by a job in the local worker.
    3. Assessments use pasted structured answers until the AI assistant (phase 09) has an approved provider.
  - **Owner change: departments drive cost centres** (`organisation.md` §3.4). This supersedes ADR-0007, organisation decision 1, in part: cost centres stay their own dated records, but departments now drive them.
    1. HR creates and changes departments. Until the HR module (phase 07), the company administrator holds the HR user role.
    2. A company setting chooses the mode: *one cost centre per department, automatic* (the default) or *map to existing cost centres*.
    3. In automatic mode, creating a department creates its cost centre with the same code, names, manager (as responsible person) and valid-from date. Renames, moves, merges and closures carry over to the cost centre on the same date, and the history of both is kept.
    4. Finance confirms the finance side of each cost centre: category, budget roll-up group and readiness for postings. An unconfirmed cost centre accepts costs, but its lines are flagged and it appears on finance's worklist.
    5. Finance can add cost centres that are not departments. It can map several departments to one cost centre, or split one department over several by percentage, from a date.
    6. A person's costs default to their department's cost centre, with optional personal splits by percentage from a date.
  - **Module catalogue (`docs/module-catalogue.csv`):**
    1. A new column, **Shows as**, says how each module appears to people: *menu*, *page*, *feature*, *header*, *record*, *channel*, *country label* or *solution label* (legend in `docs/ROADMAP.md`).
    2. Module #92 is renamed **Performance, goals and ratings**. Goals cascade down the organisation tree and link to the KPI engine (#139). It has weighted scorecards, calibration per department and a grade ladder.
    3. New module #168 **Digital employee ID (QR/NFC badge)**, Human resources group, catalogue phase *6 People* (roadmap phase 07). What a scan shows depends on the scanner's authority: a client sees identity and site authorisation, a manager also sees position and certifications, and HR sees everything. Field service (#107) uses it.
    4. New module #169 **Recognition and achievements**, Human resources group, catalogue phase *8 Growth* (roadmap phase 09).
    5. **Rules for ratings:** the employee can see their own ratings. A person reviews every rating before it counts. No rating is ever built from health data. Views wider than the employee's own manager show totals only, never one person's rating.
- **Consequences:**
  - `security-and-roles.md` §3.2, §5 and acceptance check 3 now include *Business lines*. Phase 02 builds the scope with the other typed scopes.
  - `organisation.md` §1, §3.3, §3.4, §3.8, §4.2, §4.3, §5–§8, §10 and §11 now describe departments driving cost centres. They add the `cost_centre_setting`, `department_cost_centre` and `person_cost_split` tables and the `org.cost_centres_of(person, date)` lookup. Phase 04 builds it. Phase 05 adds the month-end check for unconfirmed cost centres, and phase 07 reads person splits for payroll.
  - Phase 04 builds the five D4 specifications as written.
  - Company identifiers in `organisation.md` §4.1 keep the number. The certificate, its expiry, renewals and reminders move to the new company legal documents specification, so an identifier never has two reminders.
  - The four specifications that cover the rest of the current operations system (company legal documents, company expenses, personal tasks and the daily overview) are drafted in this session for owner review. They are not decided here.
  - The people modules (#92, #168, #169) are specified when phase 07 (People) and phase 09 (Growth) are designed. The ratings rules above bind those specifications.
  - Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each D4 specification's decision section. For cost centres: keeping them fully apart from departments, with only a default link (ADR-0007). This was rejected because the owner wants HR's structure to set up costing automatically, with finance confirming rather than re-entering it. For ratings: a score built automatically from every signal available, including health and wearable data. This was rejected because ratings affect pay and careers, so a person must review each one, and health data must never feed it.
