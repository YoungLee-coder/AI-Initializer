# Safety Contract: Data Protection

## P0 — Critical (Must Never Occur)

1. **Unprotected data deletion** — No bulk data removal without confirmation dialog, dry-run mode, and operation log.
2. **Data exposure in logs** — Sensitive data (PII, credentials, secrets) must never appear in log output. Use `{{LOG_SAFE_FUNCTION}}` for sanitized logging.
3. **Unrecoverable data operations** — Deletions that bypass Trash/recycle bin or equivalent recovery mechanism are P0 unless explicitly designed as permanent (with user confirmation).

## P1 — High (Requires Specific Handling)

1. **Database mutation without transaction** — Mutations to persistent data stores must use transactions or atomic operations where available.
2. **Cache invalidation gaps** — When data changes, all related caches must be invalidated. Missing invalidation causes stale data exposure.
3. **Backup-before-destructive** — Critical data operations should verify backup exists before proceeding.

## P2 — Medium (Should Be Addressed)

1. **Missing data validation** before write operations.
2. **Incomplete error recovery** — Operations that partially fail should have rollback or cleanup paths.
3. **Race condition potential** in concurrent data access — missing locks or atomic operations.

---

*This contract is enforced by the safety-reviewer sub-agent at `.claude/agents/safety-reviewer.md`.*