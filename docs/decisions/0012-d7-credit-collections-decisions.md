# 0012 — Decisions in the D7 receivables specifications: credit management, and collections and disputes

- **Status:** decided, 24 Dec 2026, by the owner: "I accept all recommendations".
- **Context:** Documentation session D7 wrote two receivables-side specifications in `docs/design/modules/` ([pull request #39](https://github.com/shishany/algonova-erp/pull/39)): credit management (catalogue #162) and collections and disputes (#163). Each ended with decisions for the owner with a recommendation written in: 8 for credit management and 9 for collections and disputes. The owner accepted every recommendation. The sections' headings are changed from "Decisions for the owner" to "Decisions taken", and the status rows in `docs/design/README.md` read "owner decisions taken (D7, ADR-0012)". Other documentation pull requests open at the same time keep their own records.
- **Decision:** The following are taken.
  - **Credit management (`credit-management.md` §11):**
    1. **A separate `credit` schema; the dated limit stays in parties.** The limit stays in `masterdata.credit_limit` (with tolerance and approval) and changes only through the parties command.
    2. **The score advises and never decides.** It gives a risk class and a suggested limit; a person sets limits and blocks. The class is the segment collections uses.
    3. **Exposure.** Open invoices, approved unbilled work and disputed amounts count; unallocated receipts reduce it; post-dated cheques and cover do not reduce it until deposit, or until the owner switches cover on.
    4. **Rules propose blocks; a person confirms and releases.** A finance user confirms a proposal within the day; release is also a person.
    5. **Exceptions expire.** An exception covers one document and expires after 14 days; a standing exception for a customer lasts up to 90 days and needs the owner's approval.
    6. **No external rating feed now.** The analyst types a rating with a note; scoring uses Algonova's own history. A bureau subscription needs the owner's approval later (ADR-0001).
    7. **Annual review, shorter for weaker classes.** Every limit is reviewed every 12 months, every 6 for class C and D; an overdue review is a KPI, not a block.
    8. **Limits are per company; the Group view reads across them.** The Group context shows a customer's exposure across companies without enforcing a shared limit.
  - **Collections and disputes (`collections-and-disputes.md` §11):**
    1. **A separate `collections` schema** takes over reminders, contacts, promises and disputes from receivables. Receivables keeps the invoice, receipt, aging, credit note and write-off commands.
    2. **A dispute pauses only the disputed amount;** the rest of the invoice keeps its steps.
    3. **A promise pauses reminders until its date plus one business day;** a second broken promise in 90 days escalates. The latest promise date is 30 days ahead for a collector (more with the manager), with at most two open promises per customer.
    4. **Strategies follow the risk class,** three delivered (standard, firm, close watch), with the days as dated configuration the owner sets.
    5. **Channels now: email, in-app notification and print.** SMS and WhatsApp wait for the provider decision open in the notifications specification.
    6. **Accepted disputes end in a credit note,** requested from receivables; the case closes only when the note is issued.
    7. **Referral is a status and a hand-off note,** not a legal module.
    8. **Collectors are assigned by rule** (business line, customer group, amount band), with sticky assignment and a manager override with a reason.
    9. **No late-payment fee or interest by default.** If a contract states one, it is added later as a dated rule that creates a debit note through receivables, with the contract reference.
- **Consequences:**
  - **Schema alignment.** The dated limit stays in `masterdata.credit_limit`; `credit` holds scores, exposure, block proposals, exceptions and reviews. The unbuilt `contact_log`, `promise`, `dispute_case` and `dunning_step` move from the `ar` schema to a new `collections` schema. `invoicing-and-receivables.md` §3.4, §3.5 and §4 now point to `collections-and-disputes.md` and to `masterdata.credit_limit`. The events `ar.dispute.opened`, `.closed` and `ar.credit.blocked` remain as aliases for one release.
  - Phase 05 builds both modules as written, after receivables; `collections` is created as its own schema, so receivables needs no data migration for these tables (none was built).
  - Blocking and releasing a customer stay commands of the parties module, called by `credit`; no module writes another's tables.
  - Changing any of these decisions needs a new record that supersedes this one.
- **Alternatives considered:** the alternatives named in each decision of the two specifications, including automatic limits from the score, automatic blocking by days overdue, an open-ended per-customer exception, a bought rating feed, a group limit, keeping reminders and disputes in `ar`, one strategy for all customers, and interest on every overdue invoice.
