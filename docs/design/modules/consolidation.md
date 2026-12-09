# Intercompany and consolidation — التوحيد بين الشركات

| | |
| --- | --- |
| **Group** | Finance (`docs/module-catalogue.csv` #38) |
| **Schema** | `consol` |
| **Phase** | 05 (group context, intercompany and the management view from the first posted month; the formal run from the second); group dashboards for other areas 08 |
| **Status** | Draft for owner review |
| **Owner decisions needed** | Four, in §11. The first is the owner's requirement, worded as a decision so it is confirmed in writing and cannot be lost |

## 1. Purpose and scope

Algonova has three companies (Saudi Arabia, Jordan, Oman). The owner needs to see **the group as one**: one view and one set of figures across all companies, in one currency, with transactions between the companies removed. Switching between companies one at a time is not enough. This module delivers that view, the intercompany processes that make it correct, and the formal period-end consolidation.

**In scope**
- The **Group context**: a selectable context beside each company (§3.1), carried through finance pages, dashboards and reports.
- The group perimeter: which companies are in, with method, ownership and dates.
- Intercompany transactions: partner, mirrored documents, partner accounts, matching and reconciliation.
- Translation of Jordan and Oman into the reporting currency.
- Eliminations in a separate consolidation ledger.
- The **management view** (live, provisional) and the **consolidation run** (formal, versioned, signed off).
- Group statements and the group dashboard (with `financial-statements.md` and `finance-workspace.md`).

**Out of scope**
- Non-controlling interest, equity method and ownership changes: deferred (the perimeter stores the ownership percentage so they can be added). Algonova's subsidiaries are wholly owned.
- Elimination of unrealised profit in stock: flagged for phase 06 when stock exists.
- Tax consolidation: none; each company files on its own.

**Depends on:** `general-ledger.md` (group accounts, entries), `currencies-and-rates.md` (rates, pegs, group rates), `organisation.md` (group, the company's own party), `document-flow.md` §4.5 (mirrors), `security-and-roles.md`.
**Used by:** `financial-statements.md`, `finance-workspace.md`, the owner's overview, and (through the filter context) every module's KPIs.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Group | المجموعة | The parent company and the companies in its perimeter |
| Group context | سياق المجموعة | The selection "All companies of the group", chosen in the switcher like a company |
| Reporting currency | عملة التقرير | The currency of group figures (SAR for Algonova; dated configuration) |
| Perimeter | نطاق التوحيد | The companies included, with method, ownership and dates |
| Intercompany | بين الشركات | A transaction or balance between two group companies |
| Elimination | الاستبعاد | An entry in the consolidation ledger that removes an intercompany amount from the group figures |
| Management view | العرض الإداري | Live group figures between runs, marked provisional |
| Consolidation run | دورة التوحيد | The formal period-end consolidation, versioned and signed off |
| Translation reserve | احتياطي الترجمة | The difference created by translating at different rates |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/consolidation.md`).

## 3. Business processes

```mermaid
flowchart LR
  C1[Company ledgers] --> M[Group mapping<br/>to group accounts]
  M --> T[Translate<br/>to reporting currency]
  T --> E[Eliminate<br/>matched intercompany]
  E --> V[Management view<br/>live, provisional]
  E --> R[Consolidation run<br/>version n, signed off]
  R --> S[Group statements<br/>and dashboard]
  V --> S
```

### 3.1 The Group context (the consolidated view or account)
1. The company switcher lists the person's companies **and, when they hold the group permission, the Group** as one more choice. Selecting the Group puts the whole session in group context: the top bar shows "Group" with the reporting currency and the rate date.
2. Pages declare whether they are **group-capable**. Finance overview, income statement, balance sheet, cash position, receivables and payables totals, budgets versus actual and the owner's overview are. A page that edits records (an invoice, a journal) is not: it asks the person to pick a company, and offers the company that the row belongs to when they arrive from a group figure.
3. In group context every amount is shown in the reporting currency, converted as in §3.4, with each card showing the rate date, whether the figure is provisional, and a breakdown **by company** one click away. Amounts are never added across currencies without a dated rate.
4. Drill-down works in two steps: group figure → by company and account (always allowed to a group user) → the company's entries and documents (needs membership in that company, §8).
5. A person without the group permission never sees the Group choice; a person with it but only one company membership still sees the group aggregate and nothing more.

### 3.2 Intercompany transactions
1. Each company has its own party (`organisation.md` §3.1). A document to a group company is flagged **intercompany** automatically when the party is a group company.
2. Creating a sales invoice or a recharge to a group company creates the **mirror** purchase document in the other company (as a draft awaiting acceptance, or as posted if the pair is set to auto-accept), linked with `mirrors` (`document-flow.md` §4.5). Each company sees only its own document.
3. Posting uses the posting profile event *intercompany*: the receivable and payable go to **partner accounts**, one pair per partner company, which are control accounts for consolidation.
4. Intercompany cash transfers and fixed asset transfers use the same mirror and partner accounts.

### 3.3 Reconciling intercompany
1. The **intercompany worklist** matches the two sides by mirror key and period. Each pair shows both amounts in each company's currency, the difference, and its cause: *timing* (one side not yet posted), *rate*, *missing side*, or *amount*.
2. A person with the intercompany reconciliation right resolves each difference: accept the mirror, post an adjusting entry in the company that is wrong (a normal reversal-based correction), or mark it as an accepted difference with a reason.
3. The consolidation run is refused while unresolved differences above the dated tolerance exist, unless the finance manager forces it with a reason (the force is part of the version record).

### 3.4 Translation
1. Rates come from the shared group rates (`currencies-and-rates.md` §3.5). SAR, JOD and OMR are pegged to the dollar, so rates between them are exact cross rates through the peg.
2. Per company: assets and liabilities at the **closing rate** of the period end; income and expenses at the **average rate** of each month (the monthly average rate type); equity at the **historical rate** of the movement.
3. The difference lands on the **translation reserve** account of the group (through the consolidation ledger only, never in a company).
4. A missing rate stops the run and shows the pair and date; the management view shows the amount unconverted with a warning (`reporting-and-kpis.md` §4.5 rule 4).

### 3.5 Eliminations
Rules generate entries in the **consolidation ledger** (`consol.entry`), never in a company ledger:
- intercompany receivable against payable (partner accounts);
- intercompany income against cost (by mirrored documents);
- intercompany dividends and capital against the investment and equity (by the opening perimeter entry);
- intercompany fixed asset transfer gain or loss.
Each elimination entry links to the matched pairs behind it.

### 3.6 The two tiers
| | **Management view** | **Consolidation run** |
| --- | --- | --- |
| Purpose | See the group now | The group's official period figures |
| Data | Live company ledgers | Frozen at the run |
| Rates | Latest dated rate | Period rates as defined in §3.4 |
| Eliminations | Matched pairs only; unmatched differences shown | All rules; differences resolved |
| Status | **Provisional**, marked on every card | Version n; **final** after sign-off |
| Who | Anyone with the group permission | Finance manager runs; owner signs off |

A re-run creates the next version and keeps the earlier ones. A signed-off period is never changed; a correction in a company after sign-off appears in the next period's run as an adjustment line with its reason.

### 3.7 Setting up the group
The finance manager of the parent company defines the perimeter (company, method *full* or *not consolidated*, ownership %, from and to dates), the reporting currency, the group chart and the mapping, the elimination rules and tolerances. Adding a company (a new country) means adding a perimeter row and a mapping; no code change.

## 4. Data model (`consol` schema)

The `consol` tables belong to the **parent company** (`company_id` = parent). Group users read them through functions that check the group permission (§8), not through the company membership rule.

| Object | Key fields | Notes |
| --- | --- | --- |
| **group_setting** | parent company, reporting_currency, average_rate_type, closing_rate_type, tolerance, valid_from | Dated configuration |
| **perimeter_company** | company, method (full, not_consolidated), ownership_pct, valid_from, valid_to | Companies in the group |
| **partner_account** | company, partner_company, receivable_account, payable_account, valid_from | Used by posting profiles |
| **intercompany_pair** | mirror_key, company_a, doc_a, company_b, doc_b, period, amount_a, amount_b, currency_a, currency_b, difference, cause, state (open, resolved, accepted), reason | Read model rebuilt from mirrors, plus resolutions |
| **elimination_rule** | key, kind, source accounts, target accounts, order, valid_from/to | Dated |
| **version** | period, number, kind (run), state (draft, final, superseded), rates snapshot, forced (bool), force_reason, signed_off_by/at | Immutable once final |
| **entry**, **line** | version, group_account, company, debit, credit (reporting currency), kind (translated, elimination, reserve, adjustment), source link | The consolidation ledger |
| **balance** (read model) | version or live, company, group_account, period, amount_company_currency, amount_reporting | Feeds the group context |

## 5. Rules and calculations

1. **Exactness.** Rates at 9 decimals, amounts at the reporting currency's decimals after the last step; the translated trial balance must balance, and any residual goes to the translation reserve, not to a plug elsewhere.
2. **No cross-currency totals without a dated rate**; each group figure records its rate date and rate source.
3. **Unmapped accounts** block the run and are flagged in the management view.
4. **Intercompany balances** after elimination must be zero within tolerance; otherwise the version cannot be final.
5. **Perimeter dates** decide inclusion per period; a company joining mid-year contributes from its date.
6. **Final versions are immutable**; the superseded flag changes only on a newer final.
7. **Group data never copies company rows**: group read models hold amounts per company, account and period, not documents (§8).

## 6. Approvals and events

| Scenario | Start-condition fields | Default steps |
| --- | --- | --- |
| Run with forced differences | period, total difference | Finance manager, then owner |
| Sign off consolidation | period, version | Owner |
| Change the perimeter | company, method | Finance manager, then owner |

**Events published:** `consol.pair.matched`, `.difference.found`, `consol.run.started`, `.completed`, `consol.version.signed_off`, `consol.perimeter.changed`.
**Listens to:** `ledger.entry.posted`, `ledger.period.closed`, `core.rate.entered`, mirror creation in document flow.

## 7. Screens, reports and KPIs

**Screens:** the **switcher with the Group choice**; group overview (company cards and group total); intercompany worklist; perimeter and settings; mapping monitor (unmapped accounts); versions list and run page (steps, rates used, blockers, differences, forced); group statements and drill (group → company → account → entries); elimination entries list.
**Print outputs:** consolidated statement pack in both languages (`financial-statements.md`).
**KPIs** (group context; each also available per company):

| KPI | Formula |
| --- | --- |
| Group revenue, cost and margin | From the consolidation ledger (or the management view), in the reporting currency |
| Group cash | Sum of bank and cash balances translated at the latest closing rate |
| Intercompany unresolved | Count and total of open pairs with a difference |
| Unmapped accounts | Count |
| Share of revenue by company | Company revenue ÷ group revenue |

### 7.1 Where this reaches beyond finance

The Group context is a platform feature, not only a finance one. These existing specifications must carry it; each change is written as a decision here and is applied when the owner accepts decision 1.

| Specification | Change |
| --- | --- |
| `security-and-roles.md` §3 and §4.4 | A **group permission** (`consol.group.view`, `consol.group.drill`), and functions `core.my_group_ids()` and `core.in_group_scope`. Group read models are exposed only through them; they return aggregates, never company rows |
| `data-model-conventions.md` §5 | The sentence "reports that span companies need a group permission" becomes a rule with this mechanism; every module that offers group figures publishes a **group read model** of amounts per company, account or KPI, and period, not documents |
| `reporting-and-kpis.md` §4.5 and §4.6 | The KPI filter context gains `scope: company | group`; group values convert at the dated rate and show the rate date; the owner's overview is group-capable |
| `screen-engine.md` §3 | Pages declare `group_capable`; the top bar renders the Group choice; a non-capable page asks for a company |
| `daily-overview.md` | *My day* stays one company at a time (ADR-0009). The Group appears only on the owner's overview page and in the digest's group section |
| `notifications.md` | The digest gains a group section for people with the group permission |
| `organisation.md` | The group definition and reporting currency live in `consol.group_setting`; the company switcher shows companies and Group |
| Modules of phases 06 to 08 (sales, purchasing, stock, HR, service) | Each publishes group read models for its KPIs (pipeline, open orders, stock value, headcount, tickets) so the Group context works for them without redesign |

**Phase 02 note:** the switcher built in Phase 02 lists companies only. The Group choice is added in phase 05; the Phase 02 design needs no change except to leave room for a non-company entry in the list.

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Group viewer (owner, executives) | `consol.group.view`: group context, aggregates by company and group account |
| Group analyst | Plus `consol.group.drill`: aggregate drill to entries by account and period, without document detail |
| Intercompany accountant | Reconcile pairs in their own companies |
| Finance manager (parent) | Perimeter, mapping, rules, run |
| Owner | Sign off, force a run |

**Security rules**
- Group read models contain amounts per company, account and period. A group viewer never gets a document, party name or line text without membership in the company that owns it.
- `consol.group.view` is granted per person by the owner; it is a **security-sensitive grant** in the audit sense (`audit-and-history.md`): its grant, use of the Group context and every export from it are logged.
- A company administrator cannot grant the group permission.
- Exports of group figures need their own `export` right.

## 9. Data migration and import

At cut-over the finance manager loads the perimeter, the group chart and mapping, the opening intercompany balances per pair, and the opening equity and investment elimination from the share capital of each subsidiary. No history is consolidated before cut-over. Reconciliation: the group opening trial balance equals the translated sum of the company opening balances with eliminations.

## 10. Acceptance checks

1. A person with the group permission selects the Group, sees the group overview in SAR with the rate date, and a breakdown by company; without the permission the choice is absent.
2. A person with the group permission and no membership in company B sees B's aggregates but cannot open B's invoices or entries; an attempt is refused and logged.
3. An invoice from company A to company B creates the mirror; both post to the partner accounts; the pair matches; the elimination removes the receivable and payable and the income and cost.
4. A missing JOD to SAR rate stops the run and names the pair and date; the management view shows the amount unconverted with a warning.
5. Translating a trial balance leaves the reserve as the only balancing difference; the translated trial balance balances.
6. A final version cannot be edited; a re-run creates version 2; a correction after sign-off appears as an adjustment line in the next period.
7. A forced run records who forced it and why.
8. RLS: company B cannot read company A's rows; group read models expose no row-level company data to group users.
9. The Group context works with every group-capable page in both languages and both directions.

## 11. Decisions for the owner (each with a recommendation)

1. **A consolidated multi-company view is mandatory.** *The owner's requirement (9 Dec 2026), written as a decision so that it is confirmed and cannot be lost:* Algonova ERP has a **Group context** that shows all companies together in one reporting currency, with intercompany removed, beside the existing one-company-at-a-time switching. It is a platform feature (§7.1), not only a finance report. *Recommended:* confirm, and build the Group context, perimeter, intercompany and management view in phase 05, with the formal run from the second month. The alternatives are a separate Group application (a second place to sign in and two ways to reach the same pages) or switching with exported spreadsheets (not a view, and it breaks the exactness rules).
2. **Who sees the group, and how far they can drill.** *Recommended:* the owner grants `consol.group.view` per person; group users see aggregates by company, account and period; entry-level drill needs `consol.group.drill`; documents and party details always need membership in the company. This keeps the existing company separation intact. The alternative gives the group view all detail, which removes the separation between companies that clients and auditors rely on.
3. **Two tiers: management view now, formal run at period end.** *Recommended:* a live provisional view for the owner between runs, and a versioned signed-off run for the official figures. The alternative is only a period-end run (nothing to look at during the month) or only a live view (no stable official figures).
4. **Reporting currency and rates.** *Recommended:* SAR as the reporting currency; closing rate for the balance sheet, monthly average for income and expenses, historical for equity; rates from the shared group rates, with the peg between SAR, JOD and OMR. The alternative is a single closing rate for everything, which is simpler but misstates income for months with a large movement (not relevant while the currencies stay pegged, so this choice costs nothing now and keeps the method right if a currency is added).
