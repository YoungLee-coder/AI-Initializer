#!/usr/bin/env bash
# AI-Initializer Install — Copy skill files into a target project
# Usage: bash install.sh [target-project-path]
# If no path provided, uses current directory

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(dirname "$SCRIPT_DIR")"

# ─── Target Project ───
TARGET="${1:-$(pwd)}"
if [[ ! -d "$TARGET" ]]; then
  printf "Error: Directory does not exist: %s\n" "$TARGET"
  exit 1
fi

cd "$TARGET"

printf "Installing AI-Initializer skill into: %s\n" "$(pwd)"

# ─── Create skill directory ───
SKILL_DIR=".claude/skills/initializer"
mkdir -p "$SKILL_DIR"

# ─── Copy skill files ───
cp "$SKILL_ROOT/SKILL.md" "$SKILL_DIR/SKILL.md"

# Copy templates
mkdir -p "$SKILL_DIR/templates"
cp -r "$SKILL_ROOT/templates/"* "$SKILL_DIR/templates/"

# Copy prompts
mkdir -p "$SKILL_DIR/prompts"
cp -r "$SKILL_ROOT/prompts/"* "$SKILL_DIR/prompts/"

printf "✓ Skill installed to %s\n" "$SKILL_DIR"
printf "\nTo use: type /initializer in Claude Code within this project\n"