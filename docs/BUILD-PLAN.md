# Build plan — every module, in order

One place that says, for all 169 rows of `docs/module-catalogue.csv`, what is built, what is
specified but not built, and what is neither — so a new session (yours or an agent's) opens this
file, finds the next unchecked line, and reads only the one spec and one phase prompt it names.
Nobody should have to re-read this whole plan or the catalogue to know what to do next.

## The rhythm (keep using it)

Two kinds of session, never mixed, exactly as D1–D9 and phases 01–05 already did it:

1. **Documentation session** — for one phase's modules: read the harvest matrix in
   `algonova-erp-research` for those modules, draft a specification per module in
   `docs/design/modules/` (or `docs/design/core/`) with a provenance note, and write the owner's
   decisions into it with a recommendation already filled in. Ends with "owner decisions needed —
   recommendations below", not with code.
2. **Build session** — only after the owner has accepted the decisions (their usual answer is
   "accept all recommendations", recorded as an ADR in `docs/decisions/`). One `prompts/phase-NN-*.md`
   per phase, read in full; it names which specification sections to read and in what order, the
   same way `prompts/phase-05-finance.md` does. A phase that is large (Finance was) is built in
   several "parts" on the same branch and phase number, each its own small PR-sized commit, exactly
   as Finance's parts 1–5 did.

Never start a build session for a phase whose specifications are not yet "Decisions taken". Never
let a documentation session touch code.

## Status legend

- ✅ built and merged
- 🔨 build in progress (parts listed)
- 📄 specified ("Decisions taken"), not yet built
- ✍️ spec drafted, owner decision pending
- ⬜ neither specified nor built

## Phase 1 — Foundation ✅

Catalogue #1–5. Built in phase-01/02. No further action.

## Phase 2 — Engine 🔨 (mostly ✅, three gaps)

Catalogue #6–16, #121 (approvals inbox, built), plus #18 and #19 pulled forward here in the
catalogue's own phase column but actually scheduled later (see Phase 7 and Phase 8 below — the
catalogue's phase column is the target *group*, not always the build order; this plan is the order).

- ✅ Studio, workflow engine, numbering, notifications, attachments/notes/comments, scheduler,
  global search, approvals inbox — phase-03 (`docs/progress/phase-03.md`).
 track-d-engine
- 🔨 #12 Data import and migration — **first slice built** (track D: staging with 90-day retention and purge, skip-unchanged by hash, parties and products, opening balances as one entry per company, currency and date; `docs/progress/track-d-engine.md`); migration projects, subledger open documents, undo, source profiles and the Upload screen still ⬜ (the generic version; the Tracker-specific importer in phase-04
  does not count as this). ⬜ #13 Report and print designer. ⬜ #14 API, webhooks and SDK (`@algonova/kernel`

- ⬜ #12 Data import and migration (the generic version; the Tracker-specific importer in phase-04
 track-d-engine
 track-d-gateway
  does not count as this). ⬜ #13 Report and print designer. 🔨 #14 API, webhooks and SDK — **gate first slice built** (track D: keys, exposure and the human-only list, scope, rate by cost, idempotency, access log, training-company flag, generated description, client core; `docs/progress/track-d-api-gateway.md`); webhooks, operations, batch calls, the typed generated SDK and OAuth still ⬜ (`@algonova/kernel`

  does not count as this). 🟡 #13 Report and print designer (print service and designer slice b built, PRs on `track-c-reporting`; letters, batches, report layer, payment voucher, repeating header and QR remain). ⬜ #14 API, webhooks and SDK (`@algonova/kernel`
 main
 main

  does not count as this). 🟡 #13 Report and print designer (print service and designer slice b built, PRs on `track-c-reporting`; letters, batches, report layer, payment voucher, repeating header and QR remain). 🔨 #14 API, webhooks and SDK — **gate first slice built** (track D: keys, exposure and the human-only list, scope, rate by cost, idempotency, access log, training-company flag, generated description, client core; `docs/progress/track-d-api-gateway.md`); webhooks, operations, batch calls, the typed generated SDK and OAuth still ⬜ (`@algonova/kernel`
 main
  already gives every command a programmatic entry point; this is the external-facing layer: keys,
  webhooks, a published SDK). 🔨 #15 Integration hub — **first slice built** (track D: connector contract, catalogue, connections that start in simulator mode, provider approval as data, credential references with expiry stages, run log, health; `docs/progress/track-d-integration-hub.md`); the bank statement file connector, outbound queue, sync and channels still ⬜.

## Phase 3 — Algonova operations 🔨

Catalogue #17, #21–24, #48–54, #102, #125, #132, #145, #165.

