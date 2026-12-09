# Phase 04 — Master data and Algonova operations

## Plan

1. Prompt `prompts/phase-04-master-data.md`.
2. Migration A: currencies and rates, tax (`tax`), with the Saudi Arabia seed and lookup functions.
3. Migration B: `org` (departments, cost centres, business lines, projects, calendars) and `masterdata` (parties, products, units, price lists).
4. Migration C: `crm`, `agreements`, `work`, `commission`, `conformity`.
5. Permissions, role templates, numbering series for the new documents.
6. Commands (`@algonova/masterdata`, `@algonova/operations`): party create with duplicate check, bank confirmation, rate lookup, deal move, agreement approval, request to job, receipt to commission.
7. Database tests: RLS per table, rules of each specification's acceptance list.
8. Entity definitions and the Parties / Deals screens; report; gates; PR.
