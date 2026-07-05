---
name: ai-initializer
description: Make projects AI-ready — scaffold a dual-entry-point AI configuration into any project (thin AGENTS.md + CLAUDE.md → shared .ai/ knowledge, opencode.jsonc, optional .cursor/ adapters, gitignored local overrides, .claude hooks/subagents/skills). Use when the user asks to 初始化AI配置 / 配置AGENTS.md / 搭建AI架构 / 给项目做AI初始化 / set up AGENTS.md / scaffold AI config / init agents config, or wants shared project knowledge that Claude Code, opencode, and Cursor read.
---

# AI Initializer

**AI Initializer** makes the current project AI-ready by scaffolding a **thin entry point + shared knowledge** configuration. `AGENTS.md` and `CLAUDE.md` are thin pointers; the real project knowledge lives in `.ai/` (6 focused files). opencode reads `.ai/` via its `instructions` config; Claude Code reads `.ai/` via instructions in `CLAUDE.md`; Cursor auto-loads `AGENTS.md` and `CLAUDE.md`, with an optional `.cursor/` layer for stronger `.ai/` integration. One knowledge base, zero duplication.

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
  skills/{{PROJECT_SLUG}}-implement-feature/     # feature implementation workflow (optional)
  skills/{{PROJECT_SLUG}}-review-pr/             # PR review workflow (optional)
  skills/{{PROJECT_SLUG}}-release-check/         # release readiness workflow (optional)
.cursor/                        # optional — only if user uses Cursor (step 2b)
  rules/project-context.mdc     # alwaysApply thin pointer to .ai/
  skills/{{PROJECT_SLUG}}-implement-feature/       # feature workflow (Cursor-native)
  skills/{{PROJECT_SLUG}}-review-pr/               # PR review workflow (Cursor-native)
  skills/{{PROJECT_SLUG}}-release-check/           # release readiness workflow (Cursor-native)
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
- `templates/cursor/rules/project-context.mdc.template` — thin Cursor rule pointing to `.ai/`.
- `templates/cursor/skills/` — implement-feature, review-pr, release-check skill skeletons (Cursor-native).
- `references/architecture.md` — the architecture rationale and why it's shaped this way.
- `references/cursor-adapters.md` — Cursor integration: what loads natively, optional `.cursor/` layer, migration.
- `references/ai-structure.md` — what each `.ai/` file is for and when to skip it.
- `references/settings-merge-guide.md` — how to merge the hook entries into an existing `.claude/settings.json`.
- `references/version-changelog.md` — what each scaffold version introduced, for upgrade detection.
- `references/migration-policy.md` — migration window, incremental vs full re-scaffold routing.
- `references/migrations/` — per-bump upgrade steps (`v{N}-to-v{N+1}.md`) and `full-rescaffold.md` for legacy installs.

Resolve template paths relative to **this SKILL.md's own directory** (the skill is installed at `.claude/skills/ai-initializer/`). Read a template, fill it, then write the result to the target path in the project root.

**Current scaffold version: `4`** — used as `{{AI_INIT_VERSION}}` in the templates. Bump this integer when the scaffold's structural output changes (new sections, changed entry format, changed hook config). See `references/version-changelog.md` for what each version introduced. See `references/migration-policy.md` for upgrade routing (do **not** add a new `SKILL.md` subsection per version).

---

## Workflow

Work through these phases in order. Keep the user in the loop at step 2b (tool choice) and step 3 (draft) — do not write the whole tree silently.

### 1. Preconditions & backup

1. Confirm you are at the **project root** (a `.git` exists, or ask). All paths below are relative to it.
2. Detect existing AI config that you might overwrite: `AGENTS.md`, `CLAUDE.md`, `.ai/`, `.claude/`, `.cursor/`, `opencode.jsonc`.
3. If `AGENTS.md` exists, check its first 5 lines for `<!-- ai-init-version: N -->`:
   - **No version marker** → unversioned or hand-written. If monolithic (knowledge inline) or legacy layout → **full re-scaffold** (step 1a). Otherwise offer merge or full re-scaffold.
   - **Version = current (4)** → already at latest. Tell the user: "Your AI config is already at version 4. Re-running will only refresh project-specific content if the codebase has changed. Continue?" Proceed only if confirmed.
   - **Version < current** → proceed to step **1a** (upgrade).
   - **Version > current** → newer than this skill supports; warn the user and stop, or offer manual merge.
