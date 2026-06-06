#!/usr/bin/env bash
# AI-Initializer CLI — Initialize AI configuration for any project
# Usage: bash init.sh [project-path]
# If no path provided, uses current directory

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(dirname "$SCRIPT_DIR")/templates"

# ─── Colors ───
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()  { printf "${BLUE}ℹ ${NC}%s\n" "$1"; }
ok()    { printf "${GREEN}✓${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}⚠${NC} %s\n" "$1"; }
ask()   { printf "${CYAN}?${NC} %s " "$1"; }

# ─── Target Project ───
TARGET="${1:-$(pwd)}"
if [[ ! -d "$TARGET" ]]; then
  printf "${RED}Error: Directory does not exist: %s${NC}\n" "$TARGET"
  exit 1
fi

cd "$TARGET"
PROJECT_NAME="$(basename "$(pwd)")"

printf "\n${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
printf "${BOLD}  AI-Initializer — Project AI Configuration Scaffold${NC}\n"
printf "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n\n"

info "Project: $PROJECT_NAME"
info "Path: $(pwd)"

# ─── Phase 0: Detect Project Language ───
detect_language() {
  local lang=""
  # Shell/Bash
  if ls *.sh bin/*.sh lib/**/*.sh 2>/dev/null | head -1 | grep -q .; then lang="shell"
  # Go
  elif [[ -f go.mod ]]; then lang="go"
  # JS/TS/Node
  elif [[ -f package.json ]]; then
    if grep -q '"typescript"' package.json 2>/dev/null || ls *.ts tsconfig.json 2>/dev/null | head -1 | grep -q .; then lang="typescript"
    else lang="javascript"
    fi
  # Python
  elif [[ -f requirements.txt ]] || [[ -f pyproject.toml ]] || [[ -f setup.py ]] || [[ -f Pipfile ]]; then lang="python"
  # Rust
  elif [[ -f Cargo.toml ]]; then lang="rust"
  # Java
  elif [[ -f pom.xml ]] || [[ -f build.gradle ]] || [[ -f build.gradle.kts ]]; then lang="java"
  fi
  echo "$lang"
}

LANG_TYPE="$(detect_language)"
if [[ -z "$LANG_TYPE" ]]; then
  ask "Could not auto-detect project language. Please specify (shell/go/javascript/typescript/python/rust/java): "
  read -r LANG_TYPE
fi
ok "Language detected: $LANG_TYPE"

# ─── Phase 1: Interactive Configuration ───
printf "\n${BOLD}── Configuration ───${NC}\n\n"

# AI Tools
ask "Which AI tools to cover? (comma-separated: claude,cursor,windsurf,cline,codex,gemini) [claude]: "
read -r AI_TOOLS
AI_TOOLS="${AI_TOOLS:-claude}"
ok "AI tools: $AI_TOOLS"

# Sub-agents
DEFAULT_AGENTS="code-quality-reviewer"
if [[ "$LANG_TYPE" == "shell" ]]; then DEFAULT_AGENTS="safety-reviewer,portability-reviewer,code-quality-reviewer"
elif [[ "$LANG_TYPE" == "javascript" || "$LANG_TYPE" == "typescript" ]]; then DEFAULT_AGENTS="security-reviewer,portability-reviewer,code-quality-reviewer"
elif [[ "$LANG_TYPE" == "python" ]]; then DEFAULT_AGENTS="security-reviewer,code-quality-reviewer,test-reviewer"
elif [[ "$LANG_TYPE" == "go" ]]; then DEFAULT_AGENTS="code-quality-reviewer,test-reviewer"
fi

ask "Which sub-agents? (comma-separated) [$DEFAULT_AGENTS]: "
read -r SUB_AGENTS
SUB_AGENTS="${SUB_AGENTS:-$DEFAULT_AGENTS}"
ok "Sub-agents: $SUB_AGENTS"

# Safety contracts
ask "Enable safety contracts? (yes/no/auto) [auto]: "
read -r SAFETY_CONTRACTS
SAFETY_CONTRACTS="${SAFETY_CONTRACTS:-auto}"
ok "Safety contracts: $SAFETY_CONTRACTS"

