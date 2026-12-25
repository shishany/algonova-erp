# 0015 — Decisions in the D9 People specification: onboarding and offboarding

- **Status:** taken on the recommendations, 25 Dec 2026, during an unattended build night, **pending the owner's confirmation**. Nothing in the build depends on a choice that cannot be changed by a setting.
- **Context:** `docs/design/modules/onboarding-and-offboarding.md` (catalogue #86) ended with six decisions, each with a recommendation. The same two-step rhythm as ADR-0013 applies; the owner had not yet answered, so the recommendations are applied (CLAUDE.md §9) and flagged where they touch money, security or access.
- **Decision:**
  1. ⚠️ **Clearance gates the final settlement:** `clearance_gate = block` by default; the HR manager may override with a reason, logged. (Money.)
  2. **Equipment:** a plain issued-item list in HR now, no values; links to assets custody when that module exists.
  3. **Templates:** one per direction with optional conditions on leaving kind and department.
  4. **Item owners:** a named user, a role queue, or the employee's manager; each item is also a personal task.
  5. ⚠️ **Exit interview:** optional; notes visible to the HR manager role only; never an input to a rating or score; reasons reported in groups of five or more. (Sensitive personal data.)
  6. **Preboarding:** the case opens at activation; HR ticks the employee's own items until self service (#94).
- **Consequences:** the build reads these as written; the gate is a dated setting and can be switched to *warn* without code. The research provenance note is still to be written in `algonova-erp-research`.
- **Alternatives considered:** the alternatives named in each decision of §11.
