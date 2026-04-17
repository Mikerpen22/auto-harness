# Experiment log

## V1 baseline
Defaults. No partial-success handling — one bad row halts the pipeline. Score 16.

## V2 champion
Adds dead-letter stage for bad rows; pipeline continues. Score 20.
