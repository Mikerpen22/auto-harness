# Harness diagram
```mermaid
flowchart LR
  A[CSV] --> B[Fetch]
  B --> C[Validate]
  C -->|pass| D[Transform]
  C -->|fail| DL[Dead-letter]
  D --> E[Write JSON]
```
