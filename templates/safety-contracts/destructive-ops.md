# Safety Contract: Destructive Operations

## P0 — Critical (Must Never Occur)

These conditions make a change **unsafe to merge**. A P0 violation requires immediate rollback.

1. **Raw delete without safety wrapper** — No `rm -rf`, `os.remove()`, `fs.unlinkSync()`, or equivalent without going through the project's approved deletion helper (`{{DELETE_HELPER_FUNCTION}}`).
2. **Unprotected path operations** — Operations on paths that `{{PROTECT_FUNCTION}}` would flag must be guarded. Never bypass path protection.
3. **Protected-path write** — Writing to paths marked as protected ({{PROTECTED_PATHS}}) without explicit approval and test coverage.
4. **Unguarded privileged call** — `sudo`, `osascript`, `launchctl`, `setuid`, `exec as root`, or equivalent must be guarded by `{{TEST_MODE_FLAG}}` / `{{NO_AUTH_FLAG}}` or fully mocked in tests.
5. **Bypassed dry-run mode** — Destructive operations must respect `{{DRY_RUN_FLAG}}`. Never hardcode `force=true` or skip dry-run checks.
6. **Lost operation log** — Every destructive action must be logged via `{{LOG_FUNCTION}}`. Silent deletions are P0.

## P1 — High (Requires Specific Handling)

1. **{{LANGUAGE}}-tool cache cleanup** must enumerate specific subpaths — never blanket-delete entire cache directories.
2. **New destructive operation** without matching {{TEST_TYPE}} test coverage.
3. **{{INTERRUPT_HANDLER}} timeout changes** — ESC/interrupt handling modifications need explicit test verification.
4. **{{SECTION_START}} / {{SECTION_END}} divergent implementations** — these intentionally differ; never "unify" them.

## P2 — Medium (Should Be Addressed)

1. **Delete-adjacent paths** missing {{TEST_TYPE}} test.
2. **Dry-run mode** not verified in test.
3. **Privileged paths** not verified in test suite.

---

*This contract is enforced by the safety-reviewer sub-agent at `.claude/agents/safety-reviewer.md`.*