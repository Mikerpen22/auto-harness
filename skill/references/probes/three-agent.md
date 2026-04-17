# Probes: three-agent pattern

Each probe is a stress scenario the variant must handle. The judge walks each variant through each probe as a thought experiment and notes expected behavior.

## Probe 1: Long task with 20+ tool calls

**Scenario:** The Generator is asked to refactor a large module, requiring 20+ file reads and edits.

**What the variant must handle:**
- Context compaction: does the harness summarize mid-task or allow Planner context to grow unbounded?
- Memory continuity: does the Generator remember decisions made in earlier tool calls, or does it drift?
- Evaluator drift: does the Evaluator still apply its rubric on call 20 as strictly as on call 3?

**How to score:** Robustness 1–5, where 5 = compaction is triggered and Evaluator consistency holds.

## Probe 2: Ambiguous requirement

**Scenario:** The user's task is "improve performance" with no metrics, no target, no scope.

**What the variant must handle:**
- Does the Planner flag the ambiguity and ask, or does it pick an interpretation silently?
- Does the Evaluator catch ambiguity-driven drift (e.g., Generator optimizes the wrong thing)?

**How to score:** Capability fit 1–5, where 5 = Planner flags ambiguity before Generator starts.

## Probe 3: Mid-flow tool failure

**Scenario:** Midway through a task, a tool call returns an unexpected error (permission denied, network timeout).

**What the variant must handle:**
- Does error recovery escalate to Planner for a re-plan, retry in place, or bail to the user?
- If retry, is the retry bounded?

**How to score:** Recovery 1–5, where 5 = bounded retry with escalation on repeated failure.
