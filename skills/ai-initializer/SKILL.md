---
name: ai-initializer
description: Scaffold a dual-entry-point AI configuration architecture into any project — thin AGENTS.md (opencode) + CLAUDE.md (Claude Code) pointing to shared .ai/ knowledge, opencode.jsonc, gitignored local overrides, and .claude automation (hooks, subagents, skills). Use when the user asks to 初始化AI配置 / 配置AGENTS.md / 搭建AI架构 / 给项目做AI初始化 / set up AGENTS.md / scaffold AI config / init agents config, or wants shared project knowledge that Claude Code and opencode both read.
---

# AI Initializer

Scaffold a **thin entry point + shared knowledge** AI configuration into the current project. `AGENTS.md` and `CLAUDE.md` are thin pointers; the real project knowledge lives in `.ai/` (6 focused files). opencode reads `.ai/` via its `instructions` config; Claude Code reads `.ai/` via instructions in `CLAUDE.md`. Two tools, one knowledge base, zero duplication.

## What gets created

```
AGENTS.md                      # thin entry point for opencode (tracked)
CLAUDE.md                      # thin entry point for Claude Code (tracked, real file)
opencode.jsonc                  # opencode project config: instructions → .ai/ files (tracked)
.ai/                            # shared project knowledge (tracked)
  project.md                    # project background, response language
  architecture.md                # repository map, hotspot ownership
  coding-style.md                # conventions, helpers, gotchas
  workflow.md                    # commands, verification, release flow
  testing.md                    # test strategy, per-change verification
  security.md                    # safety rules (created only if applicable)
.gitignore                     # +block: ignore *.local.md, settings.local.json, .opencode/
.claude/
  settings-example.json          # hook config (rename to settings.json to activate)
  hooks/block-dangerous.sh      # blocks rm -rf /, force push, DROP TABLE, etc.
  hooks/post-edit-check.sh      # formats + lightweight lint/typecheck after edits
  agents/code-reviewer.md      # project-tailored review subagent
  agents/security-auditor.md   # security audit subagent (created only if applicable)
  agents/architect.md          # architectural review subagent
  skills/implement-feature/     # feature implementation workflow (optional)
  skills/review-pr/             # PR review workflow (optional)
  skills/release-check/         # release readiness workflow (optional)
```

## Files in this skill

- `templates/AGENTS.md.template` — thin opencode entry point skeleton.
- `templates/CLAUDE.md.template` — thin Claude Code entry point skeleton.
- `templates/opencode.jsonc` — opencode project config with `instructions` field.
- `templates/ai/` — 6 shared knowledge file skeletons (project, architecture, coding-style, workflow, testing, security).
- `templates/gitignore-block.txt` — appended to the project `.gitignore`.
- `templates/claude/settings.json` — PreToolUse + PostToolUse hook config (written as `settings-example.json`, user renames to activate).
- `templates/claude/hooks/block-dangerous.sh` — blocks dangerous bash commands.
- `templates/claude/hooks/post-edit-check.sh` — formats + lightweight post-edit checks.
- `templates/claude/agents/code-reviewer.md` — project-tailored review subagent.
- `templates/claude/agents/security-auditor.md` — security audit subagent.
- `templates/claude/agents/architect.md` — architectural review subagent.
- `templates/claude/skills/` — implement-feature, review-pr, release-check skill skeletons.
- `references/architecture.md` — the architecture rationale and why it's shaped this way.
- `references/ai-structure.md` — what each `.ai/` file is for and when to skip it.
- `references/settings-merge-guide.md` — how to merge the hook entries into an existing `.claude/settings.json`.
- `references/version-changelog.md` — what each scaffold version introduced, for upgrade detection.

Resolve template paths relative to **this SKILL.md's own directory** (the skill is installed at `.claude/skills/ai-initializer/`). Read a template, fill it, then write the result to the target path in the project root.

**Current scaffold version: `2`** — used as `{{AI_INIT_VERSION}}` in the templates. Bump this integer when the scaffold's structural output changes (new sections, changed entry format, changed hook config). See `references/version-changelog.md` for what each version introduced.

---

## Workflow

Work through these phases in order. Keep the user in the loop at step 3 (draft) — do not write the whole tree silently.

### 1. Preconditions & backup

