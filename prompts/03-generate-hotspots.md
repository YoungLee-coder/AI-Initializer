# Phase 3: Hotspot Ownership Mapping — Detailed Instructions

## Purpose
Identify the project's critical files, assign each to a domain, and define verification requirements. This table becomes the "Hotspot Ownership" section in AGENTS.md and guides sub-agent scope definitions.

## Step 1: Identify Critical Files

Scan the project for files that match these categories:

**Main entry points**:
- `main.go`, `index.ts`, `index.js`, `app.py`, `main.rs`, `cli.sh`
- Files referenced in `package.json` `main`/`start` fields
- Files with `func main()` or `if __name__ == "__main__"`

**Core libraries / business logic**:
- Files in `lib/`, `src/lib/`, `internal/`, `pkg/`, `core/`
- Files imported most frequently (check import graphs if available)
- Files that implement primary project functionality

**Config and security-sensitive code**:
- `config/` directory files
- Authentication or authorization modules
- Files containing network operations (HTTP handlers, socket listeners)
- Files with database queries or ORM operations
- Files identified in Phase 0 safety assessment as containing destructive operations

**Data handling**:
- Schema definitions, model files, migration files
- Serialization/deserialization logic
- File I/O modules (especially delete, move, overwrite operations)

## Step 2: Map Files to Domains

Assign each critical file to a domain category:

| Domain | Typical Files |
|---|---|
| cleanup | File deletion, temp cleanup, garbage collection |
| auth | Login, session, token validation, permissions |
| api | HTTP handlers, route definitions, middleware |
| ui | Frontend components, templates, view rendering |
| data | Models, schemas, migrations, database operations |
| config | Settings, environment, initialization |
| infra | Build scripts, CI, deployment, Docker |
| core | Shared utilities, base classes, entry points |
| test | Test helpers, fixtures, test infrastructure |

Use the domain that best describes what the file's primary responsibility is. A file doing cleanup AND auth goes in whichever domain represents its primary purpose.

## Step 3: Determine Required Test Commands

For each hotspot, identify the specific test command that verifies it:

- **Bash files**: Find the corresponding `.bats` test file → `bats tests/<file>.bats`
- **Go files**: Map to package path → `go test ./<package>/...`
- **Python files**: Find test module → `pytest tests/test_<module>.py`
- **JS/TS files**: Find test spec → `npm test -- --testPathPattern=<file>`
- **Config files**: Use lint command → `make lint` or equivalent

If no specific test exists for a hotspot, mark as "no dedicated test" — this itself is a risk indicator.

## Step 4: Assign Risk Level

Rate each hotspot's risk based on:

- **HIGH**: Files with destructive operations, auth logic, data mutation, or security-sensitive code. Also: files with no dedicated tests covering critical behavior.
- **MEDIUM**: Core business logic, API handlers, configuration parsing. Files that affect multiple domains.
- **LOW**: Pure utility functions, constants, documentation, formatting helpers.

Risk level determines verification strictness. HIGH-risk files require full test suite run before any change. LOW-risk files may only need a lint pass.

## Step 5: Format as Structured Table

Output the hotspot map as a markdown table:

```markdown
| File | Domain | Risk | Required Test |
|------|---------|------|---------------|
| src/cleanup.sh | cleanup | HIGH | bats tests/cleanup.bats |
| src/auth.py | auth | HIGH | pytest tests/test_auth.py |
| src/api/handlers.go | api | MEDIUM | go test ./api/... |
| lib/utils.ts | core | LOW | npm test -- --testPathPattern=utils |
| config/settings.yaml | config | MEDIUM | make lint |
| Makefile | infra | LOW | make test |
```

## Step 6: Use in Downstream Phases

The hotspot table feeds into:
- **AGENTS.md** (Phase 2): Hotspot Ownership section
- **Sub-agents** (Phase 6): Each sub-agent's scope paths and detection patterns derive from hotspot domains
- **Verification map** (Phase 2): Required Test column directly maps to verification commands

Keep the table focused — include only files where wrong changes would cause meaningful harm. Skip obvious boilerplate.