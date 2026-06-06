#!/usr/bin/env bash
# js-ts.sh — JavaScript/TypeScript format snippet for the auto-format hook
#
# Formatter: prettier
#   --write  : write formatted result back to file
#
# Supported extensions: .js, .mjs, .jsx, .ts, .tsx
#
# Install prettier:
#   npm install -g prettier
#   # or as a project dev dependency:
#   npm install --save-dev prettier
#
# Configuration:
#   Prettier reads .prettierrc / .prettierrc.js / prettier.config.js from
#   the project root automatically. No extra env vars needed in the hook.
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_js_ts()
#   function body, or included via source/eval when assembling a project-specific hook.

format_js_ts() {
    local file="$1"
    if command -v prettier &>/dev/null; then
        prettier --write "$file" 2>/dev/null || true
    fi
}