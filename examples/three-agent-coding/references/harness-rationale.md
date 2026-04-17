# Harness rationale

**Pattern:** three-agent (standalone).

The target domain — refactoring legacy Django views — is characterized by long task horizons (20+ tool calls), high ambiguity (business logic often undocumented), and high risk of silent regressions. The three-agent pattern addresses two top failure modes from `probes/three-agent.md`: (1) ambiguity compounding when a single agent charges ahead without planning, and (2) evaluator drift on long tasks. Planner catches ambiguity up front; Evaluator consistency is maintained by running a rubric check after every step, not just at the end.

Mutation emphasis: evaluator strictness 7 (high — Django regressions are expensive), coarse sub-step granularity (5–10 Planner steps — refactors cluster naturally into module-sized chunks), one-retry recovery (re-plan on second failure avoids infinite loops on intractable code).
