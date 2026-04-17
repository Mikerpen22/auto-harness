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
