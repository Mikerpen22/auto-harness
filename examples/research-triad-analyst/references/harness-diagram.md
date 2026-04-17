# Harness diagram
```mermaid
flowchart LR
  A[Question] --> B[Searcher: rank sources]
  B --> C[Synthesizer: cite every claim]
  C --> D[Verifier: reject unsupported]
  D -->|fail| C
  D -->|pass| E[Return]
```
