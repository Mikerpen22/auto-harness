# Scoring Rubric

Five dimensions, each scored 1–5 by the judge subagent. Rubric applies to variants and to the final champion. The judge uses the pattern probes (`probes/<pattern>.md`) to drive these scores; each probe declares which dimension it's evidence for.

## Capability fit (1–5)

How well does the harness shape match what the project actually needs?
- **1:** Wrong shape entirely (e.g., pipeline for open-ended research).
- **3:** Reasonable shape, some mismatch in sub-phases.
- **5:** Shape aligns with the project's core loop and handles its worst-case task.

## Robustness (1–5)

How does it handle drift — long tasks, context growth, schema changes, accumulated state?
- **1:** Falls apart after a few turns.
- **3:** Survives typical tasks; strains on long-running work.
- **5:** Explicit mechanisms for compaction, state hygiene, and long-horizon stability.

## Cost profile (1–5)

Token and turn efficiency relative to the task.
- **1:** Blows budget; over-planned or over-retried.
- **3:** Reasonable overhead; some avoidable waste.
- **5:** Tight, proportional cost; mutations don't regress this.

## Recovery (1–5)

Response to tool failures, ambiguous inputs, and mid-flow surprises.
- **1:** No plan — errors surface to user immediately.
- **3:** Basic retry or escalation, but policy is unclear.
- **5:** Documented failure modes and explicit responses (retry N, escalate, bail).

## Eval strictness (1–5)

How well does the built-in evaluation (Evaluator agent / critic / Verifier) catch problems?
- **1:** Rubber-stamp; accepts almost anything.
- **3:** Catches obvious defects.
- **5:** Catches category-level issues (ambiguity, scope creep, unsupported claims).

## Aggregate

Total = sum of 5 dims (max 25). The champion is the variant with the highest total, with ties broken by:
1. Higher capability fit.
2. Higher robustness.
3. Lower cost profile (treated as a lower-better dim for tie-breaks).

Scores are estimates — stamped "estimated, not measured" in the generated `scorecard.md`. Real scores come from the user running the generated harness per `evaluation-protocol.md`.
