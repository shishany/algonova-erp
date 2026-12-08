# Phase 01 — Design System and monorepo

## Plan

1. Harvest the workspace from executive-intelligence: pnpm + Turborepo, strict `tsconfig.base.json`, ESLint, Prettier, Vitest, CI.
2. Rename the scope to `@algonova/*`; add `packages/eslint-config` with the screen rules (no hex, no hard-coded text, no left/right).
3. `packages/i18n`: locale config, en/ar catalogues, key-parity test, formatters (SAR/JOD/OMR exact decimals, Gregorian + Hijri dates).
4. `packages/ui/src/tokens.ts`: one source for colours (light/dark), type, spacing, radius, shadow, motion.
5. Generate CSS variables and the Tailwind preset from the tokens; WCAG AA contrast test over every text/background pair.
6. Self-host IBM Plex Sans Arabic (from EI) and IBM Plex Sans (Latin) through `next/font/local`.
7. Logo component from the NextComply brand files (colour, white, mark, with product name).
8. Components: harvest EI `packages/ui` (shadcn/Radix base) and NextComply patterns; add the missing ones.
9. App shell: navy sidebar with module groups, top bar with company switcher, language, theme, notifications, account.
10. `apps/web` (Next.js 15) with only `/styleguide`, toggles for language, direction and theme.
11. Run typecheck, lint, test and build; take en/ar light/dark screenshots; open the PR.

## What changed

The repository is now a working TypeScript monorepo. Everything later phases build on is in place:

| Folder | What it is |
| --- | --- |
| `package.json`, `pnpm-workspace.yaml`, `turbo.json`, `tsconfig.base.json` | Workspace (harvested from executive-intelligence). Node 22, pnpm 10.28 |
| `.github/workflows/ci.yml` | CI on every pull request: install, format check, typecheck, lint, test, build |
| `packages/eslint-config` | Shared lint rules. Screen rules on every `.tsx`: no raw hex colours, no hard-coded text, no left/right CSS |
| `packages/i18n` | `en.json` / `ar.json`, key and placeholder parity test, formatters for numbers, money, quantities, percentages, Gregorian and Hijri dates |
| `packages/ui` | The Algonova Design System: tokens, Tailwind preset, fonts, logo, components, app shell, contrast check |
| `apps/web` | Next.js 15 app with one route, `/styleguide` (`/` redirects there) |

### Design System (`@algonova/ui`)

- **Tokens** live only in `packages/ui/src/tokens.ts`. The Tailwind preset turns them into CSS variables (`:root` for light, `html.dark` for dark) and token classes (`bg-primary`, `text-ink`, `bg-card`, `border-line`, `text-success`…). `tokensCss()` gives the same variables as plain CSS for emails and print templates.
- **Colours:** the five brand colours, a neutral scale (0–900, charcoal at 700), and success, warning, danger, info and neutral, each with a text colour and a background. Dark mode uses the navy family, as in executive-intelligence.
- **Type scale** xs–4xl, **spacing** on a 4 px grid, **radius** (sm, control, card, dialog, pill), **shadow** (sm, card, overlay, focus), **motion** (fast/base/slow durations, standard/emphasized/exit easing; reduced motion respected).
- **Fonts:** IBM Plex Sans Arabic for Arabic and IBM Plex Sans for Latin and numbers, both self-hosted in `packages/ui/fonts` (OFL licences included). Both faces are always loaded, so switching language never swaps fonts.
- **Brand:** `Logo` with `tone` (auto, colour, white), `markOnly`, and `product` (the product name next to the logo).
- **Components:** Button, Input, Textarea, Select, Checkbox, Switch, Label, Field, DatePicker (Gregorian with optional Hijri line), Badge, StatusPill, Card, KpiCard, Sparkline, Skeleton, Tabs, Table, DataTable (sort, filter, column chooser), Dialog, Drawer, DropdownMenu, Toast, EmptyState, PageHeader, Breadcrumb.
- **App shell:** AppShell, Sidebar (module groups, active marker, badges, drawer on small screens), TopBar, CompanySwitcher, LanguageToggle, ThemeToggle, NotificationsBell, AccountMenu.
- Components take every label as a prop, so `@algonova/ui` has no text of its own and no tie to an i18n library.

### Formatters (`@algonova/i18n/format`)

- `formatMoney({ amount, currency })`: SAR with 2 decimals, JOD and OMR with 3. Amounts are decimal strings (or bigint) and never become floating-point numbers; a 20-digit amount prints exactly. "SAR 1,234,567.50" / "1,234,567.50 ر.س".
- `formatNumber`, `formatQuantity`, `formatPct`, `formatDate`, `formatDateTime`, `formatHijri` (Umm al-Qura), `todayInRiyadh`. All dates in Riyadh time. Latin digits by default in both languages; Arabic-Indic digits are an option.
- Missing values show "N/A" / "غير متاح", never 0.

## Acceptance

