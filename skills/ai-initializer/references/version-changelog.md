# AI Initializer version changelog

Documents structural changes to the scaffold output between versions. Used for upgrade detection and human-readable history.

**Upgrade routing** (incremental vs full re-scaffold, migration window) lives in `migration-policy.md`. **Per-bump steps** live in `references/migrations/v{N}-to-v{N+1}.md` — not in `SKILL.md`.

## Version 6 (current)

Persistent memory: `{{PROJECT_SLUG}}-remember` skill + proactive proposals to save stable facts into `.ai/`.

- **Remember skill**: `.claude/skills/{{PROJECT_SLUG}}-remember/SKILL.md` — user-invoked (`/remember`) and proactive capture workflow.
- **Entry points**: `CLAUDE.md` and `.cursor/rules/project-context.mdc` instruct agents to propose saving missing conventions (confirm before write).
- **`.ai/project.md`**: Persistent memory section points to the remember skill.
- **Reference**: `references/memory-guide.md` (skill authors).
- **Version marker**: `<!-- ai-init-version: 6 -->` at top of AGENTS.md

## Version 5

Cursor adapter is rules-only — no `.cursor/skills/` scaffold.

- **Cursor (optional)**: `.cursor/rules/project-context.mdc` only. Workflows live in `.claude/skills/`; Cursor discovers them at startup (cross-tool compatibility).
- **Init workflow**: step 5b writes only `project-context.mdc`.
- **Version marker**: `<!-- ai-init-version: 5 -->` at top of AGENTS.md

## Version 4

Project skills are prefixed with the project slug to avoid colliding with IDE-builtin skills (e.g. Cursor's `implement-feature`).

- **Skill naming**: `.claude/skills/{{PROJECT_SLUG}}-implement-feature/` (and `-review-pr`, `-release-check`). Same under `.cursor/skills/` when Cursor is configured. `name` frontmatter must match the directory name.
- **`{{PROJECT_SLUG}}`**: lowercase kebab-case from project name (`package.json` name, repo folder, or `.ai/project.md` title).
- **Init workflow**: step 2 derives `{{PROJECT_SLUG}}`; steps 5/5b write prefixed skill paths.
- **Version marker**: `<!-- ai-init-version: 4 -->` at top of AGENTS.md

## Version 3

Cursor support and entry-point deduplication for multi-tool context.

- **Cursor (optional)**: `.cursor/rules/project-context.mdc` + `.cursor/skills/` (implement-feature, review-pr, release-check). User-confirmed during init (step 2b). See `references/cursor-adapters.md`.
- **Entry-point split**: `CLAUDE.md` holds the **canonical** `.ai/` file index; `AGENTS.md` defers to it (avoids duplicating the list when Cursor loads both files).
- **`.cursor/rules/`**: Cursor-specific notes only — does not repeat the `.ai/` file list (points to `CLAUDE.md`).
- **Init workflow**: step 2b asks whether to configure Cursor.
- **Version marker**: `<!-- ai-init-version: 3 -->` at top of AGENTS.md

## Version 2

Structural overhaul: monolithic AGENTS.md → thin entry points + `.ai/` directory. Only Claude Code and opencode are supported; legacy IDE adapters removed.

- **Architecture**: thin AGENTS.md (opencode pointer) + thin CLAUDE.md (Claude Code pointer, real file — no symlink) + `.ai/` directory (6 shared knowledge files) + `opencode.jsonc` (instructions field)
- **.ai/ files**: project.md, architecture.md, coding-style.md, workflow.md, testing.md, security.md (security.md only created when applicable)
- **opencode.jsonc**: `instructions` field lists `.ai/` files — guarantees they're loaded into opencode context
- **CLAUDE.md**: standalone real file (not a symlink), lists `.ai/` files with "read before non-trivial work" instruction
- **AGENTS.md (v2)**: listed `.ai/` files directly (superseded in v3 — index moved to CLAUDE.md only)
- **.claude automation**: PreToolUse `block-dangerous.sh` + PostToolUse `post-edit-check.sh` + 3 subagents + 3 skills
- **settings.json delivery**: written as `settings-example.json` (user renames to activate)
- **.gitignore block**: `*.local.md`, `.claude/settings.local.json`, `.opencode/`
- **IDE adapters removed**: Cursor, Windsurf, Copilot, Cline, Gemini, Codex — no longer supported (Cursor re-added as optional thin adapter in v3)
- **Version marker**: `<!-- ai-init-version: 2 -->`

## Version 1

Initial versioned release. Structural baseline (now superseded):

- **AGENTS.md sections**: Project, Language, Repository Map, Commands, Critical Safety Rules, Working Rules, Hotspot Ownership, Verification, GitHub Operations, Release (monolithic)
- **Version marker**: `<!-- ai-init-version: 1 -->` at top of AGENTS.md
- **Claude adapter**: `CLAUDE.md` → `AGENTS.md` symlink
- **.claude automation**: PostToolUse format-on-edit hook, code-reviewer subagent
- **IDE adapters**: Cursor, Windsurf, Copilot, Cline, Gemini (symlink), Codex (native), opencode (native)
