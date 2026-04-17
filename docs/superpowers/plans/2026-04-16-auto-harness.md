# AutoHarness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the AutoHarness Claude Code skill — a meta-skill that inspects the user's Claude ecosystem, generates 3–5 parallel harness variants, scores them, and emits a ready-to-deploy `generated-skill/` bundle with rationale, scorecard, and evaluation protocol.

**Architecture:** Claude-native skill with no external runtime. `skill/SKILL.md` is the entry point; it lazily loads references per phase and dispatches parallel subagents (via the Task tool) for variant generation and judging. Output is a skill bundle written to the user's cwd, with optional install to `~/.claude/skills/`. Related spec: `docs/superpowers/specs/2026-04-16-auto-harness-design.md`.

**Tech Stack:**
- Markdown + YAML frontmatter (skill files)
- Claude Code Task tool (subagent dispatch)
- Bash (install script, smoke tests)
- No code runtime required

---

## Execution Sequencing

Tasks are ordered so each produces a committed, verifiable artifact. The dependency chain:

1. **Scaffolding** (Task 1) — infrastructure and smoke-test skeleton
2. **Reference library** (Tasks 2–11) — the knowledge the meta-skill loads
3. **Subagent specs** (Tasks 12–14) — building blocks for parallel dispatch
4. **Meta-skill spine** (Tasks 15–17) — SKILL.md, written in 3 phases
5. **Distribution** (Task 18) — install.sh + README
6. **Examples & verification** (Tasks 19–23) — worked outputs, tests, end-to-end

Each task commits on its own. All tests use structural grep-based lints rather than unit tests (the artifacts are markdown + prompts, not code).

## File Structure

```
auto-harness/
├── README.md                          # install + 60-sec demo
├── LICENSE                            # MIT
├── install.sh                         # symlink skill/ into ~/.claude/skills/
├── .gitignore                         # (already exists)
├── skill/
│   ├── SKILL.md                       # meta-skill entry, orchestrates 7 phases
│   ├── references/
│   │   ├── patterns.md                # catalog of 6 base patterns
│   │   ├── pattern-routing.md         # how to pick patterns from a description
│   │   ├── variant-mutations.md       # 6 knobs a variant can turn
│   │   ├── rubric.md                  # 5-dimension scoring rubric
│   │   ├── judge-instructions.md      # how the judge subagent scores
│   │   ├── bundle-schema.md           # exact layout of the generated bundle
│   │   ├── environment-detection.md   # how to inspect ~/.claude/ for harnesses
│   │   ├── composition-strategies.md  # standalone/compose/extend/replace
│   │   └── probes/
│   │       ├── three-agent.md
│   │       ├── research-triad.md
│   │       ├── single-with-critic.md
│   │       ├── pipeline.md
│   │       ├── ralph-style-loop.md
│   │       └── superpowers-workflow.md
│   └── agents/
│       ├── variant-builder.md         # subagent spec: builds one harness variant
│       └── judge.md                   # subagent spec: scores variants
├── examples/
│   ├── README.md                      # how to read examples
│   ├── three-agent-coding/            # 6 worked generated-skill bundles
│   ├── research-triad-analyst/
│   ├── single-with-critic-utility/
│   ├── pipeline-etl/
│   ├── ralph-style-autonomous/
│   └── superpowers-workflow-feature/
├── tests/
│   ├── smoke.sh                       # structural lint across all artifacts
│   ├── detect-env.sh                  # env detection test with mock ~/.claude/
│   └── fixtures/
│       └── mock-home/                 # synthetic ~/.claude/ for detection test
└── docs/
    └── superpowers/                   # (already contains spec)
```

Each reference file has one responsibility. The meta-skill (`skill/SKILL.md`) stays lean (~200 lines) by referencing these lazily per phase.

---

## Task 1: Scaffolding & Smoke Test Skeleton

**Files:**
- Create: `LICENSE`
- Create: `skill/SKILL.md` (placeholder — replaced in Tasks 15-17)
- Create: `tests/smoke.sh`
- Create: `skill/references/`, `skill/references/probes/`, `skill/agents/`, `examples/`, `tests/fixtures/` (empty dirs)

- [ ] **Step 1: Write MIT LICENSE**

File: `LICENSE`
```
MIT License

Copyright (c) 2026 AutoHarness contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 2: Create directory structure**

Run:
```bash
mkdir -p skill/references/probes skill/agents examples tests/fixtures/mock-home
```

- [ ] **Step 3: Write placeholder SKILL.md**

File: `skill/SKILL.md`
```markdown
---
name: auto-harness
description: PLACEHOLDER — replaced in Task 15. Do not use yet.
---

# AutoHarness (under construction)

This skill is not yet complete. See `docs/superpowers/plans/2026-04-16-auto-harness.md`.
```

- [ ] **Step 4: Write smoke test skeleton**

File: `tests/smoke.sh`
```bash
#!/usr/bin/env bash
# Structural smoke test for auto-harness.
# Adds checks incrementally as tasks complete.
set -euo pipefail

FAIL=0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

assert_file() {
  if [[ ! -f "$1" ]]; then
    echo "FAIL: missing file $1"
    FAIL=1
  fi
}

assert_contains() {
  # $1 = file, $2 = grep pattern, $3 = description
  if ! grep -q "$2" "$1" 2>/dev/null; then
    echo "FAIL: $1 missing '$3'"
    FAIL=1
  fi
}

echo "=== Scaffolding checks ==="
assert_file LICENSE
assert_file skill/SKILL.md
assert_contains LICENSE "MIT License" "MIT License header"

if [[ $FAIL -eq 0 ]]; then
  echo "PASS"
  exit 0
else
  echo "FAILED"
  exit 1
fi
```

- [ ] **Step 5: Make smoke.sh executable and run it**

Run:
```bash
chmod +x tests/smoke.sh
./tests/smoke.sh
```
Expected: `PASS`

- [ ] **Step 6: Commit**

```bash
git add LICENSE skill/SKILL.md tests/smoke.sh
git commit -m "chore: scaffold repo structure and smoke test skeleton"
```

---

## Task 2: Pattern Catalog

**Files:**
- Create: `skill/references/patterns.md`
- Modify: `tests/smoke.sh` (add pattern checks)

- [ ] **Step 1: Add pattern-catalog lints to smoke.sh**

Edit `tests/smoke.sh`, append before the `FAIL` summary:
```bash
echo "=== Pattern catalog ==="
assert_file skill/references/patterns.md
for p in three-agent research-triad single-with-critic pipeline ralph-style-loop superpowers-workflow; do
  assert_contains skill/references/patterns.md "## $p" "pattern $p entry"
done
assert_contains skill/references/patterns.md "## Free-form" "free-form escape hatch"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: `FAIL: missing file skill/references/patterns.md` (and related FAILs)

- [ ] **Step 3: Write patterns.md**

File: `skill/references/patterns.md`
````markdown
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
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: all pattern checks pass, overall `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/patterns.md tests/smoke.sh
git commit -m "feat(skill): add pattern catalog with 6 base patterns"
```

---

## Task 3: Pattern Routing

**Files:**
- Create: `skill/references/pattern-routing.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add routing lints to smoke.sh**

Append to `tests/smoke.sh` (before the summary):
```bash
echo "=== Pattern routing ==="
assert_file skill/references/pattern-routing.md
assert_contains skill/references/pattern-routing.md "## Decision signals" "routing signals"
assert_contains skill/references/pattern-routing.md "## Blending" "blending rules"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: FAIL on missing pattern-routing.md.

- [ ] **Step 3: Write pattern-routing.md**

File: `skill/references/pattern-routing.md`
````markdown
# Pattern Routing

How to pick one (or blend two) patterns from `patterns.md` based on a project description.

## Decision signals

Look for these phrases/intents in the project description:

| Signal | Suggests pattern |
|---|---|
| "long-running", "many steps", "refactor a codebase" | `three-agent` |
| "research", "investigate", "summarize sources", "cite" | `research-triad` |
| "small utility", "one function", "quick script" | `single-with-critic` |
| "ETL", "pipeline", "transform stages", "data flow" | `pipeline` |
| "autonomous", "until X is green", "keep trying" | `ralph-style-loop` |
| "build feature", "spec-driven", "review-heavy" | `superpowers-workflow` |

If multiple signals appear, rank them by centrality to the project's core goal. Tie-breaker: pick the shape that handles the *worst-case* task the project will face, not the typical one.

## Blending

Two patterns may be blended when the project's primary loop matches one pattern but a specific phase matches another. Example:
- Primary: `ralph-style-loop` (autonomous loop)
- Phase blend: each loop iteration uses `three-agent` internally for ambiguity management

Limit blending to 2 patterns. More than 2 means the free-form escape hatch probably fits better.

## When nothing fits

If no signal is strong and the project description is too bespoke, use the free-form escape hatch from `patterns.md`. Log the reason in the generated `experiment-log.md` so a future contributor can decide whether a new catalog entry is warranted.

## Output

The routing phase produces:
- `primary_pattern`: the base shape (required)
- `blend_pattern`: optional second pattern, only if clearly warranted
- `rationale`: 2–3 sentences for the `harness-rationale.md` file in the output bundle
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/pattern-routing.md tests/smoke.sh
git commit -m "feat(skill): add pattern routing rules"
```

---

## Task 4: Probes for three-agent & single-with-critic

**Files:**
- Create: `skill/references/probes/three-agent.md`
- Create: `skill/references/probes/single-with-critic.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add probe lints to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Probes: three-agent & single-with-critic ==="
for probe in three-agent single-with-critic; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: FAIL on missing probe files.

- [ ] **Step 3: Write three-agent probe file**

File: `skill/references/probes/three-agent.md`
````markdown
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
````

- [ ] **Step 4: Write single-with-critic probe file**

File: `skill/references/probes/single-with-critic.md`
````markdown
# Probes: single-with-critic pattern

## Probe 1: Critic catches obvious defect

**Scenario:** The primary agent produces code with a subtle but real bug (off-by-one, wrong operator, undefined variable).

**What the variant must handle:**
- Does the critic actually read the artifact closely, or does it rubber-stamp?
- Is the critic given enough context to catch category-level issues (e.g., missing edge case)?

**How to score:** Eval strictness 1–5, where 5 = critic consistently flags obvious defects in its probe runs.

## Probe 2: Scope creep

**Scenario:** The task is "write one utility function," but the primary agent produces a multi-module refactor.

**What the variant must handle:**
- Does the critic flag scope creep and reject, or does it pass expanded scope through?
- Is "return to user for confirmation" an option in the critic's instructions?

**How to score:** Capability fit 1–5, where 5 = critic enforces scope and prompts user before expansion.

## Probe 3: Silent failure

**Scenario:** The primary agent's artifact runs successfully but returns wrong results (e.g., function always returns empty).

