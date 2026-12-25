# Algonova ERP — Design Book

This is where everything we collected becomes **our** design. Each module and each core service gets one specification. Specifications are written in Algonova's own terms; the research behind each one is kept separately (see Research below). Build sessions build from these specifications only.

## Layout

| Path | Holds |
| --- | --- |
| `README.md` | This guide and the status of every specification |
| `_template-module.md` | The template every specification follows |
| `core/<service>.md` | Core services: workflow engine, screen engine, data model conventions, security and roles, numbering, audit and change history, document flow, collaboration, notifications, reporting and KPIs, integration and data exchange |
| `modules/<module>.md` | Business modules, named as in `docs/module-catalogue.csv` |
| `../decisions/` | Decision records (ADRs) that cut across modules |
| `glossary.csv` (planned) | Bilingual terms, reviewed and in Algonova's own wording |

## Research

The material studied and the record of where each capability came from are kept in the private repository `algonova-erp-research` (ADR-0004): reference files, comparisons, the harvest matrix, and one provenance note per specification. Specifications here use Algonova's own terms only.

## How a specification is written

1. Copy `_template-module.md`.
2. In the research repository, write the provenance note first. For each capability, record what each studied source has and the decision: **Adopt**, **Adapt**, **Improve** (say how), **New** or **Leave** (say why). Add the rows to its `harvest-matrix.csv`.
3. Write the specification here from those decisions: process, data model, rules, approvals and screens, in Algonova's own terms and in both languages. Never name or copy a studied system.
4. Section 2 of the specification only points to its provenance note.
5. The owner reviews the specification before any phase builds it.

## Status

| Specification | Phase | Status |
| --- | --- | --- |
| `core/workflow-engine.md` | 03 | Reviewed; owner decisions taken (pilot) |
| `core/screen-engine.md` | 03 | Reviewed; owner decisions taken (D1, ADR-0005) |
| `core/data-model-conventions.md` | 02 | Reviewed; owner decisions taken (D1, ADR-0005) |
| `core/security-and-roles.md` | 02–03 | Reviewed; owner decisions taken (D1, ADR-0005); *Business lines* row scope (ADR-0008) |
| `core/numbering.md` | 03 | Reviewed; owner decisions taken (D1, ADR-0005) |
| `core/audit-and-history.md` | 02–03 | Reviewed; owner decisions taken (D1, ADR-0005) |
| `core/document-flow.md` | 03 | Reviewed; owner decisions taken (D1, ADR-0005) |
| `core/collaboration.md` | 03 (email in: 08) | Reviewed; owner decisions taken (D2, ADR-0006) |
| `core/notifications.md` | 03 | Reviewed; owner decisions taken (D2, ADR-0006) |
| `core/reporting-and-kpis.md` | 03; KPIs 08 | Reviewed; owner decisions taken (D2, ADR-0006) |
| `core/integration-and-data-exchange.md` | 02–03; connectors per module | Reviewed; owner decisions taken (D2, ADR-0006) |
| `modules/parties.md` | 04 | Reviewed; owner decisions taken (D3, ADR-0007) |
| `modules/products-and-services.md` | 04; stock settings 06 | Reviewed; owner decisions taken (D3, ADR-0007) |
| `modules/organisation.md` | 02 (company basics), 04 | Reviewed; owner decisions taken (D3, ADR-0007); departments drive cost centres (ADR-0008) |
| `modules/currencies-and-rates.md` | 04; revaluation 05 | Reviewed; owner decisions taken (D3, ADR-0007) |
| `modules/tax-codes.md` | 04; register and return 05 | Reviewed; owner decisions taken (D3, ADR-0007) |
| `modules/crm.md` | 04; targets 08; campaigns 09 | Reviewed; owner decisions taken (D4, ADR-0008) |
| `modules/agreements-and-renewals.md` | 04; scheduled invoices 05 | Reviewed; owner decisions taken (D4, ADR-0008) |
| `modules/requests-and-jobs.md` | 04; invoices 05; projects 08 | Reviewed; owner decisions taken (D4, ADR-0008) |
| `modules/commission.md` | 04; posting 05; targets 08 | Reviewed; owner decisions taken (D4, ADR-0008) |
| `modules/conformity-advisory.md` | 04 | Reviewed; owner decisions taken (D4, ADR-0008) |
| `modules/company-legal-documents.md` | 04; posting 05 | Reviewed; owner decisions taken (D5, ADR-0009) |
| `modules/company-expenses.md` | 04 (interim); payables 05 | Reviewed; owner decisions taken (D5, ADR-0009) |
| `modules/personal-tasks.md` | 04; project tasks 08 | Reviewed; owner decisions taken (D5, ADR-0009) |
| `modules/daily-overview.md` | 04; KPI alerts 08 | Reviewed; owner decisions taken (D5, ADR-0009) |
| `modules/general-ledger.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/consolidation.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010); the Group context is a required platform feature |
| `modules/invoicing-and-receivables.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/payables.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/tax-management.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/cash-and-banks.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/budgets.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/fixed-assets.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/financial-statements.md` | 05 | Reviewed; owner decisions taken (D6, ADR-0010) |
| `modules/credit-management.md` | 05 | Reviewed; owner decisions taken (D7, ADR-0012) |
| `modules/collections-and-disputes.md` | 05 | Reviewed; owner decisions taken (D7, ADR-0012) |
| `modules/finance-workspace.md` | 05; design language before the first finance screen | Reviewed; owner decisions taken (D6, ADR-0010); the design language applies to every module |
| `core/navigation-shell.md` | 05 (shell change), applies to every module | Decided (ADR-0011); specification written and built, awaiting the owner's review; provenance note not yet written |
| `core/data-import.md` | 02 (gap #12) | Reviewed; owner decisions taken (ADR-0014) |
| `core/report-designer.md` | 02 (gap #13) | Reviewed; owner decisions taken (ADR-0014) |
| `core/api-and-webhooks.md` | 02 (gap #14) | Reviewed; owner decisions taken (ADR-0014) |
| `core/integration-hub.md` | 02 (gap #15) | Reviewed; owner decisions taken (ADR-0014) |
| `modules/employees-and-contracts.md` | 07 (People; catalogue #84) | Reviewed; owner decisions taken (D8, ADR-0013) |
| `modules/onboarding-and-offboarding.md` | 07 (People; catalogue #86) | Decisions taken on the recommendations (D9, ADR-0015); owner confirmation pending |
| Remaining modules | 06+ | In roadmap order |
