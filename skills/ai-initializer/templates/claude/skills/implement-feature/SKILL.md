---
name: {{PROJECT_SLUG}}-implement-feature
description: Implement a new feature in {{PROJECT_NAME}}, following project conventions from .ai/ files. Use when asked to add a feature / implement something / build X.
---

# Implement Feature

Implement a new feature following the conventions defined in `.ai/`:

1. **Read project context**: `.ai/project.md` (what this is), `.ai/architecture.md` (where things go), `.ai/coding-style.md` (how to write), `.ai/workflow.md` (commands and verification).
2. **Plan the change**: identify which files to modify, which layers are involved, which conventions apply.
3. **Implement**: write the code following `.ai/coding-style.md` conventions. Use the helpers and patterns documented there, not raw alternatives.
4. **Verify**: run the commands from `.ai/workflow.md` Verification section for the change type you made. If there are tests in `.ai/testing.md` for the area you touched, run those too.
5. **Review**: if the change is non-trivial, invoke the code-reviewer and/or architect subagent before considering it done.
6. **Memory**: if you discovered a stable convention or gotcha missing from `.ai/`, propose saving it (confirm before writing — see `/{{PROJECT_SLUG}}-remember`).

{{PROJECT_SPECIFIC_INSTRUCTIONS: e.g. "Always create a new module under src/features/, not in src/core." or "New API endpoints must have a corresponding test in tests/api/."}}