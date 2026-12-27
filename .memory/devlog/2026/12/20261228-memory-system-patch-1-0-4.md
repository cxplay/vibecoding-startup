---
date: 2026-12-28
title: 吸收 1.0.3 升级反馈并发布模板 1.0.4 补丁
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.0.4, 升级反馈, 已知预算例外, INFO/WARN, 完整 AGENTS, 审计片段, 未提交批次]
refs:
  - .memory/VERSION
  - template/.memory/VERSION
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/.memory/state/verify.md
  - .memory/state/verify.md
  - template/.memory/README.md
  - .memory/README.md
  - template/doc/memory-audit-snippets.md
  - docs/memory-audit-snippets.md
  - template/.opencode/commands/memory-audit.md
  - .opencode/commands/memory-audit.md
---

## 结论

已吸收 `chunk-deliver` 对 `1.0.3` 的反馈，以补丁 `1.0.4` 发布（`memory_schema` 保持 `1.0.0`）：

- `state/verify.md` 增加可选「已知预算例外（INFO）」小节与登记格式；`.memory/README`、升级指南、`/memory-audit`、审计片段先查已登记例外汇总：已登记 `INFO`（带原因），未登记超限 `WARN`；Python 只读脚本支持例外识别并输出 infos。
- 本地化/合并指南与矩阵更新：项目可选择精简摘要或在软预警例外下恢复完整模板章节，按上下文记录原因，不覆盖项目不变量/地图/固定提交规范。
- `/memory-audit` 明确可选只读机械片段指引与 `ERROR`/`WARN`/`INFO` 语义、敏感模式只报位置；`doc/memory-audit-snippets.md` 增加最短快速检查（必需文件+预算+忽略规则），模板与根同步。
- 升级指南执行边界与结束步骤补充：汇报未提交批次覆盖的 `template_release` 范围及已提交/未提交边界；多补丁合并提交在正文注明范围。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.0.4`；CHANGELOG 新增 `1.0.4` 与 `1.0.3 → 1.0.4` 合并矩阵；README/升级指南当前版本同步。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 1.0.3 升级反馈（用户提供，2026-12-28）。
- `[observed]` 变更见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check`；可选审计脚本试跑通过（errors=0 warnings=0 infos=0）。

## 踩坑 / 已排除方案

- 不强制项目使用精简或完整 AGENTS 其中之一；不把已登记预算例外当失败；不把审计片段设为强制运行时依赖。
