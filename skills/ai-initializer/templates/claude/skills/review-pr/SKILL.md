---
name: {{PROJECT_SLUG}}-review-pr
description: Review a pull request for {{PROJECT_NAME}} using code-reviewer and security-auditor agents. Use before merging / when asked to review a PR / 看看PR.
---

# Review PR

Review a pull request against project conventions and security rules.

## Steps

1. **Get the diff**: `git diff` against the branch base, or read the PR description and changed files.
2. **Run code-reviewer**: invoke the `code-reviewer` subagent on the diff. It checks against `.ai/coding-style.md` and `.ai/workflow.md`.
3. **Run security-auditor** (if applicable): invoke the `security-auditor` subagent on the diff. It checks against `.ai/security.md`. Skip if the change is documentation-only or has no security-relevant code.
4. **Run architect** (if structural): invoke the `architect` subagent on the diff. It checks against `.ai/architecture.md`. Skip if the change is a small fix with no cross-layer impact.
5. **Synthesize**: combine the findings from all agents. Present a summary with P0/P1/P2 items and a final verdict.
6. **Verification check**: confirm the commands from `.ai/workflow.md` Verification section were run for the change types involved.

{{PROJECT_SPECIFIC_INSTRUCTIONS: e.g. "Always check that the PR updates the relevant snapshot tests." or "Verify that no new dependencies are added without team approval."}}