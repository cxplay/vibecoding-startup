---
id: 20261228-ai-makes-knowledge-preservation-affordable
date: 2026-12-28
title: 记忆系统哲学背景：生成式 AI 让持续保存创造过程知识足够廉价
status: accepted        # accepted | needs_review | superseded
scope: ["docs/memory-system-design-philosophy.md", "docs/upgrading-memory-system.md", "template/.memory/**"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 设计哲学/背景论述重构，或用户撤回/调整该表述时
cues: [生成式AI, 创造成本, 知识保存, 低成本, 背景, 哲学原则]
refs: [docs/memory-system-design-philosophy.md, .memory/decisions/2026/12/20261228-ai-curates-not-invents-history.md]
---

## 背景

用户提出另一句可作为设计哲学背景的理论：「生成式 AI 不仅降低了软件的创造成本，也第一次让持续保存软件创造过程中的知识变得足够廉价。」该句解释了为什么在 AI 参与开发的时代，连续维护项目记忆从高成本理想变成现实可行方向。

## 决策

将该表述补充到 `docs/memory-system-design-philosophy.md` 第 1 节「项目背景与问题定义」，作为项目制度性记忆的时代背景/可行性论述；说明知识保存成本降低使持续保存过程知识可行，但「廉价」不等于无节制写入或自动创造历史，仍需写入权限等级、写入决策门、来源标签与 4.13「AI 整理知识而非创造历史」等边界约束。

## 被否决的方案

- 将低成本等同于自动大量记录：会产生噪音与虚假历史，违背默认不写与来源纪律。
- 因知识保存曾经昂贵而否定 AI 时代的可行性：忽略生成式 AI 已改变知识整理/归档成本的事实。

## 适用范围与例外

适用于设计哲学背景论述，不改变模板运行时结构、权限等级或写入边界；该表述是可行性背景，不是允许绕过人工确认的理由。

## 影响

作为设计哲学背景补充，已写入 `docs/memory-system-design-philosophy.md` 第 1 节；与 §2 核心理念、§4.8 写入纪律、§4.13 AI 角色原则相互补充，不改变模板格式或行为。

## 证据

- `[stated]` 用户于 2026-12-28 提供原句并建议补充到哲学文档合理位置。
- `[observed]` 已补充到 `docs/memory-system-design-philosophy.md` 第 1 节；该表述与现有 §4.8/§4.13 边界一致。
