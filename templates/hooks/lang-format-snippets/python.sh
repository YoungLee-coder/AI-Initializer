#!/usr/bin/env bash
# python.sh — Python format snippet for the auto-format hook
#
# Primary formatter: ruff
#   ruff format <file>  : fast, modern Python formatter (Rust-based)
#
# Fallback formatter: black
#   black <file>        : widely adopted standard Python formatter
#
# Install ruff:
#   pip install ruff
#   # or via brew:
#   brew install ruff
#
# Install black (fallback):
#   pip install black
#
# Configuration:
#   ruff reads pyproject.toml [tool.ruff.format] settings automatically.
#   black reads pyproject.toml [tool.black] settings automatically.
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_python()
#   function body, or included via source/eval when assembling a project-specific hook.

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