# The Mole AI configuration architecture

This is the model `ai-initializer` reproduces. Read it when a tradeoff isn't obvious.

## The core idea: one brain, many thin adapters

AI coding tools each look for their own config file — Claude Code wants `CLAUDE.md`, Cursor reads `.cursor/rules/`, Copilot reads `.github/copilot-instructions.md`, Gemini reads `GEMINI.md`, and Codex/opencode read `AGENTS.md`. The naive approach is to write the same project knowledge into each one. It rots immediately: you fix a command in `CLAUDE.md`, forget the Cursor rule, and now two agents disagree.

Mole's answer:

- **`AGENTS.md` is the single source of truth.** All shared project knowledge lives here and nowhere else.
- **`CLAUDE.md` is a symlink to `AGENTS.md`.** Claude Code reads the exact same bytes.
- **Tools that read `AGENTS.md` natively (Codex, opencode) need no file at all.**
- **Other tools get a thin adapter** — a few lines that say "the source of truth is AGENTS.md" plus that tool's always-on rules. Never a copy.
- **Personal/machine-specific overrides go in `*.local.md`**, which are gitignored and never shared.

The test for whether you've done it right: **there is exactly one place to edit any given fact.** If updating the build command means touching two files, the architecture is broken.

## The layers

| Layer | File(s) | Tracked? | Role |
|---|---|---|---|
| Source of truth | `AGENTS.md` | yes | Everything every agent needs to know |
| Claude adapter | `CLAUDE.md` → `AGENTS.md` | yes (symlink) | Claude Code reads the source |
| Personal overrides | `AGENTS.local.md` / `CLAUDE.local.md` | no (gitignored) | Machine-specific, secrets, scratch |
| IDE adapters | `.cursor/rules/*.mdc`, `.windsurf/rules/*.md`, `.github/copilot-instructions.md`, `.clinerules`, `GEMINI.md` | yes | Thin pointers + always-on rules per tool |
| Automation | `.claude/settings.json` + `.claude/hooks/*.sh` | yes | e.g. format-on-edit on every save |
| Specialized reviewers | `.claude/agents/*.md` | yes | Subagents with a narrow audit job |
| Project skills | `.claude/skills/*/SKILL.md` | yes | Repeatable project workflows (e.g. release) |
| Ignore rules | `.gitignore` block | yes | Track shared config, ignore `*.local.md` & `settings.local.json` |

## What goes in AGENTS.md (Mole's sections)

See `agents-md-structure.md` for the fill guide. Mole's actual sections:

1. **Project** — one paragraph: what it is, what makes it special (Mole: "safety rules matter more than speed").
2. **Repository Map** — every significant dir/file and its job.
3. **Commands** — the exact build/test/lint/dry-run invocations.
4. **Critical Safety Rules** — the non-negotiables for destructive/risky work.
5. **Working Rules** — conventions, helper-function usage, gotchas.
6. **Hotspot Ownership** — intentionally-large files, what they own, which tests to run when touching them.
7. **Verification** — per change-type, exactly what to run before committing.
8. **GitHub Operations / Release** — issue-closing wording, tag flow, release-notes format.

A small project uses a fraction of these. Drop what doesn't apply rather than padding.

## Why the format-on-edit hook

Mole wires a `PostToolUse` hook on `Edit|MultiEdit|Write` that formats the just-touched file. It keeps every AI edit consistent with the project's formatter without the agent having to remember. The generic version here detects the formatter by file extension at runtime and never blocks the edit on failure.

## Why specialized subagents

Mole ships `safety-reviewer` and `bash32-portability-reviewer` — narrow, read-only auditors that encode bugs the project has *actually shipped before*. The lesson: a good project subagent is not "review my code" in general; it's a checklist of this repo's specific, expensive, recurring mistakes. Tailor `code-reviewer.md` accordingly, and add a `safety-reviewer` when the project has a real destructive-action contract.

## Why this beats a single CLAUDE.md

- Works for whatever tool each teammate uses, with no duplicated content.
- `AGENTS.md` is the emerging cross-tool standard; you're not betting on one vendor.
- New tools usually need just one more thin adapter, not a rewrite.