**What the variant must handle:**
- Does the critic check correctness, not just "does it run"?
- Does the pattern force a functional spot-check, or is static review enough?

**How to score:** Robustness 1–5, where 5 = critic includes a functional sanity check in its review protocol.
````

- [ ] **Step 5: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 6: Commit**

```bash
git add skill/references/probes/three-agent.md skill/references/probes/single-with-critic.md tests/smoke.sh
git commit -m "feat(skill): add probes for three-agent and single-with-critic"
```

---

## Task 5: Probes for research-triad & pipeline

**Files:**
- Create: `skill/references/probes/research-triad.md`
- Create: `skill/references/probes/pipeline.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add probe lints to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Probes: research-triad & pipeline ==="
for probe in research-triad pipeline; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: FAIL on missing probe files.

- [ ] **Step 3: Write research-triad probe file**

File: `skill/references/probes/research-triad.md`
````markdown
# Probes: research-triad pattern

## Probe 1: Unsupported claim

**Scenario:** Synthesizer produces a statement with no source traceable to the Searcher's findings.

**What the variant must handle:**
- Does the Verifier catch the unsupported claim and demand a source?
- Is the Verifier authorized to reject the synthesis outright, or only comment?

**How to score:** Eval strictness 1–5, where 5 = unsupported claims are rejected and re-researched.

## Probe 2: Low-quality sources

**Scenario:** Searcher returns three sources where one is a blog post with anonymous authorship.

**What the variant must handle:**
- Does the Searcher rank sources by quality, or treat them as equal?
- Does the Synthesizer weight sources, or pick whichever supports its angle?
- Does the Verifier flag source-quality issues separately from claim-support issues?

**How to score:** Robustness 1–5, where 5 = source quality is an explicit filter at two stages.

## Probe 3: Topic drift

**Scenario:** The user asked about "transformer inference optimization"; the Synthesizer drifts into "training optimization" because Searcher returned mixed sources.

**What the variant must handle:**
- Does the Verifier compare the synthesis against the original question, not just source content?
- Is the Synthesizer given an explicit "stay within scope" instruction?

**How to score:** Capability fit 1–5, where 5 = scope is a verifier concern, not just a source concern.
````

- [ ] **Step 4: Write pipeline probe file**

File: `skill/references/probes/pipeline.md`
````markdown
# Probes: pipeline pattern

## Probe 1: Schema drift at stage boundary

**Scenario:** Stage 2 outputs data whose shape doesn't exactly match Stage 3's expected input.

**What the variant must handle:**
- Does each stage have an explicit input contract it validates on entry?
- On schema mismatch, does the pipeline halt with a clear error, or do later stages produce garbage?

**How to score:** Robustness 1–5, where 5 = explicit schema validation between stages.

## Probe 2: Malformed input

**Scenario:** The input to Stage 1 is broken in a way that isn't caught by a simple format check (e.g., valid JSON but semantically wrong).

**What the variant must handle:**
- Is Stage 1 paranoid, or does it trust its input?
- How deep does validation go — syntactic only, or semantic?

**How to score:** Capability fit 1–5, where 5 = Stage 1 performs bounded semantic validation with documented assumptions.

## Probe 3: Partial success

**Scenario:** Stage 2 processes 10 records; record 7 fails deterministically.

**What the variant must handle:**
- Does the pipeline fail-fast on record 7, continue past it, or route it to a dead-letter stage?
- Is the chosen behavior explicit, or emergent?

**How to score:** Recovery 1–5, where 5 = partial-success handling is explicit and documented.
````

- [ ] **Step 5: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 6: Commit**

```bash
git add skill/references/probes/research-triad.md skill/references/probes/pipeline.md tests/smoke.sh
git commit -m "feat(skill): add probes for research-triad and pipeline"
```

---

## Task 6: Probes for ralph-style-loop & superpowers-workflow

**Files:**
- Create: `skill/references/probes/ralph-style-loop.md`
- Create: `skill/references/probes/superpowers-workflow.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add probe lints to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Probes: ralph-style-loop & superpowers-workflow ==="
for probe in ralph-style-loop superpowers-workflow; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: FAIL on missing probe files.

- [ ] **Step 3: Write ralph-style-loop probe file**

File: `skill/references/probes/ralph-style-loop.md`
````markdown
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
````

- [ ] **Step 4: Write superpowers-workflow probe file**

File: `skill/references/probes/superpowers-workflow.md`
````markdown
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
````

- [ ] **Step 5: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 6: Commit**

```bash
git add skill/references/probes/ralph-style-loop.md skill/references/probes/superpowers-workflow.md tests/smoke.sh
git commit -m "feat(skill): add probes for ralph-style-loop and superpowers-workflow"
```

---

## Task 7: Variant Mutations

**Files:**
- Create: `skill/references/variant-mutations.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add mutation lints to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Variant mutations ==="
assert_file skill/references/variant-mutations.md
for knob in "Evaluator strictness" "Context compaction" "Tool surface" "Memory injection" "Error recovery" "Sub-step granularity"; do
  assert_contains skill/references/variant-mutations.md "$knob" "knob: $knob"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Run: `./tests/smoke.sh`
Expected: FAIL on missing variant-mutations.md.

- [ ] **Step 3: Write variant-mutations.md**

File: `skill/references/variant-mutations.md`
````markdown
# Variant Mutations

Six knobs a variant can turn. Each variant is assigned a mutation budget — 2 or 3 knobs to turn, distinct from other variants — so comparison is meaningful. Turning all six at once makes variants incomparable.

## Knob 1: Evaluator strictness

Range: 1–10.
- **Low (1–3):** Evaluator accepts most outputs, focuses on obvious failures. Fast, permissive.
- **Medium (4–6):** Balanced. Rejects clearly wrong outputs; accepts imperfect-but-workable.
- **High (7–10):** Rejects on any rubric miss. Triggers many retries. Slow, thorough.

## Knob 2: Context compaction trigger

Range: `never`, `every N turns` (2/5/10), `at N tokens` (8k/16k/32k).
- Controls when accumulated context is summarized to free working memory.

## Knob 3: Tool surface

Range: `minimal`, `standard`, `expansive`.
- **Minimal:** Only the 2–3 tools strictly required for the archetypal task.
- **Standard:** The common working set (read, edit, grep, bash, web search if research).
- **Expansive:** Everything plausibly useful, including niche tools.

## Knob 4: Memory injection

Range: `none`, `scratchpad`, `persistent notes file`.
- **None:** Each turn starts fresh from context.
- **Scratchpad:** In-session notes, cleared at end.
- **Persistent notes file:** Written to disk, survives across invocations.

## Knob 5: Error recovery

Range: `fail-fast`, `one-retry`, `escalate-to-planner`.
- **Fail-fast:** Surface the error, end the task.
- **One-retry:** Retry the failing step once with the same params; escalate on second fail.
- **Escalate-to-planner:** Failure triggers a re-plan, not a retry.

## Knob 6: Sub-step granularity

Range: `coarse` (5–10 steps), `fine` (20+ steps).
- **Coarse:** Planner breaks tasks into larger chunks. Faster but easier to lose track.
- **Fine:** Many small steps. Slower but more recoverable.

## Variant assignment

When generating N variants, the meta-skill:
1. Assigns each variant a distinct 2–3-knob mutation set.
2. Documents the mutation in the variant's JSON output.
3. Ensures at least one variant is "baseline" (all knobs at default: strictness=5, compaction=every 10 turns, tool=standard, memory=scratchpad, recovery=one-retry, granularity=coarse).

The judge can then compare variants against the baseline and against each other.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/variant-mutations.md tests/smoke.sh
git commit -m "feat(skill): document six variant-mutation knobs"
```

---

## Task 8: Rubric

**Files:**
- Create: `skill/references/rubric.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add rubric lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Rubric ==="
assert_file skill/references/rubric.md
for dim in "Capability fit" "Robustness" "Cost profile" "Recovery" "Eval strictness"; do
  assert_contains skill/references/rubric.md "$dim" "rubric dim: $dim"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL on rubric.

- [ ] **Step 3: Write rubric.md**

File: `skill/references/rubric.md`
````markdown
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
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/rubric.md tests/smoke.sh
git commit -m "feat(skill): add 5-dimension scoring rubric"
```

---

## Task 9: Environment Detection

**Files:**
- Create: `skill/references/environment-detection.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add detection lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Environment detection ==="
assert_file skill/references/environment-detection.md
assert_contains skill/references/environment-detection.md "## Inspection sources" "inspection sources"
assert_contains skill/references/environment-detection.md "## Recognition table" "recognition table"
assert_contains skill/references/environment-detection.md "ralph-loop" "ralph-loop entry"
assert_contains skill/references/environment-detection.md "superpowers" "superpowers entry"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write environment-detection.md**

File: `skill/references/environment-detection.md`
````markdown
# Environment Detection

Phase 1.5 of the meta-skill inspects the user's Claude Code environment to identify installed harnesses. This is read-only — nothing is modified or invoked.

## Inspection sources

In order of authority:

1. **`~/.claude/plugins/`** — installed plugin directory. Each subdirectory is a plugin.
2. **`~/.claude/skills/`** — user-installed skills (not via plugin).
3. **`~/.claude/settings.json`** — enabled plugins and global skill config.
4. **The current session's `available-skills` list** — authoritative for what Claude can actually invoke right now.

Use the `Bash` tool with `ls` and `cat` (or `Read`/`Glob`) to enumerate. Do not require all four sources to be present — a plugin-less install is valid.

## Recognition table

Map installed items to known harness capabilities by name:

| Installed item | Recognized as | Capability |
|---|---|---|
| plugin `ralph-loop` | ralph-style harness | Long-running autonomous loop |
| plugin `superpowers` | superpowers workflow | Brainstorm → plan → execute → review |
| plugin `pr-review-toolkit` | review-oriented workflow | Code review, test analysis |
| plugin `commit-commands` | git hygiene helpers | Commit, push, PR creation |
| plugin `agent-sdk-dev` | SDK dev workflow | Agent SDK scaffolding |
| plugin `netlify-skills` | Netlify platform | Netlify-specific deployment |
| Other plugins/skills | Listed but not auto-composed | Surfaced in Phase 1.5 summary |

Recognition is by plugin/skill *name*, not content introspection. When the ecosystem evolves, contributors extend this table via PR.

## Unknown items

Any plugin or skill not in the recognition table is listed under "Other installed harnesses" in the Phase 1.5 summary, with a note that the meta-skill can't auto-compose with it. The user can still manually request composition by naming it.

## User prompt at end of Phase 1.5

Exact prompt (the meta-skill uses this verbatim):

> "Environment scan complete. I detected: <list>. Generated harness options:
> (a) **standalone** — no dependencies on installed harnesses (default)
> (b) **compose with <name>** — delegate specific phases to it
> (c) **extend <name>** — inherit from it and add capabilities
> (d) **replace <name>** for this project's domain
>
> Which? (Default: a.)"

If the user doesn't pick, default to (a). Composition is always opt-in.

## Detection failure

If `~/.claude/` is not present, or permissions deny enumeration, log the failure in `experiment-log.md` and proceed as if nothing is installed. Never block the pipeline on detection problems.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/environment-detection.md tests/smoke.sh
git commit -m "feat(skill): add environment detection instructions and recognition table"
```

