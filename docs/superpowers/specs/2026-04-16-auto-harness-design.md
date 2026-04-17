# AutoHarness — Design Spec

**Date:** 2026-04-16
**Status:** Approved for planning
**Author:** brainstorming session (auto-harness repo)

## 1. Overview

AutoHarness is a Claude Code skill that generates a project-specific agent harness from a plain-language project description. It emits a ready-to-deploy skill bundle — `SKILL.md`, agent definitions, rationale, mermaid diagram, self-estimated scorecard, and an evaluation protocol the user fills in over time.

The skill runs inside a single Claude Code conversation. It first inspects the user's installed harness ecosystem (plugins and skills under `~/.claude/`), then dispatches parallel subagents to generate harness variants, a judge subagent scores them against pattern probes and a synthesized project-specific scenario, and a champion is emitted. Optional one-round mutation if the top variants are close. The generated harness can stand alone or compose with installed harnesses (ralph-loop, superpowers, etc.) based on what's detected and what the user wants.

This is the honest version of an AutoResearch loop: real parallel exploration, real comparative scoring, bounded token budget, no external API runner. The bundle format is designed so a literal API-loop runner can be bolted on later without changing the skill.

## 2. Goals

- Turn a project description into a production-grade SKILL.md bundle in one invocation.
- Make the harness choice *defensible* — every champion ships with rationale, rejected alternatives, and a reviewable scorecard.
- Stay honest about what was measured vs. estimated. The user learns actual performance by running the generated skill.
- **Play well with what the user already has.** Detect installed harnesses (ralph-loop, superpowers, etc.) and generate a harness that either inherits from, coexists with, replaces, or simply stands alongside them — user's choice.
- Be open-source-friendly: portable paths, contributor-accessible pattern library, argument-driven probe design.

## 3. Non-Goals

- Not a literal API-loop experiment runner. Fork and add a Python runner if you need that.
- Not a correctness oracle. The scorecard is Claude's estimate.
- Not a universal harness — the pattern catalog is opinionated; the free-form escape hatch is a last resort, not a feature.
- Not a general-purpose prompt optimizer. Scope is specifically agent harnesses (system prompt + tool list + multi-step workflow).

## 4. Repo Layout

```
auto-harness/
├── README.md                   # what it is, install, 60-sec demo
├── LICENSE                     # MIT
├── install.sh                  # symlinks skill/ into ~/.claude/skills/auto-harness/
├── skill/
│   ├── SKILL.md                # the meta-skill (user-facing entry)
│   ├── references/
│   │   ├── patterns.md              # catalog of base harness patterns
│   │   ├── pattern-routing.md       # how to pick/mix patterns from a description
│   │   ├── variant-mutations.md     # knobs a variant can turn
│   │   ├── rubric.md                # 5-dimension scoring rubric
│   │   ├── judge-instructions.md    # how the judge scores variants
│   │   ├── bundle-schema.md         # exact layout of the generated output
│   │   ├── environment-detection.md # how to inspect ~/.claude/ for installed harnesses
│   │   ├── composition-strategies.md # inherit / coexist / replace / standalone
│   │   └── probes/
│   │       ├── three-agent.md
│   │       ├── research-triad.md
│   │       ├── single-with-critic.md
│   │       ├── pipeline.md
│   │       ├── ralph-style-loop.md
│   │       └── superpowers-workflow.md
│   └── agents/
│       ├── variant-builder.md       # subagent: builds one harness variant
│       └── judge.md                 # subagent: scores variants
├── examples/                   # worked runs, one per pattern
└── tests/                      # smoke test harness
```

The meta-skill lives in the git repo (`skill/`). `install.sh` symlinks `skill/` into `~/.claude/skills/auto-harness/` so edits in the repo are live without copy steps. Users who don't clone can still install via a one-line curl-to-bash of `install.sh`.

## 5. Invocation Flow

