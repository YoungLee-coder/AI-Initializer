# The dual-entry-point AI configuration architecture

This is the architecture `ai-initializer` scaffolds. Read it when a tradeoff isn't obvious.

## The core idea: thin entries, shared knowledge

AI coding tools each look for their own config file — Claude Code wants `CLAUDE.md`, opencode reads `AGENTS.md` (and can load additional files via `opencode.jsonc`). The naive approach is to write the same project knowledge into each one. It rots immediately: you fix a command in `CLAUDE.md`, forget to update `AGENTS.md`, and now two agents disagree.

The answer:

- **Two thin entry files.** `AGENTS.md` tells opencode where to find knowledge; `CLAUDE.md` tells Claude Code the same. Neither contains the knowledge itself.
- **Shared knowledge in `.ai/`.** Six focused files — project background, architecture, coding style, workflow, testing, security — are the real content. Both tools read these.
- **opencode loads `.ai/` natively.** The `instructions` field in `opencode.jsonc` lists the `.ai/` files, guaranteeing they're loaded into context.
- **Claude Code reads `.ai/` on instruction.** `CLAUDE.md` explicitly lists the `.ai/` files and says "read these before non-trivial work." Claude Code reliably follows this directive.
- **Cursor reads thin entries natively.** Root `AGENTS.md` and `CLAUDE.md` are auto-loaded. Unlike opencode, Cursor does not auto-inject `.ai/` files — an optional `.cursor/rules/project-context.mdc` (`alwaysApply: true`) reinforces on-demand reads.
- **Personal/machine-specific overrides go in `*.local.md`**, which are gitignored and never shared.

The test for whether you've done it right: **there is exactly one `.ai/` file for any given fact.** If updating the build command means touching two files, the architecture is broken.

## The layers

| Layer | File(s) | Tracked? | Role |
|---|---|---|---|
| opencode entry | `AGENTS.md` | yes | Thin pointer: version marker + `.ai/` file list |
| Claude Code entry | `CLAUDE.md` | yes | Thin pointer: `.ai/` file list + Claude-specific notes |
| opencode config | `opencode.jsonc` | yes | `instructions` field loads `.ai/` files into context |
| Shared knowledge | `.ai/project.md`, `.ai/architecture.md`, `.ai/coding-style.md`, `.ai/workflow.md`, `.ai/testing.md`, `.ai/security.md` | yes | The real content every agent needs |
| Personal overrides | `AGENTS.local.md`, `CLAUDE.local.md` | no (gitignored) | Machine-specific, secrets, scratch |
| Automation hooks | `.claude/settings-example.json` (rename to `settings.json` to activate) + `.claude/hooks/*.sh` | yes (example) / yes (hooks) | PreToolUse block-dangerous + PostToolUse post-edit-check |
| Specialized reviewers | `.claude/agents/*.md` | yes | Subagents with a narrow audit job (code-reviewer, security-auditor, architect) |
| Project skills | `.claude/skills/{{PROJECT_SLUG}}-*/SKILL.md` | yes | Repeatable workflows (`-implement-feature`, `-review-pr`, `-release-check`, `-remember`) |
| Cursor rules (optional) | `.cursor/rules/project-context.mdc` | yes | Thin `alwaysApply` pointer to `.ai/` — only if user uses Cursor |
| Ignore rules | `.gitignore` block | yes | Track shared config, ignore `*.local.md`, `settings.local.json`, `.opencode/` |

## What goes in each .ai/ file

See `ai-structure.md` for the fill guide. The standard files:

1. **project.md** — one paragraph: what it is, what makes it special. The response-language declaration.
2. **architecture.md** — repository map (every significant dir/file and its job). Hotspot ownership for intentionally-large files.
3. **coding-style.md** — conventions, helper-function usage, naming, gotchas that have bitten before.
4. **workflow.md** — the exact build/test/lint/format invocations. Per change-type verification steps. GitHub operations and release flow (when applicable).
5. **testing.md** — test framework, how to run one test, per-change test verification.
6. **security.md** — the non-negotiables for destructive/risky work. **Only created when applicable** — pure libraries and static sites often have none.

A small project uses fewer files. `security.md` is optional; `workflow.md` and `testing.md` can be terse if the project is simple.

## Why the block-dangerous hook

The `block-dangerous.sh` hook runs as a `PreToolUse` hook on `Bash` that blocks commands matching universally dangerous patterns (`rm -rf /`, `git push --force` to main, `DROP DATABASE`, etc.). It prevents catastrophic mistakes before they execute, not after. It returns exit 2 to block the tool call, exit 0 to allow.

## Why the post-edit-check hook

The `post-edit-check.sh` hook runs as a `PostToolUse` hook on `Edit|MultiEdit|Write` that does two things:

1. **Format** — dispatches to whichever formatter is installed for the file's extension (prettier, goimports, ruff, etc.). Keeps every AI edit consistent with the project's formatter without the agent remembering.
2. **Quick check** — runs lightweight lint/typecheck on the changed file (e.g. `ruff check`, `tsc --noEmit`, `go vet`, `shellcheck`). Advisory only — never blocks the edit on failure.

This replaces the old single-purpose `format-on-edit.sh`. One combined hook avoids two PostToolUse entries competing on the same matcher.

## Why specialized subagents

Specialized subagents encode bugs the project has *actually shipped before* — narrow, read-only auditors for a specific contract:

- **code-reviewer** — catches regressions and convention violations. Tailored to the project's specific recurring mistakes.
- **security-auditor** — catches security regressions (auth, secrets, destructive ops). Only created when `.ai/security.md` exists.
- **architect** — catches architectural regressions (layer violations, coupling, separation of concerns). Reviews against `.ai/architecture.md`.

A good project subagent is not "review my code" in general; it's a checklist of this repo's specific, expensive, recurring mistakes.

## Persistent memory

Facts agents should retain across sessions live in `.ai/` — not in entry points or duplicate Cursor rules.

- **`{{PROJECT_SLUG}}-remember` skill** — user invokes to add or update a convention, command, or gotcha. Routes to the correct `.ai/` file.
- **Proactive proposals** — during work, agents ask "Should I add this to `.ai/`?" when they notice a stable missing fact. Always confirm before writing.
- **Personal prefs** — `*.local.md` (gitignored), not `.ai/`.

See `memory-guide.md` for routing and scaffold touchpoints.

## Why two thin entry files beat a symlink

The old architecture used `CLAUDE.md → AGENTS.md` as a symlink. The new architecture uses two independent thin files. Why:

- **Symlinks are fragile.** They break on Windows, some git configs, and some cloud dev environments. A real file is always reliable.
- **Each tool gets native customization.** `CLAUDE.md` can have Claude-specific notes (e.g. "Always use Edit over Write"); `AGENTS.md` can have opencode-specific context. A symlink forces both tools to read the exact same text.
- **opencode has a native loading mechanism.** The `instructions` field in `opencode.jsonc` is more reliable than hoping the agent follows a "read these files" instruction in AGENTS.md. Using it guarantees the `.ai/` content is loaded.
- **No single-file bottleneck.** `.ai/` files can be edited independently by different team members. A monolithic AGENTS.md creates merge conflicts when two people update different sections simultaneously.

## Why this beats a single CLAUDE.md

- Works for Claude Code, opencode, and Cursor (with optional `.cursor/` layer), with no duplicated content.
- `.ai/` files are focused and easy to scan — one topic per file, not a wall of text.
- The `instructions` field in `opencode.jsonc` is a native, guaranteed mechanism — not a hope that the agent reads a file list.
- New tools that read `.ai/` (or AGENTS.md) need zero configuration — the knowledge is already there.