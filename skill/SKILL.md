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
