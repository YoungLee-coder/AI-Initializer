# Phase 8: Cross-Tool Config Translation — Detailed Instructions

## Purpose
Translate critical sections from AGENTS.md into formats expected by other AI coding tools. This ensures consistent behavior across Cursor, Windsurf, Cline, Codex, and Gemini. Keep translations minimal — never copy the entire AGENTS.md.

## Step 1: Extract Key Sections from AGENTS.md

Read the generated AGENTS.md and extract ONLY these sections for translation:

- **Safety rules** (P0/P1 conditions — always translate if present)
- **Working rules** (language-specific rules — always translate)
- **Commands** (build/test/lint — always translate)
- **Top 3 pitfalls** (most critical only — skip the rest)
- **Hotspot ownership** (skip — too detailed for cross-tool configs)
- **Repository map** (skip — available via file exploration)
- **Verification map** (skip — too detailed)
- **Sub-agents** (skip — Claude-specific)

The principle: translate only what prevents the other tool from making dangerous mistakes or violating project conventions.

## Step 2: Translate to Cursor (.mdc files)

Cursor uses `.mdc` files with YAML frontmatter. Create files in `.cursor/rules/`:

```markdown
---
description: "Project safety and working rules"
globs: ["src/**", "lib/**", "scripts/**"]
alwaysApply: true
---

## Safety Rules
[P0 and P1 conditions from AGENTS.md]

## Working Rules
[Language-specific rules from AGENTS.md]

## Commands
[Build, test, lint commands from AGENTS.md]

## Critical Pitfalls
[Top 3 pitfalls from AGENTS.md]
```

Create one `.mdc` file covering the critical sections. The `alwaysApply: true` ensures Cursor always loads these rules. Use `globs` to limit scope to source directories.

## Step 3: Translate to Windsurf (.windsurfrules)

Windsurf uses a single `.windsurfrules` markdown file at project root:

```markdown
# Project Rules

## Safety
[P0/P1 conditions — concise version]

## Working Conventions
[Language-specific rules — concise version]

## Commands
[Build, test, lint commands]

## Known Pitfalls
[Top 3 pitfalls]
```

Keep it under 50 lines. Windsurf has limited context window for rules — brevity is critical.

## Step 4: Translate to Cline (.clinerules)

Cline uses a single `.clinerules` markdown file at project root. Format is identical to Windsurf but with slightly different conventions:

```markdown
# Project Configuration for Cline

## Safety Rules
- [P0 conditions as bullet points]
- [P1 conditions as bullet points]

## Working Rules
- [Language-specific rules as bullet points]

## Build and Test
- Build: `make build` / `npm run build`
- Test: `make test` / `npm test`
- Lint: `make lint` / `npm run lint`

## Pitfalls to Avoid
- [Top 3 pitfalls as bullet points]
```

Cline processes rules as bullet lists more effectively than paragraphs.

## Step 5: Translate to Codex

Codex (OpenAI) reads AGENTS.md directly if present. No separate config file needed. Just ensure AGENTS.md exists at project root — Codex will discover it automatically.

If the project already has an AGENTS.md (which it does after Phase 2), Codex is covered. Skip creating any additional files for Codex.

## Step 6: Translate to Gemini (GEMINI.md)

Gemini uses a `GEMINI.md` file at project root:

```markdown
# Gemini Project Rules

## Safety
[P0/P1 conditions — concise]

## Code Conventions
[Language-specific working rules — concise]

## Commands
[Build, test, lint]

## Avoid These Mistakes
[Top 3 pitfalls]
```

Keep GEMINI.md under 40 lines. Gemini has strict context limits for project-level rules.

## Step 7: Translation Quality Rules

Follow these principles for ALL translations:

1. **Never copy entire AGENTS.md** — translate only the 4 critical sections
2. **Adapt format to tool** — bullets for Cline, frontmatter for Cursor, plain markdown for Windsurf/Gemini
3. **Keep safety rules verbatim** — P0/P1 conditions must be exact, not paraphrased
4. **Simplify working rules** — reduce to 3-5 most impactful rules per language
5. **Commands must be exact** — use the same command strings as AGENTS.md
6. **Pitfalls: top 3 only** — the rest are in AGENTS.md for reference
7. **Add reference note** — each translated file should note: "Full configuration in AGENTS.md"

## Step 8: Write All Translated Files

Write each translated config file to its expected location:
- `.cursor/rules/project-rules.mdc`
- `.windsurfrules`
- `.clinerules`
- `GEMINI.md`

(No file needed for Codex — it reads AGENTS.md directly.)