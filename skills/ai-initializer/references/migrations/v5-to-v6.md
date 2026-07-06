# v5 → v6

Apply when `AGENTS.md` has `<!-- ai-init-version: 5 -->`.

## What changed

Version 6 adds **persistent memory**: a `{{PROJECT_SLUG}}-remember` skill and proactive "should I save this to `.ai/`?" behavior in entry points.

## Steps

1. **Bump version marker** — `<!-- ai-init-version: 6 -->` on `AGENTS.md` (and `CLAUDE.md` if it carries the marker).
2. **Add remember skill** — copy `templates/claude/skills/remember/SKILL.md` → `.claude/skills/{{PROJECT_SLUG}}-remember/SKILL.md`; fill `{{PROJECT_SLUG}}`, `{{PROJECT_NAME}}`, optional `{{PROJECT_SPECIFIC_INSTRUCTIONS}}`.
3. **Refresh thin entry points** from templates (proactive memory lines only — do not replace custom tool notes):
   - `CLAUDE.md` — add proactive memory bullet if missing
   - `.cursor/rules/project-context.mdc` — same, if Cursor is configured
4. **Append to `.ai/project.md`** if no Persistent memory section:

   ```markdown
   ## Persistent memory

   Shared facts live in `.ai/` files. Add or update via `/{{PROJECT_SLUG}}-remember` or ask to "remember this." Agents propose saving stable conventions — confirm before writing.
   ```

5. **Optional:** refresh starter skills from templates if the user wants the one-line proactive reminder added.