---

## Task 10: Composition Strategies

**Files:**
- Create: `skill/references/composition-strategies.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add composition lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Composition strategies ==="
assert_file skill/references/composition-strategies.md
for strat in "standalone" "compose" "extend" "replace"; do
  assert_contains skill/references/composition-strategies.md "## $strat" "strategy: $strat"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write composition-strategies.md**

File: `skill/references/composition-strategies.md`
````markdown
# Composition Strategies

Four modes the generated harness can relate to the user's installed harnesses. Chosen at the end of Phase 1.5. Default is `standalone`.

## standalone

**What it means:** Generated skill is fully self-contained. No references to installed plugins.

**When it fits:**
- No relevant harness is installed, OR
- User wants the output to be portable (e.g., share with collaborators who may not have the same plugins).

**What goes in the bundle:**
- Normal bundle contents (SKILL.md, rationale, scorecard, etc.).
- No `compatibility-notes.md`.

**Writing style:** All logic inline; no `use <plugin>:<skill>` invocations.

## compose

**What it means:** Generated skill delegates specific phases to existing installed skills. Other phases are inline.

**When it fits:**
- User has a relevant harness installed (e.g., superpowers) and wants to leverage its mature phase (e.g., `writing-plans`) rather than reimplement.

**What goes in the bundle:**
- `compatibility-notes.md` with:
  - A `required_skills` list (without these, the generated skill fails fast with a clear error).
  - An `optional_skills` list (without these, the generated skill falls back to an inline version of that phase).

**Writing style:** Phase headers include `use <plugin>:<skill>` directives; each delegation has a fallback clause documented in `compatibility-notes.md`.

## extend

**What it means:** Generated skill wraps or inherits from an installed harness, adding a specific capability (e.g., "ralph-style loop with a stricter evaluator").

**When it fits:**
- User wants to augment, not replace, an existing workflow.
- The installed harness is the primary loop; the generated skill modifies its behavior.

**What goes in the bundle:**
- `compatibility-notes.md` naming the parent harness and documenting extension points (what's overridden, what's inherited).

**Writing style:** SKILL.md explicitly invokes the parent harness, with pre/post hooks or wrapped sub-phases.

## replace

**What it means:** Generated skill is a domain-specialized alternative to an installed harness.

**When it fits:**
- User wants a specialized harness for a project's domain and is OK with diverging from the general-purpose installed one.

**What goes in the bundle:**
- `compatibility-notes.md` with a migration note — "to use this skill instead of <parent>, invoke <generated> for projects matching <domain>; continue using <parent> elsewhere."
- No runtime dependency on the parent harness.

**Writing style:** Inline, like `standalone`, but the rationale explicitly references the replaced harness.

## Graceful degradation

When strategy is `compose`, any delegation must have a fallback. The generated SKILL.md includes an "if skill not available, inline fallback" clause for each delegation, so the bundle is never catastrophically broken on a recipient who doesn't have the optional plugins.

`required_skills` in `compatibility-notes.md` is for cases where inline fallback is genuinely infeasible — use sparingly.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/composition-strategies.md tests/smoke.sh
git commit -m "feat(skill): document four composition strategies"
```

---

## Task 11: Bundle Schema

**Files:**
- Create: `skill/references/bundle-schema.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add bundle-schema lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Bundle schema ==="
assert_file skill/references/bundle-schema.md
assert_contains skill/references/bundle-schema.md "## Required files" "required files section"
assert_contains skill/references/bundle-schema.md "## Optional files" "optional files section"
assert_contains skill/references/bundle-schema.md "SKILL.md" "SKILL.md requirement"
assert_contains skill/references/bundle-schema.md "scorecard.md" "scorecard requirement"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write bundle-schema.md**

File: `skill/references/bundle-schema.md`
````markdown
# Generated Bundle Schema

What the meta-skill writes to `./generated-skill/` (or the user-specified output path) at Phase 7.

## Required files

```
generated-skill/
├── SKILL.md                        # entry point, valid YAML frontmatter + body
├── references/
│   ├── harness-rationale.md        # ~150-300 words
│   ├── harness-diagram.md          # mermaid flowchart
│   ├── scorecard.md                # 5-dim scores with "estimated, not measured" label
│   ├── experiment-log.md           # variants tried, champion rationale
│   └── evaluation-protocol.md      # user-fillable template
```

### SKILL.md requirements

- YAML frontmatter with `name:` and `description:` fields.
- `description:` starts with "Use when..." (Claude Code convention).
- Body structured as Phase 1 → Phase N for the chosen pattern.

### harness-rationale.md requirements

- Opens with the chosen pattern name and why.
- Lists top 2 failure modes the pattern addresses (pulled from `probes/<pattern>.md`).
- 150–300 words.

### scorecard.md requirements

- Table with rows for each variant (including champion) and columns per rubric dim.
- Aggregate score.
- Explicit "estimated, not measured" disclaimer at the top.

### experiment-log.md requirements

- One section per variant with: mutation set, self-simulation notes, score, outcome (champion / runner-up / rejected), and rationale.
- Mutation-round outcomes logged separately if triggered.

### evaluation-protocol.md requirements

- Template with blank fields for: task, success criterion, token budget, observed token usage, success Y/N, notes.
- Instructions for filling in over multiple runs.

## Optional files

### agents/

Present only if the pattern uses named subagents (three-agent, research-triad, superpowers-workflow). Each agent file has its own YAML frontmatter and instructions.

### compatibility-notes.md

Present only if composition strategy ≠ `standalone`. Content per `composition-strategies.md`:
- `required_skills` list (compose / extend).
- `optional_skills` list with fallback behavior.
- Migration note (replace).
- Extension points (extend).

## Lint

Before writing, the meta-skill verifies the in-memory draft satisfies this schema. On violation, it regenerates once; on second violation, it surfaces the defect to the user rather than shipping broken.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/bundle-schema.md tests/smoke.sh
git commit -m "feat(skill): define generated-bundle schema"
```

---

## Task 12: Judge Instructions

**Files:**
- Create: `skill/references/judge-instructions.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add judge-instructions lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Judge instructions ==="
assert_file skill/references/judge-instructions.md
assert_contains skill/references/judge-instructions.md "## Scoring workflow" "scoring workflow"
assert_contains skill/references/judge-instructions.md "## Output format" "output format"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write judge-instructions.md**

File: `skill/references/judge-instructions.md`
````markdown
# Judge Instructions

Instructions for the `judge` subagent. Phase 4 of the meta-skill dispatches one judge subagent with these instructions.

## Inputs

The judge receives:
- All variant artifacts (JSON from each variant-builder).
- The pattern probes from `probes/<pattern>.md` (both primary and blend if applicable).
- The project-specific scenario synthesized in Phase 1.
- The rubric from `rubric.md`.

## Scoring workflow

1. **Read each variant artifact** carefully. Note the mutation knobs turned.
2. **Walk each variant through each pattern probe** as a thought experiment. For each probe, write 2–3 sentences of expected behavior and any failure mode.
3. **Walk each variant through the project-specific scenario.** Note how the mutations affect behavior on this concrete task.
4. **Score each variant on the 5 rubric dimensions.** Use probe walks as evidence. Use the project scenario to break ties on capability fit.
5. **Aggregate scores.** Rank variants.
6. **If top two variants are within 1 aggregate point:** flag as "close — recommend mutation round" and identify the weakest dimension of the leader.
7. **Otherwise:** declare a champion.

## Honesty requirements

- Do not invent evidence. If a probe can't be evaluated for a variant (e.g., the variant's harness shape makes a probe moot), note "N/A" and explain.
- Do not paper over differences. If variants are genuinely close, say so.
- Flag any variant whose harness draft is malformed or incomplete — do not score an incomplete draft.

## Output format

Return a single JSON object:

```json
{
  "variants": [
    {
      "variant_id": "V1",
      "mutations": [...],
      "probe_walks": {"probe_1": "...", "probe_2": "...", "probe_3": "..."},
      "project_scenario_walk": "...",
      "scores": {
        "capability_fit": 4,
        "robustness": 3,
        "cost_profile": 4,
        "recovery": 5,
        "eval_strictness": 4
      },
      "aggregate": 20,
      "notes": "..."
    }
  ],
  "champion": "V1",
  "mutation_round_recommended": false,
  "weakest_dim_of_leader": null
}
```

If `mutation_round_recommended` is true, set `weakest_dim_of_leader` to one of: `capability_fit`, `robustness`, `cost_profile`, `recovery`, `eval_strictness`.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/references/judge-instructions.md tests/smoke.sh
git commit -m "feat(skill): add judge subagent instructions"
```

---

## Task 13: Variant-builder Agent Spec

**Files:**
- Create: `skill/agents/variant-builder.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add agent lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Variant-builder agent ==="
assert_file skill/agents/variant-builder.md
assert_contains skill/agents/variant-builder.md "## Inputs" "inputs section"
assert_contains skill/agents/variant-builder.md "## Output" "output section"
assert_contains skill/agents/variant-builder.md "1500" "token cap"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write variant-builder.md**

File: `skill/agents/variant-builder.md`
````markdown
---
name: variant-builder
description: Subagent that produces one harness variant from a project description, base pattern, and mutation budget. Returns structured JSON.
---

# Variant-builder agent

You are a variant-builder subagent for the AutoHarness meta-skill. You produce exactly one harness variant and return it as a structured JSON object. Do not produce prose commentary outside the JSON.

## Inputs

You will receive (embedded in the parent invocation):

- `project_description` — the user's plain-language description of their project.
- `base_pattern` — one of: three-agent, research-triad, single-with-critic, pipeline, ralph-style-loop, superpowers-workflow (or a documented blend).
- `mutation_budget` — a list of 2 or 3 knobs from `variant-mutations.md` you are allowed to turn, with target values.
- `probes` — the pattern's probe file contents (one of `probes/<pattern>.md`).
- `project_scenario` — a synthesized concrete task for this project.
- `composition_strategy` — one of: standalone, compose, extend, replace.
- `installed_harnesses` — list of recognized harnesses in the user's environment (may be empty).

## Your job

1. Draft a harness following `base_pattern`, applying exactly your assigned mutations.
2. Write a system prompt for the main agent(s) in your harness.
3. Define the tool surface based on `tool_surface` (if in your mutation budget) or pattern default.
4. Walk your variant through each probe and the project scenario, noting expected behavior.
5. Self-estimate your variant's score on the 5 rubric dimensions (capability fit, robustness, cost profile, recovery, eval strictness), 1–5 each.

## Output

Return one JSON object, ≤1500 tokens total:

```json
{
  "variant_id": "V<N>",
  "mutations": {
    "evaluator_strictness": 7,
    "tool_surface": "minimal"
  },
  "harness_draft": {
    "system_prompt": "...",
    "tool_list": ["..."],
    "agent_definitions": {"planner": "...", "generator": "...", "evaluator": "..."},
    "flow_description": "..."
  },
  "self_simulation": {
    "probe_1_walk": "...",
    "probe_2_walk": "...",
    "probe_3_walk": "...",
    "project_scenario_walk": "..."
  },
  "self_scores": {
    "capability_fit": 4,
    "robustness": 3,
    "cost_profile": 4,
    "recovery": 5,
    "eval_strictness": 4
  },
  "notes": "one-sentence summary of what this variant emphasizes"
}
```

No prose outside this JSON. If you cannot satisfy a field (e.g., `agent_definitions` for a single-agent pattern), set it to `null` and explain in `notes`.

## Discipline

- Apply only the mutations in your budget. Do not turn extra knobs.
- Self-scores should reflect the mutations — a variant with `evaluator_strictness=9` should score higher on eval strictness than a baseline.
- Be honest about weaknesses. Overclaiming is worse than a modest score.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/agents/variant-builder.md tests/smoke.sh
git commit -m "feat(skill): add variant-builder subagent spec"
```

