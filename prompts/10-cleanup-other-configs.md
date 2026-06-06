# Phase 10: Clean Up Other AI Configs — Detailed Instructions

## Purpose
Remove scattered AI configuration files that are now superseded by the centralized AGENTS.md system. Back up old configs before removing them so no work is lost.

## Step 1: Scan for Scattered AI Config Files

Search the project root and all subdirectories for these files:

```bash
# Search project root
ls -la AGENTS.md .cursorrules .windsurfrules .clinerules GEMINI.md WINDSURF.md 2>/dev/null

# Search .cursor directory
find .cursor -name "*.mdc" -o -name "*.md" 2>/dev/null

# Search subdirectories (avoid node_modules, .git, vendor)
find . -name ".cursorrules" -o -name ".windsurfrules" -o -name ".clinerules" -o -name "GEMINI.md" -o -name "WINDSURF.md" -o -name "AGENTS.md" | grep -v node_modules | grep -v ".git/"
```

Record every found file with its full path and approximate content summary.

## Step 2: List Found Files and Their Contents

For each found config file:

1. Read its full contents
2. Identify what sections it contains (safety rules, commands, working rules, etc.)
3. Determine which sections are already covered by the generated AGENTS.md
4. Identify any unique content NOT yet in AGENTS.md — this must be preserved

Create an inventory table:

| File | Path | Sections | Unique Content | Action |
|------|------|----------|----------------|--------|
| `.cursorrules` | `./.cursorrules` | commands, style | Custom npm script | merge |
| `AGENTS.md` | `./AGENTS.md` | full config | project-specific notes | merge |
| `.windsurfrules` | `./.windsurfrules` | safety, commands | none | backup+remove |

## Step 3: Create .scaffold-backup/ Directory

```bash
mkdir -p .scaffold-backup
```

This directory stores all old configs with timestamp suffixes for safe retrieval. Add a README in the backup directory explaining what happened:

```markdown
# Scaffold Backup

These files were moved here during AI Initializer setup on [DATE].
Original AI config files have been consolidated into AGENTS.md and translated
into tool-specific formats. If you need content from these files, it has been
merged into AGENTS.md or the corresponding cross-tool config.
```

## Step 4: Move Old Configs with Timestamp Suffix

For each file in the inventory with action "backup+remove":

```bash
timestamp=$(date +%Y%m%d-%H%M%S)

# Example moves
mv .cursorrules .scaffold-backup/.cursorrules.${timestamp}
mv .windsurfrules .scaffold-backup/.windsurfrules.${timestamp}
mv .clinerules .scaffold-backup/.clinerules.${timestamp}
mv GEMINI.md .scaffold-backup/GEMINI.md.${timestamp}
mv WINDSURF.md .scaffold-backup/WINDSURF.md.${timestamp}
```

Never delete without backing up. Always use timestamp suffix to avoid collisions if cleanup runs multiple times.

## Step 5: Handle Existing AGENTS.md

If an AGENTS.md already exists at project root (found in Phase 0):

1. Read its full contents
2. Identify sections that contain project-specific knowledge not in the generated version
3. Merge unique content into the generated AGENTS.md:
   - Custom project notes → preserve in a "Custom Notes" section
   - Unique working rules → add to Working Rules section
   - Unique pitfalls → add to Pitfalls section
   - Unique commands → add to Commands section
4. Move the original to `.scaffold-backup/AGENTS.md.${timestamp}`
5. Write the merged AGENTS.md to project root

The merge must be manual and careful — never auto-merge by appending, as that creates duplicate sections. Integrate unique content into the appropriate section of the generated structure.

## Step 6: Handle .cursorrules Legacy Migration

If `.cursorrules` was found at project root (pre-Cursor v0.45 format):

1. Read its contents
2. Merge unique content into the generated `.cursor/rules/project-rules.mdc` (from Phase 8)
3. Move original to `.scaffold-backup/.cursorrules.${timestamp}`
4. Remove the `.cursorrules` file from project root

Do NOT remove `.cursor/rules/*.mdc` files — these are the current Cursor format and were generated in Phase 8.

## Step 7: Handle Subdirectory Configs

If AI config files were found in subdirectories (not just project root):

1. Read each subdirectory config file
2. Determine if its content is subdirectory-specific (e.g., frontend-specific rules in `frontend/.cursorrules`)
3. If subdirectory-specific: move to `.scaffold-backup/` and note that domain-specific content should go into the corresponding sub-agent scope
4. If not subdirectory-specific: merge into root-level configs and remove

## Step 8: Report What Was Done

After cleanup, produce a summary:

```
AI Config Cleanup Summary:

Moved to .scaffold-backup/:
- .cursorrules (had 5 unique rules → merged into .cursor/rules/project-rules.mdc)
- .windsurfrules (no unique content → backed up only)
- .clinerules (had 1 unique command → merged into AGENTS.md)
- GEMINI.md (no unique content → backed up only)

Merged into AGENTS.md:
- Previous AGENTS.md had custom project notes → added to Custom Notes section
- .cursorrules had specific npm script → added to Commands section

No action needed:
- .cursor/rules/project-rules.mdc (current format, generated in Phase 8)
- AGENTS.md (generated in Phase 2, merged in this phase)

Total files cleaned up: 4
Total content merged: 3 sections
Backup location: .scaffold-backup/
```

This summary should be presented to the user for confirmation.