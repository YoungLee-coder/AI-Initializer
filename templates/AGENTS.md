# AGENTS.md

> **This file is the single source of truth for any AI agent working on this repo.**
> All other AI configuration files (CLAUDE.md, .cursor/rules, .windsurfrules, .clinerules, GEMINI.md) are derived from this document — never edited independently.

---

## Project Description

{{PROJECT_DESCRIPTION}}
<!-- Fill in with a concise description of what this project does, its primary language/framework, and its safety priority level.
     Example:
     "Pake is a Rust-based desktop application packager that converts web apps into native apps using Tauri v2.
     Safety priority: HIGH — this project handles file deletion (npm/node cache cleanup), system modifications
     (app installation/uninstallation), and privileged operations (sudo for global installs)."
-->

---

## Repository Map

{{REPOSITORY_MAP}}
<!-- Fill in with a tree-style directory map of the project's key directories and files.
     Focus on entry points, config files, test directories, and high-impact areas.
     Do not list every file — list the structural skeleton that an AI agent needs to navigate.

     Example:
     src/
       main.rs          — Application entry point and CLI argument parsing
       pack.rs          — Core packaging logic (hotspot: critical)
       config.rs        — Configuration loading and validation
       delete.rs        — File/package deletion operations (hotspot: critical)
       utils/
         mod.rs         — Shared utility functions
         path.rs        — Path manipulation helpers
     tests/
       integration/     — Integration test suite
       fixtures/        — Test data and mock configs
     scripts/
       release.sh       — Release build and publish script
     Cargo.toml         — Package manifest and dependency declarations
     Makefile           — Build, test, and lint commands
-->

---

## Commands

{{COMMANDS}}
<!-- Fill in with the build, test, lint, and run commands for this project.
     Group by category. Include the exact command string and a brief description.

     Format:
     ### Build
     - `make build` / `cargo build` — Compile the project
     - `make release` / `cargo build --release` — Build optimized release binary

     ### Test
     - `make test` / `cargo test` — Run all tests
     - `make test-integration` — Run integration tests only
     - `make test-single TEST=path/to/test` — Run a single test file

     ### Lint / Format
     - `make lint` / `cargo clippy` — Run linter
     - `make format` / `rustfmt .` — Auto-format source code

     ### Run
     - `make run` / `cargo run` — Run the application locally
     - `make dev` — Run in development/watch mode

     Include commands from whatever build system the project uses: Makefile, Justfile, package.json scripts, go.mod, etc.
-->

---

## Safety Rules

{{SAFETY_RULES}}
<!-- Fill in with project-specific safety rules derived from safety contracts (if applicable).
     This section is mandatory for projects with destructive operations (file deletion, database mutations,
     system modifications, privileged calls). For projects without such operations, state "No destructive
     operations detected — safety rules not applicable."

     If safety contracts are enabled, include the critical rules here:

     Example for a project with destructive operations:
     ### P0 — Never (block merge)
     - No raw `rm -rf` without going through `safe_delete()` helper
     - No write to protected paths (`/usr/local/bin`, system config) without test coverage
     - No bypassing `--dry-run` mode in destructive scripts
     - No silent deletions — every destructive action must be logged

     ### P1 — Requires specific handling
     - Cache cleanup must enumerate specific subpaths, never blanket-delete
     - New destructive operations require matching test coverage before merge
     - Interrupt/timeout handler changes need explicit test verification

     ### P2 — Should address
     - Delete-adjacent paths should have test coverage
     - Dry-run mode should be verified in tests
     - Privileged paths should be verified in test suite

     Reference: Full contracts in `.claude/safety-contracts/` (if generated).
-->

---

## Working Rules

