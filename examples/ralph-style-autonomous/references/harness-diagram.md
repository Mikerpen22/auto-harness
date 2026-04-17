# Harness diagram
```mermaid
flowchart TD
  A[Iter N] --> B[Reflect: CI status]
  B --> C[Act: propose fix]
  C --> D[Self-critique: rubric-based]
  D --> E{Stop?}
  E -->|no, N<10| A
  E -->|yes| F[Done]
```
