# Phase 01 — Design System and monorepo

Read `CLAUDE.md`, then `docs/ROADMAP.md`. From `docs/architecture.md` read only §1 (principles), §3 (folders), §9 (harvest map: the first three rows) and §10 (conventions).

## Goal

Every later screen of Algonova ERP is built from this phase's output. Build the workspace and the Algonova Design System, and show both in a style-guide page that works in Arabic and English and in both directions.

## Build

1. **Workspace.** Use pnpm workspaces and Turborepo, with strict TypeScript, ESLint, Prettier and Vitest. Harvest the setup from `shishany/executive-intelligence`: root `package.json`, `turbo.json`, `tsconfig` base and CI. Package scope is `@algonova/*`. Add CI in `.github/workflows/ci.yml`: install, typecheck, lint, test and build.
2. **`packages/ui`: the Algonova Design System.**
   - **Tokens** in one place: colours (the brand values in `CLAUDE.md`, plus a neutral scale and success, warning and danger), type scale, spacing, radius, shadow and motion. Provide light and dark themes. Expose them as CSS variables and as a Tailwind preset.
   - **Fonts:** IBM Plex Sans Arabic for Arabic. For Latin, use a self-hosted font such as Inter or IBM Plex Sans. Do not depend on a CDN.
   - **Brand assets:** copy the logo, the white logo and the mark from `nextcomply/public/brand/` into `packages/ui/brand/`. Add a `Logo` component (light and dark variants, with or without the product name).
   - **Components** (harvest from executive-intelligence `packages/ui` and NextComply `src/components/ui` where they exist; shadcn/ui as the base):
     - Button, Input, Select, Textarea, Checkbox, Switch, DatePicker (Gregorian, with an optional Hijri display)
     - Badge, StatusPill, Card, KpiCard, Tabs, Table/DataTable (sort, filter, column chooser), Dialog, Drawer, Toast, EmptyState, PageHeader, Breadcrumb
     - App shell: sidebar with module groups, top bar with company switcher, language toggle, notifications bell and account menu
   - **Number, money and date formatters** in both languages: SAR, JOD and OMR with their decimals, and Latin digits by default.
3. **`apps/web`:** a Next.js 15 app with only the route `/styleguide`. It shows every token and component, with a toggle for language (en/ar), direction and theme. The shell uses placeholder module names.
4. **i18n:** a `packages/i18n` (or `core/i18n`) with `en` and `ar` message files and a test that fails if the two sets of keys differ. Copy the approach from executive-intelligence.

## Acceptance

- `pnpm typecheck && pnpm lint && pnpm test && pnpm build` pass, and CI is green.
- `/styleguide` renders every component in en-LTR and ar-RTL, with no layout shift when switching, and in light and dark themes.
- The screens contain no raw hex colours and no hard-coded text (a lint rule or test checks this).
- Contrast meets WCAG AA for text on every brand colour. The report gives the checked pairs.
- Screenshots of the style guide (en and ar) are in the PR.

## Out of scope

Database, sign-in, real modules. They belong to phase 02 and later.
