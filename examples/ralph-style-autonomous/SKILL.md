---
name: ci-green-keeper
description: Use for autonomous "keep CI green" tasks. Uses a ralph-style loop with rubric-based self-critique and a max-iteration cap. COMPOSES with ralph-loop plugin if available.
---
# CI Green Keeper

Primary loop (per iteration):
1. Reflect: read latest CI status.
2. Act: propose a fix for the failing test.
3. Self-critique against rubric: is this actually a root-cause fix or a symptom patch?
4. Check stop: CI green OR max 10 iterations OR user cancels.

If the `ralph-loop` plugin is installed, delegate the loop driver to `ralph-loop:ralph-loop`. Otherwise, inline loop implementation per `compatibility-notes.md`.

## Tool surface
Standard: Read, Edit, Bash (for running tests).

## Stop conditions
CI green, max iterations reached, or user cancels.
