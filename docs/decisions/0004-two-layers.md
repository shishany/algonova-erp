# 0004 — Two layers: research and the Algonova ERP documentation

- **Status:** decided, 8 Dec 2026, by the owner.
- **Context:** Algonova ERP is designed by studying earlier systems and Algonova's own repositories. The product and its documentation must present one unified Algonova ERP, without naming the systems that were studied.
- **Decision:**
  1. **The research layer lives in a separate private repository, `shishany/algonova-erp-research`.** It holds:
     - the reference material from studied systems
     - the comparisons and the harvest matrix
     - one **provenance note per specification** (where each capability came from and what was improved)
  2. **This repository holds only Algonova ERP:**
     - code
     - the design book (`docs/design/`): specifications written in Algonova's own terms
     - decisions, the roadmap and, at the end, the clean documentation
  3. **The clean Algonova ERP documentation is written in English and Arabic.** It is produced from the approved specifications once the structure is final, and is checked so that no names, codes or terms of studied systems remain.
- **Consequences:**
  - A documentation session that writes a specification also writes its provenance note in the research repository. Build sessions that need the reference are given the research repository as well.
  - The working documents still in this repository (architecture, business process, module catalogue and `CLAUDE.md`) still name sources. The clean documentation replaces them, and a final scan removes every remaining mention.
