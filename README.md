<div align="center">

# AI-Initializer

**One skill → full AI config for any project**

**一个 Skill → 为任意项目生成完整 AI 配置**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Based on Mole](https://img.shields.io/badge/Based%20on-tw93/Mole-8A2BE2.svg)](https://github.com/tw93/Mole)
[![Patterns](https://img.shields.io/badge/Patterns-8-green.svg)]()

Based on [tw93/Mole](https://github.com/tw93/Mole)'s 8 proven AI architecture patterns.

基于 [tw93/Mole](https://github.com/tw93/Mole) 验证的 8 大 AI 架构模式。

[English](#-quick-start) · [中文](#-快速开始) · [Examples](examples/README.md)

</div>

---

## ⚡ Quick Start

**3 steps to AI-ify your project / 3 步让你的项目拥有完整 AI 配置：**

```bash
# 1. Install / 安装
claude /plugin install github:your-username/AI-Initializer

# 2. Run / 运行
cd your-project && /initializer

# 3. Done ✓ / 完成 ✓
``>

<details>
<summary>Other install methods / 其他安装方式</summary>

**Manual copy / 手动复制：**
```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
mkdir -p .claude/skills/initializer
cp -r AI-Initializer/{SKILL.md,templates,prompts} .claude/skills/initializer/
```

**CLI script (works without Claude Code) / CLI 脚本（无需 Claude Code）：**
```bash
git clone https://github.com/your-username/AI-Initializer
cd your-project
bash AI-Initializer/scripts/init.sh
``>

</details>

---

## ✨ What It Does / 功能概述

`/initializer` analyzes your project and generates a **complete AI configuration system** in 10 phases:

`/initializer` 分析你的项目，通过 10 个阶段生成**完整的 AI 配置体系**：

| Phase / 阶段 | What happens / 生成内容 |
|---|---|
| 1. Analyze | Detect language, framework, structure, existing configs / 检测语言、框架、结构、已有配置 |
| 2. AGENTS.md | Single source of truth for all AI tools / 所有 AI 工具的单一真相源 |
| 3. Hotspots | Critical files → required test commands / 关键文件 → 必须运行的测试命令 |
| 4. Pitfalls | Real bugs with root cause analysis / 真实 bug 及根因分析 |
| 5. Contracts | P0/P1/P2 safety tiers / P0/P1/P2 安全分级 |
| 6. Sub-agents | Specialized reviewer agents / 专业化审查子代理 |
| 7. Hooks | Auto-format on every edit / 每次编辑自动格式化 |
| 8. Cross-tool | Cursor/Windsurf/Cline/Codex/Gemini rules / 跨工具规则翻译 |
| 9. Skills | Update-config skill template / 配置同步技能模板 |
| 10. Cleanup | Remove scattered AI configs → `.scaffold-backup/` / 清理零散配置 → `.scaffold-backup/` |

---

## 🧬 The 8 Patterns / 8 大模式

Based on what makes Mole's AI config work at scale:

基于 Mole 的 AI 配置在规模化项目中行之有效的模式：

<table>
<tr>
<td width="50%">

### 1 · Single Source of Truth
### 单一真相源
`AGENTS.md` → all AI tools read the same document. `CLAUDE.md` is just a symlink.
`AGENTS.md` → 所有 AI 工具读取同一份文档。`CLAUDE.md` 仅是符号链接。

### 2 · Layered Agents
### 分层代理
`.claude/agents/` adds narrow-domain reviewers — deterministic output, binary verdicts.
`.claude/agents/` 添加窄域审查代理 — 确定性输出，二元裁决。

### 3 · Hook-Driven Format
### Hook 驱动格式化
PostToolUse hook auto-formats every file Claude edits. No formatting drift.
PostToolUse 钩子自动格式化 Claude 编辑的每个文件。无格式漂移。

</td>
<td width="50%">

### 4 · Skill as Boundary
### Skill 作为边界
User-only skills with guard rails for irreversible actions (publishing, deleting).
用户技能配备护栏，防止不可逆操作（发布、删除等）。

### 5 · Cross-Tool Coverage
### 跨工具覆盖
Cursor/Windsurf/Cline/Codex/Gemini — translated from AGENTS.md, not rewritten.
从 AGENTS.md 翻译生成，而非重写。

### 6 · Pitfall Memory
### 陷阱记忆
Living docs of real bugs with root causes. Prevents repeat mistakes.
记录真实 bug 及根因的活文档。防止重复犯错。

### 7 · Hotspot Ownership
### 热点所有权
Critical files → domain → required test commands. Actionable immediately.
关键文件 → 领域 → 必须运行的测试命令。即刻可执行。

### 8 · Safety Contracts
### 安全合约
P0/P1/P2 severity tiers, deterministic enforcement, scope boundaries.
P0/P1/P2 严重性分级，确定性执行，范围边界明确。

</td>
</tr>
</table>

---

## 🗂️ Generated Structure / 生成结构

After `/initializer`, your project looks like this:

运行 `/initializer` 后，你的项目结构如下：

```
your-project/
├── AGENTS.md                  # ← All AI tools read this / 所有 AI 工具读取此文件
├── CLAUDE.md                  # ← symlink → AGENTS.md / 符号链接
├── .claude/
│   ├── settings.json          # Hook config / 钩子配置
│   ├── agents/                # Reviewer sub-agents / 审查子代理
│   │   ├── safety-reviewer.md
│   │   ├── portability-reviewer.md
│   │   └── ...
│   ├── hooks/
│   │   └── format-on-edit.sh  # Auto-format / 自动格式化
│   └── skills/
│       └── update-config/
│           └── SKILL.md       # Config sync / 配置同步
├── .cursor/rules/             # ← Translated from AGENTS.md / 从 AGENTS.md 翻译
│   ├── project-rules.mdc
│   └── test-safety.mdc
└── .scaffold-backup/          # Old configs moved here / 旧配置移至此
```

<details>
<summary>Supported project types / 支持的项目类型</summary>

| Language / 语言 | Format Hook / 格式化钩子 | Sub-Agents / 子代理 |
|---|---|---|
| Shell/Bash | `shfmt` | bash compatibility, safety / bash 兼容性、安全 |
| Go | `goimports` / `gofmt` | concurrency, error handling / 并发、错误处理 |
| JS/TS/Node | `prettier` / `eslint` | type safety, dependency / 类型安全、依赖 |
| Python | `ruff` / `black` | typing, security / 类型、安全 |
| Rust | `rustfmt` / `clippy` | unsafe, memory / unsafe、内存 |
| Java | `google-java-format` | null-safety, concurrency / 空安全、并发 |

The skill auto-detects your project language and selects the appropriate templates. If your project uses multiple languages, it generates combined configurations.

Skill 自动检测项目语言并选择合适的模板。多语言项目会生成组合配置。

</details>

---

## 💡 Philosophy / 设计理念

> **One document, many tools.** / **一份文档，多种工具。**
>
> Write once in `AGENTS.md` — every AI tool gets the same instructions, translated with minimal overhead, never duplicated.
> 在 `AGENTS.md` 中一次写下 — 所有 AI 工具获得相同指令，最小开销翻译，永不重复。

> **Safety as contracts, not suggestions.** / **安全即合约，而非建议。**
>
> Destructive operations get enforceable contracts with severity tiers and deterministic reviewers — not gentle warnings that AI agents ignore.
> 破坏性操作获得可执行合约，含严重性分级和确定性审查代理 — 而非 AI 代理会忽略的温和警告。

> **Living memory, not static docs.** / **活记忆，而非静态文档。**
>
> Pitfall docs capture real bugs with root causes. Hotspot maps link files to test commands. These grow with your project.
> 陷阱文档记录真实 bug 及根因。热点映射链接文件到测试命令。这些随项目一起成长。

---

## 🔗 Acknowledgments / 致谢

- [tw93/Mole](https://github.com/tw93/Mole) — The 8 patterns are extracted from Mole's production AI configuration. / 8 大模式源自 Mole 的生产级 AI 配置。
- [othneildrew/Best-README-Template](https://github.com/othneildrew/Best-README-Template) — README structure inspiration. / README 结构灵感来源。

---

## 📄 License / 许可证

[MIT](LICENSE)