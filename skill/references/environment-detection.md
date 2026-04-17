# Environment Detection

Phase 1.5 of the meta-skill inspects the user's Claude Code environment to identify installed harnesses. This is read-only — nothing is modified or invoked.

## Inspection sources

In order of authority:

1. **`~/.claude/plugins/`** — installed plugin directory. Each subdirectory is a plugin.
2. **`~/.claude/skills/`** — user-installed skills (not via plugin).
3. **`~/.claude/settings.json`** — enabled plugins and global skill config.
4. **The current session's `available-skills` list** — authoritative for what Claude can actually invoke right now.

Use the `Bash` tool with `ls` and `cat` (or `Read`/`Glob`) to enumerate. Do not require all four sources to be present — a plugin-less install is valid.

## Recognition table

Map installed items to known harness capabilities by name:

| Installed item | Recognized as | Capability |
|---|---|---|
| plugin `ralph-loop` | ralph-style harness | Long-running autonomous loop |
| plugin `superpowers` | superpowers workflow | Brainstorm → plan → execute → review |
| plugin `pr-review-toolkit` | review-oriented workflow | Code review, test analysis |
| plugin `commit-commands` | git hygiene helpers | Commit, push, PR creation |
| plugin `agent-sdk-dev` | SDK dev workflow | Agent SDK scaffolding |
| plugin `netlify-skills` | Netlify platform | Netlify-specific deployment |
| Other plugins/skills | Listed but not auto-composed | Surfaced in Phase 1.5 summary |

Recognition is by plugin/skill *name*, not content introspection. When the ecosystem evolves, contributors extend this table via PR.

## Unknown items

Any plugin or skill not in the recognition table is listed under "Other installed harnesses" in the Phase 1.5 summary, with a note that the meta-skill can't auto-compose with it. The user can still manually request composition by naming it.

## User prompt at end of Phase 1.5

Exact prompt (the meta-skill uses this verbatim):

> "Environment scan complete. I detected: <list>. Generated harness options:
> (a) **standalone** — no dependencies on installed harnesses (default)
> (b) **compose with <name>** — delegate specific phases to it
> (c) **extend <name>** — inherit from it and add capabilities
> (d) **replace <name>** for this project's domain
>
> Which? (Default: a.)"

If the user doesn't pick, default to (a). Composition is always opt-in.

## Detection failure

If `~/.claude/` is not present, or permissions deny enumeration, log the failure in `experiment-log.md` and proceed as if nothing is installed. Never block the pipeline on detection problems.
