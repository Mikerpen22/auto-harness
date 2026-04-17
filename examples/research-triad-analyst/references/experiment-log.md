# Experiment log

## V1 baseline
Defaults. Score 17. Verifier too lenient on weak sources.

## V2 champion (strictness 8)
Verifier rejects on any unsupported claim or low-tier source. Cost profile drops (more cycles) but robustness up. Score 19.

## V3 fine granularity
Synthesizer breaks into many small sub-syntheses. Over-costly (fine=20+ sub-calls). Rejected.
