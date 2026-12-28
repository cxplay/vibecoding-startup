---
date: 2026-12-28
title: 修正 v1.5.1 发布记录：将随 tag 发布的 CI 修复条目归入 CHANGELOG 1.5.1 小节
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.5.1, 发布记录, CHANGELOG, Unreleased, Release notes, release.yml, tag]
refs:
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - .memory/state/current.md
  - .github/workflows/release.yml
---

## 结论

已处理 `chunk-deliver` 对 `1.5.0 → 1.5.1` 的复验反馈（非阻塞发布记录观察）：

- `v1.5.1` tag（`602dc27`）包含提交 `8263a07`（`fix(ci): 修复 SHA-256 仓库的 Release 工作流检出`），但其 CHANGELOG 条目原留在 `## [Unreleased]`；Release 工作流只提取 `## [X.Y.Z]` 小节，因此 `v1.5.1` Release notes 未包含该修复。
- 已将 `CHANGELOG.md` 中该条目从 `[Unreleased]` 移入 `## [1.5.1]` 小节并在 1.5.1 概述注明，移除空 `[Unreleased]`；1.5.1 目标项目合并矩阵不变（模板文件无新增改动）。
- 在 `docs/upgrading-memory-system.md` 发布维护者清单第 2 步补充：将 `[Unreleased]` 中所有随本次 tag 发布的条目（含仓库级 CI/文档修复）并入新版本小节并核对 `## [X.Y.Z]` 覆盖 tag 内容，无剩余条目时移除空 `[Unreleased]`。
- 不移动已公开的 `v1.5.1` tag、不改写历史，也不为此变更 `template_release`/`memory_schema`；已有 GitHub Release `v1.5.1` 的正文仍来自旧 tag 的 CHANGELOG，如需立即校正页面显示需维护者手动编辑 Release notes 或按后续版本发布。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 1.5.0 → 1.5.1 升级复验反馈指出 `v1.5.1` tag 包含 `8263a07` 但该条目仍在 `[Unreleased]`，建议移入 `[1.5.1]` 或调整到下一个 tag 边界，保持 tag 内容与 Release notes 一致。
- `[observed]` `git show v1.5.1:CHANGELOG.md` 与 `git tag --contains 8263a07` 确认 `8263a07` 已包含在 `v1.5.1` tag 且条目位于 `[Unreleased]`；GitHub API 查询 `v1.5.1` Release 正文确认未包含该 CI 修复条目。
- `[observed]` `.github/workflows/release.yml` 在 tag checkout 后仅提取 `## [X.Y.Z]` 小节，重新运行 `workflow_dispatch` 仍读取 `v1.5.1` tag 内旧 CHANGELOG；因此本次只修正主分支记录与流程清单，不移动公开 tag。
- `[observed]` 验证：`scripts/session-check.ps1 -SummaryOnly` 通过（PASS / FAIL 0 / SKIP 见日志）；`git diff --check` 通过。

## 踩坑 / 已排除方案

- 不移动/强推已公开的 `v1.5.1` tag，不 `amend`/`rebase` 共享历史；历史 tag 保留不动，以修正后的主分支 CHANGELOG 与后续发布为准。
- 不因仅修正发布记录而升级 `template_release` 或创建无模板变化的空版本 tag；模板目标项目合并矩阵保持 1.5.0 → 1.5.1 不变。
- 后续发布前应按发布清单将 `[Unreleased]` 条目归并到目标版本小节，避免 tag 已含提交但 release notes 遗漏。
