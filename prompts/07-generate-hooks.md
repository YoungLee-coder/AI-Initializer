# Phase 7: Generate Hooks — Detailed Instructions

## Purpose
Create automated hooks that enforce formatting and linting on every file edit. These hooks run via Claude's settings.json hook system and optionally via git pre-commit.

## Step 1: Assemble format-on-edit.sh

Use the template at `templates/hooks/format-on-edit-template.sh`. The template contains language-specific snippet placeholders that must be assembled based on detected languages from Phase 0.

**Bash snippet** (insert if Bash detected):
```bash
# Format Bash files
if [[ "$file" == *.sh ]] || [[ "$file" == *.bash ]]; then
  if command -v shfmt &>/dev/null; then
    shfmt -w -i 2 -ci "$file"
  fi
  shellcheck "$file" 2>/dev/null || true
fi
```

**JavaScript/TypeScript snippet** (insert if JS/TS detected):
```bash
# Format JS/TS files
if [[ "$file" == *.js ]] || [[ "$file" == *.ts ]] || [[ "$file" == *.tsx ]] || [[ "$file" == *.jsx ]]; then
  if command -v prettier &>/dev/null; then
    prettier --write "$file"
  fi
  npx eslint --fix "$file" 2>/dev/null || true
fi
```

**Python snippet** (insert if Python detected):
```bash
# Format Python files
if [[ "$file" == *.py ]]; then
  if command -v ruff &>/dev/null; then
    ruff format "$file"
    ruff check --fix "$file"
  elif command -v black &>/dev/null; then
    black "$file"
  fi
fi
```

**Go snippet** (insert if Go detected):
```bash
# Format Go files
if [[ "$file" == *.go ]]; then
  GO_MODULE_PATH="<GO_MODULE_PATH>"  # Fill in from go.mod
  if command -v goimports &>/dev/null; then
    goimports -w "$file"
  fi
  go fmt "$file"
fi
```

**Rust snippet** (insert if Rust detected):
```bash
# Format Rust files
if [[ "$file" == *.rs ]]; then
  rustfmt "$file"
fi
```

## Step 2: Fill in Go Module Path

If Go is detected, read `go.mod` to extract the module path:

```bash
head -1 go.mod  # Example: module github.com/org/project
```

Replace `<GO_MODULE_PATH>` in the Go snippet with the actual module path. This is needed for `goimports` to resolve imports correctly.

## Step 3: Assemble the Script

Combine the template header with only the language snippets that apply to this project. If the project is Bash-only, include only the Bash snippet. If it's Python + JS, include both.

The assembled script should:
- Accept the edited file path as argument: `$1`
- Detect the file extension
- Run only the relevant formatter for that extension
- Handle formatter-not-installed gracefully (skip, not error)
- Exit 0 always — formatting is best-effort, never blocking

Write the assembled script to `.claude/hooks/format-on-edit.sh` and make it executable:

```bash
chmod +x .claude/hooks/format-on-edit.sh
```

## Step 4: Generate .claude/settings.json

Create `.claude/settings.json` with hook configuration that runs format-on-edit.sh after each file edit:

```json
{
  "hooks": {
    "afterFileEdit": [
      {
        "command": ".claude/hooks/format-on-edit.sh \"${file}\"",
        "description": "Auto-format and lint edited files"
      }
    ]
  },
  "permissions": {
    "allow": [
      "Bash(.claude/hooks/format-on-edit.sh)"
    ]
  }
}
```

If `.claude/settings.json` already exists, merge the hooks section into it — do not overwrite existing settings.

## Step 5: Optionally Generate githooks/pre-commit

If the project uses git and has test infrastructure, create a pre-commit hook at `.git/hooks/pre-commit` or `githooks/pre-commit`:

```bash
#!/usr/bin/env bash
set -euo pipefail

# Run format check on all staged files
staged_files=$(git diff --cached --name-only --diff-filter=ACM)

for file in $staged_files; do
  .claude/hooks/format-on-edit.sh "$file"
done

# Run project test suite
make test 2>/dev/null || npm test 2>/dev/null || go test ./... 2>/dev/null || pytest 2>/dev/null
```

Make executable and configure git to use it:

```bash
chmod +x githooks/pre-commit
git config core.hooksPath githooks
```

Only generate this if the user opts in — it's optional and can be disruptive for rapid-commit workflows.

## Step 6: Validate Hooks Work

Test the format-on-edit.sh script manually:

```bash
echo "test" > /tmp/test-file.sh
.claude/hooks/format-on-edit.sh /tmp/test-file.sh
rm /tmp/test-file.sh
```

Verify it exits cleanly with code 0. If any formatter is not installed, verify it skips gracefully without erroring.