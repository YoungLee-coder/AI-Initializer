# Phase 6: Generate Sub-Agents — Detailed Instructions

## Purpose
Create specialized sub-agents that handle focused review tasks. Each sub-agent scans a specific domain for specific patterns, producing a verdict that guides the main agent's decisions.

## Step 1: Identify Needed Sub-Agents

Based on Phase 0 analysis and Phase 3 hotspot mapping, determine which sub-agents this project needs:

- **Safety sub-agent**: Required if project is safety-critical (Phase 5 enabled)
- **Test-coverage sub-agent**: Required if project has test infrastructure
- **Style sub-agent**: Required if project has formatting/linting tools
- **Domain-specific sub-agents**: Based on hotspot domains — create one per significant domain (auth, api, data, etc.)

Minimum set for any project: safety (if applicable) + test-coverage. Add others based on project complexity.

## Step 2: Customize Agent Templates

Use templates at `templates/sub-agent-templates/`. For each sub-agent:

- Copy the appropriate template (safety-agent, test-agent, style-agent, or domain-agent)
- Fill in project-specific values
- Write to `.claude/skills/<agent-name>.md`

## Step 3: Fill in Scope Paths

For each sub-agent, define which files it scans based on Phase 3 hotspot domains:

```yaml
scope:
  paths:
    - "src/cleanup/**"
    - "lib/file_ops/**"
  exclude:
    - "node_modules/**"
    - "dist/**"
    - ".git/**"
```

Map each domain from Phase 3 to the sub-agent that owns it. A cleanup-domain sub-agent scans all files tagged "cleanup" in the hotspot table.

## Step 4: Write Detection Methodology

Define specific grep patterns the sub-agent uses to find issues in its scope:

**Safety sub-agent patterns**:
```bash
# Search for destructive operations without safety guards
grep -rn "rm -rf\|os\.remove\|fs\.unlink" --include="*.sh" --include="*.py" --include="*.js"
# Search for safety guard function calls — verify they are present
grep -rn "is_safe_to_delete\|verify_targets\|PROTECT_FUNCTION" --include="*.sh" --include="*.py"
# Search for test mode flag usage
grep -rn "CLEANUP_TEST_MODE\|--dry-run\|MOCK_MODE" --include="*.sh" --include="*.py"
```

**Test-coverage sub-agent patterns**:
```bash
# Search for source files without corresponding test files
find src/ -name "*.sh" | while read f; do
  test_file="tests/$(basename $f .sh).bats"
  [ ! -f "$test_file" ] && echo "$f has no test"
done
```

**Style sub-agent patterns**:
```bash
# Search for formatting violations
grep -rn "var " --include="*.js" --include="*.ts"  # JS: var instead of const/let
grep -rn "eval\b" --include="*.sh"  # Bash: eval usage
```

Each pattern must be concrete and project-specific, not generic.

## Step 5: Customize Output Format

Define the structured output format each sub-agent produces:

```markdown
## <Agent-Name> Review: <Scope-Domain>

### Findings
| # | File | Line | Issue | Severity |
|---|------|------|-------|----------|
| 1 | src/cleanup.sh | 42 | rm -rf without safety guard | HIGH |
| 2 | src/cleanup.sh | 78 | Missing TEST_MODE_FLAG check | MEDIUM |

### Summary
- Total findings: 2
- HIGH severity: 1
- Files needing attention: src/cleanup.sh

### Verdict
- PASS: No issues found that block the change
- WARN: Issues found but not blocking — review recommended
- FAIL: Critical issues found — change must not proceed
```

## Step 6: Add "What NOT to Flag" Section

Each sub-agent must know what is acceptable in this project to avoid false positives:

**Safety sub-agent — do NOT flag**:
- `rm -rf` inside test cleanup functions (test teardown is safe)
- `os.remove()` on temporary test fixtures
- Deletion inside clearly marked `--dry-run` paths

**Test-coverage sub-agent — do NOT flag**:
- Utility files that are tested indirectly through integration tests
- Config files that have no testable logic
- README and documentation files

**Style sub-agent — do NOT flag**:
- Generated files (dist/, build/, node_modules/)
- Third-party library code in vendor/
- Legacy files explicitly marked as exempt

## Step 7: Write Each Sub-Agent File

For each generated sub-agent, write the assembled configuration to:
`.claude/skills/<agent-name>.md`

Naming convention: `<domain>-agent.md` (e.g., `cleanup-agent.md`, `auth-agent.md`, `safety-agent.md`).

Each file must be self-contained — readable by Claude without needing to reference other files for execution.

## Step 8: Register in AGENTS.md

Add a "Sub-Agents" section to AGENTS.md listing each generated agent with its domain and scope summary.