```mermaid
flowchart TD
  A[User invokes /auto-harness with project description] --> B[Phase 1: Intake<br/>restate, clarifying Qs, confirm,<br/>synthesize project-specific scenario]
  B --> B2[Phase 1.5: Environment recon<br/>inspect ~/.claude/plugins and skills,<br/>identify known harnesses,<br/>ask user: standalone / compose?]
  B2 --> C[Phase 2: Route<br/>pick 1-2 base patterns,<br/>apply composition strategy]
  C --> D[Phase 3: Parallel variant generation<br/>dispatch 3-5 variant-builder subagents]
  D --> E[Phase 4: Judge scores variants<br/>pattern probes + project scenario]
  E --> F{Top two within<br/>~1 rubric pt?}
  F -->|yes| G[Phase 5: One mutation round<br/>2 more variants on weakest dim]
  F -->|no| H[Phase 6: Synthesize champion]
  G --> H
  H --> I[Phase 7: Emit bundle to ./generated-skill/<br/>offer ~/.claude/skills/ install]
```

SKILL.md walks Claude through phases in order. References are loaded lazily per phase to keep context lean.

## 6. Pattern Catalog (v1)

| Pattern | Best fit | Shape |
|---|---|---|
| `three-agent` | Long-running coding/task work, 10+ tool calls | Planner → Generator → Evaluator, with retry loop |
| `research-triad` | Investigation, synthesis, fact-grounded writing | Searcher → Synthesizer → Verifier, citations required |
| `single-with-critic` | Short focused tasks, single-file work | One agent + critic pass before returning |
| `pipeline` | Deterministic multi-stage data/content transforms | Sequential stages, each a sub-prompt, no branching |
| `ralph-style-loop` | Autonomous long-running iterative tasks | Single-agent loop with self-critique + stop condition |
| `superpowers-workflow` | Feature development needing rigorous process | Brainstorm → plan → execute → review pipeline |

Each pattern's entry in `references/patterns.md` contains: when-to-use, archetypal task, strengths, failure modes, link to its `probes/<pattern>.md`. The last two patterns are inspired by the ralph-loop and superpowers harnesses respectively — they reimplement the shape rather than depending on those plugins, so a generated skill using them works on any Claude Code install. When the user *does* have ralph-loop or superpowers installed, the composition strategies (§6.2) give the user options beyond pure reimplementation.

**Free-form escape hatch:** if the router finds no fit, Claude generates a bespoke architecture and scores it against a generic probe set. Documented but not default. Logged in `experiment-log.md` when used.

## 6.1 Environment Detection (Phase 1.5)

Before routing, Claude inspects the user's Claude Code environment to identify installed harnesses. Instructions live in `references/environment-detection.md`.

**What's inspected:**

- `~/.claude/plugins/` — installed plugin directory
- `~/.claude/skills/` — user-installed skills
- `~/.claude/settings.json` — enabled plugins, global skill config
- The `available-skills` list surfaced by the current Claude Code session

**What's recognized (v1):**

| Signal | Recognized as | Notes |
|---|---|---|
| `ralph-loop/` plugin present | `ralph-style` harness installed | Supports long-running loops |
| `superpowers/` plugin present | `superpowers` workflow installed | Brainstorm → plan → execute → review |
| `pr-review-toolkit/` plugin | Review-oriented workflow | Can delegate code review |
| `commit-commands/` plugin | Commit/PR helpers | Can delegate git hygiene |
| Other plugins/skills | Logged but not auto-composed | Surfaced to user in Phase 1.5 summary |

Recognition is done by directory/plugin *name*, not deep inspection. A `references/environment-detection.md` table maps known names to capabilities. Unknown plugins are listed but treated as "present but not composable by default."

**User prompt at end of Phase 1.5:**

> "I see you have X, Y, Z installed. Should the generated harness:
> (a) stand alone — no dependencies on installed harnesses
> (b) compose with <harness> — delegate specific phases to it
> (c) extend <harness> — inherit from it and add capabilities
> (d) replace <harness> for this project's domain"

Default if the user doesn't pick: **(a) standalone**. Composition is opt-in — this keeps the open-source story clean and avoids generating skills that silently depend on plugins a recipient may not have.

## 6.2 Composition Strategies

Documented in `references/composition-strategies.md`. Four modes:

