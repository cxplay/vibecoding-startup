# 当前状态

> 最近更新：2026-12-28（模板 1.4.0 + [Unreleased] 公开准备）

## 项目现状

`vibecoding-startup` 是面向 OpenCode（V2）的 vibe coding 工作区启动模板仓库。核心产物 `template/` 提供可复制/合并到目标项目的 `AGENTS.md`、`.memory/` 记忆骨架、6 个 OpenCode 命令、工作流指南、环境检查清单、lint/忽略配置与可选 Betterleaks 泄露扫描基线；维护者文档位于 `docs/`（设计哲学源、适配提示词、本仓库运行使用的操作指南）。本仓库现已在根目录自举接入同一套记忆系统与运行配置（根 `AGENTS.md`、`.memory/`、`.opencode/commands/`、`opencode.json`、`.markdownlint-cli2.jsonc`、`.betterleaksignore`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`），无编程语言构建步骤，验证依赖 Markdown lint、离线链接检查、检索与可选泄露扫描。

## 当前焦点

<!-- 只保留当前焦点指针，不复制任务细节：用户显式 /checkpoint 或 /recap 时更新；多个并行任务看 .memory/index.md 活动交接表。 -->

- 任务：template-maintenance
- 活动交接：.memory/handoffs/2026/12/20261228-template-memory-bootstrap.md
- 摘要：当前模板发布 1.4.0（`memory_schema` 仍为 1.0.0）：1.1.x–1.4.0 已包含 Betterleaks 可选泄露扫描/静默/裸 SemVer、会话脚本 `-StagedOnly`/`-SummaryOnly`、会话检查显著性与暂存后提交门禁及已发布 tags `v1.1.0`–`v1.4.0`；`CHANGELOG.md` `[Unreleased]` 记录公开仓库准备变更（整仓库 `MIT OR CC0-1.0` 双许可 `LICENSE*`、README agent 安装/升级提示与 License、升级指南 AI 辅助升级、`.github/workflows/release.yml` 自动从 CHANGELOG 小节发布 GitHub Release），暂不升级 `template_release`（保持 1.4.0，未创建新 tag），待后续统一发布；后续继续按真实试用反馈迭代、继任演练与可选审计脚本化验证。
