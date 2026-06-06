#!/usr/bin/env bash
# format-on-edit.sh — Auto-format hook for Claude Code
#
# This script is designed to be used as a Claude Code hook (PostToolUse or similar).
# It reads the file path from Claude Code's hook JSON payload, detects the language
# by extension, and runs the appropriate formatter.
#
# Key design principles:
#   - Always exits 0: never blocks edits regardless of formatter outcome
#   - Silently skips if the formatter tool is not installed
#   - Supports multiple languages with primary and fallback formatters
#
# Installation:
#   Add to .claude/settings.json hooks:
#     "hooks": {
#       "PostToolUse": [{
#         "matcher": "Write|Edit",
#         "hooks": [{ "type": "command", "command": "bash templates/hooks/format-on-edit.sh" }]
#       }]
#     }
#
# Language snippet files in lang-format-snippets/ can be assembled into
# project-specific format hooks based on the languages used.

set -euo pipefail

# ─── Extract file path from Claude Code hook JSON payload ────────────────────
# Claude Code sends hook input as JSON on stdin or via $CLAUDE_HOOK_INPUT.
# The payload structure varies by hook type; we look for file paths in common fields.

file=""
if [[ -n "${CLAUDE_HOOK_INPUT:-}" ]]; then
    file="$(echo "$CLAUDE_HOOK_INPUT" | jq -r '.tool_input.file_path // .file_path // .path // empty' 2>/dev/null || true)"
elif [[ -n "${CLAUDE_FILE_PATH:-}" ]]; then
    file="$CLAUDE_FILE_PATH"
else
    # Read from stdin if available (Claude Code may pipe JSON on stdin)
    stdin_data="$(cat 2>/dev/null || true)"
    if [[ -n "$stdin_data" ]]; then
        file="$(echo "$stdin_data" | jq -r '.tool_input.file_path // .file_path // .path // empty' 2>/dev/null || true)"
    fi
fi

# Strip any surrounding quotes that jq might leave
file="${file#\"}"
file="${file%\"}"

# If no file was found, exit gracefully
if [[ -z "$file" || ! -f "$file" ]]; then
    exit 0
fi

# ─── Detect file type by extension ──────────────────────────────────────────

ext="${file##*.}"
ext="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"

# ─── Formatter dispatch ─────────────────────────────────────────────────────

format_shell() {
    local file="$1"
    if command -v shfmt &>/dev/null; then
        shfmt -i 4 -ci -sr -w "$file" 2>/dev/null || true
    fi
}

format_go() {
    local file="$1"
    # Primary: goimports (requires MODULE_PATH to be set per-project)
    if command -v goimports &>/dev/null; then
        local module_path="${GOIMPORTS_LOCAL_MODULE:-}"
        if [[ -n "$module_path" ]]; then
            goimports -w -local "$module_path" "$file" 2>/dev/null || true
        else
            goimports -w "$file" 2>/dev/null || true
        fi
    elif command -v gofmt &>/dev/null; then
        # Fallback: gofmt (always available with Go installation)
        gofmt -w "$file" 2>/dev/null || true
    fi
}

format_js_ts() {
    local file="$1"
    if command -v prettier &>/dev/null; then
        prettier --write "$file" 2>/dev/null || true
    fi
}

format_python() {
    local file="$1"
    # Primary: ruff (fast, modern Python formatter)
    if command -v ruff &>/dev/null; then
        ruff format "$file" 2>/dev/null || true
    elif command -v black &>/dev/null; then
        # Fallback: black (widely adopted standard)
        black "$file" 2>/dev/null || true
    fi
}

format_rust() {
    local file="$1"
    if command -v rustfmt &>/dev/null; then
        rustfmt "$file" 2>/dev/null || true
    fi
}

format_java() {
    local file="$1"
    if command -v google-java-format &>/dev/null; then
        google-java-format --replace "$file" 2>/dev/null || true
    fi
}

# ─── Extension-to-formatter mapping ─────────────────────────────────────────

case "$ext" in
    sh|bash)
        format_shell "$file"
        ;;
    go)
        format_go "$file"
        ;;
    js|mjs|jsx|ts|tsx)
        format_js_ts "$file"
        ;;
    py)
        format_python "$file"
        ;;
    rs)
        format_rust "$file"
        ;;
    java)
        format_java "$file"
        ;;
    *)
        # No formatter configured for this extension — skip silently
        ;;
esac

# Always exit 0 — formatters are advisory, never blocking
exit 0