| Strategy | What it means | When it fits | What goes in the bundle |
|---|---|---|---|
| **standalone** | Generated skill is fully self-contained | User wants portable output, or no relevant harness installed | Normal bundle, no `compatibility-notes.md` |
| **compose** | Generated skill delegates specific phases to existing skills (e.g., "use `superpowers:writing-plans` for Phase 2") | User has relevant harnesses and wants to leverage them | Bundle includes `compatibility-notes.md` listing required skills and fallback behavior |
| **extend** | Generated skill wraps/inherits from an existing harness (e.g., a ralph-loop wrapper with a stricter evaluator) | User wants to augment, not replace, an existing workflow | Bundle includes `compatibility-notes.md` naming the parent harness and documenting extension points |
| **replace** | Generated skill is designed to supersede an installed harness for a specific project domain | User wants a domain-specialized alternative | Bundle includes `compatibility-notes.md` with a migration note and the rationale |

When strategy is anything other than `standalone`, the router in Phase 2 factors the installed harnesses into pattern selection (e.g., if superpowers is installed and user picked `compose`, the `superpowers-workflow` pattern becomes a strong candidate with delegation notes instead of reimplementation).

The generated `SKILL.md` always prefers inline behavior over delegation when a dependency is flagged as "optional" — i.e., delegations degrade gracefully if the referenced skill is missing.

## 7. Output Bundle Schema

Written to `./generated-skill/` by default. Skill prompts user at the end whether to also install to `~/.claude/skills/<slug>/`.

```
generated-skill/
├── SKILL.md                    # generated user-facing skill
├── agents/                     # only if pattern uses subagents
│   ├── planner.md
│   ├── generator.md
│   └── evaluator.md
└── references/
    ├── harness-rationale.md    # why this pattern, what failure modes it addresses
    ├── harness-diagram.md      # mermaid flowchart
    ├── scorecard.md            # rubric scores, labeled "estimated, not measured"
    ├── experiment-log.md       # variants considered, why champion won, rejected ideas
    ├── evaluation-protocol.md  # how the user measures real success rate, token cost, accuracy
    └── compatibility-notes.md  # ONLY if composition strategy != standalone:
                                # required/optional skill dependencies, graceful-degradation
                                # behavior, and migration notes (for 'replace')
```

`experiment-log.md` is the AutoResearch artifact. Reads like a condensed research log:
*variant-1: raised eval strictness to 9, broke recovery on ambiguous tasks, rejected*
*variant-2: trimmed tool surface 12→6, kept recovery, improved focus, champion*

`evaluation-protocol.md` is a fillable template — turns self-estimates into measured data over time as the user runs their generated skill.

## 8. Subagent Orchestration

### 8.1 Variant-builder subagents (Phase 3)

SKILL.md dispatches 3–5 `variant-builder` subagents in parallel via the Task tool. Each subagent receives:

- The user's project description
- The chosen base pattern (from Phase 2)
- A specific **mutation budget** — which knobs it is allowed to turn from `variant-mutations.md`
- The pattern's probe set
- Instructions to return structured JSON: harness draft + self-simulation notes + self-estimated rubric scores

Variant-builder output is capped at ~1500 tokens, JSON only, no prose padding.

### 8.2 Mutation knobs

| Knob | Range |
|---|---|
| Evaluator strictness | 1–10; affects retry threshold and pass criteria |
| Context compaction trigger | N tokens / N turns before summarizing |
| Tool surface | minimal / standard / expansive |
| Memory injection | none / scratchpad / persistent notes file |
| Error recovery | fail-fast / one-retry / escalate-to-planner |
| Sub-step granularity | coarse (5–10 steps) / fine (20+) |

Each variant turns 2–3 knobs differently — not a random walk through all six. This makes variant comparison meaningful.

### 8.3 Judge subagent (Phase 4)

