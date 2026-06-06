# AI-Initializer

> 🏗️ Based on [tw93/Mole](https://github.com/tw93/Mole)'s 8 AI architecture patterns — a reusable skill that initializes comprehensive AI configuration for any project.
>
> 🏗️ 基于 [tw93/Mole](https://github.com/tw93/Mole) 的 8 大 AI 架构模式 — 一个可复用的 Skill，为任意项目初始化完整的 AI 配置体系。

## What It Does / 功能概述

AI-Initializer analyzes your project and generates a complete AI configuration system following 8 proven patterns from the Mole repository:

AI-Initializer 分析你的项目，基于 Mole 仓库验证的 8 大模式生成完整的 AI 配置体系：

| # | Pattern / 模式 | Description / 描述 |
|---|---|---|
| 1 | **Single Source of Truth** / **单一真相源** | `AGENTS.md` serves all AI agents; `CLAUDE.md` is a symlink / `AGENTS.md` 服务所有 AI 代理；`CLAUDE.md` 为符号链接 |
| 2 | **Layered Agent Specialization** / **分层代理专业化** | `.claude/agents/` provides narrow-domain reviewer sub-agents / `.claude/agents/` 提供窄域审查子代理 |
| 3 | **Hook-Driven Auto-Formatting** / **Hook 驱动自动格式化** | PostToolUse hook auto-formats on every edit / PostToolUse 钩子在每次编辑时自动格式化 |
| 4 | **Skill as Side-Effect Boundary** / **Skill 作为副作用边界** | User-only skills with guard rails for irreversible actions / 用户技能配备护栏，防止不可逆操作 |
| 5 | **Cross-Tool Minimal Coverage** / **跨工具最小覆盖** | Cursor/Windsurf/Cline/Codex/Gemini configs translated from AGENTS.md / 从 AGENTS.md 翻译生成各工具配置 |
| 6 | **Pitfall Documentation** / **陷阱文档** | Living memory of real bugs with root cause analysis / 记录真实 bug 及根因分析的活记忆 |
| 7 | **Hotspot Ownership Mapping** / **热点所有权映射** | Critical files mapped to required test commands / 关键文件映射到必须运行的测试命令 |
| 8 | **Safety Contract Architecture** / **安全合约架构** | P0/P1/P2 severity tiers with deterministic enforcement / P0/P1/P2 严重性分级，确定性执行 |

## Installation / 安装

### Method 1: Claude Code Plugin (Recommended) / 方式 1：Claude Code 插件（推荐）

```bash
claude /plugin install github:your-username/AI-Initializer
```

Then run `/initializer` in any project. / 然后在任意项目中运行 `/initializer`。

### Method 2: Manual Copy / 方式 2：手动复制

```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
mkdir -p .claude/skills/initializer
cp -r AI-Initializer/{SKILL.md,templates,prompts} .claude/skills/initializer/
```

### Method 3: CLI Script / 方式 3：CLI 脚本

```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
bash AI-Initializer/scripts/init.sh
```

Interactive prompts guide you through setup. Generates basic templates with variable substitution (less intelligent than the skill version but works without Claude Code).

交互式提示引导你完成设置。生成带变量替换的基础模板（不如 Skill 版智能，但无需 Claude Code 即可使用）。

## Usage / 使用方式

### Claude Code Skill / Claude Code 技能

In any project directory, type: / 在任意项目目录中输入：

```
/initializer
```

The skill will: / 技能将会：
1. **Analyze** your project (language, framework, structure, existing configs) / **分析** 你的项目（语言、框架、结构、已有配置）
2. **Ask** you about preferences (AI tools, sub-agents, safety contracts) / **询问** 你的偏好（AI 工具、子代理、安全合约）
3. **Generate** all configuration files tailored to your project / **生成** 所有针对你项目定制的配置文件
4. **Clean up** any existing scattered AI configs / **清理** 已有的零散 AI 配置

### CLI Script / CLI 脚本

```bash
bash scripts/init.sh [project-path]
```

Interactive prompts guide you through setup. Generates basic templates with variable substitution (less intelligent than the skill version but works without Claude Code).

交互式提示引导完成设置。生成带变量替换的基础模板（不如 Skill 版智能，但无需 Claude Code）。

## Supported Project Types / 支持的项目类型

| Language / 语言 | Format Hook / 格式化钩子 | Key Sub-Agents / 关键子代理 |
|---|---|---|
| Shell/Bash | shfmt | bash compatibility reviewer, safety reviewer / bash 兼容性审查、安全审查 |
| Go | goimports/gofmt | concurrency reviewer, error handling reviewer / 并发审查、错误处理审查 |
| JS/TS/Node | prettier/eslint | type safety reviewer, dependency reviewer / 类型安全审查、依赖审查 |
| Python | ruff/black | typing reviewer, security reviewer / 类型审查、安全审查 |
| Rust | rustfmt/clippy | unsafe reviewer, memory reviewer / unsafe 审查、内存审查 |
| Java | google-java-format | null-safety reviewer, concurrency reviewer / 空安全审查、并发审查 |

## Generated File Structure / 生成的文件结构

After initialization, your project will have: / 初始化后，你的项目将包含：

```
your-project/
├── AGENTS.md                  # Single source of truth for all AI agents / 所有 AI 代理的单一真相源
├── CLAUDE.md                  # Symlink or copy of AGENTS.md / AGENTS.md 的符号链接或副本
├── .claude/
│   ├── settings.json          # Hook configuration (auto-format) / 钩子配置（自动格式化）
│   ├── agents/                # Specialized reviewer sub-agents / 专业化审查子代理
│   │   ├── safety-reviewer.md
│   │   ├── portability-reviewer.md
│   │   └── ...
│   ├── hooks/
│   │   └── format-on-edit.sh  # Auto-format on every Claude edit / 每次 Claude 编辑时自动格式化
│   └── skills/
│       └── update-config/
│           └── SKILL.md       # One-click config sync skill / 一键配置同步技能
├── .cursor/rules/             # (if Cursor selected) Translated from AGENTS.md / （如选择 Cursor）从 AGENTS.md 翻译
├── .windsurfrules             # (if Windsurf selected) Translated from AGENTS.md / （如选择 Windsurf）从 AGENTS.md 翻译
└── .scaffold-backup/          # Cleaned-up old AI configs moved here / 清理的旧 AI 配置移至此处
```

## Philosophy / 设计理念

**One document, many tools.** Write your project knowledge once in `AGENTS.md`, and every AI tool (Claude Code, Cursor, Windsurf, Cline, Codex, Gemini) gets the same instructions — translated with minimal overhead, never duplicated.

**一份文档，多种工具。** 在 `AGENTS.md` 中一次写下项目知识，所有 AI 工具（Claude Code、Cursor、Windsurf、Cline、Codex、Gemini）获得相同指令 — 最小开销翻译，永不重复。

**Safety as contracts, not suggestions.** When your project has destructive operations (file deletion, database mutations, system modifications), AI-Initializer generates enforceable safety contracts with severity tiers and deterministic reviewer sub-agents.

**安全即合约，而非建议。** 当项目涉及破坏性操作（文件删除、数据库变更、系统修改），AI-Initializer 生成可执行的安全合约，含严重性分级和确定性审查子代理。

**Living memory, not static docs.** Pitfall documentation captures real bugs with root causes. Hotspot ownership maps critical files to required test commands. These grow with your project.

**活记忆，而非静态文档。** 陷阱文档记录真实 bug 及根因。热点所有权映射关键文件到必须运行的测试命令。这些随项目一起成长。

## License / 许可证

MIT