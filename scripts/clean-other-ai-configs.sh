#!/usr/bin/env bash
# Clean Other AI Configs — Move scattered AI config files to .scaffold-backup/
# Usage: bash clean-other-ai-configs.sh [target-project-path]
# Ensures AGENTS.md is the single source of truth by consolidating configs

set -euo pipefail

# ─── Target Project ───
TARGET="${1:-$(pwd)}"
if [[ ! -d "$TARGET" ]]; then
  printf "Error: Directory does not exist: %s\n" "$TARGET"
  exit 1
fi

cd "$TARGET"

# ─── Colors ───
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

ok()   { printf "${GREEN}✓${NC} %s\n" "$1"; }
warn() { printf "${YELLOW}⚠${NC} %s\n" "$1"; }
info() { printf "${CYAN}ℹ${NC} %s\n" "$1"; }

# ─── Files to clean up ───
# These are "legacy" or "scattered" AI config files that should be
# consolidated into the AGENTS.md + .claude/ system

CLEANUP_FILES=(
  ".cursorrules"        # Legacy Cursor config (single file, now .cursor/rules/)
  "WINDSURF.md"         # Windsurf config (now .windsurfrules)
  ".windsurfrules"      # Windsurf rules (already handled by cross-tool translation)
  ".clinerules"         # Cline rules (already handled by cross-tool translation)
  "GEMINI.md"           # Gemini instructions (already handled by cross-tool translation)
  ".cursorrules"        # Cursor legacy (may exist at root)
)

# ─── Create backup directory ───
BACKUP_DIR=".scaffold-backup"
mkdir -p "$BACKUP_DIR"

DATE_SUFFIX="$(date +%Y-%m-%d)"

moved=0
skipped=0

for file in "${CLEANUP_FILES[@]}"; do
  if [[ -f "$file" ]]; then
    backup_name="${file}.${DATE_SUFFIX}.bak"
    # Handle duplicate backup names
    if [[ -f "${BACKUP_DIR}/${backup_name}" ]]; then
      backup_name="${file}.${DATE_SUFFIX}.${RANDOM}.bak"
    fi
    mv "$file" "${BACKUP_DIR}/${backup_name}"
    ok "Moved $file → ${BACKUP_DIR}/${backup_name}"
    moved=$((moved + 1))
  fi
done

# ─── Handle .cursor/rules/ that duplicates AGENTS.md ───
if [[ -d ".cursor/rules" ]]; then
  for mdc in .cursor/rules/*.mdc; do
    [[ -f "$mdc" ]] || continue
    # Check if the file content is essentially the same as AGENTS.md sections
    if grep -q "AGENTS.md" "$mdc" 2>/dev/null; then
      info "Keeping $mdc — it references AGENTS.md as source"
    else
      backup_name="$(basename "$mdc").${DATE_SUFFIX}.bak"
      mv "$mdc" "${BACKUP_DIR}/${backup_name}"
      warn "Moved $mdc → ${BACKUP_DIR}/${backup_name} — content not referencing AGENTS.md"
      moved=$((moved + 1))
    fi
  done
fi

# ─── Summary ───
printf "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
printf "Cleanup complete:\n"
printf "  Files moved: %d\n" "$moved"
printf "  Backup directory: %s\n" "$BACKUP_DIR"
printf "\nAGENTS.md is now the single source of truth.\n"
printf "Cross-tool configs (Cursor, Windsurf, Cline, Gemini)\n"
printf "are generated from AGENTS.md via /initializer or /update-config.\n"
printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n"