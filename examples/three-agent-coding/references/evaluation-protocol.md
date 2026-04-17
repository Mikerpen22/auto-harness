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
