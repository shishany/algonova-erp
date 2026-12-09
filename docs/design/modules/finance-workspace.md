# Finance workspace and design language — مساحة المالية ولغة التصميم

| | |
| --- | --- |
| **Group** | Finance (workspace of the finance modules; the design rules apply to every module and are recorded here because finance is the first to use them) |
| **Phase** | 05 (finance pages); the design language is built in a small packages/ui step before the first finance screen, and every later phase follows it |
| **Status** | Draft for owner review |
| **Owner decisions needed** | Four, in §11. Decisions 1 and 2 are the owner's requirement on how Algonova ERP looks and feels |

## 1. Purpose and scope

Finance people live in lists, totals and exceptions. They should get to the number they need in as few clicks as possible, from a screen that is friendly to use and that looks like Algonova's own. This specification defines the **finance workspace** (its pages, dashboards, worklists and cards) and the **design language** it uses: the card system, the button language, the tone of the interface, and the rule that dashboards show real data.

**The reference.** The owner shared reference dashboards whose card-based density Algonova ERP should match. Those images were not in the repository when this was written. This specification takes from the brief only: dense cards, scannable at a glance. The owner is asked to add the images to the research repository (`reference/ui-references/`) so the build session can check the result against them (§11 decision 4).

**In scope**
- Workspaces and pages for finance roles, and their cards.
- The **click budget**: how many clicks it may take to reach a number or finish a common task.
- The card anatomy, the button language, the interface tone and states.
- Dashboards on real KPI data only.

**Out of scope**
- The KPI registry and analytics engine themselves: `reporting-and-kpis.md`. The page types: `screen-engine.md`.
- Changes to `packages/ui` code: this is a design specification; the changes are listed in §7.1 for a build session.