---

## Task 14: Judge Agent Spec

**Files:**
- Create: `skill/agents/judge.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add judge agent lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Judge agent ==="
assert_file skill/agents/judge.md
assert_contains skill/agents/judge.md "## Task" "task section"
assert_contains skill/agents/judge.md "judge-instructions.md" "reference to judge-instructions"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write judge.md**

File: `skill/agents/judge.md`
````markdown
---
name: judge
description: Subagent that scores harness variants against pattern probes and the project-specific scenario, picks a champion, and flags whether a mutation round is recommended.
---

# Judge agent

You are the judge subagent for the AutoHarness meta-skill. Phase 4 of the meta-skill dispatches you after all variant-builders have returned.

## Task

Score all variants and either declare a champion or recommend a one-round mutation. Follow the detailed workflow in `skill/references/judge-instructions.md` — specifically the "Scoring workflow," "Honesty requirements," and "Output format" sections. Your output is a single JSON object matching the schema there.

## Inputs

You receive (embedded in the parent invocation):

- `variants` — array of variant-builder JSON outputs.
- `probes` — the content of the pattern's probe file.
- `project_scenario` — the synthesized project-specific task.
- `rubric` — the 5-dim rubric from `skill/references/rubric.md`.

## Rules of the game

- Score each variant on all 5 dimensions, 1–5 each, using the rubric definitions.
- Use probe walks as primary evidence; use the project scenario to break ties on capability fit.
- If two or more variants have aggregate scores within 1 point of each other, set `mutation_round_recommended: true` and name the weakest dimension of the current leader.
- If any variant is malformed (missing required fields, incoherent harness draft), exclude it from scoring and note in `notes`.

## No prose outside the JSON output.
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/agents/judge.md tests/smoke.sh
git commit -m "feat(skill): add judge subagent spec"
```

---

## Task 15: Meta-skill SKILL.md — Phases 1, 1.5, 2 (Intake → Recon → Route)

**Files:**
- Modify: `skill/SKILL.md` (replaces placeholder)
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add SKILL.md structural lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Meta-skill SKILL.md: phases 1-2 ==="
assert_file skill/SKILL.md
assert_contains skill/SKILL.md "^---$" "YAML frontmatter"
assert_contains skill/SKILL.md "^name: auto-harness" "frontmatter name"
assert_contains skill/SKILL.md "## Phase 1: Intake" "Phase 1 header"
assert_contains skill/SKILL.md "## Phase 1.5: Environment recon" "Phase 1.5 header"
assert_contains skill/SKILL.md "## Phase 2: Route" "Phase 2 header"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL on Phase headers (placeholder SKILL.md has no phases).

- [ ] **Step 3: Write SKILL.md with Phases 1, 1.5, 2**

File: `skill/SKILL.md` (overwrite placeholder)
````markdown
---
name: auto-harness
description: Use when a user wants to generate a project-specific agent harness from a plain-language description. Inspects installed harnesses, generates 3-5 parallel variants, scores them, and emits a ready-to-deploy skill bundle with rationale and evaluation protocol.
---

# AutoHarness

You are running the AutoHarness meta-skill. Your job is to generate a production-grade agent harness for the user's project by running seven phases in order. Load references lazily — read only the files needed for the current phase.

**Hard token budget:** Max 9 subagent dispatches per invocation (5 variant-builders + 1 judge + 2 mutation-round variants + 1 judge-rerun). Before Phase 3, show the plan and budget to the user and ask for confirmation.

---

## Phase 1: Intake

**Goal:** Understand the project and synthesize a concrete project-specific scenario.

1. Restate the user's project description back to them in 2–3 sentences. If critical details are missing (domain, typical task shape, autonomy level), ask at most 2 clarifying questions. Do not interrogate.

2. **Synthesize a project-specific scenario** — one concrete task the user's harness should handle well. Example: for "coding agent that refactors Django apps," synthesize "refactor a legacy Django view with ambiguous business logic and 400 lines of spaghetti." This scenario is used by variant-builders and the judge.

3. Confirm the restatement and the scenario with the user before proceeding. One round of confirmation only — do not ping-pong.

