# Migration: v3 → v4

Apply when `AGENTS.md` has `<!-- ai-init-version: 3 -->`.

## Summary for the user

Version 4 prefixes project skill names with the project slug (e.g. `my-app-implement-feature`) so they do not collide with IDE-builtin skills like `implement-feature`.

## Steps

1. **Derive `{{PROJECT_SLUG}}`** from the project name (`SKILL.md` step 2 rules).
2. **Rename skill directories** in `.claude/skills/` and `.cursor/skills/` (if present):
   - `implement-feature/` → `{{PROJECT_SLUG}}-implement-feature/`
   - `review-pr/` → `{{PROJECT_SLUG}}-review-pr/`
   - `release-check/` → `{{PROJECT_SLUG}}-release-check/`
3. **Update each skill's `name` frontmatter** to match the new directory name (must equal the directory name).
4. **Update version marker** in `AGENTS.md` to `4`.

If skills were already prefixed or customized, rename only unprefixed legacy directories; do not double-prefix.
