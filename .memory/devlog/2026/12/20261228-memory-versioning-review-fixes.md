---
date: 2026-12-28
title: 记忆系统版本化方案评审修正
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [版本化, 评审, 迁移, memory-schema, 升级指南, tag]
refs:
  - docs/upgrading-memory-system.md
  - CHANGELOG.md
  - template/.opencode/commands/memory-audit.md
  - .opencode/commands/memory-audit.md
  - AGENTS.md
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - .memory/decisions/2026/12/20261228-memory-system-versioning.md
  - .memory/state/current.md
---

## 结论

根据四份子代理对版本化方案的评审意见完成修正：

- 迁移判定不再把缺失 `VERSION` 一律视为 0.x，必须先匹配原型指纹；指纹不符/结构混合则停止并询问。
- 迁移步骤补齐 `decisions/TEMPLATE.md`、`devlog/TEMPLATE.md`、`handoffs/TEMPLATE.md`，明确不覆盖已有 `state/*`、合并保留旧 open-issues 与旧 current 内容、补齐关键元数据字段、迁移后扫描旧路径引用。
- 明确 `last_verified` 迁移时保留原记录日期或标 `needs_review`，禁止刷成迁移日期；`VERSION` 仅在迁移验证通过后写入。
- 澄清 `template_release` 语义与模板发布 SemVer 关系；`/memory-audit` 增加支持范围、关键结构一致性与根/模板 `VERSION` 交叉检查。
- 根 `AGENTS.md` 移除硬编码版本号，以 `.memory/VERSION` 为准；CHANGELOG 明确 `0.1.0-prototype` 与 tag；升级指南/维护者清单补双工作流文档同步与 tag 手动 push 说明。

## 改动 / 证据

- `[observed]` 参见本条目 refs 文件与 `docs/upgrading-memory-system.md`；四份子代理评审意见已于 2026-12-28 处理。
- 版本 tag：本地 `v0.1.0-prototype` 指向 `94ddc34`；`v1.0.0` 将在本次修正提交后重新指向最终 1.0.0 提交（尚未 push）。

## 踩坑 / 已排除方案

- 不自动判定未知结构为 0.x、不提前写入目标版本 `VERSION`、不自动迁移历史记录。
