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