- ✅ specified and built: parties, products and services, organisation structure (master data,
  phase-04); CRM leads/pipeline, quotations (#48–49, hand-written pages, not yet `defineEntity`);
  requests and jobs, Conformity Advisory (#102, #145 — imported from Tracker, object pages built);
  company legal documents (#132, imported).
- 📄 specified, not built: none currently — #50–54 (sales orders/deliveries, price lists/promotions,
  commissions/targets, sales contracts/consignment, subscriptions/renewals) have **no specification
  yet**; mark ⬜, not 📄.
- ⬜ #17 Portal framework (a generic version; Tracker's own client/vendor portal pattern is the
  harvest source). ⬜ #50–54 above. ⬜ #125 My Day and tasks (Tracker's `my_day` pattern — should be
  quick once the generic object-page renderer exists, which it does). ⬜ #165 Master data governance.
- **Known gaps inside what was "built"** (from phase-04's own honest list, still open): deal lines
  and contacts, lead disqualification, quotation approval workflow, agreement amendments and
  termination, workflow scenarios (activation/change/credit/merge/bank), create/edit forms on object
  pages (today they only read and run buttons), party sharing with group companies, mass price
  change, fiscal calendar and years, sites, holidays/working-day counting.
- **Next documentation session:** #50–54 (sales orders and deliveries through subscriptions), #17
  portal framework, #125 My Day, #165 master data governance — five short specs, one session.
- **Next build session:** close the phase-04 gaps above first (they block real use of what is
  already "done" — no create/edit forms is the sharpest one), *then* build #50–54 once specified.

## Phase 4 — Finance 🔨 (this is `prompts/phase-05-finance.md`; the prompt file numbering runs one
ahead of the catalogue's phase numbering because phase-01/02 split Foundation and Engine)

Catalogue #25–40, #142 (Saudi pack), #162–163.

- ✅ parts 1–7 built: general ledger, dimensions, AR, invoicing (not yet ZATCA Phase 2 clearance —
  deferred per ADR-0002), tax management, cash and banks, cheques/guarantees (issued cheques, the guarantee register), custody and petty cash and expense claims
  (part 7), Group context, finance overview, consolidation first slice (translation, sign-off) and **real intercompany mirroring, matching and
  elimination (part 8)** with its **screens (part 9)**, and a **payables first slice**
  (#28: vendor bills, credit/debit notes, payments, allocation — posted through the same ledger
  service as invoicing; payment runs, withholding and corporate cards are not yet built, see
  `docs/progress/phase-05.md` part 6).
- ⬜ #28 remainder: payment runs and bank files, withholding tax on payments. 🔨 #32 Cheques and
  guarantees: issued cheques, cheque books and the guarantee register and lifecycle are built (part 7);
  ⬜ deposit slips, cash counts, post-dated cheques in the forecast, guarantee ledger entries and expiry
  reminders. 🔨 #33 Custody and petty cash and #34 Expenses and claims are built as a first slice (part 7);
  ⬜ counts at close, the dated receipt limit, own-claims scoping, workflow-engine approval, corporate cards,
  and the +10% recharge rule (reuse the one already used by Requests and Jobs — do not duplicate; the
  bill-line `for_client` link for payables' own recharge is also not yet built). 🔨 #35 Budgets and budget control and #36 Fixed assets are built at the database and command layer (part 10: versions, control inside the bill, exceptions, variance and drill; register, schedules, runs, revaluation, transfers, disposals, counts); ✅ their list and action screens (part 12: bills, payments, cheques, guarantees, custody, claims, budgets, assets; forms to create things, the budget grid and the asset pages are still ⬜), ⬜ workflow-engine approvals, upload, and registering an asset transfer as an intercompany pair.
  🔨 #37 Multi-currency revaluation is built (part 18: `ledger.revaluation.run` and `.reverse`, balance-based per account, currency and party for the receivable and payable control accounts and the bank-linked accounts, at the period-end rate, unrealised account 4920, reversed the next day, plus the Finance → Revaluation screen); ⬜ per-document revaluation, other monetary accounts, a scheduled run, the print. 🔨 #38 intercompany mirroring, matching and balance/income elimination are built (part 8), and so are the screens (worklist, runs and run page, eliminations, partner setup) and the Group overview net of matched pairs (part 9);
  ⬜ the perimeter and settings page, mapping monitor, auto-accept, partner accounts in posting, investment/equity and margin eliminations (no acceptance check needs them).
  🔨 #39 Financial statements and close are built at the database and command layer (part 11: definitions as data, company and Group statements, trial balance, ledger report, indirect cash flow, close checklist with live checks, sign-off, soft close and close, the printable pack in both languages). ✅ the statements page, trial balance and close monitor (part 12), ⬜ the definition editor, ledger report, pack builder, notes and schedules in the pack, the close KPIs beyond progress, and the workflow-engine approvals. ⬜ #40 remainder: revenue
  recognition schedules beyond the deferral posting already built. 🔨 #162 Credit management and #163 Collections and disputes: data layer and commands built (part 16, PR #48); ✅ screens built (part 17: credit position and exposure monitor, limit/exception/block worklists, collector worklist, account page, promises, dispute cases); ⬜ scorecard, reviews, write-off proposals, letters, KPIs. ⬜ #142 Saudi pack remainder: GOSI, Mudad/WPS, Qiwa, Muqeem (these
  need Phase 6 People's payroll to exist first — note the cross-phase dependency, do not try to
  build them here).
- **Specifications already exist** for all of #25–40 (`docs/design/modules/general-ledger.md`,
  `payables.md`, `invoicing-and-receivables.md`, `tax-management.md`, `cash-and-banks.md`,
  `budgets.md`, `fixed-assets.md`, `consolidation.md`, `financial-statements.md`,
  `finance-workspace.md`). **#162 Credit management and #163 Collections and disputes have no
  specification yet** — `docs/design/modules/credit-management.md` and `collections-and-disputes.md`
  do not exist. That is the one documentation session still owed inside this phase; everything else
  in Finance is 📄, ready to build straight from its existing specification.
