# AI Initializer

A reusable [agent skill](https://github.com/vercel-labs/skills) that scaffolds a **single-source-of-truth AI configuration** into any project — modeled on how [tw93/Mole](https://github.com/tw93/Mole) organizes its AI setup.

One `AGENTS.md` is the shared brain. Every AI tool — Claude Code, Cursor, Windsurf, Copilot, Cline, Gemini, Codex, opencode — reads it through a **thin adapter**, so there's exactly one place to edit and nothing drifts.

> 一个可复用的 **skill**：把 Mole 的 AI 配置架构（单一真源 `AGENTS.md` + 各 IDE 薄适配）一键搭进任意项目。所有 AI 工具读同一份 `AGENTS.md`，只有一处需要维护，永不漂移。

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

1. **Analyzes the codebase** — language, build/test/lint/format commands, directory layout, test framework, installed formatters.
2. **Drafts `AGENTS.md`** from that analysis and **shows it to you to confirm/edit**.
3. **Wires the Claude adapter** — `CLAUDE.md` → `AGENTS.md` symlink + a `.gitignore` block for `*.local.md`.
4. **Asks which IDEs you use** and generates a thin adapter for each.
5. **Adds `.claude/` automation** — a format-on-edit hook and a project-tailored `code-reviewer` subagent.
6. **Verifies & summarizes** what it created.

Existing AI config is **backed up to `.ai-init-backup/`**, never silently overwritten.

## What it generates

```
AGENTS.md                      # single source of truth (tracked)
CLAUDE.md            -> AGENTS.md   (symlink)
.gitignore                     # + block: ignore *.local.md & settings.local.json
.claude/
  settings.json                # PostToolUse format-on-edit hook
  hooks/format-on-edit.sh      # dispatches by extension to installed formatters
  agents/code-reviewer.md      # project-tailored review subagent
<per chosen IDE>               # thin adapters (see table below)
```

## IDE adapters

| Tool | What it gets | Reads AGENTS.md natively? |
|---|---|---|
| Claude Code | `CLAUDE.md` → `AGENTS.md` symlink | via symlink |
| Codex | *(nothing)* | ✅ yes |
| opencode | *(nothing)* | ✅ yes |
| Gemini CLI | `GEMINI.md` → `AGENTS.md` symlink | via symlink |
| Cursor | `.cursor/rules/<project>.mdc` | thin adapter |
| Windsurf | `.windsurf/rules/<project>.md` | thin adapter |
| GitHub Copilot | `.github/copilot-instructions.md` | thin adapter |
| Cline | `.clinerules` | thin adapter |

Adapters are **thin** — a pointer to `AGENTS.md` plus a few always-on rules. The content lives in `AGENTS.md` and only there.

## Why this shape

See [`skills/ai-initializer/references/mole-architecture.md`](skills/ai-initializer/references/mole-architecture.md) for the full rationale. The short version: writing the same project knowledge into every tool's config rots immediately. One source of truth + thin adapters means one place to edit, works for whatever tool each teammate uses, and `AGENTS.md` is the emerging cross-tool standard.

## Repository layout

```
skills/ai-initializer/
  SKILL.md                     # the workflow the agent follows
  references/                  # architecture, IDE adapter specs, AGENTS.md guide
  templates/                   # AGENTS.md skeleton, .claude config, IDE adapter starters
```

## Credit

The architecture is lifted from [tw93/Mole](https://github.com/tw93/Mole). Packaging follows [vercel-labs/skills](https://github.com/vercel-labs/skills).
