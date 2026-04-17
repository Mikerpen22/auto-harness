#!/usr/bin/env bash
# Structural smoke test for auto-harness.
# Adds checks incrementally as tasks complete.
set -euo pipefail

FAIL=0
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

assert_file() {
  if [[ ! -f "$1" ]]; then
    echo "FAIL: missing file $1"
    FAIL=1
  fi
}

assert_contains() {
  # $1 = file, $2 = grep pattern, $3 = description
  if ! grep -q "$2" "$1" 2>/dev/null; then
    echo "FAIL: $1 missing '$3'"
    FAIL=1
  fi
}

echo "=== Scaffolding checks ==="
assert_file LICENSE
assert_file skill/SKILL.md
assert_contains LICENSE "MIT License" "MIT License header"

echo "=== Pattern catalog ==="
assert_file skill/references/patterns.md
for p in three-agent research-triad single-with-critic pipeline ralph-style-loop superpowers-workflow; do
  assert_contains skill/references/patterns.md "## $p" "pattern $p entry"
done
assert_contains skill/references/patterns.md "## Free-form" "free-form escape hatch"

echo "=== Pattern routing ==="
assert_file skill/references/pattern-routing.md
assert_contains skill/references/pattern-routing.md "## Decision signals" "routing signals"
assert_contains skill/references/pattern-routing.md "## Blending" "blending rules"

echo "=== Probes: three-agent & single-with-critic ==="
for probe in three-agent single-with-critic; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done

echo "=== Probes: research-triad & pipeline ==="
for probe in research-triad pipeline; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done

echo "=== Probes: ralph-style-loop & superpowers-workflow ==="
for probe in ralph-style-loop superpowers-workflow; do
  assert_file "skill/references/probes/$probe.md"
  assert_contains "skill/references/probes/$probe.md" "## Probe 1" "probe 1 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 2" "probe 2 header"
  assert_contains "skill/references/probes/$probe.md" "## Probe 3" "probe 3 header"
done

echo "=== Variant mutations ==="
assert_file skill/references/variant-mutations.md
for knob in "Evaluator strictness" "Context compaction" "Tool surface" "Memory injection" "Error recovery" "Sub-step granularity"; do
  assert_contains skill/references/variant-mutations.md "$knob" "knob: $knob"
done

echo "=== Rubric ==="
assert_file skill/references/rubric.md
for dim in "Capability fit" "Robustness" "Cost profile" "Recovery" "Eval strictness"; do
  assert_contains skill/references/rubric.md "$dim" "rubric dim: $dim"
done

echo "=== Environment detection ==="
assert_file skill/references/environment-detection.md
assert_contains skill/references/environment-detection.md "## Inspection sources" "inspection sources"
assert_contains skill/references/environment-detection.md "## Recognition table" "recognition table"
assert_contains skill/references/environment-detection.md "ralph-loop" "ralph-loop entry"
assert_contains skill/references/environment-detection.md "superpowers" "superpowers entry"

echo "=== Composition strategies ==="
assert_file skill/references/composition-strategies.md
for strat in "standalone" "compose" "extend" "replace"; do
  assert_contains skill/references/composition-strategies.md "## $strat" "strategy: $strat"
done

echo "=== Bundle schema ==="
assert_file skill/references/bundle-schema.md
assert_contains skill/references/bundle-schema.md "## Required files" "required files section"
assert_contains skill/references/bundle-schema.md "## Optional files" "optional files section"
assert_contains skill/references/bundle-schema.md "SKILL.md" "SKILL.md requirement"
assert_contains skill/references/bundle-schema.md "scorecard.md" "scorecard requirement"

echo "=== Judge instructions ==="
assert_file skill/references/judge-instructions.md
assert_contains skill/references/judge-instructions.md "## Scoring workflow" "scoring workflow"
assert_contains skill/references/judge-instructions.md "## Output format" "output format"

echo "=== Variant-builder agent ==="
assert_file skill/agents/variant-builder.md
assert_contains skill/agents/variant-builder.md "## Inputs" "inputs section"
assert_contains skill/agents/variant-builder.md "## Output" "output section"
assert_contains skill/agents/variant-builder.md "1500" "token cap"

echo "=== Judge agent ==="
assert_file skill/agents/judge.md
assert_contains skill/agents/judge.md "## Task" "task section"
assert_contains skill/agents/judge.md "judge-instructions.md" "reference to judge-instructions"

