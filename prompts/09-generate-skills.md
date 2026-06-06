# Phase 9: Generate update-config Skill — Detailed Instructions

## Purpose
Create a skill that allows the project configuration to be re-synchronized after significant changes. When the project undergoes major restructuring (new language, new framework, new dependencies), running this skill updates AGENTS.md and all derived configs to match the current state.

## Step 1: Customize the Skill Template

Use the template at `templates/skills/update-config-skill-template.md`. The template contains placeholders that must be filled with project-specific references.

## Step 2: Fill in Project-Specific References

Replace these placeholders with actual values from the project:

| Placeholder | How to Fill |
|---|---|
| `<TEST_COMMAND>` | Primary test command from AGENTS.md Commands section (e.g., `make test`, `npm test`, `bats tests/`) |
| `<LINT_COMMAND>` | Primary lint command from AGENTS.md Commands section (e.g., `make lint`, `npm run lint`, `ruff check`) |
| `<AGENTS_MD_PATH>` | Path to AGENTS.md — typically `./AGENTS.md` at project root |
| `<PRIMARY_LANGUAGE>` | Primary language from Phase 0 analysis (e.g., Bash, Go, Python, TypeScript) |
| `<FRAMEWORK>` | Framework from Phase 0 analysis (e.g., Next.js, FastAPI, Gin) |
| `<CONFIG_FILE_PATHS>` | List of project config files to check (e.g., `package.json, go.mod, pyproject.toml`) |

## Step 3: Define Update Behavior

The update-config skill must perform these steps when invoked:

1. **Re-analyze the project**: Run a lightweight version of Phase 0 analysis
   - Check if primary language or framework has changed
   - Check if new dependencies have been added
   - Check if directory structure has changed significantly

2. **Detect what changed**: Compare current state against AGENTS.md claims
   - If `package.json` dependencies changed → update framework, commands sections
   - If new source directories appeared → update repository map
   - If test infrastructure changed → update commands and verification map
   - If safety-relevant code changed → update safety contracts

3. **Update AGENTS.md**: Rewrite affected sections while preserving manually-added content
   - Never delete custom sections the user added
   - Mark updated sections with timestamp comment: `<!-- Updated: 2026-06-06 -->`
   - Keep unchanged sections intact

4. **Propagate changes**: Re-run cross-tool translation for affected sections
   - Update `.cursor/rules/project-rules.mdc` if safety rules changed
   - Update `.windsurfrules`, `.clinerules`, `GEMINI.md` accordingly
   - Update `.claude/skills/` if hotspot domains changed

5. **Validate**: Run `<TEST_COMMAND>` and `<LINT_COMMAND>` to verify nothing broke

## Step 4: Ensure AGENTS.md as Source Reference

The skill must explicitly state in its description:

> "This skill updates project configuration by re-analyzing the codebase and synchronizing AGENTS.md and derived configs. AGENTS.md is the single source of truth — all other configs are derived from it."

This prevents confusion about which file is authoritative.

## Step 5: Add Project-Specific Update Patterns

Based on the project type, add specific update triggers:

**Node.js projects**:
- Watch for `package.json` dependency changes
- Watch for `next.config.*`, `nuxt.config.*` framework config changes
- Watch for `jest.config.*`, `vitest.config.*` test config changes

**Go projects**:
- Watch for `go.mod` dependency and module path changes
- Watch for new `_test.go` files appearing
- Watch for `Makefile` target changes

**Python projects**:
- Watch for `pyproject.toml` dependency changes
- Watch for `requirements.txt` changes
- Watch for `pytest.ini` / `setup.cfg` changes

**Bash projects**:
- Watch for new `.sh` scripts in `scripts/` or `src/`
- Watch for new `.bats` test files
- Watch for `Makefile` target changes

## Step 6: Write the Skill File

Write the assembled skill to `.claude/skills/update-config.md`. Include:

- **Trigger description**: When this skill should be invoked
- **Steps**: The update procedure from Step 3
- **References**: Paths to AGENTS.md, test commands, config files
- **Validation**: Commands to run after update

## Step 7: Test the Skill

Before finalizing, simulate an update:

1. Make a minor change to a config file (add a comment)
2. Invoke the skill
3. Verify it detects the change
4. Verify it updates the correct section
5. Verify it preserves other sections

If the skill fails to detect changes or overwrites custom content, adjust the detection methodology and update behavior.