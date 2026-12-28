---
date: 2026-12-28
title: 会话检查新增暂存区/汇总模式并发布模板 1.4.0
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [1.4.0, session-check, StagedOnly, SummaryOnly, 升级反馈, 标签, 预算例外, 质量工具]
refs:
  - scripts/session-check.ps1
  - template/scripts/session-check.ps1
  - template/doc/ai-development-workflow.md
  - docs/ai-development-workflow.md
  - template/AGENTS.md
  - AGENTS.md
  - README.md
  - docs/adapt-to-project.md
  - docs/upgrading-memory-system.md
  - CHANGELOG.md
  - .memory/VERSION
  - template/.memory/VERSION
  - .memory/state/current.md
---

## 结论

吸收两份下游升级反馈（chunk-deliver 1.2.1→1.3.0 与 1.3.0 会话检查体验反馈）并发布模板 `1.4.0`（`memory_schema` 保持 `1.0.0`）：

- 参考脚本新增 `-StagedOnly`：仅运行暂存区 Betterleaks 门禁（用于分批原子提交，不重复运行测试/lychee/markdownlint 等全量检查；全量检查仍由无参数调用负责）；无 git/无暂存改动/未安装 Betterleaks 按原契约 `SKIP`（`-StagedOnly` 下缺 git 为 `FAIL`）。
- 参考脚本新增 `-SummaryOnly`：默认完整输出不变；开启后完整命令输出写入系统临时日志，仅打印每项 `PASS`/`FAIL`/`SKIP`、失败项输出末尾（最多 40 行）与临时日志路径（提示临时日志含原始输出勿提交），退出码语义不变。
- 根/模板脚本同步保持相同逻辑与退出码；实跑覆盖默认模式、`-SummaryOnly`、`-StagedOnly`（无暂存/临时 `GIT_INDEX_FILE` 暂存改动）、`-StagedOnly -SummaryOnly` 及失败夹具（staged 假 token 命中退出 1、输出脱敏 REDACTED、日志路径正确）。
- 文档同步：工作流 5.4、`AGENTS.md` 结果处理、`README.md`、`docs/adapt-to-project.md` 说明新开关与质量工具本地化口径（模板默认 `markdownlint-cli2`/`lychee` 可选 `SKIP`；若项目设为必需需同步本地化 `SKIP` 示例与移除脚本对应 `-Optional`）；升级指南第 3 节第 6 步与发布维护者清单补充 `session-check` 暂存后验证及发布后核对/补建 annotated tag；`1.2.1 → 1.3.0` 合并矩阵补充预算例外项目需同步 `state/verify.md` 非空行计数（如 231→242）的提醒。
- 补建缺失的本地 annotated tags `v1.1.0`、`v1.1.1`、`v1.2.0`、`v1.2.1`、`v1.3.0`（不 push）；其中 `v1.1.1` 修复随 `v1.2.0` 合并在同一提交，tag 说明注明。`v1.4.0` tag 在提交后按流程创建。

## 改动 / 证据

- `[stated]` 反馈来源 1：`chunk-deliver` 模板 `1.2.1 → 1.3.0` 升级反馈建议补建缺失 tag、升级指南第 6 步加入会话检查、合并矩阵提醒预算例外计数、说明质量工具可选/必需口径本地化。
- `[stated]` 反馈来源 2：1.3.0 会话检查显著性体验反馈建议增加 `-StagedOnly`（分批提交暂存区门禁）与 `-SummaryOnly` 汇总输出模式。
- `[observed]` 本地验证（Windows/PowerShell 7、本机 Betterleaks 2.0.3）：默认脚本 `PASS 7 / FAIL 0 / SKIP 1` 退出 0；`-SummaryOnly` 仅输出结果行/日志路径/汇总退出 0；`-StagedOnly` 无暂存 SKIP 退出 0，临时 `GIT_INDEX_FILE` 暂存安全改动 PASS 退出 0，暂存假 token 命中 FAIL 退出 1 且输出 `REDACTED`；模板脚本 PowerShell 语法解析 0 errors。
- `[observed]` 验证 `markdownlint-cli2`、`lychee --offline`、`git diff --check` 通过；临时日志/临时 index/测试夹具已清理。

## 踩坑 / 已排除方案

- 不在 `-StagedOnly` 中重复跑全量检查；全量检查仍由无参数调用负责。
- `-SummaryOnly` 默认不改变输出；仅在开启时写临时日志并抑制成功项的完整输出，失败项只打印末尾 40 行且保留完整日志路径；日志在系统临时目录，不入仓库。
- `v1.1.1` 无独立历史提交（当时与 1.2.0 合并提交），只能将 tag 指向同一提交并在说明中注明，不重写历史。