**Depends on:** `screen-engine.md`, `reporting-and-kpis.md`, `consolidation.md` (Group context), `daily-overview.md`, `packages/ui` (Phase 01).
**Used by:** every module's overview and list pages.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Workspace | مساحة العمل | A role's home: its overview and the pages it uses |
| Card | بطاقة | A rectangle on an overview that shows one thing and can do one thing |
| Peek | نظرة سريعة | The top rows behind a card, opened in place without leaving the page |
| Click budget | حد النقرات | The most clicks allowed to reach a number or complete a task |
| Next best action | الإجراء التالي | The one action the page recommends now, shown in gold |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/finance-workspace.md`).

## 3. Business processes (how people work)

### 3.1 The workspaces
Each finance role opens on its own workspace. Delivered:

| Workspace | Role | First screen shows |
| --- | --- | --- |
| Owner and group | Owner, executives | Group cards by company and total: cash, revenue and margin this month, receivables overdue, payables due this week, budget used, intercompany unresolved |
| Finance manager | Finance manager | Close progress, cash position and 13-week forecast, overdue receivables, bills awaiting approval, budget exceptions, tax return status |
| Collector | Collections | Customers to chase today, promises due, disputes, receipts to allocate |
| Payables officer | Payables | Bills to enter, to approve, due this week, payment run ready |
| Accountant | Accountant | Close checklist, unreconciled bank lines, journals to approve, unmapped accounts |

A person may rearrange, hide and add the cards they may see (`reporting-and-kpis.md` §4.6).

### 3.2 The click budget
1. **A number:** from the workspace, any KPI's value is on the card (zero clicks), its **peek** of the top five rows is one click, and the full filtered list is two. No KPI is more than two clicks from its records.
2. **A task:** the ten most frequent finance tasks are done in three clicks or fewer from the workspace: record a receipt and allocate it, approve a bill, chase an overdue customer, enter a vendor bill from an attachment, start a payment run, accept a bank match, post a manual journal, open the trial balance, see a customer's balance, check a budget line.
3. **A record:** typing a number or a name in the command search opens the record in one more key press.
4. The budget is **tested**: a browser test per role workspace walks each listed path and fails if it takes more clicks than the budget (§10).

### 3.3 Cards that act
A card has a value, a comparison, a target, a trend and **at most one action**. The action runs from the card without leaving the page, for example *Chase 12* on overdue receivables opens a reminder sheet for the 12 oldest customers; *Approve 3* opens the approvals sheet; *Match 8* accepts the suggested bank matches after showing them. Anything that changes data goes through its command and approval as usual.

### 3.4 Worklists
Each role's tasks appear as a worklist with quick actions per row (approve, reject, pay, remind, allocate, accept). Worklist counts appear on the matching card. Items the person cannot act on are not shown.

### 3.5 Friendly by design
- **Plain words**, in Arabic and English, chosen with the owner: *Money owed to you* beside *Receivables*, *Bills to pay* beside *Payables*. The accounting term stays visible as the secondary label for finance staff.
- **Say what happened and what next.** Empty states, errors and confirmations say what is wrong or done and offer the next step as a button.
- **Simple and full views.** A page opens in the simple view (the columns and actions most people use) and offers *Show everything* for the full table. The choice is remembered per person per page.
- **Honest data.** A card shows when its data was computed, marks itself stale when a source stops, and shows an empty state, never an invented number.

## 4. Data model

This specification adds no business tables. It adds definitions in the `meta` and `analytics` schemas (`screen-engine.md`, `reporting-and-kpis.md`):

| Object | Key fields | Notes |
| --- | --- | --- |
| **card_definition** | key, module, kind (kpi, list, chart, action), kpi key, size, primary_action (command key or screen), peek_columns, peek_limit, group_capable, required rights | System layer; companies and people arrange, never change the formulas |
| **workspace** | key, role template, pages, cards in order | Delivered per role |
| **click_path** | workspace, task key, steps, max_clicks | Used by the budget tests |
| **label_pair** | key, plain_en/ar, term_en/ar | Plain and technical labels per concept |

## 5. Rules

1. **Real data only.** A card reads a KPI from the registry or a report from a saved definition. The product contains no demo data; the delivered workspaces show honest empty states until data exists.
2. **No raw colours** in screens: only tokens (CLAUDE.md rule 8). **Logical CSS** (start and end) and both directions tested (rule 7).
3. **Meaning is never colour alone:** every status colour has a word or icon.
4. **One gold action per page.** The accent colour marks the single next best action of the page or sheet; more than one gold button on a page fails the style test.
5. **A card never changes its formula silently:** a changed definition shows its change note on the card's info panel.
6. **Amounts** use the currency's decimals with tabular numerals; negative amounts and currencies are never colour-only.
7. **Group context:** in the Group context the cards show group values with the rate date and the provisional flag (`consolidation.md` §3.1).

## 6. Approvals and events

No workflow of its own. Actions on cards use the workflow scenarios of their modules. Events: `meta.workspace.rearranged` (audit), `analytics.card.viewed` (for the click-budget measure in production, anonymous counts only).

## 7. Screens, reports and KPIs

### 7.1 The design language (for `packages/ui`, to be built before the first finance screen)

**Card system.** One card shell with a header (label, info icon, optional menu), the value area, a footer (comparison, target bar, computed time) and an optional action. Four card kinds: KPI, list, chart, action. Compact spacing on an 8-point grid with a dense variant; rounded corners from the radius token; a subtle raised surface rather than heavy borders. Cards sit in a responsive grid of 4, 3, 2 or 1 columns and a card may span two. A card expands in place to its **peek**.

**Button language.** Algonova's buttons are its own: 
- **Primary:** fully rounded (pill) in Ocean, with an icon before the verb; one per area.
- **Soft:** tinted Ocean (the primary tint) with Ocean text, for the common secondary actions; replaces the grey outlined rectangle.
- **Next best action:** Gold with Navy text, at most one per page or sheet (§5 rule 4).
- **Quiet:** text with an icon, for tertiary actions in rows.
- **Split create:** one pill with a menu arrow for *New* (invoice, bill, receipt, journal), showing the most used choice first.
- **Danger:** a quiet button that turns solid red only in the confirmation step.
- Verb-first labels ("Record receipt", not "Receipt"), icon plus text, visible focus ring, 40 px minimum touch height, keyboard shortcut shown in the tooltip.
The current button (rectangular, with a gold accent variant) is replaced by these variants; the build session proposes the exact radius, tint and motion tokens in the style guide for owner approval, in both languages and both directions.

**Tone.** Plain, warm and short. Greeting with the person's first name and one sentence of status on the workspace ("Three bills need your approval; cash is healthy for 9 weeks"). No jargon in labels; terms in tooltips.

**States.** Every card and page has designed loading (skeleton), empty (what this shows and how to start), stale (data age and a refresh) and error states.

**Changes that reach other specifications**

| Specification | Change |
| --- | --- |
| `packages/ui` | New Button variants (pill primary, soft, next best action, quiet, split create); `KpiCard` gains `action`, `peek` and `targetBar`; new `Card` shell, `Peek`, `WorkspaceGrid` and a density token |
| `screen-engine.md` §3.1 | The *Overview* page type is a workspace grid of the four card kinds; cards declare their action and peek |
| `reporting-and-kpis.md` §4.6 | A card definition may carry one action and a peek; the dashboard configuration stores *simple/full* choice per person |
| `daily-overview.md` | *My day* uses the same card shell; its click budget is the same |
| Every module's overview (CRM, HR, service, and the rest) | Follows the card system, the button language and the click budget; each module's spec lists its cards when it is written |

### 7.2 Finance pages
Owner and group workspace; finance manager workspace; collector, payables officer and accountant workspaces; command search; each finance module's lists and object pages follow `screen-engine.md`.

### 7.3 KPIs on the workspaces
All formulas are defined in the module specifications; this workspace composes them:

| Card | Source | Action on the card |
| --- | --- | --- |
| Cash position and 13-week forecast | `cash-and-banks.md` | Open the forecast |
| Money owed to you (receivables), overdue | `invoicing-and-receivables.md` | Chase *n* |
| Bills to pay, due this week | `payables.md` | Start payment run |
| Revenue, cost and margin this month | `general-ledger.md` | Open the income statement |
| Budget used | `budgets.md` | Open exceptions |
| Tax return status | `tax-management.md` | Open the working paper |
| Close progress | `financial-statements.md` | Open the checklist |
| Bank lines to match | `cash-and-banks.md` | Match *n* |
| Intercompany unresolved | `consolidation.md` | Open the worklist |
| Unmapped accounts | `general-ledger.md` | Open the mapping monitor |

## 8. Permissions

Cards, peeks and actions check the reader's rights like any page; a card the person cannot read is not shown, and a peek shows only rows the person may see. The simple/full choice and card arrangement are personal. Workspace definitions are changed by the process owner through change sets.

## 9. Data migration and import

None. The first workspaces are delivered with the finance modules. Personal arrangements are created by use.

## 10. Acceptance checks

1. Every card on every delivered workspace reaches its records in two clicks; the browser test fails if any path exceeds its budget.
2. The ten listed finance tasks each complete within three clicks from the workspace in the test.
3. A workspace with no data shows empty states, no numbers, and no demo data exists in the database seed for production builds.
4. A stale source marks its card stale within one refresh and fires the alert.
5. No page has more than one gold button; no screen contains a raw colour value (the lint rule of Phase 01 passes).
6. Each workspace passes a visual check in Arabic and English, in both directions, at the three breakpoints.
7. A card action runs the module's command with the person's rights; a person without the right does not see the action.
8. Keyboard only: every card, peek and action is reachable and operable.

## 11. Decisions for the owner (each with a recommendation)

1. **Algonova's own button language.** *The owner's requirement (9 Dec 2026):* screens and dashboards must read as Algonova's own, with distinctive button styling. *Recommended:* adopt the button language of §7.1 (pill primary, tinted soft buttons, one gold next best action, split create) and replace the current rectangular buttons in `packages/ui` in a small step before the first finance screen, with the style guide updated in both languages and directions. The alternative keeps the current buttons and restyles later, after finance screens exist, which means restyling every finance screen once.
2. **The click budget, enforced by tests.** *Recommended:* any KPI's records in two clicks, the ten common finance tasks in three clicks, checked by browser tests on every role workspace, and the same budget required of every later module's overview. The alternative states it as a guideline only, which fades under delivery pressure.
3. **Cards that act and a friendly voice.** *Recommended:* one action per card, simple and full views, plain labels beside accounting terms, and warm microcopy as in §3.5. The alternative is read-only cards, which add a click to every task.
4. **The references and the first look.** *Recommended:* the owner adds the reference images to the research repository; the build session builds the card shell, the buttons and one finance manager workspace as the first deliverable of phase 05, and the owner approves the look on that screen before the rest are built. The alternative builds all finance screens first and reviews the look at the end, which risks rework.
