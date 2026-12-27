# 当前状态

> 最近更新：2026-12-28（模板记忆系统自举接入）

## 项目现状

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库。核心产物 `template/` 提供可复制/合并到目标项目的 `AGENTS.md`、`.memory/` 记忆骨架、6 个 OpenCode 命令、工作流指南、环境检查清单、lint/忽略配置与可选 Betterleaks 泄露扫描基线；维护者文档位于 `docs/`（设计哲学源、适配提示词、本仓库运行使用的操作指南）。本仓库现已在根目录自举接入同一套记忆系统与运行配置（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`），无编程语言构建步骤，验证依赖 Markdown lint、离线链接检查、检索与可选泄露扫描。

## 当前焦点

<!-- 只保留当前焦点指针，不复制任务细节：用户显式 /checkpoint 或 /recap 时更新；多个并行任务看 .memory/index.md 活动交接表。 -->

- 任务：template-maintenance
- 活动交接：.memory/handoffs/2026/12/20261228-template-memory-bootstrap.md
- 摘要：模板记忆系统设计已完成并自举接入本仓库；已吸收 chunk-deliver 1.0.0–1.0.4 升级反馈并迭代至 1.0.5；1.1.0 新增以 Betterleaks v2+ 为基线的可选泄露扫描工作流、可接受字串处理与 `.betterleaksignore` 基线（置于 markdownlint 之前，环境检查新增 C06a）；1.1.1 吸收 telegram-iv-bot 升级反馈，补充 `--log-level warn` 与 `-V` 裸 SemVer 说明；1.2.0 参考 chunk-deliver 一键收尾脚本，新增默认 PowerShell 7+ 的项目本地化会话启动/收尾脚本参考 `scripts/session-check.ps1` 与工作流 5.4；当前 1.2.1 吸收 telegram-iv-bot 1.2.0 反馈，修复 PowerShell 暂存区直接管道扫描并排除 `.memory/archive` 占位检查（`memory_schema` 仍为 1.0.0），并已获该目标项目复验确认闭合、无需模板改动；后续继续按真实试用反馈迭代、继任演练与可选审计脚本化验证。
