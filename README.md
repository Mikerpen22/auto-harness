# AutoHarness

Generate a production-grade Claude Code agent harness from a plain-language project description. AutoHarness inspects your installed harnesses (ralph-loop, superpowers, etc.), generates 3–5 parallel harness variants, scores them against pattern probes, and emits a ready-to-deploy skill bundle with rationale, scorecard, and evaluation protocol.

No external runtime. Runs entirely inside a Claude Code conversation. Bounded token budget (max 9 subagent dispatches per invocation).

## Install

```bash
git clone https://github.com/YOUR_USERNAME/auto-harness.git
cd auto-harness
./install.sh
```

This symlinks `skill/` into `~/.claude/skills/auto-harness`. Edits to the repo are live.

## 60-second demo

In any Claude Code session:

```
/auto-harness

> I want a coding agent that refactors legacy Django views.
```

AutoHarness will:
1. Restate your project and synthesize a concrete test scenario.
2. Scan `~/.claude/` for installed harnesses (opt-in composition).
3. Pick a base pattern from its catalog of 6 (or blend two).
4. Dispatch 3–5 variant-builder subagents in parallel (asks for your OK first).
5. Score variants with a judge subagent against pattern probes.
6. Emit a `generated-skill/` bundle with SKILL.md, rationale, scorecard, and evaluation protocol.

## What's in a generated bundle

- `SKILL.md` — the harness, ready to invoke.
- `agents/*.md` — subagent specs if the pattern uses them.
- `references/harness-rationale.md` — why this pattern.
- `references/scorecard.md` — variant scores (labeled "estimated, not measured").
- `references/experiment-log.md` — variants tried, why champion won.
- `references/evaluation-protocol.md` — template to measure real performance over time.
- `references/compatibility-notes.md` — only if composition strategy ≠ standalone.

## Composition with installed harnesses

When you run AutoHarness, it detects ralph-loop, superpowers, pr-review-toolkit, and other recognized harnesses. You can choose:
- **standalone** (default) — fully self-contained generated skill.
- **compose** — delegate specific phases to installed skills.
- **extend** — wrap or inherit from an installed harness.
- **replace** — domain-specialized alternative to an installed harness.

## Non-goals

- Not a literal API-loop experiment runner. Bundle format supports one, but shipping that is deferred.
- Not a correctness oracle — the scorecard is Claude's estimate; real data comes from running the generated skill.
- Not a universal harness — the catalog is opinionated (6 patterns + a free-form escape hatch).

## License

MIT. See `LICENSE`.

## Contributing

Add new patterns or probes via PR. Probe PRs require a written justification of the failure mode the probe catches.
