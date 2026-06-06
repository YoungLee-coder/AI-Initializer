# AGENTS.md structure guide

How to fill each section, and when to drop it. Modeled on Mole's AGENTS.md. **Concrete and project-specific beats complete-but-generic** — a half-filled guide with the real test command is more useful than a polished skeleton of placeholders.

Keep only the sections that apply. A small library might be just Project + Repository Map + Commands + Verification. A CLI that deletes files needs Critical Safety Rules. A published package needs Release.

---

## Always include

### Project
One short paragraph. What it is, who uses it, and the **one thing that shapes how you work on it**. Mole: "macOS cleanup tool … safety rules matter more than speed." Find that sentence for this project.

### Repository Map
Bullet per significant dir/file: `path/ — what lives here and its responsibility`. Read a file or two when a dir's purpose is ambiguous. Call out the entry point. This is the section agents use most — make it accurate.

### Commands
The exact invocations, copy-pasteable, in a code block. Build, test, run-one-test, lint, format, typecheck, dev. Pull from `package.json` scripts / `Makefile` / `justfile` / CI. Note any required env vars or flags (Mole: `MOLE_TEST_NO_AUTH=1`).

### Verification
Per change-type, what to run before committing. "Touched the API → run `X`. Docs only → check links." This is what lets an agent self-check instead of guessing. Tie entries to the Commands section.

---

## Include when relevant

### Critical Safety Rules
Only if the project has destructive or risky operations (file deletion, money, auth, migrations, prod access). The non-negotiables — phrased as "never do X / always route through Y." Skip entirely for a pure library or static site.

### Working Rules
Conventions an agent won't infer from the code: which helper to use instead of a raw primitive, formatting command, commit message rules (e.g. "no AI attribution trailers"), naming, known footguns. Include the project's recurring "gotchas" — bugs that have bitten before are gold here.

### Hotspot Ownership
For intentionally-large files that shouldn't be split on sight: name the file, what it owns, and which tests to run when touching it. Only worth it once the project has such files; skip for small repos.

### GitHub Operations
Issue-closing wording, PR conventions, label usage — anything about how this project interacts with GitHub that an agent should match.

### Release
Tag conventions, the release workflow trigger, changelog/notes format, pre-flight checklist. Include only if the user actually publishes releases. Mole's is large because release is its riskiest, most ritualized flow — match the project's actual process, don't import Mole's.

---

## Tone & style

- Imperative and terse. "Use `mole_delete` for removals," not "It is recommended that…".
- Real names, real commands, real paths. No `<your build command here>` left in the final file.
- Document **why** for non-obvious rules — a rule with a one-line reason gets followed; a bare rule gets ignored.
- If you genuinely can't determine something, leave a visible `TODO: <question>` rather than inventing a plausible-but-wrong answer. The user fills it in review.

## Header note (copy verbatim into the generated AGENTS.md)

> This file is the shared source of truth for any AI agent working on this repo (Claude Code, Codex, Cursor, etc.). `CLAUDE.md` is a symlink to this file. Put machine-specific or personal overrides in `AGENTS.local.md` / `CLAUDE.local.md`; both are gitignored.