{{WORKING_RULES}}
<!-- Fill in with language-specific and project-specific conventions that AI agents must follow.
     These are the "how we work here" rules — coding style, naming conventions, error handling patterns,
     import order, commit message format, etc.

     Include rules that are:
     1. Language-specific (e.g., "In Rust, prefer Result<T, E> over unwrap() in library code")
     2. Project-specific (e.g., "All new features must include a test in tests/integration/")
     3. Tool-specific (e.g., "Use cargo clippy with -D warnings as the lint standard")

     Example entries:
     - Follow the project's existing code style — do not introduce new patterns without reason
     - In {{PRIMARY_LANGUAGE}}, {{LANGUAGE_SPECIFIC_RULE}}
     - Error handling: {{ERROR_HANDLING_PATTERN}}
     - Imports: {{IMPORT_ORDER_POLICY}}
     - Naming: {{NAMING_CONVENTION}}
     - Commit messages: {{COMMIT_MESSAGE_FORMAT}}
     - All new public APIs must have documentation comments
     - Prefer existing utility functions over reinventing helpers
     - When modifying a hotspot file (see below), run its required tests before submitting
-->

---

## Hotspot Ownership

{{HOTSPOT_OWNERSHIP}}
<!-- Fill in with a table mapping critical files to their domain, required test commands, and risk level.
     Hotspot files are those where incorrect changes have the highest impact — they touch destructive
     operations, core business logic, security-sensitive paths, or fragile integration points.

     Format as a markdown table:

     | File/Path | Domain | Required Tests | Risk Level |
     |-----------|--------|----------------|------------|
     | src/delete.rs | Deletion logic | `cargo test --test delete_tests` | Critical |
     | src/pack.rs | Core packaging | `cargo test --test pack_tests` | Critical |
     | src/config.rs | Configuration | `cargo test --test config_tests` | Medium |
     | scripts/release.sh | Release pipeline | `bash tests/release.bats` | High |
     | Cargo.toml | Dependencies | `cargo test` | Low |

     Risk levels: Critical / High / Medium / Low
     Critical = incorrect changes cause irreversible damage or data loss
     High = incorrect changes break core functionality
     Medium = incorrect changes cause regressions in non-critical paths
     Low = incorrect changes are easily caught and reverted

     When modifying ANY hotspot file, the agent must:
     1. Run the Required Tests column command BEFORE making changes (baseline)
     2. Make the change
     3. Run the Required Tests column command AFTER changes (verification)
     4. Only submit if tests pass both before and after
-->

---

## Command Surface

{{COMMAND_SURFACE}}
<!-- Fill in with the list of user-facing commands this project exposes — CLI commands, API endpoints,
     or public interfaces that users depend on. These are the contracts with users that must not break
     silently.

     Format:
     ### CLI Commands
     - `{{CLI_NAME}} pack <url>` — Package a web app into a native desktop app
     - `{{CLI_NAME}} delete <name>` — Remove a packaged app (destructive — see safety rules)
     - `{{CLI_NAME}} list` — List all packaged apps
     - `{{CLI_NAME}} config` — Show/edit configuration

     ### API Endpoints (if applicable)
     - `GET /api/v1/resources` — List resources
     - `POST /api/v1/resources` — Create resource
     - `DELETE /api/v1/resources/:id` — Delete resource (destructive — see safety rules)

     Any change to the command surface must:
     1. Not break existing usage without a deprecation period
     2. Include updated help text / documentation
     3. Be reflected in the verification map
-->

---

## Verification Map

{{VERIFICATION_MAP}}
<!-- Fill in with a mapping from change type to the verification commands that must pass.
     This tells an AI agent: "if you changed X, you must verify by running Y."

     Format as a markdown table:

     | Change Type | Verification Command | Notes |
     |-------------|----------------------|-------|
     | Any source file | `{{FULL_TEST_COMMAND}}` | Full suite must always pass |
     | Deletion logic | `{{DELETION_TEST_COMMAND}}` | Hotspot — must pass baseline + post-change |
     | Core logic | `{{CORE_TEST_COMMAND}}` | Hotspot — must pass baseline + post-change |
     | Configuration | `{{CONFIG_TEST_COMMAND}}` | Config loading must not break |
     | CLI interface | `{{CLI_TEST_COMMAND}}` | Command surface must remain stable |
     | Documentation | Visual review | No executable impact, but must be accurate |
     | Dependencies | `{{DEP_TEST_COMMAND}}` | Dependency changes must not introduce regressions |
     | Scripts | `{{SCRIPT_TEST_COMMAND}}` | Shell scripts must pass bats tests |

     General rule: After ANY change, run `{{FULL_TEST_COMMAND}}` as the final verification.
