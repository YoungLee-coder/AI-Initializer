---
name: update-config
description: Re-sync AI configuration after significant project changes — updates AGENTS.md, sub-agents, hooks, and cross-tool configs
disable-model-invocation: true
allowed-tools: Read Glob Grep Bash(git *) Bash(find *) Bash(ls *) Write Edit AskUserQuestion
---

# Update Config: Re-sync AI Configuration

This skill re-analyzes the project and updates AI configuration files after significant changes. Use this when:
- New directories or modules were added
- New test commands were introduced
- New pitfalls were discovered
- New safety concerns emerged
- Files were moved or renamed
- Language/framework was updated

## Execution Process

### Step 1: Re-analyze Project

Re-run the project analysis from the initializer skill:
- Check for new directories, files, and modules
- Identify new test commands and formatting tools
- Detect new safety concerns (destructive operations, privileged calls)
- Check git history for recently discovered bugs

### Step 2: Update AGENTS.md

Read the current AGENTS.md and compare with fresh analysis. Update sections that changed:
- **Repository map** — add new directories, remove deleted ones
- **Commands** — add new commands, update changed ones
- **Hotspot ownership** — add new critical files, update moved ones
- **Pitfalls** — add newly discovered bugs and gotchas
- **Safety rules** — add new concerns if found
- **Verification map** — add new change-type → test-command mappings

**Never delete content** — only add or update. If content is stale, mark it with a note rather than removing.

### Step 3: Update Sub-Agents

If sub-agents exist in `.claude/agents/`:
- Update scope paths for moved/renamed files
- Add new detection patterns for newly discovered pitfalls
- Keep existing patterns intact — only add new ones

### Step 4: Update Hooks

If format hooks exist in `.claude/hooks/`:
- Check if new language types were added to the project
- Update format-on-edit.sh to handle new file types
- Update settings.json if hook configuration changed

### Step 5: Update Cross-Tool Configs

For each enabled cross-tool config:
- Re-translate from updated AGENTS.md
- Update the translated files with new sections
- Keep existing content intact — only add/update

### Step 6: Report Changes

After all updates, report to the user:
1. **Sections updated** in AGENTS.md
2. **Sub-agents modified**
3. **Hooks modified**
4. **Cross-tool configs modified**
5. **New content added** vs **existing content preserved**

## Constraints

- **Never delete existing content** — only add or update
- **Always preserve user edits** — if the user manually edited AGENTS.md sections, keep their edits
- **Never regenerate from scratch** — this is an update, not a fresh initialization
- **Report all changes** — user should see exactly what was modified