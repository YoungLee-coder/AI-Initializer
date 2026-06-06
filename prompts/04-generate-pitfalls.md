# Phase 4: Pitfall Documentation — Detailed Instructions

## Purpose
Capture known project pitfalls — mistakes that have happened before or are likely to happen given the language and architecture. This section in AGENTS.md prevents repeated errors.

## Step 1: Search Git Log for Reverted Commits

Run these commands to find patterns of mistakes:

```bash
# Find explicit revert commits
git log --all --grep="revert" --oneline -20

# Find fix commits that correct previous mistakes
git log --all --grep="fix" --oneline -30

# Find hotfix commits
git log --all --grep="hotfix" --oneline -10

# Find bug-related commits
git log --all --grep="bug" --oneline -20
```

For each revert or fix commit found, read the commit message and diff to understand what went wrong and how it was corrected. Extract the root cause pattern.

## Step 2: Identify Language-Specific Common Pitfalls

Based on the primary language detected in Phase 0, include known pitfalls:

**Bash pitfalls** (critical for macOS Bash 3.2):
- **nounset trap**: `set -u` causes failures on empty-but-set variables; use `${var:-}` default syntax
- **`[[ -n ]]` short-circuit**: `[[ -n "$var" ]] && echo "$var"` — when `$var` is empty under `set -u`, the short-circuit still evaluates the left side and crashes
- **bats heredoc stdin stealing**: heredoc blocks inside `@test` functions steal stdin from bats, causing unexpected test failures
- **`run_with_timeout` exec bypass**: using `exec` inside a timeout wrapper replaces the wrapper process, making timeout enforcement impossible
- **macOS Bash 3.2 limitations**: no associative arrays, no `mapfile`, no `${var,,}` case lowering — must use portable alternatives

**JavaScript/TypeScript pitfalls**:
- **Async error swallowing**: `await` without try/catch silently drops rejected promises
- **Mutable default exports**: exporting objects that callers mutate causes cross-test contamination
- **`any` type escape hatch**: excessive `any` usage defeats TypeScript safety
- **Event listener accumulation**: failing to remove listeners in component teardown causes memory leaks

**Go pitfalls**:
- **Error shadowing**: `if err := do(); err != nil` shadows outer `err` variable with same name
- **Goroutine leak**: launching goroutines without cancellation context leaks them on function exit
- **Slice append sharing**: appending to a shared slice backing array mutates the "original"
- **defer in loops**: `defer` inside a loop defers until function end, not loop iteration end

**Python pitfalls**:
- **Mutable default arguments**: `def f(items=[])` — the list persists across calls
- **Late binding closures**: lambda in loop captures variable reference, not value at creation time
- **`shell=True` injection**: subprocess with shell=True allows command injection from unsanitized input
- **Implicit relative imports**: Python 2-style imports fail in Python 3

**Rust pitfalls**:
- **unwrap() in library code**: panics on unexpected input — use proper error propagation
- **Integer overflow**: default release mode wraps silently; use checked/overflowing arithmetic for safety
- **Deadlock with Mutex**: holding multiple mutexes without consistent ordering deadlocks
- **Trait object safety**: not all traits can be made into `dyn Trait` — check object safety rules

## Step 3: Search Source Code for Pitfall Patterns

Scan project source files for anti-patterns matching the language pitfalls above:

```bash
# Bash: check for nounset without defaults
grep -rn 'set -u\|set -o nounset' --include="*.sh"

# Python: check for mutable defaults
grep -rn 'def .*(\[].*\]\|{}\)' --include="*.py"

# JS: check for var usage
grep -rn 'var ' --include="*.js" --include="*.ts"

# Go: check for deferred closes in loops
grep -rn 'defer.*Close\|defer.*close' --include="*.go"
```

Document each found pattern as a project-specific pitfall.

## Step 4: Document Each Pitfall

For each pitfall (from git history, language defaults, or source scan), create an entry:

- **Title**: Short, descriptive name (e.g., "Bash nounset on empty variables")
- **Description**: What happens and why it matters
- **Root cause**: The underlying mechanism that causes the bug
- **Affected files**: Specific files in this project where this pitfall applies
- **How to avoid**: Concrete rule or pattern to prevent it

Example:
```
Title: bats heredoc stdin stealing
Description: Heredoc blocks inside @test functions redirect stdin away from bats runner
Root cause: bats reads test code from stdin; heredoc redirects stdin to the heredoc content
Affected files: tests/*.bats
How to avoid: Pipe heredoc content through process substitution < <(cat <<'EOF' ...) instead of direct heredoc
```

## Step 5: Assemble Pitfalls Section

Organize pitfalls by severity:
- **Critical**: Can cause data loss, security breach, or production outage
- **Common**: Frequently encountered, causes test failures or minor bugs
- **Minor**: Subtle issues, rare in practice but worth noting

Limit to 5-10 most impactful pitfalls. Skip obscure edge cases that are unlikely to occur in this project.

## Step 6: Pass to Phase 2

The pitfalls list becomes the "Pitfalls" section in AGENTS.md. Keep entries concise — title and one-line description in the AGENTS.md, with full details available if needed for sub-agent context.