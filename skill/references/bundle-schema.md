# Generated Bundle Schema

What the meta-skill writes to `./generated-skill/` (or the user-specified output path) at Phase 7.

## Required files

```
generated-skill/
├── SKILL.md                        # entry point, valid YAML frontmatter + body
├── references/
│   ├── harness-rationale.md        # ~150-300 words
│   ├── harness-diagram.md          # mermaid flowchart
│   ├── scorecard.md                # 5-dim scores with "estimated, not measured" label
│   ├── experiment-log.md           # variants tried, champion rationale
│   └── evaluation-protocol.md      # user-fillable template
```

### SKILL.md requirements

- YAML frontmatter with `name:` and `description:` fields.
- `description:` starts with "Use when..." (Claude Code convention).
- Body structured as Phase 1 → Phase N for the chosen pattern.

### harness-rationale.md requirements

- Opens with the chosen pattern name and why.
- Lists top 2 failure modes the pattern addresses (pulled from `probes/<pattern>.md`).
- 150–300 words.

### scorecard.md requirements

- Table with rows for each variant (including champion) and columns per rubric dim.
- Aggregate score.
- Explicit "estimated, not measured" disclaimer at the top.

### experiment-log.md requirements

- One section per variant with: mutation set, self-simulation notes, score, outcome (champion / runner-up / rejected), and rationale.
- Mutation-round outcomes logged separately if triggered.

### evaluation-protocol.md requirements

- Template with blank fields for: task, success criterion, token budget, observed token usage, success Y/N, notes.
- Instructions for filling in over multiple runs.

## Optional files

### agents/

Present only if the pattern uses named subagents (three-agent, research-triad, superpowers-workflow). Each agent file has its own YAML frontmatter and instructions.

### compatibility-notes.md

Present only if composition strategy ≠ `standalone`. Content per `composition-strategies.md`:
- `required_skills` list (compose / extend).
- `optional_skills` list with fallback behavior.
- Migration note (replace).
- Extension points (extend).

## Lint

Before writing, the meta-skill verifies the in-memory draft satisfies this schema. On violation, it regenerates once; on second violation, it surfaces the defect to the user rather than shipping broken.
