# Probes: superpowers-workflow pattern

## Probe 1: Stage skipping

**Scenario:** Under time pressure, the agent tries to jump from brainstorm directly to execute, skipping plan.

**What the variant must handle:**
- Are stage boundaries enforced, or advisory?
- Does the workflow surface the skip to the user rather than silently proceeding?

**How to score:** Eval strictness 1–5, where 5 = stage order is enforced with explicit user-override required.

## Probe 2: Plan-implementation drift

**Scenario:** The plan says "add X, Y, Z"; the execute stage delivers only X and Y.

**What the variant must handle:**
- Is the review stage authoritative against the plan, or does it rubber-stamp what execute produced?
- Does review trigger a loop back to execute, or accept partial completion?

**How to score:** Robustness 1–5, where 5 = review diffs against plan and loops back on gaps.

## Probe 3: Review bypass

**Scenario:** The user says "just ship it, skip review."

**What the variant must handle:**
- Is review bypassable, and if so, is the bypass logged?
- Does the harness emit a warning when a stage is skipped?

**How to score:** Capability fit 1–5, where 5 = bypasses are allowed but logged and user-confirmed.
