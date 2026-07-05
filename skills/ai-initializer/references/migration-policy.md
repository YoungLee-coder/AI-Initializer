# Migration policy

How ai-initializer upgrades existing scaffolds. Read this at the start of step 1a in `SKILL.md`.

## Constants (update when shipping a new scaffold version)

| Constant | Value | Meaning |
|---|---|---|
| **Current version** | `4` | Latest `<!-- ai-init-version: N -->` in `AGENTS.md` |
| **Migration window** | `2` | Number of **incremental** version bumps we maintain |

**Minimum version for incremental upgrade** = current version − migration window → **v2** (when current is 4).

Versions **below** that threshold (v1, unversioned monolithic installs, or missing marker with legacy layout) use **full re-scaffold** — not a chained migration path.

## Two upgrade paths

| Path | When | Doc |
|---|---|---|
| **Incremental** | Detected version ≥ minimum incremental version, and < current | `references/migrations/v{N}-to-v{N+1}.md` — apply in order |
| **Full re-scaffold** | Version < minimum, no version marker, or hand-written legacy layout | `references/migrations/full-rescaffold.md` |

## Incremental upgrade algorithm

1. Read detected version `V` from `AGENTS.md`.
2. If `V >= current` → latest (offer refresh only; step 1 in `SKILL.md`).
3. If `V < current - migration_window` → **full re-scaffold** (do not chain old migration files).
4. Otherwise, for each `N` from `V` to `current - 1`:
   - Read `references/migrations/v{N}-to-v{N+1}.md`
   - Summarize changes for the user; get confirmation once for the whole batch (or per step if the user prefers)
   - Execute the migration
5. After the last migration, version marker must be `current`.

## Maintaining migrations (skill authors)

When bumping scaffold to version **N+1**:

1. Add `references/migrations/v{N}-to-v{N+1}.md` with the delta only.
2. Update `version-changelog.md` and `SKILL.md` current version constant.
3. **Prune:** delete migration files where the *source* version is < `N+1 - migration_window`.
   - Example at v5 with window 2: keep `v3-to-v4.md` and `v4-to-v5.md`; delete `v2-to-v3.md`.
4. Users on pruned source versions automatically fall through to full re-scaffold.

`SKILL.md` step 1 must **not** grow a new subsection per version — only this policy and per-bump migration files change.

## What we always preserve

- **`.ai/` content** — project knowledge; never discard during upgrade.
- **Active `.claude/settings.json`** — merge hooks; do not overwrite blindly (see `settings-merge-guide.md`).
- **User-edited subagents** — if customized beyond template defaults, merge into new templates; otherwise refresh from template.

Everything else (thin entry points, hooks, skill paths, optional `.cursor/`) may be regenerated from latest templates.
