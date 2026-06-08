# AI Initializer

A reusable [agent skill](https://github.com/vercel-labs/skills) that scaffolds a **dual-entry-point AI configuration** into any project.

Two thin entry files — `AGENTS.md` (opencode) and `CLAUDE.md` (Claude Code) — point to shared knowledge in `.ai/`. Both tools read the same content, zero duplication, one place to edit per topic.

> 一个可复用的 **skill**：把双入口 AI 配置架构搭进任意项目。`AGENTS.md` 和 `CLAUDE.md` 是薄入口，项目知识放在 `.ai/` 目录，Claude Code 和 opencode 读同一份内容，零重复，一处维护。

---

## Install

The skill is distributed through [`npx skills`](https://github.com/vercel-labs/skills) — GitHub *is* the registry, no npm publish needed:

```bash
npx skills add YoungLee-coder/AI-Initializer
```

This installs the skill into `.claude/skills/ai-initializer/` (or your agent's skills dir). Add `-g` for a global (user-level) install:

```bash
npx skills add YoungLee-coder/AI-Initializer -g
```

> 通过 `npx skills add` 安装，GitHub 即注册表，无需发布 npm 包。`-g` 装到用户级，全局可用。

## Use

In the project you want to configure, ask your agent:

```
初始化AI配置        # or: set up AGENTS.md / scaffold AI config / init agents config
```

The skill then:

1. **Analyzes the codebase** — language, build/test/lint/format commands, directory layout, test framework, installed formatters, safety surfaces, response language.
2. **Drafts `.ai/` content** — 6 focused files (project, architecture, coding-style, workflow, testing, security) — and **shows them to you to confirm/edit**.
3. **Writes entry points** — thin `AGENTS.md` + `CLAUDE.md` (both point to `.ai/`) + `opencode.jsonc` (with `instructions` field) + `.gitignore` block.
4. **Adds `.claude/` automation** — block-dangerous hook, post-edit-check hook, 3 subagents, 3 starter skills, `settings-example.json` (rename to `settings.json` to activate).
5. **Verifies & summarizes** what it created.

Existing AI config is **backed up to `.ai-init-backup/`**, never silently overwritten.

## What it generates

```
AGENTS.md                      # thin entry for opencode (tracked)
CLAUDE.md                      # thin entry for Claude Code (tracked, real file)
opencode.jsonc                  # opencode config: instructions → .ai/ files (tracked)
.ai/                            # shared project knowledge (tracked)
  project.md                    # project background, response language
  architecture.md                # repository map, hotspot ownership
  coding-style.md                # conventions, helpers, gotchas
  workflow.md                    # commands, verification, release flow
  testing.md                    # test strategy, per-change verification
  security.md                    # safety rules (optional — only if applicable)
.gitignore                     # + block: *.local.md, settings.local.json, .opencode/
.claude/
  settings-example.json      # hook config (rename to settings.json to activate)
  hooks/block-dangerous.sh      # blocks rm -rf /, force push, DROP TABLE, etc.
  hooks/post-edit-check.sh      # formats + lightweight lint/typecheck after edits
  agents/code-reviewer.md      # project-tailored review subagent
  agents/security-auditor.md   # security audit subagent (optional)
  agents/architect.md          # architectural review subagent
  skills/implement-feature/     # feature implementation workflow (starter)
  skills/review-pr/             # PR review workflow (starter)
  skills/release-check/         # release readiness workflow (starter)
```

## How it works

| Component | What it does |
|---|---|
| **AGENTS.md** | Thin pointer for opencode: lists `.ai/` files + version marker |
| **CLAUDE.md** | Thin pointer for Claude Code: lists `.ai/` files + Claude-specific notes |
| **opencode.jsonc** | `instructions` field explicitly loads `.ai/` files into context |
| **`.ai/` files** | The real knowledge — project, architecture, conventions, commands, tests, security |
| **block-dangerous.sh** | PreToolUse hook: blocks catastrophic commands before execution |
| **post-edit-check.sh** | PostToolUse hook: formats file + runs lightweight checks after edits |
| **Subagents** | Read-only auditors tailored to this repo's specific recurring mistakes |

## Why this shape

See [`skills/ai-initializer/references/architecture.md`](skills/ai-initializer/references/architecture.md) for the full rationale. The short version:

- **Two thin entries beat a symlink.** `CLAUDE.md` is a real file (not a symlink) — more robust, can contain Claude-specific notes.
- **Shared `.ai/` beats a monolithic file.** Focused files are easy to scan, easy to edit independently, fewer merge conflicts.
- **opencode.jsonc `instructions` is native.** Guaranteed loading mechanism, not a hope that the agent reads a file list.
- **One knowledge source per topic.** If updating a build command means touching two files, the architecture is broken.

## Repository layout

```
skills/ai-initializer/
  SKILL.md                     # the 6-phase workflow the agent follows
  references/                  # architecture, .ai/ guide, settings merge, version changelog
  templates/                   # entry points, .ai/ skeletons, opencode.jsonc, .claude config
```

## Credit

The architecture was originally inspired by [tw93/Mole](https://github.com/tw93/Mole). Packaging follows [vercel-labs/skills](https://github.com/vercel-labs/skills).