# Daily overview — يومي

| | |
| --- | --- |
| **Group** | Productivity (`docs/module-catalogue.csv` #125, the daily overview part; tasks are `personal-tasks.md`) |
| **Schema** | `dayview` (preferences only; the items come from each module) |
| **Phase** | 04 (the page, the day-item contract, the cards of phases 03–04, the digest); KPI alerts on it 08 |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0009) |
| **Owner decisions** | Taken 9 Dec 2026: every recommendation in §11 accepted (ADR-0009) |

## 1. Purpose and scope

Each morning a person needs one page that says what to do today: their tasks, approvals waiting for them, work due or late, money to collect and to pay, renewals and documents coming up, and the projects that need attention. The daily overview is that page. It reads **day items** that every module publishes through one contract, filtered by the person's rights, and the 07:00 digest is built from the same items, so the page and the email never disagree.

**In scope**
- The **day-item contract**: what a module publishes for a person and a date.
- The **My day** page: cards in a fixed order, each from one or more modules' day items, shown only when the person has the right to see them.
- Quick add of a task, and actions on items in place (done, postpone, open, approve through the inbox).
- Filters: business line and, for managers, *mine* or *my team*.
- The home page rule: which page each person lands on after sign-in.
- The tasks and items part of the daily digest (`notifications.md` §4.3).

**Out of scope**
- Role overview pages with KPIs, charts and comparisons: reporting and KPIs (`reporting-and-kpis.md`, phase 08). The daily overview is a worklist, not a dashboard.
- The items themselves: each module owns its rules (what is due, overdue, waiting). This page never computes them.
- Approval decisions: the approvals inbox (`workflow-engine.md`); the overview shows the count and the oldest, and opens the inbox.

**Depends on:** the core (screen engine overview page type, security and field rights, notifications and digest, workflow inbox), `organisation.md` (working calendar, business lines, teams), and every module that publishes day items.

**Used by:** every staff user; the mobile app's home screen.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Day item | عنصر اليوم | One thing for a person on a date: a task, a job, an approval, a payment to collect, a renewal. Published by its module |
| Card | بطاقة | A group of day items of one kind on the page |
| Urgency | الأولوية الزمنية | Overdue, today, this week, later this month |
| Home page | الصفحة الرئيسية | The page a person lands on after sign-in |

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/daily-overview.md`).

## 3. Business processes

```mermaid
flowchart LR
  subgraph Modules
    T[Tasks] --> C
    W[Workflow inbox] --> C
    J[Requests and jobs] --> C
    A[Agreements] --> C
    E[Company expenses] --> C
    L[Legal documents] --> C
    K[CRM, commission,<br/>conformity, projects] --> C
  end
  C[Day-item contract<br/>person, date] --> P[My day page<br/>cards by rights]
  C --> D[07:00 digest<br/>same items]