- **Build order, now that statements and close have landed (part 11):** the two consolidation fixes recorded there (✅ done in part 13: reversed entries counted, earlier months carried, the group "not final" note removed), then credit management and
  collections, then multi-currency revaluation, then payment runs and withholding tax to round out
  payables. This matches `docs/progress/phase-05.md`'s own Handover note; keep updating that note as
  each part lands.

## Phase 5 — Supply chain ⬜

Catalogue #58–70, #72, #164. (#71 Barcode/mobile warehouse and #73–78 Manufacturing are Phase 9 —
no client has asked for manufacturing yet; do not build ahead of demand.)

- ⬜ All of it. No specifications exist yet.
- **Next documentation session:** purchasing first (#58 requests, #59 RFQs/tenders, #60 purchase
  orders, #61 receipts/vendor bills — #61's vendor-bill side overlaps payables (#28), so write these
  two specs in the same session and cross-reference rather than duplicating the bill model), #62
  landed costs, #63 vendor management, #64 purchase contracts; then inventory (#65 warehouses, #66
  stock movements, #67 serials/batches/expiry, #68 costing and valuation, #69 stock counts, #70
  replenishment); #72 logistics/shipping and #164 rebates can wait for a later documentation session
  (Phase 9 timing), even though #164 shows "9 Advanced" and #72 also "9 Advanced" — leave them there.
- **Depends on:** payables (Phase 4) should exist first, since every vendor bill in purchasing posts
  through it.

## Phase 6 — People ⬜

Catalogue #81 (fleet — catalogue puts it in "6 People", keep it here rather than moving it),
#84–91, #94–95, #97, #168.

