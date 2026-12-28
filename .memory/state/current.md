# 当前状态

> 最近更新：2026-12-28（模板 1.3.0）

## 项目现状

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库。核心产物 `template/` 提供可复制/合并到目标项目的 `AGENTS.md`、`.memory/` 记忆骨架、6 个 OpenCode 命令、工作流指南、环境检查清单、lint/忽略配置与可选 Betterleaks 泄露扫描基线；维护者文档位于 `docs/`（设计哲学源、适配提示词、本仓库运行使用的操作指南）。本仓库现已在根目录自举接入同一套记忆系统与运行配置（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`），无编程语言构建步骤，验证依赖 Markdown lint、离线链接检查、检索与可选泄露扫描。

## 当前焦点

<!-- 只保留当前焦点指针，不复制任务细节：用户显式 /checkpoint 或 /recap 时更新；多个并行任务看 .memory/index.md 活动交接表。 -->

- 任务：template-maintenance
- 活动交接：.memory/handoffs/2026/12/20261228-template-memory-bootstrap.md
- 摘要：当前模板发布 1.3.0（`memory_schema` 仍为 1.0.0）：在 1.1.x Betterleaks 可选泄露扫描/`--log-level warn`/裸 SemVer 与 `.betterleaksignore` 基线、1.2.x 项目本地化会话脚本 `scripts/session-check.ps1` 基础上，依据新反馈并吸收 4 份子代理评审，提高 session-check 在 AGENTS/记忆模板与 `/resume`/`/recap`/提交前节点中的显著性，明确默认触发、暂存后提交门禁（暂存区 `PASS`、门禁 `FAIL` 停止）、`SKIP`/`FAIL` 处理、结果复用/必需检查补跑与无脚本兜底，并同步精简版 AGENTS、handoff 模板、`/.memory` 文档与合并矩阵；后续继续按真实试用反馈迭代、继任演练与可选审计脚本化验证。
