# Safety Contract: Test Safety

## P0 — Critical (Must Never Occur)

1. **Tests triggering real system changes** — Test suites must never:
   - Execute real `sudo` commands
   - Trigger real password prompts or Touch ID
   - Modify production system state
   - Access real payment/transaction systems
2. **Missing test guard** — Direct calls to `sudo`, `osascript`, `launchctl`, `setuid`, or equivalent in test files must be guarded by `{{TEST_MODE_FLAG}}` / `{{NO_AUTH_FLAG}}` or fully mocked.
3. **Test credentials in version control** — No real credentials in test fixtures. Use mock credentials marked clearly.

## P1 — High (Requires Specific Handling)

1. **Default test commands must use `{{NO_AUTH_FLAG}}=1`** — Every documented test/verification command should include this flag by default.
2. **Focus regression tests first** — Before running full test suites for release-sensitive changes, write focused regression tests that target the specific change.
3. **Full no-auth verification before release** — After focused regression tests pass, run the complete test suite with `{{NO_AUTH_FLAG}}=1` before considering release.

## P2 — Medium (Should Be Addressed)

1. **Test fixtures that could cause side effects** — Mock servers, test databases, temp files should be clearly isolated.
2. **Missing cleanup in test teardown** — Tests that create files/processes should clean them up in teardown.
3. **Test order dependencies** — Tests should be independent; no test should rely on state from a previous test.

---

*This contract is enforced by the safety-reviewer sub-agent at `.claude/agents/safety-reviewer.md`.*