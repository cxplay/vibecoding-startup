---
date: 2026-12-28
title: 吸收 chunk-deliver 真实升级反馈并完善升级指南与模板
status: active
last_verified: 2026-12-28
task: template-maintenance
cues: [升级反馈, chunk-deliver, 迁移指南, 归档断链, 非空行, 精简 AGENTS]
refs:
  - docs/upgrading-memory-system.md
  - template/.memory/archive/README.md
  - template/.memory/README.md
  - template/.opencode/commands/memory-audit.md
  - template/AGENTS.md
  - template/doc/ai-development-workflow.md
  - .memory/archive/README.md
  - .memory/README.md
  - .opencode/commands/memory-audit.md
  - AGENTS.md
  - docs/ai-development-workflow.md
---

## 结论

已吸收 `chunk-deliver` 真实 `0.x → 1.0.0` 升级反馈并同步模板/根自举文档：

- 升级指南明确执行者默认不自动 commit/push，由用户审阅后按项目规范在升级分支提交；消除“禁止提交”与“按规范提交”的表述冲突。
- 补充 devlog 迁移注意：frontmatter `title` 已是 H1，不在正文重复 `#`（避免 MD025）；保留原 `devlog/YYYY-MM-DD.md` 于 `refs`；拆分后校验原文片段完整。
- 补充 handoff 状态/`head` 判断规则（历史交接保留原 HEAD、依据后续提交/文档判定 active/done/superseded），以及旧路径只允许保留在 refs/归档/迁移说明、不作为活动链接。
- 补充归档原文相对链接可能断链的预期例外（不改写归档原文、链接检查排除 `archive/`）；归档副本防被后续模板复制覆盖。
- 补充旧决策多日期处理（路径/date 取索引或最后更新日期，正文保留全部原始日期）；旧 decisions 链接扫描扩展到 AGENTS/README/doc/**。
- 统一大小预算按非空行统计（`rg -c '\S'`）；在模板工作流指南新增大型项目可选的精简版 AGENTS 记忆章节片段；升级指南补充 ENV 编号/工作流项目工具链合并注意。
- 同步 template 与根自举对应文件（归档说明、README、AGENTS、memory-audit、workflow 指南）。

## 改动 / 证据

- `[stated]` 反馈来源：`chunk-deliver` 执行者填写的升级反馈（2026-12-28）。
- `[observed]` 涉及文件见本条目 refs；验证：`markdownlint-cli2`、`lychee --offline`、`git diff --check`。

## 踩坑 / 已排除方案

- 不把归档原文中的失效相对链接当作需要修复的错误；不为了过链接检查而改写归档历史原文。
- 不把大项目已有 `AGENTS.md` 强行套入完整长章节；提供精简摘要 + 指向 `.memory/README.md` 的可选方案。
- 行数预算不使用含空行的总行数，避免大项目因空行/格式误报。