-->

---

## GitHub Operations

{{GITHUB_OPERATIONS}}
<!-- Fill in with the project's GitHub workflow conventions.

     Include:
     - Branch naming: feature branches, convention (e.g., feature/<name>, fix/<name>)
     - PR requirements: what must be in a PR before merge (tests passing, description, review)
     - Issue conventions: how issues are labeled, what information they must contain
     - Commit message format: conventional commits, or project-specific style

     Example:
     - Branch naming: `feature/<short-description>` for features, `fix/<short-description>` for fixes
     - PRs must: pass all CI checks, include description of changes, reference related issues
     - Issues use labels: `bug`, `feature`, `safety-critical`, `documentation`
     - Commit messages follow Conventional Commits: `type(scope): description`
       Types: feat, fix, docs, refactor, test, chore, safety
       Scopes: pack, delete, config, cli, release, deps
     - Never force-push to main/release branches
     - All safety-related changes must include `safety` scope in commit message
-->

---

## Release Process

{{RELEASE_PROCESS}}
<!-- Fill in with the project's release workflow, if applicable.
     If the project does not have a formal release process, state "No formal release process."

     Include:
     - Versioning scheme (semver, calver, etc.)
     - Release trigger (manual, CI-driven, tag-based)
     - Release checklist: what must be verified before publishing
     - Artifact destinations (where releases go: GitHub Releases, npm, crates.io, Docker Hub, etc.)
     - Post-release verification: how to confirm the release worked

     Example:
     1. Ensure all tests pass: `make test`
     2. Update version in `Cargo.toml` following semver
     3. Update CHANGELOG.md with release notes
     4. Create git tag: `git tag v<version>`
     5. Run release script: `make release`
     6. Verify artifact published to {{ARTIFACT_DESTINATION}}
     7. Create GitHub Release with changelog notes
     8. Post-release: verify installation from {{ARTIFACT_DESTINATION}} works in clean environment
-->

---

## Pitfalls

{{PITFALLS}}
<!-- Fill in with known project pitfalls — real bugs that have occurred, language-specific gotchas,
     and common mistakes that AI agents must avoid.

     Each pitfall entry should include:
     - Description: What the pitfall is
     - Root cause: Why it happens
     - Affected files: Where in the codebase this matters
     - How to avoid: The specific rule or pattern to follow

     Source these from:
     1. Git history — search for reverted commits, hotfixes, common bug patterns
     2. Language-specific known issues — bash 3.2 nounset, JS undefined vs null, Go goroutine leaks,
        Python mutable defaults, Rust unsafe blocks, etc.
     3. Project-specific quirks — unique patterns in this codebase that trip up newcomers

     Example entries:
     - **{{PITFALL_TITLE}}**: {{PITFALL_DESCRIPTION}}. Root cause: {{ROOT_CAUSE}}.
       Affected files: {{FILE_LIST}}. Avoid by: {{AVOIDANCE_RULE}}.
     - **Bash 3.2 compatibility**: macOS ships bash 3.2 which does not support `mapfile` or
       associative arrays. Root cause: macOS license restrictions on bash 4+.
       Affected files: scripts/*.sh. Avoid by: targeting POSIX sh or bash 3.2 feature set.
     - **Rust unwrap in library code**: Using `.unwrap()` on Result types can panic at runtime.
       Root cause: Convenience over correctness. Affected files: src/*.rs.
       Avoid by: always use proper error propagation with `Result<T, E>` and `?` operator.
-->

---

*This document is maintained by the AI-Initializer scaffold. To update after significant project changes, run `/update-config`.*