---
name: {{PROJECT_SLUG}}-release-check
description: Verify release readiness for {{PROJECT_NAME}} — run checks, confirm version, validate changelog. Use before release / 发布前检查 / release readiness.
---

# Release Check

Verify that {{PROJECT_NAME}} is ready for release. Follow the release process defined in `.ai/workflow.md` Release section.

## Steps

1. **Read release process**: check `.ai/workflow.md` for the tag convention, release workflow trigger, notes format, and pre-flight checklist.
2. **Run full test suite**: execute the test command from `.ai/workflow.md` Commands section. All tests must pass.
3. **Run lint**: execute the lint command. No errors.
4. **Check version**: verify the version number in the relevant config file (package.json, pyproject.toml, Cargo.toml, etc.) matches the expected release version.
5. **Check changelog**: verify that the changelog/release notes exist and document all significant changes since the last release.
6. **Check breaking changes**: if there are breaking changes, verify they are documented and the migration path is clear.
7. **Security scan**: if `.ai/security.md` exists, invoke the `security-auditor` subagent on changes since the last release tag.
8. **Dry run**: if the release process has a dry-run or preview command, run it.
9. **Report**: summarize the results. If any check fails, report what failed and the fix needed before release can proceed.

{{PROJECT_SPECIFIC_INSTRUCTIONS: e.g. "Always check that npm publish --dry-run succeeds before releasing." or "Verify that the Docker image builds successfully."}}