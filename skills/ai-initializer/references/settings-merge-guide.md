# settings.json merge guide

The skill writes `.claude/settings-example.json` with the hook configuration. The user must rename or merge it to activate the hooks — Claude Code cannot modify its own `.claude/settings.json` during a skill run.

## Quick path: just rename

If `.claude/settings.json` does **not** already exist:

```bash
mv .claude/settings-example.json .claude/settings.json
```

Done. The hooks are now active.

## Merge path: settings.json already exists

If `.claude/settings.json` already has content (permissions, other hooks, etc.), you need to merge the `hooks` entries from `settings-example.json` into the existing file, then delete the example. Below are the common scenarios.

---

## Scenario 1: Existing settings.json has no `hooks` key

Add the entire `hooks` block from `settings-example.json`. For example, if the existing file is:

```json
{
  "permissions": {
    "allow": ["Bash(npm test)"]
  }
}
```

Merge the `hooks` block from `settings-example.json` into it:

```json
{
  "permissions": {
    "allow": ["Bash(npm test)"]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/post-edit-check.sh"
          }
        ]
      }
    ]
  }
}
```

Then delete `settings-example.json`.

---

## Scenario 2: Existing settings.json has `hooks.PreToolUse` but no `hooks.PostToolUse`

Add the `PostToolUse` array from `settings-example.json`. For example, if the existing file already has `block-dangerous` in PreToolUse:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ]
  }
}
```

Add `PostToolUse` from `settings-example.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/post-edit-check.sh"
          }
        ]
      }
    ]
  }
}
```

Then delete `settings-example.json`.

---

## Scenario 3: v1 upgrade — existing settings.json has `hooks.PostToolUse` with format-on-edit

Replace the old `format-on-edit.sh` entry with the new `post-edit-check.sh` entry, and add the `PreToolUse` block-dangerous entry. For example, if the existing v1 file is:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/format-on-edit.sh"
          }
        ]
      }
    ]
  }
}
```

Replace with the content from `settings-example.json` (which has both hooks):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/post-edit-check.sh"
          }
        ]
      }
    ]
  }
}
```

Also delete the old `format-on-edit.sh` from `.claude/hooks/`, then delete `settings-example.json`.

---

## Scenario 4: Existing settings.json has both PreToolUse and PostToolUse with other entries

Append the new matcher entries from `settings-example.json` to the respective arrays, preserving existing entries. For example:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
        "hooks": [{ "type": "command", "command": "some-other-script.sh" }]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "notify.sh" }]
      }
    ]
  }
}
```

Append the entries from `settings-example.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
        "hooks": [{ "type": "command", "command": "some-other-script.sh" }]
      },
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "notify.sh" }]
      },
      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/post-edit-check.sh"
          }
        ]
      }
    ]
  }
}
```

Then delete `settings-example.json`.

---

## Non-Claude Code users

If you are only using opencode, you can delete `settings-example.json` entirely. The `.claude/settings.json` hooks only fire in Claude Code. opencode's equivalent automation is configured in `opencode.jsonc` (formatter, permissions, etc.).

## Local overrides

If you want to add additional hooks or permissions that should not be shared with the team, put them in `.claude/settings.local.json` (gitignored). This file is not touched by the skill.