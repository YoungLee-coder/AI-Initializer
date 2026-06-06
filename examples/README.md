# AI-Initializer — Examples

## Example Output

When you run `/initializer` in a project or `bash scripts/init.sh`, the generated configuration follows the structure described in the main README.

### What Gets Generated

For a typical Shell/Bash project like Mole:

```
project/
├── AGENTS.md                       # ~189 lines, project-specific
├── CLAUDE.md                       # symlink → AGENTS.md
├── .claude/
│   ├── settings.json               # PostToolUse hook config
│   ├── agents/
│   │   ├── safety-reviewer.md      # Safety sub-agent
│   │   ├── portability-reviewer.md # Bash 3.2 compatibility sub-agent
│   │   └── code-quality-reviewer.md
│   ├── hooks/
│   │   └── format-on-edit.sh       # Auto-format with shfmt
│   └── skills/
│       └── update-config/
│           └── SKILL.md            # Config sync skill
└── .cursor/rules/
    ├── project-rules.mdc           # Translated from AGENTS.md
    └── test-safety.mdc             # Test safety rules
```

For a Python/Django project:

```
project/
├── AGENTS.md                       # Tailored for Python conventions
├── CLAUDE.md                       # symlink → AGENTS.md
├── .claude/
│   ├── settings.json               # PostToolUse hook (ruff format)
│   ├── agents/
│   │   ├── security-reviewer.md    # Web security sub-agent
│   │   ├── code-quality-reviewer.md
│   │   └── test-reviewer.md
│   ├── hooks/
│   │   └── format-on-edit.sh       # Auto-format with ruff/black
│   └── skills/
│       └── update-config/
│           └── SKILL.md
```

### Skill vs CLI Output Comparison

| Aspect | `/initializer` (Skill) | `init.sh` (CLI) |
|--------|----------------------|-----------------|
| AGENTS.md content | Intelligent, project-specific | Template with placeholders |
| Sub-agent scope | Tailored to actual file paths | Generic placeholders |
| Hotspot mapping | Auto-detected from codebase | Placeholder sections |
| Pitfall docs | Extracted from git history | Generic language pitfalls |
| Safety contracts | Auto-assessed severity | Based on simple grep |
| Cross-tool configs | Translated from AGENTS.md | Template with variable substitution |

### Recommended Workflow

1. Run `init.sh` for quick scaffolding
2. Then run `/initializer` in Claude Code to upgrade with intelligent content
3. Review and customize AGENTS.md
4. Use `/update-config` after project changes