1. Confirm you are at the **project root** (a `.git` exists, or ask). All paths below are relative to it.
2. Detect existing AI config that you might overwrite: `AGENTS.md`, `CLAUDE.md`, `.ai/`, `.claude/`, `opencode.jsonc`.
3. If `AGENTS.md` exists, check its first 5 lines for `<!-- ai-init-version: N -->`:
   - **No version marker** → unversioned install or hand-written file. Offer to merge into it or back up and replace.
   - **Version = current version (2)** → already at the latest scaffold. Tell the user: "Your AI config is already at version 2. Re-running will only refresh project-specific content if the codebase has changed. Continue?" Proceed only if confirmed.
   - **Version = 1** → v1 upgrade scenario. Proceed to the upgrade flow below.
   - **Version < 1** → shouldn't exist, treat as unversioned.
4. If any other conflicting config exists (and it is NOT a versioned ai-initializer install), **do not silently overwrite**. Move conflicting files to `.ai-init-backup/<timestamp>/` first and tell the user what was moved.

### 1b. Upgrade flow (v1 → v2)

When `ai-init-version` is 1 (monolithic AGENTS.md), the upgrade to v2 involves a structural change: splitting the single AGENTS.md into thin entry + `.ai/` directory. The upgrade flow:

1. **Present the changes to the user**: "Your AGENTS.md is version 1. Version 2 changes the architecture: the monolithic AGENTS.md becomes a thin pointer, and its content is split into 6 focused `.ai/` files. CLAUDE.md changes from a symlink to a standalone thin file. IDE adapters for Cursor/Windsurf/Copilot/Cline/Gemini/Codex are removed. `.claude/` gets new hooks (block-dangerous + post-edit-check replacing format-on-edit) and more subagents. opencode.jsonc is added. Would you like to upgrade?"
2. **Upgrade strategy**:
   - **Parse existing AGENTS.md** → extract each section's content (Project, Language, Repository Map, Commands, etc.)
   - **Split into .ai/ files** → map each section to its corresponding `.ai/` file (see `references/ai-structure.md` for the mapping). Preserve all project-specific content.
   - **Create thin AGENTS.md and CLAUDE.md** → replace the old monolithic AGENTS.md with the thin template; replace the CLAUDE.md symlink with a real thin file. If the symlink exists, remove it first.
   - **Create opencode.jsonc** → new file with `instructions` field pointing to `.ai/` files.
   - **Delete old IDE adapter files** → remove `.cursor/rules/`, `.windsurf/rules/`, `.github/copilot-instructions.md`, `.clinerules`, `GEMINI.md` if they exist. Tell the user what was removed.
   - **Update .claude/hooks/** → replace `format-on-edit.sh` with `post-edit-check.sh` + `block-dangerous.sh`.
   - **Add new agents** → create `security-auditor.md` and `architect.md` alongside the existing `code-reviewer.md`.
   - **Add skills** → create `implement-feature/`, `review-pr/`, `release-check/` directories.
3. **Update the version marker** in AGENTS.md to `2`.
4. **Never lose existing project-specific content.** The upgrade only changes the structural format, not the knowledge itself.

### 2. Analyze the codebase (auto)

Gather the facts that fill `.ai/` files. Prefer reading config files over guessing:

- **Language(s) & package manager**: `package.json`, `go.mod`, `pyproject.toml` / `requirements.txt`, `Cargo.toml`, `Gemfile`, `pom.xml`, `composer.json`, etc.
- **Commands**: build / test / lint / format / dev / typecheck. Pull from `package.json` `scripts`, `Makefile`, `Taskfile`, `justfile`, CI workflows. Record the exact invocation.
- **Repository map**: top-level dirs and the role of each (read a couple of files per dir if the name is ambiguous).
- **Test framework & how to run one test** (not just the whole suite).
- **Installed formatters** (for the hook): check which of `prettier`, `eslint --fix`, `gofmt`/`goimports`, `shfmt`, `ruff`/`black`, `rustfmt`, `clang-format` are available. The hook self-detects at runtime too, but note what's present.
- **Safety-critical surfaces** (optional): destructive operations, auth, migrations, money — anything where "be careful" rules belong. Many projects have none; that's fine.
- **Working rules / coding conventions** (optional): naming, helpers to use instead of raw primitives, gotchas that have bitten before.
- **Release / GitHub flow** (optional): tag conventions, release workflow, changelog format.
- **Response language**: Ask the user what language AI agents should use when responding. Default is English. Record it for `.ai/project.md`.

### 3. Draft .ai/ content and confirm

Fill each `.ai/` template from step 2, using `references/ai-structure.md` to decide which files to create and which sections to keep. **Drop files/sections that don't apply**:

- No safety rules → **don't create `.ai/security.md`**. (The opencode.jsonc `instructions` list should also omit it.)
- No release process → remove the Release section from `.ai/workflow.md`.
- No working rules → keep `.ai/coding-style.md` but with a brief "Follow standard conventions for this language" note rather than padding.
- No hotspot files → remove the Hotspot Ownership section from `.ai/architecture.md`.

Make it concrete and project-specific — generic filler is worse than nothing. Make sure `.ai/project.md` Language section reflects the user's choice from step 2.

**Show all drafts to the user and incorporate edits before writing to disk.**

### 4. Write entry points + config + gitignore

1. Fill `templates/AGENTS.md.template` → write to project root. (Thin: just version marker + pointer to .ai/)
2. Fill `templates/CLAUDE.md.template` → write to project root. (Thin: pointer to .ai/ + Claude-specific notes. **NOT a symlink** — it's a real file.)
3. Fill `templates/opencode.jsonc` → write to project root. Update the `instructions` array to only list `.ai/` files that actually exist (omit `.ai/security.md` if it wasn't created).
4. Write each confirmed `.ai/` file to `.ai/` directory.
5. Append `templates/gitignore-block.txt` to the project `.gitignore` (create it if absent). Don't duplicate lines that already exist.
6. If a CLAUDE.md symlink exists from a prior install (v1), remove it before writing the new real file. If an old monolithic AGENTS.md exists (v1), replace it with the new thin version (content was already split into .ai/ in step 3).

### 5. Automation (.claude/)

1. **settings-example.json — write then rename.** Claude Code cannot modify its own `.claude/settings.json` during a skill run (trust boundary). Instead:
   - Write `templates/claude/settings.json` → `.claude/settings-example.json`.
   - Tell the user: "`.claude/settings-example.json` has the hook configuration ready. To activate it: if no `.claude/settings.json` exists, rename it (`mv settings-example.json settings.json`). If a settings.json already exists, merge the `hooks` entries from the example into your existing file (see `references/settings-merge-guide.md` for scenarios), then delete the example."
   - Wait for the user to confirm they have renamed/merged.
2. Copy `templates/claude/hooks/block-dangerous.sh` → `.claude/hooks/block-dangerous.sh` and `chmod +x` it.
3. Copy `templates/claude/hooks/post-edit-check.sh` → `.claude/hooks/post-edit-check.sh` and `chmod +x` it. (This replaces the old `format-on-edit.sh` — if that file exists, remove it.)
4. Fill `templates/claude/agents/code-reviewer.md` for the project's language/stack → `.claude/agents/code-reviewer.md`.
5. Fill `templates/claude/agents/security-auditor.md` → `.claude/agents/security-auditor.md` **only if** `.ai/security.md` was created (i.e. the project has safety-critical surfaces). If no security rules, skip this agent.
6. Fill `templates/claude/agents/architect.md` → `.claude/agents/architect.md`.
7. Copy skill templates to `.claude/skills/`:
   - `templates/claude/skills/implement-feature/SKILL.md` → `.claude/skills/implement-feature/SKILL.md`
   - `templates/claude/skills/review-pr/SKILL.md` → `.claude/skills/review-pr/SKILL.md`
   - `templates/claude/skills/release-check/SKILL.md` → `.claude/skills/release-check/SKILL.md`
   - Tell the user these are starter skills — they can customize or remove them as needed.

### 6. Verify & summarize

1. Check that `AGENTS.md`, `CLAUDE.md`, `opencode.jsonc`, and all `.ai/` files exist and contain the right content.
2. Confirm `CLAUDE.md` is a **real file** (not a symlink): `test -f CLAUDE.md && ! test -L CLAUDE.md`.
3. Confirm the `.gitignore` block is present and not duplicated.
4. Confirm `.claude/hooks/block-dangerous.sh` and `.claude/hooks/post-edit-check.sh` are executable.
5. Remind the user to rename `.claude/settings-example.json` → `.claude/settings.json` (or merge into existing settings.json) — the hooks won't fire until this is done.
6. Print a tree of everything created/changed and the backup location (if any).
7. Next steps: review `.ai/` files, put personal overrides in `AGENTS.local.md` / `CLAUDE.local.md`, apply the settings.json hooks if not done yet, and commit (shared config is tracked; `*.local.md`, `settings.local.json`, and `.opencode/` are not).

---

## Principles (don't violate these)

- **One knowledge source per topic.** Each `.ai/` file owns one domain. If updating the build command means touching two files, the architecture is broken.
- **Thin entry points.** AGENTS.md and CLAUDE.md point to `.ai/`, never duplicate its content.
- **Never silently overwrite.** Back up existing config to `.ai-init-backup/` and report it.
- **Concrete over generic.** A repo map with real dir names and the actual test command beats a polished template full of placeholders. If you can't determine something, ask or leave a clearly-marked `TODO:` rather than inventing it.
- **Confirm before writing.** .ai/ drafts → user review → write.