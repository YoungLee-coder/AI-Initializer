# Full re-scaffold (legacy / out-of-window versions)

Use when the detected install is **too old for incremental migration** (see `migration-policy.md`), has **no version marker**, or is a **hand-written / monolithic** layout that does not match the current architecture.

Do **not** chain deprecated per-version migration files (e.g. v1→v2). Rebuild from the latest templates and merge preserved content.

## When this applies

- `<!-- ai-init-version: 1 -->` or lower
- No version marker and monolithic `AGENTS.md` (project knowledge inline, not in `.ai/`)
- Version < `current - migration_window` (e.g. v1 when current is 4 and window is 2)
- Unversioned install where incremental path is unclear — prefer this over guessing

## Summary for the user

> Your AI config is from an older scaffold (version {V} or unversioned). Incremental upgrades are only supported from version {minimum}+. I will **preserve your `.ai/` project knowledge** (or extract it from the old `AGENTS.md`), back up the old scaffold, and regenerate the latest structure. Continue?

## Steps

1. **Preserve project knowledge**
   - If `.ai/` exists → read all files; these become the source for step 3 drafts (skip re-inventing content).
   - Else if monolithic `AGENTS.md` → parse sections and map to `.ai/` files per `ai-structure.md` (Project → `project.md`, Repository Map → `architecture.md`, Commands/Verification → `workflow.md`, etc.). Never discard project-specific text.
   - If only thin entries exist with little content → analyze codebase per `SKILL.md` step 2 and draft fresh `.ai/` files.

2. **Backup old scaffold** → `.ai-init-backup/<timestamp>/` (entire `AGENTS.md`, `CLAUDE.md`, `.claude/`, `.cursor/`, `opencode.jsonc` as applicable). Report what was moved.

3. **Preserve user automation** (if present)
   - Copy active `.claude/settings.json` aside for merge after step 5 (do not delete).
   - Note customized `.claude/agents/*.md` — re-apply project-specific paragraphs after regenerating from templates.

4. **Run fresh scaffold** — continue `SKILL.md` from step 2 (analyze codebase if `.ai/` was empty), step 2b (tool choice), step 3 (drafts — **start from preserved `.ai/` content**), then steps 4–6.

5. **Clean up legacy artifacts**
   - Remove `CLAUDE.md` symlink if present; write real thin `CLAUDE.md`.
   - Remove legacy IDE adapter files if still present: `.windsurf/rules/`, `.github/copilot-instructions.md`, `.clinerules`, `GEMINI.md`, old monolithic cursor rules from v1.
   - Replace `format-on-edit.sh` with `post-edit-check.sh` + `block-dangerous.sh` if old hooks remain.

6. **Version marker** — new `AGENTS.md` must use `<!-- ai-init-version: {current} -->` from `migration-policy.md`.

## Principles

- **Never lose `.ai/` knowledge** — the re-scaffold changes structure, not facts.
- **Confirm before writing** — show merged `.ai/` drafts even when content came from the old install.
- **One shot** — do not simulate v1→v2→v3→v4; land directly on the current scaffold.
