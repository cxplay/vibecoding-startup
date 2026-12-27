---
id: 20261228-maintainer-error-correction
date: 2026-12-28
title: 记忆系统哲学原则：让未来维护者有能力纠正现在的错误
status: accepted        # accepted | needs_review | superseded
scope: ["docs/memory-system-design-philosophy.md", "docs/upgrading-memory-system.md", "template/.memory/**", "template/AGENTS.md"]
supersedes:
superseded-by:
task: template-maintenance
last_verified: 2026-12-28
reopen_when: 设计哲学/记忆治理原则体系重构，或用户撤回/调整该原则时
cues: [纠错, 未来维护者, 不完全正确, 可纠正, 制度性记忆, 哲学原则]
refs: [docs/memory-system-design-philosophy.md, .memory/decisions/2026/12/20261228-template-product-boundary.md, template/.memory/README.md]
---

## 背景

项目制度性记忆的目标不是让当前记录永远正确（错误结论、过时假设与未经验证的推断仍可能出现），而是让后来者能够看见证据、适用范围、状态与演变历史，并安全地纠正、取代或重新验证已有结论。用户提出可将其概括为「不要要求现在的开发者永远正确，而要确保未来的维护者有能力纠正现在的错误」，作为设计哲学的补充原则。

## 决策

采纳该表述作为项目制度性记忆的设计哲学原则：记忆系统的可信度来自可追溯、可证伪、可复核、可取代与可纠正的机制（来源标签、范围/条件、`last_verified`/`reopen_when`、`needs_review`、`superseded`/`invalidated`、归档保留与冲突裁决/询问），而不是要求当前开发者或 agent 永不犯错。该原则已同步补充到 `docs/memory-system-design-philosophy.md` 第 4.11 节「Correctability — 可纠正性」。

## 被否决的方案

- 要求当前开发者/agent 永远正确并只保存结论：无法应对错误、过时与未知，且会鼓励隐藏/防御性记录，反而损害长期可维护性。
- 只保留最终结论、不保留证据与历史：未来维护者无法判断适用条件与被否决原因，也就无法安全纠正错误。

## 适用范围与例外

适用于设计哲学、记忆规则/升级指南与模板运行原则；不改变「不写猜测、证据优先、历史不静默删除」等硬边界；原则本身仍可被用户未来调整或取代。

## 影响

作为设计哲学补充条目，后续更新 `docs/memory-system-design-philosophy.md` 的核心设计原则/长期愿景章节；与现有「可证伪与可过期」「证据与来源」「冲突裁决」「原始记录/归档」原则一致，不改变现有模板格式或运行时行为。

## 证据

- `[stated]` 用户于 2026-12-28 明确提供表述「不要要求现在的开发者永远正确，而要确保未来的维护者有能力纠正现在的错误。」，并说明可作为设计哲学文档补充。
- `[observed]` 现有设计哲学已包含可证伪与过期、证据优先序、冲突裁决、`superseded`/`invalidated` 与归档保留等可纠正机制（参见 `docs/memory-system-design-philosophy.md` 与 `.memory/README.md`）；该原则已补充写入 `docs/memory-system-design-philosophy.md` 4.11 节。