- 🔨 #84 Employees and contracts: specified (`docs/design/modules/employees-and-contracts.md`, D8, ADR-0013) and built in two parts: part 1 the `hr` schema, commands and 12 database tests; part 2 the screens (overview, employees, hire, card, contract changes, documents, positions and grades), `docs/progress/phase-06.md`. Still ⬜ in #84: dependents/contacts/qualifications, organisation chart, prints, reminder job, workflow approvals, team names-only view. Everything else in this phase has no specification yet.
- ✍️ #86 Onboarding and offboarding: specified (`docs/design/modules/onboarding-and-offboarding.md`, D9), owner decisions pending.
- **Next documentation session:** onboarding/offboarding (#86) is next; employees and contracts (#84) came first — nearly everything else in
  this phase links to it. Then onboarding/offboarding (#86), attendance/timesheets (#87, note the
  overlap with Projects' own timesheets #101 — one timesheet record, two consumers, write this down
  explicitly in the spec so Phase 7 does not duplicate it), leave (#88), payroll (#89 — the single
  largest spec in this phase; GOSI/Mudad/WPS/Qiwa/Muqeem from the Saudi pack (#142) belong inside
  this spec, not as an afterthought), end of service (#90), loans/advances (#91), self service (#94),
  letters/documents (#95), Saudization/workforce planning (#97), digital employee ID (#168). Fleet
  (#81) and recruitment (#85) can be their own short follow-on specs; performance/goals (#92) and
  training (#93) are Phase 6/8 split in the catalogue — specify #92 here since it is core HR, leave
  #93 (training) and #96 (referrals, Phase 9) and #169 (recognition, Phase 8) for their own phases.
- **Depends on:** nothing upstream; organisation structure (#24) already exists from Phase 3 and
  payroll posts into the general ledger (#25) from Phase 4, both of which are already built.

## Phase 7 — Service and insight ⬜

Catalogue #18, #79–80, #98–101, #103, #105–112, #124, #138–139, #146–147.

- ⬜ All of it. No specifications exist yet, except #138/#139 (executive dashboards, KPI engine) which
  reuse the `executive-intelligence` repository's own KPI engine as the harvest source — the
  specification session should read that repo's `03-kpi-catalogue.md` and `05-architecture.md`
  directly rather than starting from nothing.
- **Next documentation session, in two batches:**
  1. Projects and service delivery: #98 projects/tasks, #99 project costing, #100 project billing,
     #101 timesheets (cross-reference #87, see Phase 6 note), #103 resource planning, #105 change
     orders, #79 asset register, #80 maintenance.
  2. Customer-facing service: #106 helpdesk, #107 field service/dispatch, #108 contact centre, #109
     warranty, #110 SLA/service contracts, #111 knowledge base, #112 feedback/surveys, #124 phone
     integration, #146 managed IT services (an industry-solution edition on top of #106–110), #147
     distribution and after-sales (an edition on top of #107/#109). #18 mobile app framework belongs
     with whichever of these ships first with a technician- or driver-facing screen (#107 is the
     obvious first consumer).
- **Depends on:** nothing upstream blocks this phase; it can be specified in parallel with Phase 5
  or 6 if two documentation sessions run back to back.

## Phase 8 — Growth ⬜

Catalogue #19, #43–45, #55–56, #93, #104, #113–114, #118, #120, #122–123, #140, #169.

- ⬜ All of it.
- **Next documentation session:** group by what they share rather than by catalogue order —
  payments and documents (#43 payment gateway, #44 documents management, #45 e-signature); retail
  and booking (#55 POS, #56 rental, #104 appointments/booking); people-facing additions (#93
  training, #169 recognition); marketing starter set (#113 email marketing, #114 SMS/WhatsApp
  marketing — reuse NextComply's consent/opt-out pattern as the harvest source, #118 surveys/forms);
  office productivity (#120 chat, #122 calendar/meetings, #123 Diwan correspondence); #140
  self-service reports/pivots; #19 AI assistant and agents (specify last in this batch — it is most
  useful once there is a wide surface of commands and records for it to act on through MCP, per the
  catalogue's own note).
- **Depends on:** nothing hard; #19's usefulness scales with how much of Phases 3–7 already exists,
  so building it late in Phase 8 (not first) is deliberate.

## Phase 9 — Advanced ⬜

Catalogue #20, #41–42, #46–47, #57, #71, #73–78, #82–83, #96, #115–117, #119, #126–131, #133–137,
#141, #164, #167.

- ⬜ All of it. This is the long tail: manufacturing (#73–78), website/commerce/forum/eLearning
  (#126–131), governance/compliance beyond what NextComply already covers (#133–137, #167 — most of
  these should **link to NextComply rather than rebuild it**, per #136's own catalogue note),
  treasury/loans (#42), leases (#41), multi-tenant SaaS administration (#20, only relevant if
  Algonova ERP is ever sold to other companies, not just run for Algonova's own group), IoT (#83),
  facility management (#82), loyalty/gift cards (#57), barcode/mobile warehouse (#71), rebates
  (#164), referrals (#96), marketing automation/social/events/campaign ROI (#115–117, #119),
  spreadsheets (#46), ESG (#47), forecasting/scenarios (#141).
- **No documentation session needed yet.** Specify a Phase 9 module only when a real client need
  appears for it — this phase exists in the catalogue to show the ceiling of the platform, not as a
  near-term commitment. The one exception: if a current client (e.g. Alsoliman or a Conformity
  Advisory client) asks for one of these before Phase 5–8 are done, pull just that module forward
  and specify it on its own, out of order — that is cheaper than waiting for the whole phase.

## On demand — localisation packs and industry solutions ⬜

Catalogue #143–144 (Jordan, Oman packs), #149–161, #166 (industry solutions and trade compliance).

- ⬜ All of it, by design — the catalogue marks these "On demand" because each is only worth building
  once a specific client contract calls for it (the Jordan pack for شركة هندسة النظم, a hospitality
  module for Al Towgi/Jordan Farms, property management if a real-estate client of Alsoliman's needs
  it, and so on). Do not pre-build these; when one is needed, run a short documentation session for
  that single module (it usually has a clear harvest source already named in the catalogue) and then
  a build session, the same two-step rhythm as everything else.

## What this changes about session economy

A future session — yours or an agent's — should:

1. Open this file and `docs/ROADMAP.md`'s Handover note together (30 seconds of reading, not a full
   catalogue or harvest-matrix read).
2. Find the next ⬜/✍️ line here for the phase currently in progress (today: Finance, payables next).
3. Open only that module's own specification (or write it, if the line is ⬜ in a documentation
   session) and the current phase's `prompts/phase-NN-*.md`.
4. Never re-derive the whole-platform picture from the catalogue or this plan on every session —
   update this file's status markers at the end of the session instead, so the next one does not
   have to.
