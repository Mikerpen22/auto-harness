---
name: billing-module-builder
description: Use for building a new billing module in an existing SaaS codebase. Uses a superpowers-workflow pattern (brainstorm → plan → execute → review) with stage-enforcement. COMPOSES with superpowers plugin if available.
---
# Billing Module Builder

Stages:
1. **Brainstorm** — delegate to `superpowers:brainstorming` if available; otherwise inline brainstorming checklist.
2. **Plan** — delegate to `superpowers:writing-plans` if available; otherwise inline plan template.
3. **Execute** — tasks from plan, TDD.
4. **Review** — diff against plan, request changes on gaps.

Stage boundaries are enforced — no skipping without explicit user override.

## Tool surface
Standard: full coding toolkit.
