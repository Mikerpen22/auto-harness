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