echo "=== Meta-skill SKILL.md: phases 1-2 ==="
assert_file skill/SKILL.md
assert_contains skill/SKILL.md "^---$" "YAML frontmatter"
assert_contains skill/SKILL.md "^name: auto-harness" "frontmatter name"
assert_contains skill/SKILL.md "## Phase 1: Intake" "Phase 1 header"
assert_contains skill/SKILL.md "## Phase 1.5: Environment recon" "Phase 1.5 header"
assert_contains skill/SKILL.md "## Phase 2: Route" "Phase 2 header"

echo "=== Meta-skill SKILL.md: phases 3-5 ==="
assert_contains skill/SKILL.md "## Phase 3: Parallel variant generation" "Phase 3 header"
assert_contains skill/SKILL.md "## Phase 4: Judge scoring" "Phase 4 header"
assert_contains skill/SKILL.md "## Phase 5: Optional mutation round" "Phase 5 header"
assert_contains skill/SKILL.md "Confirm budget with user" "budget confirmation"

echo "=== Meta-skill SKILL.md: phases 6-7 + safety ==="
assert_contains skill/SKILL.md "## Phase 6: Synthesize champion" "Phase 6 header"
assert_contains skill/SKILL.md "## Phase 7: Emit bundle" "Phase 7 header"
assert_contains skill/SKILL.md "## Safety & Cancellation" "safety section"
assert_contains skill/SKILL.md "generated-skill" "output directory mention"

echo "=== Install + README ==="
assert_file install.sh
assert_file README.md
assert_contains install.sh "ln -s" "symlink command"
assert_contains README.md "# AutoHarness" "README title"
assert_contains README.md "## Install" "install section"
assert_contains README.md "## 60-second demo" "demo section"

echo "=== Example: three-agent-coding ==="
assert_file examples/README.md
assert_file examples/three-agent-coding/SKILL.md
assert_file examples/three-agent-coding/agents/planner.md
assert_file examples/three-agent-coding/agents/generator.md
assert_file examples/three-agent-coding/agents/evaluator.md
assert_file examples/three-agent-coding/references/harness-rationale.md
assert_file examples/three-agent-coding/references/harness-diagram.md
assert_file examples/three-agent-coding/references/scorecard.md
assert_file examples/three-agent-coding/references/experiment-log.md
assert_file examples/three-agent-coding/references/evaluation-protocol.md
assert_contains examples/three-agent-coding/references/scorecard.md "estimated, not measured" "scorecard disclaimer"

echo "=== Examples: research-triad & single-with-critic ==="
for ex in research-triad-analyst single-with-critic-utility; do
  assert_file "examples/$ex/SKILL.md"
  assert_file "examples/$ex/references/harness-rationale.md"
  assert_file "examples/$ex/references/scorecard.md"
  assert_contains "examples/$ex/references/scorecard.md" "estimated, not measured" "disclaimer in $ex"
done

echo "=== Examples: pipeline, ralph-style, superpowers-workflow ==="
for ex in pipeline-etl ralph-style-autonomous superpowers-workflow-feature; do
  assert_file "examples/$ex/SKILL.md"
  assert_file "examples/$ex/references/harness-rationale.md"
  assert_file "examples/$ex/references/scorecard.md"
done
assert_file examples/ralph-style-autonomous/references/compatibility-notes.md
assert_file examples/superpowers-workflow-feature/references/compatibility-notes.md
assert_contains examples/ralph-style-autonomous/references/compatibility-notes.md "ralph-loop" "ralph-loop dependency"
assert_contains examples/superpowers-workflow-feature/references/compatibility-notes.md "superpowers" "superpowers dependency"

echo "=== Environment detection test ==="
assert_file tests/detect-env.sh
assert_file tests/fixtures/mock-home/.claude/plugins/ralph-loop/.placeholder
assert_file tests/fixtures/mock-home/.claude/plugins/superpowers/.placeholder

echo "=== Release ==="
assert_file CHANGELOG.md
assert_contains CHANGELOG.md "v0.1.0" "v0.1.0 release entry"

if [[ $FAIL -eq 0 ]]; then
  echo "PASS"
  exit 0
else
  echo "FAILED"
  exit 1
fi
