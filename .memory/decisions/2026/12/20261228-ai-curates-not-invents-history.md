---
id: 20261228-ai-curates-not-invents-history
date: 2026-12-28
title: 记忆系统哲学原则：AI 整理知识但不擅自创造历史
status: accepted        # accepted | needs_review | superseded
scope: ["docs/memory-system-design-philosophy.md", "template/.memory/**", "template/AGENTS.md", ".memory/**"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 设计哲学/记忆治理原则体系重构，或用户撤回/调整该原则时
cues: [AI角色, 整理知识, 创造历史, 不得编造, 来源标签, 派生视图, 哲学原则]
refs: [docs/memory-system-design-philosophy.md, .memory/decisions/2026/12/20261228-preserve-rationale-before-history.md, template/.memory/README.md]
---

## 背景

AI 适合整理知识（归纳、去重、建索引、提炼规则草案、检查结构与冲突），但在缺乏原始依据时容易补写看似合理的历史叙事，造成虚假决策/时间线/证据。用户提出将「AI 可以负责整理知识，但不能擅自创造历史。」补充为设计哲学原则。

## 决策

采纳该表述作为项目制度性记忆的设计哲学原则：AI 可整理/策展知识并生成可回溯的派生视图（index、rules 草案、摘要、导航），但不得编造未发生的决策、陈述、时间线、提交/测试结果或证据，不得把推断/建议洗白为观察/明确陈述，不得静默改写或删除既有历史；不确定时标「待验证」、写入 `state/pending.md` 或询问用户，正式决策/规则/事故按权限等级与写入决策门由用户确认后落盘。该原则已补充写入 `docs/memory-system-design-philosophy.md` 第 4.13 节「AI Curates Knowledge, Not History — AI 整理知识而非创造历史」。

## 被否决的方案

- 允许 AI 自动补全缺失的历史细节：会把猜测变成看似可追溯的事实，破坏证据可信度。
- AI 只做原文保存不做整理：无法利用 AI 的归纳/去重/索引能力，记忆维护成本过高；因此保留“整理知识”的允许范围，同时禁止“创造历史”。

## 适用范围与例外

适用于所有写入权限等级（含 L2/L3 与 `state/pending.md` 草稿）；不改变 AI 的提醒、索引、归纳、冲突发现与草案能力；派生摘要/索引与源文件冲突时以源文件为准。

## 影响

作为设计哲学补充原则，已写入 `docs/memory-system-design-philosophy.md` 4.13 节；强化现有来源标签、写入决策门、pending 草稿、原始证据/派生视图分层与历史不静默删除规则，不改变模板结构或运行时行为。

## 证据

- `[stated]` 用户于 2026-12-28 提供原句并要求继续记录为哲学设计的一部分。
- `[observed]` 已补充到 `docs/memory-system-design-philosophy.md` 4.13 节；现有写入纪律/权限等级/草稿队列已要求来源标签与用户确认。
