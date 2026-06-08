# AI Initializer version changelog

Documents structural changes to the scaffold output between versions. Used by the upgrade flow (SKILL.md step 1b) to identify what changed. Version numbers are sequential integers — any structural change bumps the number.

## Version 2 (current)

Structural overhaul: monolithic AGENTS.md → thin entry points + `.ai/` directory. Only Claude Code and opencode are supported; all other IDE adapters removed.

- **Architecture**: thin AGENTS.md (opencode pointer) + thin CLAUDE.md (Claude Code pointer, real file — no symlink) + `.ai/` directory (6 shared knowledge files) + `opencode.jsonc` (instructions field)
- **.ai/ files**: project.md, architecture.md, coding-style.md, workflow.md, testing.md, security.md (security.md only created when applicable)
- **opencode.jsonc**: `instructions` field lists `.ai/` files — guarantees they're loaded into opencode context
- **CLAUDE.md**: standalone real file (not a symlink), lists `.ai/` files with "read before non-trivial work" instruction
- **.claude automation**: PreToolUse `block-dangerous.sh` (blocks rm -rf /, force push to main, DROP TABLE, etc.) + PostToolUse `post-edit-check.sh` (formats + lightweight lint/typecheck, replaces format-on-edit.sh) + 3 subagents (code-reviewer, security-auditor, architect) + 3 skills (implement-feature, review-pr, release-check)
- **settings.json delivery**: written as `settings-example.json` (user renames to `settings.json` to activate, or merges into existing). No longer printed to terminal.
- **.gitignore block**: `*.local.md`, `.claude/settings.local.json`, `.opencode/`
- **IDE adapters removed**: Cursor, Windsurf, Copilot, Cline, Gemini, Codex — no longer supported
- **Version marker**: `<!-- ai-init-version: 2 -->` at top of AGENTS.md (AGENTS.md is now thin, but still the anchor file)

## Version 1

Initial versioned release. Structural baseline (now superseded by v2):

- **AGENTS.md sections**: Project, Language, Repository Map, Commands, Critical Safety Rules, Working Rules, Hotspot Ownership, Verification, GitHub Operations, Release (monolithic)
- **Version marker**: `<!-- ai-init-version: 1 -->` at top of AGENTS.md
- **Language section**: One-line response-language declaration
- **Claude adapter**: `CLAUDE.md` → `AGENTS.md` symlink
- **.claude automation**: PostToolUse format-on-edit hook (delivered manually), code-reviewer subagent
- **.gitignore block**: `*.local.md`, `.claude/settings.local.json`
- **IDE adapters**: Cursor, Windsurf, Copilot, Cline, Gemini (symlink), Codex (native), opencode (native)
- **settings.json delivery**: printed to terminal (manual step)