# 0002 — ZATCA Phase 2 deferred

- **Status:** decided, 8 Dec 2026, by the owner.
- **Context:** Issuing tax invoices directly requires ZATCA Phase 2 onboarding (device certificates, clearance and reporting). The platform is still being built, and Zoho Books remains Algonova's system for invoices.
- **Decision:** No phase or gate depends on ZATCA Phase 2. The finance phase gate is now "Algonova's books for one month run on the platform in parallel with Zoho Books".
- **Consequences:**
  - The invoice model keeps the fields and the immutable, sequential numbering that ZATCA will need: UUID, invoice counter, previous-invoice hash, QR payload placeholder, and buyer VAT and address. That way it can be added later without migrating data.
  - VAT calculation and the VAT return are still in scope.
- **Alternatives considered:** building Phase 2 in the finance phase (cost and onboarding effort with no current need).
