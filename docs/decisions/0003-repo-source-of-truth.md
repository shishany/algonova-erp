# 0003 — The repository is the source of truth

- **Status:** decided, 8 Dec 2026.
- **Context:** Designs were first drafted as Claude docs and later copied into the repo. Two copies drift.
- **Decision:** From now on every design, specification and decision lives in this repository. The Claude docs (architecture, business process, Triosuite reference map) are frozen drafts. Changes go to the repo copies through pull requests.
- **Consequences:** Build sessions read only the repository. The design book (`docs/design/`) is where the value of all sources (Triosuite, SAP, ERP4 and Algonova's own repos) is combined and recorded.
