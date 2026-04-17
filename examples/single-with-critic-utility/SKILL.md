---
name: python-utility-writer
description: Use for small, bounded utility-function tasks (single file, <10 tool calls expected). Primary agent writes; critic reviews once before returning.
---
# Python Utility Writer

Flow: primary agent produces the utility, then one critic pass. Critic must check correctness (not just "does it run") and scope (reject multi-module expansions).

## Tool surface
Minimal: Read, Write, Edit, Bash (for a single test run).
