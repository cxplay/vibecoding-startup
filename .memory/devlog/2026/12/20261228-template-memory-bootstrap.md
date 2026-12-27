---
date: 2026-12-28
title: 模板记忆系统设计与本仓库自举接入
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [记忆系统, 自举, 哲学, 模板, 评审, pending, archive, 继任演练]
refs:
  - README.md
  - AGENTS.md
  - docs/memory-system-design-philosophy.md
  - template/.memory/README.md
  - template/.memory/rules.md
  - template/.memory/state/pending.md
  - template/.memory/archive/README.md
  - .memory/README.md
  - .memory/decisions/2026/12/20261228-configurable-memory-permissions.md
  - .memory/decisions/2026/12/20261228-template-product-boundary.md
  - .memory/decisions/2026/12/20261228-task-handoff-pending-archive.md
---

## 结论

模板的记忆管理系统完成多轮设计、子代理评审与修复，并在本模板仓库根目录自举接入：根 `.memory/` 记录模板维护者记忆，`template/.memory/` 保持为目标项目空白骨架；完整设计哲学仅存根 `docs/`（不随模板分发），模板内自包含运行规则与精简设计要点。

关键设计已落地：可配置写入权限 L0–L3（默认 L2）、写入决策门与来源标签不洗白、`state/pending.md` 待确认草稿（双字段、确认留痕/归档）、规则/事故/devlog 元数据与 `needs_review`/`reopen_when`、单一任务模型按 `(task, branch, worktree)` 现场、`archive/` 冷归档与索引、可选独立继任演练、证据优先序与受控擦除例外。

## 改动 / 证据

- `[stated]` 用户连续确认默认 L2、pending 独立文件、archive 目录+索引、继任演练作为 `/memory-audit` 可选环节、设计哲学移出模板产物并只留一个 `docs/` 目录。
- `[observed]` 相关提交：`389df3c`、`a5b32a4`、`d0597ec`、`add4816`、`db6ef02`、`b4208ad`、`db79ffc`、`5b1f51d`、`90c62c2`，以及本次自举接入。
- `[observed]` 验证命令通过：`markdownlint-cli2`、`lychee --offline`、占位/边界检索；四份子代理（general/reviewer/explore/debug）多轮复审通过并修复剩余问题。

## 踩坑 / 已排除方案

- 哲学全文复制进 `template/doc/` 会双源漂移且增加目标项目负担；改为设计源只留 `docs/`，模板内只留精简设计要点 + 无链接上游提示。
- pending 与 `evidence_source` 混在一个 `[suggested]` 标签会丢失真实来源；改为 `proposal_status` 与 `evidence_source` 独立，提升保留原标签和确认痕迹。
- 仅按 `task` 唯一 active handoff 会误伤并行 worktree；改为按 `(task, branch, worktree)` 现场。
- 继任演练同会话自评不具独立性；严格演练要求新会话/独立 agent，否则只能记为文档走查。
- 根仓库自举使用 `docs/`（不新建 `doc/`），避免与 `template/doc/` 混淆；模板内文档的 `doc/...` 仍是目标项目部署路径约定。

## 排障证据（可选，涉及排障 / 复现时填写）

- 复现命令与退出码：见 `.memory/state/verify.md`；`markdownlint-cli2` 退出码 0、`lychee --offline` 无错误。
- 错误签名（error_signature）：无
- 关键报错切片（≤20 行，自包含且已脱敏；临时日志路径仅作辅助）：无
- 环境快照（env_snapshot）：Windows / PowerShell / OpenCode V2 / Node + markdownlint-cli2 + lychee + rg（版本以当前环境为准）
- 当前假设：模板与根自举文档现在可支撑真实项目试用；待真实目标项目验证。
- 已排除方案与依据：见上节踩坑/已排除方案。
