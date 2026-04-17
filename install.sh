#!/usr/bin/env bash
# AutoHarness install script.
# Symlinks skill/ into ~/.claude/skills/auto-harness so edits in this repo are live.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BASE="${HOME}/.claude/skills"
TARGET="${TARGET_BASE}/auto-harness"
SOURCE="${SCRIPT_DIR}/skill"

if [[ ! -d "$SOURCE" ]]; then
  echo "ERROR: $SOURCE not found. Are you running this from the repo root?"
  exit 1
fi

mkdir -p "$TARGET_BASE"

if [[ -e "$TARGET" || -L "$TARGET" ]]; then
  echo "Existing install at $TARGET. Remove and re-link? [y/N]"
  read -r REPLY
  if [[ "$REPLY" != "y" && "$REPLY" != "Y" ]]; then
    echo "Aborted."
    exit 0
  fi
  rm -rf "$TARGET"
fi

ln -s "$SOURCE" "$TARGET"
echo "Installed: $TARGET -> $SOURCE"
echo "Invoke in Claude Code with: /auto-harness"
