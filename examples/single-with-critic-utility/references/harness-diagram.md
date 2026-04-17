# Harness diagram
```mermaid
flowchart LR
  A[Task] --> B[Primary: write utility]
  B --> C[Critic: correctness + scope]
  C -->|pass| D[Return]
  C -->|fail| B
```
