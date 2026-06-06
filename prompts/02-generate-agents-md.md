# Phase 2: Generate AGENTS.md — Detailed Instructions

## Purpose
Create the project's central AI configuration file. AGENTS.md is the single source of truth that all AI tools and sub-agents reference. Use the template at `templates/agents-md-template.md`.

## Step 1: Project Description

Write a concise 2-3 sentence description covering:
- What the project does (functionality)
- Primary language and framework
- Safety priority if applicable (from Phase 0 analysis)

Example: "File cleanup CLI tool in Bash. Deletes stale files from temp directories with safety contracts preventing accidental data loss. Safety-critical project."

Avoid marketing language. Be precise about what the system does.

## Step 2: Repository Map

Generate from the directory listing from Phase 0. For each significant directory, write a one-line role description:

```
src/        → Core application logic
lib/        → Shared utility libraries
test/       → Test suites and test data
scripts/    → Build and deployment scripts
config/     → Configuration files
docs/       → Project documentation
```

Only include directories that contain meaningful code. Skip `node_modules/`, `.git/`, `dist/`, `build/`, and other generated directories.

## Step 3: Commands Section

Extract available commands from:

- **package.json scripts**: `npm run <script>` or `pnpm <script>`
- **Makefile targets**: `make <target>`
- **just recipes**: `just <recipe>`
- **go generate**: `go generate ./...`
- **Custom scripts**: `scripts/*.sh` or `scripts/*.py`

Structure as a table with columns: Command | Purpose | Prerequisites.

Include at minimum: build, test, lint, format, run/dev commands.

## Step 4: Safety Rules

If Phase 5 generated safety contracts, reference them here:
- State that safety contracts are enabled
- Reference the P0 (hard stop) conditions
- Reference the P1 (verify before proceed) conditions
- Note the DELETE_HELPER_FUNCTION and PROTECT_FUNCTION names

If project is not safety-critical, write: "No safety contracts required — project has no destructive operations detected."

## Step 5: Working Rules — Language-Specific

Select working rules based on the primary language detected in Phase 0:

**Bash projects**:
- Always use `file_ops` helper functions for any file modification
- Quote all variable expansions: `"${var}"` not `${var}
- Use `[[ ]]` for tests, not `[ ]`
- Never use `eval` or unquoted command substitution in paths

**JavaScript/TypeScript projects**:
- Prefer `const` over `let`; never use `var`
- Use strict equality `===` only
- Handle async errors with try/catch or `.catch()`
- Prefer explicit return types on exported functions

**Go projects**:
- Handle all errors explicitly — never discard `_ = func()`
- Use `context.Context` as first parameter in all API functions
- Run `go vet` and `golangci-lint` before committing
- Avoid `panic` outside tests

**Python projects**:
- Type hints required on all public function signatures
- Use `pathlib.Path` instead of `os.path`
- Prefer `f-strings` over `.format()` or `%`
- Never use `shell=True` in subprocess calls

**Rust projects**:
- All `unsafe` blocks require a SAFETY comment explaining the invariant
- Prefer `Result<T, E>` over panic paths in library code
- Run `cargo clippy -- -D warnings` before committing
- Use `#[must_use]` on functions returning important values

## Step 6: Hotspot Ownership

Insert the hotspot table from Phase 3 output. Format as:

```
| File | Domain | Risk | Required Test |
|------|---------|------|---------------|
| src/cleanup.sh | cleanup | HIGH | bats tests/cleanup.bats |
```

## Step 7: Verification Map

Create a change-type to test-command mapping:

| Change Type | Verification Command |
|---|---|
| Any source file | `make test` or `npm test` |
| Bash script | `bats tests/<domain>.bats` |
| Go package | `go test ./pkg/...` |
| Python module | `pytest tests/<module>_test.py` |
| Config file | `make lint` |
| README/docs only | No test required |

## Step 8: GitHub Operations

Specify:
- Issue closing wording: "Closes #N" or "Fixes #N"
- PR template location if one exists
- Branch naming convention if documented
- Commit message format if enforced (conventional commits, etc.)

## Step 9: Pitfalls

Insert the pitfall list from Phase 4 output. Each pitfall as a bullet with title and one-line description.

## Step 10: Write the File

Write the assembled AGENTS.md to the project root. If an existing AGENTS.md was found in Phase 0, merge its custom content into the generated version before writing.