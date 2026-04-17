# Pattern Catalog

Six base harness patterns. Pick one (or blend two) based on the project description. Each pattern's probe file is at `probes/<pattern>.md`.

## three-agent

**When to use:** Long-running coding or task work (10+ tool calls), where ambiguity management and retry logic matter.

**Shape:** Planner → Generator → Evaluator, with retry loop from Evaluator back to Generator or Planner.

**Archetypal task:** "Refactor a legacy Django app to use async views."

**Strengths:** Strong error recovery; context can be compacted at Planner boundary; Evaluator catches ambiguity before it compounds.

**Failure modes:** Over-planning on simple tasks; Evaluator can become a bottleneck if strictness is set too high; tool surface must be shared across agents cleanly.

**Probe file:** `probes/three-agent.md`

## research-triad

**When to use:** Investigation, synthesis, or fact-grounded writing. Requires citations and source traceability.

**Shape:** Searcher → Synthesizer → Verifier. Verifier checks every claim against a source and rejects unsupported statements.

**Archetypal task:** "Research the state of transformer inference optimization in 2026 and write a technical summary."

**Strengths:** Hard requirement for evidence keeps hallucination low; Verifier is an explicit quality gate.

**Failure modes:** Searcher can return low-quality sources; Synthesizer can overfit to whatever Searcher returned; Verifier slows throughput.

**Probe file:** `probes/research-triad.md`

## single-with-critic

**When to use:** Short, focused tasks — single-file work, bounded scope, <10 tool calls expected.

**Shape:** One primary agent produces the artifact; a critic pass reviews once before returning.

**Archetypal task:** "Write a Python utility to parse this log format."

**Strengths:** Minimal overhead; critic catches obvious mistakes without the cost of a full planning phase.

**Failure modes:** Critic can be superficial; no retry loop, so failures escalate to the user.

**Probe file:** `probes/single-with-critic.md`

## pipeline

**When to use:** Deterministic multi-stage transforms where each stage has a clear input/output contract.

**Shape:** Sequential stages. Each stage is a sub-prompt. No branching, no retry by default.

**Archetypal task:** "ETL pipeline: fetch CSV → validate schema → transform → write JSON."

**Strengths:** Predictable; easy to debug stage-by-stage; each stage is independently testable.

**Failure modes:** Brittle when inputs drift from the contract; no adaptive handling of surprises.

**Probe file:** `probes/pipeline.md`

## ralph-style-loop

**When to use:** Autonomous long-running iterative tasks where the model needs to keep working until a stop condition is met.

**Shape:** Single-agent loop. Each iteration: reflect → act → self-critique → check stop condition.

**Archetypal task:** "Continuously monitor this repo for failing tests and propose fixes until CI is green."

**Strengths:** Adaptive; fits genuinely open-ended problems; low orchestration overhead.

**Failure modes:** Can loop indefinitely if stop condition is vague; context grows without compaction discipline; self-critique can be lenient.

**Probe file:** `probes/ralph-style-loop.md`

## superpowers-workflow

**When to use:** Feature development requiring rigorous process — spec → plan → implement → review.

**Shape:** Brainstorm → Plan → Execute → Review. Each stage is a distinct sub-prompt (or delegates to an installed `superpowers:*` skill if composition strategy allows).

**Archetypal task:** "Add a new billing module to an existing SaaS codebase."

**Strengths:** Matches how real engineers work on non-trivial features; produces artifacts (spec, plan) that survive the conversation.

**Failure modes:** Heavyweight for small tasks; requires discipline to honor stage boundaries.

**Probe file:** `probes/superpowers-workflow.md`

## Free-form escape hatch

If none of the above fits, Claude generates a bespoke architecture from first principles. This is the last resort — it makes variant comparison harder and loses the benefit of the probe library. When used, log the reason in `experiment-log.md` so contributors can decide whether a new catalog entry is warranted.