| Check | Result |
| --- | --- |
| `pnpm typecheck && pnpm lint && pnpm test && pnpm build` | All pass locally (88 tests). CI runs the same steps plus `format:check` |
| `/styleguide` in en-LTR and ar-RTL, light and dark | See screenshots below. Language, direction and theme switch in place; the sidebar has a fixed width and the scrollbar gutter is fixed, so the layout does not shift |
| No raw hex colours, no hard-coded text | Enforced by ESLint `no-restricted-syntax` rules in `packages/eslint-config/next.mjs` on every `.tsx` file (also blocks `ml-`, `pr-`, `left-`, `text-right` and other physical-direction classes). Hex values exist only in `tokens.ts` |
| WCAG AA contrast | `packages/ui/src/contrast.test.ts` checks 31 pairs in each theme (62 in all); every pair is at least 4.5:1. The lowest is 4.54:1. Table below, also shown live at the bottom of `/styleguide` |
| Screenshots | `docs/progress/phase-01/*.png` |

### Contrast pairs checked

| Theme | Text | Background | Ratio | Result |
| --- | --- | --- | --- | --- |
| light | `text-primary` #404041 | `surface-page` #F4F6F8 | 9.56:1 | Pass |
| light | `text-primary` #404041 | `surface-card` #FFFFFF | 10.36:1 | Pass |
| light | `text-primary` #404041 | `surface-subtle` #F8FAFB | 9.89:1 | Pass |
| light | `text-primary` #404041 | `surface-hover` #EEF3F7 | 9.27:1 | Pass |
| light | `text-secondary` #575C63 | `surface-card` #FFFFFF | 6.74:1 | Pass |
| light | `text-secondary` #575C63 | `surface-page` #F4F6F8 | 6.22:1 | Pass |
| light | `text-muted` #636970 | `surface-card` #FFFFFF | 5.55:1 | Pass |
| light | `text-muted` #636970 | `surface-page` #F4F6F8 | 5.12:1 | Pass |
| light | `text-muted` #636970 | `surface-subtle` #F8FAFB | 5.30:1 | Pass |
| light | `link` #0A72AD | `surface-card` #FFFFFF | 5.22:1 | Pass |
| light | `link` #0A72AD | `surface-page` #F4F6F8 | 4.82:1 | Pass |
| light | `on-primary` #FFFFFF | `primary` #0A72AD | 5.22:1 | Pass |
| light | `on-primary` #FFFFFF | `primary-hover` #085C8C | 7.19:1 | Pass |
| light | `primary-strong` #075783 | `primary-tint` #E6F2F9 | 6.83:1 | Pass |
| light | `on-navy` #FFFFFF | `brand-navy` #0C3A5C | 11.83:1 | Pass |
| light | `on-sky` #06263D | `brand-sky` #1EA7E8 | 5.73:1 | Pass |
| light | `on-gold` #0C3A5C | `brand-gold` #D4A64C | 5.27:1 | Pass |
| light | `on-charcoal` #FFFFFF | `brand-charcoal` #404041 | 10.36:1 | Pass |
| light | `text-on-sidebar` #FFFFFF | `surface-sidebar` #0C3A5C | 11.83:1 | Pass |
| light | `text-on-sidebar-muted` #C4D3E0 | `surface-sidebar` #0C3A5C | 7.74:1 | Pass |
| light | `text-on-sidebar` #FFFFFF | `surface-sidebar-active` #14507D | 8.49:1 | Pass |
| light | `text-primary` #404041 | `surface-header` #FFFFFF | 10.36:1 | Pass |
| light | `primary-strong` #075783 | `surface-header` #FFFFFF | 7.78:1 | Pass |
| light | `text-on-toast` #FFFFFF | `surface-toast` #0A2A43 | 14.74:1 | Pass |
| light | `success` #1D6B3E | `success-bg` #E5F4EA | 5.72:1 | Pass |
| light | `warning` #8A5300 | `warning-bg` #FFF3DC | 5.76:1 | Pass |
| light | `danger` #B42318 | `danger-bg` #FDECEA | 5.75:1 | Pass |
| light | `info` #075783 | `info-bg` #E6F2F9 | 6.83:1 | Pass |
| light | `neutral` #575C63 | `neutral-bg` #EDF0F3 | 5.89:1 | Pass |
| light | `on-danger-solid` #FFFFFF | `danger-solid` #B42318 | 6.57:1 | Pass |
| light | `danger` #B42318 | `surface-card` #FFFFFF | 6.57:1 | Pass |
| dark | `text-primary` #FFFFFF | `surface-page` #082339 | 16.03:1 | Pass |
| dark | `text-primary` #FFFFFF | `surface-card` #0E304C | 13.59:1 | Pass |
| dark | `text-primary` #FFFFFF | `surface-subtle` #0B2A43 | 14.72:1 | Pass |
| dark | `text-primary` #FFFFFF | `surface-hover` #133A59 | 11.82:1 | Pass |
| dark | `text-secondary` #D3DEE7 | `surface-card` #0E304C | 9.94:1 | Pass |
| dark | `text-secondary` #D3DEE7 | `surface-page` #082339 | 11.74:1 | Pass |
| dark | `text-muted` #A9BCCB | `surface-card` #0E304C | 6.95:1 | Pass |
| dark | `text-muted` #A9BCCB | `surface-page` #082339 | 8.20:1 | Pass |
| dark | `text-muted` #A9BCCB | `surface-subtle` #0B2A43 | 7.53:1 | Pass |
| dark | `link` #5CC2F0 | `surface-card` #0E304C | 6.75:1 | Pass |
| dark | `link` #5CC2F0 | `surface-page` #082339 | 7.96:1 | Pass |
| dark | `on-primary` #06263D | `primary` #1EA7E8 | 5.73:1 | Pass |
| dark | `on-primary` #06263D | `primary-hover` #5CC2F0 | 7.71:1 | Pass |
| dark | `primary-strong` #8FD6F5 | `primary-tint` #123F5E | 6.90:1 | Pass |
| dark | `on-navy` #FFFFFF | `brand-navy` #0C3A5C | 11.83:1 | Pass |
| dark | `on-sky` #06263D | `brand-sky` #1EA7E8 | 5.73:1 | Pass |
| dark | `on-gold` #0C3A5C | `brand-gold` #D4A64C | 5.27:1 | Pass |
| dark | `on-charcoal` #FFFFFF | `brand-charcoal` #404041 | 10.36:1 | Pass |
| dark | `text-on-sidebar` #FFFFFF | `surface-sidebar` #061C2E | 17.31:1 | Pass |
| dark | `text-on-sidebar-muted` #A9BCCB | `surface-sidebar` #061C2E | 8.85:1 | Pass |
| dark | `text-on-sidebar` #FFFFFF | `surface-sidebar-active` #123F5E | 11.06:1 | Pass |
| dark | `text-primary` #FFFFFF | `surface-header` #0A2840 | 15.10:1 | Pass |
| dark | `primary-strong` #8FD6F5 | `surface-header` #0A2840 | 9.43:1 | Pass |
| dark | `text-on-toast` #FFFFFF | `surface-toast` #021321 | 18.79:1 | Pass |
| dark | `success` #4ADE80 | `success-bg` #11382A | 7.43:1 | Pass |
| dark | `warning` #F2B84B | `warning-bg` #3B2F12 | 7.33:1 | Pass |
| dark | `danger` #FF8A80 | `danger-bg` #43202A | 6.22:1 | Pass |
| dark | `info` #8FD6F5 | `info-bg` #123F5E | 6.90:1 | Pass |
| dark | `neutral` #C4D3E0 | `neutral-bg` #163D5B | 7.42:1 | Pass |
| dark | `on-danger-solid` #17181A | `danger-solid` #E5484D | 4.54:1 | Pass |
| dark | `danger` #FF8A80 | `surface-card` #0E304C | 5.95:1 | Pass |

