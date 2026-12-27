---
date: 2026-12-28
title: 引入模板发布版本与记忆格式版本标记
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [版本化, 1.0.0, memory_schema, template_release, 升级指南, 迁移]
refs:
  - template/.memory/VERSION
  - .memory/VERSION
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - .memory/decisions/2026/12/20261228-memory-system-versioning.md
  - template/ENVIRONMENT_CHECKLIST.md
  - ENVIRONMENT_CHECKLIST.md
  - template/.opencode/commands/memory-audit.md
  - .opencode/commands/memory-audit.md
---

## 结论

模板发布版本与记忆格式版本分离：模板发布记录在根 `CHANGELOG.md` 与 Git tag（目标 `v1.0.0`），记忆格式/兼容版本记录在 `.memory/VERSION`（`memory_schema: 1.0.0`、`template_release: 1.0.0`，模板与根自举各一份）。`0.x` 原型（初始提交 `94ddc34`）保留为历史基线并记录手动迁移说明；新增 `docs/upgrading-memory-system.md`（维护者/升级者文档，不随 `template/` 分发），`/memory-audit` 与 `ENVIRONMENT_CHECKLIST.md` C04 检查版本标记，缺失或格式不合法时报告但不自动迁移。

## 改动 / 证据

- `[stated]` 用户确认版本化方案（模板发布 1.0.0 + `.memory/VERSION` + 升级指南 + 检查逻辑 + tag）。
- `[observed]` 初始原型结构经 `git ls-tree 94ddc34` 核对；新增/更新文件见本条目 refs 与决策记录。

## 踩坑 / 已排除方案

- 只用一个版本号无法区分模板文档发布与记忆结构破坏性变更。
- 只在 Git tag 标记而没有 `.memory/VERSION`，目标项目复制后自身无法判断兼容性。
- 不做自动重写历史记录的迁移脚本；升级须人工审查、保留旧记录/归档。
