# Phase 0: Project Analysis — Detailed Instructions

## Purpose
Build a complete understanding of the project before generating any configuration. All downstream phases depend on accurate analysis.

## Step 1: Detect Language(s)

Scan the project root and subdirectories for:

- **File extensions**: Count occurrences of `.js`, `.ts`, `.tsx`, `.jsx`, `.py`, `.go`, `.rs`, `.rb`, `.java`, `.sh`, `.bash`
- **Lock files**: `package-lock.json` / `yarn.lock` / `pnpm-lock.yaml` → Node; `poetry.lock` / `Pipfile.lock` → Python; `go.sum` → Go; `Cargo.lock` → Rust
- **Build files**: `package.json`, `go.mod`, `requirements.txt`, `pyproject.toml`, `Cargo.toml`, `Gemfile`, `pom.xml`, `build.gradle`
- **Shebangs**: `#!/usr/bin/env node`, `#!/usr/bin/env python3`, `#!/usr/bin/env bash`

Record primary language and any secondary languages. A project with `package.json` and `scripts/` containing `.sh` files is Node-primary with Bash-secondary.

## Step 2: Detect Framework

Map config files to frameworks:

| Config File | Framework |
|---|---|
| `package.json` + `next` dependency | Next.js |
| `package.json` + `nuxt` dependency | Nuxt |
| `package.json` + `react` dependency | React |
| `package.json` + `vue` dependency | Vue |
| `go.mod` + `gin` or `echo` import | Go web framework |
| `requirements.txt` / `pyproject.toml` + `django` | Django |
| `requirements.txt` / `pyproject.toml` + `fastapi` | FastAPI |
| `Cargo.toml` + `actix` or `axum` dependency | Rust web framework |

Check `package.json` dependencies, `go.mod` imports, and `pyproject.toml` dependencies to identify framework precisely.

## Step 3: Detect Test Infrastructure

Search for:

- **Test directories**: `test/`, `tests/`, `spec/`, `__tests__/`, `testdata/`
- **Test config files**: `jest.config.*`, `vitest.config.*`, `pytest.ini`, `setup.cfg`, `.bats`, `*_test.go` patterns
- **Test runner commands**: In `package.json` scripts (`"test": "jest"`), Makefile (`test:` target), `just` recipes
- **CI test commands**: `.github/workflows/*.yml`, `.gitlab-ci.yml`, `Makefile` test targets

## Step 4: Detect Formatting Tools

Check for:

- **DevDependencies in `package.json`**: `prettier`, `eslint`, `tslint`, `stylelint`
- **Config files**: `.prettierrc*`, `.eslintrc*`, `pyproject.toml` (ruff/black/isort), `.rubocop.yml`, `golangci-lint` config
- **Editor config**: `.editorconfig`
- **Formatter binaries**: `gofmt`, `rustfmt`, `black`, `ruff`

## Step 5: Scan for Existing AI Configs

Search the project root and all subdirectories for:

- `CLAUDE.md`
- `AGENTS.md`
- `.cursorrules`
- `.windsurfrules`
- `.clinerules`
- `GEMINI.md`
- `WINDSURF.md`
- `.cursor/rules/*.mdc`

If found, record their paths and approximate sizes. Do NOT overwrite yet — Phase 10 handles cleanup.

## Step 6: Analyze Directory Structure

Run `find . -maxdepth 3 -type d | head -50` to map the project layout. Identify:

- **Entry points**: `main.go`, `index.ts`, `app.py`, `src/index.js`
- **Core libraries**: `lib/`, `internal/`, `core/`, `pkg/`
- **Configuration**: `config/`, `configs/`, `.env*`
- **Scripts**: `scripts/`, `bin/`
- **Documentation**: `docs/`, `README.md`

## Step 7: Assess Safety

Search for destructive operations across all source files:

```bash
grep -rn "rm -rf\|os\.remove\|fs\.unlink\|fs\.rm\|DROP TABLE\|sudo\|setuid\|chmod 777\|exec\s*\$\|eval\s*\$\|subprocess\.call.*shell=True" --include="*.sh" --include="*.py" --include="*.js" --include="*.ts" --include="*.go" --include="*.rs"
```

If any matches found, flag the project as **safety-critical** and record the specific files and patterns. This determines whether Phase 5 (Safety Contracts) runs.

## Step 8: Check Git History

Run:

```bash
git log --oneline -20
git log --grep="revert" --oneline -10
git log --grep="fix" --oneline -10
git log --grep="hotfix" --oneline -5
```

Record patterns: frequent revert commits suggest fragile areas; repeated "fix" commits identify hotspots.

## Output Format

Produce a structured analysis object containing:

- `languages`: primary + secondary with evidence
- `framework`: name + evidence
- `test_infrastructure`: runner, config, commands
- `formatting_tools`: list with config paths
- `existing_ai_configs`: list of found files with paths
- `directory_structure`: key dirs with role descriptions
- `safety_status`: "safe" or "critical" with evidence list
- `git_patterns`: reverted commits, common change areas

Pass this analysis to all subsequent phases.