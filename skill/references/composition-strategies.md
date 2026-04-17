# Composition Strategies

Four modes the generated harness can relate to the user's installed harnesses. Chosen at the end of Phase 1.5. Default is `standalone`.

## standalone

**What it means:** Generated skill is fully self-contained. No references to installed plugins.

**When it fits:**
- No relevant harness is installed, OR
- User wants the output to be portable (e.g., share with collaborators who may not have the same plugins).

**What goes in the bundle:**
- Normal bundle contents (SKILL.md, rationale, scorecard, etc.).
- No `compatibility-notes.md`.

**Writing style:** All logic inline; no `use <plugin>:<skill>` invocations.

## compose

**What it means:** Generated skill delegates specific phases to existing installed skills. Other phases are inline.

**When it fits:**
- User has a relevant harness installed (e.g., superpowers) and wants to leverage its mature phase (e.g., `writing-plans`) rather than reimplement.

**What goes in the bundle:**
- `compatibility-notes.md` with:
  - A `required_skills` list (without these, the generated skill fails fast with a clear error).
  - An `optional_skills` list (without these, the generated skill falls back to an inline version of that phase).

**Writing style:** Phase headers include `use <plugin>:<skill>` directives; each delegation has a fallback clause documented in `compatibility-notes.md`.

## extend

**What it means:** Generated skill wraps or inherits from an installed harness, adding a specific capability (e.g., "ralph-style loop with a stricter evaluator").

**When it fits:**
- User wants to augment, not replace, an existing workflow.
- The installed harness is the primary loop; the generated skill modifies its behavior.

**What goes in the bundle:**
- `compatibility-notes.md` naming the parent harness and documenting extension points (what's overridden, what's inherited).

**Writing style:** SKILL.md explicitly invokes the parent harness, with pre/post hooks or wrapped sub-phases.

## replace

**What it means:** Generated skill is a domain-specialized alternative to an installed harness.

**When it fits:**
- User wants a specialized harness for a project's domain and is OK with diverging from the general-purpose installed one.

**What goes in the bundle:**
- `compatibility-notes.md` with a migration note — "to use this skill instead of <parent>, invoke <generated> for projects matching <domain>; continue using <parent> elsewhere."
- No runtime dependency on the parent harness.

**Writing style:** Inline, like `standalone`, but the rationale explicitly references the replaced harness.

## Graceful degradation

When strategy is `compose`, any delegation must have a fallback. The generated SKILL.md includes an "if skill not available, inline fallback" clause for each delegation, so the bundle is never catastrophically broken on a recipient who doesn't have the optional plugins.

`required_skills` in `compatibility-notes.md` is for cases where inline fallback is genuinely infeasible — use sparingly.