Text on each brand colour: white on Ocean, Navy and Charcoal; deep navy `#06263D` on Sky; Navy on Gold. Sky and Gold are never used for text on white.

### Screenshots

| | English (LTR) | Arabic (RTL) |
| --- | --- | --- |
| Light | ![en light](phase-01/styleguide-en-light.png) | ![ar light](phase-01/styleguide-ar-light.png) |
| Dark | ![en dark](phase-01/styleguide-en-dark.png) | ![ar dark](phase-01/styleguide-ar-dark.png) |

Full-length pages: [English](phase-01/styleguide-en-full.png), [Arabic](phase-01/styleguide-ar-full.png).

## Decisions taken (already implemented; change them if you disagree)

1. **Latin font: IBM Plex Sans** (not Plus Jakarta Sans, which executive-intelligence uses). It is the same family as IBM Plex Sans Arabic, so both scripts match in weight and height.
2. **Sidebar is navy in both themes.** It carries the brand on every screen; white text on navy is 11.8:1.
3. **Tailwind 3.4** (same as executive-intelligence) rather than Tailwind 4, so EI components copy across unchanged.
4. **Labels as props.** `@algonova/ui` components receive their text from the screen; the app uses next-intl. This keeps the design system usable from the portal and from Expo later.
5. **Date picker** uses the browser's native Gregorian calendar (accessible, follows the page language) with a Hijri line under it. A full Hijri calendar grid can follow when a module needs Hijri entry.

## What the owner should test

1. Run `pnpm install`, then `pnpm dev`, and open http://localhost:3000/styleguide.
2. Use the Language, Direction and Theme switches at the top of the page, and the language and moon buttons in the top bar.
3. In Arabic, check that the sidebar is on the right, the drawer opens from the left, amounts in the table align to the left, and the switch thumb moves to the left when on.
4. In the data table: type in the search box, click the column headers to sort, and use Columns to show "Branch".
5. Open the dialog, the drawer and both toasts. Make the window narrow: the sidebar becomes a menu button.
6. You can also link straight to a combination: `/styleguide?lang=ar&theme=dark`.

## Not in this phase

Database, sign-in and real modules (phase 02 and later). No environment variables are needed yet.
