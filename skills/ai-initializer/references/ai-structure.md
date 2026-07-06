# .ai/ directory structure guide

How to fill each `.ai/` file, and when to skip it. **Concrete and project-specific beats complete-but-generic** — a half-filled guide with the real test command is more useful than a polished skeleton of placeholders.

Create only the files that apply. A small library might need just `.ai/project.md` + `.ai/architecture.md` + `.ai/workflow.md` + `.ai/testing.md`. A CLI that deletes files needs `.ai/security.md`. A published package needs a Release section in `.ai/workflow.md`.

---

## Section mapping (old → new)

The old monolithic `AGENTS.md` sections now live in focused `.ai/` files:

| Old AGENTS.md section | New .ai/ file | Notes |
|---|---|---|
| Project | `.ai/project.md` | Always include |
| Language | `.ai/project.md` | Always include |
| Repository Map | `.ai/architecture.md` | Always include |
| Commands | `.ai/workflow.md` | Always include |
| Critical Safety Rules | `.ai/security.md` | **Conditional** — only create if project has destructive/risky ops |
| Working Rules | `.ai/coding-style.md` | Always include (even if brief) |
| Hotspot Ownership | `.ai/architecture.md` | Conditional — only for intentionally-large files |
| Verification | `.ai/workflow.md` | Always include |
| GitHub Operations | `.ai/workflow.md` | Conditional — only if project-specific conventions exist |
| Release | `.ai/workflow.md` | Conditional — only if project publishes releases |

---

## Always create

### `.ai/project.md`

One short paragraph. What it is, who uses it, and the **one thing that shapes how you work on it**. Find that sentence for this project.

The **Language** subsection: one line. The language AI agents should use when responding. Example: "Respond in Chinese (zh-CN)." or "Respond in English." or "Respond in the same language as the user's prompt." Default is English if the user doesn't specify. This governs chat replies, commit messages, code comments suggested by the agent, and subagent output. It does not change the language of the code itself. This is a project-level preference stored in `.ai/project.md`; individuals can override it in `AGENTS.local.md` or `CLAUDE.local.md`.

**Persistent memory** subsection: one short paragraph pointing to `/{{PROJECT_SLUG}}-remember` and that agents propose saving stable conventions with user confirmation. See `templates/ai/project.md.template`.

### `.ai/architecture.md`

**Repository Map**: bullet per significant dir/file: `path/ — what lives here and its responsibility`. Read a file or two when a dir's purpose is ambiguous. Call out the entry point. This is the section agents use most — make it accurate.

**Hotspot Ownership** (conditional): for intentionally-large files that shouldn't be split on sight: name the file, what it owns, and which tests to run when touching it. Only worth it once the project has such files; skip the section for small repos.

### `.ai/workflow.md`

**Commands**: the exact invocations, copy-pasteable, in a code block. Build, test, run-one-test, lint, format, typecheck, dev. Pull from `package.json` scripts / `Makefile` / `justfile` / CI. Note any required env vars or flags.

**Verification**: per change-type, what to run before committing. "Touched the API → run `X`. Docs only → check links." This is what lets an agent self-check instead of guessing. Tie entries to the Commands section.

**GitHub Operations** (conditional): issue-closing wording, PR conventions, label usage — anything about how this project interacts with GitHub that an agent should match.

**Release** (conditional): tag conventions, the release workflow trigger, changelog/notes format, pre-flight checklist. Include only if the user actually publishes releases. Match the project's actual process — don't pad with generic steps that don't apply.

### `.ai/testing.md`

Test framework and how to run one test. "Vitest — `npx vitest run tests/foo.test.ts`" or "pytest — `pytest tests/test_foo.py`".

**Per-change verification**: tie each entry to the Verification section in `workflow.md`. "API change → run `vitest run tests/api/`. UI change → run `vitest run tests/components/`."

### `.ai/coding-style.md`

Conventions an agent won't infer from the code: which helper to use instead of a raw primitive, formatting command, commit message rules (e.g. "no AI attribution trailers"), naming, known footguns. Include the project's recurring "gotchas" — bugs that have bitten before are gold here.

If the project has no unusual conventions, keep it brief: "Follow standard [language] conventions. Prefer [formatter] for formatting. Commit messages: [style]."

---

## Conditional — create only when applicable

### `.ai/security.md`

Only if the project has destructive or risky operations (file deletion, money, auth, migrations, prod access). The non-negotiables — phrased as "never do X / always route through Y." Skip entirely for a pure library or static site.

**Important**: if `.ai/security.md` is not created, also:
- Remove it from `opencode.jsonc` `instructions` array
- Do not create `.claude/agents/security-auditor.md`

---

## Tone & style (applies to all .ai/ files)

- Imperative and terse. "Use `delete_item` for removals," not "It is recommended that…".
- Real names, real commands, real paths. No `<your build command here>` left in the final file.
- Document **why** for non-obvious rules — a rule with a one-line reason gets followed; a bare rule gets ignored.
- If you genuinely can't determine something, leave a visible `TODO: <question>` rather than inventing a plausible-but-wrong answer. The user fills it in review.

## Entry point notes (thin AGENTS.md and CLAUDE.md)

AGENTS.md and CLAUDE.md are thin — they contain only:
1. The version marker (`<!-- ai-init-version: N -->`) — on AGENTS.md only
2. **CLAUDE.md** holds the canonical `.ai/` file list and "read before non-trivial work" directive
3. **AGENTS.md** points to `CLAUDE.md` for the file index (avoids duplicating the list when Cursor loads both files)
4. Tool-specific notes (Claude-specific notes in CLAUDE.md; opencode.jsonc note in AGENTS.md)
5. A pointer to local overrides (`AGENTS.local.md` / `CLAUDE.local.md`)

They **never** duplicate content from `.ai/` files. If you're tempted to write the same rule in AGENTS.md and `.ai/security.md`, you're doing it wrong.

**Cursor (optional):** if the user confirmed Cursor in step 2b, `.cursor/rules/project-context.mdc` follows the same thin-pointer rules — defer the `.ai/` file index to `CLAUDE.md`, never copy `.ai/` content. Workflows stay in `.claude/skills/`. See `references/cursor-adapters.md`.