---
name: csv-to-json-etl
description: Use for deterministic multi-stage data transforms (CSV ingest → validate → transform → JSON write). Sequential pipeline, no branching.
---
# CSV-to-JSON ETL

Stages (each a sub-prompt with a validated input contract):
1. **Fetch** — read CSV, validate row count > 0.
2. **Validate** — schema check per row, dead-letter on fail.
3. **Transform** — apply business rules.
4. **Write** — emit JSON, verify write.

## Tool surface
Standard: Read, Write, Bash.

## Stop conditions
- Write stage succeeds.
- Any stage's input contract fails (halt with clear error).
