# Algonova ERP — Design Book

This is where everything we collected becomes **our** design. Each module and each core service gets one specification. Specifications are written in Algonova's own terms; the research behind each one is kept separately (see Research below). Build sessions build from these specifications only.

## Layout

| Path | Holds |
| --- | --- |
| `README.md` | This guide and the status of every specification |
| `_template-module.md` | The template every specification follows |
| `core/<service>.md` | Core services: workflow engine, screen engine, data model conventions, security and roles, numbering, audit and change history, document flow |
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
| `core/screen-engine.md` | 03 | Draft, for owner review (D1) |
| `core/data-model-conventions.md` | 02 | Draft, for owner review (D1) |
| `core/security-and-roles.md` | 02–03 | Draft, for owner review (D1) |
| `core/numbering.md` | 03 | Draft, for owner review (D1) |
| `core/audit-and-history.md` | 02–03 | Draft, for owner review (D1) |
| `core/document-flow.md` | 03 | Draft, for owner review (D1) |
| Collaboration, notify, reporting, integration (core) | 03 | To write |
| Parties, products, organisation (master data) | 04 | To write |
| CRM, agreements and renewals, jobs, commissions, Conformity Advisory | 04 | To write |
| Ledger and posting, invoicing, VAT, cash and banks, budgets, fixed assets | 05 | To write |
| Remaining modules | 06+ | In roadmap order |