```

### 3.1 The day-item contract

1. A module declares one or more **day-item sources** in code, with the module that owns them (like KPI definitions, ADR-0006). Each source is a read function `day_items(person, company, date, scope)` that returns items with: kind, title, linked record, owner, due date, urgency (overdue, today, this week, later this month), state text, amount and currency (when money), business line, and the permission needed to see the card.
2. The function runs with the person's own rights: row scopes, field rights and RLS apply as for any read. A source never widens access. Money fields hidden by field rights are absent, and a card whose permission the person lacks is not shown at all.
3. Each source must answer within its budget (500 ms at the reference volume of 1,500 open jobs per company); the page shows a card as *slow* when its source exceeds it, and the build's performance test fails above twice the budget.
4. The same sources feed the digest; the digest lists overdue and today's items only.

### 3.2 The page

1. Cards in this order, each shown only when it has items or is always-on (tasks, approvals), and only to people with its permission:

| # | Card | Source | Shown to |
| --- | --- | --- | --- |
| 1 | Quick add | tasks | Everyone |
| 2 | My tasks: overdue and today | `personal-tasks.md` | Everyone |
| 3 | Approvals waiting for me | workflow inbox | Everyone with approvals |
| 4 | My work: jobs due and overdue | `requests-and-jobs.md` | Business line members |
| 5 | Waiting and blocked | requests and jobs (waiting for the client too long, blocked by another job) | Business line members |
| 6 | Team overdue | tasks and jobs of the team | Managers and business line admins |
| 7 | Follow-ups and deals to look at | `crm.md` (follow-ups due, stale deals, on-hold reviews) | Sales users |
| 8 | Renewals due | `agreements-and-renewals.md` (overdue or inside the notice period) | Business line admins, sales |
| 9 | Certificates and assessments | `conformity-advisory.md` (certificates to renew, assessments waiting, codes to review) | Conformity staff |
| 10 | Money to collect | billed and unpaid, oldest first (requests and jobs in phase 04; receivables from 05) | Finance and business line admins |
| 11 | Expenses to pay | `company-expenses.md` expected list: overdue, this week (to Saturday), later this month | Finance |
| 12 | Commission to settle | `commission.md` draft statements | Finance manager, company administrator |
| 13 | Company documents expiring | `company-legal-documents.md` (lapsed, within 60 days) | Holders of `legaldocs.document.view` and responsible people |
| 14 | Projects needing attention | projects running, paused, stopped; longest unchanged first | Project owners, managers |
| 15 | KPI alerts (phase 08) | reporting and KPIs | Per alert rule |

2. Amounts are shown per currency, never summed across currencies (CLAUDE.md rule 5).
3. Each item opens its record; tasks can be marked done or postponed in place; approvals open the inbox at that item.
4. A **business line** filter narrows every card; a manager switches between *mine* and *my team*.
5. A person can collapse or hide cards for themselves; they cannot add cards they have no right to. The company can change the order for a role.
6. The page refreshes on open and every 5 minutes while visible; each card shows when it was computed. A failing card shows an error and never blocks the others.

### 3.3 Home page

Every staff user lands on **My day** after sign-in. The role's overview page (phase 08) is one click away, and a person may choose the role overview as their home instead. Portal users land on the portal.

### 3.4 Several companies

The page shows the current company (security: one company at a time). The company switcher in the header shows a count of overdue items for each of the person's other companies, computed by each company's own sources under that membership. The digest is one message per person, with a section per company.

The **Group context** (ADR-0010) does not change this: My day is not group-capable, so choosing *Group* in the switcher and opening My day asks the person to pick a company. Group figures appear only on the owner's overview page and in the digest's Group section (`notifications.md` §4.3).

### 3.5 Design language (ADR-0010)

My day uses the card shell, buttons and tone of `finance-workspace.md` §7.1: at most one action per card, one gold next-best-action on the page, designed loading, empty, stale and error states. It follows the same **click budget**: any count's records in two clicks, and each frequent task in three or fewer.

## 4. Data model (`dayview` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **source** (code registry, not a table) | key, module, card, permission, budget_ms, order | Declared in code by each module |
| **preference** | app user, company, home (my_day, role_overview), hidden_cards, collapsed_cards, default_scope (mine, team), business_line_filter | Company data with the standard columns; readable by the person only |
| **role_layout** | role, card order, cards hidden for the role | Delivered per role template; companies rearrange |

## 5. Rules and calculations

1. **Urgency** uses Riyadh business dates: *overdue* before today; *today*; *this week* from tomorrow to Saturday; *later this month* to the month's end. Working days are not used for urgency; each module's own rules decide due dates.
2. **Rights first.** A card appears only with its permission; items appear only through the person's row scopes; hidden fields stay absent.
3. **No computation here.** The page orders and groups what sources return; it never decides what is due.
4. **Counts in the switcher** are counts only, computed per membership; no record data of another company is shown.
5. **The digest** contains overdue and today's items, only when there is something to report, at 07:00 Riyadh on working days, and can be turned off or moved (`notifications.md` §4.3).

## 6. Approvals and events

No workflow scenario. **Events published:** none (read-only page). **Listens to:** nothing; it reads sources on demand.

## 7. Screens, reports and KPIs

**Screens:** **My day** (cards above, business line filter, *mine / my team*, quick add); **Customise** panel (hide, collapse, home page choice); **Role layouts** (company administrator).

**KPIs (for the analytics engine, phase 08)**

| KPI | Formula |
| --- | --- |
| Daily use | Staff who opened My day on a working day ÷ active staff |
| Overdue items per person | Overdue day items per person, by kind |
| Slow cards | Sources over their budget in the last 7 days |

## 8. Permissions

| Role (template) | May |
| --- | --- |
| Any staff user | Open My day; customise it for themselves |
| Company administrator | Role layouts |

Each card's permission is the permission of the data behind it (for example, *Expenses to pay* needs `expenses.expense.view`). There are no owner-only flags.

## 9. Data migration and import

Nothing is migrated except each person's morning email choice (on or off), which becomes their digest preference.

## 10. Acceptance checks

1. A business line member sees cards 1–5 and no money card; a finance user also sees *Money to collect* and *Expenses to pay*; the company documents card appears only for holders of its permission and for responsible people.
2. A private task of someone else never appears in a manager's *Team overdue*; shared and module tasks do.
3. An amount hidden by a field right is absent from the card, the digest and the page's data.
4. The digest for a person lists exactly the overdue and today's items the page shows for that date.
5. With 1,500 open jobs, each card answers within 500 ms; a source made to fail shows an error on its card only.
6. Items in SAR and JOD are shown per currency and never summed.
7. The company switcher shows overdue counts for other companies without any of their records.
8. RLS: company B cannot read company A's preferences or role layouts, and no day-item source returns company A's items to a user of company B.
9. With *Group* chosen, My day asks for a company and shows no items.
10. A browser test walks the page's frequent tasks within the click budget, in both languages and both directions.

## 11. Decisions taken (owner, 9 Dec 2026)

1. **One day-item contract for the page and the digest:** each module publishes its day items through one contract with its own rights, and both the page and the 07:00 digest read them (recommended). Today the page runs one query per card and the morning email has its own query, so they can disagree; the contract also lets each new module add its card without changing the page.
2. **My day is everyone's home page:** every staff user lands on My day, with the role overview one click away and a personal choice to swap them (recommended). Today only the owner lands on it.
3. **One company at a time on the page, all companies in the digest:** the page shows the current company with overdue counts for the others in the switcher, and the digest has a section per company (recommended). A single page across companies would break the rule that a user sees one company's data at a time (`security-and-roles.md` §10 check 2).

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied in phase 05: My day stays one company at a time (§3.4), the card system and click budget (§3.5), and checks 9 and 10.
