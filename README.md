# AI-Initializer

> 🏗️ Based on [tw93/Mole](https://github.com/tw93/Mole)'s 8 AI architecture patterns — a reusable skill that initializes comprehensive AI configuration for any project.

## What It Does

AI-Initializer analyzes your project and generates a complete AI configuration system following 8 proven patterns from the Mole repository:

| # | Pattern | Description |
|---|---------|-------------|
| 1 | **Single Source of Truth** | `AGENTS.md` serves all AI agents; `CLAUDE.md` is a symlink |
| 2 | **Layered Agent Specialization** | `.claude/agents/` provides narrow-domain reviewer sub-agents |
| 3 | **Hook-Driven Auto-Formatting** | PostToolUse hook auto-formats on every edit |
| 4 | **Skill as Side-Effect Boundary** | User-only skills with guard rails for irreversible actions |
| 5 | **Cross-Tool Minimal Coverage** | Cursor/Windsurf/Cline/Gemini configs translated from AGENTS.md |
| 6 | **Pitfall Documentation** | Living memory of real bugs with root cause analysis |
| 7 | **Hotspot Ownership Mapping** | Critical files mapped to required test commands |
| 8 | **Safety Contract Architecture** | P0/P1/P2 severity tiers with deterministic enforcement |

## Installation

### Method 1: Claude Code Plugin (Recommended)

```bash
claude /plugin install github:your-username/AI-Initializer
```

Then run `/initializer` in any project.

### Method 2: Manual Copy

```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
mkdir -p .claude/skills/initializer
cp -r AI-Initializer/{SKILL.md,templates,prompts} .claude/skills/initializer/
```

### Method 3: CLI Script

```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
bash AI-Initializer/scripts/init.sh
```

## Usage

### Claude Code Skill

In any project directory, type:

```
/initializer
```

The skill will:
1. **Analyze** your project (language, framework, structure, existing configs)
2. **Ask** you about preferences (AI tools, sub-agents, safety contracts)
3. **Generate** all configuration files tailored to your project
4. **Clean up** any existing scattered AI configs

### CLI Script

```bash
bash scripts/init.sh [project-path]
```

Interactive prompts guide you through setup. Generates basic templates with variable substitution (less intelligent than the skill version but works without Claude Code).

## Supported Project Types

| Language | Format Hook | Key Sub-Agents |
|----------|-------------|----------------|
| Shell/Bash | shfmt | bash compatibility reviewer, safety reviewer |
| Go | goimports/gofmt | concurrency reviewer, error handling reviewer |
| JS/TS/Node | prettier/eslint | type safety reviewer, dependency reviewer |
| Python | ruff/black | typing reviewer, security reviewer |
| Rust | rustfmt/clippy | unsafe reviewer, memory reviewer |
| Java | google-java-format | null-safety reviewer, concurrency reviewer |

## Generated File Structure

After initialization, your project will have:

```
your-project/
├── AGENTS.md                  # Single source of truth for all AI agents
├── CLAUDE.md                  # Symlink or copy of AGENTS.md
├── .claude/
│   ├── settings.json          # Hook configuration (auto-format)
│   ├── agents/                # Specialized reviewer sub-agents
│   │   ├── safety-reviewer.md
│   │   ├── portability-reviewer.md
│   │   └── ...
│   ├── hooks/
│   │   └── format-on-edit.sh  # Auto-format on every Claude edit
│   └── skills/
│       └── update-config/
│           └── SKILL.md       # One-click config sync skill
├── .cursor/rules/             # (if Cursor selected) Translated from AGENTS.md
├── .windsurfrules             # (if Windsurf selected) Translated from AGENTS.md
└── .scaffold-backup/          # Cleaned-up old AI configs moved here
```

## Philosophy

**One document, many tools.** Write your project knowledge once in `AGENTS.md`, and every AI tool (Claude Code, Cursor, Windsurf, Cline, Codex, Gemini) gets the same instructions — translated with minimal overhead, never duplicated.

**Safety as contracts, not suggestions.** When your project has destructive operations (file deletion, database mutations, system modifications), AI-Initializer generates enforceable safety contracts with severity tiers and deterministic reviewer sub-agents.

**Living memory, not static docs.** Pitfall documentation captures real bugs with root causes. Hotspot ownership maps critical files to required test commands. These grow with your project.

## License

MIT