# CLAUDE.md link type
ask "CLAUDE.md type? (symlink/copy) [symlink]: "
read -r CLAUDE_LINK
CLAUDE_LINK="${CLAUDE_LINK:-symlink}"
ok "CLAUDE.md: $CLAUDE_LINK"

# ─── Phase 2: Create Directory Structure ───
printf "\n${BOLD}── Creating directories ───${NC}\n\n"

mkdir -p .claude/agents
mkdir -p .claude/hooks
mkdir -p .claude/skills/update-config

ok ".claude/ directory structure created"

# ─── Phase 3: Generate Core Files ───
printf "\n${BOLD}── Generating core files ───${NC}\n\n"

# AGENTS.md
if [[ -f AGENTS.md ]]; then
  warn "AGENTS.md already exists — backing up"
  mkdir -p .scaffold-backup
  mv AGENTS.md ".scaffold-backup/AGENTS.md.$(date +%Y-%m-%d).bak"
fi

# Generate AGENTS.md from template with variable substitution
sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    -e "s/{{LANGUAGE}}/$LANG_TYPE/g" \
    "$TEMPLATE_DIR/AGENTS.md" > AGENTS.md
ok "AGENTS.md generated"

# CLAUDE.md
if [[ "$CLAUDE_LINK" == "symlink" ]]; then
  ln -sf AGENTS.md CLAUDE.md
  ok "CLAUDE.md → symlink to AGENTS.md"
else
  cp AGENTS.md CLAUDE.md
  ok "CLAUDE.md → copy of AGENTS.md"
fi

# settings.json
sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    "$TEMPLATE_DIR/settings.json" > .claude/settings.json
ok ".claude/settings.json generated"

# ─── Phase 4: Generate Sub-Agents ───
printf "\n${BOLD}── Generating sub-agents ───${NC}\n\n"

IFS=',' read -ra AGENT_LIST <<< "$SUB_AGENTS"
for agent in "${AGENT_LIST[@]}"; do
  agent_trimmed="$(echo "$agent" | xargs)"
  template_file="$TEMPLATE_DIR/agents/${agent_trimmed}.md"
  if [[ -f "$template_file" ]]; then
    sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
        -e "s/{{LANGUAGE}}/$LANG_TYPE/g" \
        "$template_file" > ".claude/agents/${agent_trimmed}.md"
    ok "Sub-agent: ${agent_trimmed}"
  else
    warn "Template not found for: ${agent_trimmed} — skipping"
  fi
done

# ─── Phase 5: Generate Hooks ───
printf "\n${BOLD}── Generating hooks ───${NC}\n\n"

cp "$TEMPLATE_DIR/hooks/format-on-edit.sh" .claude/hooks/format-on-edit.sh
chmod +x .claude/hooks/format-on-edit.sh
ok ".claude/hooks/format-on-edit.sh"

# ─── Phase 6: Generate update-config Skill ───
printf "\n${BOLD}── Generating skills ───${NC}\n\n"

sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    "$TEMPLATE_DIR/skills/update-config/SKILL.md" > .claude/skills/update-config/SKILL.md
ok ".claude/skills/update-config/SKILL.md"

# ─── Phase 7: Generate Safety Contracts (if enabled) ───
printf "\n${BOLD}── Safety contracts ───${NC}\n\n"

NEED_CONTRACTS=false
if [[ "$SAFETY_CONTRACTS" == "yes" ]]; then NEED_CONTRACTS=true
elif [[ "$SAFETY_CONTRACTS" == "auto" ]]; then
  # Auto-detect: check for destructive operations
  if grep -rq "rm -rf\|os\.remove\|fs\.unlink\|DROP TABLE\|sudo\|setuid\|exec.*root" . --include="*.sh" --include="*.py" --include="*.js" --include="*.go" --include="*.rs" 2>/dev/null; then
    NEED_CONTRACTS=true
    info "Auto-detected destructive operations — enabling safety contracts"
  fi
fi

if [[ "$NEED_CONTRACTS" == true ]]; then
  # Add safety contract references to AGENTS.md
  echo "" >> AGENTS.md
  echo "## Safety Contracts" >> AGENTS.md
  echo "" >> AGENTS.md
  echo "See \`templates/safety-contracts/\` for detailed contract definitions." >> AGENTS.md
  ok "Safety contracts enabled"
