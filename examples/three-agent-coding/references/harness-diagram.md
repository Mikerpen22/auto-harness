# Harness diagram

```mermaid
flowchart TD
  A[User task] --> B[Planner reads module<br/>flags ambiguities]
  B --> C{Ambiguities<br/>blocking?}
  C -->|yes| D[Ask user]
  C -->|no| E[Generator executes step N]
  E --> F[Evaluator checks criteria]
  F --> G{Pass?}
  G -->|yes| H{More steps?}
  G -->|no - retry| E
  G -->|no - 2nd fail| B
  H -->|yes| E
  H -->|no| I[Done]
  D --> B
```
