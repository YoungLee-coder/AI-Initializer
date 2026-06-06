# IDE adapter reference

Exact path, format, and behavior for every supported AI tool. **Adapters are thin**: they name `AGENTS.md` as the source of truth and add only that tool's always-on rules (a few lines). Never paste AGENTS.md content into an adapter.

Starter files live in `templates/ide/`. `<project>` = a short slug of the repo name. `<always-on rules>` = 2–6 of the most important project rules pulled from AGENTS.md (the ones an agent must never violate), restated tersely.

---

## Reads AGENTS.md natively → create nothing

| Tool | What it reads | Action |
|---|---|---|
| **Codex** (OpenAI) | `AGENTS.md` at repo root | None. Mention in summary that Codex already reads AGENTS.md. |
| **opencode** | `AGENTS.md` (and `AGENTS.local.md`) | None. Same — already covered. |

Creating extra files for these would just be drift waiting to happen.

---

## Symlink to the source → reuse, don't copy

| Tool | File | How |
|---|---|---|
| **Gemini CLI** | `GEMINI.md` | `ln -s AGENTS.md GEMINI.md` from repo root. Gemini reads `GEMINI.md`; symlinking keeps it identical to the source. Fallback if no symlinks: a `GEMINI.md` whose body is a one-line pointer to AGENTS.md. |

---

## Thin adapter files → pointer + always-on rules

### Cursor — `.cursor/rules/<project>.mdc`

MDC = Markdown + YAML frontmatter. `alwaysApply: true` makes it a persistent rule.

```mdc
---
description: <project> project rules — source of truth is AGENTS.md
alwaysApply: true
---

# <project> rules

The full project guide is **AGENTS.md** at the repo root. Read it before non-trivial work.

Always-on rules:
- <always-on rule 1>
- <always-on rule 2>
- <always-on rule 3>
```

Note: recent Cursor also auto-reads root `AGENTS.md`, but a `.mdc` with `alwaysApply` guarantees the key rules are always in context. Keep it short.

### Windsurf — `.windsurf/rules/<project>.md`

Same content as the Cursor adapter, Windsurf's path. (Older Windsurf used a single `.windsurfrules` file at root; prefer `.windsurf/rules/` on current versions. If the project already has `.windsurfrules`, update that instead.)

### GitHub Copilot — `.github/copilot-instructions.md`

Plain Markdown, no frontmatter. Copilot injects it into Chat/agent context.

```md
# Copilot instructions for <project>

The complete guide is **AGENTS.md** at the repo root — defer to it.

Key rules:
- <always-on rule 1>
- <always-on rule 2>
```

### Cline — `.clinerules`

Plain Markdown (a file, or a `.clinerules/` directory of files). Same pointer + rules shape as Copilot.

---

## Adapter content checklist

For every adapter you generate:
- [ ] States that `AGENTS.md` is the source of truth.
- [ ] Lists only 2–6 always-on rules, restated tersely (not copied wholesale).
- [ ] Contains no build commands / repo map / verification steps — those live in AGENTS.md only.
- [ ] Uses the project's real name and real rules, not the template placeholders.
