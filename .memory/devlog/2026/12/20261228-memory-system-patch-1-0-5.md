---
date: 2026-12-28
title: 修复预算例外解析误判并发布模板 1.0.5 补丁
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.0.5, 升级反馈, 预算例外, HTML 注释, 解析误判, memory-audit-snippets, slug]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/doc/memory-audit-snippets.md
  - docs/memory-audit-snippets.md
  - template/.memory/state/verify.md
  - .memory/state/verify.md
---

## 结论

已修复 `chunk-deliver` 1.0.4 反馈中指出的预算例外解析误判并发布 `1.0.5` 补丁（`memory_schema` 保持 `1.0.0`）：

- 审计片段的 Python/PowerShell 已知预算例外解析改为**先剥离 HTML 注释示例**，再按列表项精确提取文件名集合（不再整节子串匹配）；模板默认 `state/verify.md` 注释示例不会再把 `AGENTS.md` 误报为已登记例外。
- `state/verify.md` 示例改为占位符（`<相对路径>`、`<当前非空行>/<上限>`），注明只有注释外列表项有效，并补充可执行复核条件示例。
- PowerShell 第 0 节快速检查改为 `OVER-CHECK` 并指引第 2 节/Python 完整判定；第 2 节实现已登记 `INFO`/未登记 `WARN` 区分；`git check-ignore -v .memory` 增加 `LASTEXITCODE=1` 的 `OK` 提示。
- 审计片段文档补充路径命名规则（slug `[a-z0-9-]` 不含点号，版本用 `1-0-1`）与维护者自检说明；已用模板原始 `.memory` + 超限 `AGENTS.md` 临时夹具验证：仅注释示例输出 `WARN`、真实例外列表项输出 `INFO`。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.0.5`；CHANGELOG 新增 `1.0.5` 与 `1.0.4 → 1.0.5` 合并矩阵；README/升级指南同步版本。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 1.0.4 升级反馈（用户提供，2026-12-28）。
- `[observed]` 变更见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check`；临时夹具测试通过（注释示例→WARN，真实例外→INFO）。

## 踩坑 / 已排除方案

- 不用整节字符串子串判断例外；不从 HTML 注释示例里推断已登记例外；不把 PowerShell 快速检查未分 INFO/WARN 的结果当作最终判定。
