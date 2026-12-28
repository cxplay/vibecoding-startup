---
date: 2026-12-28
title: 吸收 1.5.0 反馈并发布模板 1.5.1：同步工作流硬边界摘要与精简版 AGENTS 的隐私/可见性条款
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.5.1, 升级反馈, 隐私, 可见性, 硬边界, 精简版 AGENTS, ai-development-workflow]
refs:
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - README.md
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - .memory/VERSION
  - template/.memory/VERSION
  - .memory/state/current.md
---

## 结论

已吸收下游对 1.5.0 的升级反馈并发布模板 `1.5.1` 补丁（`memory_schema` 保持 `1.0.0`）：

- `template/doc/ai-development-workflow.md` 与根 `docs/ai-development-workflow.md` 三处硬边界摘要补充隐私/可见性条款：1.1 设计思路的「所有等级共同硬边界」总结句、记忆写入权限等级的「所有等级共同硬边界」总结句，以及「大型项目精简版 AGENTS 记忆章节（可选）」的 `硬边界` 示例条目。
- 补充条款与 1.5.0 的 `AGENTS.md`/`.memory/README.md`/`state/verify.md` 一致：不记录与项目无关的个人特质、人格或价值观评价，仓库内记忆默认视为与仓库同等可见（公开仓库即公开）；精简版片段保持紧凑表述。
- 根 `README.md` 通用设计约定的所有等级硬边界摘要同步补充；根/模板 `.memory/VERSION` 更新 `template_release: 1.5.1`，CHANGELOG 增加 1.5.1 小节与 `1.5.0 → 1.5.1` 合并矩阵，README/升级指南版本同步；模板脚本/命令/结构无变化。

## 改动 / 证据

- `[stated]` 反馈来源：下游升级反馈指出 1.5.0 已将隐私/可见性边界同步到 `template/AGENTS.md`、`template/.memory/README.md`、`template/.memory/state/verify.md` 与工作流 1.1，但工作流「所有等级共同硬边界」总结句与精简版 AGENTS 片段仍为旧版表述；下游已在本地文档自行补全，建议在 1.5.x 同步。
- `[observed]` 修改前确认 `docs/ai-development-workflow.md` 与 `template/doc/ai-development-workflow.md` 两处全等级硬边界与精简版片段均缺少 1.5.0 隐私/可见性条款；根 `README.md` 通用设计约定亦有同类旧摘要。
- `[observed]` 验证：`scripts/session-check.ps1 -SummaryOnly` 通过（PASS / FAIL 0 / SKIP 见日志；无暂存改动时 staged Betterleaks 为 SKIP）；`git diff --check` 通过；模板边界检索无设计哲学引用；根/模板 `.memory/VERSION` 均为 `template_release: 1.5.1`。

## 踩坑 / 已排除方案

- 未改变模板脚本、命令或记忆结构，仅文档摘要文字修正；按仓库 SemVer 规则属于 Patch（`1.5.1`），`memory_schema` 保持 `1.0.0`。
- 根/模板工作流需手动同步；本次两处及 1.1 摘要同步修改，避免只改模板导致根自举副本漂移。
- 待提交后按既有流程创建 `v1.5.1` tag（不自动 push）；`v1.5.0` 公开 tag 保留不动。
