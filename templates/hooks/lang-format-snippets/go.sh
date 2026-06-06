#!/usr/bin/env bash
# go.sh — Go format snippet for the auto-format hook
#
# Primary formatter: goimports
#   -w                : write result back to file
#   -local <module>   : group imports by local module prefix
#
# Fallback formatter: gofmt
#   -w                : write result back to file (stdlib, always available)
#
# Install goimports:
#   go install golang.org/x/tools/cmd/goimports@latest
#
# Configuration:
#   Set GOIMPORTS_LOCAL_MODULE in the hook environment or project settings
#   to enable import grouping. Example for a module "github.com/myorg/myapp":
#     GOIMPORTS_LOCAL_MODULE="github.com/myorg/myapp"
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_go()
#   function body, or included via source/eval when assembling a project-specific hook.
#   Replace {{MODULE_PATH}} with the actual Go module path when assembling.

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