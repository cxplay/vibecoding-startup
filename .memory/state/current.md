# 当前状态

> 最近更新：2026-12-28（模板记忆系统自举接入）

## 项目现状

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库。核心产物 `template/` 提供可复制/合并到目标项目的 `AGENTS.md`、`.memory/` 记忆骨架、6 个 OpenCode 命令、工作流指南、环境检查清单与 lint 配置；维护者文档位于 `docs/`（设计哲学源、适配提示词、本仓库运行使用的操作指南）。本仓库现已在根目录自举接入同一套记忆系统与运行配置（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`），无编程语言构建步骤，验证依赖 Markdown lint、离线链接检查与检索。

## 当前焦点

<!-- 只保留当前焦点指针，不复制任务细节：用户显式 /checkpoint 或 /recap 时更新；多个并行任务看 .memory/index.md 活动交接表。 -->

- 任务：template-maintenance
- 活动交接：.memory/handoffs/2026/12/20261228-template-memory-bootstrap.md
- 摘要：模板记忆系统设计已完成多轮子代理评审并自举接入本仓库，版本化与升级指南已加入；已吸收 chunk-deliver 1.0.0–1.0.4 真实升级反馈并同步模板，当前补丁发布 1.0.5（`memory_schema` 仍为 1.0.0，修复审计片段已知预算例外注释误判并补充 PowerShell 片段语义一致性与 slug 规则提示）；后续继续按真实试用反馈迭代、继任演练与可选审计脚本化验证。
