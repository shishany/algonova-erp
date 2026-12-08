# Algonova ERP — Business Process Document

Dec 3, 2026 · @Moneer Shishani · Draft v0.1 (working name)

## 1. Purpose and scope

Algonova ERP is one platform that runs every Algonova company (Saudi Arabia, Jordan, Oman) from first lead to final ledger entry. It replaces the patchwork of the Tracker, Zoho Books and spreadsheets. It is built from scratch on code Algonova already owns: of 121 business processes mapped here, 41 are already built and 53 partly built across five repositories. ERP4 is used only as a design reference (patterns and checklists), never as copied code, because its license restricts derived products.

This document defines the **13 business modules** and the **industry editions** that sit on them. For each module it gives the business processes, the records it owns, how it connects to the other modules, and how much is already built. It is the blueprint the build agents will follow, so every later design or prompt should trace back to a section here.

**How to read each module section**

- **Purpose:** one line on what the module is for.
- **Processes:** the business processes (level 2) with their coverage today.
- **Owns:** the records this module is the single source of truth for. No other module edits them.
- **Connections:** what it receives from and sends to other modules.
- **Gaps:** what must be built.

**Coverage legend** (based on the code in each repository as of 3 Dec 2026)

| Mark | Meaning |
| --- | --- |
| Built | Working code with database rules, used in production or a client demo |
| Partial | Data model or screens exist, but the process is incomplete, demo-only, or tied to one client |
| Missing | Not built anywhere |

**Design principles carried into every module**

1. One database, one client record, one item record, one employee record, shared by every module.
2. Every change goes through one command layer with an audit trail; posted financial records are never edited, only reversed.
3. Never delete: records are deactivated, as the Tracker already enforces.
4. Arabic and English from the core, right-to-left included; multi-company and multi-currency (SAR, JOD, OMR) from day one.
5. Saudi compliance built in, not bolted on: ZATCA e-invoicing, VAT, GOSI, Mudad/WPS, PDPL.
6. Every function reachable by API, so editions, portals, mobile apps and AI agents use the same rules.

## 2. What we already own

Five repositories hold most of the ERP's building blocks; two of them already share the target stack (Next.js, Supabase/PostgreSQL with row-level security). Executive Intelligence has the strongest platform base (multi-tenant, bilingual, module registry, automatic ledger posting). The Tracker has the deepest, production-tested business rules.

| Repository | Stack | What it is today | Maturity | What the ERP takes from it |
| --- | --- | --- | --- | --- |
| AlgonovaTracker | Next.js 15, Supabase, RLS, pg\_cron, Vercel | Algonova's live internal platform: workstreams, shared clients, CRM deals, agreements, requests, jobs, projects, renewals, finance tracking, commission, legal documents, client and sales portals, the full Conformity Advisory operation (SABER, HS codes, certificates) | Production, 66 migrations, 57 database rule tests | Service-delivery engine, contracts and renewals, commission rules, legal-document register, portal model, Conformity Advisory edition, never-delete and change-request rules |
| executive-intelligence | Next.js 15 monorepo (Turborepo), Supabase multi-tenant, Arabic/English | Data Hub (entry, imports, integration templates) and Executive app (role workspaces, KPIs, alerts, briefings, scenarios). Data models for finance, HR, projects, CRM, contact centre, field service, knowledge base | Client demo (Al Ajlan), 77 migrations, about 150 tables | Platform core (tenancy, roles, permissions, audit, i18n, module registry), ledger posting rules, HR and project models, contact centre, field service, KPI engine, executive dashboards |
| gym-platform | NestJS, Prisma, PostgreSQL, Expo mobile, Next.js admin | Membership platform for a women-only gym chain: plans, pricing, orders, payments, refunds, freezes, classes, bookings, coaching, door-access devices, staff attendance, revenue recognition | In progress (backend and admin screens built, part of the API wiring pending) | Membership and subscription billing, POS-style orders, device and access integration, mobile member app pattern, revenue recognition |
| AN.RSM | .NET (clean architecture), Angular | Radiation Safety Management: tenancy, employees, sources, equipment, dose, permits, transport | Demo foundation, productization plan written | RSM edition requirements; expiry and evidence patterns. Different stack, so it joins as an edition through the API, not as merged code |
| nextcomply | React (Vite), Node server | PDPL officer workspace: processing register, breaches, data-subject requests, vendors, consents, controls, evidence, SDAIA submission pack | Investor prototype | GRC module patterns: control library, corrective actions, evidence, policy and awareness |
| ERP4 (reference only) | TypeScript, Fastify, PostgreSQL | Third-party ERP: ledger, sales, purchasing, inventory, banking, spend, boards | External, license limits reuse | Checklist of core accounting, procurement and inventory processes; design patterns (command bus, immutable ledger). No code is copied |

Other repositories (Officer360, aaqid, carelink, Voya, quizate, 3sheerti) are separate client or personal products and stay outside the ERP.

## 3. Module map and shared master data

The ERP has three layers: a **Platform Core** that every module runs on, **13 business modules** that each own their records, and **industry editions** that add sector processes on top. Modules never copy each other's data; they reference the shared master records below and talk through events (for example, "invoice posted" or "job completed").

**The 13 modules**

| # | Module | Value chain it runs |
| --- | --- | --- |
| M1 | Platform Core | Identity, access, audit, workflow, documents, notifications |
| M2 | CRM and Sales | Lead to order |
| M3 | Finance and Accounting | Record to report, order to cash (billing and collection) |
| M4 | Procurement and Payables | Procure to pay |
| M5 | Inventory and Warehouse | Plan to stock |
| M6 | Contracts, Subscriptions and Renewals | Contract to renewal |
| M7 | Projects and Service Delivery | Request to delivery |
| M8 | Field Service and After-sales | Ticket to resolution |
| M9 | Contact Centre | Contact to outcome |
| M10 | HR and Payroll | Hire to retire |
| M11 | Governance, Risk and Compliance | Policy to evidence |
| M12 | Executive Intelligence | Data to decision |
| M13 | Portals | Self-service for clients, vendors, employees |

