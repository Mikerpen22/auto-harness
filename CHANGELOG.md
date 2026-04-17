# Changelog

## v0.1.0 — 2026-04-16

Initial release.

- Claude Code meta-skill that generates project-specific agent harnesses.
- 6-pattern catalog: three-agent, research-triad, single-with-critic, pipeline, ralph-style-loop, superpowers-workflow.
- Environment detection for installed harnesses (ralph-loop, superpowers, pr-review-toolkit, commit-commands, agent-sdk-dev, netlify-skills).
- Four composition strategies: standalone, compose, extend, replace.
- Parallel variant generation via subagents, judge-scored, optional one-round mutation.
- Bounded token budget: max 9 subagent dispatches per invocation.
- Full generated-skill bundle: SKILL.md + agents/ + references/ (rationale, diagram, scorecard, experiment log, evaluation protocol, optional compatibility notes).
- Six worked examples, one per pattern.
- Structural smoke test + environment-detection test with mock fixture.
