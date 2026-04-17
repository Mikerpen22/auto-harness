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