4. If any other conflicting config exists (and it is NOT a versioned ai-initializer install), **do not silently overwrite**. Move conflicting files to `.ai-init-backup/<timestamp>/` first and tell the user what was moved.

### 1a. Upgrade (version < current)

Read `references/migration-policy.md` first. Constants there: **current = 4**, **migration window = 2** (minimum incremental version = **2**).

| Detected version | Path |
|---|---|
| **≥ 2 and < 4** | **Incremental** — for each `N` from detected version to 3, read and execute `references/migrations/v{N}-to-v{N+1}.md` in order. Summarize all pending bumps; confirm with the user once. |
| **< 2**, unversioned monolithic, or out-of-window | **Full re-scaffold** — follow `references/migrations/full-rescaffold.md` (preserve `.ai/` or parse old `AGENTS.md`, backup, then continue from step 2). |

After upgrade completes, continue at step 2 if a full re-scaffold was started, or at step 6 if only incremental structural changes were applied and `.ai/` was untouched.

**Skill authors:** new version bumps add one file under `references/migrations/` and prune files older than the window — never add step 1b/1c/… to this file.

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
- **Project slug** (`{{PROJECT_SLUG}}`): derive from the project name for skill directory and `name` frontmatter prefixes. Use `package.json` `name`, repo folder name, or the title in `.ai/project.md` — lowercase, spaces/underscores → hyphens, strip non-alphanumeric except hyphens, collapse repeated hyphens. Examples: `AI Initializer` → `ai-initializer`, `My Cool App` → `my-cool-app`. Skills become `{{PROJECT_SLUG}}-implement-feature`, `{{PROJECT_SLUG}}-review-pr`, `{{PROJECT_SLUG}}-release-check`.

### 2b. Choose AI tools (ask user)

After analyzing the codebase, **ask which AI tools the team uses**. Do not assume — confirm before generating tool-specific config.

| Tool | Default scaffold | Notes |
|---|---|---|
| **opencode** | Yes — `AGENTS.md` + `opencode.jsonc` | Core entry point |
| **Claude Code** | Yes — `CLAUDE.md` + `.claude/` | Hooks, subagents, skills |
| **Cursor** | **Ask** — optional `.cursor/` layer | Cursor auto-loads root `AGENTS.md` and `CLAUDE.md`; optional `.cursor/rules/` + `.cursor/skills/` reinforce `.ai/` loading |

**Cursor question** (required during init):

> Do you also use **Cursor**? Cursor already reads `AGENTS.md` and `CLAUDE.md` at the repo root. I can add an optional `.cursor/` layer:
> - `.cursor/rules/project-context.mdc` — `alwaysApply` rule that points to `.ai/` files
> - `.cursor/skills/` — `{{PROJECT_SLUG}}-implement-feature`, `{{PROJECT_SLUG}}-review-pr`, `{{PROJECT_SLUG}}-release-check` workflows
>
> Add Cursor configuration? (yes / no)

- **yes** → proceed to step 5b after `.claude/` setup
- **no** → skip step 5b; note in summary that Cursor users can still rely on auto-loaded `AGENTS.md` + `CLAUDE.md`

