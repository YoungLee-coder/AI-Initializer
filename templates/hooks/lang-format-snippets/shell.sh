#!/usr/bin/env bash
# shell.sh — Shell/Bash format snippet for the auto-format hook
#
# Formatter: shfmt
#   -i 4   : indent with 4 spaces
#   -ci    : switch cases indented
#   -sr    : simplify redirects (redirect operators surrounded by spaces)
#   -w     : write result back to file
#
# Install shfmt:
#   go install mvdan.cc/sh/v3/cmd/shfmt@latest
#   # or via brew:
#   brew install shfmt
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_shell()
#   function body, or included via source/eval when assembling a project-specific hook.

format_shell() {
    local file="$1"
    if command -v shfmt &>/dev/null; then
        shfmt -i 4 -ci -sr -w "$file" 2>/dev/null || true
    fi
}