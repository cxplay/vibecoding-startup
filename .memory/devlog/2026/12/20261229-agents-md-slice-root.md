---
date: 2026-12-29
title: 根 AGENTS.md 首次无损按需拆分到 docs/agents/
status: active
last_verified: 2026-12-29
task: template-maintenance
cues:
  - agents-md-slice
  - AGENTS.md 按需拆分
  - docs/agents
  - 无损切片
  - session-check Betterleaks
refs:
  - AGENTS.md
  - docs/agents/project-overview.md
  - docs/agents/environment.md
  - docs/agents/session-check.md
  - docs/agents/memory.md
  - docs/agents/commit.md
  - scripts/session-check.ps1
  - template/scripts/session-check.ps1
---

## 结论

- `[observed]` 根 `AGENTS.md` 首次按需无损拆分完成：目标由 133 非空行 / 34,143 bytes 变为 112 非空行 / 25,968 bytes；5 个切片合计 74 非空行 / 23,922 bytes；新增 `## 按需加载索引` 与 `<!-- agents-md-slice:index -->`。
- `[observed]` 常驻 `# AGENTS.md`/导语、`记忆写入权限`、`不可破坏的不变量`、`文档导航与权威顺序`、`仓库地图`、`常见任务入口`、`测试与编码约定` 原样保留；迁移 `项目速览`、`环境与常用命令`、`会话启动/收尾检查`、`Agent 记忆`、`提交规范` 并保留同名存根与逐字摘录。
- `[observed]` `scripts/session-check.ps1` 与 `template/scripts/session-check.ps1` 修复 Betterleaks 切片路径参数位置：路径置于 flags 之前，保持扫描范围、退出码、`PASS`/`FAIL`/`SKIP` 与暂存区管道语义不变。

## 改动 / 证据

- `[observed]` 无损核对：旧 133 非空行 ↔ 新目标 + 5 切片 186 非空行，仅旧有 0 项；仅新有 53 项均归因于索引 10、存根指针 5、标题层级 5、去指示词修正 1、存根逐字摘录副本 32。
- `[observed]` 验证：`pwsh -NoProfile -File scripts/session-check.ps1 -SummaryOnly` → `PASS 7 / FAIL 0 / SKIP 1`（`SKIP` 为无 staged changes 的暂存区 Betterleaks）；`markdownlint-cli2`、`lychee`、占位检查与 `git diff --check` 通过。
- `[observed]` 未修改 `.memory/state/verify.md`（无有效 INFO 例外，拆分后目标在预算内）、`open-issues.md`、`pending.md`、`current.md`、规则/决策/事故/交接与归档；未自动 commit/push。

## 踩坑 / 已排除方案

- `[observed]` 首次机械切片遗漏章节标题后的原始空行并保留末尾分隔空行，触发 `MD022`/`MD012`；修正为保留标题后空行、去掉末尾多余空行后通过。
- `[observed]` 存在 `docs/agents/` 时，若 `session-check` 把切片路径追加在 `betterleaks fs` flags 之后，Betterleaks 以退出码 `80` 报 `unexpected argument`；将切片路径放入 flags 之前后通过。`template/scripts/session-check.ps1` 对 `doc/agents/` 同步修复。
- `[observed]` 首次失败按仓库外快照完整回滚并重新确认方案后执行；快照与临时脚本已清理，未用 git 回滚。

## 排障证据（可选）

- 未涉及遗留排障。
