# 0009 — Decisions in the D5 specifications, the private-task exception, and the Shows as correction

- **Status:** decided, 9 Dec 2026, by the owner.
- **Context:** Documentation session D5 wrote four specifications that cover the rest of Algonova's current operations system: company legal documents, company expenses, personal tasks and the daily overview (`docs/design/modules/`). Each ended with three decisions for the owner, with a recommendation already written in. The owner accepted every recommendation. Personal tasks decision 2 needs a stated exception in the support access section of `security-and-roles.md`, which only a decision record may add. The owner also corrected the *Shows as* column that ADR-0008 added to the module catalogue.
- **Decision:** The following are taken. Each D5 specification's last section now reads "Decisions taken".
  - **Company legal documents:**
    1. One register for company and branch documents, with a type catalogue per country seeded by Algonova as dated configuration with a source (Saudi Arabia active; Jordan and Oman inactive until an adviser confirms them). Companies add their own types.
    2. Renewing records a new term with its certificate file and keeps the old one, under the same document. A new number is a new document that replaces the old one.
    3. Reminders reach the named responsible person, with a renewal task, and the company's documents mailbox.
  - **Company expenses:**
    1. Phase 04 records company expenses and their payments. In phase 05 vendor bills and payments replace them, and the interim records become read-only. This matches interim billing (ADR-0008).
    2. A recurring expense is a schedule that creates each occurrence a set number of days before it is due, whether or not the previous one was paid.
    3. Expenses above a dated company threshold need approval before they are due. Algonova starts the threshold at zero, so the owner approves every expense, and can raise it later without a release.
  - **Personal tasks:**
    1. One task record, `tasks.task`, serves every module: personal, job, renewal and certificate tasks. It replaces the separate `job_task` table in `requests-and-jobs.md` §4, which is amended.
    2. **Private tasks have no bypass.** A private task is readable only by its owner. No administrator, auditor, platform owner or support grant can read it. Module tasks and tasks given to others can never be private. This is added to `security-and-roles.md` §4.5 as a stated exception to support access.
    3. Repeats follow the company's working calendar. The next task is created when one is done or when its date passes undone.
  - **Daily overview:**
    1. One day-item contract: each module publishes its day items with its own rights, and both the My day page and the 07:00 digest read them.
    2. My day is every staff user's home page. The role overview is one click away, and a person may choose to swap them.
    3. The page shows one company at a time, with overdue counts for the others in the switcher. The digest has a section per company.
  - **Module catalogue correction:** the **Group** column is the menu, so no module needs its own value for it. The value *menu* in **Shows as** is removed and the 20 modules that had it now read *page*. **Shows as** keeps seven values: *page*, *feature*, *header*, *record*, *channel*, *country label* and *solution label*. This corrects ADR-0008 decision 1 of the module catalogue changes, and the legend in `docs/ROADMAP.md`.
- **Consequences:**
  - `security-and-roles.md` §4.5 states the private-task exception. Phase 02 does not build private tasks, but phase 04 must test that support grants, exports and audit reads never return a private task's content, and that changes to one are logged without it.
  - `requests-and-jobs.md` §4 no longer has a `job_task` table. Phase 04 builds job tasks as `tasks.task` linked to the job.
  - Phase 04 builds the four D5 specifications as written. Every area of the current operations system now has a decided specification, so it can be retired in phase 04 once the migrations are done.
  - The four statuses in `docs/design/README.md` read "owner decisions taken".
  - Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each D5 specification's decision section. For private tasks: an administrator or auditor override for compliance reads. This was rejected because people keep personal notes in tasks and the owner wants today's rule kept. For *Shows as*: keeping *menu* as a value. This was rejected because the Group column already is the menu, so the value said nothing the column did not.