else
  info "Safety contracts not needed for this project"
fi

# ─── Phase 8: Generate Cross-Tool Configs ───
printf "\n${BOLD}── Cross-tool configs ───${NC}\n\n"

IFS=',' read -ra TOOL_LIST <<< "$AI_TOOLS"
for tool in "${TOOL_LIST[@]}"; do
  tool_trimmed="$(echo "$tool" | xargs)"
  case "$tool_trimmed" in
    cursor)
      mkdir -p .cursor/rules
      for mdc in "$TEMPLATE_DIR/cross-tool/cursor/"*.mdc; do
        [[ -f "$mdc" ]] && sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" -e "s/{{LANGUAGE}}/$LANG_TYPE/g" "$mdc" > ".cursor/rules/$(basename "$mdc")"
      done
      ok "Cursor rules generated"
      ;;
    windsurf)
      sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" -e "s/{{LANGUAGE}}/$LANG_TYPE/g" \
          "$TEMPLATE_DIR/cross-tool/windsurf/windsurfrules.md" > .windsurfrules
      ok ".windsurfrules generated"
      ;;
    cline)
      sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" -e "s/{{LANGUAGE}}/$LANG_TYPE/g" \
          "$TEMPLATE_DIR/cross-tool/cline/clinerules.md" > .clinerules
      ok ".clinerules generated"
      ;;
    codex)
      info "Codex reads AGENTS.md directly — no additional config needed"
      ;;
    gemini)
      sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" -e "s/{{LANGUAGE}}/$LANG_TYPE/g" \
          "$TEMPLATE_DIR/cross-tool/gemini/GEMINI.md" > GEMINI.md
      ok "GEMINI.md generated"
      ;;
    claude)
      info "Claude Code — AGENTS.md + .claude/ already configured"
      ;;
    *)
      warn "Unknown tool: $tool_trimmed — skipping"
      ;;
  esac
done

# ─── Phase 9: Clean Up Old AI Configs ───
printf "\n${BOLD}── Cleaning up old configs ───${NC}\n\n"

BACKUP_DIR=".scaffold-backup"
mkdir -p "$BACKUP_DIR"

for old_file in .cursorrules WINDSURF.md; do
  if [[ -f "$old_file" ]]; then
    mv "$old_file" "${BACKUP_DIR}/${old_file}.$(date +%Y-%m-%d).bak"
    ok "Moved $old_file → ${BACKUP_DIR}/"
  fi
done

# ─── Final Summary ───
printf "\n${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
printf "${BOLD}  ✓ Initialization Complete!${NC}\n"
printf "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n\n"

printf "Generated files:\n"
printf "  • AGENTS.md\n"
printf "  • CLAUDE.md (%s)\n" "$CLAUDE_LINK"
printf "  • .claude/settings.json\n"
printf "  • .claude/hooks/format-on-edit.sh\n"
printf "  • .claude/skills/update-config/SKILL.md\n"
for agent in "${AGENT_LIST[@]}"; do
  printf "  • .claude/agents/%s.md\n" "$(echo "$agent" | xargs)"
done
for tool in "${TOOL_LIST[@]}"; do
  tool_trimmed="$(echo "$tool" | xargs)"
  case "$tool_trimmed" in
    cursor) printf "  • .cursor/rules/*.mdc\n" ;;
    windsurf) printf "  • .windsurfrules\n" ;;
    cline) printf "  • .clinerules\n" ;;
    gemini) printf "  • GEMINI.md\n" ;;
  esac
done

printf "\n${YELLOW}⚠ Note: The CLI version creates basic templates with variable substitution.${NC}\n"
printf "${YELLOW}  For intelligent, project-specific content, use the Claude Code skill:${NC}\n"
printf "${CYAN}  /initializer${NC}\n\n"

printf "Next steps:\n"
printf "  1. Review AGENTS.md and fill in project-specific details\n"
printf "  2. Run your test suite to verify the setup works\n"
printf "  3. Commit the generated configuration files\n"
printf "  4. Use /update-config after significant project changes\n\n"