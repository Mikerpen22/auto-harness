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