One `judge` subagent receives all variant artifacts + pattern probes + the **project-specific scenario synthesized in Phase 1** (a single concrete task the user's harness should handle well, derived from the project description — e.g., "refactor legacy Django view with ambiguous business logic" for a coding-agent project). It:

1. Runs each variant through the probes as a thought experiment, writing out expected behavior.
2. Runs each through the project-specific scenario.
3. Scores on the 5-dim rubric: `capability fit`, `robustness`, `cost profile`, `recovery`, `eval strictness`.
4. Picks a champion, OR flags the top two as "close — recommend a mutation round."

### 8.4 Optional mutation round (Phase 5)

Triggered when the top two variants are within ~1 rubric point. Spawns 2 more variants that mutate the weakest dimension of the current leader. Bounded — one round only.

## 9. Probes

Each pattern ships with 3 canonical stress-test scenarios in `references/probes/<pattern>.md`. Example for `three-agent`:

- **Long task with 20+ tool calls:** does the harness compact context, or does Planner context grow unbounded?
- **Ambiguous requirement:** does the Evaluator catch it, or does the Generator charge ahead?
- **Mid-flow tool failure:** does recovery escalate to Planner, retry in place, or bail?

Probes are checked-in markdown so contributors can argue about them. PRs proposing new probes require a written justification of the failure mode they catch.

## 10. Safety & Error Handling

### 10.1 Token budget

- Hard cap: **5 variant-builder subagents + 1 judge + 2 mutation-round variants + 1 judge-rerun = 9 subagent dispatches max per invocation.** SKILL.md states this budget explicitly.
- Variant-builder output capped at ~1500 tokens, JSON only.
- Before Phase 3 (the expensive parallel step), SKILL.md instructs Claude to show the plan and budget and ask the user to confirm. Opt-in for the expensive step.

### 10.2 Cancellation

If the user cancels mid-flow, no write happens. Bundle is only emitted in Phase 7 after all scoring completes.

### 10.3 Failure modes

| Failure | Handling |
|---|---|
| Variant-builder returns malformed JSON | Skipped, not retried. Judge scores the rest. |
| Fewer than 2 variants survive | Fall back to single-variant mode, noted in experiment-log.md |
| Judge fails | Surface raw variants to user, ask them to pick |
| Router can't match any pattern | Free-form escape hatch, logged |
| Generated SKILL.md fails lint | Regenerate once, then surface defect rather than shipping broken |
| Environment detection fails (permissions, missing dirs) | Proceed as if nothing installed, note in experiment-log.md |
| User picks composition strategy referencing a harness that isn't actually installed | Prompt user, fall back to standalone |

Honest failure beats a fake champion.

### 10.4 Detection is read-only

Phase 1.5 environment detection only reads directory listings and metadata under `~/.claude/`. It never writes, modifies, or invokes installed skills. The user's existing harness ecosystem is treated as immutable input.

## 11. Testing Strategy

- **`examples/`** — ~6 worked runs (one per pattern, including ralph-style and superpowers-workflow). Input description → expected bundle. Regression fixtures + documentation. At least one example demonstrates each composition strategy (standalone, compose, extend, replace).
- **`tests/`** — small shell-based smoke test. Runs the skill against a known description, greps generated SKILL.md for required sections (frontmatter, mermaid block, rationale, scorecard), checks exit code. A separate test fixture verifies environment detection by pointing `HOME` at a mocked `~/.claude/` directory with a curated plugin layout. Sanity floor, not a real eval.
- **`evaluation-protocol.md`** (in generated bundle) — how *users* test their generated harness over time.
- **Probe quality** — PR-reviewed by argument, not code. New probes must come with a written failure-mode justification.

## 12. Deferred / Open Questions

- **Real API-loop runner.** Bundle format is designed to support a Python/TS runner later without changing the skill. Not v1.
- **Probe expansion.** v1 ships 6 patterns × 3 probes. More probes, more patterns come via contributor PRs.
- **Cost telemetry.** Accurate token counting requires actually running the harness. `evaluation-protocol.md` template fills this gap manually.
- **Cross-session memory.** Skill could remember a user's preferences (preferred patterns, strictness defaults) across invocations. Deferred to v2.
- **Deep plugin introspection.** v1 detects harnesses by plugin/skill *name*. Reading the actual content of installed skills to infer capabilities is deferred to v2 — it's brittle and most of the value comes from the name-based recognition table. Contributors extend the table as new harnesses appear.

## 13. Success Criteria

A v1 success looks like:

- One `/auto-harness` invocation on a realistic project description (e.g., "a coding agent that refactors legacy Django apps") produces a bundle in ≤10 minutes of wall-clock.
- The generated SKILL.md passes the smoke test and is immediately invokable.
- The experiment log is specific enough that a reader understands *why* the champion won — not just that it did.
- Token budget stays under 9 subagent dispatches; user is prompted before the expensive step.
- Another engineer can read the repo and contribute a new pattern or probe without asking questions.
- Environment detection correctly identifies ralph-loop and superpowers plugins when present and offers the user a meaningful composition choice; generated output works either way.
