# Migration: v2 → v3

Apply when `AGENTS.md` has `<!-- ai-init-version: 2 -->`.

## Summary for the user

Version 3 adds optional Cursor support and deduplicates entry points: `CLAUDE.md` becomes the canonical `.ai/` file index; `AGENTS.md` defers to it (saves tokens when Cursor loads both). Optional `.cursor/rules/` + `.cursor/skills/` if the user uses Cursor.

## Steps

1. **Refresh AGENTS.md** — replace with the v3+ template (opencode pointer; file index deferred to `CLAUDE.md`). Ensure `CLAUDE.md` still holds the full `.ai/` file list.
2. **Ask about Cursor** (`SKILL.md` step 2b) — if yes, generate `.cursor/` per step 5b; if no, skip.
3. **Remove stale `.cursor/rules/`** from old v1-era installs if present and the user declined Cursor.
4. **Update version marker** in `AGENTS.md` to `3`.

Do **not** rewrite `.ai/` files unless the user asked for a content refresh — this migration is structural only.
