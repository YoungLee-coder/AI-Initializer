# Phase 5: Safety Contracts — Detailed Instructions

## Purpose
For projects with destructive operations, generate safety contracts that create hard stops and verification checkpoints. These contracts prevent AI agents (and humans) from accidentally causing data loss or irreversible damage.

## Step 1: Determine If Safety Contracts Are Needed

Review Phase 0 analysis output. Safety contracts are required if ANY of these were found:

- `rm -rf` or recursive deletion in shell scripts
- `os.remove()`, `os.unlink()`, `shutil.rmtree()` in Python
- `fs.unlink()`, `fs.rm()`, `fs.rmdir()` in JavaScript
- `DROP TABLE`, `TRUNCATE`, or destructive SQL operations
- `sudo`, `setuid`, `chmod 777` in any source
- `exec` that bypasses safety wrappers
- Any operation that permanently deletes user data or production resources

If Phase 0 flagged the project as "safe" (no destructive operations), skip this phase entirely. Write in AGENTS.md: "No safety contracts required — project has no destructive operations."

## Step 2: Select Contract Template

Use the template at `templates/safety-contract-template.md`. The template contains placeholder values that must be customized for this project.

## Step 3: Customize P0 Conditions (Hard Stops)

P0 conditions are unconditional blockers — the agent must stop immediately and refuse the operation. Customize based on the specific destructive operations found:

- **DELETE_HELPER_FUNCTION**: Set to the actual function name that performs deletion (e.g., `cleanup_files`, `remove_stale`, `delete_temp`)
- **PROTECT_FUNCTION**: Set to the actual guard function that prevents accidental deletion (e.g., `is_safe_to_delete`, `verify_targets`)
- **Conditions**: Adapt to project specifics:
  - If project deletes files: "Never call DELETE_HELPER_FUNCTION without PROTECT_FUNCTION returning true first"
  - If project has sudo: "Never run commands with sudo or elevated privileges"
  - If project has DROP TABLE: "Never execute DROP or TRUNCATE SQL operations"

Each P0 condition must be concrete and specific to this project's actual destructive operations.

## Step 4: Customize P1 Conditions (Verify Before Proceed)

P1 conditions require verification before proceeding — the agent must confirm with the user or check a safety guard:

- **TEST_MODE_FLAG**: Set to the actual environment variable or flag that enables safe testing (e.g., `CLEANUP_TEST_MODE=1`, `--dry-run`, `MOCK_MODE=true`)
- **Conditions**: Adapt to project specifics:
  - "Any modification to files in deletion paths must verify TEST_MODE_FLAG is set"
  - "Changes to PROTECT_FUNCTION must be tested with TEST_MODE_FLAG before merging"
  - "New deletion targets must be validated against PROTECT_FUNCTION logic"

## Step 5: Customize P2 Conditions (Best Practices)

P2 conditions are recommended practices — not blockers, but strongly encouraged:

- "Prefer `--dry-run` or TEST_MODE_FLAG for all destructive operations during development"
- "Review PROTECT_FUNCTION logic on every change that affects deletion scope"
- "Run full test suite after any change to DELETE_HELPER_FUNCTION"
- "Document all new deletion targets in AGENTS.md before implementing"

## Step 6: Fill in Placeholder Values

Complete all placeholders from the template:

| Placeholder | How to Fill |
|---|---|
| `DELETE_HELPER_FUNCTION` | Name from Step 3 |
| `PROTECT_FUNCTION` | Name from Step 3 |
| `TEST_MODE_FLAG` | Name from Step 4 |
| `SAFE_TEST_COMMAND` | The command that runs tests in safe mode (e.g., `bats tests/ --env CLEANUP_TEST_MODE=1`) |
| `DELETION_PATHS` | Actual directories or patterns that deletion targets (e.g., `/tmp/project-*`, `./stale_cache/`) |
| `PROTECT_LOGIC` | Brief description of how PROTECT_FUNCTION works (e.g., "checks path prefix and age threshold") |

## Step 7: Integrate into AGENTS.md

Add safety contracts to AGENTS.md in two places:

1. **Safety Rules section**: Reference P0/P1/P2 conditions with a link to the full contract
2. **Working Rules section**: Add rule: "All destructive operations must satisfy safety contracts before execution"

The full contract details can live in a separate section within AGENTS.md or in a referenced file.

## Step 8: Validate Contract Completeness

Before finalizing, verify:
- Every destructive operation found in Phase 0 is covered by at least one P0 or P1 condition
- PROTECT_FUNCTION actually exists in the codebase and is functional
- TEST_MODE_FLAG is implemented and usable
- No placeholder values remain unfilled