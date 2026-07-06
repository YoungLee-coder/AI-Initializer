# Cursor adapter guide

How ai-initializer integrates with [Cursor](https://cursor.com). Read this when generating or upgrading the optional `.cursor/` layer.

## What Cursor reads natively (no adapter needed)

| File | Auto-loaded? | Role |
|---|---|---|
| `AGENTS.md` (root) | Yes | Thin opencode entry — points to `CLAUDE.md` for `.ai/` index (avoids duplicating the list in Cursor) |
| `CLAUDE.md` (root) | Yes, every chat | **Canonical** `.ai/` file index + read-before-work directive |
| `.claude/skills/*/SKILL.md` | Discovered at startup | Project workflows (implement-feature, review-pr, release-check) — shared with Claude Code |

Cursor does **not** auto-inject `.ai/*.md` the way opencode's `opencode.jsonc` `instructions` field does. The agent must read `.ai/` files on demand (or be instructed to via rules).

Official docs: [Rules](https://cursor.com/docs/context/rules), [Skills](https://cursor.com/docs/skills), [CLI using Agent](https://cursor.com/docs/cli/using).

## Optional `.cursor/` layer

When the user confirms they use Cursor, generate:

```
.cursor/
  rules/
    project-context.mdc     # alwaysApply: true — thin pointer to .ai/
```

Do **not** scaffold `.cursor/skills/`. Workflows belong in `.claude/skills/{{PROJECT_SLUG}}-*/` — Cursor discovers them at startup without a duplicate copy. Use `{{PROJECT_SLUG}}-remember` to add facts to `.ai/`; agents propose saving stable conventions with user confirmation.

### `.cursor/rules/project-context.mdc`

- Source: `templates/cursor/rules/project-context.mdc.template`
- `alwaysApply: true` — reinforces "read `.ai/` before non-trivial work"
- **Does not repeat the `.ai/` file list** — points to `CLAUDE.md` (already auto-loaded by Cursor) to avoid triple duplication with `AGENTS.md`
- Contains Cursor-specific notes only — never duplicates `.ai/` content

## Token / duplication notes (Cursor)

Cursor auto-loads **both** root `AGENTS.md` and `CLAUDE.md` every chat. To avoid repeating the same `.ai/` file list twice (or three times with `.cursor/rules/`):

| File | What it carries |
|---|---|
| `CLAUDE.md` | **Canonical** `.ai/` file index + "read before non-trivial work" |
| `AGENTS.md` | opencode pointer only — defers file index to `CLAUDE.md`; `opencode.jsonc` still loads `.ai/` natively |
| `.cursor/rules/project-context.mdc` | Cursor-specific notes only — defers file index to `CLAUDE.md` |

This adds ~100–150 tokens from the short `AGENTS.md` pointer, not a second full bullet list (~200+ tokens). The heavy `.ai/` content is still read on demand, not auto-injected.

## When to skip Cursor config

- User does not use Cursor
- User prefers relying on auto-loaded `AGENTS.md` + `CLAUDE.md` only (minimal setup)
- Existing `.cursor/` config from another source — back up first, offer merge vs replace

## Upgrade / migration notes

See `migration-policy.md` and `migrations/` for routing. Legacy installs (v1 or out-of-window) use **full re-scaffold** — preserve `.ai/`, do not blindly delete `.cursor/rules/`; ask about Cursor during step 2b and replace with thin `project-context.mdc` if confirmed.
- **Existing ai-initializer Cursor rules**: if `project-context.mdc` already points to `.ai/`, refresh only if templates changed.
- **Legacy `.cursor/skills/`** (v3–v4): optional cleanup per `migrations/v4-to-v5.md` — do not delete user-added skills.
- **Conflicts**: move non-ai-initializer `.cursor/` content to `.ai-init-backup/<timestamp>/` before overwriting.

## Principles

- **`.ai/` is the knowledge source.** `.cursor/rules/` is a thin adapter, same as `.claude/` hooks/agents.
- **No duplication.** If a fact lives in `.ai/workflow.md`, the Cursor rule only says "read `.ai/workflow.md`" — it does not copy the build command.
- **Optional, user-confirmed.** Always ask before generating `.cursor/` (see SKILL.md step 2b).
