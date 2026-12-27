---
date: 2026-12-28
title: 新增项目本地化会话启动/收尾脚本参考并发布模板 1.2.0
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [session-check, PowerShell, 会话脚本, 启动收尾, 工具调用, 1.2.0]
refs:
  - template/scripts/session-check.ps1
  - scripts/session-check.ps1
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - template/AGENTS.md
  - AGENTS.md
  - docs/adapt-to-project.md
  - README.md
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - template/.memory/state/verify.md
  - .memory/state/verify.md
  - template/.memory/VERSION
  - .memory/VERSION
  - .memory/state/current.md
---

## 结论

参考下游 `chunk-deliver`（Go 项目）的一键式收尾脚本，新增项目本地化会话启动/收尾脚本参考并发布模板 `1.2.0`（`memory_schema` 保持 `1.0.0`）：

- 新增模板参考 `template/scripts/session-check.ps1` 及根自举适配 `scripts/session-check.ps1`（默认 PowerShell 7+）：只读检查，输出 `PASS`/`FAIL`/`SKIP`，退出码 `0` 无 FAIL / `1` 有 FAIL；不自动 commit/push/修复。
- 覆盖 `git status --short --branch`、`git diff --check`、可选 Betterleaks 记忆/命令与暂存区扫描（带 `--redact --no-banner --log-level warn --validate=false --analyze=false` 与 `.betterleaksignore`）、`markdownlint-cli2`、`lychee --offline`（活动文档 + 排除 `.memory/archive` 全仓库）与 `TODO(project)` 占位检查；支持 `-SkipBetterleaks`/`-SkipGit`；缺失可选工具记 `SKIP`（相对 chunk-deliver 范本按模板分级调整）。
- 工作流新增 5.4「高频启动/收尾脚本（项目适配建议）」：建议项目将高频会话开始/收尾检查封装为本地化脚本以减少 agent 工具调用次数；默认以 PowerShell 提供参考，不绑定 shell 或项目技术栈，其他环境可改写/拆分；脚本为可选，不阻塞核心闭环。
- 同步 `README.md` 树/复制步骤/验证/设计约定、`docs/adapt-to-project.md`（允许修改 `scripts/**` 并新增本地化步骤与验证）、根/模板 `AGENTS.md` 与 `state/verify.md`、`docs/upgrading-memory-system.md` 与 `CHANGELOG.md`（`1.1.1 → 1.2.0` 合并矩阵）；根/模板 `.memory/VERSION` 更新 `template_release: 1.2.0`。

## 改动 / 证据

- `[stated]` 用户参考下游 `chunk-deliver` 一键收尾脚本，提出模板应提示项目把高频收尾/启动会话工具调用本地化为脚本工具，并默认以 PowerShell 作为 shell 环境提供脚本参考，减少工具调用次数（2026-12-28）。
- `[observed]` 根自举脚本实跑（Windows/PowerShell 7，Betterleaks v2.0.3 在临时 PATH 中）：`pwsh -NoProfile -File scripts/session-check.ps1` → 退出码 0，`PASS 7 / FAIL 0 / SKIP 1`（staged 无变更 SKIP）；模板脚本 PowerShell 语法解析 0 errors。
- `[observed]` 验证命令与结果：Betterleaks 记忆/命令扫描 0 findings；`markdownlint-cli2`、`lychee --offline` 根/模板相关文档与 `git diff --check` 通过；根占位检索无命中、模板保留预期占位且无设计哲学路径。

## 踩坑 / 已排除方案

- 不把会话脚本设为模板核心必需项或强制安装 Betterleaks/markdownlint/lychee：缺失可选工具记 `SKIP`，让未安装项目仍可运行脚本；需要更严格门禁的项目可在本地化时去掉 `-Optional`。
- 不把 chunk-deliver 的 Go 专属检查硬编码进模板；脚本保留通用工作流检查，项目测试/构建/lint 由适配时补充。
- 脚本只做只读检查，不自动提交/推送/修复；Betterleaks 命中与可接受字串处理仍按工作流 10.4 节由用户确认。
