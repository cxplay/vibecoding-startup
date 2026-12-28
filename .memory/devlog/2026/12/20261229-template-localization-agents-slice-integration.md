---
date: 2026-12-29
title: 集成 /agents-md-slice 与 /template-localization 命令及模板 1.6.0 同步
status: active
last_verified: 2026-12-29
task: template-maintenance
cues:
  - agents-md-slice
  - template-localization
  - AGENTS.md 按需拆分
  - 模板本地化
  - 命令计数
refs:
  - template/.opencode/commands/agents-md-slice.md
  - template/.opencode/commands/template-localization.md
  - .opencode/commands/agents-md-slice.md
  - .opencode/commands/template-localization.md
  - docs/agents-md-slice.md
  - docs/template-localization.md
  - docs/ai-development-workflow.md
  - template/doc/ai-development-workflow.md
  - AGENTS.md
  - template/AGENTS.md
  - .memory/README.md
  - template/.memory/README.md
  - .memory/state/verify.md
  - template/.memory/state/verify.md
  - .opencode/commands/memory-audit.md
  - template/.opencode/commands/memory-audit.md
  - docs/memory-audit-snippets.md
  - template/doc/memory-audit-snippets.md
  - ENVIRONMENT_CHECKLIST.md
  - template/ENVIRONMENT_CHECKLIST.md
  - scripts/session-check.ps1
  - template/scripts/session-check.ps1
  - docs/adapt-to-project.md
  - docs/upgrading-memory-system.md
  - README.md
  - CHANGELOG.md
  - .memory/VERSION
  - template/.memory/VERSION
---

## 结论

- `[observed]` 完成两个可选命令的集成实施：`/agents-md-slice`（大型 `AGENTS.md` 按需无损切片，默认目标相邻 `doc/agents/`、根自举 `docs/agents/`）与 `/template-localization`（模板安装/升级对齐后按项目实际事实本地化，目标层级绝对路径可选，维护 `.memory/state/verify.md` 可选本地化基线）。
- `[observed]` 模板发布版本与根/模板 `.memory/VERSION` 更新为 `template_release: 1.6.0`，`memory_schema` 保持 `1.0.0`；命令口径统一为核心 6 个 + 可选 2 个（共 8 个模板命令），老项目兼容说明保留。
- `[observed]` 工作流（根/模板）新增「AGENTS.md 按需无损拆分（可选）」「模板本地化（可选）」、命令参考/5.3/FAQ/10.1/10.6 与精简版 `提交规范` 入口；`AGENTS.md`/`.memory/README.md`/`state/verify.md` 同步 authority、预算、切片与本地化基线说明；`/memory-audit` 与审计片段新增只读切片/基线检查（不自动修 `AGENTS.md`/存根/切片）；`session-check.ps1` 在切片目录存在时动态加入 lychee/Betterleaks 范围且不改变退出码/门禁语义；`ENVIRONMENT_CHECKLIST.md`、适配/升级指南、README、CHANGELOG 同步合并矩阵。

## 改动 / 证据

- `[observed]` 验证：`pwsh -NoProfile -File scripts/session-check.ps1 -SummaryOnly` → `PASS 7 / FAIL 0 / SKIP 1`（`SKIP` 为无 staged changes 的暂存区 Betterleaks）；`markdownlint-cli2`、`lychee --offline`（含活动文档/记忆与全仓库除归档）、根/模板占位与设计哲学边界检索均通过。
- `[observed]` 预算检查：根 `.memory/README.md` 200 非空行（上限 200）、模板 198；根 `state/verify.md` 50、模板 40（上限 80）；`AGENTS.md` 根 131、模板 80（上限 200）。
- `[observed]` 根与模板 `.memory/README.md`、`state/verify.md`、`memory-audit.md`、工作流文档、`memory-audit-snippets.md`、`ENVIRONMENT_CHECKLIST.md`、`session-check.ps1` 已同步；根/模板工作流差异仅为既有 `docs/` vs `doc/` 等路径差异。

## 踩坑 / 已排除方案

- `[observed]` 在 `.memory/README.md` 新增命令/预算行曾使根/模板非空行超过 200；通过合并命令行与预算行压缩回预算内（根 200、模板 198）。
- `[observed]` 模板与根自举命令副本的差异应仅为路径/维护仓库保护条目；根副本不得引用设计稿或临时反馈文档。

## 排障证据（可选）

- 未涉及排障。
