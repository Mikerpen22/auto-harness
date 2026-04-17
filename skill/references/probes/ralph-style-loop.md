# Probes: ralph-style-loop pattern

## Probe 1: Vague stop condition

**Scenario:** The stop condition is "when the tests pass" but the test suite has flaky tests.

**What the variant must handle:**
- Is "flaky pass" the same as "pass" in the stop check?
- Does the loop have a max-iteration cap regardless of stop condition?

**How to score:** Robustness 1–5, where 5 = stop condition is *both* the success signal and an iteration cap.

## Probe 2: Unbounded context growth

**Scenario:** The loop has run 15 iterations, each accumulating scratchpad notes.

**What the variant must handle:**
- Is there a compaction step every N iterations, or does context grow until it hits a hard limit?
- Does compaction preserve decisions or just summarize events?

**How to score:** Cost profile 1–5, where 5 = scheduled compaction with decision-preserving summary.

## Probe 3: Lenient self-critique

**Scenario:** The loop's self-critique step repeatedly marks the current attempt as "good enough" when it isn't.

**What the variant must handle:**
- Is self-critique calibrated against a rubric, or is it free-form judgment?
- Is there an escape hatch — e.g., after N "good enough" verdicts with no external progress, escalate to the user?

**How to score:** Eval strictness 1–5, where 5 = rubric-based critique plus anti-stagnation escalation.
