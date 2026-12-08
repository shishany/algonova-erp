# Algonova ERP

The shared core platform for every Algonova solution: one core, one data model and one Algonova design system. Each business area is built once as a module, and each client solution is assembled from modules.

**Status:** Phases 00 and 01 are done (references, Design System and monorepo); the SAP S/4HANA review is in `docs/`. Next is phase 02, kernel, identity and shell. See [`docs/ROADMAP.md`](docs/ROADMAP.md).

## Documents

| Document | What it is |
| --- | --- |
| [Architecture](docs/architecture.md) | The platform's layers, folders, core services, metadata and workflow engines, data model, module map, harvest map, conventions and build sequence |
| [Business process](docs/business-process.md) | Every business process per module and how the modules connect |
| [Module catalogue](docs/module-catalogue.csv) | 167 modules in 18 groups, each with its best existing source, its starting point and its phase |
| [Triosuite reference map](docs/triosuite-reference-map.md) | What the old Triosuite ERP gives us: its engine, master data and posting design |
| [SAP Fiori findings](docs/sap-fiori-findings.md) | What SAP S/4HANA's apps, roles and flexible workflow teach us, and the gaps added to the catalogue |
| [SAP full review](docs/sap-full-review.md) | Every assigned SAP app reviewed: coverage, new process areas, workflow engine model, custom developments, plan changes |
| [SAP process models](docs/sap-process-models.md) | Per process: objects, key fields, lifecycle, actions and approvals, with what Algonova takes |
| [Roadmap](docs/ROADMAP.md) | Phases, gates and progress |
| [CLAUDE.md](CLAUDE.md) | Rules for every build session |

## Layout

```
apps/          web (back office), portal, mobile, api, worker
core/          kernel, identity, metadata, workflow, numbering, collaboration, notify, i18n, reporting, analytics, integration
modules/       business modules, each owning its own database schema
localization/  sa (ZATCA, VAT, GOSI, Mudad, Qiwa, national address), later jo and om
solutions/     editions for clients and industries (conformity advisory, managed IT, gym, RSM…)
packages/      ui (Algonova design system), sdk, testing
db/            migration runner
docs/          architecture, specs, decisions, progress reports
prompts/       one build prompt per phase
reference/     read-only sources (Triosuite, SAP) — never shipped
```

Proprietary — © Algonova Technologies. All rights reserved.
