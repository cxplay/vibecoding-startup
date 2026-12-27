---
id: 20261228-task-handoff-pending-archive
date: 2026-12-28
title: 单一任务模型：按现场 handoff、pending 草稿与冷归档
status: accepted        # accepted | needs_review | superseded
scope: [".memory/**", "template/.memory/**", "AGENTS.md", "template/AGENTS.md"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 多现场并行/任务模型设计发生改变，或归档与待确认队列策略调整时
cues: [task, handoff, pending, archive, needs_review, 继任演练]
refs: [.memory/README.md, template/.memory/README.md, template/AGENTS.md, template/.memory/state/pending.md, template/.memory/archive/README.md]
---

## 背景

多轮子代理评审指出：需要统一的单一任务模型，同时避免并行 worktree 互相取代、人工忘记触发导致重要决策/规则丢失、冷热历史无限膨胀及过期经验永久阻止正确路径。

## 决策

- 任务以 `task` 标识，handoff 唯一性按 `(task, branch, worktree)` 现场；同一现场最多一份 `active`，支持 `superseded`/`done`/`abandoned`；`state/current.md` 只保存当前焦点指针。
- L2 自动捕获未确认高价值候选到 `state/pending.md`（`proposal_status` 与 `evidence_source` 分离，确认提升保留来源标签与 `[x] 已提升` 留痕，不得静默删除），正式条目需确认/显式命令。
- 引入 `rules.md` 精选规则/死路（冷启动只读顶部索引，索引含状态/最后验证，详情含证据标签/必填 `reopen_when`/可选 error_signature/env_snapshot），`needs_review` 与 `reopen_when`/依赖变化触发复核。
- 冷热分层按有效性与引用关系而非日期；`archive/` + `archive/INDEX.md` 保存冷记录原文（决策/规则/handoff/事故/devlog/open-issues/pending 等），归档须用户确认不删除原文；`/memory-audit` 支持可选独立继任演练。

## 被否决的方案

- 每 task 仅一份 active handoff：会误伤其他 branch/worktree 的并行现场。
- 未确认候选直接丢弃或自动提升：违背防丢失与不可洗白来源标签。
- 按日期自动失效/清理历史：会删除仍有效的旧决策并破坏可追溯性。

## 适用范围与例外

适用于模板与根仓库记忆系统；L0/L1 不自动写 pending；归档/清理须用户明确确认；继任演练严格结果需新会话/独立 agent 执行（同会话仅记文档走查）。

## 影响

影响 `.memory/README.md`、全部记忆模板与命令（recap/remember/resume/memory-audit）、`AGENTS.md`、`ENVIRONMENT_CHECKLIST.md`、`docs/ai-development-workflow.md`；根 `.memory` 自举按同一规则运行。

## 证据

- `[stated]` 用户确认采用独立 `state/pending.md`、`archive/`+归档索引、将继任演练作为 `/memory-audit` 可选环节（2026-12-28）；要求按现场 handoff 与来源标签分离等评审意见修复。
- `[observed]` 提交 `b4208ad`、`db79ffc` 及最终复审通过记录；详见 `.memory/README.md` 相关章节。
