# 当前状态

> 最近更新：2026-12-28（模板 1.5.1）

## 项目现状

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库。核心产物 `template/` 提供可复制/合并到目标项目的 `AGENTS.md`、`.memory/` 记忆骨架、6 个 OpenCode 命令、工作流指南、环境检查清单、lint/忽略配置与可选 Betterleaks 泄露扫描基线；维护者文档位于 `docs/`（设计哲学源、适配提示词、本仓库运行使用的操作指南）。本仓库现已在根目录自举接入同一套记忆系统与运行配置（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`），无编程语言构建步骤，验证依赖 Markdown lint、离线链接检查、检索与可选泄露扫描。

## 当前焦点

<!-- 只保留当前焦点指针，不复制任务细节：用户显式 /checkpoint 或 /recap 时更新；多个并行任务看 .memory/index.md 活动交接表。 -->

- 任务：template-maintenance
- 活动交接：.memory/handoffs/2026/12/20261228-template-memory-bootstrap.md
- 摘要：当前模板发布 1.5.1（`memory_schema` 仍为 1.0.0）：1.5.1 吸收下游反馈，在工作流根/模板文档的「所有等级共同硬边界」总结句（1.1 摘要与记忆写入权限小节）及「大型项目精简版 AGENTS 记忆章节」`硬边界` 示例条目补充隐私/可见性条款（不记录与项目无关的个人特质/人格/价值观评价，仓库内记忆默认与仓库同等可见/公开仓库即公开），根 README 硬边界摘要同步；1.5.0 已含整仓库 `MIT OR CC0-1.0` 双许可、README agent 安装/升级提示与协作指南、`release.yml` 自动发布、设计哲学第 12 节局限与非目标及模板/根工作流 1.1/隐私可见性边界；`v1.4.0`/`v1.5.0` 公开 tag 保留不动，待提交后创建 `v1.5.1` tag；后续继续按真实试用反馈迭代、继任演练与可选审计脚本化验证。
