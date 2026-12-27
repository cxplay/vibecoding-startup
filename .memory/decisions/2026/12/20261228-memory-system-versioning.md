---
id: 20261228-memory-system-versioning
date: 2026-12-28
title: 引入模板发布与记忆格式版本标记及升级指南
status: accepted        # accepted | needs_review | superseded
scope: [".memory/VERSION", "template/.memory/VERSION", "CHANGELOG.md", "docs/upgrading-memory-system.md", "template/ENVIRONMENT_CHECKLIST.md", ".opencode/commands/memory-audit.md"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 版本策略、兼容规则、迁移方式或模板分发方式改变时
cues: [版本化, memory_schema, template_release, 1.0.0, 升级, 迁移]
refs: [template/.memory/VERSION, .memory/VERSION, CHANGELOG.md, docs/upgrading-memory-system.md, template/ENVIRONMENT_CHECKLIST.md, template/.opencode/commands/memory-audit.md]
---

## 背景

已有一个使用初始提交 `94ddc34` 原型记忆系统的项目，当前模板记忆系统经历多轮重构并准备作为正式 `1.0.0` 发布。需要区分模板发布版本、记忆格式版本与目标项目版本，并为使用模板的项目提供可判断兼容性与手动升级的依据，避免未来每次升级都靠猜测目录/字段变化。

## 决策

- 模板仓库使用 Git tag（`v1.0.0`）与根 `CHANGELOG.md` 记录发布版本；`94ddc34` 作为 `0.1.0-prototype` 原型基线记录（已创建本地 tag `v0.1.0-prototype`）。
- 记忆系统格式用独立 SemVer 标记 `.memory/VERSION`（模板与根自举各一份）：`memory_schema: 1.0.0`（结构/字段/状态/命名兼容版本）与 `template_release: 1.0.0`（模板来源版本）。
- 新增根 `docs/upgrading-memory-system.md`（不随 `template/` 分发）说明版本概念、SemVer 规则、通用升级流程、`0.x → 1.0.0` 手动迁移说明与发布维护者清单；升级/迁移必须由用户确认，不自动重写历史记忆。
- `/memory-audit`、`ENVIRONMENT_CHECKLIST.md` C04、`.memory/README.md`、`AGENTS.md` 与模板工作流指南纳入版本标记检查/说明。

## 被否决的方案

- 只使用模板发布版本一个号：无法区分文档/命令兼容改动与记忆结构破坏性变更。
- 只打 Git tag 不写 `.memory/VERSION`：目标项目复制后脱离仓库历史，无法从自身判断所兼容的格式。
- 自动迁移脚本重写目标项目历史：违反历史不可静默删除/改写与手动审查原则；升级指南与审计提示更可控。

## 适用范围与例外

目标项目升级时按 `memory_schema` 判断 major 兼容性；`template_release` 用于查发布说明；不自动迁移历史记忆。模板仓库 `docs/upgrading-memory-system.md` 不进入 `template/`，避免再次出现设计源随产物分发的问题。

## 影响

影响 `template/.memory/VERSION`、根 `.memory/VERSION`、`CHANGELOG.md`、`docs/upgrading-memory-system.md`、根/模板 `ENVIRONMENT_CHECKLIST.md`（C04）、根/模板 `.opencode/commands/memory-audit.md`、根/模板 `AGENTS.md`、`.memory/README.md`、`docs/ai-development-workflow.md`、根 `README.md`；发布时创建 `v0.1.0-prototype` 与 `v1.0.0` 本地 annotated tag（不自动 push）。

## 证据

- `[stated]` 用户明确表示已有项目使用初始提交 `94ddc34` 原型记忆系统，当前版本应作为正式 `1.0.0`，并希望为模板中的记忆系统做版本化标记以支持未来升级（2026-12-28）；用户确认按该方案实施。
- `[observed]` 初始原型目录结构可从提交 `94ddc34` 查证（扁平 `decisions/NNNN-slug.md`、`devlog/YYYY-MM-DD.md`、`handoffs/YYYY-MM-DD-slug.md`，无 rules/incidents/pending/archive/VERSION）；当前模板与根自举文件已加入 `VERSION`、升级指南与检查逻辑。
