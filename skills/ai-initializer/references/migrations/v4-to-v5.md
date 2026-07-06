# v4 → v5

Apply when `AGENTS.md` has `<!-- ai-init-version: 4 -->`.

## What changed

Version 5 stops scaffolding `.cursor/skills/`. Cursor already discovers `.claude/skills/*/SKILL.md` at startup — duplicating workflows under `.cursor/skills/` was redundant.

## Steps

1. **Bump version marker** — set `<!-- ai-init-version: 5 -->` on `AGENTS.md` (and `CLAUDE.md` if it carries the marker).
2. **Do not create** `.cursor/skills/` on refresh or re-scaffold.
3. **Optional cleanup** (ask user): if `.cursor/skills/{{PROJECT_SLUG}}-implement-feature/`, `-review-pr/`, or `-release-check/` exist and match ai-initializer templates, offer to remove them. Back up to `.ai-init-backup/<timestamp>/` first. Do **not** delete other `.cursor/skills/` the user added manually.
4. **Refresh step 5b** — only `.cursor/rules/project-context.mdc` when Cursor is configured.
