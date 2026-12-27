---
date: 2026-12-28
title: 吸收 telegram-iv-bot 1.2.0 反馈并发布模板 1.2.1
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.2.1, 升级反馈, telegram-iv-bot, session-check, PowerShell, git diff, betterleaks, 占位检查]
refs:
  - scripts/session-check.ps1
  - template/scripts/session-check.ps1
  - docs/ai-development-workflow.md
  - template/doc/ai-development-workflow.md
  - docs/adapt-to-project.md
  - README.md
  - ENVIRONMENT_CHECKLIST.md
  - template/ENVIRONMENT_CHECKLIST.md
  - .memory/state/verify.md
  - CHANGELOG.md
  - docs/upgrading-memory-system.md
  - .memory/VERSION
  - template/.memory/VERSION
  - .memory/state/current.md
---

## 结论

已吸收 `telegram-iv-bot` 对 `1.2.0` 的升级反馈并发布模板 `1.2.1` 补丁（`memory_schema` 保持 `1.0.0`）：

- **修复 PowerShell 暂存区 Betterleaks 扫描**：根/模板 `scripts/session-check.ps1` 不再先把 `git diff --cached` 捕获为变量/数组再重放，也不给 git diff 加 `2>&1`（PowerShell 对象流改写 diff 头部导致 `invalid Git file header`）；改为直接管道 `& git diff --cached ... | & betterleaks @stagedArgs 2>&1`。已用临时 `GIT_INDEX_FILE` 暂存真实改动验证 `betterleaks (staged)` PASS。
- **占位检查排除 `.memory/archive`**：脚本加入 `--glob '!.memory/archive/**'`；同步工作流 5.4、适配提示词、README、环境检查 C09 与 `state/verify.md` 示例，避免归档原文中的占位示例误报。
- **lychee 活动列表说明**：5.4 注明模板参考保持现状即可，项目可按需把 `.memory/rules.md`、`.memory/state/*.md`、`.memory/archive/INDEX.md` 等加入活动文档列表。
- 根/模板 `.memory/VERSION` 更新 `template_release: 1.2.1`；CHANGELOG 新增 `1.2.0 → 1.2.1` 合并矩阵；README/升级指南同步版本；临时反馈文件 `UPSTREAM_FEEDBACK_MEMORY_SYSTEM_1_2_0.md` 已按用户要求删除且不纳入提交。

## 改动 / 证据

- `[stated]` 反馈来源：`telegram-iv-bot` 升级执行者提交的 `UPSTREAM_FEEDBACK_MEMORY_SYSTEM_1_2_0.md`（用户转交，2026-12-28）；指出模板脚本在有暂存改动时 PowerShell 捕获并重放 git diff 导致 Betterleaks `invalid Git file header`，直接管道可修复；并建议占位检查排除 `.memory/archive`、lychee 活动列表可按项目增补。
- `[observed]` 本地复现与验证（PowerShell 7.7.1、Git 2.52.0、Betterleaks v2.0.3）：
  - `& git diff --cached ... 2>&1 | & betterleaks stdin --git-diff ...` 复现 `invalid Git file header: gitdiff: line 2: git file header: invalid mode line: invalid syntax`（exit 1）。
  - 去掉 git diff 侧 `2>&1` 并改为直接管道后：干净暂存扫描 exit 0；临时 `GIT_INDEX_FILE` 暂存真实改动运行 `scripts/session-check.ps1` → `PASS 8 / FAIL 0 / SKIP 0`、`betterleaks (staged)` PASS、脚本 exit 0。
  - `rg --hidden --no-ignore -n --glob '!.memory/archive/**' '<!-- TODO\(project\):' AGENTS.md .memory docs ENVIRONMENT_CHECKLIST.md` exit 1（无命中）。
- `[observed]` 变更文件见 refs；验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check` 通过。

## 踩坑 / 已排除方案

- PowerShell 中先 `$diff = & git diff ...` 再 `$diff | betterleaks` 会改变 diff 文本/按行重放导致 Git patch 头部语法错误；给 git 侧加 `2>&1` 同样会改写对象流。必须让 git diff 与 betterleaks 直接管道，且仅给 betterleaks 侧加 `2>&1`。
- 不把归档原文加入占位检查范围；归档是历史证据，可能自然包含占位/示例，保持占位检查仅针对活动文档与记忆并对归档加 `--glob` 排除。
- 临时反馈文件接受后删除，引用原因与验证写入本 devlog；不把反馈原文纳入仓库提交。
