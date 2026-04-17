# Harness diagram
```mermaid
flowchart LR
  A[Task] --> B[Brainstorm]
  B --> C[Plan]
  C --> D[Execute]
  D --> E[Review: diff vs plan]
  E -->|gaps| D
  E -->|clean| F[Done]
```
