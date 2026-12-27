---
date: 2026-12-28
title: 发布记忆系统模板 1.0.1 补丁版本
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [发布, 1.0.1, 补丁, template_release, memory_schema, 升级反馈]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - README.md
  - docs/upgrading-memory-system.md
---

## 结论

根据 `chunk-deliver` 真实升级反馈，将吸收后的指南/模板改进作为模板补丁版本 `1.0.1` 发布：根与模板 `.memory/VERSION` 更新 `template_release: 1.0.1`，`memory_schema` 保持 `1.0.0`，`CHANGELOG.md` 新增 `1.0.1` 条目，`README.md` 与升级指南同步当前版本；目标项目 `1.0.0` 可按 site schema 兼容直接合并文档/指南，无需迁移记忆结构。发布后创建本地 annotated tag `v1.0.1`（不 push）。

## 改动 / 证据

- `[stated]` 用户同意按 patch 发布流程提交并打 tag，并将在 `chunk-deliver` 继续追随版本升级（2026-12-28）。
- `[observed]` 变更见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check`。

## 踩坑 / 已排除方案

- 不将文档/指南兼容修正作为 `memory_schema` 升级；不移动/重打 `v1.0.0` tag。
