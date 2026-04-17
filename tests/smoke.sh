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

if [[ $FAIL -eq 0 ]]; then
  echo "PASS"
  exit 0
else
  echo "FAILED"
  exit 1
fi