**Shared master data: one owner each, read by all**

| Master record | Owner module | Main users | Exists today in |
| --- | --- | --- | --- |
| Legal entity (company), branch, cost centre, currency | M1 / M3 | All | Tracker (3 companies, legal documents), EI (organization, business unit, cost centre) |
| Business partner (client, end client, vendor) with contacts | M2 (clients) / M4 (vendors) | M3, M6, M7, M8, M9, M13 | Tracker shared client directory with end clients; EI crm\_customer. Vendor record missing |
| Item and service catalogue (products, services, price lists) | M5 (items) / M6 (services) | M2, M3, M4, M7, M8 | Tracker services catalogue and client prices; EI kb\_product; gym plans |
| Chart of accounts, tax codes, fiscal periods | M3 | M2, M4, M5, M10 | EI fin\_account, fin\_period, posting rules. Saudi VAT codes missing |
| Employee and user | M10 (employee) / M1 (user) | All | EI hr\_employee and app\_user; Tracker profiles and salespeople |
| Asset (equipment, installed base, vehicles) | M8 | M5, M6, M11 | EI svc\_asset, svc\_vehicle |
| Workstream (line of business) | M1 | M2, M3, M6, M7 | Tracker workstreams engine |

_(Diagram in the live document: module map · 13 modules, editions, master data, core)_

Read it bottom up: the core and the master data are built once; the four groups of modules sit on them; editions, portals and executive intelligence sit on top and own no core records.

## 4. M1 Platform Core

**Purpose:** the shared foundation every module runs on: who the company is, who the user is, what they may do, and a permanent record of what they did.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Tenant and company setup | Create the tenant, its legal entities (KSA, Jordan, Oman), branches, currencies, fiscal calendar, numbering series | Partial | EI organization, business unit, code counter; Tracker legal entities. Fiscal calendar per company missing |
| User and access management | Invite, activate, deactivate users; roles per module and per workstream; row-level data limits (own clients, own team) | Built | EI role, permission catalogue, membership; Tracker roles (owner, admin, staff, sales, client) and RLS |
| Sign-in and security | Email and password, password reset, session control; MFA and SSO later | Partial | Both apps. MFA disabled in Tracker; SSO (Microsoft 365) missing |
| Audit trail | Every insert and changed field recorded with who and when; never-delete rule | Built | Tracker field history and revoked DELETE; EI audit change log |
| Change requests on locked data | Fill-once fields; others request a change, admin approves | Built | Tracker change requests |
| Workflow and approvals | Configurable approval chains (amount limits, roles) for any document: purchase request, discount, leave, journal | Partial | EI approval requests exist for the contact centre only. Generic engine missing |
| Notifications and reminders | In-app bell, daily morning email, escalations, scheduled jobs | Built | Tracker notifications, pg\_cron reminder worker, morning mail; EI app notifications and alert rules |
| Documents and attachments | Store files against any record, versions, expiry dates, e-signature | Partial | Tracker document slots (links only, uploads off); EI ticket evidence photos. Central document store missing |
| Search and saved views | Global search, saved filters per user | Built | Tracker search and saved searches; EI saved views |
| Imports and data migration | Templates, field mapping, dry run, error report | Built | EI integration import jobs and field mapping; Tracker Excel and job-sheet imports |
| API, webhooks and AI agent access | REST API, outbound events, MCP server for Claude agents | Missing | None |

**Owns:** tenants, companies, branches, users, roles, permissions, audit log, workflow definitions, notification rules, documents, numbering series.

**Connections**