If `.cursor/` already exists from a prior install or another tool, back up conflicting files to `.ai-init-backup/<timestamp>/` before overwriting. See `references/cursor-adapters.md`.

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
7. Copy skill templates to `.claude/skills/` — **directory name must match the `name` frontmatter** (prefixed with `{{PROJECT_SLUG}}`):
   - `templates/claude/skills/implement-feature/SKILL.md` → `.claude/skills/{{PROJECT_SLUG}}-implement-feature/SKILL.md`
   - `templates/claude/skills/review-pr/SKILL.md` → `.claude/skills/{{PROJECT_SLUG}}-review-pr/SKILL.md`
   - `templates/claude/skills/release-check/SKILL.md` → `.claude/skills/{{PROJECT_SLUG}}-release-check/SKILL.md`
   - Fill `{{PROJECT_SLUG}}` and `{{PROJECT_NAME}}` in each file. Tell the user these are starter skills — they can customize or remove them as needed.

### 5b. Cursor adapters (optional — only if user confirmed in step 2b)

Skip entirely if the user said no to Cursor.

1. Fill `templates/cursor/rules/project-context.mdc.template` → `.cursor/rules/project-context.mdc`.
   - Do **not** duplicate the `.ai/` file list — `CLAUDE.md` is already auto-loaded and holds the canonical index.
   - Add a concrete `{{CURSOR_SPECIFIC_NOTE}}` for this project (e.g. preferred edit tool, subagent usage).
2. Copy skill templates to `.cursor/skills/` — **directory name must match the `name` frontmatter**:
   - `templates/cursor/skills/implement-feature/SKILL.md` → `.cursor/skills/{{PROJECT_SLUG}}-implement-feature/SKILL.md`
   - `templates/cursor/skills/review-pr/SKILL.md` → `.cursor/skills/{{PROJECT_SLUG}}-review-pr/SKILL.md`
   - `templates/cursor/skills/release-check/SKILL.md` → `.cursor/skills/{{PROJECT_SLUG}}-release-check/SKILL.md`
   - Fill `{{PROJECT_SLUG}}`, `{{PROJECT_NAME}}`, and `{{PROJECT_SPECIFIC_INSTRUCTIONS}}` per project where applicable.
3. Tell the user: `.cursor/rules/project-context.mdc` applies to Agent (Chat) only — not Tab or Inline Edit. Skills are discovered at startup; invoke with `/{{PROJECT_SLUG}}-implement-feature` etc. or let the agent match by description.

### 6. Verify & summarize

1. Check that `AGENTS.md`, `CLAUDE.md`, `opencode.jsonc`, and all `.ai/` files exist and contain the right content.
2. Confirm `CLAUDE.md` is a **real file** (not a symlink): `test -f CLAUDE.md && ! test -L CLAUDE.md`.
3. Confirm the `.gitignore` block is present and not duplicated.
4. Confirm `.claude/hooks/block-dangerous.sh` and `.claude/hooks/post-edit-check.sh` are executable.
5. If Cursor was configured: confirm `.cursor/rules/project-context.mdc` exists with `alwaysApply: true` and does **not** duplicate the `.ai/` file list (index lives in `CLAUDE.md`).
6. Remind the user to rename `.claude/settings-example.json` → `.claude/settings.json` (or merge into existing settings.json) — the hooks won't fire until this is done.
7. Print a tree of everything created/changed and the backup location (if any).
8. Next steps: review `.ai/` files, put personal overrides in `AGENTS.local.md` / `CLAUDE.local.md`, apply the settings.json hooks if not done yet, and commit (shared config is tracked; `*.local.md`, `settings.local.json`, and `.opencode/` are not).

---

## Principles (don't violate these)

- **One knowledge source per topic.** Each `.ai/` file owns one domain. If updating the build command means touching two files, the architecture is broken.
- **Thin entry points.** AGENTS.md and CLAUDE.md point to `.ai/`, never duplicate its content.
- **Never silently overwrite.** Back up existing config to `.ai-init-backup/` and report it.
- **Concrete over generic.** A repo map with real dir names and the actual test command beats a polished template full of placeholders. If you can't determine something, ask or leave a clearly-marked `TODO:` rather than inventing it.
- **Confirm before writing.** Tool choice (step 2b) → .ai/ drafts (step 3) → user review → write.
- **Cursor is optional.** Never generate `.cursor/` without explicit user confirmation. Cursor reads `AGENTS.md` + `CLAUDE.md` without it.