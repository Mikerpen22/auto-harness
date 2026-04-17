# Compatibility notes

## optional_skills

- `superpowers:brainstorming` — invoked at Brainstorm stage if present.
- `superpowers:writing-plans` — invoked at Plan stage if present.
- `superpowers:executing-plans` — optionally invoked at Execute stage.
- `superpowers:requesting-code-review` — optionally invoked at Review stage.

## Fallback behavior

Each stage has an inline fallback. If superpowers skills are not installed, the harness runs a lighter inline version of each stage. Quality degrades gracefully; the workflow shape is preserved.

## required_skills

None.
