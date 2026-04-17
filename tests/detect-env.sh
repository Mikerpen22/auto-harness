#!/usr/bin/env bash
# Tests the environment-detection recognition table.
# Uses a fake ~/.claude/ via the mock-home fixture.
# Verifies that the recognition table in skill/references/environment-detection.md
# mentions every plugin present in the mock.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

MOCK="tests/fixtures/mock-home/.claude"
REF="skill/references/environment-detection.md"

FAIL=0

if [[ ! -d "$MOCK" ]]; then
  echo "FAIL: mock-home fixture missing at $MOCK"
  exit 1
fi

# Every known plugin in the mock must be named in the recognition table.
for plugin in $(ls "$MOCK/plugins"); do
  if [[ "$plugin" == "unknown-plugin" ]]; then
    continue
  fi
  if ! grep -q "$plugin" "$REF"; then
    echo "FAIL: mock plugin '$plugin' not found in $REF recognition table"
    FAIL=1
  fi
done

# The unknown plugin must NOT appear in the recognition table — that's the whole
# point of the "other installed harnesses" fallback category. If it does, the
# table has been expanded without updating this test; reviewer should confirm.
if grep -q "unknown-plugin" "$REF"; then
  echo "FAIL: 'unknown-plugin' appears in recognition table; update the test or remove from mock"
  FAIL=1
fi

if [[ $FAIL -eq 0 ]]; then
  echo "PASS: environment-detection table matches mock-home fixture"
  exit 0
else
  exit 1
fi
