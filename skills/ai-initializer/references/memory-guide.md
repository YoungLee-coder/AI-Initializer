# Persistent memory guide

How ai-initializer scaffolds **project memory** — facts agents should retain across sessions.

## Design

- **Storage:** `.ai/` files only for shared project knowledge. One fact, one home — same rule as the rest of the architecture.
- **Invocation:** `{{PROJECT_SLUG}}-remember` skill (scaffolded in step 5). Users call `/{{PROJECT_SLUG}}-remember` or say "记住这个 / add to memory / save as rule."
- **Proactive capture:** Entry points (`CLAUDE.md`, `.cursor/rules/project-context.mdc`) and starter skills instruct agents to **propose** saving stable discoveries — always **confirm before writing**.

Personal preferences stay in gitignored `*.local.md`. Cursor-only tool habits stay in `project-context.mdc` notes — not in `.ai/`.

## Routing (skill authors / agents)

| Memory type | `.ai/` target |
|---|---|
| Conventions, naming, helpers, gotchas | `coding-style.md` |
| Commands, verification, release, GitHub | `workflow.md` |
| Tests | `testing.md` |
| Structure, hotspots | `architecture.md` |
| Safety | `security.md` (conditional) |
| Background, language | `project.md` |

Do not create a separate `memory.md` — route into the existing file for that domain.

## What counts as "propose memory"

**Propose** when the fact is:

- Stable (will apply to future work, not this task only)
- Missing from `.ai/` (grep or read first)
- Actionable for agents (command, convention, boundary, gotcha)

**Do not propose** for: one-off fixes, obvious from code, secrets (use local overrides), or duplicates of existing `.ai/` content.

## Scaffold touchpoints

| Artifact | Role |
|---|---|
| `templates/claude/skills/remember/SKILL.md` | User-invoked + proactive workflow |
| `templates/ai/project.md.template` | Short pointer to remember skill |
| `templates/CLAUDE.md.template` | Proactive proposal line |
| `templates/cursor/rules/project-context.mdc.template` | Same proactive line for Cursor |
| Starter skills (`implement-feature`, etc.) | Optional one-line reminder at end of workflow |

## Upgrade (v5 → v6)

Add the remember skill and refresh entry-point templates. Do not rewrite existing `.ai/` content — only append the Persistent memory section to `project.md` if missing.
