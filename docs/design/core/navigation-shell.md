# Navigation shell — هيكل التنقل

| | |
| --- | --- |
| **Group** | Platform core (every module uses it) |
| **Phase** | 05 (shell change); every later module plugs into it |
| **Status** | Decided (ADR-0011); built with this specification, awaiting the owner's review |
| **Owner decisions needed** | None to build. §11 lists the choices made here that the owner may change |

## 1. Purpose and scope

One way to move around Algonova ERP that stays usable with many modules: the sidebar shows one module at a time, a switcher jumps between modules, a command palette finds any screen, and each person pins the screens they use most.

**In scope:** the module registry, the module switcher, the scoped sidebar, favorites, the command palette, collapse to icons.

**Out of scope:** searching records by number or name (`finance-workspace.md` §3.2 rule 3; it needs the search service and is added to the same palette later), page layouts (`screen-engine.md`), the notifications bell and the company switcher (unchanged).

**Depends on:** `security-and-roles.md` (permissions, company context), `packages/ui`, `packages/i18n`.
**Used by:** every module.

### Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Module | الوحدة | A business area with its own screens and its own sidebar section, e.g. Finance |
| Cross-module group | الأقسام المشتركة | Home, My work and Organisation: on top of every sidebar |
| Module switcher | مبدّل الوحدات | The grid button beside the Algonova logo |
| Command palette | لوحة الأوامر | The Ctrl+K / ⌘K search over screens |
| Favorite | المفضلة | A screen a person pinned |

## 2. Provenance

The source comparison belongs in the research repository (`algonova-erp-research/provenance/navigation-shell.md`). That note is **not yet written**: the repository was not attached to the build session. Its subject is the general industry pattern named in ADR-0011 (module switcher plus scoped sidebar).

## 3. Business processes

### 3.1 Moving between modules
1. The **switcher** lists *Home* and every module in which the person may see at least one screen.
2. Choosing a module opens its first visible screen. Choosing *Home* opens the home page and shows the cross-module group only.
3. The **current module** is the module of the open screen. On a cross-module screen (for example Approvals) the last module stays in the sidebar, so a trip to Approvals does not lose the person's place.

### 3.2 Finding a screen
1. **Ctrl+K** (⌘K on Apple devices), or the search button in the top bar, opens the palette. The shortcut works on an Arabic keyboard layout too.
2. The palette lists the screens of **every** module the person may see; favorites first while the search box is empty.
3. Typing filters by the screen name and module name **in both languages**, ignoring Arabic letter variants (أ إ آ ا, ة ه, ى ي) and diacritics.
4. Arrow keys move, Enter opens, Escape closes.

### 3.3 Favorites
1. A star on each sidebar item pins or unpins it.
2. Favorites show under the cross-module group and above the module's section, whatever the current module, in the order pinned.
3. They are kept **per person and per company** and follow the person to any device.
4. A favorite the person may no longer see is hidden, not removed.

### 3.4 Collapse to icons
A button at the foot of the sidebar narrows it to icons; names show as tooltips. The choice is remembered on the device, like language and dark mode. The drawer on small screens is always full width.

## 4. Data model

The **module registry** is code, not data (`apps/web/src/lib/navigation.ts`): each module has an id, name keys, icon and screens; each screen has a stable id, address, icon and the permission needed to see it. A new module adds one entry; it never adds to another module's section.

**Favorite** — `core.favorite`

| Field (en / ar) | Type | Required | Rules |
| --- | --- | --- | --- |
| Person / المستخدم | user | yes | Always the signed-in person |
| Screen / الشاشة | text | yes | The screen's id in the registry; 1–60 of `a–z 0–9 _ . -` |
| Pinned at / تاريخ التثبيت | time | yes | Sets the order |

One row per person, company and screen. Unpinning deactivates the row; pinning again reactivates it.

## 5. Rules

1. The switcher, sidebar and palette show a screen only if the person holds its view permission in the current company. Hiding is for tidiness only: row-level security protects the data whatever the address typed.
2. A person reads and writes **only their own** favorites; no role, including the administrator, sees another person's.
3. Every role carries the favorite permissions, including roles created later.
4. Screen ids are never renamed or reused; favorites refer to them.
5. In the Group context, permissions and favorites are those of the parent company.

## 6. Approvals and events

No approvals. No events: pinning is a personal preference.

Command: `core.favorite.set` (screen, pinned yes/no) — validated, permission-checked, idempotent and audited like every write.

## 7. Screens

| Part | Where | Content |
| --- | --- | --- |
| Switcher | Sidebar header, beside the logo | Home and modules, current one marked |
| Sidebar | Start side | Home · My work · Organisation · Favorites · current module |
| Search button | Top bar | Label and shortcut |
| Palette | Centre of the screen | Search box, results grouped by module |
| Collapse button | Sidebar foot | Collapse / expand |

All parts live in `packages/ui` (`shell/`), use tokens only, logical properties and both languages.

## 8. Permissions

| Permission | Who |
| --- | --- |
| `core.favorite.view`, `.create`, `.edit`, `.deactivate` | Every role (own rows only) |

## 9. Data migration and import

None.

## 10. Acceptance checks

1. A person's favorites are invisible in their other companies and to every other person, the administrator included.
2. A person cannot write a favorite for another company or another person, even inside a command.
3. A write outside a command is refused; a repeated request writes once.
4. The switcher, sidebar and palette list only screens the person's permissions allow.
5. The palette finds a screen by its English or Arabic name.
6. The finance screens keep their addresses.
7. English and Arabic screenshots show the same layout mirrored.

## 11. Open questions

Choices made in this build; each can be changed by the owner.

1. **The last module stays** in the sidebar on cross-module screens (§3.1 rule 3). The alternative shows no module section there.
2. **Favorites sit below the cross-module group**, above the module section. The alternative puts them at the very top.
3. **The palette searches screens only** for now; records and actions are added with the search service.
4. **Only Finance is a module today**, so the switcher shows Home and Finance. Deals, agreements, requests, jobs and purchase requests stay in *My work*; they move into Sales, Projects and Purchasing modules when those are built.