- **Gives every module:** identity, permissions, audit, approvals, notifications, attachments, numbering.
- **Receives from M10:** employee status (a leaver's user is switched off automatically).
- **Receives from M11:** access-review and policy rules.

**Gaps:** generic approval engine; central document store with expiry and e-signature; MFA and Microsoft 365 single sign-on; public API, webhooks and MCP server; per-company fiscal calendar.

## 5. M2 CRM and Sales

**Purpose:** turn a contact into a signed order, and know at every step who owns the deal and what it is worth.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Lead capture and qualification | Leads from web, imports, campaigns, referrals; dedupe; assign owner; qualify | Partial | EI crm\_lead with status history; Tracker accounts start as Prospect. Lead base and campaigns still in Zoho CRM |
| Account and contact management | One shared account per company across all workstreams, several contacts, primary contact, end clients under a parent | Built | Tracker CRM accounts and contacts (Phase 18E); EI crm\_customer and contacts |
| Opportunity pipeline | Stages New, Qualified, Proposal, Negotiation, Won, Lost (reason), On hold; value, close date, owner, source | Built | Tracker deals with stage history; EI opportunity and pipeline stages |
| Activities and follow-ups | Calls, meetings, notes, follow-ups that appear in My Day and the morning email | Built | Tracker CRM activities; EI crm\_activity and tele-sales follow-ups |
| Quotation | Build a quote from the catalogue and client price list, discounts with approval, versions, PDF in Arabic and English | Partial | Tracker quotations (parked); EI crm\_quotation. Discount approval and bilingual PDF missing |
| Sales order and confirmation | Accepted quote becomes an order; order triggers delivery (M5), work (M7) or a contract (M6) | Partial | EI crm\_sale\_order and deliveries (demo data). Real hand-off to other modules missing |
| Referral and commission | One referring salesperson per client; commission = payment before VAT x (1 - 20%) x rate (5% or 10%), on every service and renewal | Built | Tracker commission settings, lines and statements |
| Sales targets and performance | Targets per salesperson, team and period; actual vs target | Partial | EI crm\_sales\_target, tele-sales agent targets |
| Marketing campaigns | Segments, email campaigns, results back to leads | Missing | Today in Zoho CRM and Brevo |

**Owns:** leads, accounts (clients and end clients), contacts, opportunities, activities, quotations, sales orders, sales targets, referral links.

**Connections**

- **Sends to M3:** won order values for billing; commission lines on each client payment.
- **Sends to M5:** stock reservation and delivery requests for product orders.
- **Sends to M6:** a won service deal becomes an agreement with client-specific prices.
- **Sends to M7:** a won deal creates a request, project or job (as the Tracker does today).
- **Receives from M9:** leads and quotation signals from tele-sales calls.
- **Receives from M3:** payments received, which release commission.
- **Feeds M12:** pipeline, win rate, lead-to-cash KPIs.

**Gaps:** discount approval; bilingual quotation PDF; order hand-off to stock, work and contracts; campaigns, or a sync with Zoho CRM until it is retired.

## 6. M3 Finance and Accounting

**Purpose:** the single set of books for each Algonova company: every invoice, payment, cost and salary lands here as a posted, unchangeable entry, and the statements come straight from it. This module is what replaces Zoho Books.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| General ledger | Chart of accounts per company, journal entries that must balance, posted entries never edited (reversal only), periods open and closed | Partial | EI fin\_account, journal rules (balance check), periods, period sign-off. Reversal-only rule and per-company charts to harden |
| Automatic posting | Invoices, receipts, bills, payroll, stock moves and project costs post their own journal lines through posting rules | Partial | EI posting rules for invoices, receipts and project costs. Bills, payroll, stock, fees missing |
| Customer invoicing (billing) | Invoice from an order, job, milestone, subscription or renewal; credit and debit notes; Arabic/English layout | Partial | EI fin\_invoice; Tracker records billed amounts per job but does not issue invoices; gym VAT receipts. Credit notes missing |
| ZATCA e-invoicing (Fatoora Phase 2) | UBL XML, QR code, cryptographic stamp, clearance (B2B) or reporting (B2C) through the ZATCA API, onboarding of each device | Missing | None |
| Collections (accounts receivable) | Receipts allocated to invoices, aging, reminders, dunning, client statements | Partial | EI receipts and allocations; Tracker billed, paid and unpaid per job with oldest-first list. Dunning and statements missing |
| Expenses and recharges | Company expenses, recurring expenses, fees paid for a client re-charged at cost + 10% | Built | Tracker expenses (recurring, re-charge markup); EI fin\_expense |
| Cash and bank | Bank accounts, statement import, reconciliation, cash position, cash forecast | Partial | EI cash forecast. Bank accounts and reconciliation missing |
| VAT and tax | Saudi VAT (15%) and Jordan and Oman rates, tax codes on every line, VAT return working papers, withholding tax | Missing | Tracker is explicitly before-VAT; VAT returns done in Zoho Books today |
| Revenue recognition | Spread subscription and project revenue over the service period | Partial | EI revenue recognition; gym revenue runs |
| Budgets and cost centres | Budget per company, cost centre and workstream; actual vs budget | Partial | EI fin\_budget and cost centres; Tracker per-workstream finance views |
| Multi-company and consolidation | Separate books for KSA, Jordan, Oman; intercompany charges; group view in one currency with FX rates | Missing | Tracker keeps totals per currency and never converts |
| Fixed assets | Asset register, depreciation runs, disposal | Missing | None |
| Financial statements and close | Trial balance, P&L, balance sheet, cash flow per company and consolidated; month-end checklist | Partial | EI print statements and finance KPIs (demo data) |

**Owns:** chart of accounts, journals, customer invoices, credit notes, receipts, bank accounts, tax codes, budgets, fixed assets, FX rates, periods.

**Connections**

- **Receives from M2:** orders to bill; commission to accrue.
- **Receives from M4:** vendor bills and payments to post.
- **Receives from M5:** stock valuation and cost of goods sold.
- **Receives from M6:** subscription and renewal invoices, on schedule.
- **Receives from M7:** billable jobs, milestones, project costs and timesheets.
- **Receives from M8 and M9:** paid service visits, warranty claims, contact-centre payments.
- **Receives from M10:** payroll journal, GOSI, end-of-service accruals.
- **Sends to M2:** payment received (releases commission, updates the client's credit).
- **Sends to M12:** every financial KPI; **to M13:** invoices and statements in the client portal.

**Gaps:** ZATCA Phase 2 (the first thing to build, since no Saudi invoice can be issued without it); VAT; bank reconciliation; credit notes; multi-company consolidation and FX; fixed assets; reversal-only posting.

## 7. M4 Procurement and Payables

**Purpose:** buy what the business and its clients need (hardware, licences, subcontracted work, certification body fees) at the agreed price, and pay vendors on time. This matters most for Algonova's Technology workstream, which resells NinjaOne, Bitdefender and hardware through partners like Rasain and Digital Plan.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Vendor onboarding | Vendor record, CR and VAT number, bank details, documents, approval, rating | Missing | Tracker conformity bodies and manufacturers are master lists, not vendors |
| Purchase request | Staff request goods or services against a project, job or cost centre; approval by amount | Missing | None |
| Request for quotation and comparison | Ask several vendors, compare offers, pick one | Missing | None |
| Purchase order | PO to the vendor, linked to the client deal it serves (back-to-back for resale) | Missing | None |
| Goods and service receipt | Receive items into stock (M5) or confirm a service was delivered | Missing | None |
| Vendor bill and three-way match | Bill matched to PO and receipt before approval; posts to M3 | Partial | EI fin\_vendor\_bill (record only, no matching) |
| Vendor payment | Payment runs, partial payments, withholding tax for foreign vendors | Partial | EI fin\_vendor\_payment (record only) |
| Partner and reseller pricing | Cost price from the distributor, Algonova margin, client price | Missing | Tracker client price lists cover the selling side only |
| Subcontractor and commission payables | Freelance salespeople and subcontractors paid after the client pays | Built | Tracker commission statements (weekly or monthly payout) |

**Owns:** vendors, purchase requests, RFQs, purchase orders, receipts, vendor bills, vendor payments, vendor price lists.

**Connections**

- **Receives from M2 and M7:** a won deal or project creates purchase requests for the items it needs.
- **Receives from M5:** reorder requests when stock falls below minimum.
- **Sends to M5:** goods received into stock.
- **Sends to M3:** vendor bills and payments, posted automatically.
- **Uses M1:** approval chains by amount; **M13:** vendor portal for quotes, POs and bill status.

**Gaps:** almost the whole module. It is the largest missing area and is well covered by ERP4's reference design.

## 8. M5 Inventory and Warehouse

**Purpose:** know what stock exists, where it is, what it cost, and which serial number went to which client, so that sales, field service and warranty all work from the same truth.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Item master | Items with SKU, category, unit, barcode, brand, model, HS code, serial or batch tracking, bilingual names | Partial | EI kb\_product and families (with knowledge base); Tracker models, brands, HS codes (Conformity Advisory master data) |
| Warehouses and locations | Several warehouses per company, bins, technician vans as mobile locations | Partial | EI product stock by location, van stock |
| Stock receipts | Receive from purchase orders, returns, transfers | Partial | EI incoming stock (record only). Link to POs missing |
| Reservations and delivery | Reserve stock for an order, pick, pack, deliver, proof of delivery | Partial | EI stock reservations and crm deliveries (contact-centre flow) |
| Transfers and adjustments | Move between warehouses or vans; counts and adjustments with reason and approval | Missing | None |
| Serial and warranty tracking | Serial captured on delivery and on service visits; warranty start and end per serial | Partial | EI visit serials and warranty requests (Al Ajlan flow) |
| Costing and valuation | Average cost, landed cost (freight, customs), stock value posted to M3 | Missing | None |
| Replenishment | Minimum and reorder levels create purchase requests | Missing | None |

**Owns:** items, units, warehouses, bins, stock balances, stock moves, serial numbers, batches, item costs.

**Connections**

- **Receives from M4:** goods received; **from M2:** reservations and delivery requests.
- **Sends to M3:** stock value, cost of goods sold, adjustments as journal entries.
- **Sends to M4:** reorder requests.
- **Shares with M8:** van stock, spare parts used on visits, serial and warranty status.
- **Shares with M9:** live stock in the agent's call screen.

**Gaps:** costing and valuation; transfers and counts; replenishment; a real link from receipts to purchase orders.

## 9. M6 Contracts, Subscriptions and Renewals

**Purpose:** hold every commercial promise in one place (what was agreed, at what price, until when) and make sure no renewal is ever missed. This is the engine behind Algonova's recurring revenue: managed IT, licences, SLAs, Conformity Advisory annual agreements and gym memberships.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Service catalogue | Services per workstream, one-time or recurring (monthly, annual), standard prices, terms text | Built | Tracker services catalogue (per workstream) and CA services |
| Agreements with client prices | Agreement held by one of the Algonova companies, lines per service with the agreed price and currency, scope text, lock after signing | Built | Tracker agreements, agreement lines, agreement scope and service lock |
| Contract issue and signature | Issue the contract or NDA, client downloads, uploads signed copy, staff approve | Built | Tracker onboarding flow (terms, NDA, contract approval) |
| Subscription billing schedule | Each recurring line produces invoices on its dates (M3), with proration and price increases | Partial | Tracker expected income per month (tracking only); gym pricing engine and renewals. Invoice generation missing |
| Renewal management | Reminder 45 days before renewal to the workstream's sales mailbox; outcomes Renew, Not renewing, Snooze | Built | Tracker renewals register, ws\_renewal\_mail, agreement-reminders worker |
| SLA and service contracts | Response and resolution times, covered assets, visit counts, penalties | Partial | EI svc\_contract, SLA policy, contract assets (Al Ajlan) |
| Memberships (B2C subscriptions) | Plans, add-ons, promotions, freeze, transfer, upgrade, cancel window | Partial | gym-platform memberships, freezes, promotions, transactions ledger |
| Amendments and change orders | Change scope or price mid-term with history | Partial | EI prj\_contract\_change (projects only) |

**Owns:** service catalogue, agreements, agreement lines, client price lists, subscriptions, SLA policies, memberships, renewal register.

**Connections**

- **Receives from M2:** won deals become agreements.
- **Sends to M3:** scheduled invoices; deferred revenue.
- **Sends to M7:** requests a client raises under an agreement use its prices.
- **Sends to M8:** SLA terms and covered assets for each ticket.
- **Sends to M2:** renewal opportunities and upsell signals.
- **Feeds M12:** recurring revenue, churn, renewal rate.

**Gaps:** automatic invoices from subscriptions; proration and price increases; amendments for all contract types; SLA built for every client, not just Al Ajlan.

## 10. M7 Projects and Service Delivery

**Purpose:** run the work Algonova sells: from a client's request, through jobs, projects and tasks, to delivery, with the time and cost behind it and the amount to bill. This is the Tracker's core, generalised for every workstream.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Client request intake | Client or staff raises a request with service lines; agreed prices shown; admin accepts or declines each line | Built | Tracker requests and request lines (CA and engine workstreams), portal requests |
| Job management | Accepted line becomes a job: owner, due date, status, next action, outcome, dependencies, missing-details check | Built | Tracker jobs (CA and ws\_jobs), job dependencies, Phase 19 daily work |
| Bulk job import | Excel sheet per request fills its jobs (one row per model) | Built | Tracker job-sheet import (Phase 19A) |
| Projects, milestones, health | Projects with or without a client, milestones, health On track / At risk / Off track with history | Built | Tracker project management (Phase 12B); EI prj\_project, milestones, progress updates |
| Tasks and boards | Tasks with blockers, board columns, personal tasks, My Day | Built | Tracker ws\_tasks, task blockers, personal tasks, My Day |
| Time tracking | Timer on jobs, time entries, timesheets per person and project | Built | Tracker job time runs and entries; EI hr\_timesheet |
| Project budget and cost | Budget lines, commitments, actual cost, cost forecast, contract changes, risk register | Partial | EI prj\_budget\_line, commitments, cost, forecast, risk (demo data) |
| Billing from work | Billable job amount, milestone or time and materials goes to M3 for invoicing; payments tracked per job | Partial | Tracker job billing and payments (tracking); no invoice issued |
| Resource planning | Who is free, skills, allocation across projects | Partial | EI prj\_assignment. Capacity view missing |

**Owns:** requests, request lines, jobs, projects, milestones, tasks, time entries, project budgets, project risks.

**Connections**

- **Receives from M2 and M6:** won deals and agreement-based requests.
- **Sends to M3:** billable amounts, project costs, revenue recognition by milestone.
- **Sends to M4:** purchase requests for project materials and subcontractors.
- **Uses M10:** employees, cost rates, timesheets.
- **Shows in M13:** request status, jobs and documents in the client portal.
- **Feeds M12:** utilisation, margin per project, overdue work.

**Gaps:** invoices from work; resource capacity view; project budgets used on live projects rather than demo data.

## 11. M8 Field Service and After-sales

**Purpose:** fix what the client owns, on site or remotely, within the SLA, with proof. It serves Algonova's managed IT and maintenance work (Motabaqah, Waja) and any client that runs after-sales, as the Al Ajlan build showed.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Ticket intake | Ticket from phone, portal, email or monitoring alert; category, priority, asset, SLA clock starts | Partial | EI svc\_ticket with status history, service desk screen |
| Warranty and entitlement check | Serial or invoice lookup decides warranty, contract cover or paid visit | Partial | EI warranty requests, contract assets |
| Dispatch and scheduling | Assign technician by skill, region and load; route; customer notified | Partial | EI dispatch board, ticket assignments, location pins |
| Technician mobile app | Job list, navigation, parts used, photos, customer signature, OTP to close | Partial | EI visits, visit OTP, ticket evidence, photo review. Mobile app to finish |
| Parts and van stock | Spare parts taken from the van, replacement orders | Partial | EI van stock, replacement orders |
| Vehicle tracking | Live vehicle position on a map | Partial | EI vehicle positions (simulated) |
| Closure and feedback | Customer feedback after closing, complaints, quality review | Partial | EI svc\_feedback, CX complaints and feedback calls |
| Preventive maintenance | Planned visits from contracts and asset schedules | Missing | None |
| Remote IT support (MSP) | Device inventory and alerts from NinjaOne become tickets and assets | Missing | None |

**Owns:** tickets, visits, assignments, evidence, installed assets, vehicles, preventive schedules, service feedback.

**Connections**

- **Receives from M6:** SLA policy and covered assets; **from M9:** tickets raised by agents.
- **Uses M5:** van stock, serials, parts consumed.
- **Sends to M3:** chargeable visits and parts for invoicing; warranty cost.
- **Uses M10:** technicians, skills, attendance.
- **Shows in M13:** ticket status for the client; **feeds M12:** SLA compliance, first-time fix, cost per visit.

**Gaps:** generalise the Al Ajlan flows for any client; finish the technician app; preventive maintenance; NinjaOne integration for Algonova's managed IT clients.

## 12. M9 Contact Centre

**Purpose:** give tele-sales and support agents one screen for every customer conversation: who is calling, what they bought, what is in stock, and the next best action. Built first for Al Ajlan, it becomes a module any Algonova client or Algonova itself can switch on.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Contact lists and distribution | Upload lists, random or rule-based distribution across agents | Built | EI contact lists, distribution, campaigns and members |
| Agent console | Single call screen: customer history, products, knowledge base, cart, quotation signal, follow-up | Built | EI cc console, carts, quotation signals, knowledge base in the call screen |
| Queues | New sales, quotation follow-up, maintenance and support queues per agent | Built | EI follow-ups, support, service desk queues |
| Targets and incentives | Supervisor-set daily targets (talk minutes, calls, sales), incentive schemes | Built | EI agent targets, incentive schemes, plan factors |
| Floor monitoring and quality | Live agent status, monitoring log, quality scoring | Built | EI floor, agent status, monitor log, quality scores |
| Approvals and messages | Discount or replacement approvals, pinned messages to agents | Built | EI approval requests, messages |
| Telephony | Click-to-call, call recording, call events from a cloud call centre | Partial | EI call events and summaries (simulated). Exacall integration planned |
| WhatsApp and SMS | Two-way messages and summaries sent to customers | Partial | EI summary sends. WhatsApp Business API missing |

**Owns:** campaigns, contact lists, call records, agent targets, quality scores, incentive schemes, agent status.

**Connections**

- **Reads M2:** customers and history; **sends to M2:** leads, opportunities, quotation signals.
- **Reads M5:** live stock and product knowledge; **reserves** stock for confirmed carts.
- **Sends to M8:** service tickets and complaints.
- **Sends to M3:** payments taken during calls.
- **Uses M10:** agents, attendance, incentive payouts to payroll.
- **Feeds M12:** talk time, conversion, queue health.

**Gaps:** real telephony (Exacall); WhatsApp Business; turning Al Ajlan-specific settings into tenant configuration.

## 13. M10 HR and Payroll

**Purpose:** manage people from hiring to leaving, pay them correctly and on time, and stay compliant with Saudi labour rules (GOSI, Mudad/WPS, Qiwa, Nitaqat). It also feeds every other module the person behind each task, ticket and call.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Organisation structure | Departments, positions, reporting lines, per company | Partial | EI hr\_department, business units |
| Employee records | Personal data, contract, nationality, iqama and passport expiry, documents, bank (IBAN) | Partial | EI hr\_employee. Document and expiry tracking missing |
| Recruitment and onboarding | Vacancy, candidates, offer, onboarding checklist, user and equipment issued | Missing | None |
| Attendance and time | Clock-in from devices or mobile, monthly attendance, timesheets | Partial | EI attendance month and timesheets; gym staff attendance from door devices |
| Leave | Leave types, balances, requests, approvals | Partial | EI hr\_leave (records only, no balances or approval) |
| Compensation | Salary, allowances (housing, transport), cost rate for project costing | Partial | EI hr\_compensation (HR Director only), cost rates |
| Payroll run | Monthly run, deductions, loans, overtime, payslips, journal to M3 | Missing | None |
| Saudi statutory | GOSI contributions, Mudad / WPS salary file, Qiwa contracts, Muqeem expiries, Nitaqat ratio | Missing | None. Nitaqat is already an Algonova product idea |
| End of service | Final settlement and end-of-service benefit per Saudi Labour Law, accrual each month | Missing | None |
| Performance | Targets, reviews, ratings | Partial | EI performance targets, reviews |
| Commission and incentives to pay | Sales commission and contact-centre incentives flow into payroll or payables | Partial | Tracker commission statements; EI incentive schemes |
| Employee self-service | Payslips, leave requests, letters, expense claims | Missing | None |

**Owns:** employees, positions, departments, contracts, attendance, leave, compensation, payroll runs, payslips, end-of-service accruals.

**Connections**

- **Sends to M1:** joiners create users, leavers switch them off.
- **Sends to M3:** payroll journal, GOSI, end-of-service accrual, employee advances.
- **Gives M7, M8, M9:** people, skills, cost rates, availability.
- **Receives from M2 and M9:** commission and incentives to pay.
- **Sends to M11:** Nitaqat ratio and expiring permits as compliance items.
- **Shows in M13:** the employee portal.

**Gaps:** payroll engine; GOSI, Mudad/WPS and Qiwa; end of service; recruitment; leave balances and approvals; employee self-service. This is the second-largest missing area after procurement.

## 14. M11 Governance, Risk and Compliance

**Purpose:** keep the Algonova companies legally in good standing and prove it: licences and registrations renewed on time, regulations tracked, risks and controls owned, evidence ready for any auditor. NextComply stays a standalone product (as decided); this module reuses its patterns for Algonova's own compliance and can link to it through the API.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Company legal documents | CR, VAT, Chamber, municipality, Jordan and Oman registrations: number, issuer, expiry, renewal cost; reminders 60, 30 and 7 days before | Built | Tracker legal documents, renewals and reminder queue |
| Regulation tracking | Regulation changes recorded and matched to affected clients (by HS code or regulation), clients informed | Built | Tracker regulation notices and updates (Conformity Advisory) |
| Terms and consent records | Versioned terms, client acceptance, NDA | Built | Tracker legal terms and acceptances |
| Risk register | Risks with owner, likelihood, impact, treatment | Partial | EI prj\_risk (projects only) |
| Control library and testing | Controls mapped to frameworks (PDPL, NCA ECC, ISO 27001), test schedule, results | Partial | NextComply control calendar and readiness assessment (PDPL) |
| Incidents and corrective actions | Incidents, breaches, root cause, corrective action, closure | Partial | NextComply breaches and corrective actions; RSM incident workflow |
| Evidence and audit pack | Evidence attached to controls, period lock, inspection pack export | Partial | NextComply evidence, period lock, inspection pack |
| Policies and awareness | Policy library, acknowledgement by employees, awareness campaigns | Partial | NextComply awareness centre and privacy policy |
| Data quality | Rules that flag missing or wrong data across modules | Built | EI data-quality rules and issues |

**Owns:** legal documents, regulations, risks, controls, incidents, corrective actions, evidence, policies, terms versions.

**Connections**

- **Sends to M3:** renewal costs as expected expenses (as the Tracker does).
- **Receives from M10:** expiring iqamas, work permits, Nitaqat ratio.
- **Receives from M4:** vendor documents and risk ratings.
- **Receives from M1:** audit log as evidence; **feeds M12:** compliance score.
- **Industry editions** (Conformity Advisory, RSM) add their own regulation and evidence types here.

**Gaps:** one risk register for the company (not only projects); controls for NCA ECC and ISO 27001 beside PDPL; employee policy acknowledgements.

## 15. M12 Executive Intelligence

**Purpose:** turn the data every module writes into decisions: role workspaces, KPIs with drill-down, alerts, and a direct line from a manager's question to the person who owns the answer. It reads from all modules and owns no business transactions. This is the most complete module today.

**Processes**

| Process | What happens | Coverage | Source |
| --- | --- | --- | --- |
| Role workspaces | CEO, CFO, HR, PM, PMO, sales, service, tele-sales views | Built | EI workspaces package (8 roles) |
| KPI catalogue and engine | KPI definitions, snapshots, tenant thresholds, drill-down to records | Built | EI KPI definitions, snapshots, tenant settings |
| Alerts and watch lists | Alert rules, alert events, watched records | Built | EI alert rules and events, watch |
| Manager inquiries and actions | Managers ask for detail or action on any number; owner answers; actions tracked to closure | Built | EI inquiries, inquiry messages, action items and updates, data requests |
| Briefings | Daily executive briefing, printable statements | Built | EI exec briefing, print statements |
| Scenarios and benchmarks | What-if scenarios, benchmarks, lead-to-cash, customer 360, health scores | Built | EI scenarios, benchmarks, health score snapshots (Phase 11) |
| Owner's day | One page of today's work, money due, renewals, expiring documents, stalled projects | Built | Tracker My Day and Command Center |
| Group consolidation view | All three companies in one view, converted at a chosen rate | Missing | Needs M3 consolidation |
| AI assistant | Ask questions in Arabic or English over the ERP's data; draft actions | Missing | Roadmap item in EI |

**Owns:** KPI definitions, dashboards, alert rules, briefings, scenarios, inquiries and action items.

**Connections:** reads every module through governed views that respect each user's permissions; sends inquiries and actions back to the owning module's people through M1 notifications.

**Gaps:** switch from demo data to live module data; group consolidation; the AI assistant.

## 16. M13 Portals

**Purpose:** let people outside the back office serve themselves, each seeing only their own data, through the same rules as the core. Portals own no data; they are secure windows onto the other modules.

| Portal | Who | What they do | Coverage | Source |
| --- | --- | --- | --- | --- |
| Client portal | Client companies | Onboarding (terms, CR, VAT, address, bank, NDA), services with their prices, requests and progress, jobs, certificates, documents, payments, renewals; one consolidated dashboard when they use several workstreams | Built (switched off until paid hosting) | Tracker /portal and /client |
| Sales partner portal | Freelance salespeople | Their referred clients, deals, payments received and commission statements only | Built | Tracker /sales |
| Member app | Gym members (B2C) | Buy and renew memberships, book classes, check in at the door, track progress | Partial | gym-platform mobile app |
| Technician app | Field technicians | Assigned visits, parts, photos, OTP close | Partial | EI technician flow (see M8) |
| Employee portal | Staff | Payslips, leave, letters, expense claims, policy acknowledgements | Missing | NextComply employee portal is a pattern |
| Vendor portal | Suppliers | Quote on RFQs, see POs, upload bills, check payment status | Missing | None |
| Client invoice and payment | Client companies | View and download ZATCA invoices, pay online (mada, card, bank transfer) | Missing | Needs M3 e-invoicing and a payment gateway |

**Connections:** each portal calls the owning module's API with the user's identity from M1, so a client portal page and a back-office page can never show different numbers.

**Gaps:** employee and vendor portals; invoice view and online payment; a white-label option so client portals carry the client's logo, as the Al Ajlan demo did.

## 17. Industry editions

An edition adds a sector's own records and steps on top of the 13 modules; it never rebuilds clients, billing, stock or people. Each Algonova workstream maps to an edition, so the ERP runs Algonova's own lines of business first.

| Edition | Sector processes it adds | Core modules it relies on | Coverage | Source |
| --- | --- | --- | --- | --- |
| Conformity Advisory (SABER) | Product registration requests, job sheets per model, HS code assessment, ZATCA tariff search, SABER library and trademarks, conformity bodies, technical regulations, certificate register with expiry and renewals, regulation notices to clients | M2, M6, M7, M11, M13 | Built | Tracker CA area (the most mature edition) |
| Technology and Managed IT | Managed device inventory, licence subscriptions (NinjaOne, Bitdefender, Microsoft 365), SLA support, installations, network projects, reseller margins | M4, M5, M6, M7, M8 | Partial | Tracker Technology workstream (requests, jobs, agreements). Device inventory, licences and reseller margins missing |
| Consultation and GRC | Assessments, audit-readiness projects, PDPL and NCA engagements, deliverable sign-off | M7, M11 | Partial | Tracker GRC workstream (switched on, no leads yet); NextComply patterns |
| Distribution and after-sales | Wholesale catalogue, tele-sales, warranty by serial, technician network | M2, M5, M8, M9 | Partial | EI Al Ajlan build |
| Membership and fitness | Branches, plans and add-ons, freezes, classes and rooms, coaches and nutrition, door-access devices, member app | M3, M6, M10, M13 | Partial | gym-platform |
| Radiation safety (RSM) | Sources and isotopes, dose records, equipment calibration, permits, storage surveys, transport shipments, incidents, NRRC reporting | M10, M11, M5 | Partial | AN.RSM (.NET demo). Joins through the API; stays a separately sold product |
| Logistics and Construction | Shipments and end clients (logistics); BOQ, subcontractors, progress billing and retention (construction) | M4, M7, M3 | Missing | Tracker workstreams reserved, minimal |

**Rule for editions:** an edition may add tables, screens and steps, and subscribe to core events, but it may not change a core module's records directly. This keeps the core stable while editions grow, and lets RSM, NextComply or the gym platform stay sellable on their own.

## 18. End-to-end flows across modules

Seven flows carry most of the business; each one crosses at least three modules. A flow is only as complete as its weakest step, so most of them break today at the same place: issuing a ZATCA invoice and posting it (M3).

| Flow | Steps, in order (module) | Breaks today at |
| --- | --- | --- |
| Lead to cash (services) | Lead (M2) → deal won (M2) → agreement with client prices (M6) → request and jobs (M7) → job completed (M7) → ZATCA invoice (M3) → receipt (M3) → commission released (M2/M4) | Invoice and posting (M3) |
| Order to cash (products) | Quote (M2) → sales order (M2) → stock reserved and delivered with serials (M5) → invoice (M3) → receipt (M3) → warranty starts (M8) | Order hand-off, stock costing, invoice |
| Contract to renewal | Agreement (M6) → scheduled invoices (M3) → 45-day reminder (M6) → renewal deal (M2) → renewed or not renewing (M6) | Scheduled invoices (M3) |
| Procure to pay | Purchase request (M4) → approval (M1) → PO (M4) → goods received (M5) → vendor bill matched (M4) → posted and paid (M3) | Almost every step (M4 missing) |
| Ticket to resolution | Call or alert (M9) → ticket with SLA (M8) → warranty check (M5/M6) → dispatch and visit (M8) → parts used (M5) → close with OTP and feedback (M8) → chargeable visit invoiced (M3) | Generalising beyond Al Ajlan; invoice |
| Hire to pay | Hire (M10) → user created (M1) → attendance and leave (M10) → payroll run (M10) → Mudad/WPS file and GOSI (M10) → payroll journal (M3) | Payroll and statutory (M10) |
| Record to report | All postings (M3) → bank reconciliation (M3) → period close (M3) → statements per company and consolidated (M3) → executive KPIs (M12) | Reconciliation, consolidation (M3) |

## 19. Integration map

ZATCA e-invoicing is the one integration the ERP cannot go live without; the rest can follow the modules that need them.

| System | Purpose | Module | Direction | Priority | Status |
| --- | --- | --- | --- | --- | --- |
| ZATCA Fatoora (Phase 2) | Clear and report e-invoices, QR, device onboarding | M3 | Both | Must have | Missing |
| Banks (SNB, Al Rajhi, Riyad) | Statement import, payment files, IBAN checks | M3, M4, M10 | Both | Must have | Missing |
| Payment gateway (mada, cards, Apple Pay) | Online invoice and membership payments | M3, M13 | Both | High | Partial (gym mock payments) |
| GOSI | Contributions and employee registration | M10 | Both | High | Missing |
| Mudad / WPS | Monthly salary file | M10 | Out | High | Missing |
| Qiwa and Muqeem | Contracts, iqama and permit expiries, Nitaqat | M10, M11 | In | Medium | Missing |
| SABER and ZATCA tariff | Product registrations, HS tariff data | Conformity Advisory | In | Built | Built (Tracker imports and links) |
| Zoho CRM and Zoho Books | Migrate contacts, open invoices and balances; sync until retired | M2, M3 | In | High (one-time) | Partial (zoho\_crm\_id stored, finance CSV export) |
| Odoo | Client systems (finance, CRM, warehouse) for clients such as Al Ajlan | M2, M5, M8 | Both | Medium | Partial (EI import catalogue) |
| Exacall (cloud call centre) | Click-to-call, call events, recordings | M9 | Both | Medium | Missing |
| WhatsApp Business, SMS, email (SMTP) | Customer messages, OTP, reminders | M1, M8, M9 | Out | High | Partial (SMTP built; WhatsApp missing) |
| Microsoft 365 / Entra ID | Single sign-on, Outlook and Teams alerts | M1, M11 | Both | Medium | Missing |
| NinjaOne | Managed devices and alerts become assets and tickets | M8 | In | Medium | Missing |
| Door access devices | Check-in and staff attendance | Membership edition, M10 | In | Built | Partial (gym device commands and logs) |
| SDAIA and NRRC | Compliance submissions (prepared, not sent) | M11, RSM | Out | Low | Partial (NextComply submission pack) |
| Claude agents (MCP) | AI agents read and act through the ERP API | M1, M12 | Both | High | Missing |

## 20. Coverage summary and gaps

About a third of the ERP is already built (41 of 121 processes) and most of the rest exists in part. The missing work is concentrated: Procurement, HR and Payroll, and Finance hold 15 of the 27 missing processes, and they are exactly the modules that make it an ERP rather than a tracker.

_(Diagram in the live document: Process counts from the module tables in sections 4 to 16 · repositories as of 3 Dec 2026)_

**Where the existing code is strong:** service delivery, contracts and renewals (Tracker, in production), the contact centre and executive intelligence (EI), and the Conformity Advisory edition. These move across with their rules intact.

**The five gaps that matter most, in order:**

1. ZATCA Phase 2 e-invoicing and VAT (M3). Without it, no invoice can leave the ERP.
2. Procurement end to end (M4) with stock costing (M5), for the Technology resale business.
3. Payroll with GOSI, Mudad/WPS and end of service (M10).
4. Multi-company books, bank reconciliation and consolidation across KSA, Jordan and Oman (M3).
5. A generic approval engine, document store and public API (M1), which every other module depends on.

## 21. Build roadmap and open decisions

The ERP should first run Algonova itself (Tracker features moved onto the new core), then take over the books from Zoho, then fill the large missing areas. Each phase ends at a gate that proves it works on real Algonova data before the next starts.

1. **Phase 0, Platform Core (M1).** New repository `algonova-erp`, built on Executive Intelligence's architecture: tenancy, the three companies, users and roles, audit, Arabic/English, module registry, approval engine, document store, API.
   - Gate: Algonova staff sign in; KSA, Jordan and Oman companies set up with their currencies.
2. **Phase 1, Run Algonova (M2, M6, M7, M11, M13, Conformity Advisory edition).** Move the Tracker's CRM, agreements and renewals, requests, jobs, projects, commission, legal documents, portals and the full CA operation onto the core.
   - Gate: the Tracker is retired with all data migrated and its 57 database rule tests passing on the new core.
3. **Phase 2, The books (M3).** Ledger with automatic posting, customer invoices with ZATCA Phase 2, receipts, credit notes, VAT, bank reconciliation, multi-company and FX.
   - Gate: one month of invoices issued from the ERP and cleared by ZATCA, matching Zoho Books in a parallel run; then Zoho Books is retired.
4. **Phase 3, Buy and stock (M4, M5, Technology edition).** Vendors, purchase requests and orders, receipts, three-way match, stock and costing, reseller margins.
   - Gate: one Technology resale deal runs from quote to PO, receipt, invoice and margin report without a spreadsheet.
5. **Phase 4, People (M10).** Employee records and expiries, leave, payroll, GOSI, Mudad/WPS, end of service, employee portal.
   - Gate: Algonova's monthly payroll runs from the ERP and posts to the ledger.
6. **Phase 5, Service and contact (M8, M9).** Turn the Al Ajlan field-service and contact-centre flows into tenant settings; technician app; NinjaOne for managed IT clients.
   - Gate: Algonova's own managed-IT tickets run through M8 with SLA tracking.
7. **Phase 6, Intelligence and AI (M12).** Executive workspaces on live data, group consolidation, AI assistant and MCP access for Claude agents.
   - Gate: the owner's weekly review uses only the ERP.

The membership (gym) and RSM editions continue on their own tracks and connect through the API when the core is ready.

**Open decisions**

- [ ] **Name.** Working name Algonova ERP. Options: Mizan (ميزان, balance), Algonova One, Nova Core.
- [ ] **Hosting.** Paid Supabase (managed) or self-hosted PostgreSQL on Hetzner; Saudi data residency if client data is ever held.
- [ ] **Stack.** Next.js and Supabase as in the Tracker and EI, or a separate API server so mobile apps and editions share one backend.
- [ ] **Zoho CRM.** Retire after Phase 1, or keep it for the wide lead base and campaigns with a sync.
- [ ] **Client products.** The contact centre and field service started as a client build (Al Ajlan, not yet signed). Decide which parts become ERP modules for Algonova and which stay a separate product.
- [ ] **Single company group or multi-tenant.** Algonova only for now; keep multi-tenancy in the design so the option stays open.
