#!/usr/bin/env bash
# rust.sh — Rust format snippet for the auto-format hook
#
# Formatter: rustfmt
#   rustfmt <file>  : official Rust formatter (ships with rustup)
#
# Install rustfmt:
#   rustup component add rustfmt
#   # (usually included by default with rustup)
#
# Configuration:
#   rustfmt reads rustfmt.toml or .rustfmt.toml from the project root.
#   Common settings: max_width, tab_spaces, hard_tabs, edition, etc.
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_rust()
#   function body, or included via source/eval when assembling a project-specific hook.

format_rust() {
    local file="$1"
    if command -v rustfmt &>/dev/null; then
        rustfmt "$file" 2>/dev/null || true
    fi
}