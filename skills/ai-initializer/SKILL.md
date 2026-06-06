---
name: ai-initializer
description: Scaffold a Mole-style AI configuration architecture into any project — a single source-of-truth AGENTS.md, a CLAUDE.md symlink, gitignored local overrides, thin per-IDE adapters (Cursor / Windsurf / Copilot / Cline / Gemini / Codex / opencode), and .claude automation (format-on-edit hook, code-reviewer subagent). Use when the user asks to 初始化AI配置 / 配置AGENTS.md / 搭建AI架构 / 给项目做AI初始化 / set up AGENTS.md / scaffold AI config / init agents config / Mole-style AI setup, or wants one shared AI guide that every AI IDE/agent reads.
---

# AI Initializer

Scaffold the **single-source-of-truth + thin per-IDE adapter** AI configuration that [tw93/Mole](https://github.com/tw93/Mole) uses, into the current project. One `AGENTS.md` is the shared brain; every AI tool reads it through a thin adapter, so there is exactly one place to edit and nothing drifts.

## What gets created

```
AGENTS.md                      # single source of truth (tracked)
CLAUDE.md            -> AGENTS.md   (symlink)
AGENTS.local.md                # personal overrides (gitignored, not created — documented)
.gitignore                     # +block: ignore *.local.md & settings.local.json
.claude/
  settings.json                # PostToolUse format-on-edit hook
  hooks/format-on-edit.sh      # dispatches by file extension to installed formatters
  agents/code-reviewer.md      # project-tailored review subagent
<per chosen IDE>               # thin adapters — see step 5
```

## Files in this skill

- `templates/AGENTS.md.template` — the skeleton to fill from codebase analysis.
- `templates/gitignore-block.txt` — appended to the project `.gitignore`.
- `templates/claude/` — `settings.json`, `hooks/format-on-edit.sh`, `agents/code-reviewer.md`.
- `templates/ide/` — one starter per IDE adapter.
- `references/mole-architecture.md` — the model and why it's shaped this way. Read if unsure about a tradeoff.
- `references/agents-md-structure.md` — what each AGENTS.md section is for and when to drop it.
- `references/ide-adapters.md` — exact file path, format, and "reads AGENTS.md natively?" for every supported IDE.

Resolve template paths relative to **this SKILL.md's own directory** (the skill is installed at `.claude/skills/ai-initializer/`). Read a template, fill it, then write the result to the target path in the project root.

---

## Workflow

Work through these phases in order. Keep the user in the loop at step 3 (draft) and step 5 (IDE choice) — do not write the whole tree silently.

### 1. Preconditions & backup

1. Confirm you are at the **project root** (a `.git` exists, or ask). All paths below are relative to it.
2. Detect existing AI config that you might overwrite: `AGENTS.md`, `CLAUDE.md`, `.cursor/`, `.windsurf/`, `.clinerules`, `GEMINI.md`, `.github/copilot-instructions.md`, `.claude/settings.json`.
3. If any exist, **do not silently overwrite**. Move conflicting files to `.ai-init-backup/<timestamp>/` first and tell the user what was moved. If an `AGENTS.md` already exists with real content, offer to merge into it instead of replacing.

### 2. Analyze the codebase (auto)

Gather the facts that fill `AGENTS.md`. Prefer reading config files over guessing:

- **Language(s) & package manager**: `package.json`, `go.mod`, `pyproject.toml` / `requirements.txt`, `Cargo.toml`, `Gemfile`, `pom.xml`, `composer.json`, etc.
- **Commands**: build / test / lint / format / dev / typecheck. Pull from `package.json` `scripts`, `Makefile`, `Taskfile`, `justfile`, CI workflows. Record the exact invocation.
- **Repository map**: top-level dirs and the role of each (read a couple of files per dir if the name is ambiguous).
- **Test framework & how to run one test** (not just the whole suite).
- **Installed formatters** (for the hook): check which of `prettier`, `eslint --fix`, `gofmt`/`goimports`, `shfmt`, `ruff`/`black`, `rustfmt`, `clang-format` are available (in `package.json` deps, on `PATH`, or in config files). The hook self-detects at runtime too, but note what's present.
- **Safety-critical surfaces** (optional): destructive operations, auth, migrations, money — anything where "be careful" rules belong. Many projects have none; that's fine.
- **Release / GitHub flow** (optional): tag conventions, release workflow, changelog format.

### 3. Draft AGENTS.md and confirm

Fill `templates/AGENTS.md.template` from step 2, using `references/agents-md-structure.md` to decide which sections to keep. **Drop sections that don't apply** (no release process → no Release section; no destructive ops → no Critical Safety Rules). Keep it concrete and project-specific — generic filler is worse than nothing.

**Show the draft to the user and incorporate edits before writing it to disk.**

### 4. Wire the Claude adapter + gitignore

1. Write the confirmed `AGENTS.md` to the project root.
2. Create the symlink: `ln -s AGENTS.md CLAUDE.md` (run from project root). On a filesystem without symlinks (rare; e.g. some Windows setups), fall back to writing `CLAUDE.md` containing a single line pointing readers to `AGENTS.md`, and tell the user.
3. Append `templates/gitignore-block.txt` to the project `.gitignore` (create it if absent). Don't duplicate lines that already exist.

### 5. Detect & confirm IDEs, then generate thin adapters

List the IDE traces you detected in step 1, then **ask the user which AI tools they actually use** (multi-select). For each chosen tool, generate its adapter from `templates/ide/` and `references/ide-adapters.md`:

| Tool | Adapter | Notes |
|---|---|---|
| **Cursor** | `.cursor/rules/<project>.mdc` | `alwaysApply: true` frontmatter; points to AGENTS.md + a few always-on project rules |
| **Windsurf** | `.windsurf/rules/<project>.md` | same content, Windsurf path |
| **GitHub Copilot** | `.github/copilot-instructions.md` | short pointer + key rules |
| **Cline** | `.clinerules` | short pointer + key rules |
| **Gemini CLI** | `GEMINI.md` → symlink to `AGENTS.md` | native file name, reuse the source |
| **Codex** | *(none)* | reads `AGENTS.md` natively — create nothing, just say so |
| **opencode** | *(none)* | reads `AGENTS.md` natively — create nothing, just say so |

**Adapters stay thin.** They reference `AGENTS.md` as the source of truth and only add that tool's always-on rules (a handful of lines). Never copy the whole AGENTS.md into an adapter — duplication is exactly what this architecture avoids.

### 6. Automation (.claude/)

1. Copy `templates/claude/settings.json` → `.claude/settings.json` (merge if one already exists — preserve the user's other hooks/permissions).
2. Copy `templates/claude/hooks/format-on-edit.sh` → `.claude/hooks/format-on-edit.sh` and `chmod +x` it. It dispatches by file extension to whichever formatters are installed and fails silently — no project-specific edits needed.
3. Fill `templates/claude/agents/code-reviewer.md` for the project's language/stack (review focus, what to flag, which tests to run) → `.claude/agents/code-reviewer.md`. If the project has a real safety contract (destructive ops, auth), tailor a `safety-reviewer` instead/as well, like Mole does.
4. Leave `.claude/skills/` for the user to add project skills later (optional — mention it).

### 7. Verify & summarize

1. `ls -la CLAUDE.md` (and `GEMINI.md` if created) → confirm the symlink resolves to `AGENTS.md`.
2. Confirm the `.gitignore` block is present and not duplicated.
3. Print a tree of everything created/changed and the backup location (if any).
4. Next steps for the user: review `AGENTS.md`, put personal overrides in `AGENTS.local.md`, run the format hook by editing a file, and commit (the shared config is tracked; `*.local.md` and `settings.local.json` are not).

---

## Principles (don't violate these)

- **One source of truth.** `AGENTS.md` holds the content. Everything else points at it. If you're tempted to write the same rule in two files, you're doing it wrong.
- **Thin adapters.** Per-IDE files are pointers + a few always-on rules, never a copy of AGENTS.md.
- **Never silently overwrite.** Back up existing config to `.ai-init-backup/` and report it.
- **Concrete over generic.** A repo map with real dir names and the actual test command beats a polished template full of placeholders. If you can't determine something, ask or leave a clearly-marked `TODO:` rather than inventing it.
- **Confirm before writing the big file.** AGENTS.md draft → user review → write. IDE set → user choice → generate.
