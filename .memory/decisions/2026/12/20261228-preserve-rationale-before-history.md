---
id: 20261228-preserve-rationale-before-history
date: 2026-12-28
title: 记忆系统哲学原则：在成为历史前保存选择依据
status: accepted        # accepted | needs_review | superseded
scope: ["docs/memory-system-design-philosophy.md", "template/.memory/**", "template/AGENTS.md", ".memory/**"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 设计哲学/记忆治理原则体系重构，或用户撤回/调整该原则时
cues: [保存依据, 权宜之计, 基础设施, 决策背景, 历史, 哲学原则]
refs: [docs/memory-system-design-philosophy.md, .memory/decisions/2026/12/20261228-maintainer-error-correction.md, template/.memory/decisions/TEMPLATE.md]
---

## 背景

临时或妥协方案可能在长期维护中变成事实基础设施；若当时未记录约束、取舍与被否决原因，后来者只能面对结果而无法判断是否应保留或替换。用户提出将「今天的权宜之计，可能成为明天我的或者我们的基础设施。在它成为历史之前，保存作出选择时的依据。」补充为设计哲学的一部分。

## 决策

采纳该表述作为项目制度性记忆的设计哲学原则：重要选择应在作出的当时记录依据（问题、约束与权衡、被否决方案、适用条件与例外、证据/来源、失效或重评条件），让当时的依据与后来变化都可追溯；该原则已补充写入 `docs/memory-system-design-philosophy.md` 第 4.12 节「Preserve Rationale at Decision Time — 在成为历史前保存选择依据」。

## 被否决的方案

- 只记录最终方案、不记录当时依据：后来者无法判断方案的前提是否仍成立，容易把临时权宜之计误当永久规范。
- 等事情成为历史后再补写理由：上下文、约束和取舍细节容易丢失，补写易变成事后合理化。

## 适用范围与例外

适用于设计哲学、决策/规则/事故记录与模板记忆规则；不改变「默认不写、证据优先、历史不静默删除」等硬边界；不要求为临时闲聊或一次性草稿建立正式决策。

## 影响

作为设计哲学补充原则，已写入 `docs/memory-system-design-philosophy.md` 4.12 节；与决策模板（背景/被否决方案/适用范围与例外/证据/`reopen_when`）、原始记录/归档和可纠正性原则一致，不改变模板结构或运行时行为。

## 证据

- `[stated]` 用户于 2026-12-28 提供原句并要求记录为哲学设计的一部分、合并到当前更改中。
- `[observed]` 已补充到 `docs/memory-system-design-philosophy.md` 4.12 节；现有决策模板与记忆README已要求记录背景、被否决方案、范围与重评条件。
