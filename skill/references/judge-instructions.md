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