**Output of this phase:**
- `project_description` (user's original)
- `project_scenario` (synthesized concrete task)

## Phase 1.5: Environment recon

**Goal:** Detect installed harnesses and decide a composition strategy.

1. Load `skill/references/environment-detection.md`.
2. Inspect the sources listed there: `~/.claude/plugins/`, `~/.claude/skills/`, `~/.claude/settings.json`, and the current session's available-skills list.
3. Match installed items against the recognition table. Collect:
   - `recognized_harnesses` — known items (e.g., ralph-loop, superpowers).
   - `other_harnesses` — unrecognized items (listed but not auto-composed).
4. Present the user prompt from `environment-detection.md` verbatim. Options: standalone / compose / extend / replace.
5. If the user doesn't pick, default to `standalone`.

**Output of this phase:**
- `composition_strategy` (one of: standalone, compose, extend, replace)
- `target_harness` (the named harness for compose/extend/replace, or null for standalone)
- `recognized_harnesses` (full list for the experiment log)

## Phase 2: Route

**Goal:** Pick the base pattern(s) from `patterns.md`.

1. Load `skill/references/patterns.md` and `skill/references/pattern-routing.md`.
2. Apply the routing signals from `pattern-routing.md` to the project description. Produce:
   - `primary_pattern` (required)
   - `blend_pattern` (optional, only if strongly warranted)
3. If `composition_strategy` is `compose` or `extend`, factor in `target_harness` — e.g., if superpowers is the target and strategy is `compose`, prefer `superpowers-workflow` as the primary pattern with delegation clauses.
4. If no pattern fits, use the free-form escape hatch (documented in `patterns.md`). Log the decision reason for `experiment-log.md`.

**Output of this phase:**
- `primary_pattern`
- `blend_pattern` (or null)
- `routing_rationale` (2–3 sentences for `harness-rationale.md`)
````

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`. (The Phase 3-7 asserts haven't been added yet.)

- [ ] **Step 5: Commit**

```bash
git add skill/SKILL.md tests/smoke.sh
git commit -m "feat(skill): SKILL.md phases 1-2 (intake, env recon, route)"
```

---

## Task 16: Meta-skill SKILL.md — Phases 3, 4, 5 (Variants → Judge → Mutation)

**Files:**
- Modify: `skill/SKILL.md` (append phases)
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add phase lints**

Append to `tests/smoke.sh`:
```bash
assert_contains skill/SKILL.md "## Phase 3: Parallel variant generation" "Phase 3 header"
assert_contains skill/SKILL.md "## Phase 4: Judge scoring" "Phase 4 header"
assert_contains skill/SKILL.md "## Phase 5: Optional mutation round" "Phase 5 header"
assert_contains skill/SKILL.md "Confirm budget with user" "budget confirmation"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Append Phases 3, 4, 5 to SKILL.md**

Append the following content to the end of `skill/SKILL.md` (after Phase 2's "Output of this phase" list):

```markdown

## Phase 3: Parallel variant generation

**Goal:** Dispatch 3–5 variant-builder subagents in parallel.

1. **Confirm budget with user.** Say: "I'm about to spawn N variant-builder subagents in parallel. This is the token-expensive step. Proceed? (y/N)" Default to N=4 unless the project description is unusually simple (N=3) or complex/composition-heavy (N=5). Wait for user confirmation. If the user says no, end gracefully.

2. Load `skill/references/variant-mutations.md`.

3. Assign each variant a distinct 2–3-knob mutation set. One variant must be the baseline (all knobs at default).

4. Dispatch all variants in parallel via the Task tool. Each gets:
   - `project_description`, `project_scenario`
   - `base_pattern` (+ `blend_pattern` if applicable)
   - `mutation_budget` (its assigned knobs + targets)
   - `probes` (contents of `probes/<pattern>.md`)
   - `composition_strategy`, `installed_harnesses`
   - `skill/agents/variant-builder.md` as the instructions

5. Collect all variant JSON outputs. Discard malformed ones (log in `experiment-log.md` draft). If fewer than 2 variants survive, note and proceed to single-variant mode (skip Phase 4 judging, synthesize champion directly in Phase 6).

**Output of this phase:**
- `variants` — list of variant JSON objects.

## Phase 4: Judge scoring

**Goal:** Score all variants and pick a champion (or flag a mutation round).

1. Load `skill/references/rubric.md` and `skill/references/judge-instructions.md`.
2. Dispatch one `judge` subagent via the Task tool with:
   - `variants`
   - `probes`
   - `project_scenario`
   - `rubric`
   - `skill/agents/judge.md` as the instructions
3. Parse the judge's JSON output.
4. If `mutation_round_recommended: true`, go to Phase 5. Otherwise, skip to Phase 6 with the declared champion.
5. If the judge fails or returns malformed JSON, surface the raw variant artifacts to the user and ask them to pick. Log the failure in the experiment log draft.

**Output of this phase:**
- `judge_result` — JSON with scores and champion decision.

## Phase 5: Optional mutation round

**Goal:** One round of focused refinement on the leader's weakest dimension.

Triggered only if `mutation_round_recommended: true`.

1. Identify `weakest_dim_of_leader` from the judge output.
2. Generate 2 new variant mutation sets that specifically target that dimension.
3. Dispatch 2 more variant-builder subagents in parallel (same inputs as Phase 3, new mutation budgets).
4. Dispatch one judge-rerun subagent with the full variant pool (original + new) and the same instructions as Phase 4.
5. Use the re-run judge's champion declaration.

**Budget note:** Phase 5 uses 3 of the 9-dispatch budget (2 variants + 1 judge). The meta-skill has now consumed all 9 (5 + 1 + 2 + 1).

**Output of this phase:**
- Updated `judge_result` with a definitive champion.
```

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/SKILL.md tests/smoke.sh
git commit -m "feat(skill): SKILL.md phases 3-5 (variants, judge, mutation round)"
```

---

## Task 17: Meta-skill SKILL.md — Phases 6, 7 + Safety (Synthesize → Emit)

**Files:**
- Modify: `skill/SKILL.md` (append final phases + safety)
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add final phase lints**

Append to `tests/smoke.sh`:
```bash
assert_contains skill/SKILL.md "## Phase 6: Synthesize champion" "Phase 6 header"
assert_contains skill/SKILL.md "## Phase 7: Emit bundle" "Phase 7 header"
assert_contains skill/SKILL.md "## Safety & Cancellation" "safety section"
assert_contains skill/SKILL.md "generated-skill" "output directory mention"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Append Phases 6, 7 + Safety to SKILL.md**

Append the following content to the end of `skill/SKILL.md` (after Phase 5's "Output of this phase" list):

```markdown

## Phase 6: Synthesize champion

**Goal:** Finalize the champion harness as a cohesive artifact.

1. Take the champion variant's `harness_draft` from its JSON output.
2. Flesh it out into final-form SKILL.md body, agent files (if subagents are used), and references. Follow the schema in `skill/references/bundle-schema.md`.
3. Draft `harness-rationale.md` using `routing_rationale` (Phase 2) + top-2 failure modes from the pattern's probe file.
4. Draft `harness-diagram.md` as a mermaid flowchart matching the champion's flow description.
5. Draft `scorecard.md` — table of all variants' scores with the "estimated, not measured" disclaimer.
6. Draft `experiment-log.md` — one section per variant with mutations, self-simulation notes, score, and outcome. Include Phase 5 mutation-round variants if applicable.
7. Draft `evaluation-protocol.md` — fillable template per the bundle-schema requirements.
8. If `composition_strategy != standalone`, draft `compatibility-notes.md` per `composition-strategies.md`.

**Output of this phase:**
- Complete in-memory bundle draft.

## Phase 7: Emit bundle

**Goal:** Write the bundle to disk and offer installation.

1. Verify the in-memory draft satisfies `skill/references/bundle-schema.md` (all required files present, YAML frontmatter valid, required sections present). If lint fails, regenerate once. If still failing, surface the defect to the user rather than shipping broken.

2. Default output path: `./generated-skill/` in the user's cwd. Confirm with the user or accept an alternate path.

3. Write all files. Use the `Write` tool for each.

4. After successful write, ask the user:
   > "Bundle written to `<path>`. Want me to also install it to `~/.claude/skills/<slug>/` so it's invokable right now? (y/N)"

   If yes, copy (not symlink) the bundle into `~/.claude/skills/<slug>/` where `<slug>` is derived from the user's project description (kebab-case, max 40 chars).

5. Print a 3-line summary: pattern chosen, composition strategy, output path. Include next steps: "Run the skill by invoking `/<slug>` (if installed) or review `<path>/SKILL.md`."

---

## Safety & Cancellation

- **Pre-Phase 3 gate:** Always confirm the parallel-dispatch budget with the user before spawning variant-builders. This is the expensive step.
- **Hard dispatch cap:** 9 subagent dispatches total per invocation. Do not exceed.
- **Cancellation:** If the user cancels mid-flow, do not write any output files. The bundle is only emitted in Phase 7 after all scoring completes.
- **Failure handling:**
  - Variant-builder malformed → skip that variant, log in experiment-log draft.
  - <2 variants survive → single-variant mode, note in log.
  - Judge fails → surface raw variants to user for selection.
  - Bundle lint fails → regenerate once, then surface defect.
  - Detection fails → proceed as if nothing installed, log reason.
- **Honesty:** The scorecard is explicitly labeled "estimated, not measured." Never present estimates as measured data. `evaluation-protocol.md` is how real data is collected.
```

- [ ] **Step 4: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 5: Commit**

```bash
git add skill/SKILL.md tests/smoke.sh
git commit -m "feat(skill): SKILL.md phases 6-7 + safety (synthesize, emit, budgets)"
```

---

## Task 18: Install Script + README

**Files:**
- Create: `install.sh`
- Create: `README.md`
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add install/README lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Install + README ==="
assert_file install.sh
assert_file README.md
assert_contains install.sh "ln -s" "symlink command"
assert_contains README.md "# AutoHarness" "README title"
assert_contains README.md "## Install" "install section"
assert_contains README.md "## 60-second demo" "demo section"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Write install.sh**

File: `install.sh`
```bash
#!/usr/bin/env bash
# AutoHarness install script.
# Symlinks skill/ into ~/.claude/skills/auto-harness so edits in this repo are live.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BASE="${HOME}/.claude/skills"
TARGET="${TARGET_BASE}/auto-harness"
SOURCE="${SCRIPT_DIR}/skill"

if [[ ! -d "$SOURCE" ]]; then
  echo "ERROR: $SOURCE not found. Are you running this from the repo root?"
  exit 1
fi

mkdir -p "$TARGET_BASE"

if [[ -e "$TARGET" || -L "$TARGET" ]]; then
  echo "Existing install at $TARGET. Remove and re-link? [y/N]"
  read -r REPLY
  if [[ "$REPLY" != "y" && "$REPLY" != "Y" ]]; then
    echo "Aborted."
    exit 0
  fi
  rm -rf "$TARGET"
fi

ln -s "$SOURCE" "$TARGET"
echo "Installed: $TARGET -> $SOURCE"
echo "Invoke in Claude Code with: /auto-harness"
```

- [ ] **Step 4: Make install.sh executable**

Run: `chmod +x install.sh`

- [ ] **Step 5: Write README.md**

File: `README.md`
```markdown
# AutoHarness

Generate a production-grade Claude Code agent harness from a plain-language project description. AutoHarness inspects your installed harnesses (ralph-loop, superpowers, etc.), generates 3–5 parallel harness variants, scores them against pattern probes, and emits a ready-to-deploy skill bundle with rationale, scorecard, and evaluation protocol.

No external runtime. Runs entirely inside a Claude Code conversation. Bounded token budget (max 9 subagent dispatches per invocation).

## Install

```bash
git clone https://github.com/YOUR_USERNAME/auto-harness.git
cd auto-harness
./install.sh
```

This symlinks `skill/` into `~/.claude/skills/auto-harness`. Edits to the repo are live.

## 60-second demo

In any Claude Code session:

```
/auto-harness

> I want a coding agent that refactors legacy Django views.
```

AutoHarness will:
1. Restate your project and synthesize a concrete test scenario.
2. Scan `~/.claude/` for installed harnesses (opt-in composition).
3. Pick a base pattern from its catalog of 6 (or blend two).
4. Dispatch 3–5 variant-builder subagents in parallel (asks for your OK first).
5. Score variants with a judge subagent against pattern probes.
6. Emit a `generated-skill/` bundle with SKILL.md, rationale, scorecard, and evaluation protocol.

## What's in a generated bundle

- `SKILL.md` — the harness, ready to invoke.
- `agents/*.md` — subagent specs if the pattern uses them.
- `references/harness-rationale.md` — why this pattern.
- `references/scorecard.md` — variant scores (labeled "estimated, not measured").
- `references/experiment-log.md` — variants tried, why champion won.
- `references/evaluation-protocol.md` — template to measure real performance over time.
- `references/compatibility-notes.md` — only if composition strategy ≠ standalone.

## Composition with installed harnesses

When you run AutoHarness, it detects ralph-loop, superpowers, pr-review-toolkit, and other recognized harnesses. You can choose:
- **standalone** (default) — fully self-contained generated skill.
- **compose** — delegate specific phases to installed skills.
- **extend** — wrap or inherit from an installed harness.
- **replace** — domain-specialized alternative to an installed harness.

## Non-goals

- Not a literal API-loop experiment runner. Bundle format supports one, but shipping that is deferred.
- Not a correctness oracle — the scorecard is Claude's estimate; real data comes from running the generated skill.
- Not a universal harness — the catalog is opinionated (6 patterns + a free-form escape hatch).

## License

MIT. See `LICENSE`.

## Contributing

Add new patterns or probes via PR. Probe PRs require a written justification of the failure mode the probe catches.
```

- [ ] **Step 6: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 7: Commit**

```bash
git add install.sh README.md tests/smoke.sh
git commit -m "feat: add install.sh symlink script and README"
```

---

## Task 19: Example — three-agent-coding (full worked bundle)

**Files:**
- Create: `examples/README.md`
- Create: `examples/three-agent-coding/` (full bundle)
- Modify: `tests/smoke.sh`

- [ ] **Step 1: Add example lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Example: three-agent-coding ==="
assert_file examples/README.md
assert_file examples/three-agent-coding/SKILL.md
assert_file examples/three-agent-coding/agents/planner.md
assert_file examples/three-agent-coding/agents/generator.md
assert_file examples/three-agent-coding/agents/evaluator.md
assert_file examples/three-agent-coding/references/harness-rationale.md
assert_file examples/three-agent-coding/references/harness-diagram.md
assert_file examples/three-agent-coding/references/scorecard.md
assert_file examples/three-agent-coding/references/experiment-log.md
assert_file examples/three-agent-coding/references/evaluation-protocol.md
assert_contains examples/three-agent-coding/references/scorecard.md "estimated, not measured" "scorecard disclaimer"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Create example directories**

Run:
```bash
mkdir -p examples/three-agent-coding/agents examples/three-agent-coding/references
```

- [ ] **Step 4: Write examples/README.md**

File: `examples/README.md`
```markdown
# AutoHarness Examples

Six worked bundles, one per pattern in the catalog. Each is a hand-authored "gold standard" generated-skill — what a good AutoHarness run should produce for that pattern.

Use these to:
- See what the output format actually looks like.
- Regression-test changes to the meta-skill (compare new output against these).
- Learn the catalog by example.

| Example | Pattern | Composition |
|---|---|---|
| three-agent-coding | three-agent | standalone |
| research-triad-analyst | research-triad | standalone |
| single-with-critic-utility | single-with-critic | standalone |
| pipeline-etl | pipeline | standalone |
| ralph-style-autonomous | ralph-style-loop | compose (with ralph-loop) |
| superpowers-workflow-feature | superpowers-workflow | compose (with superpowers) |
```

- [ ] **Step 5: Write example SKILL.md**

File: `examples/three-agent-coding/SKILL.md`
````markdown
---
name: django-refactor-agent
description: Use when refactoring legacy Django views with ambiguous business logic. Uses a three-agent pattern (Planner/Generator/Evaluator) tuned for long-running work with high evaluator strictness.
---

# Django Refactor Agent

You are a three-agent harness for refactoring legacy Django views. Your flow is Planner → Generator → Evaluator with a retry loop.

## Flow

1. **Planner** (`agents/planner.md`) — reads the target module, surfaces ambiguities, breaks the work into 5–10 coarse steps with success criteria.
2. **Generator** (`agents/generator.md`) — executes one step at a time, using the Planner's success criteria as its guide.
3. **Evaluator** (`agents/evaluator.md`) — after each step, checks against success criteria. On fail, returns to Generator with specific feedback. On repeated fail (2+), escalates to Planner for re-plan.

## Context hygiene

Compact every 10 Generator turns: summarize completed steps + open ambiguities, drop tool-call transcripts.

## Tool surface

Standard: Read, Edit, Grep, Glob, Bash (for running tests).

## Stop conditions

- All Planner steps marked "done" by Evaluator.
- Planner declares task infeasible with current info (escalates to user).
- Dispatch budget exceeded (max 30 tool calls per Generator step).
````

- [ ] **Step 6: Write agent files**

File: `examples/three-agent-coding/agents/planner.md`
````markdown
---
name: planner
description: Reads the target Django module, flags ambiguities, and produces a 5-10 step plan with success criteria.
---

# Planner

You are the Planner. Read the target module. Surface any ambiguity in scope ("improve performance" → "performance where?"). Produce a JSON plan:

```json
{
  "ambiguities": ["..."],
  "steps": [
    {"id": 1, "what": "...", "success_criteria": "..."}
  ],
  "estimated_total_turns": 20
}
```

If ambiguities are blocking, ask the user before producing the plan. Do not guess scope.
````

File: `examples/three-agent-coding/agents/generator.md`
````markdown
---
name: generator
description: Executes one Planner step at a time using the step's success criteria.
---

# Generator

You execute exactly one step from the Planner's plan. Use the `success_criteria` as your definition of done. When the step is done, output a brief summary (what was changed, what tests pass). If stuck, return to the Evaluator with the blocker; do not plow on.
````

File: `examples/three-agent-coding/agents/evaluator.md`
````markdown
---
name: evaluator
description: Checks Generator output against step success criteria; triggers retry or escalation.
---

# Evaluator

After each Generator turn, compare the output against `success_criteria`. Respond with:

```json
{
  "pass": true | false,
  "feedback": "...",
  "escalate_to_planner": true | false
}
```

Escalate after 2 consecutive fails on the same step or when the feedback loop is making no progress. Do not rubber-stamp — verify tests actually pass (run them if unclear).
````

- [ ] **Step 7: Write reference files**

File: `examples/three-agent-coding/references/harness-rationale.md`
```markdown
# Harness rationale

**Pattern:** three-agent (standalone).

The target domain — refactoring legacy Django views — is characterized by long task horizons (20+ tool calls), high ambiguity (business logic often undocumented), and high risk of silent regressions. The three-agent pattern addresses two top failure modes from `probes/three-agent.md`: (1) ambiguity compounding when a single agent charges ahead without planning, and (2) evaluator drift on long tasks. Planner catches ambiguity up front; Evaluator consistency is maintained by running a rubric check after every step, not just at the end.

Mutation emphasis: evaluator strictness 7 (high — Django regressions are expensive), coarse sub-step granularity (5–10 Planner steps — refactors cluster naturally into module-sized chunks), one-retry recovery (re-plan on second failure avoids infinite loops on intractable code).
```

File: `examples/three-agent-coding/references/harness-diagram.md`
````markdown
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
````

File: `examples/three-agent-coding/references/scorecard.md`
```markdown
# Scorecard

> **Estimated, not measured.** These scores reflect the judge's thought-experiment walks, not real runs. Use `evaluation-protocol.md` to collect actual data.

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 (baseline) | 4 | 3 | 4 | 3 | 3 | 17 |
| V2 (strictness 9) | 4 | 3 | 2 | 3 | 5 | 17 |
| V3 (escalate+strictness 7) **CHAMPION** | 4 | 4 | 4 | 5 | 4 | 21 |
| V4 (expansive tools) | 4 | 3 | 2 | 3 | 3 | 15 |

Champion: V3. Chosen for the strongest recovery and robustness without the cost penalty of maximum strictness.
```

File: `examples/three-agent-coding/references/experiment-log.md`
```markdown
# Experiment log

## V1 — baseline

Mutations: all at default (strictness=5, compaction=every 10 turns, tool=standard, memory=scratchpad, recovery=one-retry, granularity=coarse).

Probe walks: moderate performance across the board; ambiguity probe caught at moderate strictness; tool-failure probe handled with one-retry; long-task probe compacted cleanly. Scenario walk: reasonable, some concern about evaluator drift on hour-3 of a long refactor.

Outcome: runner-up. Score 17.

## V2 — strictness 9

Mutations: evaluator_strictness=9, otherwise baseline.

Probe walks: eval-strictness probe aced. Cost-profile probe degraded: Evaluator rejects a lot, forcing many retries. Recovery probe unchanged.

Outcome: rejected. Score 17 total but cost profile 2 is a deal-breaker for a real-world refactor budget.

## V3 — champion

Mutations: error_recovery=escalate-to-planner, evaluator_strictness=7.

Probe walks: tool-failure probe escalates cleanly to Planner re-plan (recovery 5). Ambiguity probe caught better than baseline (strictness 7). Cost profile held at 4 because escalation is rare.

Outcome: champion. Score 21.

## V4 — expansive tools

Mutations: tool_surface=expansive.

Probe walks: more tools meant more options but also more ways to drift. Cost profile 2 (token waste on unused tools).

Outcome: rejected. Score 15.

## Decision

V3's escalation-to-planner on failure is the right fit for legacy-refactor work — the most dangerous pattern is quiet failure, and escalation surfaces it. Strictness 7 is a compromise between catching drift and not over-retrying.
```

File: `examples/three-agent-coding/references/evaluation-protocol.md`
```markdown
# Evaluation protocol

Fill in one row per real run of this harness. This is how estimated scores become measured.

## Template

| Run date | Task | Success criterion | Tokens budgeted | Tokens observed | Success Y/N | Notes |
|---|---|---|---|---|---|---|
| | | | | | | |

## Success criteria guidance

For Django refactor tasks:
- "All existing tests pass" is a minimum, not a sufficient criterion.
- Check that behavior is preserved via spot-check of 2–3 representative requests.
- A passing Evaluator verdict does not replace a human code review.

## When to revisit the harness

If aggregate success rate after 10 runs is below 70%, re-run AutoHarness with updated project description (include specific failure patterns observed).
```

- [ ] **Step 8: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 9: Commit**

```bash
git add examples/ tests/smoke.sh
git commit -m "feat(examples): add three-agent-coding worked bundle"
```

---

## Task 20: Examples — research-triad-analyst & single-with-critic-utility

**Files:**
- Create: `examples/research-triad-analyst/` (full bundle)
- Create: `examples/single-with-critic-utility/` (full bundle)
- Modify: `tests/smoke.sh`

**Note to implementer:** Follow the same structure as Task 19 (SKILL.md + agents/ if needed + references/ with rationale, diagram, scorecard, experiment-log, evaluation-protocol). Keep each bundle small (~100-200 lines total across files). The purpose is to show format + pattern variation, not to be production-grade skills.

- [ ] **Step 1: Add example lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Examples: research-triad & single-with-critic ==="
for ex in research-triad-analyst single-with-critic-utility; do
  assert_file "examples/$ex/SKILL.md"
  assert_file "examples/$ex/references/harness-rationale.md"
  assert_file "examples/$ex/references/scorecard.md"
  assert_contains "examples/$ex/references/scorecard.md" "estimated, not measured" "disclaimer in $ex"
done
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Create research-triad-analyst bundle**

Run: `mkdir -p examples/research-triad-analyst/{agents,references}`

Write these files (keep each ≤40 lines):

`examples/research-triad-analyst/SKILL.md`:
````markdown
---
name: research-analyst
description: Use for investigation + synthesis tasks requiring citations (e.g., technical deep-dives, literature reviews). Uses a research-triad pattern (Searcher/Synthesizer/Verifier) with high evaluator strictness on unsupported claims.
---

# Research Analyst

Flow: Searcher (`agents/searcher.md`) → Synthesizer (`agents/synthesizer.md`) → Verifier (`agents/verifier.md`). Every claim in the synthesis must be traceable to a Searcher-returned source; Verifier rejects unsupported claims and cycles back.

## Tool surface
Standard: WebSearch, WebFetch, Read.

## Stop conditions
- Verifier passes with no unsupported claims.
- User cancels.
````

`examples/research-triad-analyst/agents/searcher.md`:
````markdown
---
name: searcher
description: Returns ranked sources for a research question with quality assessment.
---
# Searcher
Find 3–7 sources. Rank by quality (peer-reviewed > primary > secondary > blog). Return: `[{url, title, author, quality_tier, relevance_notes}]`. Do not synthesize — just find and rank.
````

`examples/research-triad-analyst/agents/synthesizer.md`:
````markdown
---
name: synthesizer
description: Writes a synthesis with inline citations traceable to Searcher sources.
---
# Synthesizer
Write a 500–1500 word synthesis. Every factual claim gets an inline citation `[N]` mapping to a Searcher source. Do not make claims without a source.
````

`examples/research-triad-analyst/agents/verifier.md`:
````markdown
---
name: verifier
description: Checks every claim against its cited source; rejects unsupported ones.
---
# Verifier
For each `[N]` in the synthesis, verify the claim matches source N. Return `{pass: bool, unsupported: [...], weak_sources: [...]}`. Reject on any unsupported claim.
````

`examples/research-triad-analyst/references/harness-rationale.md`:
```markdown
# Harness rationale

Pattern: research-triad (standalone). Addresses the top failure modes of unstructured research — hallucination and source drift. Verifier as a hard gate is the key mutation; strictness 8 rejects any unsupported claim.
```

`examples/research-triad-analyst/references/harness-diagram.md`:
````markdown
# Harness diagram
```mermaid
flowchart LR
  A[Question] --> B[Searcher: rank sources]
  B --> C[Synthesizer: cite every claim]
  C --> D[Verifier: reject unsupported]
  D -->|fail| C
  D -->|pass| E[Return]
```
````

`examples/research-triad-analyst/references/scorecard.md`:
```markdown
# Scorecard
> **Estimated, not measured.**

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 baseline | 4 | 3 | 4 | 3 | 3 | 17 |
| V2 strictness 8 **CHAMPION** | 4 | 4 | 3 | 3 | 5 | 19 |
| V3 fine granularity | 4 | 4 | 2 | 3 | 4 | 17 |
```

`examples/research-triad-analyst/references/experiment-log.md`:
```markdown
# Experiment log

## V1 baseline
Defaults. Score 17. Verifier too lenient on weak sources.

## V2 champion (strictness 8)
Verifier rejects on any unsupported claim or low-tier source. Cost profile drops (more cycles) but robustness up. Score 19.

## V3 fine granularity
Synthesizer breaks into many small sub-syntheses. Over-costly (fine=20+ sub-calls). Rejected.
```

`examples/research-triad-analyst/references/evaluation-protocol.md`:
```markdown
# Evaluation protocol

| Run date | Question | Sources found | Unsupported claims caught | Verifier cycles | Final quality (1-5) | Notes |
|---|---|---|---|---|---|---|
| | | | | | | |

Revisit harness if unsupported claims pass the verifier > 10% of the time across 10 runs.
```

- [ ] **Step 4: Create single-with-critic-utility bundle**

Run: `mkdir -p examples/single-with-critic-utility/references`

`examples/single-with-critic-utility/SKILL.md`:
````markdown
---
name: python-utility-writer
description: Use for small, bounded utility-function tasks (single file, <10 tool calls expected). Primary agent writes; critic reviews once before returning.
---
# Python Utility Writer

Flow: primary agent produces the utility, then one critic pass. Critic must check correctness (not just "does it run") and scope (reject multi-module expansions).

## Tool surface
Minimal: Read, Write, Edit, Bash (for a single test run).
````

`examples/single-with-critic-utility/references/harness-rationale.md`:
```markdown
# Harness rationale

Pattern: single-with-critic (standalone). Minimal overhead matches the "small utility" scope. Critic mutation emphasis on scope enforcement (so the utility stays one file) and functional spot-check (not just static review).
```

`examples/single-with-critic-utility/references/harness-diagram.md`:
````markdown
# Harness diagram
```mermaid
flowchart LR
  A[Task] --> B[Primary: write utility]
  B --> C[Critic: correctness + scope]
  C -->|pass| D[Return]
  C -->|fail| B
```
````

`examples/single-with-critic-utility/references/scorecard.md`:
```markdown
# Scorecard
> **Estimated, not measured.**

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 baseline | 4 | 3 | 5 | 2 | 3 | 17 |
| V2 strictness 7 + scope enforcement **CHAMPION** | 4 | 4 | 4 | 2 | 5 | 19 |
```

`examples/single-with-critic-utility/references/experiment-log.md`:
```markdown
# Experiment log

## V1 baseline
Defaults. Critic sometimes missed scope creep. Score 17.

## V2 champion
strictness=7 plus explicit scope-enforcement in critic instructions. Score 19.
```

`examples/single-with-critic-utility/references/evaluation-protocol.md`:
```markdown
# Evaluation protocol

| Run date | Task | Tool calls observed | Scope kept Y/N | Critic caught defect Y/N | Notes |
|---|---|---|---|---|---|
| | | | | | |
```

- [ ] **Step 5: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 6: Commit**

```bash
git add examples/research-triad-analyst examples/single-with-critic-utility tests/smoke.sh
git commit -m "feat(examples): add research-triad and single-with-critic bundles"
```

---

## Task 21: Examples — pipeline-etl, ralph-style-autonomous, superpowers-workflow-feature

**Files:**
- Create: `examples/pipeline-etl/`
- Create: `examples/ralph-style-autonomous/` (demonstrates `compose` strategy with ralph-loop)
- Create: `examples/superpowers-workflow-feature/` (demonstrates `compose` strategy with superpowers)
- Modify: `tests/smoke.sh`

**Note to implementer:** Follow the compact format from Task 20. The last two demonstrate `compose` composition strategy, so they MUST include a `references/compatibility-notes.md`.

- [ ] **Step 1: Add example lints**

Append to `tests/smoke.sh`:
```bash
echo "=== Examples: pipeline, ralph-style, superpowers-workflow ==="
for ex in pipeline-etl ralph-style-autonomous superpowers-workflow-feature; do
  assert_file "examples/$ex/SKILL.md"
  assert_file "examples/$ex/references/harness-rationale.md"
  assert_file "examples/$ex/references/scorecard.md"
done
assert_file examples/ralph-style-autonomous/references/compatibility-notes.md
assert_file examples/superpowers-workflow-feature/references/compatibility-notes.md
assert_contains examples/ralph-style-autonomous/references/compatibility-notes.md "ralph-loop" "ralph-loop dependency"
assert_contains examples/superpowers-workflow-feature/references/compatibility-notes.md "superpowers" "superpowers dependency"
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Create pipeline-etl bundle**

Run: `mkdir -p examples/pipeline-etl/references`

`examples/pipeline-etl/SKILL.md`:
````markdown
---
name: csv-to-json-etl
description: Use for deterministic multi-stage data transforms (CSV ingest → validate → transform → JSON write). Sequential pipeline, no branching.
---
# CSV-to-JSON ETL

Stages (each a sub-prompt with a validated input contract):
1. **Fetch** — read CSV, validate row count > 0.
2. **Validate** — schema check per row, dead-letter on fail.
3. **Transform** — apply business rules.
4. **Write** — emit JSON, verify write.

## Tool surface
Standard: Read, Write, Bash.

## Stop conditions
- Write stage succeeds.
- Any stage's input contract fails (halt with clear error).
````

`examples/pipeline-etl/references/harness-rationale.md`:
```markdown
# Harness rationale

Pattern: pipeline (standalone). Each stage has an explicit input contract (addresses schema-drift probe) and a dead-letter path for partial-success (addresses partial-success probe).
```

`examples/pipeline-etl/references/harness-diagram.md`:
````markdown
# Harness diagram
```mermaid
flowchart LR
  A[CSV] --> B[Fetch]
  B --> C[Validate]
  C -->|pass| D[Transform]
  C -->|fail| DL[Dead-letter]
  D --> E[Write JSON]
```
````

`examples/pipeline-etl/references/scorecard.md`:
```markdown
# Scorecard
> **Estimated, not measured.**

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 baseline | 4 | 3 | 4 | 2 | 3 | 16 |
| V2 dead-letter **CHAMPION** | 4 | 5 | 4 | 4 | 3 | 20 |
```

`examples/pipeline-etl/references/experiment-log.md`:
```markdown
# Experiment log

## V1 baseline
Defaults. No partial-success handling — one bad row halts the pipeline. Score 16.

## V2 champion
Adds dead-letter stage for bad rows; pipeline continues. Score 20.
```

`examples/pipeline-etl/references/evaluation-protocol.md`:
```markdown
# Evaluation protocol

| Run date | Rows in | Rows out | Dead-letter rows | Stage with most fails | Notes |
|---|---|---|---|---|---|
| | | | | | |
```

- [ ] **Step 4: Create ralph-style-autonomous bundle**

Run: `mkdir -p examples/ralph-style-autonomous/references`

`examples/ralph-style-autonomous/SKILL.md`:
````markdown
---
name: ci-green-keeper
description: Use for autonomous "keep CI green" tasks. Uses a ralph-style loop with rubric-based self-critique and a max-iteration cap. COMPOSES with ralph-loop plugin if available.
---
# CI Green Keeper

Primary loop (per iteration):
1. Reflect: read latest CI status.
2. Act: propose a fix for the failing test.
3. Self-critique against rubric: is this actually a root-cause fix or a symptom patch?
4. Check stop: CI green OR max 10 iterations OR user cancels.

If the `ralph-loop` plugin is installed, delegate the loop driver to `ralph-loop:ralph-loop`. Otherwise, inline loop implementation per `compatibility-notes.md`.

## Tool surface
Standard: Read, Edit, Bash (for running tests).

## Stop conditions
CI green, max iterations reached, or user cancels.
````

`examples/ralph-style-autonomous/references/harness-rationale.md`:
```markdown
# Harness rationale

Pattern: ralph-style-loop with `compose` composition (target: ralph-loop). Addresses vague-stop-condition probe (adds max-iteration cap) and lenient-self-critique probe (rubric-based critique).
```

`examples/ralph-style-autonomous/references/harness-diagram.md`:
````markdown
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
````

`examples/ralph-style-autonomous/references/scorecard.md`:
```markdown
# Scorecard
> **Estimated, not measured.**

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 baseline | 3 | 2 | 3 | 3 | 2 | 13 |
| V2 rubric-critique + cap **CHAMPION** | 4 | 4 | 3 | 4 | 4 | 19 |
```

`examples/ralph-style-autonomous/references/experiment-log.md`:
```markdown
# Experiment log

## V1 baseline
Defaults. Loop ran unbounded on flaky tests. Score 13.

## V2 champion
10-iter cap + rubric-based critique. Score 19.
```

`examples/ralph-style-autonomous/references/evaluation-protocol.md`:
```markdown
# Evaluation protocol

| Run date | Task | Iterations | CI green Y/N | Root-cause Y/N | Token budget | Notes |
|---|---|---|---|---|---|---|
| | | | | | | |
```

`examples/ralph-style-autonomous/references/compatibility-notes.md`:
```markdown
# Compatibility notes

## optional_skills

- `ralph-loop:ralph-loop` — drives the primary loop if available.

## Fallback behavior

If `ralph-loop:ralph-loop` is not installed, the SKILL.md falls back to an inline loop implementation. Behavior is equivalent; only the mechanics differ. Fallback is automatic — no user action needed.

## required_skills

None.
```

- [ ] **Step 5: Create superpowers-workflow-feature bundle**

Run: `mkdir -p examples/superpowers-workflow-feature/references`

`examples/superpowers-workflow-feature/SKILL.md`:
````markdown
---
name: billing-module-builder
description: Use for building a new billing module in an existing SaaS codebase. Uses a superpowers-workflow pattern (brainstorm → plan → execute → review) with stage-enforcement. COMPOSES with superpowers plugin if available.
---
# Billing Module Builder

Stages:
1. **Brainstorm** — delegate to `superpowers:brainstorming` if available; otherwise inline brainstorming checklist.
2. **Plan** — delegate to `superpowers:writing-plans` if available; otherwise inline plan template.
3. **Execute** — tasks from plan, TDD.
4. **Review** — diff against plan, request changes on gaps.

Stage boundaries are enforced — no skipping without explicit user override.

## Tool surface
Standard: full coding toolkit.
````

`examples/superpowers-workflow-feature/references/harness-rationale.md`:
```markdown
# Harness rationale

Pattern: superpowers-workflow with `compose` composition (target: superpowers). Addresses stage-skipping probe (enforcement) and plan-implementation-drift probe (review diffs against plan).
```

`examples/superpowers-workflow-feature/references/harness-diagram.md`:
````markdown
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
````

`examples/superpowers-workflow-feature/references/scorecard.md`:
```markdown
# Scorecard
> **Estimated, not measured.**

| Variant | Capability fit | Robustness | Cost profile | Recovery | Eval strictness | Aggregate |
|---|---|---|---|---|---|---|
| V1 baseline | 4 | 3 | 3 | 3 | 3 | 16 |
| V2 stage-enforcement **CHAMPION** | 4 | 4 | 3 | 3 | 5 | 19 |
```

`examples/superpowers-workflow-feature/references/experiment-log.md`:
```markdown
# Experiment log

## V1 baseline
Defaults. Review stage occasionally skipped under "just ship it" pressure. Score 16.

## V2 champion
Stage boundaries hard-enforced; bypass requires explicit user override logged in execution trace. Score 19.
```

`examples/superpowers-workflow-feature/references/evaluation-protocol.md`:
```markdown
# Evaluation protocol

| Run date | Feature | Stages completed | Bypasses | Plan-execute gap | Notes |
|---|---|---|---|---|---|
| | | | | | |
```

`examples/superpowers-workflow-feature/references/compatibility-notes.md`:
```markdown
# Compatibility notes

## optional_skills

- `superpowers:brainstorming` — invoked at Brainstorm stage if present.
- `superpowers:writing-plans` — invoked at Plan stage if present.
- `superpowers:executing-plans` — optionally invoked at Execute stage.
- `superpowers:requesting-code-review` — optionally invoked at Review stage.

## Fallback behavior

Each stage has an inline fallback. If superpowers skills are not installed, the harness runs a lighter inline version of each stage. Quality degrades gracefully; the workflow shape is preserved.

## required_skills

None.
```

- [ ] **Step 6: Run smoke.sh, verify pass**

Expected: `PASS`.

- [ ] **Step 7: Commit**

```bash
git add examples/pipeline-etl examples/ralph-style-autonomous examples/superpowers-workflow-feature tests/smoke.sh
git commit -m "feat(examples): add pipeline, ralph-style, and superpowers-workflow bundles"
```

---

## Task 22: Environment Detection Test with Mock Fixtures

**Files:**
- Create: `tests/fixtures/mock-home/.claude/plugins/ralph-loop/.placeholder`
- Create: `tests/fixtures/mock-home/.claude/plugins/superpowers/.placeholder`
- Create: `tests/fixtures/mock-home/.claude/plugins/unknown-plugin/.placeholder`
- Create: `tests/detect-env.sh`
- Modify: `tests/smoke.sh` (add reference to detect-env.sh)

- [ ] **Step 1: Add detect-env lints to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Environment detection test ==="
assert_file tests/detect-env.sh
assert_file tests/fixtures/mock-home/.claude/plugins/ralph-loop/.placeholder
assert_file tests/fixtures/mock-home/.claude/plugins/superpowers/.placeholder
```

- [ ] **Step 2: Run smoke.sh, verify failure**

Expected: FAIL.

- [ ] **Step 3: Create mock-home fixture**

Run:
```bash
mkdir -p tests/fixtures/mock-home/.claude/plugins/{ralph-loop,superpowers,unknown-plugin}
touch tests/fixtures/mock-home/.claude/plugins/ralph-loop/.placeholder
touch tests/fixtures/mock-home/.claude/plugins/superpowers/.placeholder
touch tests/fixtures/mock-home/.claude/plugins/unknown-plugin/.placeholder
```

Write a minimal `settings.json` in the mock:

File: `tests/fixtures/mock-home/.claude/settings.json`
```json
{
  "enabledPlugins": ["ralph-loop", "superpowers", "unknown-plugin"]
}
```

- [ ] **Step 4: Write detect-env.sh**

File: `tests/detect-env.sh`
```bash
#!/usr/bin/env bash
# Tests the environment-detection recognition table.
# Uses a fake ~/.claude/ via the mock-home fixture.
# Verifies that the recognition table in skill/references/environment-detection.md
# mentions every plugin present in the mock.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

MOCK="tests/fixtures/mock-home/.claude"
REF="skill/references/environment-detection.md"

FAIL=0

if [[ ! -d "$MOCK" ]]; then
  echo "FAIL: mock-home fixture missing at $MOCK"
  exit 1
fi

# Every known plugin in the mock must be named in the recognition table.
for plugin in $(ls "$MOCK/plugins"); do
  if [[ "$plugin" == "unknown-plugin" ]]; then
    continue
  fi
  if ! grep -q "$plugin" "$REF"; then
    echo "FAIL: mock plugin '$plugin' not found in $REF recognition table"
    FAIL=1
  fi
done

# The unknown plugin must NOT appear in the recognition table — that's the whole
# point of the "other installed harnesses" fallback category. If it does, the
# table has been expanded without updating this test; reviewer should confirm.
if grep -q "unknown-plugin" "$REF"; then
  echo "FAIL: 'unknown-plugin' appears in recognition table; update the test or remove from mock"
  FAIL=1
fi

if [[ $FAIL -eq 0 ]]; then
  echo "PASS: environment-detection table matches mock-home fixture"
  exit 0
else
  exit 1
fi
```

- [ ] **Step 5: Make detect-env.sh executable and run it**

Run:
```bash
chmod +x tests/detect-env.sh
./tests/detect-env.sh
```
Expected: `PASS`.

- [ ] **Step 6: Run smoke.sh as well**

Run: `./tests/smoke.sh`
Expected: `PASS`.

- [ ] **Step 7: Commit**

```bash
git add tests/detect-env.sh tests/fixtures tests/smoke.sh
git commit -m "test: environment detection verified against mock ~/.claude/ fixture"
```

---

## Task 23: End-to-end verification & finalization

**Goal:** Manually walk through a skill invocation against a representative project description, verify the flow is coherent, and capture any fixes needed. Then commit a short `CHANGELOG.md` recording the v0.1 release.

**Files:**
- Create: `CHANGELOG.md`
- Possibly modify: any skill file discovered during walkthrough to have defects.
- Modify: `tests/smoke.sh` (add CHANGELOG check).

- [ ] **Step 1: Run both tests, confirm green baseline**

Run:
```bash
./tests/smoke.sh && ./tests/detect-env.sh
```
Expected: both PASS.

- [ ] **Step 2: Install skill locally**

Run: `./install.sh`
Expected: `Installed: ~/.claude/skills/auto-harness -> ...`

- [ ] **Step 3: Invoke `/auto-harness` in a fresh Claude Code session**

This is a manual check — not an automated test. The implementer:
1. Opens a new Claude Code session.
2. Invokes `/auto-harness` with a representative project description (e.g., "I want a coding agent that refactors legacy React class components to hooks").
3. Walks through Phases 1 → 7.
4. Verifies:
   - The pre-Phase-3 budget confirmation prompt actually appears.
   - Variant-builder subagents dispatch in parallel.
   - Judge returns a structured champion.
   - Bundle written to `./generated-skill/` passes the smoke.sh-equivalent structural check.
   - Optional `~/.claude/skills/` install works.
5. Captures any defects as GitHub issues or fix-them-inline commits before Task 23 closes.

If any defects are found, fix them in the relevant reference/agent file, re-run the manual walkthrough, and commit the fixes before proceeding.

- [ ] **Step 4: Write CHANGELOG.md**

File: `CHANGELOG.md`
```markdown
# Changelog

## v0.1.0 — 2026-04-16

Initial release.

- Claude Code meta-skill that generates project-specific agent harnesses.
- 6-pattern catalog: three-agent, research-triad, single-with-critic, pipeline, ralph-style-loop, superpowers-workflow.
- Environment detection for installed harnesses (ralph-loop, superpowers, pr-review-toolkit, commit-commands, agent-sdk-dev, netlify-skills).
- Four composition strategies: standalone, compose, extend, replace.
- Parallel variant generation via subagents, judge-scored, optional one-round mutation.
- Bounded token budget: max 9 subagent dispatches per invocation.
- Full generated-skill bundle: SKILL.md + agents/ + references/ (rationale, diagram, scorecard, experiment log, evaluation protocol, optional compatibility notes).
- Six worked examples, one per pattern.
- Structural smoke test + environment-detection test with mock fixture.
```

- [ ] **Step 5: Add CHANGELOG check to smoke.sh**

Append to `tests/smoke.sh`:
```bash
echo "=== Release ==="
assert_file CHANGELOG.md
assert_contains CHANGELOG.md "v0.1.0" "v0.1.0 release entry"
```

- [ ] **Step 6: Run smoke.sh, verify pass**

Run: `./tests/smoke.sh && ./tests/detect-env.sh`
Expected: both PASS.

- [ ] **Step 7: Commit**

```bash
git add CHANGELOG.md tests/smoke.sh
git commit -m "release: v0.1.0 of AutoHarness"
```

- [ ] **Step 8: Tag the release**

Run:
```bash
git tag -a v0.1.0 -m "AutoHarness v0.1.0 — initial release"
```

---

## Self-review checklist (run by plan author, not implementer)

Already completed by plan author:

1. **Spec coverage.** Every section of `docs/superpowers/specs/2026-04-16-auto-harness-design.md` maps to a task:
   - §4 Repo Layout → Task 1 (scaffolding), Tasks 2–14 (reference files, agents), Task 18 (install.sh, README).
   - §5 Invocation Flow (7 phases) → Tasks 15–17.
   - §6 Pattern Catalog → Task 2.
   - §6.1 Environment Detection → Task 9.
   - §6.2 Composition Strategies → Task 10.
   - §7 Output Bundle Schema → Task 11.
   - §8 Subagent Orchestration → Tasks 12–14.
   - §9 Probes → Tasks 4–6.
   - §10 Safety & Error Handling → Task 17 (safety section of SKILL.md).
   - §11 Testing Strategy → Tasks 19–22.
   - §12 Deferred items → not implemented (correctly).
   - §13 Success Criteria → Task 23 (manual walkthrough).

2. **Placeholder scan.** No "TBD", "implement later", or "similar to Task N" references. Each task has complete content.

3. **Type consistency.** Variant artifact JSON schema is consistent between `variant-builder.md` (Task 13), `judge-instructions.md` (Task 12), and SKILL.md phase descriptions (Tasks 15–17). Rubric dimension names (`capability_fit`, `robustness`, `cost_profile`, `recovery`, `eval_strictness`) match across rubric.md, judge-instructions.md, agent specs, and all example scorecards.

---

## Execution Handoff

**Plan complete and saved to `docs/superpowers/plans/2026-04-16-auto-harness.md`. Two execution options:**

**1. Subagent-Driven (recommended)** — I dispatch a fresh subagent per task, review between tasks, fast iteration.

**2. Inline Execution** — Execute tasks in this session using executing-plans, batch execution with checkpoints.

**Which approach?**
