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
