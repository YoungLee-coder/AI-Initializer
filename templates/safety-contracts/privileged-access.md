# Safety Contract: Privileged Access

## P0 — Critical (Must Never Occur)

1. **Hardcoded credentials** — No passwords, API keys, tokens, or secrets in source code. Use environment variables, secret managers, or config files excluded from version control.
2. **Unverified sudo/privileged execution** — Every `sudo`, `setuid`, `runAs`, or equivalent call must:
   - Be guarded by `{{TEST_MODE_FLAG}}` in tests
   - Have explicit user consent confirmation in production
   - Log the privilege escalation event
3. **Privilege escalation without audit trail** — Every privileged operation must be logged with timestamp, user, and action.

## P1 — High (Requires Specific Handling)

1. **New privilege requirement** without security review — Any new `sudo`/`admin`/`root` requirement must go through security review before merge.
2. **Token/session management changes** — Modifications to auth token handling must have regression tests.
3. **Permission model changes** — Changes to who can do what must be documented and tested.

## P2 — Medium (Should Be Addressed)

1. **Privileged path access** missing test verification.
2. **Auth bypass possibility** in edge cases (missing null checks, empty token handling).
3. **Inconsistent permission checks** — Some paths checked, others not.

---

*This contract is enforced by the safety-reviewer sub-agent at `.claude/agents/safety-reviewer.md`.*